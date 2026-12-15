//
//  DataManager.swift
//  WaterBuddy
//
//  Created by Sardor Allaberganov on 28/08/26.
//

import Foundation
import Observation
import SwiftData
import SwiftUI

#if canImport(WidgetKit)
import WidgetKit
#endif

#if canImport(WatchConnectivity)
import WatchConnectivity
#endif

/// The single source of truth for today's hydration.
///
/// State lives in the WaterBuddy App Group, so the app and any extension added later
/// (widget, Live Activity, App Intent) read and write the same store. If the App Groups
/// capability has not been added yet, `DataManager` falls back to `UserDefaults.standard`
/// so the app still works — see ``isSharedStorageAvailable``.
///
/// The stored total rolls over to zero on the first interaction of a new calendar day.
@MainActor
@Observable
final class DataManager {

    // MARK: - Configuration

    /// The App Group the app and its extensions share.
    ///
    /// This must match the identifier added under
    /// *Signing & Capabilities → App Groups* on every target that reads this state.
    nonisolated static let appGroupIdentifier = "group.sardor.WaterBuddy"

    /// Goal used until the user picks their own, in millilitres.
    nonisolated static let defaultDailyGoal = 2_000

    /// The middle quick-add vessel's amount **before the user changes it**, in millilitres.
    ///
    /// This was `standardServing`, and it was a genuinely different thing: the single spelling of
    /// the one amount both front doors logged, which existed so the app's button and the widget's
    /// ``AddWaterIntent`` could not drift apart. The vessels are editable now, so that invariant is
    /// gone and the name went with it — a constant asserting an invariant the product no longer has
    /// is worse than the churn of renaming it.
    ///
    /// What replaces the invariant is a *shared read*, not a shared constant: the middle vessel is
    /// persisted in the App Group suite, `WaterSnapshot` carries it, and the widget draws and logs
    /// the value it finds there. The two front doors still cannot disagree — they now agree by
    /// reading the same key rather than by compiling the same literal.
    ///
    /// This value survives as the default the resolver falls back to when the key is absent or
    /// unreadable, and as the middle entry of ``HomeView/servings``' default triple.
    nonisolated static let defaultServing = 250

    /// The three quick-add vessels' amounts before the user edits them, smallest first.
    ///
    /// The middle entry is ``defaultServing`` — the one the widget draws and logs — so the two
    /// cannot be moved apart by accident.
    ///
    /// These live here rather than on `HomeView` because `DataManager` is compiled into the widget
    /// extension and `HomeView` is not, and the resolver needs a fallback on both sides of that
    /// boundary. `HomeView.servings(for:)` still owns the *names, glyphs and order* — the parts the
    /// widget genuinely never reads. The old DocC argued that putting 150 and 500 here would "ship
    /// two amounts and three glyph names into the widget binary that the widget never reads"; half
    /// of that still holds and is why the glyphs stayed behind, and the other half stopped being
    /// true the moment the widget had to follow an editable middle vessel.
    nonisolated static let defaultServings = [150, defaultServing, 500]

    /// Upper bound for both the goal and the running total, in millilitres.
    ///
    /// Guards against overflow and against a corrupt value poisoning the shared suite.
    nonisolated static let maximumDailyIntake = 100_000

    /// How many days ``history`` spans, today included.
    ///
    /// On the model rather than on `HistoryView`, where `servingRange` and `goalRange` live,
    /// because this is not a menu the screen offers the user — it is the width of the fetch the
    /// model performs, and the model is what bounds it. Rule `50-views` puts a screen's *offer* on
    /// the screen; the query behind it belongs here.
    ///
    /// Seven is also a ceiling the drawing depends on: a day column with a 44pt tap target is
    /// unaffordable much past this on the narrowest supported iPhone once `HistoryView`'s 28pt
    /// margins are taken off, so widening the window is a layout decision as well as a fetch one.
    nonisolated static let historyWindow = 7

    /// How far back ``streak`` looks, in days, a step at a time.
    ///
    /// The first window answers nearly everyone: a run of under a month ends inside it. The count
    /// reads the next one only while the run reaches the window's oldest day, so a long run costs
    /// its owner wider fetches and nobody else anything. A run longer than the last window is
    /// reported as that window's length. Read only when the kept run of closed days no longer
    /// answers (``closedRun``) — until 2026-10-18 every pour and every tab read them, twice a pour.
    nonisolated static let streakWindows = [30, 120, 480, 1_920]

    /// UserDefaults keys, namespaced because an App Group domain is shared by every
    /// target that joins the group.
    enum Key {
        nonisolated private static let prefix = "sardor.WaterBuddy."

        static let currentWater = prefix + "currentWater"
        static let dailyGoal = prefix + "dailyGoal"
        /// Stores a local day ordinal (`yyyyMMdd` as an `Int`), not a `Date` — see `dayOrdinal(for:)`.
        static let lastActiveDay = prefix + "lastActiveDay"
        /// Absent until the user first picks a goal — see ``DataManager/isGoalSet``. Deliberately
        /// never materialised the way `dailyGoal` is, because its absence carries meaning.
        static let isGoalSet = prefix + "isGoalSet"
        static let didMigrateFromStandard = prefix + "didMigrateFromStandardDefaults"
        /// The reminders toggle. Absent until the user turns reminders on — like ``isGoalSet``, and
        /// unlike ``dailyGoal``, it is deliberately never materialised: scheduling notifications for
        /// someone who never asked is the wrong default, so "missing" and "off" mean the same thing.
        static let remindersEnabled = prefix + "remindersEnabled"
        /// The Apple Health switch. Absent until the user turns it on — like ``remindersEnabled``,
        /// "missing" and "off" mean the same thing, so nothing materialises it. Read and written by the
        /// app alone: no widget, reminder or watch reads it (spec `2026-10-29-apple-health-design.md`).
        static let healthEnabled = prefix + "healthEnabled"
        /// The Live Activity's switch. Absent until the user turns it on — like ``healthEnabled``, "missing" and
        /// "off" mean the same thing, so nothing materialises it. Read and written by the app alone: no widget,
        /// reminder, watch or activity content reads it (spec `2026-11-27-live-activity-design.md` D9).
        static let liveActivity = prefix + "liveActivity"
        /// Set B's reminder schedule, as `ReminderPlan.Schedule.stored` — a positional `[Int]` of four: the
        /// first and the last reminder's hour, the interval, and the quiet-weekday mask. **Absent means the
        /// standard schedule**, so nothing materialises it and choosing *Standard schedule* removes it.
        /// Read in every process that builds a `DataManager`, so a widget tap files the schedule the app set
        /// (spec `2026-10-30-coaching-design.md` D7). `nonisolated`: ``DataManager/resolveReminderSchedule(in:)``
        /// names it.
        nonisolated static let reminderSchedule = prefix + "reminderSchedule"
        /// Set B's *Only when behind*. Absent until turned on — like ``remindersEnabled``, "missing" and "off"
        /// mean the same thing.
        static let onlyWhenBehind = prefix + "onlyWhenBehind"
        /// Caffeine's limit and strengths, as ``Caffeine/stored`` — a positional `[Int]` of three: the daily limit,
        /// coffee's and tea's milligrams in every 100 ml. **Absent means ``Caffeine/standard``**, so nothing
        /// materialises it and choosing the standard values removes it. Read by the app's screens alone (spec
        /// `2026-11-28-caffeine-design.md` §4). `nonisolated`: ``DataManager/resolveCaffeine(in:)`` names it.
        nonisolated static let caffeine = prefix + "caffeine"
        /// The caffeine cut-off's hour, `10...20`. **Absent means off.** Read in every process that builds a
        /// `DataManager`, so a widget tap files the cut-off the app set, as ``reminderSchedule`` is.
        /// `nonisolated`: ``DataManager/resolveCaffeineCutoff(in:)`` names it.
        nonisolated static let caffeineCutoff = prefix + "caffeineCutoff"
        /// The chosen UI language, as a code like `"ru"`. **Absent means follow the device**, which
        /// is the third key whose absence carries meaning — see ``AppLanguage/system``.
        static let language = prefix + "language"
        /// Set C's theme, as ``AppTheme``'s code. **Absent means Aurora** — choosing Aurora removes it, as
        /// `.system` removes ``language`` — so nothing materialises it (spec `2026-11-22-set-c-design.md` D9).
        /// Written by the app alone; read by every `DataManager`, the widget's snapshot and, through the mirror's
        /// `themeCode`, the watch. `nonisolated`: `DataManager/resolveTheme(in:)` names it on the widget's path.
        nonisolated static let theme = prefix + "theme"
        /// The unit volumes are shown in, as ``VolumeUnit``'s code — `ml` or `floz`. **Absent until the user first
        /// chooses**, the device's measurement system deciding till then; either choice is written, so a change of region
        /// later changes nothing. A code this build does not know reads as absent (spec `2026-12-15-release-1-7-design.md`
        /// §3.1). Written by the app alone; read by every `DataManager` and the widget's snapshot, and carried — resolved,
        /// never the region — by the Live Activity's content and the wrist's mirror. `nonisolated`:
        /// ``DataManager/resolveVolumeUnit(in:measurementSystem:)``, on the widget's read path, names it.
        nonisolated static let volumeUnit = prefix + "volumeUnit"
        /// The three quick-add amounts, as a positional `[Int]` of exactly three: Cup, Glass,
        /// Bottle. **Absent means the user has kept the defaults**, which is why nothing
        /// materialises it — `resolveServings(in:)` answers absence itself, the way
        /// ``remindersEnabled`` and ``language`` do.
        ///
        /// One key rather than three, because the three amounts are one authored fact. Three keys
        /// would manufacture eight presence states, seven of which no writer ever produces, and a
        /// per-key fallback could resolve a triple nobody wrote — Cup stored at 500 beside a Glass
        /// that fell back to 250.
        static let servings = prefix + "servings"
        /// Set C's vessel library, a JSON-encoded `VesselLibrary` — Home's three and up to nine more. **Absent means
        /// no library was ever made**: Home's three are the standard ones at ``servings``' amounts, so nothing
        /// materialises it. Written by the app alone, always **before** ``servings``; read by every `DataManager`
        /// and, for Home's middle glyph, by the widget's snapshot (spec `2026-11-22-set-c-design.md` D11).
        /// `nonisolated`: `DataManager/resolveVessels(in:)`, on the widget's read path, names it.
        nonisolated static let vessels = prefix + "vessels"
        /// The app's version — its `CFBundleShortVersionString`, e.g. `"1.2"` — the last time it
        /// asked iOS for a rating. **Absent means never asked**, so nothing materialises it, like
        /// ``remindersEnabled`` and ``language``. Written only by
        /// ``DataManager/claimReviewRequest(version:)``; no snapshot, mirror or notification reads it.
        static let reviewRequestedVersion = prefix + "reviewRequestedVersion"
        /// The last ``DataManager/historyWindow`` days' totals, JSON-encoded `[Int: Int]` — day
        /// ordinal → millilitres, every day of the window present and zeros included — for the week
        /// widget, which may never open SwiftData (rule `40-widget`).
        ///
        /// **Absent means not yet known, never "nothing drunk"**, so nothing materialises it: the
        /// widget says to open the app rather than drawing a week of zeros (rule `25-shared-storage`).
        /// Derived, like ``currentWater``: rewritten from the rows wherever today's total is
        /// recomputed (``DataManager/recomputeTodayAndTheWeek()``), read through
        /// ``DataManager/readWeekTotals(from:)``.
        ///
        /// `nonisolated`, as ``wristApplied`` is: `readWeekTotals(from:)`, on the widget's read path,
        /// names it.
        nonisolated static let weekTotals = prefix + "weekTotals"
        /// The watch's own pending pours, JSON-encoded `[WristPour]`. Written only by `WristModel`, in
        /// the watch's local App Group suite — never read or written from the phone.
        static let wristOutbox = prefix + "wristOutbox"
        /// The watch's last-received `WristMirror`, JSON-encoded. Written only by `WristModel`, so the
        /// watch has something to draw before the first `updateApplicationContext` of a fresh launch.
        static let wristMirror = prefix + "wristMirror"
        /// The phone's per-day applied ledger, JSON-encoded `[Int: [UUID]]` (day ordinal → ids already
        /// folded into `WaterLog`). Written only by `ingest(_:)`, in the phone's App Group suite.
        ///
        /// `nonisolated` — unlike its neighbours above — because `readAppliedLedger(from:)` and
        /// `writeAppliedLedger(_:to:keepingDaysSince:)` are themselves `nonisolated static` (see
        /// `readAppliedLedger(from:)` for why), and a nested type's members otherwise infer the
        /// enclosing `@MainActor` class's isolation. The older keys above go unmarked only because
        /// nothing nonisolated has needed to read them by name yet — not because they differ.
        nonisolated static let wristApplied = prefix + "wristApplied"

        /// Every key above, for a test that has to prove a read wrote nothing.
        ///
        /// It exists because the widget's two read-path tripwires — `readingLeavesTheStoreUntouched`
        /// and `readingAnEmptySuiteDoesNotCreateKeys` — can only compare the keys they are handed,
        /// and the list they used to be handed was hand-written *in the test file*. It enumerated
        /// six of the seven keys for two releases, omitting ``remindersEnabled``, so both tripwires
        /// were blind to a whole key while reading as though they covered the suite. Rule
        /// `30-rollover` warns about exactly that: the helper "will not notice a new one on its own".
        ///
        /// Keeping the roster **here**, three lines under the declarations it mirrors, is what makes
        /// the omission hard: adding a key and forgetting this list puts the two within one screen
        /// of each other, and `theTripwireHelperEnumeratesEveryStoredKey` fails the moment they
        /// disagree. Production code never reads this — it names the constants directly.
        static let all = [
            currentWater, dailyGoal, lastActiveDay, isGoalSet,
            didMigrateFromStandard, remindersEnabled, healthEnabled, liveActivity, reminderSchedule, onlyWhenBehind,
            caffeine, caffeineCutoff,
            language, theme, volumeUnit, servings, vessels, reviewRequestedVersion,
            weekTotals, wristOutbox, wristMirror, wristApplied,
        ]
    }

    // MARK: - Shared instance

    @available(watchOS, unavailable, message: "The watch is not a writer of the phone's stores. Use WristModel and WristPlan.")
    static let shared = DataManager()

    // MARK: - Dependencies

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let modelContext: ModelContext
    @ObservationIgnored private let calendar: Calendar
    @ObservationIgnored private let now: () -> Date
    /// The device's measurement system, which decides the unit while the user has chosen none — injected beside the
    /// clock, so a test does not depend on the simulator's region (rule `43-concurrency`).
    @ObservationIgnored private let measurementSystem: () -> Locale.MeasurementSystem
    @ObservationIgnored private let reloadWidgets: () -> Void
    @ObservationIgnored private let rescheduleReminders: ([ReminderPlan.Slot]) -> Void
    /// Takes the suite to publish from **as a parameter**, like `rescheduleReminders` takes its
    /// slots — never reading a global — so a test or preview that omits an override still cannot
    /// leak into the real App Group suite merely by publishing from the instance's own throwaway
    /// one (rule `85-testing`; the same fix already applied to `rescheduleReminders`/
    /// `reloadWidgets`, generalised here to the case where the closure itself needs an input).
    @ObservationIgnored private let publishWrist: (UserDefaults) -> Void
    @ObservationIgnored private var dayChangeObservers: [NSObjectProtocol] = []

    // MARK: - State

    @ObservationIgnored private var storedCurrentWater: Int
    @ObservationIgnored private var storedDailyGoal: Int
    @ObservationIgnored private var storedIsGoalSet: Bool
    @ObservationIgnored private var storedTodaysLogs: [WaterLog] = []
    @ObservationIgnored private var storedHistory: [DaySummary] = []
    @ObservationIgnored private var storedHistoryLogs: [Int: [WaterLog]] = [:]
    @ObservationIgnored private var storedStreak = 0
    @ObservationIgnored private var storedMonth: MonthHistory?
    @ObservationIgnored private var storedMonthLogs: [Int: [WaterLog]] = [:]
    @ObservationIgnored private var storedInsights: WeekInsights?

    /// The month History has asked for (``showMonth(_:)``), as the ordinal of its 1st — `nil` for none.
    /// Not observed: what is drawn is ``month``.
    @ObservationIgnored private var wantedMonth: Int?

    /// The week History's Insights has asked for (``showInsights(_:)``) — `nil` for none. Not observed:
    /// what is drawn is ``insights``.
    @ObservationIgnored private var wantedInsights: WeekInsights.Request?

    /// The run of closed days — every day before today — as last counted, with what it was counted
    /// under: the day it was today, the goal and the calendar's zone (``readClosedRun(at:)``).
    ///
    /// **In memory, never in a store**, so ``streak`` stays derived. Today's water cannot change
    /// the days before it, so a pour, an *Undo* and every tab's ``refresh()`` add today's share to
    /// this instead of reading back 30, 120, 480 days a time: that read cost a pour 6 ms at 45 days
    /// of history in a Debug build and 75 ms at 500, twice, inside the tap
    /// (spec `2026-10-18-the-streaks-cost-design.md`). Forgotten wherever the app changes an earlier
    /// day — ``addLog(amount:at:)``, ``deleteLog(_:)``, ``updateLog(_:newAmount:timestamp:)``,
    /// ``ingest(_:)`` — and on every ``dayDidTurn()``; a new day, goal or zone finds the key stale.
    @ObservationIgnored private var closedRun: (day: Int, goal: Int, zone: String, count: Int)?
    @ObservationIgnored private var storedRemindersEnabled: Bool
    @ObservationIgnored private var storedHealthEnabled: Bool
    @ObservationIgnored private var storedLiveActivityEnabled: Bool
    @ObservationIgnored private var storedReminderSchedule: ReminderPlan.Schedule
    @ObservationIgnored private var storedOnlyWhenBehind: Bool
    @ObservationIgnored private var storedCaffeine: Caffeine
    @ObservationIgnored private var storedCaffeineCutoff: Int?
    @ObservationIgnored private var storedLanguage: AppLanguage
    @ObservationIgnored private var storedTheme: AppTheme
    /// The unit the user chose, or `nil` while they have chosen none — ``volumeUnit`` then follows the region.
    @ObservationIgnored private var storedVolumeUnit: VolumeUnit?
    @ObservationIgnored private var storedServings: [Int]
    @ObservationIgnored private var storedVessels: VesselLibrary?

    /// Millilitres logged so far today. Clamped to `0...maximumDailyIntake`.
    ///
    /// Reads and writes are observed by SwiftUI *and* written straight through to the
    /// shared suite, so another process sees the new value on its next read.
    var currentWater: Int {
        get {
            access(keyPath: \.currentWater)
            return storedCurrentWater
        }
        set {
            let clamped = newValue.clamped(to: 0...Self.maximumDailyIntake)
            guard clamped != storedCurrentWater else { return }
            withMutation(keyPath: \.currentWater) {
                storedCurrentWater = clamped
                defaults.set(clamped, forKey: Key.currentWater)
            }
            reloadWidgets()
            publishWrist(defaults)
        }
    }

    /// Today's target in millilitres. Defaults to ``defaultDailyGoal``.
    ///
    /// Clamped to at least 1 so ``progress`` can never divide by zero.
    ///
    /// **Changing it re-plans the day, and that is not optional.** ``ReminderPlan`` silences today
    /// once `currentWater >= dailyGoal`, so the goal is *half* of "goal reached" — raising it
    /// un-meets a met goal and the rest of today has to come back, and lowering it past the total
    /// has to stop the nagging. None of that was reachable while ``saveDailyGoal(ml:)`` ran exactly
    /// once per install, from setup, before any water existed. A goal the user can edit from
    /// `SettingsView` makes it reachable, and `raisingTheGoalPastAMetTotalRePlansToday` and
    /// `loweringTheGoalBelowTheTotalSilencesToday` both failed before this call existed.
    ///
    /// The hook is on the **setter**, not inside ``saveDailyGoal(ml:)``, for two reasons: it is
    /// then symmetrical with ``remindersEnabled``, whose setter re-plans for the identical reason;
    /// and the equality guard above comes to cover the re-plan exactly as it already covers the
    /// widget doorbell, so a no-op write still costs nothing (rule `20-state`).
    var dailyGoal: Int {
        get {
            access(keyPath: \.dailyGoal)
            return storedDailyGoal
        }
        set {
            let clamped = newValue.clamped(to: 1...Self.maximumDailyIntake)
            guard clamped != storedDailyGoal else { return }
            withMutation(keyPath: \.dailyGoal) {
                storedDailyGoal = clamped
                defaults.set(clamped, forKey: Key.dailyGoal)
            }
            reloadWidgets()
            publishWrist(defaults)
            rescheduleRemindersNow()
            // The goal is half of "a day that reached it", for every day the streak counts.
            republishStreak()
            // And for every day the shown month judges (spec §3.5), and the week's insights.
            republishMonth()
            republishInsights()
        }
    }

    /// The three quick-add vessels' amounts, smallest-slot first: Cup, Glass, Bottle.
    ///
    /// Positional and always exactly three. Index 1 is the vessel the **widget** draws and logs, so
    /// the order is load-bearing in a way the values are not — this is never sorted on read or on
    /// write, because sorting would move which vessel the widget follows when the user edited a
    /// different one.
    ///
    /// **Two vessels may hold the same amount and they may be in any order.** The editor does not
    /// enforce ascent, and that is a decision rather than an omission: making an edit to Cup push
    /// Glass out of its way would silently change what the widget logs, which is exactly the
    /// bug-found-only-by-arithmetic that the old `standardServing` constant existed to prevent.
    /// `HomeView.Serving` is identified by its slot rather than by its amount so duplicates draw as
    /// two rows instead of collapsing into one.
    ///
    /// Each vessel is clamped to `1...maximumDailyIntake` on the way in — a floor against
    /// corruption, not a menu; `HistoryView.servingRange` is the menu and it belongs to the screen
    /// that offers it. A triple of the wrong length is **rejected outright** rather than merged,
    /// because merging would invent amounts the user never chose.
    ///
    /// The setter rings ``reloadWidgets()`` and does **not** reschedule reminders: `ReminderPlan`
    /// takes no serving, so the plan cannot move. The doorbell is not optional — the amount is
    /// baked into the widget's archive when it renders, so nothing else would refresh its face.
    ///
    /// Since set C, while a library exists the setter writes Home's three amounts into it first (rule `20-state`).
    var servings: [Int] {
        get {
            access(keyPath: \.servings)
            return storedServings
        }
        set {
            guard newValue.count == Self.defaultServings.count else { return }
            let clamped = newValue.map { $0.clamped(to: 1...Self.maximumDailyIntake) }
            guard clamped != storedServings else { return }
            // With a library, Home's vessels carry the amounts: it is written first, as every library change
            // writes it (D11), and `Key.servings` after.
            if let library = storedVessels, let next = library.withHomeAmounts(clamped),
               let data = try? JSONEncoder().encode(next) {
                withMutation(keyPath: \.vessels) {
                    storedVessels = next
                    defaults.set(data, forKey: Key.vessels)
                }
            }
            withMutation(keyPath: \.servings) {
                storedServings = clamped
                defaults.set(clamped, forKey: Key.servings)
            }
            reloadWidgets()
            publishWrist(defaults)
        }
    }

    /// Home's three and the rest: the stored library, or — when none was ever made — the standard three at
    /// ``servings``' amounts. **Get-only**, a consequence like ``todaysLogs`` (rule `20-state`): change it through
    /// the five methods below. Reads ``servings`` too, so a view drawing the standard three redraws on an edit.
    var vessels: VesselLibrary {
        access(keyPath: \.vessels)
        access(keyPath: \.servings)
        return storedVessels ?? .standard(amounts: storedServings)
    }

    /// Adds a vessel of the user's own to *More vessels*; its id, or `nil` if refused — a tenth, or a name that
    /// cannot be one. The amount is clamped on the way in, as every vessel's is.
    @discardableResult
    func addVessel(glyph: VesselGlyph, name: String, amount: Int) -> String? {
        let id = UUID().uuidString
        guard let next = vessels.adding(glyph: glyph, name: name, amount: amount.clamped(to: 1...Self.maximumDailyIntake), id: id)
        else { return nil }
        apply(next)
        return id
    }

    /// Changes a vessel in place — for a standard one, its amount alone.
    func updateVessel(id: String, glyph: VesselGlyph, name: String?, amount: Int) {
        guard let next = vessels.updating(id: id, glyph: glyph, name: name, amount: amount.clamped(to: 1...Self.maximumDailyIntake))
        else { return }
        apply(next)
    }

    /// Deletes one of the user's vessels from *More vessels*. A standard vessel, or one on Home, stays.
    func deleteVessel(id: String) {
        guard let next = vessels.deleting(id: id) else { return }
        apply(next)
    }

    /// Puts `id` in Home's `slot`, trading places with the vessel there (D3: any vessel, the middle included).
    func putOnHome(id: String, slot: Int) {
        guard let next = vessels.puttingOnHome(id: id, slot: slot) else { return }
        apply(next)
    }

    /// Cup, Glass and Bottle back in their own places, every vessel kept — free for everyone (D5).
    func useStandardVessels() {
        apply(vessels.standardOnHome())
    }

    /// One library change. **The library first, then `Key.servings`** (D11): a crash between them leaves a stale
    /// `Key.servings` the app's next launch heals, never a vessel wearing another's amount. Then the widget
    /// doorbell and the wrist, once — and the reminders only when Home's middle glyph moved, so the app registers
    /// the reminder's button with its new icon (rule `80-notifications`). A change that changes nothing writes
    /// nothing, so a library that was never made is not made by one.
    private func apply(_ next: VesselLibrary) {
        let current = vessels
        guard next.isValid, next != current, let data = try? JSONEncoder().encode(next) else { return }
        withMutation(keyPath: \.vessels) {
            storedVessels = next
            defaults.set(data, forKey: Key.vessels)
        }
        if next.amounts != storedServings {
            withMutation(keyPath: \.servings) {
                storedServings = next.amounts
                defaults.set(next.amounts, forKey: Key.servings)
            }
        }
        reloadWidgets()
        publishWrist(defaults)
        if next.home[Self.usualSlot].glyph != current.home[Self.usualSlot].glyph {
            rescheduleRemindersNow()
        }
    }

    /// `true` once the user has chosen their own daily goal, so a first launch can show setup and
    /// every launch after it can skip straight to the app.
    ///
    /// Read-only on purpose: the flag is a consequence of ``saveDailyGoal(ml:)``, and letting it be
    /// set independently would allow "setup is complete" and "there is no goal" to be true at once.
    ///
    /// Note this cannot be inferred from the presence of ``Key/dailyGoal``. `init` materialises the
    /// resolved goal into the shared suite so a widget process never reads a missing key as zero,
    /// which means that key exists from the first launch whether or not anyone chose it.
    var isGoalSet: Bool {
        access(keyPath: \.isGoalSet)
        return storedIsGoalSet
    }

    /// Today's servings, newest first — the same rows ``fetchLogsForToday()`` returns, published
    /// so a view can observe them.
    ///
    /// ``fetchLogsForToday()`` reads the store directly and therefore calls no `access(keyPath:)`,
    /// so a `body` that reads it registers no dependency and never redraws. This is the observable
    /// face of those rows, republished by ``recomputeToday()`` — which already fetches exactly this
    /// array on every mutation, so publishing it costs no extra read.
    ///
    /// A SwiftData `@Query` would be the SwiftUI-shaped answer, and is not available here: a
    /// `ModelContext` reached from a view is the boundary rule `10-architecture` exists to hold.
    ///
    /// **There is deliberately no equality guard**, where ``currentWater`` and ``dailyGoal`` both
    /// carry one. ``WaterLog`` is a `@Model` class, so its `Hashable` conformance is by
    /// `persistentModelID`: the array after an *amount edit* compares equal to the array before it,
    /// and a guard would swallow precisely the change a history row most needs to see.
    /// `editingALogInvalidatesObserversOfTodaysLogs` is what keeps anyone from adding one.
    ///
    /// Read-only for the same reason ``isGoalSet`` is — it is a consequence of the logs, and a
    /// caller able to assign it could leave the rows and the total disagreeing.
    var todaysLogs: [WaterLog] {
        access(keyPath: \.todaysLogs)
        return storedTodaysLogs
    }

    /// The last ``historyWindow`` days, oldest first, today last.
    ///
    /// The observable channel a history screen reads. `allLogs()` fetched from a `body` would
    /// register no `access(keyPath:)`, so the screen would draw once and never redraw — the same
    /// trap ``todaysLogs`` exists to close, and the reason neither is a method.
    ///
    /// **This one carries an equality guard where ``todaysLogs`` deliberately does not**, and the
    /// difference is the element type rather than a change of mind. ``WaterLog`` is a `@Model`
    /// class hashed by `persistentModelID`, so the array after an *amount edit* compares equal to
    /// the array before it and a guard would swallow exactly the change the screen needs.
    /// ``DaySummary`` is a value compared by its fields, so an equal array genuinely means nothing
    /// moved — and ``refresh()`` runs on every foreground, where an unconditional mutation would
    /// redraw the card for nothing (the same reasoning as ``loadFromStore()``).
    ///
    /// Read-only, like ``todaysLogs`` and ``isGoalSet``: a consequence of the rows, never an input.
    var history: [DaySummary] {
        access(keyPath: \.history)
        return storedHistory
    }

    /// The window's servings by day ordinal, newest first within each day — what History lists for a
    /// day that is not today. A day with no servings has no key.
    ///
    /// **Published from the fetch ``history`` is summed from** (``republishHistory()``), so the list
    /// under a bar and the bar itself are one reading of the store — the reason ``recomputeToday()``
    /// publishes today's rows and total from one fetch.
    ///
    /// **No equality guard**, for ``todaysLogs``' reason: a `[WaterLog]` compares by
    /// `persistentModelID`, so the rows after an edit equal the rows before it.
    /// `retimingAServingWithinAPastDayRepublishesItsRows` fails if one is added. ``history`` keeps
    /// its guard, so the week card still does not redraw on every foreground.
    ///
    /// Empty wherever ``role`` does not draw history: the widget extension never builds it.
    /// Read-only, like ``todaysLogs`` — a consequence of the rows, never an input.
    var historyLogs: [Int: [WaterLog]] {
        access(keyPath: \.historyLogs)
        return storedHistoryLogs
    }

    /// How many days in a row the goal has been reached, today included once today reaches it.
    ///
    /// Derived, never stored: ``DaySummary/streak(of:goal:)`` over the rows, republished with the
    /// history and whenever the goal moves — every day is judged against the **current** goal,
    /// because no past goal is recorded. Days are bucketed from each serving's instant on this
    /// model's calendar, so a change of time zone can regroup them, as it does the week card. The
    /// days before today are counted once and kept in memory until one of them changes
    /// (``closedRun``); today's share is read afresh each time.
    ///
    /// **Equality-guarded**, like ``history``: an `Int` that did not move redraws nothing, and
    /// ``refresh()`` runs on every foreground. **A failed read leaves it as it stands** — an
    /// unreadable store is not a broken streak (rule `20-state`).
    ///
    /// It never leaves the app: not the widget's snapshot, not a notification, not the wrist's
    /// mirror. Zero wherever ``role`` does not draw history. Read-only — a consequence of the
    /// rows, never an input.
    var streak: Int {
        access(keyPath: \.streak)
        return storedStreak
    }

    /// The month History's Month view shows, or `nil` while none is asked for (``showMonth(_:)``).
    ///
    /// Derived, never stored: ``MonthHistory/make(rows:month:firstServing:goal:now:calendar:)`` over
    /// the rows, republished from every site that can change what it draws — a mutation, a refresh, the
    /// day turning, the goal moving — and only while a month is asked for, so a user who never opens
    /// it pays nothing (spec `2026-10-22-month-view-design.md` §3.7).
    ///
    /// **Equality-guarded**, like ``history``: a value that did not move redraws nothing, and
    /// ``refresh()`` runs on every foreground. **A failed read leaves it as it stands.** `nil` wherever
    /// ``role`` does not draw history. Read-only — a consequence of the rows, never an input.
    var month: MonthHistory? {
        access(keyPath: \.month)
        return storedMonth
    }

    /// The shown month's servings by day ordinal, newest first within each day — what History lists
    /// for a day the month has opened, read-only.
    ///
    /// **Published from the fetch ``month`` is worked out from**, as ``historyLogs`` is from
    /// ``history``'s. **No equality guard**, for ``historyLogs``' reason: a `[WaterLog]` compares by
    /// `persistentModelID`, so the rows after an edit equal the rows before it. Empty while no month is
    /// shown, and wherever ``role`` does not draw history.
    var monthLogs: [Int: [WaterLog]] {
        access(keyPath: \.monthLogs)
        return storedMonthLogs
    }

    /// The last finished week's insights, as History's Insights draws them, or `nil` while none is asked
    /// for (``showInsights(_:)``).
    ///
    /// Derived, never stored: ``WeekInsights/make(rows:request:firstServing:goal:now:calendar:)`` over the
    /// rows, republished from the sites that republish ``month`` — a mutation, a refresh, the day
    /// turning, the goal moving — and only while asked for (spec `2026-10-23-insights-design.md` §3.6).
    /// Not from the `servings` setter: the suggestion's vessel is chosen when drawn.
    ///
    /// **Equality-guarded**, like ``month``. **A failed read leaves it as it stands.** `nil` wherever
    /// ``role`` does not draw history. Read-only — a consequence of the rows, never an input.
    var insights: WeekInsights? {
        access(keyPath: \.insights)
        return storedInsights
    }

    /// The ordinal of the 1st of this month, on this model's clock and calendar — what History asks for
    /// when Month is chosen. Worked out on read and stored nowhere.
    var thisMonth: Int {
        MonthHistory.firstDay(ofMonthHolding: now(), in: calendar)
    }

    /// Whether the user wants a nudge every two hours between 09:00 and 21:00.
    ///
    /// Settable, unlike ``isGoalSet`` — this one genuinely is a preference rather than a consequence
    /// — but it carries the same write-through and equality guard as ``currentWater`` and
    /// ``dailyGoal``, so a no-op write neither invalidates observers nor re-plans the day.
    ///
    /// Changing it re-plans immediately, in both directions. Switching reminders **off** has to
    /// clear the schedule, not merely stop adding to it: notifications already filed with the system
    /// would otherwise keep arriving for days after the toggle said no (rule `80-notifications`).
    ///
    /// ``refresh()`` re-reads it, as it does ``servings`` and ``language``. Only the app writes it,
    /// but the widget extension's instance can outlive the write, and that instance's plan is what
    /// `AddWaterIntent` files.
    var remindersEnabled: Bool {
        get {
            access(keyPath: \.remindersEnabled)
            return storedRemindersEnabled
        }
        set {
            guard newValue != storedRemindersEnabled else { return }
            withMutation(keyPath: \.remindersEnabled) {
                storedRemindersEnabled = newValue
                defaults.set(newValue, forKey: Key.remindersEnabled)
            }
            rescheduleRemindersNow()
        }
    }

    /// Whether servings are copied to Apple Health — Settings' *Apple Health* switch (spec
    /// `2026-10-29-apple-health-design.md`). A preference like ``remindersEnabled``, and quieter: it rings
    /// no widget doorbell, re-plans no reminder and reaches no watch, because none of them draws it.
    /// `HealthMirror`, app-only, is the one thing that acts on it, and the one thing that sets it — after
    /// asking Health.
    var healthEnabled: Bool {
        get {
            access(keyPath: \.healthEnabled)
            return storedHealthEnabled
        }
        set {
            guard newValue != storedHealthEnabled else { return }
            withMutation(keyPath: \.healthEnabled) {
                storedHealthEnabled = newValue
                defaults.set(newValue, forKey: Key.healthEnabled)
            }
        }
    }

    /// Whether today stands on the Lock Screen and in the Dynamic Island — Settings' *Live Activity* switch (spec
    /// `2026-11-27-live-activity-design.md` D9). A preference like ``healthEnabled``, and as quiet: it rings no widget
    /// doorbell, re-plans no reminder and reaches no watch, because none of them draws it. `LiveWater`, app-only, is
    /// the one thing that acts on it, and the one thing that sets it — after asking iOS.
    var liveActivityEnabled: Bool {
        get {
            access(keyPath: \.liveActivityEnabled)
            return storedLiveActivityEnabled
        }
        set {
            guard newValue != storedLiveActivityEnabled else { return }
            withMutation(keyPath: \.liveActivityEnabled) {
                storedLiveActivityEnabled = newValue
                defaults.set(newValue, forKey: Key.liveActivity)
            }
        }
    }

    /// The hours reminders fall on — set B's schedule, or the standard one (spec
    /// `2026-10-30-coaching-design.md`). A preference like ``remindersEnabled``, with its write-through and
    /// equality guard, and it re-plans at once; it rings no widget doorbell and reaches no watch, because
    /// neither draws it. ``ReminderPlan/Schedule/standard`` is the key's **absence**.
    ///
    /// **It knows nothing of Premium.** Settings decides who may change it; what is stored keeps working after
    /// a lapse (D2), so no Premium bit has to reach the widget extension, which plans from this too.
    var reminderSchedule: ReminderPlan.Schedule {
        get {
            access(keyPath: \.reminderSchedule)
            return storedReminderSchedule
        }
        set {
            guard newValue != storedReminderSchedule else { return }
            withMutation(keyPath: \.reminderSchedule) {
                storedReminderSchedule = newValue
                if newValue == .standard {
                    defaults.removeObject(forKey: Key.reminderSchedule)
                } else {
                    defaults.set(newValue.stored, forKey: Key.reminderSchedule)
                }
            }
            rescheduleRemindersNow()
        }
    }

    /// Set B's *Only when behind*: today's slots whose share is already drunk are dropped
    /// (``ReminderPlan/slots(enabled:currentWater:dailyGoal:lastDrink:now:calendar:schedule:onlyWhenBehind:horizonDays:)``).
    /// ``reminderSchedule``'s shape, for its reasons.
    var onlyWhenBehind: Bool {
        get {
            access(keyPath: \.onlyWhenBehind)
            return storedOnlyWhenBehind
        }
        set {
            guard newValue != storedOnlyWhenBehind else { return }
            withMutation(keyPath: \.onlyWhenBehind) {
                storedOnlyWhenBehind = newValue
                defaults.set(newValue, forKey: Key.onlyWhenBehind)
            }
            rescheduleRemindersNow()
        }
    }

    /// Caffeine's daily limit and how strong the user's coffee and tea are (spec `2026-11-28-caffeine-design.md`
    /// §4). A preference with ``reminderSchedule``'s write-through and equality guard, and quieter still: a limit or a
    /// strength moves no reminder, and nothing outside the app draws it, so it rings no doorbell, re-plans nothing
    /// and reaches no watch. ``Caffeine/standard`` is the key's **absence**.
    ///
    /// **It knows nothing of Premium**, as set B's settings do not: Settings decides who may change it.
    var caffeine: Caffeine {
        get {
            access(keyPath: \.caffeine)
            return storedCaffeine
        }
        set {
            guard newValue != storedCaffeine else { return }
            withMutation(keyPath: \.caffeine) {
                storedCaffeine = newValue
                if newValue == .standard {
                    defaults.removeObject(forKey: Key.caffeine)
                } else {
                    defaults.set(newValue.stored, forKey: Key.caffeine)
                }
            }
        }
    }

    /// The caffeine cut-off's hour, or `nil` while it is off — a second kind of reminder, planted beside the water
    /// grid (``ReminderPlan/slots(enabled:currentWater:dailyGoal:lastDrink:now:calendar:schedule:onlyWhenBehind:caffeineCutoff:horizonDays:)``).
    /// ``reminderSchedule``'s shape, for its reasons: it re-plans at once, and its absence is *off*. An hour outside
    /// ``Caffeine/cutoffHours`` is refused rather than clamped: it was never on the menu.
    var caffeineCutoff: Int? {
        get {
            access(keyPath: \.caffeineCutoff)
            return storedCaffeineCutoff
        }
        set {
            let hour = newValue.flatMap { Caffeine.cutoffHours.contains($0) ? $0 : nil }
            guard hour != storedCaffeineCutoff else { return }
            withMutation(keyPath: \.caffeineCutoff) {
                storedCaffeineCutoff = hour
                if let hour {
                    defaults.set(hour, forKey: Key.caffeineCutoff)
                } else {
                    defaults.removeObject(forKey: Key.caffeineCutoff)
                }
            }
            rescheduleRemindersNow()
        }
    }

    /// Today's caffeine, in milligrams: today's coffee and tea at the stored strengths (spec
    /// `2026-11-28-caffeine-design.md` D1). Computed on read, like ``remaining``, and stored nowhere — a change of
    /// strength reads the day again.
    var caffeineToday: Int {
        caffeine(in: todaysLogs)
    }

    /// A day's caffeine, in milligrams, by its day ordinal: today's from ``todaysLogs``, a past day's from
    /// ``historyLogs`` — the rows History lists for it, so its line is the sum of its rows. A day the window does not
    /// hold, or one with no coffee or tea, has none.
    func caffeine(onDay ordinal: Int) -> Int {
        if ordinal == dayOrdinal(for: now()) { return caffeineToday }
        return caffeine(in: historyLogs[ordinal] ?? [])
    }

    /// The rows' caffeine at the stored strengths. Reads ``caffeine`` through its getter, so a view drawing the
    /// figure redraws when a strength changes.
    private func caffeine(in logs: [WaterLog]) -> Int {
        caffeine.total(of: logs.map { (amount: $0.amount, drink: $0.drink) })
    }

    /// The language every string in the product is resolved through.
    ///
    /// A preference, like ``remindersEnabled`` — settable, write-through, equality-guarded, and
    /// **never materialised**: ``AppLanguage/system`` is the *absence* of the key, so "follow the
    /// device" cannot be stored as a value (rule `25-shared-storage`).
    ///
    /// **It rings the widget doorbell**, which ``remindersEnabled`` does not. The widget draws
    /// localised strings of its own, and a timeline it has already built would otherwise keep the
    /// old language until something else happened to change.
    ///
    /// **It also publishes to the wrist**, which ``remindersEnabled`` again does not — unlike a
    /// reminder, `languageCode` is a field on the wire protocol (`WristMirror.languageCode`), so a
    /// language change is state the watch has to hear about too, the same way `currentWater`,
    /// `dailyGoal` and `servings` already do on their own setters below.
    ///
    /// **And it re-plans the reminders** — not because the plan moves, since a language moves no
    /// slot, but because every pending reminder is in the words of the language it was filed in. The
    /// re-plan's queued operation registers the button in the new language, and its reconcile files
    /// each reminder again in it (`NotificationManager.reconcile`, spec 2026-10-15 §3.7).
    var language: AppLanguage {
        get {
            access(keyPath: \.language)
            return storedLanguage
        }
        set {
            guard newValue != storedLanguage else { return }
            withMutation(keyPath: \.language) {
                storedLanguage = newValue
                if let code = newValue.code {
                    defaults.set(code, forKey: Key.language)
                } else {
                    // Removed, not set to a sentinel: the absence *is* the state.
                    defaults.removeObject(forKey: Key.language)
                }
            }
            reloadWidgets()
            publishWrist(defaults)
            // Every pending reminder is in the old language: the re-plan registers the button in the
            // new one and files the reminders again in it (rule `80-notifications`). It moves no slot.
            rescheduleRemindersNow()
        }
    }

    /// The theme every root draws in (spec `2026-11-22-set-c-design.md` §3.5).
    ///
    /// Written through like ``language``: the code, or the key removed for Aurora. It rings the widget doorbell — the
    /// Home Screen and week widgets draw it — and publishes to the wrist, whose app draws it too. **It reschedules
    /// nothing**: a theme moves no reminder and changes no reminder's words. It knows nothing of Premium: Settings
    /// decides who may change it, and what is stored keeps drawing after a lapse (D5).
    var theme: AppTheme {
        get {
            access(keyPath: \.theme)
            return storedTheme
        }
        set {
            guard newValue != storedTheme else { return }
            withMutation(keyPath: \.theme) {
                storedTheme = newValue
                if let code = newValue.code {
                    defaults.set(code, forKey: Key.theme)
                } else {
                    defaults.removeObject(forKey: Key.theme)
                }
            }
            reloadWidgets()
            publishWrist(defaults)
        }
    }

    /// The unit every volume is drawn and spoken in (spec `2026-12-15-release-1-7-design.md` §3.1): the user's choice,
    /// or the device's measurement system's while there is none — fluid ounces in a US region, millilitres elsewhere.
    ///
    /// Written through like ``theme``, except that **either choice writes its code**: the key is absent only until the
    /// user first chooses, and a choice must not follow the region after it. It rings the widget doorbell — every widget
    /// draws a figure — and publishes to the wrist, whose screen and faces draw one; the Live Activity follows through
    /// `LiveWater`'s observation. **It reschedules nothing**: no reminder carries a figure. It knows nothing of Premium.
    var volumeUnit: VolumeUnit {
        get {
            access(keyPath: \.volumeUnit)
            return storedVolumeUnit ?? VolumeUnit(measurementSystem: measurementSystem())
        }
        set {
            guard newValue != storedVolumeUnit else { return }
            withMutation(keyPath: \.volumeUnit) {
                storedVolumeUnit = newValue
                defaults.set(newValue.code, forKey: Key.volumeUnit)
            }
            reloadWidgets()
            publishWrist(defaults)
        }
    }

    /// Fraction of the goal reached today, clamped to `0...1`.
    ///
    /// Safe to hand straight to `ProgressView(value:)` or `Gauge`.
    var progress: Double {
        progressUnclamped.clamped(to: 0...1)
    }

    /// Fraction of the goal reached today, *not* clamped — `1.5` means 150% of the goal.
    ///
    /// Use this to celebrate overachievement; use ``progress`` to draw a bar.
    var progressUnclamped: Double {
        let goal = dailyGoal
        guard goal > 0 else { return 0 }
        return Double(currentWater) / Double(goal)
    }

    /// Millilitres still to drink today — zero once the goal is met, never negative.
    var remaining: Int {
        max(0, dailyGoal - currentWater)
    }

    /// Whether today's water has reached the goal. The one spelling of "reached" a view reads;
    /// ``ReminderPlan`` makes the same comparison to silence the rest of the day.
    var hasReachedGoal: Bool {
        currentWater >= dailyGoal
    }

    /// When the user last drank today, or `nil` before the day's first serving.
    ///
    /// Never later than now: a watch pour carries the watch's own clock, and one stamped ahead of
    /// this one would otherwise be drawn as a drink that has not happened yet.
    var lastDrink: Date? {
        todaysLogs.lazy.map(\.timestamp).max().map { min($0, now()) }
    }

    /// The next reminder still planned for **today**, or `nil` — reminders off, the goal reached,
    /// or the day's last slot behind us. Tomorrow's 09:00 is planned too, and is not "next" on a
    /// screen headed *Today*.
    ///
    /// **The planned time, not a delivery promise**: iOS may hold a reminder for the Notification
    /// Summary, which Settings discloses (rule `80-notifications`).
    ///
    /// It is the first slot of the plan ``currentReminderSlots()`` files, cut to today, so the
    /// line a screen draws and the request iOS holds cannot disagree. The seven `access` calls
    /// are what make a view that reads this redraw: the plan is computed from stored values, which
    /// register nothing by themselves. Since caffeine (spec `2026-11-28-caffeine-design.md` §5), the
    /// next reminder may be the cut-off: it is the next one iOS holds.
    var nextReminder: Date? {
        access(keyPath: \.remindersEnabled)
        access(keyPath: \.currentWater)
        access(keyPath: \.dailyGoal)
        access(keyPath: \.todaysLogs)
        access(keyPath: \.reminderSchedule)
        access(keyPath: \.onlyWhenBehind)
        access(keyPath: \.caffeineCutoff)
        return reminderSlots(horizonDays: 0).first?.fireDate
    }

    /// Where today's water stands against set B's pace — ``ReminderPlan/pace(water:goal:schedule:now:calendar:)``
    /// over the stored schedule — or `nil` while nothing is due, once the goal is met, and from the last
    /// reminder hour on, when *behind* would only repeat *to go*. Computed on read and
    /// stored nowhere, like ``remaining``; Home draws it for Premium alone, re-reading it every minute,
    /// because a share falls due on the hour.
    var pace: ReminderPlan.Pace? {
        ReminderPlan.pace(water: currentWater, goal: dailyGoal, schedule: reminderSchedule, now: now(), calendar: calendar)
    }

    /// `true` when the App Group container is reachable, meaning state is genuinely shared
    /// with extensions. `false` means the App Groups capability has not been added yet and
    /// this process is reading and writing its own private `UserDefaults.standard`.
    nonisolated static var isSharedStorageAvailable: Bool { appGroupContainerExists }

    // MARK: - Life cycle

    /// - Parameters:
    ///   - defaults: The store to persist into. Defaults to the App Group suite.
    ///   - calendar: Decides when "today" ends. Defaults to the user's local Gregorian day.
    ///   - now: The clock. Injectable so the daily rollover is testable without waiting a day.
    ///   - measurementSystem: The device's, which decides the unit while the user has chosen none. Injectable as the
    ///     clock is, so a test does not depend on the simulator's region.
    ///   - reloadWidgets: Called after every mutation to nudge WidgetKit.
    @available(watchOS, unavailable, message: "The watch is not a writer of the phone's stores.")
    init(
        defaults: UserDefaults = DataManager.sharedDefaults,
        modelContainer: ModelContainer = DataManager.sharedModelContainer,
        calendar: Calendar = .waterBuddyDay,
        now: @escaping () -> Date = Date.init,
        measurementSystem: @escaping () -> Locale.MeasurementSystem = { Locale.current.measurementSystem },
        reloadWidgets: @escaping () -> Void = DataManager.requestWidgetReload,
        rescheduleReminders: @escaping ([ReminderPlan.Slot]) -> Void = DataManager.requestReminderReschedule,
        publishWrist: @escaping (UserDefaults) -> Void = DataManager.requestWristPublish
    ) {
        self.defaults = defaults
        self.modelContext = ModelContext(modelContainer)
        self.calendar = calendar
        self.now = now
        self.measurementSystem = measurementSystem
        self.reloadWidgets = reloadWidgets
        self.rescheduleReminders = rescheduleReminders
        self.publishWrist = publishWrist

        storedRemindersEnabled = defaults.bool(forKey: Key.remindersEnabled)
        storedHealthEnabled = defaults.bool(forKey: Key.healthEnabled)
        storedLiveActivityEnabled = defaults.bool(forKey: Key.liveActivity)
        storedReminderSchedule = Self.resolveReminderSchedule(in: defaults)
        storedOnlyWhenBehind = defaults.bool(forKey: Key.onlyWhenBehind)
        storedCaffeine = Self.resolveCaffeine(in: defaults)
        storedCaffeineCutoff = Self.resolveCaffeineCutoff(in: defaults)
        storedLanguage = Self.resolveLanguage(in: defaults)
        storedTheme = Self.resolveTheme(in: defaults)
        storedVolumeUnit = VolumeUnit(code: defaults.string(forKey: Key.volumeUnit))
        storedServings = Self.resolveServings(in: defaults)
        storedVessels = Self.resolveVessels(in: defaults)
        // A crash between a library change's two writes is healed here, by the app alone (§3.6).
        if let healed = Self.healedServings(library: storedVessels, servings: storedServings, role: Self.role) {
            storedServings = healed
            defaults.set(healed, forKey: Key.servings)
        }
        storedDailyGoal = Self.resolveDailyGoal(in: defaults)
        storedIsGoalSet = Self.resolveIsGoalSet(in: defaults, goal: storedDailyGoal)
        storedCurrentWater = defaults.integer(forKey: Key.currentWater).clamped(to: 0...Self.maximumDailyIntake)

        // Materialise the resolved goal so a widget process never reads a missing — or
        // corrupt — key as 0. Only from the app: this write exists *for* the extensions, and an
        // extension doing it to itself would put a key in the group that the one-shot migration
        // then mistakes for state the app already wrote — see `migrateFromStandardIfNeeded`.
        if Self.role.ownsSharedStorage, defaults.object(forKey: Key.dailyGoal) as? Int != storedDailyGoal {
            defaults.set(storedDailyGoal, forKey: Key.dailyGoal)
        }

        resetIfNeeded()
        seedFromCachedTotalIfNeeded()
        recomputeTodayAndTheWeek()
        startObservingDayChanges()
        rescheduleRemindersNow()
    }

    deinit {
        let center = NotificationCenter.default
        for observer in dayChangeObservers {
            center.removeObserver(observer)
        }
    }

    // MARK: - Logging water

    /// Logs `amount` millilitres against today's total.
    ///
    /// Re-reads the store and rolls the day over first, so water tapped in after midnight lands
    /// on the new day rather than topping up yesterday. Non-positive amounts are ignored — use
    /// ``removeWater(amount:)`` to take water back off.
    ///
    /// The re-read is what makes this safe to call from more than one process. `currentWater`'s
    /// getter returns this instance's cached figure, so an instance that has been sitting idle —
    /// a widget extension WidgetKit last woke an hour ago, or the app left open while a Shortcut
    /// logged a glass — would otherwise compute `staleTotal + amount` and write that straight over
    /// a newer figure, quietly losing the other process's serving.
    func addWater(amount: Int) {
        addLog(amount: amount)
    }

    /// Takes `amount` millilitres back off today's total, never going below zero.
    ///
    /// Re-reads the store first, for the reason given on ``addWater(amount:)``.
    func removeWater(amount: Int) {
        guard amount > 0 else { return }
        // The save below republishes the shown month; the re-read leaves it.
        refresh(republishingMonth: false)

        // Today's total is derived from the logs now, so subtracting from the cached figure
        // would be undone by the next recompute. Take the water off the servings themselves,
        // newest first: delete each one the removal swallows whole, and shrink the one it only
        // partly covers. That is what "take water back off" means once water has provenance.
        var remaining = amount
        for log in fetchLogsForToday() where remaining > 0 {
            if log.amount <= remaining {
                remaining -= log.amount
                modelContext.delete(log)
            } else {
                log.amount -= remaining
                remaining = 0
            }
        }
        saveAndRecompute()
    }

    // MARK: - The log

    /// Records a serving of `amount` millilitres, at `date`.
    ///
    /// This is the only way water enters the product. ``addWater(amount:)`` is a synonym kept so
    /// the callers that log the standard serving did not have to change when the store did.
    /// `AddWaterIntent` and `LogServingIntent` are the two left: `HomeView`'s row offers three vessels
    /// and calls this method directly, because "add the standard serving" stopped being what its
    /// buttons do.
    ///
    /// Re-reads the store and rolls the day over first, for the reason on ``addWater(amount:)``:
    /// two processes hold their own instance, and an idle one would otherwise recompute a total
    /// from a stale figure. Non-positive amounts are ignored in both directions — use
    /// ``deleteLog(_:)`` to take a serving back off.
    ///
    /// `drink` is water unless Home's row or History's sheet chose another; every one-tap door logs water
    /// (spec `2026-11-27-other-drinks-design.md` R4), and every drink counts in full (R2).
    ///
    /// - Returns: the id of the row it inserted, or `nil` for a refused amount. `HomeView` is the
    ///   one caller that keeps it — it is what ``undoLog(id:)`` takes back — and every other
    ///   caller discards it.
    @discardableResult
    func addLog(amount: Int, at date: Date? = nil, drink: Drink = .water) -> UUID? {
        guard amount > 0 else { return nil }
        // The save below republishes the shown month; the re-read leaves it.
        refresh(republishingMonth: false)

        let log = WaterLog(amount: amount, timestamp: date ?? now(), drink: drink)
        modelContext.insert(log)
        forgetClosedRunIfNotToday(log.timestamp)
        saveAndRecompute()
        return log.id
    }

    #if canImport(WatchConnectivity)
    /// Folds pours received from the watch into the ledger.
    ///
    /// The guard is a **conjunction**, and each half closes a hole the other leaves open
    /// (`docs/superpowers/specs/2026-08-31-waterbuddy-watchos-design.md` §4):
    /// - Without the applied ledger, an ordinary swipe-to-delete un-acks a pour still in the
    ///   watch's outbox; the resend finds nothing and re-inserts it. The deletion undoes itself.
    /// - Without a full-history existence check, a resend past the ledger's own day-bucket inserts
    ///   a **second** `WaterLog` with the same id — legal, since `WaterLog.id` is deliberately not
    ///   `@Attribute(.unique)` (two processes insert here) — and the serving counts twice, forever.
    ///
    /// The ledger is keyed by **the pour's own day**, not "today": its job is "was this specific
    /// pour already applied", which does not depend on what day it happens to be on the phone right
    /// now.
    ///
    /// - Returns: how many pours were actually folded. `0` — the expected steady state once the
    ///   watch's outbox and this ledger agree — writes nothing and rings no doorbell.
    @discardableResult
    func ingest(_ pours: [WristPour]) -> Int {
        refresh()

        // Both halves of the conjunction guard must **decline the whole batch** on a failed read,
        // never collapse "could not read" into "empty" (rule `20-state`, `fetch(_:)`'s own DocC).
        // Falling back to `[:]` on a ledger-decode failure, or to `[]` on a failed existence read
        // (`allLogs()`'s own `?? []`, which this deliberately bypasses in favour of `fetch(nil)`
        // directly), would let a re-sent pour insert a permanent duplicate the moment the store
        // degrades: with both halves reading as empty, `existingIds` and the ledger would both
        // wave every incoming id through. Declining here costs nothing real: the watch's own copy
        // is untouched and simply stays in its outbox for the next attempt.
        guard let appliedLedgerOnDisk = readAppliedLedger(), let existingLogs = fetch(nil) else { return 0 }

        var appliedByDay = appliedLedgerOnDisk
        let existingIds = Set(existingLogs.map(\.id))
        var foldedCount = 0
        // Which days this **pass** actually inserted into, as opposed to a day the ledger already
        // held from an earlier write — see the cutoff computation below for why the distinction
        // matters.
        var foldedDaysThisPass: Set<Int> = []

        for pour in pours where pour.amount > 0 && pour.amount <= Self.maximumDailyIntake {
            let day = Self.dayOrdinal(for: pour.at, in: calendar)
            guard !(appliedByDay[day]?.contains(pour.id) ?? false),
                  !existingIds.contains(pour.id) else { continue }
            modelContext.insert(WaterLog(id: pour.id, amount: pour.amount, timestamp: pour.at))
            appliedByDay[day, default: []].insert(pour.id)
            foldedDaysThisPass.insert(day)
            foldedCount += 1
        }

        guard foldedCount > 0 else { return 0 }

        // A watch that was out of reach overnight delivers yesterday's pours today.
        if foldedDaysThisPass.contains(where: { $0 != dayOrdinal(for: now()) }) { closedRun = nil }

        // The ledger is written only **after** a successful save, never before. A crash or a save
        // failure between the two previously left ids marked applied with no `WaterLog` row behind
        // them — every future resend of the same ids was then blocked by the ledger, with nothing
        // for `existingIds` to find either, and the user's watch-authored water was lost silently
        // and irrecoverably. `saveAndRecompute()` reports whether the save actually succeeded; on
        // `false` this declines exactly like a failed read above, leaving the ledger untouched so a
        // resend once the store recovers still folds the pour.
        guard saveAndRecompute() else { return 0 }

        // Calendar-space subtraction, not ordinal arithmetic: `dayOrdinal` is a mixed-radix
        // `year*10_000 + month*100 + day` encoding, and subtracting a plain day count from it
        // borrows incorrectly across the month/day radix the moment the count exceeds a month's
        // length — which 90 always does.
        let cutoffDate = calendar.date(byAdding: .day, value: -Self.appliedLedgerRetentionDays, to: now()) ?? now()
        let normalCutoff = Self.dayOrdinal(for: cutoffDate, in: calendar)
        // A pour whose own day already precedes the 90-day retention window (a watch that was
        // offline a long time, or a system-daemon-held `transferUserInfo` delivered late) must not
        // be trimmed by the **same write** that just folded it — that would leave it protected only
        // by the full-history existence check, which is exactly what `deleteLog(_:)` removes,
        // reopening the resurrection hole this ledger exists to close. Extending the floor back to
        // the oldest day actually folded *this pass* — never to a pre-existing ledger day the
        // ledger already held, which is free to age out on schedule — costs nothing in the ordinary
        // case: `foldedDaysThisPass` is almost always within the window already, so `min` leaves
        // `normalCutoff` unchanged.
        let cutoff = min(normalCutoff, foldedDaysThisPass.min() ?? normalCutoff)
        Self.writeAppliedLedger(appliedByDay, to: defaults, keepingDaysSince: cutoff)
        return foldedCount
    }

    /// How many days of the applied ledger to keep. Unbounded growth is bounded because every
    /// day's array only ever holds the ids the watch resent while offline for that long — but a
    /// number here is still safer than none, matching the spirit of the wire protocol's own
    /// construction bounds (`WristBatch.maximumPoursPerChunk`, `WristMirror.maximumAckedIds`).
    ///
    /// Apple Health's recent pass reaches back the same span (`HealthPlan.recentDays`): the latest a
    /// watch pour can still arrive and be applied.
    nonisolated static let appliedLedgerRetentionDays = 90

    /// `nonisolated static`, not a private instance method, so `requestWristPublish(from:)` —
    /// which composes a `WristMirror`'s `acked` list — can read the same ledger from a context that
    /// holds no `DataManager` instance, exactly as `WaterSnapshot.snapshot(defaults:calendar:now:)`
    /// reads `currentWater` without one.
    ///
    /// Returns `nil` when the ledger could not be read — which is **not** the same as "no pours
    /// applied yet". A missing key legitimately means an empty ledger (a fresh install, or a
    /// device that has never folded a wrist pour); data *present but undecodable* means the read
    /// failed, and `ingest(_:)` must treat that failure exactly as `fetch(_:)`'s own `nil` is
    /// treated — decline the batch rather than fold it against a ledger it never actually
    /// confirmed was empty (rule `20-state`). An earlier version returned `[:]` on either cause,
    /// which is indistinguishable from "nothing has ever been applied" to a caller deciding
    /// whether to insert — exactly the failed-read-as-data-loss shape `fetch(_:)`'s own DocC warns
    /// against, one layer up.
    nonisolated static func readAppliedLedger(from defaults: UserDefaults) -> [Int: Set<UUID>]? {
        guard let data = defaults.data(forKey: Key.wristApplied) else { return [:] }
        guard let raw = try? JSONDecoder().decode([Int: [UUID]].self, from: data) else { return nil }
        return raw.mapValues(Set.init)
    }

    private func readAppliedLedger() -> [Int: Set<UUID>]? {
        Self.readAppliedLedger(from: defaults)
    }

    nonisolated private static func writeAppliedLedger(
        _ ledger: [Int: Set<UUID>], to defaults: UserDefaults, keepingDaysSince cutoff: Int
    ) {
        let trimmed = ledger.filter { $0.key >= cutoff }
        let raw = trimmed.mapValues(Array.init)
        guard let data = try? JSONEncoder().encode(raw) else { return }
        defaults.set(data, forKey: Key.wristApplied)
    }
    #endif

    /// Today's servings, newest first.
    ///
    /// "Today" is the half-open interval `[startOfToday, nextDayBoundary)` derived from
    /// ``calendar`` — the *same* calendar the `yyyyMMdd` ordinal uses, so the log view and the
    /// rollover can never disagree about which day a serving belongs to (rule `30-rollover`).
    func fetchLogsForToday() -> [WaterLog] {
        readTodaysLogs() ?? []
    }

    /// Today's servings, or `nil` if the store could not be read. ``fetchLogsForToday()`` flattens
    /// that to `[]` for callers that only want to display rows; ``recomputeToday()`` must not.
    ///
    /// Named for the read rather than for the rows because ``todaysLogs`` — the published,
    /// observable array — is the thing callers usually want, and two members cannot share a name.
    private func readTodaysLogs() -> [WaterLog]? {
        // One clock read, not two. The bounds were previously derived from two separate `now()`
        // calls, which is a window that can straddle midnight between its own ends.
        let instant = now()
        return readLogs(
            from: calendar.startOfDay(for: instant),
            to: Self.nextDayBoundary(after: instant, calendar: calendar)
        )
    }

    /// Rows in the half-open interval `[start, end)`, or `nil` when the store could not be read.
    ///
    /// The one predicate shape in this product, shared with ``readTodaysLogs()`` so there is never
    /// a second spelling of "a day". Half-open at the top for the reason rule `30-rollover` gives:
    /// a closed upper bound double-counts the instant of midnight into both days.
    ///
    /// Routed through ``fetch(_:)`` so the nil-on-failure contract comes for free — a caller that
    /// persists or publishes a derived figure must honour it rather than flattening with `?? []`.
    private func readLogs(from start: Date, to end: Date) -> [WaterLog]? {
        fetch(
            #Predicate<WaterLog> { $0.timestamp >= start && $0.timestamp < end }
        )
    }

    /// Every serving ever recorded, newest first. The rollover no longer destroys history, so
    /// this is the whole of it.
    func allLogs() -> [WaterLog] {
        fetch(nil) ?? []
    }

    /// The servings from `start` on — every serving for `nil` — newest first, as ``allLogs()``; and
    /// **`nil` when the store cannot be read**, never `[]`. Apple Health's mirror deletes every sample whose
    /// serving is not among these, so a failed read handed over as nothing would empty Health of the user's
    /// water (rule `20-state`). A read: it publishes nothing and writes neither store.
    func logs(since start: Date?) -> [WaterLog]? {
        guard let start else { return fetch(nil) }
        return fetch(#Predicate<WaterLog> { $0.timestamp >= start })
    }

    /// Removes a serving and recomputes today's total.
    func deleteLog(_ log: WaterLog) {
        forgetClosedRunIfNotToday(log.timestamp)
        modelContext.delete(log)
        saveAndRecompute()
    }

    /// Takes back one serving, by the id ``addLog(amount:at:)`` returned for it.
    ///
    /// For Home's *Undo*, which holds an id and not a row: a ``WaterLog`` may sit in a view's
    /// state only as a sheet's selection (rule `50-views`). The row is looked up among
    /// **today's**, read fresh — an Undo that outlived midnight names yesterday's water, and
    /// yesterday is history. It goes through ``deleteLog(_:)``, so the total, the widget and the
    /// reminder plan follow as they do for any delete.
    ///
    /// Does nothing when the row is gone, or when today's rows cannot be read: a failed read is
    /// not "no such row", and nothing is derived from one (rule `20-state`).
    func undoLog(id: UUID) {
        guard let log = readTodaysLogs()?.first(where: { $0.id == id }) else { return }
        deleteLog(log)
    }

    /// Corrects a serving's amount, its time, or both, in one save.
    ///
    /// Non-positive amounts are ignored rather than deleting the row: "set this to zero" and
    /// "remove this" are different intentions, and ``deleteLog(_:)`` is the one that means remove.
    /// A refused amount refuses the **whole** edit — a new time applied while its amount was turned
    /// away would be half an edit nobody confirmed.
    ///
    /// `timestamp` is `nil` to keep the serving's time. Any instant is accepted, as
    /// ``addLog(amount:at:)`` accepts one: the store's floor is against corruption, not a menu. What
    /// the History sheet *offers* is ``correctionRange()``.
    ///
    /// One call for both halves, so the sheet's *Save* stays one call into the model (rule
    /// `50-views`). Moving a serving across midnight moves its water between two days, and
    /// ``saveAndRecompute()`` follows it: today's total is re-derived — ringing the widget doorbell
    /// and publishing to the wrist only if it moved — and the bars and both days' rows republish.
    /// Like ``deleteLog(_:)``, this addresses the row by identity rather than computing from a total,
    /// so it does not ``refresh()`` first (rule `30-rollover`).
    ///
    /// `drink` is `nil` to keep the serving's drink. An edit that changes the drink alone is a real edit —
    /// saved, recomputed and announced like any other — and one that changes nothing still saves nothing
    /// (spec `2026-11-27-other-drinks-design.md` §3.3).
    func updateLog(_ log: WaterLog, newAmount: Int, timestamp: Date? = nil, drink: Drink? = nil) {
        let newTimestamp = timestamp ?? log.timestamp
        let newDrink = drink ?? log.drink
        guard newAmount > 0,
              newAmount != log.amount || newTimestamp != log.timestamp || newDrink != log.drink
        else { return }
        // The day it leaves and the day it lands on.
        forgetClosedRunIfNotToday(log.timestamp, newTimestamp)
        log.amount = newAmount
        log.timestamp = newTimestamp
        log.drink = newDrink
        saveAndRecompute()
    }

    /// The instants the History sheet offers a serving's time from: the start of the first day
    /// ``history`` shows, up to now.
    ///
    /// On the model rather than on the screen — where `HistoryView.servingRange` lives as a
    /// `static let` — because it moves with the clock and is bounded by the window the model owns,
    /// the same reason ``historyWindow`` is declared here. It is an offer, not a floor: the store
    /// accepts any instant. A serving dated before the window would vanish from view the moment it
    /// was saved, and one dated after now would be counted before it happened.
    func correctionRange() -> ClosedRange<Date> {
        let instant = now()
        let opening = Self.historyWindowStart(endingOn: instant, calendar: calendar) ?? calendar.startOfDay(for: instant)
        return opening...instant
    }

    /// Where the History sheet's wheel opens when a serving is added to the day `ordinal`: that day
    /// at the current time of day — or now, for today (`nil`, as `HistoryView` spells it) and for a
    /// day outside the window.
    ///
    /// Stepped back a calendar day at a time with `date(byAdding: .day,…)`, which keeps the wall-clock
    /// time, never 86,400 seconds at a time (rule `30-rollover`). A time a daylight-saving change
    /// skipped resolves the calendar's way and still lands on the chosen day —
    /// `theSuggestionLandsOnTheChosenDayAcrossTheStartOfDaylightTime`.
    func suggestedTime(onDay ordinal: Int?) -> Date {
        let instant = now()
        guard let ordinal else { return instant }
        for offset in 0..<Self.historyWindow {
            guard let candidate = calendar.date(byAdding: .day, value: -offset, to: instant) else { continue }
            if dayOrdinal(for: candidate) == ordinal { return candidate }
        }
        return instant
    }

    /// Where `instant` falls in its own local day — `0` at the midnight that opens it, `1` at the
    /// one that closes it. A drawing fraction, for History's strip of the day's servings.
    ///
    /// On this model's calendar, like every other question about a day: a view holds none
    /// (rule `30-rollover`).
    func dayFraction(of instant: Date) -> Double {
        Self.dayFraction(of: instant, in: calendar)
    }

    /// The instants at which `hours` o'clock fall on the local day containing `instant`, for
    /// labelling that day's strip.
    func hours(_ hours: [Int], onDayOf instant: Date) -> [Date] {
        Self.hours(hours, onDayOf: instant, in: calendar)
    }

    // MARK: - The cache

    /// Rewrites today's cached total from the logs.
    ///
    /// The cache in `UserDefaults` is what the widget reads — a `TimelineProvider` is
    /// `nonisolated` and a `ModelContext` is not `Sendable`, so the widget can never query
    /// SwiftData itself (rule `43-concurrency`). Going through the ``currentWater`` setter rather
    /// than writing the key directly is deliberate: that is where the clamp, the equality guard
    /// and the widget doorbell live, and all three still have to fire exactly once per real
    /// change (rule `20-state`).
    private func recomputeToday() {
        // A store that could not be read leaves the total exactly as it was. Writing 0 here would
        // publish a wrong figure to the widget *and* persist it to the cache, turning a transient
        // read failure into permanent data loss — the opposite of failing soft.
        // The rows and the figure are published from the *same* fetch. Two fetches could straddle
        // a write from the other process and leave a list on screen that does not add up to the
        // total printed above it.
        guard let logs = republishTodaysLogs() else { return }

        currentWater = logs.reduce(0) { total, log in
            let (sum, overflowed) = total.addingReportingOverflow(log.amount)
            return overflowed ? Self.maximumDailyIntake : sum
        }

        // Every log mutation from either process funnels through here, and the total is settled by
        // this line — which is what the plan is a function of.
        rescheduleRemindersNow()
    }

    /// Republishes today's rows to observers of ``todaysLogs``, and hands them back.
    ///
    /// Split out from ``recomputeToday()`` because the two halves have different rights. Publishing
    /// rows is a *read* — safe from any path, including ``refresh()``, which runs on every
    /// foreground. Writing the summed total back down is not: it persists to the cache and rings
    /// the widget doorbell, so it belongs only to a path that genuinely knows the new truth.
    ///
    /// Making `refresh()` recompute the total was tried and **rejected**, and
    /// `refreshPicksUpAnExternalWrite` is the test that caught it. `AddWaterIntent` writes a row
    /// *and* the cache from the extension; a cross-process SwiftData read can succeed while
    /// returning rows that do not yet include it, and re-deriving from those would overwrite the
    /// other process's serving with a smaller figure and announce the loss to the widget. A stale
    /// list beside a correct total is a display inconsistency that the next mutation heals; the
    /// other way round destroys water. That is the same lesson as the failed-read guard below, one
    /// step further out — a fetch can be wrong without throwing.
    @discardableResult
    private func republishTodaysLogs() -> [WaterLog]? {
        guard let logs = readTodaysLogs() else { return nil }
        withMutation(keyPath: \.todaysLogs) { storedTodaysLogs = logs }
        return logs
    }

    /// Recomputes today's total, then the week, from the rows — what `init` and
    /// ``saveAndRecompute()`` run, and nothing else does.
    ///
    /// **The week is cached exactly where today's total is recomputed** (rule `20-state`), in every
    /// process that builds a `DataManager` — the widget extension too. A tap the morning after rolls
    /// the day over in that process before it logs, and the cached total for yesterday goes with
    /// it; the week, rewritten here from the rows, keeps it (spec 2026-10-19-the-widget-stage §2,
    /// §3.4). ``refresh()`` and ``dayDidTurn()`` republish the week card and write nothing, for the
    /// reason ``refresh()`` never recomputes the total: a read across processes can miss the other
    /// process's newest row.
    ///
    /// **One doorbell a pass.** The ``currentWater`` setter rings when today's total moved. The week
    /// rings only when it has news and the total did not, so a serving moved from today to yesterday
    /// — both moved — still rings once.
    private func recomputeTodayAndTheWeek() {
        let totalBefore = storedCurrentWater
        recomputeToday()
        let weekHasNews = republishHistory(cachingTheWeek: true)
        if weekHasNews, storedCurrentWater == totalBefore {
            reloadWidgets()
        }
    }

    /// Republishes the window's rows to ``historyLogs``, then recomputes ``history`` from the same
    /// rows and publishes it if it moved.
    ///
    /// **Guarded on `role.drawsHistory`, and the guard is about cost rather than correctness.** The
    /// other role guards in this file stop a non-owner writing group state; this one stops a process
    /// doing work it can never draw. `recomputeToday()` is deliberately *not* guarded, so
    /// `AddWaterIntent` reaches ``saveAndRecompute()`` on every widget tap. The guard covers what
    /// the app draws — the rows, the series, the streak. **The week's cache is not behind it**:
    /// with `cachingTheWeek` the window is read in any process, the extension included, because the
    /// week widget reads the cache and the extension's own taps change the rows
    /// (``recomputeTodayAndTheWeek()``).
    ///
    /// **One fetch feeds both**, so a bar and the list under it are one reading of the store. The
    /// rows are published first and unguarded (see ``historyLogs``): a time-only edit inside a past
    /// day moves no total, so the series below compares equal and returns early while that day's
    /// rows have still reordered.
    ///
    /// Returns early on a failed read rather than publishing an empty window. An empty chart is
    /// indistinguishable from a user who never drank, which is the same mistake as writing a
    /// failed read back as a total of zero — one step further out (see ``fetch(_:)``).
    ///
    /// Returns whether the cached week has news for the widget (``cacheWeek(_:today:)``).
    @discardableResult
    private func republishHistory(cachingTheWeek: Bool = false) -> Bool {
        let draws = Self.role.drawsHistory
        guard draws || cachingTheWeek else { return false }

        // Before the window below, and not inside it: the bars can return early — a failed read,
        // or a series that did not move — while a run further back still did.
        if draws {
            republishStreak()
        }

        let instant = now()
        guard let start = Self.historyWindowStart(endingOn: instant, calendar: calendar),
              let logs = readLogs(from: start, to: Self.nextDayBoundary(after: instant, calendar: calendar))
        else { return false }

        // One roll-up for the card and the cache, so the widget's week and the card are one reading.
        let series = DaySummary.series(
            from: logs,
            days: Self.historyWindow,
            endingOn: instant,
            in: calendar
        )
        let weekHasNews = cachingTheWeek && cacheWeek(series, today: dayOrdinal(for: instant))

        guard draws else { return weekHasNews }

        // `Dictionary(grouping:by:)` keeps each day's rows in the fetch's newest-first order.
        withMutation(keyPath: \.historyLogs) {
            storedHistoryLogs = Dictionary(grouping: logs) { dayOrdinal(for: $0.timestamp) }
        }

        guard series != storedHistory else { return weekHasNews }
        withMutation(keyPath: \.history) { storedHistory = series }
        return weekHasNews
    }

    /// Writes `series` to ``Key/weekTotals`` if it differs from the cache, and answers whether the
    /// widget has news: the cache was missing or unreadable, or a day before `today` moved. Today's
    /// own change is not news here — the ``currentWater`` setter announces it.
    ///
    /// **Each day is clamped on the way in**, to the range ``readWeekTotals(from:)`` accepts on the
    /// way out, as the ``currentWater`` setter clamps today's. The series saturates upward only, so a
    /// corrupt negative row would otherwise write a week its own reader discards — the widget saying
    /// to open the app forever, and every pass rewriting the key and ringing.
    private func cacheWeek(_ series: [DaySummary], today: Int) -> Bool {
        let week = Dictionary(
            series.map { ($0.dayOrdinal, $0.total.clamped(to: 0...Self.maximumDailyIntake)) },
            uniquingKeysWith: { first, _ in first }
        )
        let cached = Self.readWeekTotals(from: defaults)
        guard week != cached, let data = try? JSONEncoder().encode(week) else { return false }
        defaults.set(data, forKey: Key.weekTotals)

        guard let cached else { return true }
        return week.contains { day, total in day != today && cached[day] != total }
    }

    /// Recounts ``streak`` and publishes it if it moved.
    ///
    /// Behind `role.drawsHistory` for ``republishHistory()``'s reason: a widget tap must not run
    /// a month's fetch in a process that draws no streak.
    private func republishStreak() {
        guard Self.role.drawsHistory else { return }
        guard let counted = readStreak(), counted != storedStreak else { return }
        withMutation(keyPath: \.streak) { storedStreak = counted }
    }

    /// Asks for the month whose 1st is `firstDay`, or for none.
    ///
    /// History's one call into the month (spec §3.8): when Month is chosen, when an arrow is tapped, and
    /// with `nil` when Week is chosen, the page is left or Premium stops being held. **It writes neither
    /// store**, rings no doorbell and reschedules nothing — a read, like ``refresh()``, not a mutation.
    /// With `nil` both properties go quiet, so a later Month never draws a stale month first.
    func showMonth(_ firstDay: Int?) {
        wantedMonth = firstDay
        guard firstDay != nil else {
            if storedMonth != nil {
                withMutation(keyPath: \.month) { storedMonth = nil }
            }
            if !storedMonthLogs.isEmpty {
                withMutation(keyPath: \.monthLogs) { storedMonthLogs = [:] }
            }
            return
        }
        republishMonth()
    }

    /// Republishes the wanted month's rows to ``monthLogs``, then works the month out from the same
    /// rows and publishes it if it moved.
    ///
    /// Its two reads are ``readMonth(_:)``'s. **Either failing returns** and leaves both properties as
    /// they stand: an empty month is indistinguishable from a user who never drank.
    ///
    /// Behind `role.drawsHistory` for ``republishHistory()``'s reason — cost, not correctness — and a
    /// no-op while no month is wanted.
    private func republishMonth() {
        guard Self.role.drawsHistory, let wanted = wantedMonth, let read = readMonth(wanted) else { return }
        let rows = read.rows
        let month = read.month

        // The month before's rows are read for the change and published nowhere.
        let days = Set(month.days.map(\.summary.dayOrdinal))
        withMutation(keyPath: \.monthLogs) {
            storedMonthLogs = Dictionary(grouping: rows.filter { days.contains(dayOrdinal(for: $0.timestamp)) }) {
                dayOrdinal(for: $0.timestamp)
            }
        }

        guard month != storedMonth else { return }
        withMutation(keyPath: \.month) { storedMonth = month }
    }

    /// The finished month whose 1st is `firstDay`, for its recap — or `nil` (spec
    /// `2026-10-24-monthly-recap-design.md` §3.6).
    ///
    /// **A read, not a mutation.** It returns a value and publishes nothing: it **writes neither store**,
    /// rings no doorbell, reschedules nothing and leaves ``month`` and ``monthLogs`` as they stand. The
    /// sheet it feeds covers the screen, and nothing can change a finished month under it, so publishing
    /// it would be machinery with nothing to keep fresh.
    ///
    /// The month is returned only when its own ``MonthHistory/recap`` names itself — finished, and on the
    /// bar. A failed read is `nil`, never an empty month. Behind `role.drawsHistory` for
    /// ``republishMonth()``'s reason.
    func recap(of firstDay: Int) -> MonthHistory? {
        guard Self.role.drawsHistory, let read = readMonth(firstDay), read.month.recap?.firstDay == firstDay
        else { return nil }
        return read.month
    }

    /// The month whose 1st is `firstDay`, and the rows it was worked out from — ``republishMonth()``'s
    /// two reads and ``recap(of:)``'s, spelled once.
    ///
    /// **Two reads**: the store's one range query (``readLogs(from:to:)``), from the 1st of the month
    /// before — whose average ``MonthHistory/change`` compares with, and whose days the first-week recap
    /// offer counts — to the end of the month; and the first serving ever (``readOldestLog()``). **Either
    /// failing returns `nil`**: an empty month is indistinguishable from a user who never drank.
    private func readMonth(_ firstDay: Int) -> (rows: [WaterLog], month: MonthHistory)? {
        guard let shown = MonthHistory.interval(of: firstDay, in: calendar),
              let before = MonthHistory.firstDay(of: firstDay, movedBy: -1, in: calendar),
              let start = MonthHistory.interval(of: before, in: calendar)?.start,
              let rows = readLogs(from: start, to: shown.end),
              let oldest = readOldestLog(),
              let month = MonthHistory.make(
                  rows: rows,
                  month: firstDay,
                  firstServing: oldest.first?.timestamp,
                  goal: storedDailyGoal,
                  now: now(),
                  calendar: calendar
              )
        else { return nil }
        return (rows, month)
    }

    /// Asks for the last finished week's insights, by the app's locale's first weekday and weekend, or
    /// for none.
    ///
    /// History's one call into the insights (spec `2026-10-23-insights-design.md` §3.6): when Insights is
    /// chosen by a holder, and with `nil` when Week or Month is chosen, the page is removed or Premium
    /// stops being held — ``showMonth(_:)``'s lifecycle. **It writes neither store**, rings no doorbell and
    /// reschedules nothing. With `nil` the insights go quiet, so a later Insights never draws a stale week
    /// first.
    func showInsights(_ request: WeekInsights.Request?) {
        wantedInsights = request
        guard request != nil else {
            if storedInsights != nil {
                withMutation(keyPath: \.insights) { storedInsights = nil }
            }
            return
        }
        republishInsights()
    }

    /// Works the wanted week's insights out from the rows and publishes them if they moved.
    ///
    /// **Two reads**, as ``republishMonth()``'s: the rows from the week before's first day to the first
    /// day of the week now running, and the first serving ever. **Either failing returns** and leaves
    /// ``insights`` as it stands: an empty week is indistinguishable from a user who never drank.
    ///
    /// Behind `role.drawsHistory` for ``republishHistory()``'s reason — cost, not correctness — and a no-op
    /// while none is wanted.
    private func republishInsights() {
        guard Self.role.drawsHistory, let wanted = wantedInsights else { return }
        let instant = now()
        guard let interval = WeekInsights.interval(of: wanted, now: instant, calendar: calendar),
              let rows = readLogs(from: interval.start, to: interval.end),
              let oldest = readOldestLog(),
              let insights = WeekInsights.make(
                  rows: rows,
                  request: wanted,
                  firstServing: oldest.first?.timestamp,
                  goal: storedDailyGoal,
                  now: instant,
                  calendar: calendar
              ),
              insights != storedInsights
        else { return }
        withMutation(keyPath: \.insights) { storedInsights = insights }
    }

    /// The oldest serving in the store as a one-row read: `nil` when the store could not be read, empty
    /// when it holds none — never the same thing (``fetch(_:)``'s ruling). Its own descriptor because
    /// ``fetch(_:)`` sorts newest first (plan M10).
    private func readOldestLog() -> [WaterLog]? {
        var descriptor = FetchDescriptor<WaterLog>(sortBy: [SortDescriptor(\.timestamp, order: .forward)])
        descriptor.fetchLimit = 1
        descriptor.includePendingChanges = true
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            #if DEBUG
            // Names the condition, never the user's water (rule `75-diagnostics`).
            print("[WaterBuddy] Could not read the first serving; leaving the month as it stands.")
            #endif
            return nil
        }
    }

    /// The run as the store holds it now, or `nil` when the store could not be read.
    ///
    /// The kept run of closed days (``closedRun``), plus today once today has reached the goal —
    /// which is what ``DaySummary/streak(of:goal:)`` counts: from today if it has arrived, else
    /// from yesterday. Today's share is read from today's rows alone, through the same bucketing
    /// the week card uses.
    private func readStreak() -> Int? {
        let instant = now()
        guard let closed = readClosedRun(at: instant),
              let todays = readTodaysLogs()
        else { return nil }

        let today = DaySummary.series(from: todays, days: 1, endingOn: instant, in: calendar).last
        return closed + (today?.reached(storedDailyGoal) == true ? 1 : 0)
    }

    /// The run of closed days, from ``closedRun`` while it answers for today, the goal and the
    /// zone, or counted from the store again; `nil` when the store could not be read.
    ///
    /// Counted as the whole streak always was — ``streakWindows`` in turn, stopping at the first
    /// window the run ends inside, each one fetch and one roll-up through
    /// ``DaySummary/series(from:days:endingOn:in:)`` — and today's share taken off again.
    private func readClosedRun(at instant: Date) -> Int? {
        let day = dayOrdinal(for: instant)
        let zone = calendar.timeZone.identifier
        if let kept = closedRun, kept.day == day, kept.goal == storedDailyGoal, kept.zone == zone {
            return kept.count
        }

        let end = Self.nextDayBoundary(after: instant, calendar: calendar)
        var closed = 0
        for days in Self.streakWindows {
            guard let start = Self.windowStart(days: days, endingOn: instant, calendar: calendar),
                  let logs = readLogs(from: start, to: end)
            else { return nil }

            let series = DaySummary.series(from: logs, days: days, endingOn: instant, in: calendar)
            let counted = DaySummary.streak(of: series, goal: storedDailyGoal)
            closed = counted - (series.last?.reached(storedDailyGoal) == true ? 1 : 0)
            guard DaySummary.streakFillsWindow(series, goal: storedDailyGoal) else { break }
        }
        closedRun = (day: day, goal: storedDailyGoal, zone: zone, count: closed)
        return closed
    }

    /// Forgets ``closedRun`` when any of `instants` falls on a day other than today: a serving
    /// changed there can move the run of closed days, and the next read counts it again.
    private func forgetClosedRunIfNotToday(_ instants: Date...) {
        let today = dayOrdinal(for: now())
        if instants.contains(where: { dayOrdinal(for: $0) != today }) { closedRun = nil }
    }

    /// Posted by ``saveAndRecompute()`` once a change to the rows is saved, with the manager as its
    /// object. App-only `HealthMirror` copies the change to Apple Health; posted in the widget extension
    /// too, where nothing listens.
    nonisolated static let logsDidSaveNotification = Notification.Name("sardor.WaterBuddy.dataManager.logsDidSave")

    /// - Returns: whether the save actually succeeded. `ingest(_:)` is the one caller that acts on
    ///   this — the applied ledger may only be written once the rows it names are confirmed on
    ///   disk, never before (rule `20-state`; see `ingest(_:)`'s own DocC for what writing it
    ///   first cost). Every other caller discards it via `@discardableResult`: a save failure
    ///   there already degrades safely on its own — the in-memory state is not rolled back, and
    ///   the next successful save catches the store back up — which is why this stayed a
    ///   `print`-only `catch` for every path except this one.
    @discardableResult
    private func saveAndRecompute() -> Bool {
        let saved: Bool
        do {
            try modelContext.save()
            saved = true
        } catch {
            #if DEBUG
            // Names the condition, never the user's water (rule `75-diagnostics`).
            print("[WaterBuddy] Could not save the water log; today's total may be stale.")
            #endif
            saved = false
        }
        recomputeTodayAndTheWeek()
        // Every path that changes a row ends here, so the shown month hears of each, and the week's
        // insights.
        republishMonth()
        republishInsights()
        if saved {
            NotificationCenter.default.post(name: Self.logsDidSaveNotification, object: self)
        }
        return saved
    }

    /// Returns `nil` when the store could not be read — which is **not** the same as "no water".
    ///
    /// An earlier version returned `[]` on failure, and ``recomputeToday()`` faithfully wrote that
    /// empty result through as a total of zero: a failed *read* silently destroyed the figure the
    /// widget shows, and persisted the destruction to the cache. Distinguishing "nothing today"
    /// from "I could not tell" is the whole reason this is optional.
    private func fetch(_ predicate: Predicate<WaterLog>?) -> [WaterLog]? {
        var descriptor = FetchDescriptor<WaterLog>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        descriptor.includePendingChanges = true
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            #if DEBUG
            // Names the condition, never the user's water (rule `75-diagnostics`).
            print("[WaterBuddy] Could not read the water log; leaving today's total as it stands.")
            #endif
            return nil
        }
    }

    /// Carries a total written by the UserDefaults-only build into the log, once.
    ///
    /// An upgrading user has `currentWater` but no rows. Without this their day silently empties
    /// on first launch, which is the same failure the App Group migration exists to prevent
    /// (rule `25-shared-storage`) — and it is guarded the same three ways: it only runs when the
    /// cached total belongs to *today*, it never runs in an extension, and it never runs when a
    /// log already exists, so it cannot double the water on a second launch.
    private func seedFromCachedTotalIfNeeded() {
        guard Self.role.mayHaveLegacyStandardDefaults else { return }

        let cached = defaults.integer(forKey: Key.currentWater)
        guard cached > 0, fetchLogsForToday().isEmpty else { return }

        // Only a total stamped today can be seeded — an older one belongs to a day that has
        // already rolled, and inventing a serving for it would resurrect yesterday's water.
        guard let stamped = defaults.object(forKey: Key.lastActiveDay) as? Int,
              stamped == dayOrdinal(for: now()) else { return }

        modelContext.insert(WaterLog(amount: cached, timestamp: now()))
        saveAndRecompute()
    }

    // MARK: - The daily goal

    /// Records the user's own daily goal, in millilitres, and marks setup complete.
    ///
    /// Clamped to `1...maximumDailyIntake` exactly as ``dailyGoal`` is, so a slider bound to this
    /// cannot store a goal that would divide by zero or overflow the running total.
    ///
    /// ``isGoalSet`` is marked unconditionally, including when the chosen amount happens to equal
    /// ``defaultDailyGoal``: picking 2,000 on purpose is still a choice, and treating it as "no
    /// choice made" would send that user back through setup on every launch.
    ///
    /// **The stored key and the in-memory flag are not the same fact**, and the write below is
    /// guarded on the key for that reason. ``resolveIsGoalSet(in:goal:)`` *infers* `true` from a
    /// non-default stored goal when the key is absent — the upgrade path — so an instance can hold
    /// `storedIsGoalSet == true` with nothing on disk behind it. Guarding the write on the
    /// in-memory value instead would skip it there, and an edit down to exactly
    /// ``defaultDailyGoal`` would leave the inference re-deriving `false` on the very next read:
    /// `RootView` cross-fades the whole app back into setup, mid-session, for a user who only moved
    /// a slider.
    ///
    /// That was unreachable while this ran once per install from the first-run screen
    /// (`GoalSetupView` then, `WelcomeView` now), which is
    /// presented *only* while the flag is `false` — so the guard could never short-circuit.
    /// `SettingsView`'s `GoalCard` is the second caller that made it reachable, and
    /// `editingAnInferredGoalDownToTheDefaultPersistsTheFlag` is what failed before this shape.
    func saveDailyGoal(ml: Int) {
        // The setter does the clamping, the write-through, the observation and the widget reload,
        // and skips all four when the value has not actually changed.
        dailyGoal = ml

        // Persistence: whenever the key does not already say `true`, regardless of what this
        // instance believes.
        if defaults.object(forKey: Key.isGoalSet) as? Bool != true {
            defaults.set(true, forKey: Key.isGoalSet)
        }

        // Unconditional, unlike the `dailyGoal` setter's own guarded publish above: a user who
        // accepts the first-run goal unchanged saves exactly `defaultDailyGoal`, which the
        // setter's equality guard treats as a no-op — no mirror is ever published for that user,
        // and `WristView` gates its whole UI on `mirror.isGoalSet`, so their watch would be stuck on
        // the empty state forever. `isGoalSet` genuinely changed here even when `dailyGoal` did not,
        // and that change alone is wire-relevant (`WristMirror.isGoalSet`), so this call cannot rely
        // on the setter's guard the way every other publish site in this file does.
        publishWrist(defaults)

        // Observation: separate, and still guarded, so a no-op save neither invalidates observers
        // nor redraws the root gate.
        guard !storedIsGoalSet else { return }
        withMutation(keyPath: \.isGoalSet) { storedIsGoalSet = true }
    }

    // MARK: - Daily rollover

    /// Zeroes today's total if the last recorded day is not today.
    ///
    /// Idempotent and cheap, so it is safe to call from any lifecycle hook.
    /// - Returns: `true` if a new day actually started.
    @discardableResult
    func resetIfNeeded() -> Bool {
        let today = dayOrdinal(for: now())

        // Fresh install: adopt today rather than reporting a rollover. Claiming the day is the
        // app's to do, for the same reason the goal is — an extension that stamped an empty group
        // would be creating exactly the state the migration checks for.
        guard let lastActiveDay = defaults.object(forKey: Key.lastActiveDay) as? Int else {
            if Self.role.ownsSharedStorage {
                defaults.set(today, forKey: Key.lastActiveDay)
            }
            return false
        }

        guard lastActiveDay != today else { return false }

        applyDailyReset(on: today)
        return true
    }

    /// The day turned, or the time zone moved, while the app was open.
    ///
    /// What the two observers in ``startObservingDayChanges()`` call. ``resetIfNeeded()`` clears
    /// the cached total and nothing else; a screen left open across midnight also draws today's
    /// rows, the week and the streak, and none of those is republished until the next
    /// ``refresh()`` or mutation. So when the day really did turn, republish them — after the
    /// reset, as ``refresh()`` orders it (rule `30-rollover`).
    ///
    /// The rows are republished and the total is **not** recomputed from them, for the reason on
    /// ``republishTodaysLogs()``.
    func dayDidTurn() {
        // Either observer: a new day closes today, and a new zone can regroup every day the run
        // counts. Forgotten even when the day did not change, so the next read counts again.
        closedRun = nil
        guard resetIfNeeded() else { return }
        republishTodaysLogs()
        republishHistory()
        // A month that ends on screen stays shown, and turns past (spec §3.7); a new week finishes one.
        republishMonth()
        republishInsights()
    }

    /// Clears today's total unconditionally, for a user-facing "start over" action.
    ///
    /// Leaves ``dailyGoal`` untouched.
    func resetDailyProgress() {
        // Deletes only *today's* servings. Yesterday is history and a "start over" button has no
        // business reaching into it — which is the whole reason the rollover stopped destroying
        // rows when the log became the source of truth.
        for log in fetchLogsForToday() {
            modelContext.delete(log)
        }
        applyDailyReset(on: dayOrdinal(for: now()))
        saveAndRecompute()
    }

    /// Re-reads the shared suite, then rolls the day over if needed.
    ///
    /// Call this when the app returns to the foreground: another process — a widget
    /// intent, say — may have written since this instance last looked.
    ///
    /// The closing republish is what makes ``todaysLogs`` safe to display. ``loadFromStore()``
    /// picks the *total* back up out of the cache, which the other process did update — but the
    /// rows behind it live in the store, and this is the only place they are re-read. Without it a
    /// widget tap taken while the app was backgrounded moves the figure and leaves the servings
    /// that produced it untouched: a history list contradicting the number printed above it.
    ///
    /// It republishes the rows and deliberately does **not** recompute the total from them — see
    /// ``republishTodaysLogs()`` for why that direction destroys water. It also runs *after*
    /// ``resetIfNeeded()``, so a rollover has already emptied the day before the rows are read
    /// (rule `30-rollover`).
    func refresh() {
        refresh(republishingMonth: true)
    }

    /// ``refresh()``, leaving the shown month to the caller when it is about to write.
    ///
    /// ``addLog(amount:at:)`` and ``removeWater(amount:)`` re-read before they write, and their write
    /// ends in ``saveAndRecompute()``, which republishes the month from the rows after it. Republishing
    /// it in the re-read as well read two months of rows twice a pour — 7 ms at 500 days, where once is
    /// 3.5 — for a month nobody sees between the two (the owner's ruling of 2026-10-22, plan Task 4).
    private func refresh(republishingMonth: Bool) {
        loadFromStore()
        resetIfNeeded()
        republishTodaysLogs()
        republishHistory()
        if republishingMonth {
            republishMonth()
            // The insights read with the month, for its reason: a mutation's save republishes them.
            republishInsights()
        }

        // The backstop for the widget. `AddWaterIntent` reconciles reminders itself, but whether an
        // app extension is permitted at runtime to reach the notification service is the one thing
        // that could not be verified ahead of time — so the app re-reconciles every time it comes
        // forward. `reconcile` is idempotent, so when the extension did its job this costs nothing.
        rescheduleRemindersNow()

        // The backstop for the watch, the identical shape as the reminder reconcile just above:
        // every setter below already publishes on a real *change*, but a watch paired onto an
        // **existing** phone install, or one that was simply out of Bluetooth range for every
        // mutation that happened while it was away, has no mutation of its own to piggyback on —
        // there is no launch-time or activation-time publish anywhere else in this file, so without
        // this such a watch would never receive a first mirror at all and would sit on `WristView`'s
        // empty state forever. `refresh()` runs on every foreground and every `.onAppear` of a
        // model-drawing tab (rule `50-views`), which is exactly the cadence "the app just became
        // reachable, tell the watch what's true" wants — and `updateApplicationContext` is a
        // last-write-wins property update, not a queued send, so a call that changes nothing costs
        // nothing on the wire and is safe to repeat as often as this method already runs.
        publishWrist(defaults)
    }

    // MARK: - The rating request

    /// How many goal days in a row, today the last of them, before the app may ask iOS for a rating.
    ///
    /// One: the first day the user's own pour on Home reaches the goal — the owner's R1, release 1.4.1's
    /// spec (`docs/superpowers/specs/2026-11-20-release-1-4-1-design.md` §4). It was three
    /// (`2026-10-15-rating-prompt-design.md`, D1) until the app had stood 77 days with no rating: three
    /// goal days in a row, each crossed by a pour on Home, is a moment someone who logs from the widgets
    /// and the Watch almost never reaches. It still reads ``streak``, so it costs no count of its own.
    /// What one allows, put to the owner by the release's final review and kept (2026-11-21): a new user
    /// may be asked in the first session, and a pour that crosses the goal and is undone after the
    /// request's pause (`ReviewPrompt.pause`) has still spent the version's one ask (#138). Since 1.6 Home also asks
    /// when it is shown on a day another door brought to the goal (`ReviewPrompt.waitsOnAppearance`, spec
    /// `2026-12-14-after-the-competitor-report-design.md` §5.3); this decision is unchanged by it.
    nonisolated static let reviewStreak = 1

    /// Whether the app may ask for a rating now — the whole decision, pure, so a test can hold it.
    ///
    /// All four must hold:
    /// - `reachedToday`: a run can end yesterday while today is still short, and the request belongs
    ///   to the day the goal is reached;
    /// - `streak` is at least ``reviewStreak``;
    /// - `version` is not empty: an empty version could never be told from the next one;
    /// - `askedVersion` is not `version`: at most once per version, as Apple's own sample asks
    ///   (spec §3.2). Apple's cap of three requests a year applies on top.
    nonisolated static func mayRequestReview(
        reachedToday: Bool,
        streak: Int,
        askedVersion: String?,
        version: String
    ) -> Bool {
        reachedToday && streak >= reviewStreak && !version.isEmpty && askedVersion != version
    }

    /// Decides whether to ask for a rating now and, if so, records that it did — one call, so
    /// nothing can ask without recording it.
    ///
    /// **The version is written before this answers `true`.** The caller then asks iOS, which may
    /// show nothing and never says whether it did. Recording first is what Apple's own sample does,
    /// and it is what keeps "once per version" true whatever iOS chose.
    ///
    /// It writes ``Key/reviewRequestedVersion`` and nothing else: no row, no doorbell — no widget
    /// reads the key — and no reschedule. No ``refresh()`` first, unlike ``addLog(amount:at:)``:
    /// only this method writes the key, so no other process holds a newer figure for a stale
    /// instance to overwrite.
    ///
    /// No ``role`` guard: ``streak`` is zero wherever ``Role/drawsHistory`` is `false`, so the
    /// decision already answers `false` in every process but the phone app. `HomeView` is its one
    /// caller (rule `70-privacy`, *StoreKit, for the review request and for Premium*).
    ///
    /// - Parameter version: the app's `CFBundleShortVersionString` (`ReviewPrompt.version`).
    /// - Returns: whether the caller should ask iOS now.
    func claimReviewRequest(version: String) -> Bool {
        // `object(forKey:) as? String`, never `string(forKey:)`, which hands back a stored number
        // as a string: anything but a string reads as never asked (plan P1).
        let asked = defaults.object(forKey: Key.reviewRequestedVersion) as? String
        guard Self.mayRequestReview(
            reachedToday: hasReachedGoal,
            streak: streak,
            askedVersion: asked,
            version: version
        ) else { return false }

        defaults.set(version, forKey: Key.reviewRequestedVersion)
        return true
    }

    // MARK: - Reminders

    /// Today's plan, as the model currently understands the day.
    ///
    /// Exposed so `AddWaterIntent` can hand it straight to ``NotificationManager`` and *await* the
    /// result — the extension cannot use the injected closure for that, because a detached `Task`
    /// does not outlive `perform()` returning.
    ///
    /// **The latest drink is the latest this process has read**, taken off ``todaysLogs`` — which
    /// ``recomputeToday()`` republishes from the same fetch just before it reschedules, and
    /// ``refresh()`` before its own. A mutation therefore plans twice — once from the `refresh()` it
    /// starts with, on the rows from before it, then from `recomputeToday()` — and the two plans
    /// differ whenever the drink silences a slot or the serving crosses the goal. The production
    /// hook files them one at a time, in that order (``requestReminderReschedule(_:)``), so the
    /// older plan can never land after the newer one. Not "fresh" in any stronger sense, and two
    /// gaps follow:
    /// - A cross-process read can succeed and still miss the other process's newest row (see
    ///   ``republishTodaysLogs()``), so `refresh()`'s backstop can put back a slot a widget tap
    ///   silenced, until a read sees the row. And a failed fetch after ``deleteLog(_:)`` skips the
    ///   reschedule, leaving the deleted drink's slot silent until the next good read.
    /// - A trigger resolves in whatever zone the device is in when it fires, and a zone change only
    ///   re-plans when it also turns the day — so flying east soon after a drink can bring a kept
    ///   slot inside the hour, until the app next re-plans.
    func currentReminderSlots() -> [ReminderPlan.Slot] {
        reminderSlots(horizonDays: nil)
    }

    /// The plan out to `horizonDays` — the schedule's own when `nil` — from the state this instance
    /// holds. One spelling of the plan's inputs, for the schedule that is filed and for ``nextReminder``.
    private func reminderSlots(horizonDays: Int?) -> [ReminderPlan.Slot] {
        ReminderPlan.slots(
            enabled: storedRemindersEnabled,
            currentWater: storedCurrentWater,
            dailyGoal: storedDailyGoal,
            // `max()`, not `.first`, though the rows are fetched newest first: the plan should not
            // lean on a sort order chosen for a list.
            lastDrink: storedTodaysLogs.lazy.map(\.timestamp).max(),
            now: now(),
            calendar: calendar,
            schedule: storedReminderSchedule,
            onlyWhenBehind: storedOnlyWhenBehind,
            caffeineCutoff: storedCaffeineCutoff,
            horizonDays: horizonDays
        )
    }

    /// Recomputes the plan and hands it out.
    ///
    /// Always calls through, even when reminders are off — an empty plan is the instruction to
    /// *clear* the schedule, and skipping the call would strand notifications already filed with
    /// the system after the user switched them off.
    private func rescheduleRemindersNow() {
        rescheduleReminders(currentReminderSlots())
    }

    #if !os(watchOS)
    /// Every reminder reconcile this process files, one at a time, in the order they were asked for
    /// — see ``requestReminderReschedule(_:)``.
    ///
    /// One per process: the hook is `static`, and what has to be ordered is every call it receives.
    /// `nonisolated` so the `nonisolated` hook can reach it — safe, because a `ReconcileQueue` is
    /// `Sendable` (rule `43-concurrency`).
    nonisolated private static let reminderReconciles = ReconcileQueue()
    #endif

    /// The production default for ``init(defaults:modelContainer:calendar:now:reloadWidgets:rescheduleReminders:publishWrist:)``.
    ///
    /// Returns immediately in any process that may not file reminders — the widget extension, and
    /// both watch roles. A widget process is only guaranteed to live for the span of *awaited* work
    /// inside `perform()`, so a reconcile queued from here would be torn down before it finished —
    /// `AddWaterIntent` awaits ``NotificationManager/reconcile(_:calendar:strings:using:)`` directly
    /// instead, which is the only place that work can be held open.
    ///
    /// **Queued on ``reminderReconciles``, never a `Task` per call.** A mutation reschedules twice,
    /// and a reconcile makes the pending set equal *its* plan, so of two that overlap, the last to
    /// finish wins. Two `Task`s are unordered: the plan from before a drink could land after the plan
    /// from after it and file the slot the drink dropped — the one reminder the drink exists to skip.
    /// The queue runs them one at a time, in the order they were asked for (``ReconcileQueue``).
    ///
    /// **It also registers the reminder's button**, in the same operation and the same bundle, just
    /// before the reconcile — so the button's title is in the language of the copy that pass files,
    /// and is registered on every launch (`init` reschedules), as iOS requires. Only the app ever
    /// registers it: `AddWaterIntent` awaits ``NotificationManager/reconcile(_:calendar:strings:using:)``
    /// alone (``NotificationManager/reminderCategory(in:)``).
    ///
    /// `role.mayFileReminders` is already `false` on both watch roles, so the body below never runs
    /// there — but `NotificationManager.swift` is deliberately excluded from the watch target's
    /// membership exceptions (rule `80-notifications`, Task 9), so `NotificationManager`,
    /// `ReminderScheduler` and `ReconcileQueue` are types this file's module does not have on
    /// watchOS. The runtime guard alone does not stop the compiler from needing those types to
    /// exist, so the references themselves — not just the call — are compiled out with
    /// `#if !os(watchOS)`, the same pattern ``role`` uses.
    nonisolated static func requestReminderReschedule(_ slots: [ReminderPlan.Slot]) {
        guard role.mayFileReminders else { return }

        #if !os(watchOS)
        let calendar = Calendar.waterBuddyDay
        reminderReconciles.enqueue {
            // Built inside the operation: `UNUserNotificationCenter` is not `Sendable` and the
            // scheduler that wraps it must not cross into the queue (rule `43-concurrency`).
            let scheduler = ReminderScheduler.live()
            // Resolved from the suite rather than from `DataManager.shared`: this is `nonisolated`
            // and may not touch the main actor (rule `43-concurrency`). Once, so the button and the
            // copy filed beside it are in one language.
            let strings = resolveLanguage(in: sharedDefaults).bundle
            // The button, registered before the reminders that name it — here and only here: the
            // call replaces every category the app has, and the widget extension, which reconciles
            // too, must never make it (rule `80-notifications`).
            scheduler.setCategories([NotificationManager.reminderCategory(in: strings, glyph: usualGlyph(in: sharedDefaults))])
            await NotificationManager.reconcile(slots, calendar: calendar, strings: strings, using: scheduler)
        }
        #endif
    }

    #if !os(watchOS)
    /// Returns once every reminder plan asked for before the call has reached the notification centre.
    ///
    /// **What `LogServingIntent` awaits before Siri's reply.** Siri launches the app in the background
    /// to run the intent, and the system may suspend it as soon as `perform()` returns — before the
    /// re-plan the intent's own mutation queued has run. Waiting on the queue rather than calling
    /// ``NotificationManager/reconcile(_:calendar:strings:using:)`` directly keeps every plan in call
    /// order: a reconcile run beside the queue is how known issue #46 raced (rule `80-notifications`).
    ///
    /// Compiled out on watchOS with ``reminderReconciles`` itself: `ReconcileQueue` is not in the watch
    /// targets.
    nonisolated static func remindersSettled() async {
        await reminderReconciles.settled()
    }
    #endif

    // MARK: - Store

    private func loadFromStore() {
        let water = defaults.integer(forKey: Key.currentWater).clamped(to: 0...Self.maximumDailyIntake)
        if water != storedCurrentWater {
            withMutation(keyPath: \.currentWater) { storedCurrentWater = water }
        }

        let goal = Self.resolveDailyGoal(in: defaults)
        if goal != storedDailyGoal {
            withMutation(keyPath: \.dailyGoal) { storedDailyGoal = goal }
        }

        let goalSet = Self.resolveIsGoalSet(in: defaults, goal: goal)
        if goalSet != storedIsGoalSet {
            withMutation(keyPath: \.isGoalSet) { storedIsGoalSet = goalSet }
        }

        // Compared before mutating, like every value above: `refresh()` runs on every foreground,
        // and an unconditional publish would redraw the quick-add row for nothing.
        let vessels = Self.resolveServings(in: defaults)
        if vessels != storedServings {
            withMutation(keyPath: \.servings) { storedServings = vessels }
        }

        // Re-read for `servings`' reason: the library is Home's names and glyphs, and another process may have
        // changed it. Compared first, so a foreground that changed nothing redraws nothing.
        let library = Self.resolveVessels(in: defaults)
        if library != storedVessels {
            withMutation(keyPath: \.vessels) { storedVessels = library }
        }

        let language = Self.resolveLanguage(in: defaults)
        if language != storedLanguage {
            withMutation(keyPath: \.language) { storedLanguage = language }
        }

        let theme = Self.resolveTheme(in: defaults)
        if theme != storedTheme {
            withMutation(keyPath: \.theme) { storedTheme = theme }
        }

        let unit = VolumeUnit(code: defaults.string(forKey: Key.volumeUnit))
        if unit != storedVolumeUnit {
            withMutation(keyPath: \.volumeUnit) { storedVolumeUnit = unit }
        }

        // Only the app writes this flag, and a widget extension can outlive the write. Without the
        // re-read, `AddWaterIntent` plans from the value its process launched with: an empty plan
        // that clears the reminders just switched on, or a full one that brings back the ones just
        // switched off. No reschedule here — `refresh()` always ends in one.
        let reminders = defaults.bool(forKey: Key.remindersEnabled)
        if reminders != storedRemindersEnabled {
            withMutation(keyPath: \.remindersEnabled) { storedRemindersEnabled = reminders }
        }

        // Set B's two, for `remindersEnabled`'s reason: the extension's instance plans from them.
        let schedule = Self.resolveReminderSchedule(in: defaults)
        if schedule != storedReminderSchedule {
            withMutation(keyPath: \.reminderSchedule) { storedReminderSchedule = schedule }
        }
        let behind = defaults.bool(forKey: Key.onlyWhenBehind)
        if behind != storedOnlyWhenBehind {
            withMutation(keyPath: \.onlyWhenBehind) { storedOnlyWhenBehind = behind }
        }

        // Caffeine's two: the cut-off for set B's reason, the extension plans from it; the limit and the strengths
        // because another instance of the app may have changed them.
        let caffeine = Self.resolveCaffeine(in: defaults)
        if caffeine != storedCaffeine {
            withMutation(keyPath: \.caffeine) { storedCaffeine = caffeine }
        }
        let cutoff = Self.resolveCaffeineCutoff(in: defaults)
        if cutoff != storedCaffeineCutoff {
            withMutation(keyPath: \.caffeineCutoff) { storedCaffeineCutoff = cutoff }
        }
    }

    /// Writes the zeroed total *before* stamping the day. A crash between the two leaves a
    /// stale marker, which simply resets again — the opposite order would launder
    /// yesterday's water into today with no way back.
    private func applyDailyReset(on day: Int) {
        defaults.set(0, forKey: Key.currentWater)
        if storedCurrentWater != 0 {
            withMutation(keyPath: \.currentWater) { storedCurrentWater = 0 }
        }
        defaults.set(day, forKey: Key.lastActiveDay)
        reloadWidgets()
        publishWrist(defaults)

        // Midnight is the one schedule change nobody taps for, and this path deliberately bypasses
        // the `currentWater` setter (it writes the zero *before* stamping the day, rule
        // `30-rollover`), so a hook hung on the setter alone would never see it.
        rescheduleRemindersNow()
    }

    /// The chosen language, or ``AppLanguage/system`` when nothing was chosen — and also when
    /// something unrecognised was stored.
    ///
    /// `nonisolated` because the widget's read path needs it and a `TimelineProvider` has no
    /// isolation at all (rule `43-concurrency`).
    nonisolated static func resolveLanguage(in defaults: UserDefaults) -> AppLanguage {
        AppLanguage(code: defaults.string(forKey: Key.language))
    }

    /// The chosen theme, or Aurora — for absence and for a code this build does not know (``AppTheme/init(code:)``).
    /// `nonisolated static`, as ``resolveLanguage(in:)`` is, for the widget's read path.
    nonisolated static func resolveTheme(in defaults: UserDefaults) -> AppTheme {
        AppTheme(code: defaults.string(forKey: Key.theme))
    }

    /// The unit the user chose, or the one `measurementSystem` measures in while they have chosen none — or chose
    /// something this build does not know. `nonisolated static`, as ``resolveTheme(in:)`` is, for the widget's read path;
    /// the measurement system is a parameter, never `Locale.current`, so a test can pass its own (rule `43-concurrency`).
    nonisolated static func resolveVolumeUnit(in defaults: UserDefaults,
                                              measurementSystem: Locale.MeasurementSystem) -> VolumeUnit {
        VolumeUnit(code: defaults.string(forKey: Key.volumeUnit)) ?? VolumeUnit(measurementSystem: measurementSystem)
    }

    /// A missing key reads as `0` through `integer(forKey:)`, and a `0` goal would make the
    /// first sip read as 100%. Anything below 1 is therefore treated as "never set".
    /// The three vessels as stored, or the defaults when the suite cannot supply a coherent triple.
    ///
    /// `nonisolated static` and **not** `private`, unlike ``resolveDailyGoal(in:)`` beside it: the
    /// widget's timeline provider carries no isolation and has to reach this, and a `private`
    /// resolver is also unreachable from a test even under `@testable import`.
    /// ``resolveLanguage(in:)`` is the precedent on both counts.
    ///
    /// **Any anomaly discards the whole triple.** That is deliberately unlike `resolveDailyGoal`,
    /// which rejects a value below its floor but *clamps* one above its ceiling — an asymmetry that
    /// is reasonable for one scalar and wrong for a set. Repairing a single element leaves a triple
    /// no writer could have produced, and a row of vessels the user never chose is worse than the
    /// honest defaults.
    ///
    /// Arity is checked explicitly because it is the one failure the cast does not catch: a short
    /// array casts to `[Int]` perfectly happily, and indexing `[1]` for the widget's vessel would
    /// then trap or silently draw the wrong one.
    nonisolated static func resolveServings(in defaults: UserDefaults) -> [Int] {
        guard let stored = defaults.array(forKey: Key.servings) as? [Int],
              stored.count == defaultServings.count,
              stored.allSatisfy({ (1...maximumDailyIntake).contains($0) })
        else { return defaultServings }
        return stored
    }

    /// The stored library, or `nil` — for absence, and for anything ``VesselLibrary/isValid`` refuses, which is
    /// discarded whole and never repaired (rule `20-state`). The stored value is left as it is: only the next
    /// library change rewrites it. `nonisolated static`, as ``resolveServings(in:)`` is, for the widget.
    nonisolated static func resolveVessels(in defaults: UserDefaults) -> VesselLibrary? {
        guard let data = defaults.data(forKey: Key.vessels) else { return nil }
        guard let library = try? JSONDecoder().decode(VesselLibrary.self, from: data), library.isValid else {
            #if DEBUG
            print("WaterBuddy: the stored vessel library could not be read; Home shows the standard three.")
            #endif
            return nil
        }
        return library
    }

    /// The servings a launch writes, or `nil` when they already agree with the library's Home.
    ///
    /// Every library change writes the library first and `Key.servings` after it, so only a crash between the two
    /// leaves them apart — and the library is the one to trust. **The app's role alone heals**: an extension
    /// never writes on behalf of the group (rule `25-shared-storage`), and until the app runs a widget tap logs
    /// what `Key.servings` holds. The role is a parameter so `VesselStoreTests` can ask every role's question.
    ///
    /// Not `nonisolated`, unlike ``resolveVessels(in:)``: `Role`'s answers are main-actor, as every reader of them
    /// is, and only the app's launch asks this question.
    static func healedServings(library: VesselLibrary?, servings: [Int], role: Role) -> [Int]? {
        guard role.ownsSharedStorage, let library, library.amounts != servings else { return nil }
        return library.amounts
    }

    /// Caffeine's settings as stored, or the standard ones — for absence, and for anything ``Caffeine/init(stored:)``
    /// refuses, which is discarded whole, never repaired (``resolveReminderSchedule(in:)``'s rule).
    nonisolated static func resolveCaffeine(in defaults: UserDefaults) -> Caffeine {
        guard let value = defaults.object(forKey: Key.caffeine) else { return .standard }
        guard let stored = value as? [Int], let caffeine = Caffeine(stored: stored) else {
            #if DEBUG
            print("WaterBuddy: the stored caffeine settings could not be read; the standard ones are used.")
            #endif
            return .standard
        }
        return caffeine
    }

    /// The caffeine cut-off's hour as stored, or `nil` — off — for absence and for anything that is not an hour of
    /// ``Caffeine/cutoffHours``.
    nonisolated static func resolveCaffeineCutoff(in defaults: UserDefaults) -> Int? {
        guard let value = defaults.object(forKey: Key.caffeineCutoff) else { return nil }
        guard let hour = value as? Int, Caffeine.cutoffHours.contains(hour) else {
            #if DEBUG
            print("WaterBuddy: the stored caffeine cut-off could not be read; it is off.")
            #endif
            return nil
        }
        return hour
    }

    /// Set B's schedule as stored, or the standard one — for absence, and for anything
    /// ``ReminderPlan/Schedule/init(stored:)`` refuses, which is discarded whole, never repaired
    /// (``resolveServings(in:)``'s rule). `nonisolated static`, as that is.
    nonisolated static func resolveReminderSchedule(in defaults: UserDefaults) -> ReminderPlan.Schedule {
        guard let value = defaults.object(forKey: Key.reminderSchedule) else { return .standard }
        guard let stored = value as? [Int], let schedule = ReminderPlan.Schedule(stored: stored) else {
            #if DEBUG
            print("WaterBuddy: the stored reminder schedule could not be read; reminders follow the standard schedule.")
            #endif
            return .standard
        }
        return schedule
    }

    /// The serving every one-tap door logs: the middle quick-add vessel, the Glass, **as poured in `unit`** — its
    /// millilitres, or in fluid ounces its nearest whole ounce kept: a 250 ml Glass pours 237 ml, so the 8 fl oz each door
    /// draws is what it logs (spec `2026-12-15-release-1-7-design.md` §3.3.2, E4).
    ///
    /// **One definition, so the widget's button and the Siri shortcut cannot read different slots.**
    /// Each used to need "index 1" spelled where it read the triple; a `[1]` drifting in one place
    /// would make two front doors log different amounts, with nothing to show it but arithmetic.
    /// ``snapshot(defaults:calendar:now:measurementSystem:)`` and `LogServingIntent` both call this.
    ///
    /// `nonisolated static` for the reason ``resolveServings(in:)`` is: the widget's timeline provider
    /// carries no isolation and reaches it through `snapshot`.
    nonisolated static func usualServing(in defaults: UserDefaults, unit: VolumeUnit) -> Int {
        unit.poured(resolveServings(in: defaults)[usualSlot])
    }

    /// The glyph every one-tap door draws for what it logs: Home's middle vessel's, from the library, or the
    /// Glass's while none was made. **One definition**, as ``usualServing(in:)`` is for the amount — the snapshot
    /// hands it to the Control Center control, and the app hands it to the reminder's button (D19).
    /// `nonisolated static`, for the widget's read path.
    nonisolated static func usualGlyph(in defaults: UserDefaults) -> String {
        resolveVessels(in: defaults)?.home[usualSlot].glyph.symbol ?? vesselSlots[usualSlot].symbol
    }

    /// Which of the three vessels the one-tap doors log: the middle one, the Glass.
    ///
    /// **Named once, because two things read it.** ``usualServing(in:)`` takes its amount, and the
    /// Control Center control (`LogWaterControl`) draws its glyph — a tile with no figure, which could
    /// never show that the two had come from different slots.
    nonisolated static let usualSlot = 1

    /// The cached week (``Key/weekTotals``), or `nil` when there is none this build wrote.
    ///
    /// **Validated on the way out, and discarded whole rather than repaired** — undecodable data, a
    /// count other than ``historyWindow``, or any day outside `0...maximumDailyIntake` — as
    /// ``resolveServings(in:)`` discards its triple: a partly-repaired week is a set of bars nobody's
    /// rows produced. `nil` is *unknown*, which the week widget says in words; it is never read as
    /// a week of zeros.
    ///
    /// `nonisolated static` for ``snapshot(defaults:calendar:now:)``, on the widget's read path.
    nonisolated static func readWeekTotals(from defaults: UserDefaults) -> [Int: Int]? {
        guard let data = defaults.data(forKey: Key.weekTotals),
              let week = try? JSONDecoder().decode([Int: Int].self, from: data),
              week.count == historyWindow,
              week.values.allSatisfy({ (0...maximumDailyIntake).contains($0) })
        else { return nil }
        return week
    }

    nonisolated private static func resolveDailyGoal(in defaults: UserDefaults) -> Int {
        guard let stored = defaults.object(forKey: Key.dailyGoal) as? Int, stored >= 1 else {
            return defaultDailyGoal
        }
        return min(stored, maximumDailyIntake)
    }

    /// Whether the user has chosen their own goal.
    ///
    /// A missing flag means a build from before the flag existed, not necessarily a user who never
    /// chose. Rather than sending everyone who already has a goal back through setup, infer one:
    /// nothing but ``saveDailyGoal(ml:)`` ever stores a goal that differs from ``defaultDailyGoal``,
    /// so a stored goal that is not the default can only have come from the user.
    ///
    /// A stored goal that *is* the default stays genuinely ambiguous — "never asked" and "asked,
    /// chose 2,000" are indistinguishable — and the safe reading of an ambiguity is to ask once.
    nonisolated private static func resolveIsGoalSet(in defaults: UserDefaults, goal: Int) -> Bool {
        if let stored = defaults.object(forKey: Key.isGoalSet) as? Bool {
            return stored
        }
        return goal != defaultDailyGoal
    }

    /// The local calendar day as `yyyyMMdd`.
    ///
    /// The day is recorded rather than the instant it happened. An instant has to be
    /// re-interpreted under whatever time zone is current when it is *read*, and that is not
    /// stable across travel: a user who logs water at 14:00 in Paris and then lands in London
    /// an hour behind would have yesterday's stored midnight re-read as the day before,
    /// wiping a day of water on a date that never changed. Comparing day ordinals also still
    /// rolls over correctly flying the other way, where the local date genuinely does advance.
    ///
    /// Not `private`: `HistoryView` asks it which day a saved serving landed on, on this model's
    /// calendar, rather than holding a calendar of its own.
    func dayOrdinal(for date: Date) -> Int {
        Self.dayOrdinal(for: date, in: calendar)
    }

    /// `nonisolated` so ``snapshot(defaults:calendar:now:)`` can apply the same rollover rule
    /// from a widget's timeline provider, which is not on the main actor.
    nonisolated static func dayOrdinal(for date: Date, in calendar: Calendar) -> Int {
        let day = calendar.dateComponents([.year, .month, .day], from: date)
        return (day.year ?? 0) * 10_000 + (day.month ?? 0) * 100 + (day.day ?? 0)
    }

    // MARK: - Automatic rollover while the app is open

    /// Catches the app sitting open across midnight, and the user crossing a time zone.
    private func startObservingDayChanges() {
        let center = NotificationCenter.default
        let names: [Notification.Name] = [.NSCalendarDayChanged, .NSSystemTimeZoneDidChange]

        dayChangeObservers = names.map { name in
            center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                // `queue: .main` guarantees the main thread, which is the main actor.
                MainActor.assumeIsolated {
                    self?.dayDidTurn()
                }
            }
        }
    }

    // MARK: - Shared storage resolution

    /// `true` when this process is an app extension rather than the app itself.
    ///
    /// A bundle path ending in `.appex` is the only signal available before any extension point
    /// has loaded, and it cannot change while the process runs, so it is resolved once.
    nonisolated static let isAppExtension: Bool = Bundle.main.bundleURL.pathExtension == "appex"

    /// Which of the product's binaries this process is.
    ///
    /// ``isAppExtension`` is a **two-state answer to a four-state question**, and it answers it
    /// wrongly for a watch: a watchOS app is a `.app`, so `pathExtension == "appex"` is `false`
    /// and every `!isAppExtension` guard in this file *opens* on the wrist. That would materialise
    /// the goal into a container the phone will never see, stamp its own day, seed a phantom
    /// serving out of a cache it did not derive, burn the burn-once migration flag, and file a
    /// full `ReminderPlan` of **byte-identical** identifiers into a second notification centre
    /// that cannot dedupe against the phone's.
    ///
    /// Resolved **from** ``isAppExtension`` and the compile-time platform rather than from a
    /// second runtime probe — rule `25-shared-storage` forbids a competing detection scheme
    /// precisely because two probes can disagree and leave one guard open.
    ///
    /// The four questions below are currently answered identically by every role, and they are
    /// still four questions rather than one property: they mean different things, they may diverge
    /// (a watch could one day legitimately draw history), and each is an exhaustive `switch` with
    /// **no `default`**, so a fifth binary fails to compile until somebody answers all four for it.
    nonisolated static let role: Role = {
        #if os(watchOS)
        return isAppExtension ? .watchExtension : .watchApp
        #else
        return isAppExtension ? .phoneExtension : .phoneApp
        #endif
    }()

    /// The product's binaries. See ``role``.
    enum Role: Sendable, CaseIterable {
        /// The iPhone app — the only first-class owner of the App Group's bookkeeping.
        case phoneApp
        /// The WidgetKit extension on the phone.
        case phoneExtension
        /// The watch app. Holds its own suite; owns none of the phone's.
        case watchApp
        /// The watchOS widget extension.
        case watchExtension

        /// *Is this container my own first-class home?* Gates materialising the goal and the
        /// fresh-install day stamp — writes made **for** other processes, which only the owner
        /// may make.
        var ownsSharedStorage: Bool {
            switch self {
            case .phoneApp: true
            case .phoneExtension, .watchApp, .watchExtension: false
            }
        }

        /// *Has my `UserDefaults.standard` ever held WaterBuddy state?* Gates the cached-total
        /// seed and the one-shot migration. An extension's `.standard` is its own `.appex` domain;
        /// a watch's is a different device's.
        var mayHaveLegacyStandardDefaults: Bool {
            switch self {
            case .phoneApp: true
            case .phoneExtension, .watchApp, .watchExtension: false
            }
        }

        /// *Do I have a history surface to draw?* Gates the seven-day roll-up, which is cost
        /// rather than correctness — `recomputeToday()` is deliberately unguarded, so a widget tap
        /// reaches `saveAndRecompute()` on every pour.
        var drawsHistory: Bool {
            switch self {
            case .phoneApp: true
            case .phoneExtension, .watchApp, .watchExtension: false
            }
        }

        /// *May I file notifications for this user?* Gates the reminder reschedule.
        ///
        /// The one question no rule file names and no DocC marks as group bookkeeping, and the
        /// only one whose wrong answer is immediately user-visible: `ReminderPlan.Slot.identifier`
        /// is a pure function of day and hour, so a second notification centre filing the same
        /// plan cannot dedupe against the first.
        var mayFileReminders: Bool {
            switch self {
            case .phoneApp: true
            case .phoneExtension, .watchApp, .watchExtension: false
            }
        }
    }

    /// `UserDefaults(suiteName:)` returns a live object even when the App Group is missing —
    /// it only fails for the app's own bundle identifier or the global domain — and that
    /// object silently degrades to a process-local store. The container URL is the real
    /// entitlement probe, and entitlements cannot change while the process runs, so this
    /// is resolved once.
    nonisolated private static let appGroupContainerExists: Bool = FileManager.default
        .containerURL(forSecurityApplicationGroupIdentifier: appGroupIdentifier) != nil

    /// The App Group suite, or `UserDefaults.standard` when the capability is not enabled.
    // Safe: UserDefaults is thread-safe; it simply predates `Sendable`.
    nonisolated(unsafe) static let sharedDefaults: UserDefaults = {
        guard appGroupContainerExists, let suite = UserDefaults(suiteName: appGroupIdentifier) else {
            #if DEBUG
            print("""
                [WaterBuddy] App Group "\(appGroupIdentifier)" is not available — \
                falling back to UserDefaults.standard. Add the App Groups capability under \
                Signing & Capabilities to share state with extensions.
                """)
            #endif
            return .standard
        }

        migrateIfNeeded(from: .standard, into: suite)
        return suite
    }()

    /// The SwiftData store holding every ``WaterLog``, in the App Group container so the app and
    /// `AddWaterIntent` in the widget extension write to the same file.
    ///
    /// Resolved once, for the same reasons ``sharedDefaults`` is: entitlements cannot change while
    /// the process runs, and opening a `ModelContainer` twice in one process is waste at best.
    ///
    /// **Fails soft, and says so.** When the App Group container is unreachable the store falls
    /// back to the process-local default location, exactly as `sharedDefaults` falls back to
    /// `.standard` — the app keeps working and the widget goes blank, rather than the app
    /// crashing on launch (rule `25-shared-storage`). The final `try!` is reached only if an
    /// in-memory container cannot be created, which would mean SwiftData itself is unusable.
    ///
    /// **Every rung opens through ``WaterBuddyMigrationPlan``**, at its current version, so a store an
    /// earlier build wrote is migrated where it is opened — by the app or by the widget extension, whichever
    /// runs first after an update (spec `2026-11-27-other-drinks-design.md` §3.2). The ladder itself is as it
    /// was.
    @available(watchOS, unavailable, message: "The watch holds no WaterLog store. See rule 25-shared-storage.")
    nonisolated static let sharedModelContainer: ModelContainer = {
        if let container = FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: appGroupIdentifier) {
            let url = container.appending(path: "WaterBuddy.store")
            if let store = try? WaterBuddyMigrationPlan.container(at: url) {
                return store
            }
            #if DEBUG
            print("[WaterBuddy] The water log in the App Group could not be opened.")
            #endif
        } else {
            #if DEBUG
            print("""
                [WaterBuddy] App Group "\(appGroupIdentifier)" is not available — the water log \
                is falling back to a process-local store and the widget will not see it. Add the \
                App Groups capability under Signing & Capabilities.
                """)
            #endif
        }

        if let local = try? WaterBuddyMigrationPlan.container(at: nil) { return local }
        return try! WaterBuddyMigrationPlan.inMemoryContainer()
    }()

    /// Carries state written before the App Groups capability existed into the shared suite,
    /// once. Without this, enabling the capability would look like data loss.
    ///
    /// `source` is `UserDefaults.standard` in production and is a parameter only so the one-shot
    /// can be tested — it runs inside a lazy global that resolves the real App Group, which is not
    /// something a test can stand in front of.
    nonisolated static func migrateIfNeeded(from source: UserDefaults, into suite: UserDefaults) {
        // Only the app can have anything to migrate. An extension's `UserDefaults.standard` is
        // its own bundle's domain, which has never held WaterBuddy's state — so a widget process
        // that resolved the suite first would copy nothing while still burning the one-shot flag,
        // stranding the user's pre-App-Group water in the app's own defaults forever.
        guard role.mayHaveLegacyStandardDefaults else { return }

        guard !suite.bool(forKey: Key.didMigrateFromStandard) else { return }
        defer { suite.set(true, forKey: Key.didMigrateFromStandard) }

        // Never clobber state already in the group — but decide that per key, not by probing one
        // key and abandoning the whole migration. A single key can be present on its own: a widget
        // tap that landed before the app was first opened after the update writes `currentWater`
        // and nothing else, and a whole-set probe on a *different* key would then either strand
        // every value or overwrite the tap.
        for key in [Key.currentWater, Key.dailyGoal, Key.lastActiveDay, Key.isGoalSet] {
            guard suite.object(forKey: key) == nil, let value = source.object(forKey: key) else { continue }
            suite.set(value, forKey: key)
        }
    }

    /// Resolves the shared store — and, first time round, runs the one-shot migration out of
    /// `UserDefaults.standard` — before anything else asks for it.
    ///
    /// Every step here happens anyway, lazily, on the first touch of ``sharedDefaults``. Calling it
    /// deliberately at launch fixes *when*, and that is the point: the migration can only run once
    /// and is the app's to run, so leaving it to whichever code path happens to read the store
    /// first means it lands somewhere nobody chose. It also means the App Groups diagnostic below
    /// fires at launch rather than at some arbitrary later moment.
    ///
    /// - Returns: `false` when the App Group is unreachable — this process is then reading and
    ///   writing its own private defaults, and nothing it stores will ever reach the widget.
    @discardableResult
    nonisolated static func prepareSharedStorage() -> Bool {
        _ = sharedDefaults
        return isSharedStorageAvailable
    }

    /// Nudges WidgetKit after a mutation. A no-op when no widget is installed, and
    /// `nonisolated` so it can be used as a plain `() -> Void` default argument.
    ///
    /// **It reloads the control too.** iOS builds the Control Center control from a value it reads when
    /// it chooses — the Glass its button logs, the language of its title — and a reload is Apple's
    /// documented way to have it read again; this is the doorbell every change to either already rings.
    /// Without it, a press made after an edit logs the previous Glass — measured on the iOS 26.5
    /// simulator, where nothing else reloaded the control between the edit and the press.
    /// All controls rather than one kind, because a shared file may not name a type that lives only in
    /// the widget extension (`LogWaterControl`); iOS only, because the watch targets compile this file
    /// and have no control.
    nonisolated static func requestWidgetReload() {
        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadAllTimelines()
        #if os(iOS)
        if #available(iOS 18.0, *) {
            ControlCenter.shared.reloadAllControls()
        }
        #endif
        #endif
    }

    #if canImport(WatchConnectivity)
    /// Composes the current state into a `WristMirror` — the pure half of publishing, kept separate
    /// from the `WCSession` call so it is testable without a paired watch (`WristPublishTests`).
    nonisolated static func composeWristMirror(
        from defaults: UserDefaults,
        calendar: Calendar,
        now: Date,
        measurementSystem: Locale.MeasurementSystem = Locale.current.measurementSystem
    ) -> WristMirror {
        // Flattened across **every** retained day, not just today's bucket: a watch pour authored
        // while offline, or from a day before the outbox last synced, still needs to be named in
        // `acked` before the watch will retire it — restricting this to today's day-ordinal would
        // strand any pour whose own day has already passed by the time it's folded.
        // A failed read degrades to an empty acked list rather than blocking the mirror
        // entirely — the watch just carries its outbox one round trip longer, which is safe;
        // `ingest(_:)` is the path that must decline outright, because it is the one deciding
        // whether to *apply* a pour rather than merely report what has been.
        let ledger = readAppliedLedger(from: defaults) ?? [:]
        // Newest day **first**: the ids the watch is still holding in its outbox must win the cap,
        // not the ones it retired long ago. An ascending sort here previously kept the OLDEST ids
        // once the ledger exceeded `maximumAckedIds` and silently dropped the newest — which
        // happens in steady state — permanently stranding every pour still genuinely in flight.
        let acked = Array(ledger.sorted { $0.key > $1.key }.flatMap(\.value).prefix(WristMirror.maximumAckedIds))

        // The total through the rollover, never the raw key. This also publishes from `WCSession`'s
        // own activation callback, which can land before this process has run `resetIfNeeded()` —
        // and read raw, a cache still holding yesterday's total would go out under today's
        // `phoneDayStart`, inside a window the watch now trusts (spec §17). `snapshot` applies the
        // same `lastActiveDay` rule the phone's own widget draws by.
        let today = snapshot(defaults: defaults, calendar: calendar, now: now, measurementSystem: measurementSystem)

        return WristMirror(
            schemaVersion: WristMirror.currentSchemaVersion,
            currentWater: today.currentWater,
            dailyGoal: resolveDailyGoal(in: defaults),
            // Home's three as poured in the unit, so the watch logs the whole ounces it draws (§3.3.2).
            servings: resolveServings(in: defaults).map(today.unit.poured),
            languageCode: resolveLanguage(in: defaults).code,
            isGoalSet: resolveIsGoalSet(in: defaults, goal: resolveDailyGoal(in: defaults)),
            composedAt: now,
            phoneDayStart: calendar.startOfDay(for: now),
            phoneDayEnd: nextDayBoundary(after: now, calendar: calendar),
            acked: acked,
            // Home's three, once a library exists: the watch draws what the phone's row draws (D18).
            vessels: resolveVessels(in: defaults)?.home.map { WristMirror.Vessel(glyph: $0.glyph.rawValue, name: $0.name) },
            // The theme the watch draws in, `nil` for Aurora (D18).
            themeCode: resolveTheme(in: defaults).code,
            // The unit resolved here, never the region: the watch draws the phone's (§3.5).
            unitCode: today.unit.code
        )
    }

    /// Sends the current state to the watch. A no-op when `WCSession` isn't supported (e.g. no
    /// paired watch) or hasn't activated yet — `updateApplicationContext` throws in both cases, and
    /// this is a best-effort push: `refresh()`'s own reconcile-on-foreground backstop (rule
    /// `80-notifications`'s equivalent for reminders) is not duplicated here for v1, so a push that
    /// fails silently degrades to "the watch shows a stale mirror until the next successful one" —
    /// stated, not hidden, per rule `75-diagnostics`.
    ///
    /// Takes `defaults` as a parameter rather than reading ``sharedDefaults`` itself — the same
    /// fix rule `85-testing` already required of `reloadWidgets`/`rescheduleReminders`. Every call
    /// site hands this the instance's own injected `defaults`, so a test or preview that forgets
    /// to override `publishWrist:` still cannot leak a read of the real App Group suite merely by
    /// composing a mirror — only the un-guardable `WCSession.default` call below still touches a
    /// real system object, which is why fixtures must still pass a no-op explicitly.
    ///
    /// **Then pushes the same mirror to the watch face when it is news**, through
    /// ``WristLink/pushToFace(_:encoded:after:in:)`` — the context stays the record, and the push only
    /// gets it there sooner (`docs/superpowers/specs/2026-10-07-complication-current-design.md` §4.4).
    /// What it is news *against* is `session.applicationContext`, read before it is overwritten: the
    /// mirror this phone last sent. Should the system ever hand that back empty, the next mirror simply
    /// counts as news, at the cost of one push.
    nonisolated static func requestWristPublish(from defaults: UserDefaults) {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        let mirror = composeWristMirror(from: defaults, calendar: .waterBuddyDay, now: Date())
        guard let data = try? JSONEncoder().encode(mirror) else { return }
        let lastSent = WristLink.decodeMirror(from: session.applicationContext)
        do {
            try session.updateApplicationContext(["mirror": data])
        } catch {
            #if DEBUG
            print("[WaterBuddy] Could not publish the wrist mirror: \(error.localizedDescription)")
            #endif
            return
        }
        #if os(iOS)
        WristLink.pushToFace(mirror, encoded: data, after: lastSent, in: session)
        #endif
    }
    #endif
}

// MARK: - The chosen language

/// The language the product draws in.
///
/// Lives in this file rather than one of its own **because a seventh shared file would change a
/// contract**: `CLAUDE.md` and four rule files name the six `.swift` files compiled into both
/// targets, and `.claude/` is the owner's to edit. This is a stored preference and its resolution,
/// which sits naturally beside ``DataManager/Key`` and ``WaterSnapshot`` — the two other things in
/// here that both processes read.
///
/// `Sendable` and free of isolation, because ``DataManager/snapshot(defaults:calendar:now:)``
/// carries it into a `TimelineProvider`, which has none (rule `43-concurrency`).
enum AppLanguage: String, CaseIterable, Sendable, Identifiable {

    /// Follow the device. **Stored as the absence of the key**, never as a value — the same reading
    /// `isGoalSet` and `remindersEnabled` already use (rule `25-shared-storage`). Writing
    /// `"system"` would make "I never chose" indistinguishable from "I chose to follow", and only
    /// one of those should survive the user later adding a language to their phone.
    case system

    case english = "en"
    case russian = "ru"
    case uzbek = "uz"

    /// Latin American Spanish, the Spanish (Mexico) store page's: one spelling for the stored code, the
    /// `.lproj` and the locale, so figures read *2,000* and times *10:13 a.m.* Every Spanish phone reaches
    /// this table on *Follow device*, Spain's included, by iOS's own matching
    /// (spec `2026-11-26-spanish-and-language-selector-design.md` R1, D1).
    case spanish = "es-419"

    var id: String { rawValue }

    /// What goes in the suite. `nil` for ``system``, which is why the setter *removes* the key.
    ///
    /// `nonisolated` — like `resolveLanguage(in:)`, which returns the `AppLanguage` this is read
    /// from — because `composeWristMirror(from:calendar:now:)` reads it from a `nonisolated static`
    /// context with no `Task` to inherit isolation from. Without this, the `WaterBuddy` app
    /// target's own `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` infers this property `@MainActor`,
    /// and every other existing reader happens to dodge the resulting warning only by being
    /// main-actor already or by sitting inside an unannotated `Task { }` (which the same default
    /// isolation setting also infers as `@MainActor`) — `composeWristMirror` is the first caller
    /// with neither escape, so the warning was latent rather than hypothetical (rule
    /// `43-concurrency`).
    nonisolated var code: String? { self == .system ? nil : rawValue }

    /// The shipped localisations, in the order the picker offers them under *Follow device*. A new
    /// language goes last, so nobody's list moves (spec `2026-11-26-spanish-and-language-selector-design.md` D2).
    ///
    /// `theOfferedLanguagesAreExactlyTheOnesShipped` pins this against the `.lproj` folders that
    /// are actually in the bundle — an entry here with no strings behind it would silently draw
    /// English while claiming otherwise, and a user's own language is the one thing they can check.
    nonisolated static let selectable: [AppLanguage] = [.english, .russian, .uzbek, .spanish]

    /// Reads a stored code, falling back to ``system`` for anything unrecognised.
    ///
    /// **Fail soft, and say so** (rule `75-diagnostics`): a corrupt suite, or a build that once
    /// shipped a language this one does not, must leave the app on the device language rather than
    /// blank. `"system"` is rejected too — it is a case name, never a stored value.
    ///
    /// `nonisolated`, as ``code`` is: ``resolveLanguage(in:)`` and the Live Activity's content
    /// (``LiveWaterAttributes/ContentState/snapshot(stale:)``) call it from no actor, and the app target's default
    /// isolation would otherwise infer it `@MainActor` and warn there (rule `43-concurrency`).
    nonisolated init(code: String?) {
        guard let code,
              let match = AppLanguage(rawValue: code),
              match != .system
        else {
            #if DEBUG
            if let code, !code.isEmpty {
                print("WaterBuddy: unrecognised language code — following the device instead")
            }
            #endif
            self = .system
            return
        }
        self = match
    }

    /// The bundle every string is resolved through.
    ///
    /// ``system`` is `Bundle.main`, which is ordinary iOS behaviour. The rest are the `.lproj`
    /// inside it — **including English**, which is why the catalogues carry explicit `en` values:
    /// without them the development language lives in the binary with no `en.lproj`, and choosing
    /// *English* on a Russian phone would resolve through `Bundle.main` and draw Russian.
    ///
    /// `nonisolated`, as ``code`` is: `DataManager.requestReminderReschedule`'s queued operation reads
    /// it once, off the main actor, for the reminder's button and its copy alike. It reads only
    /// `Bundle.main` and ``code``.
    nonisolated var bundle: Bundle {
        guard let code,
              let url = Bundle.main.url(forResource: code, withExtension: "lproj"),
              let resolved = Bundle(url: url)
        else {
            #if DEBUG
            if code != nil {
                print("WaterBuddy: no strings bundle for the chosen language — following the device")
            }
            #endif
            return .main
        }
        return resolved
    }

    /// The locale to format numbers and dates against.
    ///
    /// Set alongside the bundle, or the strings would switch while `4 500` kept the device's
    /// grouping separator — half-translated is worse than untranslated, because it looks like a bug
    /// in the app rather than a language it does not have.
    var locale: Locale {
        guard let code else { return .autoupdatingCurrent }
        return Locale(identifier: code)
    }

    /// What the picker shows.
    ///
    /// Each language **names itself in its own script**, untranslated: a picker listing "Russian"
    /// in English is unreadable to precisely the person looking for it. Only *Follow device* is
    /// localised, which is why this takes a bundle rather than being a plain property.
    func name(in bundle: Bundle) -> String {
        switch self {
        case .system: bundle.localizedString(forKey: "Follow device", value: "Follow device", table: nil)
        case .english: "English"
        case .russian: "Русский"
        case .uzbek: "O‘zbekcha"
        case .spanish: "Español"
        }
    }

    /// The word the language sheet draws beside a language's name: a greeting in that language's own words,
    /// **untranslated, as the name is** — it is how the language sounds, not a word about it. *Follow device*
    /// names a behaviour and has none (spec `2026-11-26-spanish-and-language-selector-design.md` §4.2, D3a).
    nonisolated var greeting: String? {
        switch self {
        case .system: nil
        case .english: "Hello"
        case .russian: "Привет"
        case .uzbek: "Salom"
        case .spanish: "Hola"
        }
    }

    /// The language *Follow device* draws today, from the bundle's own resolution of the phone's languages —
    /// `Bundle.main.preferredLocalizations` — so English on a phone in a language the app does not ship, and
    /// never a guess from the phone's settings (spec §4.2, D5). The sheet names it under *Follow device*.
    ///
    /// Read through ``selectable`` and ``code``, both `nonisolated`, rather than `init(rawValue:)`, which this
    /// target's default isolation infers onto the main actor (``code``'s reason).
    nonisolated static func drawnOnFollowDevice(preferredLocalizations: [String]) -> AppLanguage {
        for localization in preferredLocalizations {
            if let match = selectable.first(where: { $0.code == localization }) { return match }
        }
        return .english
    }
}

/// The theme the app draws in — Aurora until the user chooses another (spec `2026-11-22-set-c-design.md` D9).
///
/// **Stored as ``AppLanguage`` is**: its code under `Key.theme`, and Aurora as the key's absence, so "never chose"
/// and "chose Aurora" are one state. Beside `AppLanguage` for its reason: the snapshot and the mirror carry it, and
/// no seventh shared file is added (rule `40-widget`). Its palette is ``palette`` (`WaterSurface.swift`).
nonisolated enum AppTheme: String, CaseIterable, Sendable, Identifiable {
    case aurora, lagoon, dusk, midnight, bloom

    var id: String { rawValue }

    /// What goes in the suite: `nil` for Aurora, which is why the setter removes the key.
    var code: String? { self == .aurora ? nil : rawValue }

    /// Reads a stored code — Aurora for none, and for one this build does not know, said under `#if DEBUG`
    /// (rule `75-diagnostics`). `"aurora"` is accepted and is Aurora.
    init(code: String?) {
        guard let code, let match = AppTheme(rawValue: code) else {
            #if DEBUG
            if let code, !code.isEmpty {
                print("WaterBuddy: unrecognised theme code — drawing Aurora instead")
            }
            #endif
            self = .aurora
            return
        }
        self = match
    }

    /// The theme's name, as the Appearance card draws it and VoiceOver speaks it.
    var nameKey: String {
        switch self {
        case .aurora: "Aurora"
        case .lagoon: "Lagoon"
        case .dusk: "Dusk"
        case .midnight: "Midnight"
        case .bloom: "Bloom"
        }
    }
}

// MARK: - The vessel library

/// One vessel the user can pour from — one of the standard three, or one of their own (spec
/// `2026-11-22-set-c-design.md` §3.6).
///
/// **The standard three keep their glyph and their translated name**, and are never deleted: `name` is `nil` for
/// them and their id is one of ``standardIDs``. A user's vessel has a UUID's string for an id and the name they
/// typed. `nonisolated`, because the widget's snapshot and the mirror composer read it (rule `43-concurrency`).
nonisolated struct Vessel: Codable, Sendable, Equatable, Identifiable {
    let id: String
    let glyph: VesselGlyph
    /// `nil` for a standard vessel, whose name is translated; the user's own words otherwise.
    let name: String?
    let amount: Int

    /// The standard three's ids, in their own places: Cup, Glass, Bottle.
    static let standardIDs = ["cup", "glass", "bottle"]

    /// The longest name, in `Character`s (D10) — what Home's caption and the watch's label can carry on one line.
    static let nameLimit = 20

    var isStandard: Bool { Self.standardIDs.contains(id) }

    /// The standard vessel of `slot` — 0 Cup, 1 Glass, 2 Bottle — wearing `amount`.
    static func standard(_ slot: Int, amount: Int) -> Vessel {
        Vessel(id: standardIDs[slot], glyph: VesselGlyph.standardThree[slot], name: nil, amount: amount)
    }

    /// `typed`, trimmed, if it can be a name — one to ``nameLimit`` characters, on one line — or `nil`.
    static func validName(_ typed: String) -> String? {
        let trimmed = typed.trimmingCharacters(in: .whitespacesAndNewlines)
        guard (1...nameLimit).contains(trimmed.count), !trimmed.contains(where: \.isNewline) else { return nil }
        return trimmed
    }

    /// The name drawn: the user's own words, or the standard vessel's, translated in `bundle`.
    func name(in bundle: Bundle) -> String {
        if let name { return name }
        let key = glyph.standardNameKey ?? "Glass"
        return bundle.localizedString(forKey: key, value: key, table: nil)
    }

    /// Whether this vessel keeps every rule a stored one must: a standard one wears its own glyph and no name;
    /// one of the user's has a valid name; every amount is in `1...maximumDailyIntake`.
    var isWellFormed: Bool {
        guard (1...DataManager.maximumDailyIntake).contains(amount) else { return false }
        if let index = Self.standardIDs.firstIndex(of: id) {
            return name == nil && glyph == VesselGlyph.standardThree[index]
        }
        guard let name, Self.validName(name) == name else { return false }
        return true
    }
}

/// Every vessel the user has: Home's three, positional, and up to nine more (spec `2026-11-22-set-c-design.md`
/// §3.6). Stored whole under `Key.vessels`; **validated on the way out and discarded whole** on any anomaly, as
/// the servings triple is (rule `20-state`).
///
/// Every change below is a pure function returning the next library, or `nil` when the change is refused — so
/// `DataManager` can never write a library this type would refuse to read.
nonisolated struct VesselLibrary: Codable, Sendable, Equatable {
    /// Home's three, positional: `home[DataManager.usualSlot]` is the Glass every one-tap door logs.
    let home: [Vessel]
    /// The rest, at most ``moreLimit``, in the order they were added or moved.
    let more: [Vessel]

    /// Nine more beside Home's three: twelve in all (D10).
    static let moreLimit = 9

    /// A library that was never made: the standard three in their own places, wearing `amounts`.
    static func standard(amounts: [Int]) -> VesselLibrary {
        VesselLibrary(
            home: (0..<3).map { Vessel.standard($0, amount: amounts.indices.contains($0) ? amounts[$0] : DataManager.defaultServings[$0]) },
            more: []
        )
    }

    /// Home's three amounts — what `Key.servings` holds, and every one-tap door reads.
    var amounts: [Int] { home.map(\.amount) }

    var all: [Vessel] { home + more }

    func vessel(id: String) -> Vessel? { all.first { $0.id == id } }

    /// Every rule a stored library keeps: exactly three on Home, at most nine more, every id once, the standard
    /// three present, and every vessel well formed.
    var isValid: Bool {
        guard home.count == 3, more.count <= Self.moreLimit else { return false }
        let ids = all.map(\.id)
        guard Set(ids).count == ids.count, Vessel.standardIDs.allSatisfy(ids.contains) else { return false }
        return all.allSatisfy(\.isWellFormed)
    }

    /// Whether Home holds Cup, Glass and Bottle in their own places — when *Use the standard vessels* has nothing to do.
    var isStandardOnHome: Bool { home.map(\.id) == Vessel.standardIDs }

    /// A vessel of the user's own, added to *More vessels* under `id`.
    func adding(glyph: VesselGlyph, name typed: String, amount: Int, id: String) -> VesselLibrary? {
        guard more.count < Self.moreLimit, let name = Vessel.validName(typed) else { return nil }
        let next = VesselLibrary(home: home, more: more + [Vessel(id: id, glyph: glyph, name: name, amount: amount)])
        return next.isValid ? next : nil
    }

    /// `id` changed in place. A standard vessel changes its amount alone; one of the user's, all three.
    func updating(id: String, glyph: VesselGlyph, name typed: String?, amount: Int) -> VesselLibrary? {
        guard let old = vessel(id: id) else { return nil }
        let updated: Vessel
        if old.isStandard {
            guard glyph == old.glyph, typed == nil else { return nil }
            updated = Vessel(id: id, glyph: glyph, name: nil, amount: amount)
        } else {
            guard let typed, let name = Vessel.validName(typed) else { return nil }
            updated = Vessel(id: id, glyph: glyph, name: name, amount: amount)
        }
        let swap = { (vessel: Vessel) in vessel.id == id ? updated : vessel }
        let next = VesselLibrary(home: home.map(swap), more: more.map(swap))
        return next.isValid ? next : nil
    }

    /// One of the user's vessels, removed from *More vessels*. Never a standard vessel, never one on Home.
    func deleting(id: String) -> VesselLibrary? {
        guard let index = more.firstIndex(where: { $0.id == id }), !more[index].isStandard else { return nil }
        var rest = more
        rest.remove(at: index)
        return VesselLibrary(home: home, more: rest)
    }

    /// `id` put in Home's `slot`. From *More vessels* it trades places with the vessel standing there; from
    /// another slot on Home, the two slots trade.
    func puttingOnHome(id: String, slot: Int) -> VesselLibrary? {
        guard home.indices.contains(slot) else { return nil }
        var home = self.home
        var more = self.more
        if let from = home.firstIndex(where: { $0.id == id }) {
            home.swapAt(from, slot)
        } else if let from = more.firstIndex(where: { $0.id == id }) {
            (home[slot], more[from]) = (more[from], home[slot])
        } else {
            return nil
        }
        return VesselLibrary(home: home, more: more)
    }

    /// Cup, Glass and Bottle back in their own places; whatever stood there joins *More vessels* after the rest.
    /// Nothing is deleted — the free way back for a lapsed holder (D5).
    func standardOnHome() -> VesselLibrary {
        VesselLibrary(
            home: Vessel.standardIDs.compactMap(vessel(id:)),
            more: more.filter { !$0.isStandard } + home.filter { !$0.isStandard }
        )
    }

    /// Home's three amounts replaced together — the `servings` setter's path while a library exists.
    func withHomeAmounts(_ amounts: [Int]) -> VesselLibrary? {
        guard amounts.count == home.count else { return nil }
        let next = VesselLibrary(
            home: zip(home, amounts).map { Vessel(id: $0.id, glyph: $0.glyph, name: $0.name, amount: $1) },
            more: more
        )
        return next.isValid ? next : nil
    }
}

/// One library at a time, for `.sheet(item:)` (rule `50-views`): the id is constant, so an edit made while the
/// sheet is open never closes and reopens it. `nonisolated`, as the type it extends is (rule `43-concurrency`).
extension VesselLibrary: Identifiable {
    nonisolated var id: String { "library" }
}

// MARK: - Resolving strings in the view tree

private struct StringsBundleKey: EnvironmentKey {
    /// `Bundle.main` is ordinary iOS behaviour, so a view that never had the value injected — a
    /// preview, a detached subtree — draws the device language rather than nothing.
    static let defaultValue: Bundle = .main
}

extension EnvironmentValues {

    /// The bundle every localised string in this subtree is resolved through.
    ///
    /// Injected once at each root from ``DataManager/language``, and read by every view that draws
    /// text. **This is why the language can change without a relaunch**: iOS resolves
    /// `Bundle.main`'s localisation once at launch and never again, so the only way to switch live
    /// is to stop asking `Bundle.main` and ask a bundle we choose.
    ///
    /// It is an environment value rather than a parameter because the tree is deep — `WaterVessel`
    /// and `ServingRow` are three levels below the model — and threading a `Bundle` through every
    /// initialiser would be the kind of magic-free that turns into noise.
    var strings: Bundle {
        get { self[StringsBundleKey.self] }
        set { self[StringsBundleKey.self] = newValue }
    }
}

extension Bundle {

    /// A sentence from a key with arguments, formatted with `locale`: a count takes the plural form
    /// its language gives it, and every figure is grouped the way the language groups it.
    ///
    /// **The locale chooses the form, not this bundle.** Foundation reads a key's plural variations
    /// by the locale handed to the format; with none, it does not take the form from the app's
    /// language — on an English phone the Russian table gave *Добавить 5 миллилитра*
    /// (spec 2026-10-16 §2). Formatted with a locale, a `%d` is grouped too, which is why VoiceOver is
    /// handed *2,000* as the screen draws it (rule `50-views`).
    ///
    /// `nonisolated`, as ``figure(_:_:locale:)`` is, so a suite off the main actor can pin it and the
    /// widget's views can call it. Here, beside it, because every bundle that draws a sentence compiles
    /// this file and the shared set does not grow (rule `15-project`).
    nonisolated func localized(_ key: String, _ arguments: any CVarArg..., locale: Locale) -> String {
        String(format: localizedString(forKey: key, value: nil, table: nil),
               locale: locale, arguments: arguments)
    }

    /// A sentence with volumes in it: each figure grouped the way `locale` groups a number, then
    /// set into the `%n$@` key this bundle resolves.
    ///
    /// The keys it serves were written as `%n$@` when a `%1$d` key could not group: formatted
    /// without a locale, `String(format:)` prints `1300` in every language. ``localized(_:_:locale:)``
    /// formats with one and groups a `%d` too, so the two give the same figures; these keys stay as
    /// they are (spec 2026-10-16 §3.7). Spoken figures are grouped as well — VoiceOver is handed
    /// *2,000 millilitres* where the screen draws *2,000 ml* (rule `50-views`).
    ///
    /// Here, beside the strings environment it reads from, because every bundle that draws a
    /// volume compiles this file and the shared set does not grow (rule `15-project`).
    /// `nonisolated`, so a suite off the main actor can pin it.
    nonisolated func figure(_ key: String, _ volumes: Int..., locale: Locale) -> String {
        String(
            format: localizedString(forKey: key, value: nil, table: nil),
            arguments: volumes.map { $0.formatted(.number.locale(locale)) }
        )
    }
}

// MARK: - The unit a volume is shown in

/// The unit a volume is drawn and spoken in: millilitres, or US fluid ounces (roadmap 1.7.1, spec
/// `2026-12-15-release-1-7-design.md` §3). **A reading of millilitres, never a record of its own**: every volume is
/// stored, passed and logged as whole millilitres, and this type alone converts — to draw or speak a figure, or to keep
/// one the user set in ounces (rule `20-state`).
///
/// A US fluid ounce is 231 cubic inches ÷ 128 = 29.5735295625 ml, exactly ``numerator`` ⁄ ``denominator``, so every
/// conversion is one division of whole numbers, as `GoalSuggestion`'s pounds are — no `Double` holds a volume (rule
/// `60-design-system`) — and saturates rather than overflowing.
///
/// **Its roundings agree with each other** (§3.3): a figure shown is the nearest whole ounce; one set in ounces is kept
/// as the fewest whole millilitres that hold it, so it reads back the same and a day of such servings adds up; a vessel
/// pours its shown ounces, kept; a total beside its goal never reads the goal's figure early.
///
/// `nonisolated` and `Sendable`, Foundation only, as `Caffeine` is: the widget's read path, the watch and suites off
/// the main actor read it (rule `43-concurrency`). Here, because all four targets compile this file and the shared set
/// does not grow (rule `15-project`).
nonisolated enum VolumeUnit: String, CaseIterable, Sendable {
    case millilitres = "ml"
    case fluidOunces = "floz"

    /// A US fluid ounce is `numerator ⁄ denominator` millilitres: 29.5735295625, exactly.
    static let numerator = 473_176_473
    static let denominator = 16_000_000

    /// The largest magnitude ``shown(_:)`` and ``kept(_:)`` convert exactly; past it a figure saturates. Neither is
    /// reached by a volume this app holds — a month at the daily cap is 3.1 million ml — but nothing handed in traps.
    private static let shownCeiling = (Int.max - numerator) / (2 * denominator)
    private static let keptCeiling = (Int.max - denominator) / numerator

    /// The stored code — ``DataManager/Key/volumeUnit``'s value — and the mirror's and the activity's.
    var code: String { rawValue }

    /// Its name's key in the app's catalogue, for Settings' *Units*: one string for sight and speech.
    var nameKey: String {
        switch self {
        case .millilitres: "Millilitres"
        case .fluidOunces: "Fluid ounces"
        }
    }

    /// A stored code; `nil` for none, and for one this build does not know, which then reads as absent.
    init?(code: String?) {
        guard let code, let unit = VolumeUnit(rawValue: code) else { return nil }
        self = unit
    }

    /// The unit a region measures in, while the user has chosen none: fluid ounces where it measures in US units,
    /// millilitres everywhere else, the UK's included. The region, never the app's language, as the welcome's kilograms
    /// and pounds (spec §3.1, D7, D8).
    init(measurementSystem: Locale.MeasurementSystem) {
        self = measurementSystem == .us ? .fluidOunces : .millilitres
    }

    /// The figure drawn for `millilitres`: in fluid ounces the nearest whole ounce,
    /// `(2 · ml · 16,000,000 + 473,176,473) ÷ (2 · 473,176,473)` — a tie cannot happen, since the numerator is odd and the
    /// divisor even — and in millilitres the millilitres. A negative figure converts as its magnitude, signed.
    func shown(_ millilitres: Int) -> Int {
        guard self == .fluidOunces else { return millilitres }
        let magnitude = Int(min(millilitres.magnitude, UInt(Self.shownCeiling)))
        let figure = (2 * magnitude * Self.denominator + Self.numerator) / (2 * Self.numerator)
        return millilitres < 0 ? -figure : figure
    }

    /// The millilitres kept for a figure set in this unit: in fluid ounces the fewest whole millilitres that hold it,
    /// `⌈figure · 473,176,473 ÷ 16,000,000⌉`, so ``shown(_:)`` reads it back as the same figure.
    func kept(_ figure: Int) -> Int {
        guard self == .fluidOunces else { return figure }
        let magnitude = Int(min(figure.magnitude, UInt(Self.keptCeiling)))
        let millilitres = (magnitude * Self.numerator + Self.denominator - 1) / Self.denominator
        return figure < 0 ? -millilitres : millilitres
    }

    /// Whether `millilitres` is a whole figure in this unit — kept from one. A serving that is not, in fluid ounces, is
    /// drawn *≈ 8 fl oz* (§3.3.4, E5). Always, in millilitres.
    func isWhole(_ millilitres: Int) -> Bool {
        kept(shown(millilitres)) == millilitres
    }

    /// What a vessel of `millilitres` pours in this unit: in fluid ounces its shown figure, kept, and never less than one
    /// ounce — a 250 ml Glass shows 8 fl oz and pours 237 ml — so every pour adds up (§3.3.2, E4). The vessel's stored
    /// amount does not change. In millilitres, the millilitres.
    func poured(_ millilitres: Int) -> Int {
        guard self == .fluidOunces else { return millilitres }
        return kept(max(1, shown(millilitres)))
    }

    /// `millilitres` on a menu of whole steps: the nearest multiple of `step` in this unit, half up, rounded **once** —
    /// never to the ounce and then to the step, which can land a step away (2,543 ml is 86 fl oz to the ounce, which
    /// rounds to 88, and 84 in one rounding). The welcome's suggestion lands on its slider's step through it (spec
    /// `2026-12-15-release-1-7-design.md` §3.4). A step of 1 or less is ``shown(_:)``. Saturating, its sign kept.
    func shown(_ millilitres: Int, toTheNearest step: Int) -> Int {
        guard step > 1 else { return shown(millilitres) }
        let step = min(step, Self.largestStep)
        let figure: Int
        switch self {
        case .millilitres:
            let magnitude = Int(min(millilitres.magnitude, UInt(Int.max - step)))
            figure = (magnitude + step / 2) / step * step
        case .fluidOunces:
            // ml ÷ (step × 29.5735295625), half up, in whole numbers:
            // (2 · ml · 16,000,000 + step · 473,176,473) ÷ (2 · step · 473,176,473), then back onto the step.
            let ceiling = (Int.max - step * Self.numerator) / (2 * Self.denominator)
            let magnitude = Int(min(millilitres.magnitude, UInt(ceiling)))
            figure = (2 * magnitude * Self.denominator + step * Self.numerator) / (2 * step * Self.numerator) * step
        }
        return millilitres < 0 ? -figure : figure
    }

    /// The largest step ``shown(_:toTheNearest:)`` takes, so `step × numerator` cannot overflow: far past any menu.
    private static let largestStep = 1_000_000

    /// A total drawn beside its goal: never the goal's figure before the goal is reached (§3.3.3). Below the goal it
    /// reads at most one under the goal's figure — 1,997 ml would otherwise read 68 of 68 fl oz.
    func total(_ millilitres: Int, against goal: Int) -> Int {
        let figure = shown(millilitres)
        guard millilitres < goal else { return figure }
        return max(0, min(figure, shown(goal) - 1))
    }

    /// What is left of the goal: the goal's figure less ``total(_:against:)``, so the two always add up to the goal's
    /// figure and nothing is left only once the goal is reached.
    func remaining(_ millilitres: Int, of goal: Int) -> Int {
        guard millilitres < goal else { return 0 }
        return shown(goal) - total(millilitres, against: goal)
    }

    /// A gap — how far behind, how far short, another so much — drawn: never nothing while there is one.
    func gap(_ millilitres: Int) -> Int {
        guard millilitres > 0 else { return 0 }
        return max(1, shown(millilitres))
    }

    /// The key a figure in this unit is drawn or spoken through: `millilitreKey` itself, or in fluid ounces its twin,
    /// named after it — *ml* becomes *fl oz* and *millilitres* *fluid ounces* — so a key and its twin sit side by side in
    /// every catalogue, and one choice is made here for every surface (§3.6). Never handed a key a figure in this unit
    /// does not reach: caffeine's strengths per 100 ml stay millilitres (E7). `LocalizationTests` holds every twin.
    func key(_ millilitreKey: String) -> String {
        guard self == .fluidOunces else { return millilitreKey }
        guard millilitreKey != "ml" else { return "fl oz" }
        return millilitreKey
            .replacingOccurrences(of: "millilitres", with: "fluid ounces")
            .replacingOccurrences(of: " ml", with: " fl oz")
    }
}

private struct VolumeUnitKey: EnvironmentKey {
    /// Millilitres, the unit every figure was drawn in before 1.7, for a preview or a detached subtree.
    static let defaultValue: VolumeUnit = .millilitres
}

extension EnvironmentValues {

    /// The unit every volume in this subtree is drawn and spoken in — injected at each root beside ``strings`` and
    /// `\.locale`: the manager's on the phone, the snapshot's in a widget, the mirror's on the watch (rule `50-views`).
    var volumeUnit: VolumeUnit {
        get { self[VolumeUnitKey.self] }
        set { self[VolumeUnitKey.self] = newValue }
    }
}

// MARK: - Per-day history

/// One day's water, as a plain value.
///
/// **Declared at file scope inside `DataManager.swift`, and that is not arbitrary.**
/// ``DataManager`` publishes `[DaySummary]`, and `DataManager.swift` is one of the six files
/// compiled into the widget extension through `membershipExceptions`. A `DaySummary` living in its
/// own app-only file would therefore be a type the extension's copy of `DataManager` references
/// and cannot see — a break that appears *only* in the separate widget build, which the app
/// scheme's green test run never touches (rule `15-project`). ``WaterSnapshot`` and ``AppLanguage``
/// sit here for the same reason.
///
/// **There is deliberately no `goal` field.** ``DataManager/dailyGoal`` is a single scalar
/// overwritten in place, and ``WaterLog`` carries no goal, so nothing in either store can say what
/// the goal *was* on a past day — `resolveIsGoalSet(in:goal:)` is the only historical inference in
/// the product and it yields neither a value nor a date. A per-day `goal` here would be today's
/// figure stamped onto every bar while looking like a record, and the next reader would believe it.
/// The screen compares against the current goal and says so; see `HistoryView`.
struct DaySummary: Sendable, Equatable {

    /// The local day as `yyyyMMdd`, from ``DataManager/dayOrdinal(for:in:)`` — the one day
    /// representation this product has (rule `30-rollover`).
    ///
    /// This is the identity. Two summaries are the same day when their ordinals match, never when
    /// their ``date``s do.
    let dayOrdinal: Int

    /// Millilitres logged on that day, saturated at ``DataManager/maximumDailyIntake``.
    let total: Int

    /// The start of that local day, **for formatting the day's label and nothing else** — the week
    /// card's weekday letters, and History's heading and spoken names for a past day.
    ///
    /// It is safe here for one reason: a `DaySummary` is derived on every read and never stored.
    /// Rule `30-rollover`'s ban is on *persisting* a day as an instant — a stored `Date` has to be
    /// re-interpreted under whatever zone is current when it is read back, which is how a user
    /// flying west loses a day. Nothing here survives long enough for that, and ``dayOrdinal`` and
    /// this field are computed from the same walked date in ``series(from:days:endingOn:in:)``, so
    /// they cannot disagree.
    ///
    /// **Do not persist this, and do not compare on it.** A screen needs it because `Date` is what
    /// `.dateTime` formats, and that formatting has to resolve through the environment's
    /// locale so the label follows the in-app language picker rather than the device
    /// (rule `70-privacy`).
    let date: Date
}

extension DaySummary {

    /// The `days` local days ending on the day containing `now`, oldest first, each as its ordinal
    /// and its start — the one walk ``series(from:days:endingOn:in:)`` and
    /// ``WaterSnapshot/week(endingOn:calendar:)`` both take, so History's card and the week widget
    /// cannot name different days. Non-positive `days` yields `[]`.
    nonisolated static func window(days: Int, endingOn now: Date, in calendar: Calendar) -> [(ordinal: Int, date: Date)] {
        guard days > 0 else { return [] }

        let today = calendar.startOfDay(for: now)

        // Walked with `date(byAdding: .day,)`, never by subtracting 86,400 seconds — a DST day is
        // 23 or 25 hours long and a seconds-based walk silently drops or repeats one
        // (rule `30-rollover`).
        return (0..<days).reversed().compactMap { offset in
            calendar.date(byAdding: .day, value: -offset, to: today).map {
                (DataManager.dayOrdinal(for: $0, in: calendar), $0)
            }
        }
    }

    /// The last `days` local days ending on the day containing `now`, oldest first.
    ///
    /// Always returns exactly `days` entries, zero-filling a day nobody drank on: a window that
    /// omitted empty days would draw a seven-bar axis describing some other number of days, and
    /// the average below would divide by the wrong denominator.
    ///
    /// Grouping happens in Swift, after the fetch, because it cannot happen in the store. A
    /// SwiftData `#Predicate` cannot call `Calendar` or group, so the only expressible form is a
    /// comparison against pre-computed bounds — which is what `readLogs(from:to:)` does — and
    /// ``WaterLog`` may never gain a day column to index instead (rule `30-rollover`).
    ///
    /// The day each serving lands in is derived from its `timestamp` under the calendar passed in,
    /// so buckets move if the device's zone moves. That is the deliberate cost of recording an
    /// instant rather than a day, and `theSameInstantsRegroupUnderAWestwardTimeZone` pins it.
    ///
    /// - Parameters:
    ///   - logs: rows to roll up. Anything outside the window is ignored, so a caller may hand over
    ///     a wider fetch without filtering first.
    ///   - days: how many days the window spans. Non-positive yields `[]` rather than trapping,
    ///     the way `ReminderPlan.slots` bounds its own loop.
    ///   - now: the instant whose local day ends the window.
    ///   - calendar: the injected day calendar — `Calendar.waterBuddyDay` in production, never
    ///     `Calendar.current`.
    nonisolated static func series(
        from logs: [WaterLog],
        days: Int,
        endingOn now: Date,
        in calendar: Calendar
    ) -> [DaySummary] {
        let window = Self.window(days: days, endingOn: now, in: calendar)

        var totals: [Int: Int] = [:]
        for log in logs {
            let ordinal = DataManager.dayOrdinal(for: log.timestamp, in: calendar)
            // Saturate rather than overflow. A corrupt `Int.max` row traps a plain `+` and crashes
            // the app instead of degrading (rule `20-state`).
            let (sum, overflowed) = (totals[ordinal] ?? 0).addingReportingOverflow(log.amount)
            totals[ordinal] = overflowed ? DataManager.maximumDailyIntake : min(sum, DataManager.maximumDailyIntake)
        }

        return window.map {
            DaySummary(dayOrdinal: $0.ordinal, total: totals[$0.ordinal] ?? 0, date: $0.date)
        }
    }

    /// The mean daily volume across the whole window, in whole millilitres.
    ///
    /// Empty days are part of the denominator — they are days the user drank nothing, not days that
    /// did not happen. Integer division, because a volume is an `Int` everywhere in this product
    /// and a `Double` may only ever be a drawing fraction.
    nonisolated static func average(of series: [DaySummary]) -> Int {
        guard !series.isEmpty else { return 0 }
        let total = series.reduce(0) { running, day in
            let (sum, overflowed) = running.addingReportingOverflow(day.total)
            return overflowed ? Int.max : sum
        }
        return total / series.count
    }

    /// The largest single day in the window, or `0` for an empty one.
    nonisolated static func best(of series: [DaySummary]) -> Int {
        series.map(\.total).max() ?? 0
    }

    /// Whether this day's water reached `goal` — the one comparison a bar's colour, the streak
    /// and the *Goal met* count share.
    nonisolated func reached(_ goal: Int) -> Bool {
        total >= goal
    }

    /// How many days of `series` reached `goal`: the week card's *Goal met*.
    ///
    /// A plain count, today included once it gets there. Every day is judged against the one
    /// `goal` handed in, for ``streak(of:goal:)``'s reason: no past goal is stored.
    nonisolated static func daysMet(in series: [DaySummary], goal: Int) -> Int {
        series.filter { $0.reached(goal) }.count
    }

    /// How many days in a row the goal was reached, counted back from the end of `series`.
    ///
    /// The last entry is **today**, and today is still open: it joins the run once it has reached
    /// the goal, and does not break one before then. So the count starts from today if today has
    /// reached it, otherwise from yesterday.
    ///
    /// Every day is judged against the one `goal` handed in. No past goal is stored
    /// (``DaySummary`` deliberately has no `goal` field), so this is the current goal — raising
    /// it can shorten a run, and the week card already says "Measured against your current goal".
    nonisolated static func streak(of series: [DaySummary], goal: Int) -> Int {
        closedDays(of: series, goal: goal).reversed().prefix { $0.reached(goal) }.count
    }

    /// Whether the run ``streak(of:goal:)`` counts reaches the window's oldest day — in which
    /// case the real run may be longer than this window can show, and the caller should look
    /// further back.
    nonisolated static func streakFillsWindow(_ series: [DaySummary], goal: Int) -> Bool {
        let days = closedDays(of: series, goal: goal)
        return !days.isEmpty && days.allSatisfy { $0.reached(goal) }
    }

    /// The days a run is counted over: the whole window, less a today that has not reached the
    /// goal yet.
    nonisolated private static func closedDays(of series: [DaySummary], goal: Int) -> ArraySlice<DaySummary> {
        guard let today = series.last, !today.reached(goal) else { return series[...] }
        return series.dropLast()
    }
}

// MARK: - A month

/// One month of the user's water, as History's Month view draws it (spec
/// `2026-10-22-month-view-design.md` §3.5, §3.7).
///
/// **At file scope in this file, for ``DaySummary``'s reason.** ``DataManager`` publishes it, and every
/// target that compiles `DataManager.swift` — the widget extension and both watch targets beside the
/// app — must see the type, though only the app draws it. It is derived on every read and stored
/// nowhere.
///
/// **Every day is judged against the goal handed in** — the current one, because no past goal is
/// recorded (``DaySummary``'s ruling). History says so under the grid.
///
/// **Which days count is the streak's rule, a month wide.** A past month counts every day; this month
/// the days before today, and today once it has reached the goal, so a morning never reads *17 / 21*;
/// the first month counts from the day of the first serving, so an install on the 15th is not averaged
/// over fourteen empty days. A day still to come counts in nothing, the total included (plan M5).
nonisolated struct MonthHistory: Sendable, Equatable, Identifiable {

    /// One day of the month, with what History draws for it worked out here — the view judges
    /// nothing against the goal (rule `50-views`).
    nonisolated struct Day: Sendable, Equatable {
        let summary: DaySummary
        /// Whether it counts toward the month's figures.
        let isCounted: Bool
        /// Whether History may open it: on or after the first serving's day, and not after today.
        let canOpen: Bool
        let isToday: Bool
        /// Whether its water reached the goal.
        let isMet: Bool
        /// Its ring's arc — a drawing fraction, clamped to `0...1`, the one place a `Double` may stand
        /// for water.
        let fraction: Double
    }

    /// A neighbouring month: the ordinal of its 1st, and its first instant **for formatting an arrow's
    /// label and nothing else**, as ``DaySummary/date`` is (plan M2).
    nonisolated struct Neighbour: Sendable, Equatable {
        let firstDay: Int
        let start: Date
    }

    /// The month's name: the ordinal of its 1st (``DataManager/dayOrdinal(for:in:)``).
    let firstDay: Int

    /// The weekday of its 1st on the model's calendar, `1` for Sunday. History lays it under the app's
    /// own first weekday (`HistoryView.monthGrid(dayCount:weekdayOfFirst:firstWeekday:)`).
    let weekdayOfFirst: Int

    /// Every day of the month, the 1st first.
    let days: [Day]

    let daysMet: Int
    let daysCounted: Int

    /// The longest run of met days inside the month. A run does not carry over from the month before.
    let bestRun: Int

    /// Every millilitre logged in the month up to today, today's included.
    let total: Int

    /// The counted days' water over the counted days, `nil` when none counts.
    let average: Int?

    /// ``average`` less the month before's, worked out the same way; `nil` when either has no
    /// counted day.
    let change: Int?

    /// The month before, while the first serving is earlier than this month; the month after, while
    /// this one is before the month holding today.
    let earlier: Neighbour?
    let later: Neighbour?

    /// The month's patterns, from its finished days — `nil` until seven of them hold water
    /// (``MonthPatterns/minimumDays``), which History says in a line of its own.
    let patterns: MonthPatterns?

    /// The month whose recap this page offers, or `nil` (spec `2026-10-24-monthly-recap-design.md` §3.1):
    /// a finished month offers its own once ``MonthPatterns/minimumDays`` of its days hold water; the
    /// month holding today offers the month before's, on the same bar, while today is one of its first
    /// ``recapDays`` days; no page offers more than one. Its instant is for formatting the row's label and
    /// nothing else, as a ``Neighbour``'s always is.
    let recap: Neighbour?

    /// A `.sheet(item:)` selection names a month by its 1st (rule `50-views`).
    var id: Int { firstDay }

    /// How many of a month's first days still offer the month before's recap — the turn of the month.
    nonisolated static let recapDays = 7
}

extension MonthHistory {

    /// The ordinal of the 1st of the month holding `instant`: its day's ordinal with the day set to
    /// the 1st, the one day representation (rule `30-rollover`).
    nonisolated static func firstDay(ofMonthHolding instant: Date, in calendar: Calendar) -> Int {
        DataManager.dayOrdinal(for: instant, in: calendar) / 100 * 100 + 1
    }

    /// The month whose 1st is `firstDay`, as the calendar's own interval of it — however long its days
    /// are. Found from noon on the 1st, which every zone has; a midnight a zone skips does not move it.
    /// `nil` for an ordinal that names no month.
    nonisolated static func interval(of firstDay: Int, in calendar: Calendar) -> DateInterval? {
        let month = (firstDay / 100) % 100
        guard (1...12).contains(month),
              let noon = calendar.date(from: DateComponents(year: firstDay / 10_000, month: month, day: 1, hour: 12))
        else { return nil }
        return calendar.dateInterval(of: .month, for: noon)
    }

    /// The 1st of the month `offset` months from `firstDay`'s, or `nil`.
    nonisolated static func firstDay(of firstDay: Int, movedBy offset: Int, in calendar: Calendar) -> Int? {
        guard let start = interval(of: firstDay, in: calendar)?.start,
              let moved = calendar.date(byAdding: .month, value: offset, to: start)
        else { return nil }
        return Self.firstDay(ofMonthHolding: moved, in: calendar)
    }

    /// Every day of the month whose 1st is `firstDay`, the 1st first, as its ordinal and its start —
    /// walked with `date(byAdding: .day, …)`, never by 86,400 seconds, so a DST month keeps every day
    /// (rule `30-rollover`). Empty for an ordinal that names no month.
    nonisolated static func days(of firstDay: Int, in calendar: Calendar) -> [(ordinal: Int, date: Date)] {
        guard let month = interval(of: firstDay, in: calendar) else { return [] }
        var days: [(ordinal: Int, date: Date)] = []
        var offset = 0
        while offset < 31, let date = calendar.date(byAdding: .day, value: offset, to: month.start), date < month.end {
            days.append((DataManager.dayOrdinal(for: date, in: calendar), calendar.startOfDay(for: date)))
            offset += 1
        }
        return days
    }

    /// The month whose 1st is `firstDay`, worked out from `rows` — which may reach outside it; the
    /// month before's are what ``change`` compares with, and what the first-week offer of a ``recap``
    /// reads — the instant of the first serving ever
    /// recorded, the current `goal`, `now` and the calendar. `nil` for an ordinal that names no month.
    nonisolated static func make(
        rows: [WaterLog],
        month firstDay: Int,
        firstServing: Date?,
        goal: Int,
        now: Date,
        calendar: Calendar
    ) -> MonthHistory? {
        let walked = days(of: firstDay, in: calendar)
        guard let opening = walked.first else { return nil }

        let totals = dayTotals(of: rows, in: calendar)
        let today = DataManager.dayOrdinal(for: now, in: calendar)
        let first = firstServing.map { DataManager.dayOrdinal(for: $0, in: calendar) }
        // At least 1, as the `dailyGoal` setter clamps it, so an arc never divides by zero.
        let judged = max(goal, 1)

        let days = summaries(of: walked, totals: totals).map { summary in
            Day(
                summary: summary,
                isCounted: counts(summary, first: first, today: today, goal: judged),
                canOpen: first.map { summary.dayOrdinal >= $0 && summary.dayOrdinal <= today } ?? false,
                isToday: summary.dayOrdinal == today,
                isMet: summary.reached(judged),
                fraction: min(max(Double(summary.total) / Double(judged), 0), 1)
            )
        }
        let counted = days.filter(\.isCounted).map(\.summary)
        let average = counted.isEmpty ? nil : DaySummary.average(of: counted)

        var previous: Int?
        if let before = Self.firstDay(of: firstDay, movedBy: -1, in: calendar) {
            let countedBefore = summaries(of: Self.days(of: before, in: calendar), totals: totals)
                .filter { counts($0, first: first, today: today, goal: judged) }
            previous = countedBefore.isEmpty ? nil : DaySummary.average(of: countedBefore)
        }
        var change: Int?
        if let average, let previous { change = average - previous }

        // A finished month offers its own recap; the first days of the month holding today offer the
        // month before's (spec `2026-10-24-monthly-recap-design.md` §3.1). The day of the month is
        // today's ordinal's, on this calendar.
        let thisMonth = Self.firstDay(ofMonthHolding: now, in: calendar)
        var offered: Int?
        if firstDay < thisMonth {
            offered = holdsARecap(firstDay, totals: totals, in: calendar) ? firstDay : nil
        } else if firstDay == thisMonth, today % 100 <= recapDays,
                  let before = Self.firstDay(of: firstDay, movedBy: -1, in: calendar),
                  holdsARecap(before, totals: totals, in: calendar) {
            offered = before
        }

        let firstMonth = first.map { $0 / 100 * 100 + 1 }
        return MonthHistory(
            firstDay: firstDay,
            weekdayOfFirst: calendar.component(.weekday, from: opening.date),
            days: days,
            daysMet: counted.filter { $0.reached(judged) }.count,
            daysCounted: counted.count,
            bestRun: longestRun(of: counted, goal: judged),
            total: saturatedSum(days.filter { $0.summary.dayOrdinal <= today }.map(\.summary.total)),
            average: average,
            change: change,
            earlier: neighbour(of: firstDay, by: -1, exists: firstMonth.map { $0 < firstDay } ?? false, in: calendar),
            later: neighbour(of: firstDay, by: 1, exists: firstDay < Self.firstDay(ofMonthHolding: now, in: calendar), in: calendar),
            // From the same rows: the month before's fall outside `walked` and count in nothing.
            patterns: MonthPatterns.make(
                rows: rows, days: walked, firstServing: firstServing, goal: judged, now: now, calendar: calendar
            ),
            recap: offered.flatMap { neighbour(of: $0, by: 0, exists: true, in: calendar) }
        )
    }

    /// Each day's water, bucketed by its instant's day on `calendar` and saturated at
    /// ``DataManager/maximumDailyIntake`` — ``DaySummary/series(from:days:endingOn:in:)``'s bucketing.
    nonisolated private static func dayTotals(of rows: [WaterLog], in calendar: Calendar) -> [Int: Int] {
        var totals: [Int: Int] = [:]
        for row in rows {
            let ordinal = DataManager.dayOrdinal(for: row.timestamp, in: calendar)
            // Saturate rather than overflow: a corrupt `Int.max` row would trap a plain `+` (rule `20-state`).
            let (sum, overflowed) = (totals[ordinal] ?? 0).addingReportingOverflow(row.amount)
            totals[ordinal] = overflowed ? DataManager.maximumDailyIntake : min(sum, DataManager.maximumDailyIntake)
        }
        return totals
    }

    nonisolated private static func summaries(of days: [(ordinal: Int, date: Date)], totals: [Int: Int]) -> [DaySummary] {
        days.map { DaySummary(dayOrdinal: $0.ordinal, total: totals[$0.ordinal] ?? 0, date: $0.date) }
    }

    /// Spec §3.5's rule: on or after the first serving's day, and before today — or today, once it has
    /// reached the goal.
    nonisolated private static func counts(_ day: DaySummary, first: Int?, today: Int, goal: Int) -> Bool {
        guard let first, day.dayOrdinal >= first, day.dayOrdinal <= today else { return false }
        return day.dayOrdinal < today || day.reached(goal)
    }

    /// Whether the month whose 1st is `firstDay` holds water on ``MonthPatterns/minimumDays`` days — the
    /// patterns' own bar, by name, so the two cannot drift (spec `2026-10-24-monthly-recap-design.md`
    /// §3.1). A day before the first serving holds none.
    nonisolated private static func holdsARecap(_ firstDay: Int, totals: [Int: Int], in calendar: Calendar) -> Bool {
        days(of: firstDay, in: calendar).filter { (totals[$0.ordinal] ?? 0) > 0 }.count >= MonthPatterns.minimumDays
    }

    nonisolated private static func longestRun(of days: [DaySummary], goal: Int) -> Int {
        var best = 0
        var run = 0
        for day in days {
            run = day.reached(goal) ? run + 1 : 0
            best = max(best, run)
        }
        return best
    }

    nonisolated private static func saturatedSum(_ values: [Int]) -> Int {
        values.reduce(0) { running, value in
            let (sum, overflowed) = running.addingReportingOverflow(value)
            return overflowed ? Int.max : sum
        }
    }

    nonisolated private static func neighbour(of firstDay: Int, by offset: Int, exists: Bool, in calendar: Calendar) -> Neighbour? {
        guard exists,
              let moved = Self.firstDay(of: firstDay, movedBy: offset, in: calendar),
              let start = interval(of: moved, in: calendar)?.start
        else { return nil }
        return Neighbour(firstDay: moved, start: start)
    }
}

// MARK: - A month's patterns

/// When in the day the user drinks, weekdays against weekends, and their usual first and last drink,
/// for one month — what History draws under the month's figures (spec
/// `2026-10-23-patterns-design.md` §3).
///
/// **At file scope in this file, for ``DaySummary``'s reason**, and carried on ``MonthHistory``, so it
/// is published, equality-guarded, kept through a failed read and let go exactly as the month is. It is
/// derived on every read and stored nowhere.
///
/// **Only finished days count**: the shown month's days on or after the first serving's and before
/// today. Today joins at midnight — before then its hours and its last drink are still moving, and a
/// morning would pull *When you drink* toward breakfast. **Nothing until seven of them hold water**
/// (``minimumDays``); seven days with water among consecutive finished days span a week, so every
/// weekday is in the window, whatever the locale's weekend.
///
/// **Hours and times are the wall clock's** — a serving's hour and minute on the model's calendar,
/// never seconds since midnight, which a daylight-saving day stretches or shrinks (rule
/// `30-rollover`). After a flight the same servings regroup into the new zone's hours, as the month
/// regroups its days.
nonisolated struct MonthPatterns: Sendable, Equatable {

    /// One weekday's finished days: their water, and how many of them there were.
    nonisolated struct Tally: Sendable, Equatable {
        let water: Int
        let days: Int
    }

    /// Weekdays or weekends: the average day, its bar against the goal, and whether it reached it.
    nonisolated struct Side: Sendable, Equatable {
        let average: Int
        /// A drawing fraction, clamped to `0...1`.
        let fraction: Double
        let isMet: Bool
    }

    /// The two sides of a week, `nil` for one with no day.
    nonisolated struct Split: Sendable, Equatable {
        let weekdays: Side?
        let weekends: Side?
    }

    /// How many finished days must hold water before a month has patterns (spec §3.1).
    nonisolated static let minimumDays = 7

    /// The latest a usual time is drawn: a minute rounded past 23:55 would name the next day's midnight.
    nonisolated static let latestMinute = 23 * 60 + 55

    /// Each hour's water across the counted days, midnight's first: 24 entries.
    let hourly: [Int]

    /// The hour with the most water; a tie goes to the earlier.
    let busiestHour: Int

    /// Each weekday's tally, Sunday's first: 7 entries, indexed by the calendar's weekday less one.
    let weekdays: [Tally]

    /// The usual first and last drink, in minutes after midnight on the wall clock — each the median of
    /// the days with water, rounded to five minutes.
    let firstDrink: Int
    let lastDrink: Int

    /// The counted days that hold water.
    let daysWithWater: Int

    /// The goal the two sides were judged against — the current one, as everything in History is.
    let goal: Int

    /// The busiest hour, the first drink and the last drink as instants on the month's 1st — **for
    /// formatting and nothing else**, as ``MonthHistory/Neighbour/start`` is, so History formats them
    /// through the phone's 12/24-hour setting and holds no calendar.
    let busiestHourAt: Date
    let firstDrinkAt: Date
    let lastDrinkAt: Date
}

extension MonthPatterns {

    /// The week split at `weekend` — weekday numbers, `1` for Sunday, the app's locale's
    /// (`HistoryView.weekend(in:)`) — each side its days' water over its days, empty days included.
    nonisolated func split(weekend: Set<Int>) -> Split {
        Split(weekdays: side(where: { !weekend.contains($0) }), weekends: side(where: { weekend.contains($0) }))
    }

    /// The days whose weekday `includes` answers for, as one side — `nil` when there are none.
    nonisolated private func side(where includes: (Int) -> Bool) -> Side? {
        let chosen = weekdays.enumerated().filter { includes($0.offset + 1) }.map(\.element)
        let days = chosen.reduce(0) { $0 + $1.days }
        guard days > 0 else { return nil }
        // `DaySummary.average(of:)`'s arithmetic: saturated, then truncated.
        let average = Self.saturatedSum(chosen.map(\.water)) / days
        let judged = max(goal, 1)
        return Side(
            average: average,
            fraction: min(max(Double(average) / Double(judged), 0), 1),
            isMet: average >= judged
        )
    }

    /// The month's patterns from `rows` — which may reach outside it — over `days`, its walked days
    /// (``MonthHistory/days(of:in:)``), or `nil` while fewer than ``minimumDays`` finished days hold
    /// water.
    nonisolated static func make(
        rows: [WaterLog],
        days: [(ordinal: Int, date: Date)],
        firstServing: Date?,
        goal: Int,
        now: Date,
        calendar: Calendar
    ) -> MonthPatterns? {
        guard let firstServing, let opening = days.first?.date else { return nil }
        let first = DataManager.dayOrdinal(for: firstServing, in: calendar)
        let today = DataManager.dayOrdinal(for: now, in: calendar)
        let counted = days.filter { $0.ordinal >= first && $0.ordinal < today }
        let countedOrdinals = Set(counted.map(\.ordinal))

        // Each counted day's servings as wall-clock minutes, and its water.
        var times: [Int: [Int]] = [:]
        var water: [Int: Int] = [:]
        var hourly = Array(repeating: 0, count: 24)
        for row in rows {
            let ordinal = DataManager.dayOrdinal(for: row.timestamp, in: calendar)
            guard countedOrdinals.contains(ordinal) else { continue }
            let minute = minuteOfDay(row.timestamp, in: calendar)
            let hour = min(max(minute / 60, 0), 23)
            times[ordinal, default: []].append(minute)
            // A day saturates where ``MonthHistory``'s does; an hour, at the largest figure there is.
            // Either way a corrupt row degrades rather than traps (rule `20-state`).
            water[ordinal] = Self.saturating(water[ordinal] ?? 0, row.amount, at: DataManager.maximumDailyIntake)
            hourly[hour] = Self.saturating(hourly[hour], row.amount, at: .max)
        }

        let watered = counted.filter { (water[$0.ordinal] ?? 0) > 0 }
        guard watered.count >= minimumDays else { return nil }

        var tallies = Array(repeating: Tally(water: 0, days: 0), count: 7)
        for day in counted {
            let index = min(max(calendar.component(.weekday, from: day.date) - 1, 0), 6)
            tallies[index] = Tally(
                water: saturatedSum([tallies[index].water, water[day.ordinal] ?? 0]),
                days: tallies[index].days + 1
            )
        }

        let firsts = watered.compactMap { times[$0.ordinal]?.min() }
        let lasts = watered.compactMap { times[$0.ordinal]?.max() }
        let firstDrink = usual(firsts)
        let lastDrink = usual(lasts)
        // The first of the largest: `max(by:)` would keep the last.
        let busiestHour = hourly.firstIndex(of: hourly.max() ?? 0) ?? 0

        return MonthPatterns(
            hourly: hourly,
            busiestHour: busiestHour,
            weekdays: tallies,
            firstDrink: firstDrink,
            lastDrink: lastDrink,
            daysWithWater: watered.count,
            goal: max(goal, 1),
            busiestHourAt: instant(atMinute: busiestHour * 60, on: opening, in: calendar),
            firstDrinkAt: instant(atMinute: firstDrink, on: opening, in: calendar),
            lastDrinkAt: instant(atMinute: lastDrink, on: opening, in: calendar)
        )
    }

    /// `instant`'s minutes after midnight on the wall clock of `calendar`: its hour and minute, never
    /// the seconds since the day began — 23:59 on a 25-hour day is 1,439, not 1,499.
    nonisolated static func minuteOfDay(_ instant: Date, in calendar: Calendar) -> Int {
        let parts = calendar.dateComponents([.hour, .minute], from: instant)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }

    /// The median of `minutes` — the earlier of the middle two for an even count, so no time is named
    /// that no day had — rounded to five minutes and held inside the day (spec §3.5). File-private, not
    /// private: ``WeekInsights`` reads a week's usual first drink the same way.
    nonisolated fileprivate static func usual(_ minutes: [Int]) -> Int {
        let sorted = minutes.sorted()
        guard !sorted.isEmpty else { return 0 }
        let median = sorted[(sorted.count - 1) / 2]
        return min((median + 2) / 5 * 5, latestMinute)
    }

    /// The wall-clock `minute` on the day starting at `day`, set the way a reminder's slot is (rule
    /// `80-notifications`) — for formatting only. A time the day skips — a month whose 1st springs
    /// forward — comes back as the next time that day has (`.nextTime`, the call's default), so a usual
    /// 02:15 would draw as 03:00; a time the calendar cannot place at all draws as the day's start
    /// rather than trapping.
    nonisolated fileprivate static func instant(atMinute minute: Int, on day: Date, in calendar: Calendar) -> Date {
        calendar.date(bySettingHour: minute / 60, minute: minute % 60, second: 0, of: day) ?? day
    }

    // File-private, with `usual` and `instant`, so ``WeekInsights`` saturates and formats as the month
    // does rather than keeping a third copy (#172's M9).
    nonisolated fileprivate static func saturating(_ running: Int, _ amount: Int, at ceiling: Int) -> Int {
        let (sum, overflowed) = running.addingReportingOverflow(amount)
        return overflowed ? ceiling : min(sum, ceiling)
    }

    nonisolated fileprivate static func saturatedSum(_ values: [Int]) -> Int {
        values.reduce(0) { saturating($0, $1, at: .max) }
    }
}

// MARK: - A week's insights

/// The last finished week, against the week before: what History's Insights says (spec
/// `2026-10-23-insights-design.md` §3.1 to §3.3).
///
/// **At file scope in this file, for ``MonthPatterns``' reason**: ``DataManager`` publishes it, and every
/// target that compiles `DataManager.swift` must see the type, though only the app draws it. It is
/// derived on every read and stored nowhere.
///
/// **The app decides; Apple's model only words it.** Every figure, every choice of what to say and the
/// suggestion are worked out here, the same on every phone. `InsightCopy` turns this into the app's own
/// sentences, and `InsightWriter` may hand those — never this value, never a row — to the on-device
/// model to be reworded (spec §3.5). So the model cannot choose a different finding, or see anything
/// the page would not show.
///
/// **The week is the last finished calendar week**, from the app's locale's first weekday, which History
/// hands in (``Request``) because the model's calendar is fixed to `en_US_POSIX`. It changes at midnight
/// as a new week starts. **Counted days** are a week's days on or after the first serving's, as the
/// month's first month counts. It says something once four of them hold water (``minimumDays``), and
/// compares with the week before only when that week does too. Every day is judged against the current
/// goal, as everything in History is.
///
/// **A difference is said only at a tenth of the goal or more, never under 50 ml** (``threshold(goal:)``),
/// and every figure is rounded to 50 ml (``rounded(_:)``), so neither the app nor the model sounds more
/// exact than a week of servings is. Days and times are the wall clock's (rule `30-rollover`).
nonisolated struct WeekInsights: Sendable, Equatable {

    /// What History asks with: its locale's first weekday and weekend days, `1` for Sunday
    /// (`HistoryView.firstWeekday(in:)` and `HistoryView.weekend(in:)`).
    nonisolated struct Request: Sendable, Equatable {
        let firstWeekday: Int
        let weekend: Set<Int>
    }

    /// A part of the day on the wall clock: before noon, noon to five, from five.
    nonisolated enum Part: Sendable, Hashable, CaseIterable {
        case morning, afternoon, evening

        /// The part holding a wall-clock minute.
        nonisolated init(minute: Int) {
            self = minute < 12 * 60 ? .morning : minute < 17 * 60 ? .afternoon : .evening
        }
    }

    /// When a suggestion asks for the extra water.
    nonisolated enum When: Sendable, Hashable {
        case weekendDays
        case weekdays
        case each(Part)
    }

    /// One more serving where the week fell short.
    nonisolated struct Suggestion: Sendable, Hashable {
        /// The shortfall a day, in millilitres and unrounded — what the vessel is chosen against.
        let gap: Int
        let when: When

        /// The slot in `amounts` — the user's vessels, ``DataManager/servings`` — nearest the gap, a tie
        /// to the smaller; `nil` for none. Chosen when drawn, so an edited vessel is followed without a
        /// re-read (spec §3.3).
        nonisolated func vessel(in amounts: [Int]) -> Int? {
            amounts.indices.min { left, right in
                let near = abs(amounts[left] - gap), far = abs(amounts[right] - gap)
                return near != far ? near < far : amounts[left] < amounts[right]
            }
        }
    }

    /// One thing the week says, with its figures — already rounded where they are millilitres.
    nonisolated enum Finding: Sendable, Hashable {
        // Shortfalls: the one thing, when there is one.
        case weekendsLower(Int)
        case weekdaysLower(Int)
        case lessThanBefore(Int)
        case shortOfGoal(Int)
        // Improvements: what is working, or the one thing when nothing fell short.
        case everyDayMet
        case everyWeekdayMet
        case everyWeekendDayMet
        case moreDaysMet(Int, before: Int)
        case moreThanBefore(Int)
        case earlierStart(minutes: Int)
        case daysMet(Int, of: Int)
        // Worth knowing.
        case emptyDays(Int)
        case laterStart(minutes: Int)
        /// The whole hour by which half the week's water was in, as an instant on the week's first day
        /// — **for formatting and nothing else**, as ``MonthPatterns/firstDrinkAt`` is.
        case halfBy(Date)
        // The average day against the goal: an improvement's detail, or the one thing on its own.
        case average(Int, goal: Int)
    }

    /// What a qualifying week says: the board's three parts, a part with nothing to say left out.
    nonisolated struct Content: Sendable, Equatable {
        let oneThing: Finding
        /// A shortfall's suggestion; `nil` under an improvement.
        let suggestion: Suggestion?
        /// The average day, under an improvement.
        let detail: Finding?
        let working: Finding?
        let worthKnowing: Finding?
    }

    /// How many counted days of a week must hold water before it says anything (spec §3.1).
    nonisolated static let minimumDays = 4

    /// How far the usual first drink must move, in minutes, to be said.
    nonisolated static let movedStart = 30

    /// The week's first day and its last — **for formatting the range and nothing else**.
    let firstDay: Date
    let lastDay: Date

    /// The first day of next week: when the week now running finishes, which the pending line names.
    let nextWeek: Date

    /// What the week says, or `nil` while it does not qualify.
    let content: Content?

    /// The least difference worth saying: a tenth of the goal, never under 50 ml.
    nonisolated static func threshold(goal: Int) -> Int {
        max(max(goal, 1) / 10, 50)
    }

    /// `millilitres` to the nearest 50, half up.
    nonisolated static func rounded(_ millilitres: Int) -> Int {
        guard millilitres > 0 else { return 0 }
        let (sum, overflowed) = millilitres.addingReportingOverflow(25)
        return (overflowed ? millilitres : sum) / 50 * 50
    }

    /// The rows a read needs: from the week before's first day to the first day of the week now running,
    /// half-open — or `nil` where the calendar cannot place them.
    nonisolated static func interval(of request: Request, now: Date, calendar: Calendar) -> (start: Date, end: Date)? {
        guard let current = startOfWeek(holding: now, firstWeekday: request.firstWeekday, in: calendar),
              let start = calendar.date(byAdding: .day, value: -14, to: current)
        else { return nil }
        return (calendar.startOfDay(for: start), current)
    }

    /// The week's insights from `rows` — which may reach outside the two weeks — or `nil` where the
    /// calendar cannot place the week. A week that does not qualify comes back with no ``content``.
    nonisolated static func make(
        rows: [WaterLog],
        request: Request,
        firstServing: Date?,
        goal: Int,
        now: Date,
        calendar: Calendar
    ) -> WeekInsights? {
        guard let current = startOfWeek(holding: now, firstWeekday: request.firstWeekday, in: calendar),
              let start = calendar.date(byAdding: .day, value: -7, to: current),
              let earlier = calendar.date(byAdding: .day, value: -14, to: current),
              let next = calendar.date(byAdding: .day, value: 7, to: current)
        else { return nil }
        let week = days(from: start, in: calendar)
        let before = days(from: earlier, in: calendar)
        guard week.count == 7, before.count == 7, let opening = week.first?.date, let closing = week.last?.date
        else { return nil }

        let pending = WeekInsights(firstDay: opening, lastDay: closing, nextWeek: calendar.startOfDay(for: next), content: nil)
        guard let firstServing else { return pending }
        let first = DataManager.dayOrdinal(for: firstServing, in: calendar)
        let thisWeek = Set(week.map(\.ordinal))
        let lastWeek = Set(before.map(\.ordinal))

        // Each day's water and first serving, and this week's servings as wall-clock minutes.
        var water: [Int: Int] = [:]
        var firsts: [Int: Int] = [:]
        var servings: [(minute: Int, amount: Int)] = []
        for row in rows {
            let ordinal = DataManager.dayOrdinal(for: row.timestamp, in: calendar)
            guard ordinal >= first, thisWeek.contains(ordinal) || lastWeek.contains(ordinal) else { continue }
            let minute = MonthPatterns.minuteOfDay(row.timestamp, in: calendar)
            // A day saturates where ``MonthHistory``'s does, and a negative row reads as nothing: a corrupt
            // row degrades rather than trapping a score's multiplication (the final review's M5).
            let amount = max(row.amount, 0)
            water[ordinal] = MonthPatterns.saturating(water[ordinal] ?? 0, amount, at: DataManager.maximumDailyIntake)
            firsts[ordinal] = min(firsts[ordinal] ?? minute, minute)
            if thisWeek.contains(ordinal) {
                servings.append((minute, amount))
            }
        }

        let judged = max(goal, 1)
        let shown = Tally(days: week.filter { $0.ordinal >= first }, water: water, firsts: firsts, goal: judged, calendar: calendar)
        guard shown.watered >= minimumDays else { return pending }
        let earlierTally = Tally(days: before.filter { $0.ordinal >= first }, water: water, firsts: firsts, goal: judged, calendar: calendar)
        let compared = earlierTally.watered >= minimumDays ? earlierTally : nil

        let threshold = threshold(goal: judged)
        let weekdays = shown.side(weekend: false, of: request.weekend)
        let weekends = shown.side(weekend: true, of: request.weekend)
        let quiet = quietestPart(of: servings)

        // The shortfalls, in the order a tie goes to, each scored as millilitres missed across the week.
        var shortfalls: [(finding: Finding, suggestion: Suggestion, score: Int)] = []
        // A side is a shortfall only while it is short of the goal itself: more water asked for days that
        // met it would stand beside *Your goal on every weekend day* (the final review's M7, amending
        // spec §3.3).
        if let weekdays, let weekends {
            let gap = weekdays.average - weekends.average
            if gap >= threshold, weekends.average < judged {
                shortfalls.append((.weekendsLower(rounded(gap)), Suggestion(gap: gap, when: .weekendDays), gap * weekends.days))
            } else if -gap >= threshold, weekdays.average < judged {
                shortfalls.append((.weekdaysLower(rounded(-gap)), Suggestion(gap: -gap, when: .weekdays), -gap * weekdays.days))
            }
        }
        if let compared {
            let drop = compared.average - shown.average
            if drop >= threshold {
                shortfalls.append((.lessThanBefore(rounded(drop)), Suggestion(gap: drop, when: .each(quiet)), drop * shown.days.count))
            }
        }
        let short = judged - shown.average
        if short >= threshold {
            shortfalls.append((.shortOfGoal(rounded(short)), Suggestion(gap: short, when: .each(quiet)), short * shown.days.count))
        }
        // The first of the largest: `max(by:)` would keep the last.
        let largest = shortfalls.map(\.score).max()
        let worst = shortfalls.first { $0.score == largest }

        // The improvements, in the order *what is working* takes them.
        var improvements: [Finding] = []
        let everyDay = shown.met == shown.days.count
        if everyDay {
            improvements.append(.everyDayMet)
        } else {
            if let weekdays, weekdays.days >= 3, weekdays.met == weekdays.days {
                improvements.append(.everyWeekdayMet)
            }
            if let weekends, weekends.met == weekends.days {
                improvements.append(.everyWeekendDayMet)
            }
        }
        var countedMet = everyDay
        if let compared {
            if shown.met > compared.met {
                improvements.append(.moreDaysMet(shown.met, before: compared.met))
                countedMet = true
            }
            if shown.average - compared.average >= threshold {
                improvements.append(.moreThanBefore(rounded(shown.average - compared.average)))
            }
            if let now = shown.usualFirst, let then = compared.usualFirst, then - now >= movedStart {
                improvements.append(.earlierStart(minutes: then - now))
            }
        }
        // *n of m days on goal* is the weakest form of *every day on goal* and of *Goal met on n days, up
        // from m*, and never beside either: it would say the count twice (the final review's I2).
        if !countedMet, shown.met > 0 {
            improvements.append(.daysMet(shown.met, of: shown.days.count))
        }

        var worth: [Finding] = []
        if shown.watered < shown.days.count {
            worth.append(.emptyDays(shown.days.count - shown.watered))
        }
        if let compared, let now = shown.usualFirst, let then = compared.usualFirst, now - then >= movedStart {
            worth.append(.laterStart(minutes: now - then))
        }
        if let half = halfway(of: servings) {
            worth.append(.halfBy(MonthPatterns.instant(atMinute: half, on: opening, in: calendar)))
        }

        let average = Finding.average(rounded(shown.average), goal: judged)
        let content: Content
        if let worst {
            content = Content(oneThing: worst.finding, suggestion: worst.suggestion, detail: nil,
                              working: improvements.first, worthKnowing: worth.first)
        } else if let lead = improvements.first {
            content = Content(oneThing: lead, suggestion: nil, detail: average,
                              working: improvements.dropFirst().first, worthKnowing: worth.first)
        } else {
            content = Content(oneThing: average, suggestion: nil, detail: nil, working: nil, worthKnowing: worth.first)
        }
        return WeekInsights(firstDay: opening, lastDay: closing, nextWeek: pending.nextWeek, content: content)
    }

    /// One week's counted days, judged against the goal.
    private nonisolated struct Tally {

        /// One side of the week: its days' average, how many days, how many on goal.
        struct Side {
            let average: Int
            let days: Int
            let met: Int
        }

        let days: [(ordinal: Int, weekday: Int)]
        /// Each counted day's water, in ``days``' order.
        let water: [Int]
        /// The watered days' first servings, as wall-clock minutes.
        let firsts: [Int]
        let goal: Int

        init(days: [(ordinal: Int, date: Date)], water: [Int: Int], firsts: [Int: Int], goal: Int, calendar: Calendar) {
            self.days = days.map { ($0.ordinal, calendar.component(.weekday, from: $0.date)) }
            self.water = days.map { water[$0.ordinal] ?? 0 }
            self.firsts = days.compactMap { (water[$0.ordinal] ?? 0) > 0 ? firsts[$0.ordinal] : nil }
            self.goal = goal
        }

        var watered: Int { water.filter { $0 > 0 }.count }
        var met: Int { water.filter { $0 >= goal }.count }

        /// The counted days' water over the counted days, empty days included — `DaySummary`'s
        /// arithmetic: saturated, then truncated.
        var average: Int {
            days.isEmpty ? 0 : MonthPatterns.saturatedSum(water) / days.count
        }

        var usualFirst: Int? {
            firsts.isEmpty ? nil : MonthPatterns.usual(firsts)
        }

        /// The weekend's side, or the weekdays', at `weekend` — `nil` with no day on it.
        func side(weekend: Bool, of weekendDays: Set<Int>) -> Side? {
            let chosen = zip(days, water).filter { weekendDays.contains($0.0.weekday) == weekend }.map(\.1)
            guard !chosen.isEmpty else { return nil }
            return Side(
                average: MonthPatterns.saturatedSum(chosen) / chosen.count,
                days: chosen.count,
                met: chosen.filter { $0 >= goal }.count
            )
        }
    }

    /// The first day of the week holding `now`, from `firstWeekday` — clamped into `1...7` — on `calendar`.
    private nonisolated static func startOfWeek(holding now: Date, firstWeekday: Int, in calendar: Calendar) -> Date? {
        let today = calendar.startOfDay(for: now)
        let first = ((firstWeekday - 1) % 7 + 7) % 7 + 1
        let back = (calendar.component(.weekday, from: today) - first + 7) % 7
        return calendar.date(byAdding: .day, value: -back, to: today).map { calendar.startOfDay(for: $0) }
    }

    /// Seven days from `start`, each as its ordinal and its start, walked by the calendar — never by
    /// 86,400 seconds, which a daylight-saving day is not (rule `30-rollover`).
    private nonisolated static func days(from start: Date, in calendar: Calendar) -> [(ordinal: Int, date: Date)] {
        (0..<7).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: start).map { day in
                let midnight = calendar.startOfDay(for: day)
                return (DataManager.dayOrdinal(for: midnight, in: calendar), midnight)
            }
        }
    }

    /// The part of the day that held the least of the week's water, a tie to the earlier.
    private nonisolated static func quietestPart(of servings: [(minute: Int, amount: Int)]) -> Part {
        var water: [Part: Int] = [:]
        for serving in servings {
            let part = Part(minute: serving.minute)
            water[part] = MonthPatterns.saturating(water[part] ?? 0, serving.amount, at: .max)
        }
        // `min(by:)` keeps the first of the least.
        return Part.allCases.min { (water[$0] ?? 0) < (water[$1] ?? 0) } ?? .morning
    }

    /// The whole hour after the minute by which half the week's water was in, held to 23:55 so it
    /// never names the next day's midnight; `nil` with no water, and `nil` when half was in only at 23:55
    /// or later — *before 23:55* would then be untrue (the final review's M4).
    private nonisolated static func halfway(of servings: [(minute: Int, amount: Int)]) -> Int? {
        let total = MonthPatterns.saturatedSum(servings.map(\.amount))
        guard total > 0 else { return nil }
        var running = 0
        for serving in servings.sorted(by: { $0.minute < $1.minute }) {
            running = MonthPatterns.saturating(running, serving.amount, at: .max)
            if running >= total - running {
                guard serving.minute < MonthPatterns.latestMinute else { return nil }
                return min((serving.minute / 60 + 1) * 60, MonthPatterns.latestMinute)
            }
        }
        return nil
    }
}

// MARK: - Read-only snapshot

/// Today's hydration, and the week the week widget draws, as a plain value, for a process that must
/// read the store but must never write to it.
///
/// A widget's timeline provider is such a process: it is not on the main actor, so it cannot
/// touch ``DataManager/shared`` at all, and merely *constructing* a `DataManager` would
/// materialise the goal, stamp the day, roll the total over and ring the widget doorbell — four
/// writes from a process whose job is to draw.
struct WaterSnapshot: Sendable, Equatable {

    /// Millilitres logged today, after the daily rollover has been applied in memory.
    var currentWater: Int

    /// Today's target in millilitres. Always at least 1.
    var dailyGoal: Int

    /// The language the widget should draw in.
    ///
    /// The widget has its own strings table and its own process, so without this it would render
    /// in the *device* language while the app rendered in the chosen one — two front doors
    /// disagreeing, which is the failure ``DataManager/defaultServing`` exists to prevent for the
    /// serving amount.
    var language: AppLanguage = .system

    /// The amount the widget's one button logs, and the figure it draws on its face.
    ///
    /// The middle quick-add vessel, which the user can change. Before it was editable the widget
    /// compiled the constant in and could not drift; now the two front doors agree by reading the
    /// same key instead, and this field is that read. It is derivable from the cache alone, which
    /// is the whole bar for living on a `WaterSnapshot` (rule `40-widget`).
    ///
    /// **Defaulted, and that is load-bearing.** Eleven other sites build a `WaterSnapshot` through
    /// the memberwise initialiser, seven of them inside the widget target that the app scheme never
    /// compiles. Without the default this field would break all seven at once, and only the
    /// separate extension build would say so.
    var serving: Int = DataManager.defaultServing

    /// The last ``DataManager/historyWindow`` days' totals by day ordinal, as `DataManager` last
    /// cached them (``DataManager/Key/weekTotals``), or `nil` when none is cached — which the week
    /// widget says in words. Read through ``week(endingOn:calendar:)``, never by a view directly.
    ///
    /// **Defaulted**, like ``serving``, so the memberwise calls elsewhere — most of them in the
    /// widget target, which the app scheme's tests never compile — build unchanged.
    ///
    /// `nonisolated`, as ``remaining`` is: the app target's default isolation infers a stored
    /// property `@MainActor` too, and a non-`@MainActor` suite reading it from the test module warned
    /// (rule `43-concurrency`, #147).
    nonisolated var weekTotals: [Int: Int]? = nil

    /// The glyph of the vessel ``serving`` pours — Home's middle vessel's — which the Control Center control draws
    /// beside its title (D19). **Defaulted**, like ``serving``, so the memberwise calls in the widget target build
    /// unchanged; `nonisolated`, as ``weekTotals`` is (rule `43-concurrency`).
    nonisolated var servingGlyph: String = vesselSlots[DataManager.usualSlot].symbol

    /// The theme the widgets draw in — the stored one, resolved from the cache (rule `40-widget`). Defaulted, like
    /// the fields above it, so the memberwise callers build.
    nonisolated var theme: AppTheme = .aurora

    /// The unit every figure a widget draws or speaks is in — the stored one, or the device's measurement system's while
    /// none is stored (spec `2026-12-15-release-1-7-design.md` §3.5). ``serving`` is already poured in it. Defaulted, like
    /// the fields above it.
    nonisolated var unit: VolumeUnit = .millilitres

    /// Fraction of the goal reached today, clamped to `0...1`.
    nonisolated var progress: Double {
        min(max(progressUnclamped, 0), 1)
    }

    /// Fraction of the goal reached today, *not* clamped — `1.5` means 150% of the goal.
    nonisolated var progressUnclamped: Double {
        guard dailyGoal > 0 else { return 0 }
        return Double(currentWater) / Double(dailyGoal)
    }

    /// The whole-percent figure the app shows, rounded the same way ``HomeView`` rounds it.
    ///
    /// `nonisolated` with ``progress`` and ``progressUnclamped``, as ``remaining`` is: the Live Activity's content and
    /// its non-`@MainActor` suite read them from no actor (rule `43-concurrency`).
    nonisolated var percentage: Int {
        Int((progressUnclamped * 100).rounded())
    }

    /// Millilitres still to drink today — zero once the goal is met, never negative.
    ///
    /// The snapshot's twin of ``DataManager/remaining``, for Siri's answer, which reads what the widget
    /// draws rather than the app's observable state (spec 2026-10-18-todays-water §3.5).
    /// `theSnapshotAgreesWithTheManager` keeps the two in step.
    ///
    /// `nonisolated`, as ``AppLanguage/code`` is, because `TodaysWaterIntent.answer(for:)` reads it
    /// from a `nonisolated static`: without it the app target's `SWIFT_DEFAULT_ACTOR_ISOLATION =
    /// MainActor` infers this property `@MainActor`, and that read warns (rule `43-concurrency`). The
    /// widget and watch targets set no default isolation, so there it changes nothing.
    nonisolated var remaining: Int {
        max(0, dailyGoal - currentWater)
    }

    /// Whether today's water has reached the goal — the snapshot's twin of
    /// ``DataManager/hasReachedGoal``, held to it by the same test. `nonisolated` for the same reader
    /// as ``remaining``.
    nonisolated var hasReachedGoal: Bool {
        currentWater >= dailyGoal
    }

    /// The week the widget draws: ``DataManager/historyWindow`` days ending on the day of `instant`,
    /// oldest first — or `nil` when no week is cached.
    ///
    /// **The day of `instant` takes ``currentWater``**, so the bar for today and the vessel beside
    /// it are one figure, and the midnight entry — this snapshot ``rolledOver()``, asked at midnight
    /// — shifts the week by itself: yesterday from the cache, today the zero (rule `30-rollover`). A
    /// day the cache does not hold had nothing logged since its last write, and is zero.
    ///
    /// Walked by ``DaySummary/window(days:endingOn:in:)``, the walk History's card is summed over,
    /// so the two can never name different days. `nonisolated`, because the widget's view and a
    /// non-`@MainActor` suite read it and the app target would otherwise infer it main-actor
    /// (rule `43-concurrency`, #147).
    nonisolated func week(endingOn instant: Date, calendar: Calendar) -> [DaySummary]? {
        guard let weekTotals else { return nil }
        let today = DataManager.dayOrdinal(for: instant, in: calendar)
        return DaySummary.window(days: DataManager.historyWindow, endingOn: instant, in: calendar).map { day in
            DaySummary(
                dayOrdinal: day.ordinal,
                total: day.ordinal == today ? currentWater : weekTotals[day.ordinal] ?? 0,
                date: day.date
            )
        }
    }

    /// The same snapshot with today's water zeroed and **every other field left exactly as it is**.
    ///
    /// This is the widget's midnight timeline entry — the future-dated one `getTimeline` emits so a
    /// widget nobody touches still turns over (rule `40-widget`).
    ///
    /// **It is a method, not a second initialiser call at that site, and that is the whole point.**
    /// The entry used to be built by enumeration —
    /// `WaterSnapshot(currentWater: 0, dailyGoal: current.dailyGoal)` — which silently reset every
    /// field the author did not name. ``language`` carries a default of `.system`, so a user who
    /// chose Russian in the app watched the widget revert to the *device* language at local
    /// midnight and stay there until something else reloaded the timeline: exactly the failure
    /// rule `70-privacy` forbids, invisible in the source and invisible to the whole gate, because
    /// the widget's rendering has no automated coverage and the app scheme never compiles it.
    ///
    /// Copying `self` and clearing one field is what makes a forgotten field impossible rather than
    /// merely unlikely. Any field added to this type from now on is carried across midnight for
    /// free, and `rollingOverChangesNothingExceptTheTotal` asserts the whole value rather than a
    /// list of them.
    nonisolated func rolledOver() -> WaterSnapshot {
        var next = self
        next.currentWater = 0
        return next
    }
}

// MARK: - Caffeine

/// A day's caffeine, worked out from its servings, and the three settings it is worked out with (spec
/// `2026-11-28-caffeine-design.md` §3, R1, R2): the daily limit, and how many milligrams the user's coffee and tea
/// carry in every 100 ml.
///
/// **In this file, Foundation only,** because ``DataManager`` stores it and every target compiles this file — the
/// shared set takes no seventh file (rule `40-widget`). Only the app draws it; the widget extension, which builds a
/// ``DataManager`` to log a serving, reads it and never uses it.
///
/// **Worked out, never stored** (D1): a serving's caffeine follows from its amount and its drink, so a change of
/// strength reads every day again, and no row carries a figure the settings could contradict.
///
/// **Its menus are its own**, not the sheet's (rule `50-views`), for ``ReminderPlan/Schedule``'s reason: validating
/// what the suite holds needs them.
nonisolated struct Caffeine: Equatable, Hashable, Sendable, Identifiable {

    /// Milligrams a day: the user's limit.
    let limit: Int
    /// Milligrams in every 100 ml of the user's coffee.
    let coffee: Int
    /// Milligrams in every 100 ml of the user's tea.
    let tea: Int

    /// 400 mg a day — the FDA's figure for most adults, EFSA's for healthy adults — and USDA's brewed coffee and
    /// black tea, 40 and 20 mg in every 100 g (FoodData Central, SR Legacy 171890 and 173227).
    static let standard = Caffeine(checkedLimit: 400, coffee: 40, tea: 20)

    /// The limits the sheet offers: 50 to 600 mg, by 50 (R2).
    static let limits = Array(stride(from: 50, through: 600, by: 50))
    /// Coffee's strengths: none to 250 mg per 100 ml, by 5 — an espresso is 212 (FoodData Central 171891).
    static let coffeeStrengths = Array(stride(from: 0, through: 250, by: 5))
    /// Tea's strengths: none to 100 mg per 100 ml, by 5 — a green tea is 12 (FoodData Central 171917).
    static let teaStrengths = Array(stride(from: 0, through: 100, by: 5))
    /// The hours a cut-off may stand at, 10:00 to 20:00 (R4).
    static let cutoffHours = 10...20
    /// The hour the cut-off's switch first offers.
    static let suggestedCutoff = 14

    init?(limit: Int, coffee: Int, tea: Int) {
        guard Self.limits.contains(limit), Self.coffeeStrengths.contains(coffee), Self.teaStrengths.contains(tea)
        else { return nil }
        self.init(checkedLimit: limit, coffee: coffee, tea: tea)
    }

    /// `Key.caffeine`'s form, `[limit, coffee, tea]`; `nil` for any other shape — the wrong count, or a value the menus
    /// do not offer. Discarded whole, never repaired (rule `25-shared-storage`).
    init?(stored: [Int]) {
        guard stored.count == 3 else { return nil }
        self.init(limit: stored[0], coffee: stored[1], tea: stored[2])
    }

    private init(checkedLimit limit: Int, coffee: Int, tea: Int) {
        self.limit = limit
        self.coffee = coffee
        self.tea = tea
    }

    var stored: [Int] { [limit, coffee, tea] }

    /// What `.sheet(item:)` tells one opening from another (rule `50-views`).
    var id: [Int] { stored }

    /// Milligrams in every 100 ml of the drink: coffee's and tea's are the user's; water, juice, milk and *Other*
    /// carry none — *Other* is the long tail, and a guess at its caffeine would be a figure the user never set.
    func strength(of drink: Drink) -> Int {
        switch drink {
        case .coffee: return coffee
        case .tea: return tea
        case .water, .juice, .milk, .other: return 0
        }
    }

    /// A serving's caffeine, to the nearest milligram, in `Int`: `(amount × strength + 50) / 100`. The amount is
    /// clamped to what a serving may be, `0...maximumDailyIntake`, so nothing handed in can overflow.
    func milligrams(in amount: Int, of drink: Drink) -> Int {
        let amount = min(max(amount, 0), DataManager.maximumDailyIntake)
        return (amount * strength(of: drink) + 50) / 100
    }

    /// A day's caffeine: each serving rounded on its own, as its row draws it, and summed saturating, as the day's
    /// total is (rule `20-state`).
    func total(of servings: [(amount: Int, drink: Drink)]) -> Int {
        servings.reduce(0) { sum, serving in
            let (next, overflow) = sum.addingReportingOverflow(milligrams(in: serving.amount, of: serving.drink))
            return overflow ? .max : next
        }
    }

    /// The settings with a new limit, on the menu: the step at or below it, never past either end. The sheet's
    /// steppers move through these, so it can never hand the manager settings the suite would refuse.
    func with(limit: Int) -> Caffeine {
        Caffeine(checkedLimit: Self.snapped(limit, to: Self.limits), coffee: coffee, tea: tea)
    }

    func with(coffee: Int) -> Caffeine {
        Caffeine(checkedLimit: limit, coffee: Self.snapped(coffee, to: Self.coffeeStrengths), tea: tea)
    }

    func with(tea: Int) -> Caffeine {
        Caffeine(checkedLimit: limit, coffee: coffee, tea: Self.snapped(tea, to: Self.teaStrengths))
    }

    private static func snapped(_ value: Int, to menu: [Int]) -> Int {
        menu.last { $0 <= value } ?? menu[0]
    }
}

// MARK: - The Live Activity's content

/// What the Live Activity carries (spec `2026-11-27-live-activity-design.md` §3): attributes that hold nothing, and a
/// ``ContentState`` that holds today as the widgets draw it.
///
/// **In this file, Foundation only,** because both phone targets need it — the app starts and updates the activity,
/// the widget extension draws it — and the shared set takes no seventh file (rule `40-widget`). Its conformance to
/// ActivityKit's `ActivityAttributes` is declared in the two files that import ActivityKit, `LiveWater.swift` and
/// `LiveWaterWidget.swift`, so this file imports nothing new; the watch's two targets compile it and never use it.
///
/// **Nothing static, on purpose** (D1): an activity's attributes are fixed for its life, and nothing about today is.
nonisolated struct LiveWaterAttributes: Codable, Hashable, Sendable {

    /// Today, as the activity draws it: the Lock Screen widget's figures, the Glass its button logs, and the language
    /// and theme to draw in. **A consequence, never stored** (rule `20-state`): built from a `WaterSnapshot` by
    /// ``init(snapshot:)`` and drawn back as one by ``snapshot(stale:)``, so the activity rounds as the widgets do.
    struct ContentState: Codable, Hashable, Sendable {
        var currentWater: Int
        var dailyGoal: Int
        /// The Glass's amount, which its button speaks.
        var serving: Int
        /// The Glass's glyph, which its button draws.
        var servingGlyph: String
        /// ``AppLanguage/code``: `nil` follows the device.
        var languageCode: String?
        /// ``AppTheme/code``: `nil` is Aurora.
        var themeCode: String?
        /// The unit the app resolved, `nil` in an activity started before 1.7, which therefore still decodes and draws
        /// in millilitres (spec `2026-12-15-release-1-7-design.md` §3.5).
        var unitCode: String? = nil
    }
}

extension LiveWaterAttributes.ContentState {

    /// Today's snapshot as the activity's content: everything it draws, and not the week, which it does not.
    init(snapshot: WaterSnapshot) {
        self.init(
            currentWater: snapshot.currentWater,
            dailyGoal: snapshot.dailyGoal,
            serving: snapshot.serving,
            servingGlyph: snapshot.servingGlyph,
            languageCode: snapshot.language.code,
            themeCode: snapshot.theme.code,
            unitCode: snapshot.unit.code
        )
    }

    /// The snapshot the activity's views draw. **Past its stale date** — the day's end — the new day, empty: the
    /// widgets' midnight entry, ``WaterSnapshot/rolledOver()``, exactly, until the app updates it (rule
    /// `30-rollover`). A code this build does not know reads as the device's language and Aurora.
    func snapshot(stale: Bool) -> WaterSnapshot {
        let drawn = WaterSnapshot(
            currentWater: currentWater,
            dailyGoal: dailyGoal,
            language: AppLanguage(code: languageCode),
            serving: serving,
            servingGlyph: servingGlyph,
            theme: AppTheme(code: themeCode),
            unit: VolumeUnit(code: unitCode) ?? .millilitres
        )
        return stale ? drawn.rolledOver() : drawn
    }
}

// MARK: - Links from a widget

/// The links a widget opens the app with — one spelling, read by the widget that sets it and by
/// the app that answers it (rule `50-views`). In this file because both processes compile it and
/// the shared set does not grow (rule `15-project`).
///
/// **No URL scheme is registered with iOS for it.** A widget's link reaches its own app without one
/// — proved on the simulator before this shipped (spec 2026-10-19-the-widget-stage §3.6) — and a
/// registered scheme would be an entrance any app or web page could open.
///
/// `URL?`, built without a force-unwrap: this codebase never traps (rule `75-diagnostics`).
nonisolated enum WidgetLink {

    /// The week widget's: History, which shows the same week in full.
    static let history = URL(string: "waterbuddy://history")
}

// MARK: - WatchConnectivity wire protocol

#if canImport(WatchConnectivity)

/// One pour, as the watch authored it. `id` becomes `WaterLog.id` verbatim on the phone — the merge
/// key already exists (`WaterLog.swift:33-37`, deliberately not `@Attribute(.unique)`), so this
/// struct invents no identity scheme of its own.
nonisolated struct WristPour: Codable, Sendable, Equatable, Identifiable {
    let id: UUID
    /// Millilitres, like every other volume in this product (Global Constraints).
    let amount: Int
    /// An **instant**. Deliberately no `dayOrdinal` — a day stamped on one device and re-read on
    /// another names a day neither device may still be in (rule `30-rollover`, one device further
    /// out: `WristPlan` derives "today" itself, on read, from this instant).
    let at: Date
}

/// A batch of pours, wrist → phone. Chunked at ``maximumPoursPerChunk`` because
/// `WCErrorCodePayloadTooLarge` has no numeric threshold anywhere in the SDK — the cap is by
/// construction, not by catching the error after the fact.
nonisolated struct WristBatch: Codable, Sendable, Equatable {
    /// An unrecognised version is **not** acked by the phone, so the watch keeps retrying rather
    /// than silently losing pours to a binary that doesn't understand them yet.
    let schemaVersion: Int
    /// Groups this batch's chunks back together and doubles as the coalescing key if the same
    /// batch is ever re-sent.
    let batchId: UUID
    let chunkIndex: Int
    let chunkCount: Int
    let pours: [WristPour]

    static let currentSchemaVersion = 1
    static let maximumPoursPerChunk = 64
}

/// What the phone last told the watch, phone → wrist. Delivered as a **property**
/// (`updateApplicationContext`/`receivedApplicationContext`) — the watch reads whatever the phone most
/// recently composed, with no callback needed on wake.
///
/// **And, when it is news, pushed to the face as well** (`WristLink.pushToFace(_:encoded:after:in:)`,
/// `docs/superpowers/specs/2026-10-07-complication-current-design.md` §4.4). That second lane is a
/// queue, not a property, so two mirrors can arrive in the wrong order: `WristModel.apply(_:)` keeps
/// the order by never taking a mirror composed before the one it holds.
nonisolated struct WristMirror: Codable, Sendable, Equatable {
    let schemaVersion: Int
    let currentWater: Int
    let dailyGoal: Int
    /// All three quick-add vessels, positional, so the wrist's row is the phone's row
    /// (`DataManager.servings`, `:238-253`) — never a single "the" serving.
    let servings: [Int]
    /// `nil` means "follow the device" — the same absence-carries-meaning rule
    /// `AppLanguage`/`Key.language` already follow (rule `70-privacy`). Never a sentinel string.
    let languageCode: String?
    let isGoalSet: Bool
    /// An instant: when the phone composed this mirror, for the watch's "Synced Nm ago" line.
    ///
    /// A `var`, so ``isNews(since:)`` can re-stamp a whole copy rather than list the fields.
    var composedAt: Date
    /// The phone's `startOfDay`, **as an instant** — compared against the watch's own day, never
    /// stored as an ordinal the watch would have to re-interpret under its own time zone
    /// (rule `30-rollover`, spec §5).
    let phoneDayStart: Date
    /// When the phone's day ends, **as an instant** — ``DataManager/nextDayBoundary(after:calendar:)``
    /// on the phone's own calendar. `currentWater` is the phone's total for `[phoneDayStart,
    /// phoneDayEnd)` and for nothing after it, so the watch stops counting it here (spec §17).
    ///
    /// An instant, not a comparison of calendar days on the watch, because the two devices can
    /// disagree about the time zone: compared on the watch's own calendar, a mirror composed a minute
    /// ago can look like yesterday's, and zeroing it shows nothing on the wrist while the phone reads
    /// its real total — the failure spec §5 was written to rule out.
    ///
    /// Optional only so a mirror persisted before this field existed, or sent by a phone build that
    /// predates it, still decodes. A current phone always sends one.
    let phoneDayEnd: Date?
    /// Pour ids the phone has already folded, capped at ``maximumAckedIds``. Once the ledger holds
    /// more ids than the cap, ``DataManager/composeWristMirror(from:calendar:now:)`` keeps the
    /// **newest**-folded ids, not the oldest — the watch's own outbox only ever holds recently
    /// authored pours, so those are the ones the cap must never strand. This is what lets the watch
    /// retire a pour from its own outbox.
    let acked: [UUID]
    /// Home's three vessels, positional, since set C — `nil` while no library was ever made, and in a mirror from
    /// before it. **A defaulted `var`**, so every memberwise call builds, and optional so an older mirror still
    /// decodes: `schemaVersion` stays 1, because a bump would make every older watch drop every new mirror.
    var vessels: [Vessel]? = nil
    /// The theme's code since set C — `nil` for Aurora, and in a mirror from before it. A defaulted optional `var`,
    /// for ``vessels``' reasons.
    var themeCode: String? = nil
    /// The phone's unit since 1.7, resolved — never its region — and ``servings`` are poured in it, so the watch logs
    /// the whole ounces it draws. `nil` in a mirror from before it, when the watch follows its own region. A defaulted
    /// optional `var`, for ``vessels``' reasons (spec `2026-12-15-release-1-7-design.md` §3.5).
    var unitCode: String? = nil

    /// One of Home's three vessels as the watch draws it: its glyph's code (``VesselGlyph``'s raw value) and the
    /// name the user typed — `nil` for a standard vessel, which the watch names from its own catalogue in the
    /// phone's language (spec `2026-11-22-set-c-design.md` D18). The name is the user's words and goes no further
    /// than the watch app's own screen (rule `70-privacy`).
    ///
    /// **Nested, as `WristPlan.Face` is**: the watch already names its vessel view `WristVessel`, and this file
    /// compiles into the watch, so a top-level type of that name would declare it twice.
    nonisolated struct Vessel: Codable, Sendable, Equatable {
        let glyph: String
        let name: String?
    }

    static let currentSchemaVersion = 1
    static let maximumAckedIds = 256

    /// Whether this mirror tells the watch anything `previous` did not: any field but ``composedAt``,
    /// which differs on every composition by construction. `true` when there is no `previous`.
    ///
    /// **The one test both ends use** (`docs/superpowers/specs/2026-10-07-complication-current-design.md`
    /// §4.6). The phone spends a complication push only on news, and the watch reloads its face only on
    /// news: `refresh()` republishes on every foreground, and a push or a background reload spent on
    /// "synced at" alone is one the day's budget no longer has.
    ///
    /// **Re-stamps a whole copy, then compares the whole value** — never a list of fields, which is
    /// correct only on the day it is written (`tasks/lessons.md`, 2026-08-30). A field added to the wire
    /// later is compared here without anyone touching this method.
    func isNews(since previous: WristMirror?) -> Bool {
        guard var restamped = previous else { return true }
        restamped.composedAt = composedAt
        return restamped != self
    }
}

#endif

#if canImport(WatchConnectivity)
import WatchConnectivity

/// The WatchConnectivity session, wrapped the way `NotificationManager.ReminderScheduler` wraps
/// `UNUserNotificationCenter` — but as a class, not a struct of closures: `WCSessionDelegate` is a
/// real delegate protocol a type conforms to, not a sealed-`init` singleton that forbids
/// subclassing the way `UNUserNotificationCenter` does.
///
/// **Never `@MainActor`, and marked `nonisolated` explicitly rather than left to infer.**
/// `WCSession`'s own header states delegate callbacks land on "a non-main serial queue" — a
/// `@MainActor` type conforming to a nonisolated delegate protocol produces `#ConformanceIsolation`,
/// a warning at this project's `SWIFT_VERSION = 5.0` and an error at Swift 6, and rule
/// `43-concurrency` treats a new warning as a gate failure today (spec §6).
///
/// **The explicit `nonisolated` documents intent even though this project's current build settings
/// cannot demonstrate its absence via a compiler diagnostic.** Every native target sets
/// `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`, which is exactly the mechanism that silently
/// inferred `@MainActor` onto `Key.wristApplied`, `AppLanguage.code`, `vesselSlots` and
/// `WristModel.requestSend` before each needed the identical explicit keyword — every one of those
/// is a plain Swift declaration, and removing the keyword from any of them does reproduce a real
/// "main actor-isolated … can not be referenced from a nonisolated context" warning on this
/// toolchain. `WristLink` was probed the same way, three separate times — an unapplied reference to
/// `activate()`, a direct synchronous call to it, and a control experiment with a freshly-added,
/// unrelated `NSObject` subclass exposing one plain unmarked method, all read from a non-`@MainActor`
/// `@Test` context — and **none of the three reproduced a warning, with or without this keyword**.
/// The most likely explanation is `SWIFT_APPROACHABLE_CONCURRENCY = YES` (also set on every target),
/// which relaxes several categories of this exact class of diagnostic; it does not by itself prove
/// the underlying isolation was ever safe to omit; a class conforming to `NSObject` and an `@objc
/// optional` delegate protocol may simply route isolation checking differently than a plain
/// declaration does, in a way this probe could not distinguish either. Kept explicit regardless,
/// on the same reasoning as its four siblings above and because `WCSession`'s own header is
/// unambiguous that a callback lands off-main — this is the safe, self-documenting spelling of
/// "never `@MainActor`" whether or not the compiler currently enforces it, and it costs nothing to
/// state.
///
/// **This type itself never hops to the main actor.** Its delegate methods post a `Notification`
/// synchronously, straight from whatever queue `WCSession` calls them on — that is what "never
/// `@MainActor`" buys, and it needs no hop of its own to stay correct, because posting is
/// thread-safe and every observer is responsible for its own isolation. The hop happens one step
/// further out, on the *receiving* side: `WristInbox`/`WristModel` register their observers with
/// `queue: .main` and enter isolation with `MainActor.assumeIsolated` — the same idiom
/// `DataManager.startObservingDayChanges()` already established for `NotificationCenter`
/// observations, not the `Task { @MainActor in }` shape this file's own header comment once claimed
/// for this class (rule `43-concurrency` is corrected to match, `.claude/rules/43-concurrency.md`).
///
/// One type, one behaviour that **branches by platform** rather than one instance configured
/// differently per side — `Sendable` is earned by holding zero stored properties, so there is
/// nothing for the compiler to reject, and exactly one `static let live` retains it for the whole
/// process, on either side of the pairing.
nonisolated final class WristLink: NSObject, WCSessionDelegate, Sendable {

    /// The **strong** retainer. `WCSession.delegate` is `weak` (`WCSession.h:43`) and nothing else
    /// in this design holds one — without this, ARC frees the delegate the instant `activate()`
    /// returns, and every transfer afterward fails `SessionMissingDelegate` (7003) with no
    /// diagnostic in Debug or Release.
    static let live = WristLink()

    private override init() { super.init() }

    /// Activates the session and installs `self` as its delegate. `WCSession` tolerates redundant
    /// `activate()` calls, so this is safe to call more than once.
    func activate() {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        session.delegate = self
        session.activate()

        #if os(watchOS)
        // Spec §4 chose `updateApplicationContext` precisely because its payload is **a property,
        // readable on the watch's own wake with no callback and no ordering dependency** — and yet
        // nothing in this app ever read that property, so the watch depended entirely on
        // `didReceiveApplicationContext` firing while it happened to be running. A context that
        // landed while the watch app was not running was therefore invisible until the phone
        // published again, which (before the activation publish added below) could be never.
        //
        // Reading it here closes that hole from the receiving side, and is safe to do unconditionally:
        // it is last-write-wins state, `WristModel.apply(_:)` is idempotent, and an empty dictionary
        // before the first sync simply decodes to nil. A push can now deliver a mirror ahead of its
        // context, so the context re-read here may be older than the mirror held — and `apply(_:)`
        // sets an older one aside rather than taking it (spec 2026-10-07 §4.5).
        applyPersistedContext(from: session)
        #endif
    }

    #if os(watchOS)
    /// Decodes whatever the system is already holding for us and posts it on the same channel a live
    /// delegate callback would. Separate from `activate()` only so the intent reads at the call site.
    private func applyPersistedContext(from session: WCSession) {
        guard let mirror = Self.decodeMirror(from: session.receivedApplicationContext),
              mirror.schemaVersion == WristMirror.currentSchemaVersion else { return }
        NotificationCenter.default.post(name: Self.didReceiveMirrorNotification, object: nil, userInfo: ["mirror": mirror])
    }

    // MARK: - Holding a background wake open (watch)

    /// Returns once the session has handed over everything it was woken to deliver — activated, with
    /// no content pending — or after about ten seconds, or the moment the system cancels the task.
    ///
    /// **What `.backgroundTask(.watchConnectivity)` awaits after `activate()`.** That task is complete
    /// when its closure returns, so a closure that returned straight after activating let the system
    /// suspend the app before anything had been delivered to it. Apple's instruction for the WatchKit
    /// form of the same task is to defer completion "until after you've activated your session and
    /// received all the pending data", using `hasContentPending`
    /// (`docs/superpowers/specs/2026-10-07-complication-current-design.md` §3, §4.2).
    ///
    /// **Polls rather than observes:** `activationState` is documented as key-value observable,
    /// `hasContentPending` is not. **Bounded,** so a flag that never clears cannot hold a wake open,
    /// and **cancellable,** because cancelling is how the system ends a task that has run out of time —
    /// and a closure still running past that risks the app being terminated.
    nonisolated static func waitForPendingDelivery() async {
        let delivered = await poll(
            until: {
                let session = WCSession.default
                return session.activationState == .activated && !session.hasContentPending
            },
            every: .milliseconds(100), atMost: 100
        )
        #if DEBUG
        if !delivered {
            print("[WaterBuddy] A background wake ended with WatchConnectivity content still pending.")
        }
        #endif
    }
    #endif

    #if os(iOS)
    /// Returns once `WCSession` has activated, after about a second, at once where `WCSession` is
    /// unsupported, or the moment the task is cancelled.
    ///
    /// **What `LogServingIntent` awaits before it logs.** Siri launches the app in the background just
    /// to run the intent, and `WaterBuddyApp.init()` starts activation on that same launch — so the
    /// intent's mutation could publish before the session is up, and
    /// ``DataManager/requestWristPublish(from:)`` drops a publish that throws `sessionNotActivated`.
    /// Bounded, because a watch that never answers must not hold Siri's reply; the publish on
    /// activation (`activationDidCompleteWith`) still fires later if the process is alive. The pure
    /// half is ``poll(until:every:atMost:)``.
    nonisolated static func waitUntilActivated() async {
        guard WCSession.isSupported() else { return }
        _ = await poll(until: { WCSession.default.activationState == .activated },
                       every: .milliseconds(100), atMost: 10)
    }
    #endif

    /// Checks `isDone` up to `attempts` times, `interval` apart, and says whether it ever held — `false`
    /// at once if the task is cancelled. The pure half of `waitForPendingDelivery()` on the watch and of
    /// `waitUntilActivated()` on the phone — which is why it is compiled for both — testable with no
    /// session (`WristLinkDeliveryTests`).
    nonisolated static func poll(until isDone: () -> Bool, every interval: Duration, atMost attempts: Int) async -> Bool {
        for attempt in 0..<max(attempts, 0) {
            if isDone() { return true }
            guard attempt < attempts - 1 else { break }
            do {
                try await Task.sleep(for: interval)
            } catch {
                return false
            }
        }
        return false
    }

    // MARK: - Sending (wrist → phone)

    /// Splits `pours` into one or more `WristBatch`es of at most `WristBatch.maximumPoursPerChunk`
    /// each, all sharing `batchId`. The pure half of sending — no `WCSession`, testable with no
    /// paired watch.
    nonisolated static func chunk(_ pours: [WristPour], batchId: UUID) -> [WristBatch] {
        guard !pours.isEmpty else { return [] }
        let groups = stride(from: 0, to: pours.count, by: WristBatch.maximumPoursPerChunk).map {
            Array(pours[$0..<min($0 + WristBatch.maximumPoursPerChunk, pours.count)])
        }
        return groups.enumerated().map { index, chunkPours in
            WristBatch(
                schemaVersion: WristBatch.currentSchemaVersion, batchId: batchId,
                chunkIndex: index, chunkCount: groups.count, pours: chunkPours
            )
        }
    }

    /// Sends pours to the phone. `WristModel.requestSend` (Task 11) is this function's only caller —
    /// wired for real in Task 12's own Step 5, replacing that task's no-op default.
    ///
    /// `transferUserInfo` is the carrier of record: durable across sender exit, survives the
    /// process being killed, needs no reachability (spec §4's wire table). `sendMessage` alongside
    /// it is "a deliberate heresy" — the only documented way to wake the phone app — and its
    /// failure is swallowed on purpose: the identical batch is already durably queued above, and
    /// folding is idempotent under `WaterLog.id`, so both landing produces exactly one serving.
    nonisolated static func send(_ pours: [WristPour]) {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        for batch in chunk(pours, batchId: UUID()) {
            guard let data = try? JSONEncoder().encode(batch) else { continue }
            session.transferUserInfo(["batch": data])
        }
        if session.activationState == .activated, session.isReachable {
            session.sendMessage(["wake": true], replyHandler: nil, errorHandler: { _ in })
        }
    }

    #if os(iOS)
    // MARK: - Pushing to the face (phone → wrist)

    /// Sends the watch's complication the mirror just written to the application context, with the one
    /// priority the system reserves for a complication on the active face: transferred at once, waking
    /// the watch app in the background to take it (`WCSession.h`, `transferCurrentComplicationUserInfo:`).
    /// The context stays the record; this only gets the same mirror there sooner
    /// (`docs/superpowers/specs/2026-10-07-complication-current-design.md` §4.4).
    ///
    /// **Only news, and only while the face can use it.** A mirror that is not news against `lastSent`
    /// spends nothing — `refresh()` republishes on every foreground, against a budget of 50 pushes a
    /// day. Nor does a complication that is not on the active face. At zero remaining, the SDK would
    /// send an ordinary user-info transfer instead, which the context already covers, so that is
    /// skipped too, and said so in `DEBUG`.
    ///
    /// **A replacement cancels what it replaces.** A push superseded while still queued is untagged but
    /// kept, and delivered after the one that replaced it (`WCSession.h`) — only to wake the watch and
    /// be set aside by `WristModel.apply(_:)`. Only a push about to be sent cancels: a publish that is
    /// not news leaves a waiting push alone, since it may be the only fast copy of a real change.
    nonisolated static func pushToFace(_ mirror: WristMirror, encoded data: Data, after lastSent: WristMirror?, in session: WCSession) {
        guard mirror.isNews(since: lastSent), session.isComplicationEnabled else { return }
        guard session.remainingComplicationUserInfoTransfers > 0 else {
            #if DEBUG
            print("[WaterBuddy] No complication pushes left today; the watch catches up through the application context.")
            #endif
            return
        }
        for transfer in session.outstandingUserInfoTransfers where transfer.userInfo["mirror"] != nil {
            transfer.cancel()
        }
        session.transferCurrentComplicationUserInfo(["mirror": data])
    }
    #endif

    // MARK: - Decoding (the pure half — testable with no paired watch)

    nonisolated static func decodeBatch(from userInfo: [String: Any]) -> WristBatch? {
        guard let data = userInfo["batch"] as? Data else { return nil }
        return try? JSONDecoder().decode(WristBatch.self, from: data)
    }

    nonisolated static func decodeMirror(from context: [String: Any]) -> WristMirror? {
        guard let data = context["mirror"] as? Data else { return nil }
        return try? JSONDecoder().decode(WristMirror.self, from: data)
    }

    /// Posted with the decoded `WristBatch`, wrist → phone, in lieu of `WristLink` naming
    /// `WristInbox` directly.
    ///
    /// **Why the indirection:** `WristLink` lives in `DataManager.swift`, which is also compiled
    /// into `WaterBuddyWidgetExtension` (already in that target's exception set, for the wire
    /// structs and `WaterSnapshot` above) — but `WristInbox` is deliberately app-only
    /// (`WristInbox.swift`'s own header), absent from the widget's exception set. `#if !os(watchOS)`
    /// is true for *both* the phone app and the widget extension, so a direct
    /// `WristInbox.shared.receive(batch)` call at this call site fails with "cannot find 'WristInbox'
    /// in scope" the moment the widget extension is built — `os(watchOS)` alone cannot distinguish
    /// "the container app" from "an iOS app extension"; only target membership can, and Swift has no
    /// `#if` conditional for that. Posting through `NotificationCenter` — the same decoupling point
    /// `startObservingDayChanges()` already reaches for above — lets this file name only Foundation
    /// symbols, so it compiles identically in both targets. The widget extension posts this exactly
    /// as often as it calls `activate()`: never, so having no observer there is inert, not a bug.
    ///
    /// `WristInbox.shared` must exist (and so have registered its observer) before this can ever
    /// fire — the app's entry point wiring `WristLink.live.activate()` (Task 13) must also touch
    /// `WristInbox.shared` once, so construction — and observer registration — happens no later than
    /// activation.
    static let didReceiveBatchNotification = Notification.Name("sardor.WaterBuddy.wristLink.didReceiveBatch")

    /// Posted with the decoded `WristMirror`, phone → wrist, in lieu of `WristLink` naming
    /// `WristModel` directly — for both lanes: a delivered application context, and a mirror pushed to
    /// the complication (spec 2026-10-07 §4.5).
    ///
    /// **Why the indirection, the same shape as `didReceiveBatchNotification` above, mirrored:**
    /// `WristLink` lives in `DataManager.swift`, which — since Task 16 — is also compiled into
    /// `WaterBuddyWatchWidget` (in that target's own exception set, for `sharedDefaults`/`Key`/
    /// `WristMirror`, rule `40-widget` one platform over) — but `WristModel` sits in
    /// `WaterBuddyWatch/`, outside every exception set that reaches `WaterBuddyWatchWidget` (and
    /// deliberately so: the widget's `TimelineProvider` must never touch `WristModel.shared`, the
    /// same rule that keeps `HydrationProvider` off `DataManager.shared`). `#if os(watchOS)` is true
    /// for *both* the watch app and the watch widget extension, so a direct
    /// `WristModel.shared.apply(mirror)` call at this call site fails with "cannot find 'WristModel'
    /// in scope" the moment the widget extension is built. Posting through `NotificationCenter` lets
    /// this file name only Foundation/WatchConnectivity symbols, so it compiles identically in both
    /// targets. The widget extension never calls `WristLink.live.activate()`, so it never receives an
    /// application context and never posts this — having no observer there is inert, not a bug.
    ///
    /// `WristModel.shared` must exist (and so have registered its observer) before this can ever
    /// fire. `WaterBuddyWatchApp.init()` calls `WristLink.live.activate()` first, but `WCSession`
    /// activation itself is asynchronous — the earliest a real delegate callback can arrive is well
    /// after `WristView`'s own `@State private var model = WristModel.shared` has run, which SwiftUI
    /// evaluates while building the very same launch's window content. Unlike `WristInbox`, which
    /// needs an explicit extra touch at the phone's entry point (Task 13) because nothing else on
    /// that side constructs it, `WristModel.shared` has no such gap to close here.
    static let didReceiveMirrorNotification = Notification.Name("sardor.WaterBuddy.wristLink.didReceiveMirror")

    // MARK: - WCSessionDelegate

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        #if DEBUG
        if let error {
            print("[WaterBuddy] WCSession activation failed: \(error.localizedDescription)")
        }
        #endif

        #if os(iOS)
        // Activation is asynchronous, and every publish site in `DataManager` is a foreground or
        // mutation event that can fire *before* it completes: `requestWristPublish` guards only
        // `WCSession.isSupported()`, so a pre-activation call throws `WCErrorCodeSessionNotActivated`
        // into a DEBUG-only catch and is gone, with nothing to retry it. On a cold launch that is a
        // real race — `DataManager.shared` is built before `WristLink.live.activate()` runs — and
        // losing it leaves the watch on its pre-sync screen until the user foregrounds the phone a
        // second time.
        //
        // Publishing from the completion callback is the one moment guaranteed to be after
        // activation, and it costs nothing when a publish already succeeded: the context is
        // last-write-wins, so a redundant identical write is a no-op on the wire.
        guard activationState == .activated else { return }
        DataManager.requestWristPublish(from: DataManager.sharedDefaults)
        #endif
    }

    #if os(iOS)
    /// The watch app was just installed, or a different watch was paired. Either way the counterpart
    /// has no mirror yet and nothing else in this design would send one: every other publish site is
    /// a phone-side foreground or mutation, and the user has no reason to touch their phone right
    /// after installing something on their watch. Without this, a freshly installed watch app waits
    /// for an unrelated phone interaction before it can show anything real.
    func sessionWatchStateDidChange(_ session: WCSession) {
        guard session.isPaired, session.isWatchAppInstalled else { return }
        DataManager.requestWristPublish(from: DataManager.sharedDefaults)
    }

    func sessionDidBecomeInactive(_ session: WCSession) {}

    /// A different watch may be paired next — Apple's own documented recovery is to reactivate.
    func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }
    #endif

    /// Both directions, one per platform. Wrist → phone, a batch of pours; phone → wrist, a mirror
    /// pushed to the complication (``pushToFace(_:encoded:after:in:)``). Each posts a notification
    /// rather than calling `WristInbox` or `WristModel` directly — see the two constants' DocC for why.
    /// A pushed mirror is the only user info a watch receives: batches travel wrist → phone alone.
    func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        #if os(watchOS)
        // The context's own notification, so `WristModel` keeps one door — and its "never older" rule
        // is what sets aside a push that lands after the one that replaced it (spec 2026-10-07 §4.5).
        guard let mirror = Self.decodeMirror(from: userInfo), mirror.schemaVersion == WristMirror.currentSchemaVersion else { return }
        NotificationCenter.default.post(name: Self.didReceiveMirrorNotification, object: nil, userInfo: ["mirror": mirror])
        #else
        guard let batch = Self.decodeBatch(from: userInfo), batch.schemaVersion == WristBatch.currentSchemaVersion else { return }
        NotificationCenter.default.post(name: Self.didReceiveBatchNotification, object: nil, userInfo: ["batch": batch])
        #endif
    }

    /// Phone → wrist. Only meaningful on `watchOS` — the phone composes a mirror, it never applies
    /// one to itself.
    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        #if os(watchOS)
        guard let mirror = Self.decodeMirror(from: applicationContext), mirror.schemaVersion == WristMirror.currentSchemaVersion else { return }
        NotificationCenter.default.post(name: Self.didReceiveMirrorNotification, object: nil, userInfo: ["mirror": mirror])
        #endif
    }
}
#endif

extension DataManager {

    /// Reads today's hydration out of the shared suite without mutating anything.
    ///
    /// Applies the same day-ordinal rollover rule as ``resetIfNeeded()`` — a total stamped
    /// yesterday reports as zero — but only in the returned value. The store is left exactly as
    /// it was found, so the app remains the only writer of the rollover and a widget rendered at
    /// 00:01 cannot race the app into clearing the day.
    ///
    /// - Parameters:
    ///   - defaults: The store to read. Defaults to the App Group suite.
    ///   - calendar: Decides when today ends. Defaults to the user's local Gregorian day.
    ///   - now: The clock. Injectable so the rollover is testable without waiting a day.
    nonisolated static func snapshot(
        defaults: UserDefaults = DataManager.sharedDefaults,
        calendar: Calendar = .waterBuddyDay,
        now: Date = Date(),
        measurementSystem: Locale.MeasurementSystem = Locale.current.measurementSystem
    ) -> WaterSnapshot {
        var water = defaults.integer(forKey: Key.currentWater).clamped(to: 0...maximumDailyIntake)

        // `if let`, not `guard let ... else { water = 0 }`: a *missing* marker means a build that
        // never stamped a day, which `resetIfNeeded()` adopts without resetting. Reporting zero
        // there would blank the widget for everyone upgrading.
        if let lastActiveDay = defaults.object(forKey: Key.lastActiveDay) as? Int,
           lastActiveDay != dayOrdinal(for: now, in: calendar) {
            water = 0
        }

        let unit = resolveVolumeUnit(in: defaults, measurementSystem: measurementSystem)
        return WaterSnapshot(
            currentWater: water,
            dailyGoal: resolveDailyGoal(in: defaults),
            language: resolveLanguage(in: defaults),
            // The middle vessel — the one the widget's single button logs and draws, and the one the
            // Siri shortcut logs — as poured in the unit.
            serving: usualServing(in: defaults, unit: unit),
            // The week widget's bars; the day of `now` is laid over them from `water`
            // (``WaterSnapshot/week(endingOn:calendar:)``).
            weekTotals: readWeekTotals(from: defaults),
            // That middle vessel's glyph, which the Control Center control draws (D19).
            servingGlyph: usualGlyph(in: defaults),
            // The theme the Home Screen and week widgets draw in (§3.5).
            theme: resolveTheme(in: defaults),
            // The unit every widget draws and speaks a figure in (spec `2026-12-15-release-1-7-design.md` §3.5).
            unit: unit
        )
    }

    /// The next local midnight after `date` — when a widget's total should visibly fall back to
    /// zero.
    ///
    /// Uses the same calendar as the rollover itself, so the widget and the app never disagree
    /// about when the day turns.
    nonisolated static func nextDayBoundary(
        after date: Date = Date(),
        calendar: Calendar = .waterBuddyDay
    ) -> Date {
        calendar.nextDate(
            after: date,
            matching: DateComponents(hour: 0, minute: 0, second: 0),
            matchingPolicy: .nextTime
        ) ?? date.addingTimeInterval(24 * 60 * 60)
    }

    /// Where `instant` falls in the local day that contains it, from `0` at its first midnight to
    /// `1` at its last.
    ///
    /// **A fraction of that day's real length** — from the start of the day to
    /// ``nextDayBoundary(after:calendar:)`` — never of 86,400 seconds. A daylight-saving day is 23
    /// or 25 hours long, and noon on one is not half-way through it (rule `30-rollover`).
    nonisolated static func dayFraction(of instant: Date, in calendar: Calendar) -> Double {
        let start = calendar.startOfDay(for: instant)
        let length = nextDayBoundary(after: instant, calendar: calendar).timeIntervalSince(start)
        guard length > 0 else { return 0 }
        return min(max(instant.timeIntervalSince(start) / length, 0), 1)
    }

    /// The instants at which `hours` o'clock fall on the local day containing `instant`.
    ///
    /// Each is set on the day's own midnight with `date(bySettingHour:minute:second:of:)`, the
    /// way a reminder's slot is (rule `80-notifications`), so six o'clock is six on the wall
    /// whatever the day's length. An hour the calendar cannot place is left out rather than
    /// force-unwrapped.
    nonisolated static func hours(_ hours: [Int], onDayOf instant: Date, in calendar: Calendar) -> [Date] {
        let start = calendar.startOfDay(for: instant)
        return hours.compactMap { calendar.date(bySettingHour: $0, minute: 0, second: 0, of: start) }
    }

    /// Midnight, `days` − 1 calendar days before the day containing `now`: where a window of
    /// `days` days, today included, starts.
    ///
    /// The one definition of where a window starts, as ``nextDayBoundary(after:calendar:)`` is of
    /// where a day ends. Stepped with `date(byAdding: .day,…)`: a DST day is 23 or 25 hours long,
    /// so a walk in multiples of 86,400 seconds can land an hour off midnight (rule `30-rollover`).
    ///
    /// `nil` only if the calendar cannot step back.
    nonisolated static func windowStart(days: Int, endingOn now: Date, calendar: Calendar) -> Date? {
        calendar.date(byAdding: .day, value: -(days - 1), to: calendar.startOfDay(for: now))
    }

    /// The start of the first day ``DataManager/history`` shows: midnight, ``historyWindow`` − 1
    /// calendar days before the day containing `now`.
    ///
    /// The one definition of where the week starts, as ``nextDayBoundary(after:calendar:)`` is of
    /// where a day ends. The bars' fetch and the History sheet's wheel both call it, so the oldest
    /// bar and the earliest instant the sheet offers cannot disagree. It is
    /// ``windowStart(days:endingOn:calendar:)`` at ``historyWindow`` days.
    ///
    /// `nil` only if the calendar cannot step back a day.
    nonisolated static func historyWindowStart(endingOn now: Date, calendar: Calendar) -> Date? {
        windowStart(days: historyWindow, endingOn: now, calendar: calendar)
    }
}

// MARK: - Supporting extensions

extension Calendar {

    /// The calendar WaterBuddy uses to decide when today ends.
    ///
    /// Pinned to Gregorian so a device set to a non-Gregorian calendar still gets a
    /// 24-hour day, and built fresh on each access so a `TimeZone.autoupdatingCurrent`
    /// change (the user flying somewhere) takes effect.
    static var waterBuddyDay: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .autoupdatingCurrent
        calendar.locale = Locale(identifier: "en_US_POSIX")
        return calendar
    }
}

private extension Comparable {

    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
