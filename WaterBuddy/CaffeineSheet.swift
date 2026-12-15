//
//  CaffeineSheet.swift
//  WaterBuddy
//
//  Created by Sardor Allaberganov on 28/11/26.
//

import SwiftUI

/// Caffeine's settings, edited (spec `2026-11-28-caffeine-design.md` §6): the daily limit, how strong the user's
/// coffee and tea are, and the cut-off reminder.
///
/// **Each change is saved as it is made**, through ``DataManager/caffeine`` and ``DataManager/caffeineCutoff`` —
/// there is no *Save* to forget, as on ``ReminderScheduleSheet``. Every step goes through ``Caffeine``'s own
/// `with(…)`, and the steppers move along ``Caffeine``'s menus, so the sheet can only write settings the suite
/// accepts. It reads the manager live rather than a copy: nothing else writes these while it is open.
///
/// Opened only for a Premium holder: Settings' card opens the paywall for anyone else (R5).
struct CaffeineSheet: View {

    @Environment(DataManager.self) private var manager
    @Environment(\.strings) private var strings
    @Environment(\.locale) private var locale
    @Environment(\.volumeUnit) private var unit
    @Environment(\.aurora) private var aurora

    /// Bumped by every step and switch, for the selection tick (rule `60-design-system`).
    @State private var steps = 0

    /// Whether the sheet has landed (``Landing``). Presentation state, gone with the sheet.
    @State private var landed = false

    var body: some View {
        ZStack {
            AuroraBackground()

            // Whole at every ordinary size, scrolling once the type outgrows the sheet (rule `65-accessibility`).
            GeometryReader { proxy in
                ScrollView {
                    // The heading comes whole with the sheet; what it edits rises in under it once it has landed.
                    VStack(alignment: .leading, spacing: Self.gap) {
                        topBar
                        limitPane.lands(landed, order: 0)
                        strengthsPane.lands(landed, order: 1)
                        cutoffPane.lands(landed, order: 2)
                        footnotePane.lands(landed, order: 3)
                    }
                    .padding(.horizontal, ScreenMetrics.margin)
                    .padding(.vertical, Self.verticalInset)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(minHeight: proxy.size.height, alignment: .top)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .preferredColorScheme(.dark)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .sensoryFeedback(Haptics.select, trigger: steps)
        .tracksLanding($landed)
    }

    // MARK: - Parts

    /// The heading and the shared close button, labelled *Done*: there is nothing to save.
    private var topBar: some View {
        HStack(alignment: .center, spacing: 12) {
            Text("Caffeine", bundle: strings)
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)
                .legibleOnBackdrop()
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            SheetCloseButton(label: "Done")
        }
    }

    private var limitPane: some View {
        stepper(
            "Daily limit",
            value: Binding(
                get: { manager.caffeine.limit },
                set: { commit(manager.caffeine.with(limit: $0)) }
            ),
            menu: Caffeine.limits,
            drawn: strings.figure("%1$@ mg", manager.caffeine.limit, locale: locale),
            spoken: strings.localized("%1$d milligrams", manager.caffeine.limit, locale: locale)
        )
        .pane()
    }

    private var strengthsPane: some View {
        VStack(alignment: .leading, spacing: 16) {
            strength(of: .coffee, title: "Coffee", menu: Caffeine.coffeeStrengths) { manager.caffeine.with(coffee: $0) }
            strength(of: .tea, title: "Tea", menu: Caffeine.teaStrengths) { manager.caffeine.with(tea: $0) }
        }
        .pane()
    }

    /// One drink's strength, and under it what the Glass holds at that strength: the user's own serving, so the
    /// figure means something without arithmetic.
    private func strength(of drink: Drink, title: LocalizedStringKey, menu: [Int],
                          changed: @escaping (Int) -> Caffeine) -> some View {
        let value = manager.caffeine.strength(of: drink)
        // The Glass as it pours in the unit, so the line says what a US label does: 95 mg in an 8 fl oz Glass of coffee.
        // The strengths stay per 100 ml in both units (spec `2026-12-15-release-1-7-design.md` E7).
        let glass = unit.poured(manager.servings[DataManager.usualSlot])
        return VStack(alignment: .leading, spacing: 4) {
            stepper(
                title,
                value: Binding(get: { manager.caffeine.strength(of: drink) }, set: { commit(changed($0)) }),
                menu: menu,
                drawn: strings.figure("%1$@ mg per 100 ml", value, locale: locale),
                spoken: strings.localized("%1$d milligrams per 100 millilitres", value, locale: locale)
            )
            Text(strings.figure(unit.key("A %1$@ ml serving: %2$@ mg"), unit.shown(glass),
                                manager.caffeine.milligrams(in: glass, of: drink), locale: locale))
                .note()
                // The stepper already speaks the strength; the line is the same figure worked out.
                .accessibilityHidden(true)
        }
    }

    /// A stepper along a menu, its title over its figure. One control, labelled with its title and valued in
    /// milligrams (rule `65-accessibility`).
    ///
    /// **The stepper's label is its title alone, and the figure stands under it, outside the stepper.** A stepper
    /// speaks every text in its label, joined: with the figure inside and a label laid over it, VoiceOver read *Daily
    /// limit, 400 mg, Daily limit* (`CaffeineUITests`, 2026-11-28). The figure is drawn for the eye and hidden; the
    /// stepper's value says it in milligrams.
    private func stepper(_ title: LocalizedStringKey, value: Binding<Int>, menu: [Int],
                         drawn: String, spoken: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Stepper(value: value, in: (menu.first ?? 0)...(menu.last ?? 0), step: Self.step(of: menu)) {
                Text(title, bundle: strings)
                    .font(Self.title)
                    .foregroundStyle(.white)
            }
            .frame(minHeight: 44)
            .accessibilityValue(spoken)

            // Wraps rather than shrinks or cuts: one line at the largest size drew *40 mg per 10…* (the walk, W1).
            Text(drawn)
                .font(.body.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityHidden(true)
        }
    }

    private var cutoffPane: some View {
        VStack(alignment: .leading, spacing: 8) {
            Toggle(isOn: cutoffBinding) {
                Text("Cut-off reminder", bundle: strings)
                    .font(Self.title)
                    .foregroundStyle(.white)
            }
            .toggleStyle(SwitchToggleStyle(tint: aurora.accent))
            .frame(minHeight: 44)
            // Off is always reachable; on waits for *Smart reminders*, whose permission it rides on (D8).
            .disabled(!manager.remindersEnabled && manager.caffeineCutoff == nil)
            .accessibilityLabel(Text("Cut-off reminder", bundle: strings))
            .accessibilityHint(Text(cutoffLine))
            .takesQuickTaps(cutoffBinding)
            .allowsHitTesting(manager.remindersEnabled || manager.caffeineCutoff != nil)

            if let hour = manager.caffeineCutoff {
                hourMenu(hour)
            }

            Text(cutoffLine)
                .note()
                // The switch's hint says it.
                .accessibilityHidden(true)
        }
        .pane()
    }

    /// On at the suggested hour, off by removing it; each a change of plan, through the manager.
    private var cutoffBinding: Binding<Bool> {
        Binding(
            get: { manager.caffeineCutoff != nil },
            set: { on in
                guard on != (manager.caffeineCutoff != nil) else { return }
                if on, !manager.remindersEnabled { return }
                manager.caffeineCutoff = on ? Caffeine.suggestedCutoff : nil
                steps += 1
            }
        )
    }

    private var cutoffLine: String {
        manager.remindersEnabled
            ? strings.localizedString(forKey: "One reminder at this hour, telling you to switch to water.", value: nil, table: nil)
            : strings.localizedString(forKey: "Turn on Smart reminders in Settings to get it.", value: nil, table: nil)
    }

    /// The cut-off's hour, chosen from a menu of ``Caffeine/cutoffHours``, in the schedule sheet's own words for an
    /// hour (``ReminderScheduleSheet/hourLabel(_:locale:calendar:)``).
    private func hourMenu(_ hour: Int) -> some View {
        Menu {
            ForEach(Array(Caffeine.cutoffHours), id: \.self) { choice in
                Button(ReminderScheduleSheet.hourLabel(choice, locale: locale)) {
                    guard choice != manager.caffeineCutoff else { return }
                    manager.caffeineCutoff = choice
                    steps += 1
                }
            }
        } label: {
            HStack(spacing: 12) {
                Text("Cut-off hour", bundle: strings)
                    .font(.body)
                    .lineLimit(2)
                Spacer(minLength: 8)
                Text(ReminderScheduleSheet.hourLabel(hour, locale: locale))
                    .font(.body.weight(.semibold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .fixedSize()
                Image(systemName: "chevron.up.chevron.down")
                    .font(.footnote.weight(.semibold))
                    .accessibilityHidden(true)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .accessibilityLabel(Text("Cut-off hour", bundle: strings))
        .accessibilityValue(ReminderScheduleSheet.hourLabel(hour, locale: locale))
    }

    private var footnotePane: some View {
        Text(strings.localizedString(
            forKey: "The FDA and EFSA name 400 mg a day for most healthy adults, and EFSA 200 mg in pregnancy. Coffee and tea vary, so set yours above. A guide, not medical advice.",
            value: nil, table: nil
        ))
        .note()
        .pane()
    }

    private func commit(_ caffeine: Caffeine) {
        guard caffeine != manager.caffeine else { return }
        manager.caffeine = caffeine
        steps += 1
    }

    // MARK: - Measures

    private static let gap: CGFloat = 16
    private static let verticalInset: CGFloat = 24
    /// Settings' card title, for the same panes.
    private static let title: Font = .body.weight(.semibold)

    /// A menu's step: the distance between its first two values.
    private static func step(of menu: [Int]) -> Int {
        menu.count > 1 ? menu[1] - menu[0] : 1
    }
}

private extension View {

    /// Settings' card, for a sheet: `.frosted` + `.raised`, the pair every pane here shares, since each carries
    /// sentence-length text beside its control (rule `60-design-system`).
    func pane() -> some View {
        padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .liquidGlass(density: .frosted, elevation: .raised)
    }
}

private extension Text {

    /// Settings' card note — `.subheadline` at white 0.92, the value measured on its own panes (`docs/DESIGN.md`,
    /// *Settings, measured*) — so the same glass carries the same contrast.
    func note() -> some View {
        font(.subheadline)
            .foregroundStyle(.white.opacity(0.92))
            .fixedSize(horizontal: false, vertical: true)
    }
}
