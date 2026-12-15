# ROADMAP — WaterBuddy

**What this is.** The order in which WaterBuddy grows, release by release, as the owner approved it
on 2026-10-13. It says **what** comes next and **why in that order**. It does not say how anything
is built: every item still gets its own design when its turn comes — a short one in chat if small,
a spec under `docs/superpowers/specs/` and a plan under `docs/superpowers/plans/` if large — and
each design is approved before its code.

**Authority.** Below the DocC on the type being changed, `.claude/rules/` and `CLAUDE.md`. A line
here never licenses a rule change: where an item needs one (§8), the rule stands as written until
the owner approves the amendment's wording in writing, and that approval comes **before** any code.

**Where things stand.** `docs/AI_CONTEXT.md` is the record of what exists; this file is the record of
what is meant to. When an item ships, mark it here with its commits and move on — do not rewrite
the history of an item.

---

## 1. The goal, and the one promise

The owner's goal (2026-10-06): **stand out on the App Store and get users**, with a Plus/Premium
in-app subscription later.

The pitch, which every item below must keep true: **"WaterBuddy never charges you to log water."**
Premium sells extras — never logging. Pricing is monthly, yearly and lifetime — a free week on the
yearly alone; no weekly plans. *(The owner, 2026-10-21: the monthly plan added, $2.99 beside $19.99
a year and $39.99 once; until then this line read "yearly plus lifetime".)*

Why that pitch: a read-only scan on 2026-10-06 of about 430 recent US App Store reviews of six
hydration apps ranked complaints by how often they appeared, and paying to log water was first
(about 65 mentions, across every competitor read). The scan's figures are from that session's
record; the scan itself is not in this repository.

**The Premium line** (the owner's, 2026-10-21). Every Premium item below is held to three lines:
1. **No way of logging is ever Premium** — the app's row, the widget, the watch, Siri, Control
   Center, the reminder's *Log a Glass*, and every drink type 1.5.1 adds.
2. **Premium reads only what the free app already stores.** When a subscription lapses the extras
   go quiet; no serving, setting or figure is lost or hidden.
3. **Everything is worked out on the device** — no server, no account, no location.

## 2. Shipped so far

The first list, approved 2026-10-06 and worked in order:

| Item | Commit | Not done until |
|---|---|---|
| Skip the reminder due within an hour of a drink | `e6aa8ad` | — |
| Keep the watch complication current | `3010338` | the owner's device check, its spec §8.3 |
| Add or fix a serving at an earlier time or day | `9e8e6df` | — |
| Log the Glass by voice with a Siri phrase | `1bedde7` | the owner's device check, its spec §8.3 (#78, closed by observation, cause not found) |
| Today's water on the Lock Screen | `0f4f1be` | the owner's device check, its spec §7.5 |
| Log the Glass from Control Center | `809e848` | the owner's device check, its spec §7.4 |

**Version 1.1** (build 3, `eba1b1e`) was submitted to App Review on 2026-10-09, by the owner's
account; its outcome is not recorded in this repository. Version 1.0 is on the App Store.

**The premium redesign** (`docs/superpowers/specs/2026-10-09-premium-redesign-design.md`) is
committed through stage 3b and is in **no release yet**: stage 1, the glass (`c9ef45d`); stage 2,
Home (`1ced514`); stage 3, History (`e0762ab`); stage 3b, navigation and motion (`7368dec`).
*(2026-10-14: and stage 3c, the look — item 1.2.1 — as `a58b9e6`, committed and pushed on
2026-10-13. Stage 4, Settings — item 1.2.2 — is built and staged, not committed.)*
*(2026-10-14, evening: stage 4 — item 1.2.2 — is committed as `4e70235`, with its plan `c7d2661`,
docs `d58116f` and rule wording `1438122`. **Stage 5, the welcome — item 1.2.3 — is built, gated and
staged, not committed:** spec `docs/superpowers/specs/2026-10-14-welcome-design.md`, plan
`docs/superpowers/plans/2026-10-14-premium-redesign-stage-5.md`.)*
*(2026-10-16: stage 5 — item 1.2.3 — was committed as `d6a3817` (spec and plan), `2af8dbc` (feat),
`026ef71` (docs) and `6010e25` (rule wording). The redesign's stages 1 to 5 are all committed; this
file records no release after 1.1.)*

**The App Store product page header** — new on iOS 27, 3840 × 1646 px — is made and staged, not
committed: `Screenshots/en-US/ProductPageHeader/01-one-tap.png`, *"One tap. Watch it fill."*, from
`Tools/ProductPageHeader.html`. It shows the redesign, so it goes up with 1.2, not before.
*(2026-10-14: committed and pushed on 2026-10-13 as `6499619`, and this file as `2991495`.)*

---

## 3. Release 1.2 — the redesign, on the phone

**Why first.** Nothing built since 1.1 has reached a user. The redesign's own spec says stages 1 to
5 are the phone app and can ship as one version; this release is that version, plus the two small
items that make the first week better.

| # | Item | Free / Premium | Size |
|---|---|---|---|
| 1.2.1 | **Stage 3c, the look** — the glass (**a**), the vessel (**b**), the week card (**c**), a serving's glyph (**g**) | Free | Medium |
| 1.2.2 | **Stage 4, Settings** — the redesign's §7 | Free | Medium |
| 1.2.3 | **Stage 5, the welcome**, with the **goal calculator** in its goal step | Free | Medium |
| 1.2.4 | **Log from a reminder** | Free | Small |
| 1.2.5 | **Rating prompt** | Free | Small |
| 1.2.6 | **Russian plural forms** (#40) | Free | Small |
| 1.2.7 | **Device-check sweep** before submitting | — | Owner's time |
| 1.2.8 | **Store page**: new screenshots and the header | — | Small |

**1.2.1 — Stage 3c.** The four letters the owner marked on 2026-10-11 against the approved canvas.
**Ruled 2026-10-13: the contrast floors hold** — where the canvas's look and a floor collide (the
glass, the glyph, the week's cyan bars), the build gets as near the canvas as it can without any
measured pair falling under its floor, and shows the owner where it lands. Open when paused: which
approach for the glass (**a**) — re-tinting Apple's glass and drawing the lit rim over it, the
canvas's own recipe on every system, or lighter glass with brighter text. #85 — the hand-made pane,
which the shipped 1.1 draws, reads lighter than recorded and several pairs fall under their floor —
is in the same work: its own proposed remedy is to raise that pane's dark scrim.

**1.2.3 — The goal calculator.** The welcome's goal step offers a suggestion from a weight and an
activity level the user types in. Only the chosen goal is stored; the weight is used once and kept
nowhere. No Health access: that is 1.3. *(2026-10-14, stage 5: built — the weight is picked on a
wheel, in kilograms or pounds, not typed, and the activity is one of three choices.)*

**1.2.4 — Log from a reminder.** A *Log a Glass* button on the reminder notification itself, which
logs the usual serving without opening the app — the product's arc, *log without opening the app*,
reaching the one surface it does not reach yet. Its design must answer: the category and action are
registered by the app at launch, while reminders are also filed by the widget extension
(`AddWaterIntent` reconciles), so the content's category identifier lives in the shared
`NotificationManager`; the button's text is digit-free in all three languages (rule `70-privacy`);
and what a press does on a locked phone. *(2026-10-15: built in the tree, awaiting `/commit` and the
device sweep's eight steps (spec `2026-10-15-log-from-a-reminder-design.md` §7.4). Only the app
registers the category, in its queued reconcile; the action is not `.authenticationRequired`, so a
press is meant to run without unlocking, as the Siri phrase and the control do — proved only on an
unlocked simulator; and pending reminders still in the plan are filed again when their words differ,
so ones filed by 1.1 gain the button and ones filed before a change of language are put into the new
language.)* *(2026-10-16: committed as `2d233e1` (spec and plan), `418fad3` (feat), `fcfbc3c` (docs)
and `450d76f` (rule wording); the device sweep's steps still stand.)*

**1.2.5 — Rating prompt.** Apple's own review request, asked at a moment of success (say, a goal
reached on a later day, never in the first session). Apple caps how often it can show. **Needs a
rule change:** `StoreKit` is banned by name in rule `70-privacy` (§8). *(2026-10-15: built in the
tree, awaiting `/commit` and the device sweep (#137). Spec `2026-10-15-rating-prompt-design.md`: asked
about 2.2 s after the user's own pour on Home reaches the goal on the third day in a row, at most
once per app version; only Home's own pour starts the wait, so a goal reached anywhere else never
starts a request; a DEBUG build asks only when launched with the `-WaterBuddyReviewPrompt` argument. Whether it should wait for the eight-second *Undo* offer to end
is open, for the owner (#138).)* *(2026-10-16: committed as `5241030` (spec and plan), `86a44ed`
(feat), `314d63a` (docs) and `52ee815` (rule wording); #137's device check and #138 still stand.)*

**1.2.6 — Russian plurals (#40).** The shared Russian keys use one plural form. The redesign's
streak shows a bare number with no noun until this is fixed (decision D3, 2026-10-09).
*(2026-10-16: the spec is written and staged, for the owner's review —
`docs/superpowers/specs/2026-10-16-plural-forms-design.md`; no plan or code yet. The owner chose to
bring back both counted nouns, the streak's *12 days* and the strip's *5 servings*, and Apple's plural
variations formatted with the app's locale, through a new helper beside `figure`. Built, that locale
would group the figures too, spoken ones included, and with them the widgets' and the watch's,
closing #39.
Open: its D7, whether the three catalogues Xcode rewrote (#50) are committed or discarded first, as
their own change.)* *(2026-10-17: **built, gated and staged — not committed.** Plan
`docs/superpowers/plans/2026-10-17-plural-forms.md`, run inline. D7: the owner chose to discard
Xcode's rewrite. The chip draws *12 days* (*12 дней*, *12 kun*), the count alone where the noun does
not fit; the strip draws *5 servings*, trailing its heading or under it; every figure, spoken ones
and both widgets' and the watch's included, is grouped by the app's locale — closing #40 and #39. The
gate passed on the staged tree, iOS 27.0 and 26.5, before the final review's test-only fix; the unit
suite passed again after it. One open question became known issue #139, by the
owner's decision; what only a device shows joins 1.2.7.)* *(2026-10-18: committed on 2026-10-17 as
`5bc7a0a` (spec and plan), `419868a` (feat), `2451143` (docs) and `9999979` (rule wording).)*

**1.2.7 — The device-check sweep.** One sitting with the owner's iPhone and Apple Watch, before the
1.2 submission, working through every check still open: the complication (its spec §8.3), the Siri
phrase (§8.3), the Lock Screen widget (§7.5), the Control Center control (§7.4), and what stage 3b
left for a device (#116, #120). *(2026-10-14: and what stage 4 left — #129: Settings' step ticks
and language tick, never felt, and the vessels note's Russian name for Control Center.)*
*(2026-10-14, evening: and what stage 5 left — #130: the welcome's haptics; iOS's question about
notifications asked from the welcome, granted and refused; #100(d)'s walk — revoke the permission
in iOS Settings, come back, and see *Next reminder* go; what VoiceOver stops on in the welcome; and
the Russian and Uzbek of its 28 new strings.)* *(2026-10-15: and what 1.2.4 left — #133: its spec
§7.4's eight steps for the reminder's *Log a Glass* — unlocked, locked, on the watch, Double Tap, the
watch out of reach, before the first unlock (#72), an update over 1.1, VoiceOver — and whether a long
press and a tap in Notification Center behave on a device as the simulator did not; and #134's
*Follow device* case.)* *(2026-10-17: and what 1.2.6 left — VoiceOver reading a grouped figure as one
number, *2 000* in Russian and Uzbek, on Home's vessel and History's rows; the chip (*12 дней*) and
the strip (*5 порций*) in Russian on the iPhone; History under VoiceOver, where XCUITest lists hidden
text (#139) — the strip's count, its hour labels and the week card's figures each silent, the
strip's heading focused on itself; the Lock Screen widget's quiet form with *Allow Access When Locked
→ Lock Screen Widgets* off, which the simulator cannot reach without a passcode; the inline Lock
Screen shape, never placed on the simulator; a tinted Home Screen; and the watch's serving rows with a
vessel of 1,000 ml or more, grouped.)* *(2026-10-18: and what the lag fix left — #141(e): the owner
runs the app on the iPhone in Release (*Edit Scheme → Run → Release*) and in Debug, and says whether
the lag is gone; #140: whether a tap on iOS 26 is ever lost on a device.)*

**1.2.8 — Store page.** New iPhone screenshots of the redesign (the owner's 2026-10-09 ruling was
none until the redesign is built), the header, and the pitch in the subtitle or description — not in
the art, where Apple's asset guidance discourages pricing claims. A Russian header too, if the
store listing has a Russian localization. *(2026-10-18: begun and parked for the owner's lag report.
Designed and approved in chat — the same four screens over a lived-in week built through History's
`+`, raw, English only, no listing copy — with rule `85-testing`'s wording typed and unstaged and no
code changed; known issue #142 says where to resume.)* *(2026-10-18, later: **resumed, built,
captured, gated and staged — not committed.** Plan `docs/superpowers/plans/2026-10-18-store-screenshots.md`.
The four iPhone shots are retaken of the redesign over a lived-in week — 65 % today, five of six
earlier days met, a *5 days* chip — in `en_US`, with a 24-hour status-bar clock by the owner's ruling,
since the capture device's own region draws it. The header was already done. Not done: the pitch in
the listing copy — the owner chose screenshots only for this task on 2026-10-17 — and the watch shot,
which waits for 1.3.2.)* *(2026-10-18, evening: committed at 20:33 as `eecb6a7` (the plan), `efa9ed3`
(feat), `4f21510` (docs) and `88d694f` (the rule wording).)* *(2026-10-25: **taken again, for everything
built since — the capture built, gated and staged, not committed; the shots not taken.** Spec
`docs/superpowers/specs/2026-10-25-store-page-design.md`, plan `docs/superpowers/plans/2026-10-25-store-page.md`.
Ten iPhone shots — Home, the Home Screen widgets, History, the Lock Screen, Month, Insights, Patterns, the
recap, the goal step, Settings — and three watch shots: the app synced, a Modular face, an Infograph face.
Eight come from `Tools/CaptureScreenshots.sh`, between 1:45 and 11:45 PM from the 8th of a month; five from
`Tools/CapturePairScreenshots.sh`, with a person placing each surface in DeviceHub. The pitch stays out of
the art; the description gains one sentence the owner pastes, because four shots are Premium's:
*"Month view, Patterns, Insights and the Monthly recap are part of WaterBuddy Premium, an optional
subscription or one-time purchase. Logging water is always free."* Still English only.)*
*(2026-10-25, afternoon: committed at 12:29–12:30 — `ee1d588` (the spec and plan), `c823594` (feat),
`ca81940` (test), `f0913af` (docs), `e554fe5` (the rule wording). **The capture is under way:** the
synced watch shot is taken; the Home Screen shot must be taken again; the Lock Screen, the two faces and
the store capture's eight are not taken.)*
*(2026-10-25, later: **the store capture's eight are taken**, after one fix to the harness's first full
run; the three renumbered shots are removed. **The pitch is written**: `README.md`'s *App Store
Connect* is rewritten for 1.4 — promotional text, keywords, description with the Premium sentence,
What's New, Premium's products, the screenshot order and the review notes — and the version is 1.4,
build 4. Still a person's: the Home Screen and Lock Screen shots and the two watch faces.)*
*(2026-10-26: **done for 1.4, at nine shots.** All retaken that night — the eight at 21:59, the watch
app at 22:39 on a new pair. The four a person places are **out of 1.4's set by the owner's ruling**:
the widgets' first placement logged water, and the session cannot touch a simulator to place them
itself. The listing's screenshot order follows; the header is unchanged. A later store page that wants
them back can automate their placement through XCUITest — SpringBoard for the widgets and the Lock
Screen, the watch's face editor for the faces — the faces the least certain.)*

## 4. Release 1.3 — every surface

**Why second.** The widget and the watch are where the product's *log without opening the app*
arc lives, and they still draw the old look. Apple Health is the integration the competitors read
on 2026-10-06 offer and WaterBuddy does not (that session's record). Siri's question is small, and
sits here beside the other surfaces that answer without opening the app.

| # | Item | Free / Premium | Size |
|---|---|---|---|
| 1.3.1 | **Stage 6, the widget**, plus a **StandBy** layout and a **week widget** | Free | Medium |
| 1.3.2 | **Stage 7, the watch**, plus **rectangular and corner complications** | Free | Medium |
| 1.3.3 | **Apple Health** | Free | Medium |
| 1.3.4 | **Siri: "how much today?"** | Free | Small |

**1.3.1 — The week widget** cannot read SwiftData (rule `40-widget`: the draw path never opens
it), so a week of daily totals must enter the App Group cache as a new key — a change to the stored
shape, cascading to `docs/STATE.md` and the snapshot's read-only tests. *(2026-10-19: **under way, in
three stages.** Spec `docs/superpowers/specs/2026-10-19-the-widget-stage-design.md` and plan
`docs/superpowers/plans/2026-10-19-the-widget-stage.md`, approved with D1–D4, committed in `1899aba`.
**6a**, the pour button on the primary surface, is committed (`5a46609`). **6b**, the small widget
on StandBy's black — the vessel's rim and water, the white disc, and the figure hidden when iOS
asks — is built, gated and staged, not committed. **6c**, the week as `Key.weekTotals` and a medium
*Week* widget that opens History, is next. StandBy itself is for 1.2.7's sweep, known issue #148.)*
*(2026-10-20: 6b committed as `ed77d9f`, its doc sync as `4c796a9`. **6c — `Key.weekTotals`, the *Week*
widget and its link to History — is built, gated and staged, not committed**, the plan's Tasks 3–7.
The owner ruled one test the plan missed, rewritten. The link needs no URL scheme. The week adds a
median 0.42 ms to a widget tap. What only a device shows of it — VoiceOver, a narrow iPhone, a
tinted Home Screen, the morning after, and whether a phone offers the new widget before the updated
app is opened — joins 1.2.7's sweep as known issue #149; the week's two designed edges are #150.)*
*(2026-10-20, later: **1.3.1 is committed whole** — 6c as `fb1af96`, its doc sync as `cdc53da`, the ten
rule files' wording as `06229be`.)*

**1.3.2 — The watch** needs a watchOS 26 or later runtime to render the redesign's watch stage
(decision D6); watchOS 27.0 is installed. The new complication families read the watch's own suite,
as the circular one does. *(2026-10-20: **begun.** Spec
`docs/superpowers/specs/2026-10-20-the-watch-stage-design.md` and plan
`docs/superpowers/plans/2026-10-20-the-watch-stage.md`, approved by the owner: three sub-stages — 7a,
Apple's glass on the watch; 7b, the canvas's screen with a row of three pour buttons; 7c, rectangular
and corner faces beside the circular one, display-only, redacted when watchOS asks. The owner kept D6
as first approved — a watchOS **26** runtime before the stage is measured, so "26 or later" above is
superseded — and that runtime is not yet on this Mac (known issue #77). No code yet; the rule wording
for six files is the plan's first step.)* *(2026-10-20, later: **7a is built, gated and staged** —
Apple's glass on the watch. The runtime never arrived, and the owner withdrew the 26.x half: the stage
is measured and gated on watchOS 27.0 alone, and what 26.x would show is known issue #151. The tint
stays `0.64`; the serving sheet's `.secondary` amounts read 2.83:1 until 7b deletes the sheet.)*
*(2026-10-20, later still: 7a is committed as `90fef5d`. **7b is built, gated and staged** — the
canvas's screen: a vessel that shows the percentage, the millilitre line under it, Cup, the Glass and
Bottle in a row, the sheet gone. On the owner's rulings the 46 mm vessel is 77 pt, not 100 — the
canvas does not fit below the real clock — and the `%` is never under 14 pt bold. Every pair clears its
floor on watchOS 27.0, and each button, pressed in `DeviceHub.app`, pours its own serving. A press
on a device is still owed (known issue #152). 7c, the faces, is next.)*
*(2026-10-21: 7b is committed as `af388da`. **7c is built, gated and staged** — the circle, a
rectangle and a corner, all display-only, each drawing `WristPlan.Face` in the phone's language and
hiding its figures when watchOS redacts. The owner placed all three on simulated watch faces, and
the face turned over at midnight with the app closed. With it **1.3.2 is built whole**; what only a
device shows of the faces — the quiet forms on a locked watch and in Always On, VoiceOver on the
wrist, the corner on a tinted face, the Smart Stack — joins 1.2.7's sweep as known issue #153, beside
#151 and #152.)* *(2026-10-21, later: 7c is committed as `5194121`, its doc sync as `0be24f9` —
**1.3.2 is committed whole.**)*

**1.3.3 — Apple Health.** Each serving written as dietary water, and removed when the serving is
deleted or edited. Whether it also *reads* water other apps logged is the design's first question.
**Needs rule changes** (§8): HealthKit is banned by name; it adds an entitlement beside the App
Group, the only one any target has today; and it needs a usage-description key, where the project
carries none.
*(2026-10-29: **designed — the spec written and staged, for the owner's review; no code.** Spec
`docs/superpowers/specs/2026-10-29-apple-health-design.md`. The owner's rulings: the 1.4 upload first, this
item after it on a branch, `feature/apple-health`; **write only** — the design's first question answered,
nothing read from Health; the whole history written when it is turned on; a switch in Settings alone;
turning it off deletes nothing; approach A, a pure plan and an app-only writer reconciling through one
queue. Open for the owner: D6, whether a sample deleted in the Health app comes back while its serving
stands. Before code: §8's wording, typed for approval — the spec's §3.12 names nine files — then the
spec's Task 0 measurements.)* *(2026-10-29, later: **D6 ruled — "It comes back"; the spec approved; the plan
written and staged**, `docs/superpowers/plans/2026-10-29-apple-health.md`, for the owner's review. The spec's
§6 records what planning refined: the card is the reminders card's twin, eleven rule files rather than nine,
and Task 0's measurements come before the wording, which names what they measure. No code yet.)*
*(2026-10-30: **built — staged on `feature/apple-health`, not committed, not merged**; `main` stays the 1.4
upload. Task 0 measured on the iOS 27.0 simulator (spec §4a): write-only reads back only WaterBuddy's own
samples, one usage key, a higher *and an equal* sync version replace, a lower one is ignored without an
error. The rule wording of eleven files approved as typed. Tasks 3–8 built test first; the whole-branch
review's Critical — turning it on over a new or emptied log deleted an earlier install's and another
iPhone's entries — fixed by deleting only samples whose serving this run saw (spec §7, a ruling for the
owner); 47 new `@Test`. The walk on 27.0, 26.5 and 18.6, the warnings unchanged against `main`. Open before
it ships: the HealthKit capability on the App ID, the policy published with the release, a widget pour and
VoiceOver by hand, and the device sweep's locked-phone and watch checks — `docs/AI_CONTEXT.md`.)*

**1.3.4 — Siri: "how much today?"** A second Siri phrase that answers with today's total and
what is left. **Needs a rule change** (§8): today every Siri reply is one fixed, digit-free line.
Its design must decide whether it answers on a locked phone. *(2026-10-18: **built, gated and staged
— not committed.** Spec `docs/superpowers/specs/2026-10-18-todays-water-design.md`, plan
`docs/superpowers/plans/2026-10-18-todays-water.md`. The owner ruled that a locked iPhone asks for
authentication before it answers (`.requiresAuthentication`), and that the answer carries today's
total and what is left: *1,450 millilitres so far today — 1,050 millilitres to go.* It reads the
widget's snapshot and writes nothing; a *Today's Water* tile follows *Log a Glass*. What only a
device shows — the unlock prompt, with the watch, AirPods and the car, the three lines spoken, and
Russian — joins 1.2.7's sweep as known issue #146.)* *(2026-10-19: committed at 23:40 on 2026-10-18,
`4a7ece7`..`41309e3`.)*

## 5. Release 1.4 — Premium

**Why third.** It comes after the product looks and feels finished everywhere, so the first thing a
paying user buys is the extras, never the basics. Nothing a free user can do today moves behind it.

**Sold as sets** (the owner's, 2026-10-21). Premium launches as sets, not single features, so the
paywall sells more than one thing: **to understand** — 1.4.2, 1.4.6, 1.4.7; **to be coached** —
1.4.3, 1.4.9, 1.4.10, and 1.4.11 once it can be built; **to make it theirs** — 1.4.5, 1.4.8; and
1.4.4, export. Every item is held to *The Premium line* (§1). Nothing here ships before 1.4.1.
*(2026-10-21, evening, the owner's: **set A, to understand, comes first** and gains **1.4.12,
personal AI insights**; it is built in five steps — 1 the monthly plan, the paywall and the Settings
card as designed (1.4.1, amended); 2 1.4.2; 3 1.4.6; 4 1.4.12; 5 1.4.7 — and goes on sale with the
last, so the paywall never lists a feature that is not built. The design canvas:
https://claude.ai/artifact/1dyjwFfRVsLYzcvwQ6poGy, private to the owner.)*

| # | Item | Free / Premium | Size |
|---|---|---|---|
| 1.4.1 | **StoreKit subscriptions and the paywall** — monthly, yearly and lifetime | — | Medium |
| 1.4.2 | **Full history and a month view** | Premium | Medium |
| 1.4.3 | **Custom reminder schedule** | Premium | Medium |
| 1.4.4 | **Export** | Premium | Small |
| 1.4.5 | **Themes and app icons** | Premium | Medium |
| 1.4.6 | **Patterns** | Premium | Medium |
| 1.4.7 | **Monthly recap** | Premium | Small |
| 1.4.8 | **Vessel library** | Premium | Medium |
| 1.4.9 | **Pace line** | Premium | Small |
| 1.4.10 | **Remind only when behind** | Premium | Small |
| 1.4.11 | **Workout-aware goal** | Premium | Medium |
| 1.4.12 | **Personal AI insights** — Apple's on-device model | Premium | Medium |

**1.4.1 — StoreKit.** Purchases are verified on the device by StoreKit itself, so Premium needs no
server and keeps the product's *no account, no server* shape. **Needs a rule change** (§8), the
same one as the rating prompt. The streak stays free (the owner's choice, 2026-10-09).
*(2026-10-21: **begun, ahead of 1.3.3, on the owner's choice — half built, staged, paused.** Spec
`docs/superpowers/specs/2026-10-21-premium-foundation-design.md` and plan
`docs/superpowers/plans/2026-10-21-premium-foundation.md`, both approved: the foundation built now and
hidden until the first set (D1); a free week on the yearly plan (D2); our own paywall in the app's
glass and language (D3); the paid state read from StoreKit and stored nowhere. Its `StoreKit`
amendment — two files, named calls, the paywall's moment — is typed into rule `70-privacy`,
unstaged. Tasks 0–5 are built and staged: the decision, the store, the words, 46 tests. Paused at
Task 6 for the privacy policy's URL (known issue #159); App Store Connect's steps are #155, a device
purchase #156.)*
*(2026-10-21, evening: Task 6 built without the URL, on the owner's word, and gated; the owner then
judged its paywall "very poor" on their iPhone and approved a redesign. **Set A's step 1 amends
1.4.1**: a monthly plan, the grace-period ruling, set A declared and not on sale, the paywall and
the Settings card as designed — spec `docs/superpowers/specs/2026-10-21-premium-paywall-and-monthly-design.md`
and plan `docs/superpowers/plans/2026-10-21-premium-paywall-and-monthly.md`, both approved, no code
of them yet. Task 6's paywall and card are superseded and never ship.)*
*(2026-10-22: step 1 **built through its Task 7, tests first, and staged** — the monthly plan, the
grace ruling on disk, set A declared and not on sale, three plans in the store, 27 strings, the
paywall and the Settings card as designed; 764 unit `@Test`. Waiting on Task 8, the owner's walk, then
the gate and the review. Its rule wording — rules `70-privacy` and `60-design-system`, and two
canary lists — is typed and unstaged for the owner.)*
*(2026-10-22, later: step 1 **built, walked, measured, gated and staged** — the final review's two
fixes, ten findings of the walk fixed and seen fixed, the paywall's colour pairs all at their floors
after the owner's four rulings (one card for the features, cyan glyphs, BEST VALUE inside the yearly
tile, white small marks); 768 unit `@Test`, the UI suite on 27.0 and 26.5, the watch, both widgets,
warnings unchanged. Nobody meets it until step 5 puts set A on sale; the privacy URL (#159) still
gates a Release build.)*

*(2026-10-22, afternoon: step 1 **committed** — its spec and plan `4577d92`, the code `d5cf816`, its
records `fd12b7f`, its rule wording `a6e287b`.)*
*(2026-10-24, late evening: **the privacy policy's address is in code, staged** — known issue #159's
code half, on the owner's choice to unblock the release before set B. The page is the owner's GitHub user
site; Settings links it for every user; `PRIVACY.md` is rewritten from the code and published as
`Tools/PrivacyPolicy.html`; and the four manifests now declare the system boot time `AuroraClock` reads,
which no upload has carried undeclared. Spec `docs/superpowers/specs/2026-10-24-privacy-policy-design.md`.
A Release build now offers set A. Before the next upload, still the owner's: the contact address, the
user-site repository and its push (#159), App Store Connect's products (#155), a device purchase (#156)
and the version number (#187).)*

**1.4.2 — Full history.** History beyond the week shown today: a month calendar of goal days, and
trends. Free users keep today's week. **No serving is ever deleted or hidden from the store because
a user is not paying** — only the longer view is the extra.
*(2026-10-22, afternoon: **set A's step 2 — designed, drawn, specified and planned, no code of it
yet.** The owner's rulings: an older day is seen read-only, so adding and correcting stay the week's
for everyone; the locked month blurs a drawn month, not the user's; an opened day appears under the
month; the model shows one month at a time. Boards on the canvas, row *Set A, step 2*; spec
`docs/superpowers/specs/2026-10-22-month-view-design.md` and plan
`docs/superpowers/plans/2026-10-22-month-view.md`, both approved. Nobody meets it until step 5 puts
set A on sale.)*
*(2026-10-23: **set A's step 2 — built test-first, walked, measured, reviewed, gated and staged; not
committed.** The month view as specified, with the owner's rulings made on the way: the reads' budget
6 ms, a pour reading the shown month once, History letting go of the month when its page is removed,
the locked month as drawn. 815 unit `@Test`, 60 UI `func test`, warnings unchanged. Nobody meets it
until step 5; the Russian and Uzbek wording waits for the owner's sweep.)*

**1.4.3 — Custom reminder schedule.** The user's own hours and interval, and quiet days, in place of
the fixed grid of seven hours (`ReminderPlan.hours`). Any schedule must keep the plan within
iOS's 64 pending requests (`ReminderPlan.maximumPendingRequests`, rule `80-notifications`).
*(2026-12-14: **since 1.6 the hours and the interval are free for everyone, and the quiet days stay Premium** — the
competitor report found the reminder window free in every leading tracker (spec
`docs/superpowers/specs/2026-12-14-after-the-competitor-report-design.md` §5.1, D2; roadmap item 1.6.1).)*

**1.4.4 — Export.** Every serving as a CSV file, through the share sheet. The file stays on the
phone until the user sends it.
*(2026-11-01: **built, walked by no one yet, gated in part and staged on `feature/export`; not committed.** Spec
`docs/superpowers/specs/2026-11-01-export-design.md`, plan `docs/superpowers/plans/2026-11-01-export.md`. The owner's rulings: a
summary sheet before the share sheet, a card of its own in Settings under *Apple Health*, and fixed English headings. Every
serving, three columns, held in memory; sold beside the sets as a third `PremiumSet`, the paywall's eighth row, on sale in
code. A lapse locks it and stores nothing. Its rule wording — `70-privacy`'s *The export file* among eight files — is typed
and unstaged for the owner. iOS 26.5's UI run is partial on the owner's word (#212). The build is on the owner's iPhone; that
check is the next step, and it stands in for the plan's simulator walk.)*
*(2026-11-01, night, read from `git log` by the hundred-and-seventh pass: **committed and pushed** on `feature/export` at 18:54,
`3ec547b` to `9086f06`; not merged. The owner held it and judged it not premium; its sheet is rebuilt as stage 1 of *One finish*,
end of this section.)*

**1.4.5 — Themes and app icons.** Alternative aurora palettes and app icons. Every colour comes
from `Aurora` today (rule `60-design-system`), so a theme is a second set of those colours, and each
theme's contrast is measured to the same floors before it ships.

*(Items 1.4.6 to 1.4.11 were added on 2026-10-21, approved by the owner in that session's chat.)*

**1.4.6 — Patterns.** When in the day the user drinks, weekdays against weekends, and their usual
first and last drink — read from the same rows as 1.4.2's full history, and worked out on the
device.
*(2026-10-23, evening: **set A's step 3 — designed, specified, built test-first, walked, measured and
reviewed, staged; not committed.** The owner's rulings: the patterns describe **the month on screen**,
inline in Month mode under its figures; **finished days only**, so today joins at midnight; **after
seven days of water**, with one line below that; the model **carried on `MonthHistory`**; then "go to
implementation… Do not ask". Spec `docs/superpowers/specs/2026-10-23-patterns-design.md`, no plan
document, no board — the 2026-10-21 concept board is the look. One colour pair is under its floor for
the owner (#171). Nobody meets it until step 5 puts set A on sale.)*

**1.4.7 — Monthly recap.** At the turn of each month, a card: the days the goal was met, the best
streak, the litres drunk, and the change from the month before. It may be shared as an image, which
leaves the phone only on the user's own tap, as 1.4.4's file does. **Needs a rule change** (§8).
The streak never leaves the app today (rule `20-state`), so whether the shared image carries it is
its design's question.
*(2026-10-24: **set A's step 5 — designed, specified, planned, built test-first, walked, measured,
reviewed, gated and staged; not committed — and set A is on sale in code.** The owner's rulings: the
recap appears on a finished month's page and, for its first seven days, on the new month's; **the best
streak stays in the sheet, off the image**; a month needs water on seven days; Save to Photos is left out
if it would need a usage key — measured: iOS withholds *Save Image* from an app without one, so
`ShareLink` shares the card with no exclusion and the app still asks for one permission; the month is read
when the sheet opens, published nowhere. Spec `docs/superpowers/specs/2026-10-24-monthly-recap-design.md`
and plan `docs/superpowers/plans/2026-10-24-monthly-recap.md`. Its rule wording — `70-privacy`'s *The
recap's image, on the user's own tap* among nine files — is typed and unstaged for the owner. A Release
build offers set A once the privacy URL replaces the token (#159); App Store Connect's products and a
device purchase (#155, #156) stay the owner's.)*
*(2026-10-25: **set A finished — five of its known issues closed, staged; not committed.** On the owner's
choice "Finish set A": one close button for the paywall and the recap, its ✕ the same at every text size
(#183); the recap's tiles take History's own glass, derived into a flat fill (#182); the patterns' heading
line spoken, not drawn (#171); headings on the aurora held to the large-text floor of 3 (#177); and the
watch's totals no longer trap on a corrupt store (#154). Spec
`docs/superpowers/specs/2026-10-24-finish-set-a-design.md`.)*

**1.4.8 — Vessel library.** More than three vessels, each with its own name and glyph; Home's row of
three is picked from them. Every one-tap door still logs the Glass, slot `DataManager.usualSlot`.
On a lapse, the three on Home stay as they are and still log; only picking from the library is the
extra. Today `Key.servings` holds exactly three amounts and the names and glyphs are fixed in
`vesselSlots`, which the watch draws too. **Needs rule changes** (§8).

*(2026-11-22 into the 23rd: **set C — 1.4.5 and 1.4.8 — designed, specified and planned; no code.**
The owner's rulings: **a theme reaches the app, the Home Screen and week widgets, and the watch
app**, not the Lock Screen widget, the control or the watch faces; **four themes beside Aurora —
Lagoon, Dusk, Midnight and Bloom**; **any vessel may stand in Home's middle slot**, and every
one-tap door logs it; **the app icon is its own choice**, one per theme. D5–D22 as recommended.
Spec `docs/superpowers/specs/2026-11-22-set-c-design.md` and its rule wording approved ("Approve
both"), then the plan, `docs/superpowers/plans/2026-11-22-set-c.md` ("Approve plan"): five steps,
set C on sale with the last. All three were written in their own worktree and came into `main` on
2026-11-23 for the owner's `/commit`; the build has not started.)*
*(2026-11-23 to the 25th: **set C — 1.4.5 and 1.4.8 — built test-first, measured, walked, reviewed and gated on
`feature/set-c`; on sale in code with its last step.** Step 1, the library, `2cf4f8f`; step 2, the five themes in code,
`010b114`; step 3, the measurement — every theme keeps Aurora's glass values, and each its own derived fills — `9f3ce07`;
`main` merged in at `28ee3eb`; step 4, the five icons, `5d2f22c`; step 5, on sale and the privacy policy, staged for the
owner's `/commit`, then a fast-forward into `main` by the store session. Not merged, not pushed. Left for the owner's hand:
the widgets, the control, the reminder's button and the watch walked in each theme, which need Premium on a phone's own
stores, and each alternate icon's forms from a TestFlight install (`docs/AI_CONTEXT.md` #236, #237).)*
*(2026-11-25, evening: step 5 committed as `cd5e930` and its records as `7adf2f1`; `main` fast-forwarded to `7adf2f1` by the
store session at 19:16, on the owner's word, and the build session archived. Not pushed when this was written.)*
*(2026-11-25, night: `main` pushed as `eca5615`. **Set C's release, 1.4.2 (8), prepared on `release/1.4.2` and staged** — spec
`docs/superpowers/specs/2026-11-25-release-set-c-design.md`, approved with R1–R5 as recommended: the version, a themes shot in slot
9, the words in four languages with the Spanish (Mexico) page, the policy's wording. Gated by 01:04 on the 26th and archived on
the owner's "Yes, fetch profiles", then uploaded to App Store Connect on their "Upload it" (01:08). Waiting: the owner's
`/commit`, TestFlight (#237) and the device walk (#236), and the submission, each on the owner's word.)*
*(2026-11-26, 01:50: committed as `80fc1bd`–`7b97a91` on the owner's `/commit`; `main` fast-forwarded to `7b97a91` and pushed on
their "Move main"; the privacy policy of 25 November live on their site on "Publish it". Waiting: TestFlight (#237), the device
walk (#236) and the submission, each on the owner's word.)*
*(2026-11-26, 10:39: **1.4.2 (8) submitted for review** on the owner's "Do them and submit", with the Spanish (Mexico) page — *Waiting
for Review*, set to be released by hand, because TestFlight (#237) and the device walk (#236) are still owed before it goes on sale.)*
*(2026-11-26: *In Review* at 21:38, approved at 21:47, and **released by the owner at 22:26**, read in App Store Connect on 2026-11-27.)*

**1.4.9 — Pace line.** Where the user should be by now across the reminder hours
(`ReminderPlan.hours`, or 1.4.3's own), against where they are — *On track*, or how far behind.
Worked out when shown and stored nowhere, as `remaining` is (rule `20-state`).

**1.4.10 — Remind only when behind.** A slot today is dropped when what the user has already drunk
covers what 1.4.9's pace asks for by that slot's hour — a third reason beside the goal and a drink
within the hour. The plan still only drops slots and never moves one, so it stays pure (rule
`80-notifications`). **Needs a rule change** (§8).
*(2026-10-30 into the 31st: **set B — 1.4.3, 1.4.9 and 1.4.10 — designed, specified, planned, built
test-first, walked, gated and reviewed on `feature/coaching` (from `feature/apple-health`), staged; not
committed — and set B is on sale in code.** The owner's rulings: three items now, **1.4.11 waits for its
own design** (it needs Health to read workouts); **what the user set keeps working on a lapse** — no
Premium bit is stored, editing and the pace line lock; **a share per reminder** for the pace; **locked rows
in Settings** for a free user. Spec `docs/superpowers/specs/2026-10-30-coaching-design.md`, plan
`docs/superpowers/plans/2026-10-30-coaching.md`. Its rule wording — ten files and `CLAUDE.md` — is typed
and unstaged for the owner's `/commit`.)*

*(2026-10-31, read from `git log` by the hundred-and-fourth pass: **set B committed and pushed** on
`feature/coaching` at 01:46–01:47, `55b841e` to `3ca73e5`; not merged. Its review's eight deferred minors,
known issues #199–#206, were finished the same morning — staged, not committed — under
`docs/superpowers/specs/2026-10-31-finish-set-b-design.md`; 1.4.11 still waits.)*

*(2026-11-01, read from `git log` by the hundred-and-fifth pass: **finishing set B committed and pushed** on
`feature/coaching` at 03:56–03:57, `e7b7bcc` to `e9a920c`; not merged. #199–#206 are closed. #207, #208 and
#209 stay open, and 1.4.11 still waits.)*

**1.4.11 — Workout-aware goal.** A workout recorded in Apple Health raises that day's goal; no
location and no weather (§9). Only if 1.3.3 also *reads* from Health — otherwise it waits. Whether
the widget and the watch draw the raised goal is its design's question. **Needs rule changes** (§8).

**1.4.12 — Personal AI insights.** *(Added 2026-10-21, evening, on the owner's choice, into set A.)*
A short insight each week — what changed, what is working, one concrete suggestion — written by
Apple's **on-device** model (`FoundationModels`, iOS 26 and later, on an iPhone with Apple
Intelligence on, in a language the model speaks), from the user's own summarised figures — never the
raw servings — and never as medical advice. Everywhere else the app writes the same kinds of insight
from fixed sentences in all three languages, and each says how it was made. Nothing leaves the
phone: Apple's Private Cloud Compute and a cloud model were set aside by the owner ("a"). The name
*Apple Intelligence* in the app's copy is checked against Apple's guidelines for it before set A goes
on sale. **Needs a rule change** (§8).
*(2026-10-24, early morning: **set A's step 4 — designed, specified, built test-first, walked, measured,
reviewed, gated and staged; not committed.** The owner's rulings: **the app decides and the model only
words it** — Apple's model speaks English alone of the three languages (measured), so Russian and Uzbek
always read the app's own sentences; Insights is **History's third mode**; **the last finished week**
against the week before; the model's words **kept in memory, with fixed wording**; the copy names
**Apple's on-device model, never *Apple Intelligence*** — the paywall's row is now *Personal insights*
(#164's naming half); then "all ok go implementation". Spec
`docs/superpowers/specs/2026-10-23-insights-design.md`, no plan document. Its rule wording — `70-privacy`'s
*FoundationModels, for the insights* among ten files — is typed and unstaged for the owner. The model has
not yet been seen writing: this Mac's was not ready (#178). Nobody meets it until step 5 puts set A on
sale.)*

**One finish — the premium look, across the app.** *(Added 2026-11-01, on the owner's words after holding export: "make the premium
look for whole app".)* Every screen of the iPhone app gets one set of moves: data that draws itself, figures that roll, sheets that
land, a lap of light on Premium's rim, a touch that always answers, and a moment for buying. The motion reaches free screens; the
rim stays Premium's; widgets and the watch are out. Six stages, each on the owner's iPhone before the next. Spec
`docs/superpowers/specs/2026-11-01-premium-look-design.md`, plan `docs/superpowers/plans/2026-11-01-premium-look.md`.
*(2026-11-01, night: **stages 0 and 1 built and staged on `feature/premium-look`, not committed**; the owner's check of stage 1 is
next. Stages 2–5 — the paywall, the recap, History, the rest — not begun.)*
*(2026-11-02: **stage 2, the paywall and the purchase moment, built and staged, not committed.** The owner had me walk stage 1 and
said "go". Stages 3–5 not begun. Not done: a real purchase through StoreKit, the haptics, and the full gate.)*
*(2026-11-03: **stages 0–2 committed and pushed** on `feature/premium-look`, `1acfbd4` to `a40dfef`, not merged; **stages 3 and 4,
the recap and History, built and staged, not committed.** Stage 3 is installed on the owner's iPhone and not walked there; stage 4 is
built for it and not installed, the phone out of reach. Stage 5, the rest, not begun. Not done: the walks on the iPhone, the
haptics, and the full gate.)*
*(2026-11-03, night: **stages 3 and 4 committed and pushed**, `77573e0` to `9bdfb54`, not merged. Stage 5 waits for the owner's word.)*
*(2026-11-03, morning: **stage 5, the rest, built and staged, not committed, with the final review's two fixes** — Settings' Premium
lap in both forms, the schedule sheet's landing, Home's water rising as the app opens, and a rolling figure that never cuts its start.
Every task of the plan is done; the full gate ran on 27.0 and the UI suite whole on 26.5. Stages 4 and 5 are on the owner's iPhone;
D9, the water, is theirs to keep or strike.)*
*(2026-11-04, read from `git log` by the hundred-and-thirteenth pass: **stage 5 and the final review's two fixes committed and pushed**,
`cde7828` and `6924bf1`, with the sync `27aa510`, at 00:41; not merged. *One finish* is complete.)*

**Release 1.4, made ready to ship.** *(Added 2026-11-04, on the owner's choice *Prepare 1.4 to ship*.)* 1.4 carries everything on
`feature/premium-look` — 1.3.3, set A, set B, 1.4.4 and *One finish* — and the store page is brought up to it: the text, the support
page, ten fresh iPhone shots with the schedule and export sheets added, and build 5; then `main` fast-forwards to it on the owner's
word. Spec `docs/superpowers/specs/2026-11-04-release-1-4-design.md`, plan `docs/superpowers/plans/2026-11-04-release-1-4.md`.
*(2026-11-04, evening: **phase 1 staged on `release/1.4`, not committed** — the text, `README.md`, the support page, the harness's two
new shots and build 5, gated on 27.0 and 26.5. Phase 2, the capture, waits for 8 November: the store method refuses a run before the
8th. Upload stays the owner's: the live pages, App Store Connect's products, a real purchase and the HealthKit capability.)*
*(2026-11-05, read from `git log` by the hundred-and-fifteenth pass: **phase 1 committed and pushed**, five commits at 22:14 on
2026-11-04, `bd1d7eb` to `ea67781`. Before the capture, *One finish*'s four minors are polished on the same branch, on the owner's
choice *Polish 1.4 before Sunday* — #221–#224, spec `docs/superpowers/specs/2026-11-04-polish-1-4-design.md`, plan
`docs/superpowers/plans/2026-11-04-polish-1-4.md` — staged, not committed, its gate part-run.)*
*(2026-11-05, read from `git log` by the hundred-and-sixteenth pass: **the polish committed and pushed**, `a17b526` to `7d449f9`, at
03:54–03:55. Later the same day, on the owner's choice *Fix #140's welcome test*: the calculator's lost first tap traced to the card
still growing under it, and the welcome's tests now wait for *Use* to be drawn before tapping — test-only, staged, not committed,
the full gate run on 27.0 and the UI suite on 26.5. Phase 2 still waits for Sunday.)*
*(2026-11-06: **the fix committed and pushed** on the owner's `/commit`, `7f7a6ca` and `a8f4168`, at 03:21, after its gate on 18.6.
No code is left for 1.4. Phase 2 waits for Sunday 8 November from 1:45 PM; the upload waits as well on the owner's steps of the
release spec's §8, of which the privacy and support pages still answer 404.)*
*(2026-11-13, read from `git log` and the records by the hundred-and-eighteenth pass: the privacy and support pages went live on
2026-11-06; the ten shots were taken and framed that night, and the final gate run on 2026-11-07. The owner's `/commit` made
`41af5d9` to `745823d`, and `main` moved to it. The first Release archive failed on two DEBUG-only previews (#227), fixed in
`3de68a2`, with the records in `b77bcb7`, where `main` and `release/1.4` now stand. 1.4 (5) was uploaded and refused by App Store
Connect for a missing `NSHealthShareUsageDescription`. **The second Health key and build 6 are staged, gated and archived, not
committed**; the upload of 1.4 (6) follows the owner's `/commit`.)*
*(2026-11-13, evening, the hundred-and-twentieth pass: **1.4 is submitted.** The fix committed as `c74bb3d`–`40743f2`, `main` moved to
`40743f2`, 1.4 (6) archived, uploaded and through processing; the version page, screenshots (with a new 6.3″ set for the iPhone well
Connect now requires) and Premium's review screenshot filled in App Store Connect; iOS 1.4 (6), the group *WaterBuddy Premium* and its
three products submitted together, *Waiting for Review*. Open: #156, a purchase on a device, and #162, the yearly saving under a
decimal-comma region.)*

## 6. Release 1.5 — more to log, more people

| # | Item | Free / Premium | Size |
|---|---|---|---|
| 1.5.1 | **Other drinks** — tea, coffee, juice, milk | Free | Large |
| 1.5.2 | **Live Activity** | Free | Medium |
| 1.5.3 | **New languages** | Free | Medium per language |
| 1.5.4 | **Caffeine** | Premium | Medium |

**1.5.1 — Other drinks.** A drink type stored on every serving: a change to `WaterLog`, the source
of truth, and so a SwiftData migration, with consequences for the widget, the watch's wire format,
Siri, Control Center and Apple Health. Questions for its design: whether every drink counts in full
toward the goal; whether the one-tap doors (widget, Siri, Control Center, the watch, and since
2026-10-15 the reminder's *Log a Glass*) keep logging water only. *(2026-10-21: and whether a drink
counts toward the goal at its own share of water — decided here, for every user, never as a Premium
extra: a total that changed when a subscription lapsed would break *The Premium line*, §1.)*
*(2026-11-27: built on `feature/other-drinks`, gated and walked; not committed, not released. Decided in
`docs/superpowers/specs/2026-11-27-other-drinks-design.md`, approved as written: water, tea, coffee,
juice and milk, every one counting in full, for every user; the one-tap doors keep logging water; Apple
Health gets every drink as Water; the export names the drink. It ships as 1.5 (10), after 1.4.3.)*
*(2026-11-28, noted with caffeine's records: committed on `feature/other-drinks` as `47f2dc3`–`de99d6c` and pushed,
on the owner's `/commit` of 2026-11-27.)*

**1.5.2 — Live Activity.** Today's progress on the Lock Screen and in the Dynamic Island. **With no
server, it can only be updated when the app or one of its intents runs** — a pour from the app, a
widget tap, a watch pour arriving — never pushed. **Needs a rule change** (§8): rule `70-privacy`
forbids a Live Activity today, because the total it would show counts pours the watch sent.
*(2026-11-27: built on `feature/live-activity`, gated and walked on the simulator; not committed, not
released. Decided in `docs/superpowers/specs/2026-11-27-live-activity-design.md`, approved as written: a
Settings switch, off until the user turns it on, for everyone, on iOS 18 and later; the Lock Screen
widget's three figures and a button that logs the Glass; an empty day past the day's end; a small layout
for Apple Watch; rule `70-privacy` amended in the same change. The widget tap named above is the one
case it does not follow at once: the tap runs in the widget extension, which cannot reach the app's
activity, so the activity shows it the next time the app runs (`docs/AI_CONTEXT.md` #246). It ships as
1.5 (10), with Other drinks.)* *(2026-11-28: committed on `feature/live-activity` as `005d4ca`–`d0fb112` and
pushed, on the owner's `/commit`.)*

**1.5.3 — New languages.** More App Store storefronts reached in their own language. Each one means
all four string catalogues, the store listing, the header's phrase, and `knownRegions`
(rule `15-project`). Added here, after the copy has settled, so no feature is translated twice.
Which languages is a decision for that time.
*(2026-11-26: the first, **Latin American Spanish** (`es-419`), built on `feature/spanish` on the owner's "Need to add the
spanish to the app itself language and the Language selector should be different look" and "Go" — and with it Settings'
language selector, one row opening a sheet from the bottom (spec `2026-11-26-spanish-and-language-selector-design.md`). Staged,
not committed; it ships in 1.4.3 (9), after 1.4.2 is released (R4), with the store's text in four listings.)*
*(2026-11-26, night: committed in six commits and pushed on `feature/spanish`. 2026-11-27, on the owner's "go next": **1.4.3 (9)**
prepared — the version, the store's text in four listings, the gate on 27.0 and 18.6, the Release archive — and staged. Waiting,
each on the owner's word: the upload, `/commit` and the push, `main`, the policy's publication and the submission.)*
*(2026-11-27, 02:40, on the owner's "do all of it except sending it to review": build 9 uploaded, the policy published, version
1.4.3's page filled in four languages and read back; committed with these records, the push and `main`'s fast-forward following
on the same word. **Not submitted**: TestFlight is the end point, for the owner's checks of Spanish on the Lock Screen, the watch
and Siri.)*

**1.5.4 — Caffeine.** Milligrams of caffeine counted from coffee and tea servings, a daily limit,
and a reminder at a cut-off hour the user chooses. After 1.5.1, which stores the drink on each
serving; how much caffeine a serving carries is its design's first question. The cut-off is a
second kind of reminder beside the hydration grid — its own identifiers, inside the 64-request cap,
and no digit in its copy. **Needs rule changes** (§8). *(Added on 2026-10-21, approved by the
owner in that session's chat.)*
*(2026-11-28: taken next on the owner's "go next" and their choice of *Caffeine* over a fifth language —
1.5.3's next one waits until Spanish has had time on the store — and built on `feature/caffeine`; not
committed, not released. Decided in `docs/superpowers/specs/2026-11-28-caffeine-design.md`, approved as
written: a serving's caffeine worked out from its drink, coffee 40 and tea 20 mg per 100 ml unless the
user sets their own, never stored; a 400 mg limit the user may change, drawn and never notified; Home's
and History's line, and a coffee's or tea's milligrams on its row; the cut-off one reminder a day at a
whole hour from 10:00 to 20:00, riding on *Smart reminders*, with *Log a Glass*; Premium's fifth set;
nothing about caffeine outside the app's screens. It ships as 1.5 (10), with Other drinks and the Live
Activity.)*

*(2026-11-29: **release 1.5 (10) submitted** at 14:02, *Waiting for Review*, to be released by hand. It carries
1.5.1, 1.5.2 and 1.5.4, and 1.4.3's Latin American Spanish, 1.5.3's first language: 1.4.3 (9) was never submitted, and
on the owner's "marry them and after it send for review" it was folded in. Spec
`docs/superpowers/specs/2026-11-29-release-1-5-design.md`.)*
*(2026-12-14, read from the US lookup: **1.5 has been live since 2026-11-30 at 07:44 UTC**, with no ratings yet.)*

## 6b. Releases 1.6 and 1.7 — after the competitor report

*(2026-12-14: approved by the owner as written — "Go as written" — from
`docs/superpowers/specs/2026-12-14-after-the-competitor-report-design.md`, which follows the competitor report
`AppStore/research/2026-12-14/report.md`. The spec's items 1–8 are numbered here by release. Phase 0 is the owner's:
App Store Connect's analytics, the Promotional Text, the device checks #156, #245 and #247, and `main`
fast-forwarded to `release/1.5`. Built on `release/1.6`, cut from `release/1.5`.)*

| # | Item | Free / Premium | Size |
|---|---|---|---|
| 1.6.1 | **Reminder hours and interval, free** — quiet days stay Premium | Free | Small |
| 1.6.2 | **The paywall leads with what people pay for** | Premium | Small |
| 1.6.3 | **The rating request after any door's goal, and a *Rate WaterBuddy* link** | Free | Small |
| 1.6.4 | **One-tap pours run in the app** — ships only on the owner's device check | Free | Medium |
| 1.6.5 | **Hot weather in the goal calculator** | Free | Small |
| 1.6.6 | **The listing, What's New and screenshots** | — | Small |
| 1.7.1 | **Fluid ounces**, with a spec of its own | Free | Large |
| 1.7.2 | **An *Other* drink**, with a spec of its own | Free | Small to medium |

No new Premium set in either release, and prices unchanged (the spec's D10, D11).

*(2026-12-14, evening: 1.6.1 to 1.6.6 built test-first, gated and walked on `release/1.6` — staged, not committed, nothing
uploaded; the version 1.6 (11). 1.6.4 ships only once the owner's TestFlight install has shown it (known issue #248); its
control was shown on the simulator, the app's process taking the press and the Live Activity following at once. The spec's
§11 records how it was built.)*

*(2026-12-14, late: committed as `9ad59b3`–`65e8c5b` and pushed, not uploaded. The owner's ruling — "we will do 1.7 futures
also together, and we will publish all new features at once" — takes the spec's D1 alternative: 1.7.1 and 1.7.2 are built on
`release/1.7`, cut from `release/1.6`, and 1.6 and 1.7 ship as one version.)*

*(2026-12-15: 1.7.1 and 1.7.2 built test-first, gated and walked on `release/1.7` from their spec,
`docs/superpowers/specs/2026-12-15-release-1-7-design.md`, approved with its rule wording on the owner's "Ok" — staged, not
committed, nothing uploaded; the version 1.7 (12), carrying 1.6. An independent review before staging found four faults, fixed
test-first. Left as known issues: the ounce menus' ends (#249), the widgets' gallery in millilitres (#250), and fluid ounces
walked only on a metric simulator, without the Watch (#251). The spec's §6 records how it was built.)*

*(2026-12-15, later: committed as `f9b5d9b`–`a284e44` on the owner's "Commit and push, then go next", and pushed. Then,
before the upload the owner's word waits for: 1.7's App Store release checklist, passing — 1.5 live in four stores with no
rating, so a 1.7 version page can start; #249 ruled *leave it*; #250 fixed — the widgets' and the faces' gallery draws in
the region's unit — staged, not committed; and the walk's simulator parts of #251. A US region, the Lock Screen widget,
VoiceOver, Siri, the Watch and iOS 18.6 and 26.5 stay the owner's device checks, from TestFlight.)*

## 7. Release 2.0 — your data everywhere

| # | Item | Free / Premium | Size |
|---|---|---|---|
| 2.0.1 | **iCloud backup and sync** | open | Large |

**Why last.** It is the largest change in this file: history survives a new phone and stays in step
across devices, but it reaches the store's whole design.
- CloudKit is banned by name, and it adds entitlements (rule `70-privacy`, rule `15-project`).
- SwiftData syncs through CloudKit only when every model property is optional or has a default
  value. `WaterLog`'s three properties — `id`, `amount`, `timestamp` — have none today; it already
  carries no unique constraint, which CloudKit also forbids.
- Rows arriving from iCloud are a second way in to the source of truth, beside `DataManager`'s own
  writes, so *today's total is derived* and *a failed read is never written back* must hold for
  them too (rule `20-state`), and the watch's apply ledger must still stop a deleted serving coming
  back.
- Whether it is free or Premium is open.

## 8. The rule changes this file needs

Each is written as an amendment for the owner to approve, before its item's code.

| Rule | What changes | For |
|---|---|---|
| `70-privacy` | `StoreKit` may be imported | 1.2.5, 1.4.1 |
| `70-privacy`, `15-project` | `HealthKit`, its entitlement, and its usage description | 1.3.3 |
| `70-privacy` | Siri's reply to the question may carry figures | 1.3.4 |
| `70-privacy` | A Live Activity may show today's figures | 1.5.2 |
| `70-privacy`, `15-project`, `20-state`, `25-shared-storage` | `CloudKit`, its entitlements, and a second way in to the store | 2.0.1 |
| `80-notifications` | A reminder carries an action | 1.2.4 |
| `60-design-system` | The glass, per stage 3c's chosen approach | 1.2.1 |
| `60-design-system` | A second set of `Aurora` colours | 1.4.5 |
| `70-privacy` | What leaves the app on the user's own tap — the export file, the recap's image | 1.4.4, 1.4.7 |
| `20-state`, `25-shared-storage`, `10-architecture`, `50-views` | A library of vessels beside `Key.servings`' three, named by the user | 1.4.8 |
| `80-notifications` | A slot dropped when the user is ahead of pace | 1.4.10 |
| `70-privacy`, `15-project` | Reading workouts from `HealthKit`, beyond 1.3.3's row | 1.4.11 |
| `70-privacy`, `95-dependencies` | `FoundationModels` — Apple's on-device model — may be imported, by the insights' file alone | 1.4.12 |
| `80-notifications`, `70-privacy` | A second kind of reminder, the caffeine cut-off, with no digit | 1.5.4 |
| `50-views`, `65-accessibility`, `85-testing`, `CLAUDE.md` | The schedule's hours and interval free; its quiet days stay Premium | 1.6.1 |
| `70-privacy`, `65-accessibility` | The rating request on Home after a goal any door reached; a *Rate WaterBuddy* link | 1.6.3 |
| `40-widget`, `10-architecture`, `15-project`, `43-concurrency`, `80-notifications`, `85-testing`, `70-privacy`, `CLAUDE.md` | The one-tap buttons run `OneTapPourIntent` in the app's process | 1.6.4 |
| `70-privacy` | The calculator's hot weather, kept nowhere | 1.6.5 |
| `00-workspace`, `10-architecture`, `15-project`, `20-state`, `25-shared-storage`, `40-widget`, `43-concurrency`, `50-views`, `60-design-system`, `65-accessibility`, `70-privacy`, `85-testing`, `CLAUDE.md` | Fluid ounces: a stored display unit, one converter, whole ounces poured | 1.7.1 |
| `20-state`, `15-project`, `50-views`, `65-accessibility`, `70-privacy`, `CLAUDE.md` | A sixth drink, *Other*, offered in the serving sheet | 1.7.2 |

*(2026-10-14: 1.2.1's was approved on 2026-10-13 and committed as `c9d1f6b`. 1.2.2 needed three
this table did not list — rule `50-views` (all three tabs refresh; a mirrored `@State` takes a
re-read value while no drag is in flight), `60-design-system` (stage 3b's haptics wording, and
`steps` among the counters) and `65-accessibility` (50 pt for a language row). They were typed into
the rule files unstaged, and the owner approved them the same day; they are staged as typed. The
stage's code was built and staged first, under the 2026-10-09 ruling to build the stages straight
through and the owner's S1 and S2 — the reverse of the order this section asks for.)*
*(2026-10-14, evening: 1.2.3 needed six this table did not list, typed into the rule files
unstaged for the owner — most of it written in its spec §11, and the rest after the stage's final
review: `70-privacy` (asking for reminders from the welcome's *Turn on reminders* as well as
Settings' switch — wording the owner approved in the redesign's spec on 2026-10-09 as D1 — and the
calculator keeping no weight), `80-notifications` (the same, and the re-read on every return to the
foreground), `85-testing` (the welcome's DEBUG fresh start; after the review, the two new canary
suites and `tapWhenReady(_:)`), `50-views` (the menu on `WelcomeView`; after the review, the one
`withTransaction` scroll), `43-concurrency` (the screen's new name; `WelcomeView.goalRange` /
`goalStep` carry `nonisolated`; after the review, the two new canaries) and `10-architecture` (the
screen's new name). As with 1.2.2, the code came first. Not typed, and the owner's to word: rule
`60-design-system`'s list of haptic counters does not name the welcome's (`goalSteps`, `finishes`,
`uses`, `picks`), and the welcome's step tick is triggered by the step itself, a view's own state,
as #111 records.)*
*(2026-10-15: 1.2.4 needed three besides `80-notifications`, typed into the rule files unstaged for
the owner as its spec §5 words them: `70-privacy` (the button says nothing and runs without
unlocking), `43-concurrency` (`ReminderResponder` is main-actor) and `85-testing` (press a reminder's
*Log a Glass* with the app not running). After the final review, `80-notifications` and
`43-concurrency` were reworded — the scheduler is called on both sides of the main actor, the
responder does not rest on the centre's thread, and *Identifiers* names request identifiers.)*
*(2026-10-15, later: 1.2.5's `StoreKit` row was approved for the review request only — one file,
`HomeView.swift`, one call (decision D3) — so 1.4.1 writes its own amendment. It also needed four
the table did not list, worded in its spec §5 and typed into the rule files unstaged: `20-state`
(the claim joins the mutation surface), `25-shared-storage` (its key's absence means never asked),
`10-architecture` (ten keys) and `85-testing` (the DEBUG opt-in). This time the wording came before
the code.)*
*(2026-10-16: 1.2.2's wording was committed as `1438122`, 1.2.3's as `6010e25`, 1.2.4's as
`450d76f`, and 1.2.5's as `52ee815`. 1.2.6 needs three
this table does not list, worded in its spec §5 and not yet typed: `50-views` (every sentence with an
argument through one of two helpers, with the locale; figures grouped, spoken ones too),
`65-accessibility` (the streak chip's value and the strip heading's) and `70-privacy` (plural forms
in every catalogue that holds a counted key).)* *(2026-10-17: typed into the three rule files and
approved by the owner as typed, before any code; staged with 1.2.6's records, for the owner's
`/commit`.)*
*(2026-10-18: 1.3.4's `70-privacy` row — Siri's answer to *Today's Water* may say the user's own
figures, only to someone the system has authenticated, never the streak — and four the table did not
list: `15-project` (the intent is app-only), `20-state` (the streak never reaches Siri; the snapshot
carries `remaining` and `hasReachedGoal`), `43-concurrency` and `85-testing` (the new suite that is
not `@MainActor`). Worded in its spec §5, typed into the rule files unstaged and approved by the owner
before any code, as 1.2.5's were. Known issue #147 asks the owner to reword the last two.)*
*(2026-10-19: 1.3.4's wording was committed as `41309e3`. 1.3.1 needed ten this table does not list,
worded in its spec §5 — the week's key in `10-architecture`, `20-state`, `25-shared-storage` and
`30-rollover`, and its snapshot in `40-widget`; the pour button, the StandBy layout, the week widget
and its link across `40-widget`, `50-views`, `60-design-system`, `65-accessibility` and
`70-privacy`; StandBy and the week in `85-testing`'s device list. Approved by the owner before any
code and staged; not yet committed — 6a was committed ahead of its wording.)*
*(2026-10-21: the last five rows were added with items 1.4.6 to 1.4.11 and 1.5.4. The first also
covers 1.4.4, which had no row here before: an export file is the user's data leaving the app. Each
row is still worded and approved when its item's turn comes, before its code.)*

## 9. Not planned

- **Charging to log**, in any form, and weekly subscription plans.
- **Anything that needs a server or an account.** StoreKit and iCloud are the two Apple services
  this file brings in, and both work without either.
- **Location and weather.** A goal that follows the weather needs the network and location, both
  outside the product's privacy shape.
