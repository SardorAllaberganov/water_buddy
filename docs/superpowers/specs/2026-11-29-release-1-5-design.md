# Release 1.5 (10) — other drinks, the Live Activity and caffeine — design

*2026-11-29. On the owner's "Prepare release 1.5 (10) (Recommended)" at `/start_task`, and their two answers: the Live
Activity in shot 3, and keyword research that changes a word only where the numbers say so. Then, on reading this spec, "so
can we merge before 1.4.3 version raise 1.5 and then release it?" and "OK in that case marry them and after it send for
review": **1.4.3, never submitted, is folded into 1.5**, and once the work is done 1.5 goes to App Review (§11). Every choice
the owner has not made is a numbered decision in §12, with the recommended option taken.*

## 1. Why, and what done looks like

Three features are built, gated, walked and pushed: Other drinks (`47f2dc3`–`de99d6c`), the Live Activity
(`005d4ca`–`d0fb112`) and Caffeine (`c4e3837`–`eb2c8bc`), stacked in that order on `feature/caffeine`, which holds `main`
(1.4.3, `4b5c8f3`). Each one's spec shipped it as **1.5 (10), after 1.4.3 is released** (other drinks R7, the Live
Activity R7, caffeine R7). 1.4.3 (9) was uploaded and its version page filled on 2026-11-27, but never submitted: it waited
on the owner's TestFlight checks of Spanish. **On the owner's word the two are married** (D1): 1.4.3's version page, still
*Prepare for Submission*, is renamed 1.5 in App Store Connect and given build 10, which carries Spanish too; the three R7s
carry a dated note. Live is 1.4.2 (`lookup`, 2026-11-29), so 1.5's What's New and review notes speak to people on 1.4.2,
and the upgrade that matters is 1.4.2's — whose `WaterLog.swift` is byte-identical to 1.4.3's, so the frozen version 1 the
migration starts from is 1.4.2's model too (`git diff release/1.4.2 main -- WaterBuddy/WaterLog.swift`: empty).

Done, on `release/1.5`:
- **The version** 1.5 (10) on every site (§3);
- **the capture's sample** with a morning coffee and an afternoon tea, test first (§4) — the release's one source change,
  DEBUG-only;
- **the listing** in four languages — What's New, the description, the review notes and, where the research says so, the
  keywords — counted clean by `Tools/VerifyListing.sh` (§5), with the research in `AppStore/research/2026-11-29/`;
- **the ten screenshots** retaken where a screen changed, the Live Activity in shot 3, framed and scaled for both wells,
  each read by eye (§6);
- **the support page** with four new answers (§7); the privacy policy already written (§8);
- `AppStore/README.md` as 1.5's checklist, `README.md`'s en-US copy, and the records;
- **the gate** on iOS 27.0 and the UI suite on 18.6, an **upgrade in Release** over 1.4.2 on a simulator, and **the
  Release archive**, read (§13);
- then, on the owner's word: the policy and the support page published, build 10 uploaded, the version page renamed and
  filled, and **1.5 submitted for review**, released by hand (§11). The work stays staged for the owner's `/commit`.

## 2. The order of the work

The capture runs only from 1:45 PM (`CaptureScreenshots.sh`), so the work is two phases, as 1.4's was.

**Phase 1, now:** the branch; the version; the sample, RED then GREEN; the research filed; the four listings and the review
notes; the support page; the READMEs; the gate; the upgrade walk; the archive. Nothing in phase 2 changes a target's file,
so the archive made here is the one that goes up.

**Phase 2, from 1:45 PM:** the app's captures; the capture pair and the Lock Screen with the Live Activity; the cut-outs
measured again; the framing, the 6.3″ set and `VerifyScreenshots.sh`; each shot read by eye; the records.

**Phase 3, on the owner's word:** §11's steps, in its order, to *Submit for Review*.

## 3. The version

`MARKETING_VERSION` 1.4.3 → **1.5** and `CURRENT_PROJECT_VERSION` 9 → **10**, on all fourteen sites each in
`project.pbxproj` (counted on 2026-11-29: fourteen and fourteen). Made with `Edit`, one `replace_all` each — 1.4.3's
`sed -i` was refused by the deny list (`HISTORY.md`, 2026-11-27).

## 4. The sample — the one source change

Other drinks' spec §8: *the capture's sample week gains a morning coffee and an afternoon tea, so History's shot 4 shows the
names.* Shot 4 is History opened on today, so the two go on today: `StoreSample.today`'s **9:15 Cup becomes a coffee** and
its **13:30 Cup a tea**. Every drink counts in full (other drinks R2), so every figure stands: Home's 1,300 ml and 65 %, the
week's totals, the chip's five days.

- `StoreSample.Serving` gains `drink: Drink`; every other serving is `.water`.
- `WaterBuddyApp.freshStartManager` logs it through `addLog(amount:at:drink:)`, the one writer.
- **Test first**, in `StoreSampleTests` (not `@MainActor`, a canary): `todayHoldsAMorningCoffeeAndAnAfternoonTea` —
  today's drinks are `[.water, .coffee, .water, .water, .tea]`, worked out by hand from the five times — and
  `everyServingBeforeTodayIsWater`. Both RED on the missing field, then GREEN. The existing six stay as they are.
- The free capture holds no Premium, so no caffeine line or milligrams appear on shots 1 and 4. The Premium shots draw no
  serving row with a coffee in it (6 schedule, 7 month, 8 insights, 9 themes, 10 recap), checked by eye in phase 2.

## 5. The listing

### 5.1 The research

`rank.py` on 2026-11-29, against the live 1.4.2 listing, for coffee, tea, caffeine, drinks and the Live Activity: 28 English
searches in the US and UK stores, 13 Russian in the Russian store, 13 Spanish in the Mexican store. WaterBuddy is in no top
50, as on 2026-11-20 (0 ratings). Each cell: **the median rating count of the top 10** · **how many of the top 10 carry every
word in their name**.

| Search | US | GB | Reached through |
|---|---|---|---|
| caffeine tracker | 7 · 10/10 | 0 · 10/10 | *Tracker* (name) + *caffeine* |
| caffeine counter | 9 · 0/10 | 1 · 0/10 | *counter* (US keywords) + *caffeine* |
| caffeine intake | 0 · 4/10 | 0 · 4/10 | *intake* + *caffeine* |
| caffeine limit | 3 · 0/10 | 0 · 0/10 | — (*limit* not added) |
| coffee tracker | 4 · 7/10 | 1 · 9/10 | *Tracker* + *coffee* |
| coffee log | 5 · 3/10 | 0 · 3/10 | *log* + *coffee* |
| tea tracker | 5 · 3/10 | 3 · 3/10 | *Tracker* + *tea* |
| water and caffeine | 418 · 0/10 | 47 · 0/10 | *Water* (name) + *caffeine* |
| drink tracker | 508 · 6/10 | 6,155 · 4/10 | already reached |
| live activity | 200 · 2/10 | 24 · 1/10 | — (intent is to-do apps) |
| water live activity | 3,484 · 0/10 | 292 · 0/10 | — |
| juice tracker, milk tracker | 13,578, 236 | 511, 39 | — (sports betting, breast milk) |

| Search | RU | | Search | MX |
|---|---|---|---|---|
| трекер кофеина | 0 · 4/10 | | contador de cafeina | 0 · 0/10 |
| трекер кофе | 2 · 3/10 | | control de cafeina | 0 · 1/10 |
| учет кофе | 0 · 0/10 | | cafeina | 0 · 1/10 |
| вода и кофе | 1 · 1/10 | | agua y cafe | 2 · 1/10 |
| кофеин | 636 · 2/10 | | cafe | 1,891 · 5/10 |
| чай | 771 · 0/10 (Character AI leads) | | te | 8,064 · 10/10 (Telegram leads) |
| трекер напитков | 8,844 · 1/10 | | contador de bebidas | 3,467 · 1/10 |

**What it says.** Every caffeine and coffee search is close to empty in all four stores — top-ten medians of 0 to 9
ratings, against 1,000 to 50,000 for the water searches WaterBuddy holds words for today (2026-11-20's tables). With 0
ratings, these are the only searches it can realistically win now, and WaterBuddy really has the feature: coffee and tea are
logged free, their caffeine counted with Premium. *Tea* is worth a word only in English; *чай* and *te* are other people's
searches. The Live Activity, juice and milk bring nothing to search for. How often any of these is searched is unmeasured
(no Astro or Search Ads data), as in 2026-11-20's research. The full tables go to `AppStore/research/2026-11-29/`.

### 5.2 The words, by listing

Each listing gives up the words whose searches were hardest on 2026-11-20 or that no search there used, for the caffeine
and coffee words. Counted by byte:

| Listing | Out | In | Field |
|---|---|---|---|
| en-US | *habit* (water habit 11,751), *streak* (no search), *balance* (water balance 23,440) | *caffeine, coffee, tea* | 99 → **98**: `drink,hydration,intake,watch,daily,diary,log,fluid,caffeine,coffee,tea,h2o,goal,bottle,counter,cup` |
| en-GB | the same three | the same three | 98 → **97**: `drink,hydration,intake,watch,daily,diary,log,fluid,caffeine,coffee,tea,hydro,goal,bottle,drinking` |
| ru | *пей* (пей воду 5,533), *h2o*, *дневник* (дневник воды 6,933) | *кофе, кофеина* — the genitive, because Russian forms are matched separately (2026-11-20's report) and *трекер кофеина* is the search | 100 → **98**: `водный,норма,питья,виджет,часы,учет,кофе,кофеина,вода` |
| es-MX | *glass* (water glass 64,995, a game leads it), *liter* (water liter 13,306) | *cafeina, cafe* — no accents, as the field's other words | 96 → **97**: `alarm,schedule,health,offline,hydro,tomar,hidratacion,cafeina,cafe,vaso,meta,salud,alarma,botella` |

The name, subtitle and promotional text stay 1.4.1's in all four listings (D4, D5).

### 5.3 What's New

Written against **1.4.2**, which is live (D7): 1.5's three features, then 1.4.3's Spanish in the words 1.4.3's own What's
New already had. Spanish (Mexico) leads with Spanish, its readers' news; the other three lead with the drinks.

**en-US and en-GB:**

> Log more than water. Tea, coffee, juice and milk now count toward your goal: choose the drink above your vessels on Home
> before you pour, or change a serving's drink in History.
>
> Keep today on your Lock Screen and in the Dynamic Island with a Live Activity, with a button that logs your Glass. Turn it
> on in Settings (iOS 18 and later).
>
> New in Premium: caffeine. WaterBuddy counts it from your coffee and tea against a daily limit you set, and can remind you
> when it is time to switch to water.
>
> WaterBuddy is now in Spanish. It starts in Spanish on an iPhone set to Spanish, and you can choose Español in Settings >
> Language. The widgets, Control Center, reminders and the Apple Watch app switch with it, and Siri's phrases work in Spanish
> too. Language in Settings is now one row that opens the list of languages.

**ru** — the app's own words: *Главная*, *История*, *Настройки*, *Стакан*, *Кофеин*, and the Settings row's
*«Эфир активности»* with iOS's English name beside it (D13):

> Теперь можно записывать не только воду. Чай, кофе, сок и молоко тоже идут в дневную цель: выберите напиток над ёмкостями на
> главном экране перед записью или измените его у порции в Истории.
>
> «Эфир активности» (Live Activity) держит сегодняшний прогресс на экране блокировки и в Dynamic Island, с кнопкой, которая
> записывает ваш Стакан. Включите его в Настройках (iOS 18 и новее).
>
> Новое в Premium: кофеин. WaterBuddy считает его по вашему кофе и чаю, сравнивает с дневным лимитом, который вы задаёте, и
> может напомнить, когда пора перейти на воду.
>
> + 1.4.3's two Russian paragraphs, as they stand in `ru/whats-new.txt` (*Теперь WaterBuddy есть на испанском…*).

**es-MX** — *Inicio*, *Historial*, *Configuración*, *Actividad en vivo*, *vaso*, *Cafeína*:

> 1.4.3's two Spanish paragraphs first, as they stand in `es-MX/whats-new.txt` (*WaterBuddy ya está en español…*), then:
>
> Registra más que agua. El té, el café, el jugo y la leche ahora cuentan para tu meta: elige la bebida sobre tus recipientes
> en Inicio antes de registrar, o cámbiala en el Historial.
>
> Con una Actividad en vivo, tu día se queda en la pantalla bloqueada y en la Dynamic Island, con un botón que registra tu
> vaso. Actívala en Configuración (iOS 18 o posterior).
>
> Nuevo en Premium: cafeína. WaterBuddy la cuenta a partir de tu café y tu té frente a un límite diario que tú eliges, y puede
> recordarte cuándo cambiar al agua.

### 5.4 The description

Every listing is at its limit today (en-US 3,994, ru 3,990, es-MX 3,953 of 4,000), so each change below comes with cuts,
and `VerifyListing.sh` counts the result. The same changes in all four, in each language's own words:

| Where | Change |
|---|---|
| LOGGING | **+** *Water, tea, coffee, juice or milk: each counts toward your goal.* — other drinks' own line (its spec §8) |
| WITHOUT OPENING THE APP | **+** *A Live Activity on your Lock Screen and in the Dynamic Island, with a button that logs your Glass.* |
| WATERBUDDY PREMIUM | **+** *Caffeine from your coffee and tea, against a daily limit, with an optional cut-off reminder.* |
| PRIVATE BY CONSTRUCTION | *travels only between your own iPhone and Apple Watch* → *stays on your own devices*: iOS shows the Live Activity in CarPlay and on the Mac too, as the policy says (`PRIVACY.md`:180) |
| WHAT IT IS NOT | *Water, and nothing else.* → *What you drink, and nothing else.* — untrue since other drinks |
| The last line | *the Log Water control needs iOS 18* → *the Log Water control and the Live Activity need iOS 18* |
| **Cuts** | en-US and ru: the second paragraph (*A water tracker only earns its place…*), as es-MX already did; the opening's *No account, no server, nothing to sign up for.*, which PRIVATE says again; *A vessel of moving water shows…*; and *no third-party code and no networking code* shortened to *no third-party code*. es-MX takes the last three. Further only if a count still runs over, and said in the records |

en-GB stays en-US's word for word but its name and keywords, as `VerifyListing.sh` checks.

### 5.5 The review notes

1.4.3's Spanish paragraph becomes *New in 1.5: Latin American Spanish…*, word for word but its first words, and 1.5's
features follow it as a second paragraph:

> Also new in 1.5: other drinks, a Live Activity and caffeine. On Home, a row of five drinks above the vessels (Water, Tea,
> Coffee, Juice, Milk) sets what the next pours are; every drink counts in full toward the goal, and History's serving sheet
> changes a serving's drink. The widgets, Control Center, Siri, reminders and the Apple Watch log water. Settings > Live
> Activity (iOS 18 and later, off until turned on) shows today's percentage, total and goal on the Lock Screen and in the
> Dynamic Island, with a button that logs the Glass; the app starts, updates and ends it itself, with no push and no server.
> Caffeine is Premium: Settings > Caffeine sets a daily limit (400 mg by default) and the caffeine per 100 ml of coffee and
> tea; Home and History then show the day's caffeine. An optional cut-off reminder, which needs Smart reminders on, arrives
> at a chosen hour with no figure in it. These figures are general averages, not medical advice.

The Premium paragraph's list of Settings rows gains *Caffeine*. The rest stands. 3,094 bytes today; about 3,700 after, of
4,000.

## 6. The screenshots

Shot 1 is stale since other drinks (Home's row); shot 5 since the Live Activity and caffeine added Settings' cards above the
vessels; shot 3 gains the Live Activity (the owner's choice). The rest are retaken with them, because one capture run makes
every app screen.

- **The app's screens:** `CaptureScreenshots.sh`'s steps, from 1:45 PM, on a phone of its own pinned by UDID — never its
  opening `xcrun simctl shutdown all` while other sessions hold simulators on this Mac (`AppStore/README.md` §3; D12).
- **The Lock Screen:** `CapturePairScreenshots.sh setup` makes the pair with its lived-in week; then on the phone, Settings
  › *Live Activity* on, iOS's *Allow* answered where it lives (`tasks/lessons.md`, 2026-11-27 and 2026-11-28); then the
  script's own steps for `04-lock-screen` — the live clock, the rectangle and ring, *Log Water* in a control slot — with the
  activity showing above the controls, 65 % and 1,300 of 2,000 ml like every figure in the set. `02-widgets` and `01-wrist`
  are kept from 2026-11-21: neither surface changed.
- **The cut-outs** in `Tools/StoreScreenshots.html` are fixed pixel rects, so Home's three and Settings' three are measured
  again on the new captures, and shot 3 gains **`lock.activity`**, the Live Activity lifted out beside the rectangle and the
  ring. Every other rect is checked against its new capture and moved only where it is off.
- **Headlines unchanged**, the order unchanged; the header video unchanged (other drinks §8: an illustration, not a
  capture).
- `FrameScreenshots.sh` → `iPhone-6.9/`; the `sips` pair → `iPhone-6.3/`; `VerifyScreenshots.sh`; then **every one of the
  twenty read by eye**.

*(2026-11-29, as done: the old pair's phone had lost WaterBuddy and its arranged Lock Screen. A new pair was made by
`setup`'s steps, without its `shutdown all` and with only the phone booted, since the watch's shot is kept. On the owner's
"do it by yourself", the Lock Screen was arranged through a capture-only remote-control UI test driving springboard by
coordinates, never committed (`tasks/lessons.md`, 2026-11-29). Shot 1's Glass is lifted at 0.42, so it clears the drinks
row. Submitted at 14:02:33, *Waiting for Review*; release manual.)*

## 7. The support page

`Tools/Support.html` gains four answers, in the page's own English:
- *Logging water* › **Can I log tea, coffee, juice or milk?** — the row above the vessels, the drink holding until another
  is chosen or Home is left, every drink in full, History to change one, and the one-tap doors logging water.
- *Widgets, Control Center and Siri* › **How do I keep today on my Lock Screen?** — Settings › *Live Activity*, iOS 18; what
  it shows; StandBy, the Watch, CarPlay and the Mac; the switch to take it away.
- the same › **The Live Activity shows an old figure.** — a widget's or Control Center's pour reaches it the next time the
  app runs (#246), and past midnight it shows an empty day until then.
- *Premium* › **How does WaterBuddy count caffeine?** — 40 and 20 mg per 100 ml unless set, the 400 mg limit, the cut-off
  riding on *Smart reminders*, averages and not advice.

Published with the policy, on the owner's word (§11).

## 8. The privacy policy

Written with each feature and committed: other drinks `f64e62c`, the Live Activity `c465ef0`, caffeine `203d4ae`; *Last
updated 28 November 2026*. Nothing to write. Before the release its claims are read once more against the code (the
`app-dev` lesson of 2026-11-28), and it is published before 1.5 is submitted, on the owner's word.

## 9. Branch and `main`

`release/1.5` from `feature/caffeine` (`eb2c8bc`). 1.4.3 never ships on its own, so `main` needs no fix's home: it
fast-forwards to `release/1.5` with the owner's `/commit` and push (D1).

## 10. The playbook's release checklist (`aso` §6)

| # | Line | Here |
|---|---|---|
| 1 | Versions on every target | §3 |
| 2 | Can a version start? | No new one is needed: 1.4.3's page, *Prepare for Submission*, is renamed 1.5. Live is 1.4.2 (`lookup`, 2026-11-29) |
| 3 | What's New | §5.3, four listings |
| 4 | Promotional text | unchanged; check it was copied into 1.5 (§11) |
| 5 | Name, subtitle, keywords | §5.1–5.2 |
| 6 | Screenshots | §6; the watch's one kept |
| 7 | Description | §5.4 |
| 8 | Rating prompt | unchanged since 1.4.1: the goal on Home, once a version, off in tests |
| 9 | Prices by country | unchanged since 2026-11-24 |
| 10 | Paywall | unchanged but its fifth set, *Caffeine*; reached from Settings and History, the trial stated |
| 11 | Notes for App Review | §5.5 |
| 12 | After release | the owner's: replies, `rank.py` monthly |

## 11. To review — on the owner's word of 2026-11-29, in this order

The owner's "after it send for review" covers every step a submission needs (D14). Each is done only after phases 1 and 2
are finished and green, in the owner's Chrome and with this Mac's logins, as 1.4.3's were:
1. **Publish** the policy and the support page on `SardorAllaberganov.github.io`, and read each back live — the policy
   promises it changes before or with the app.
2. **Upload build 10** with 1.4.2's and 1.4.3's export settings, outside the command sandbox if Xcode finds no network
   inside it, as 1.4.3's upload did.
3. **The version page:** 1.4.3 renamed **1.5**; build 9 swapped for build 10 once Connect has processed it; for en-US,
   en-GB, ru and es-MX the description, What's New and keywords, each checked against its file by SHA-256 before it goes in
   and read back after; the two iPhone wells' ten new shots, the watch's one kept; the review notes; *Manually release this
   version* kept; the age-rating questions if Connect asks (#234), answered on the same facts as 1.4's.
4. **Submit for Review.**

Then the owner's, before they press *Release*:
- **From TestFlight, build 10 over build 9 on the iPhone and the Watch:** the history kept across the migration — the one
  upgrade no simulator can stand in for; 1.4.3's Spanish checks (the Lock Screen widgets, the watch and its faces, and Siri
  in Spanish — if Siri does not answer in Spanish, the description's Siri lines change before the release); a coffee from
  Home; the Live Activity — its button, locked, StandBy, the Smart Stack, *Allow*, past midnight (#245); the cut-off on a
  locked phone and on the Watch, with *Log a Glass* (#247); VoiceOver reading a drink (#244).
- `/commit`, and the push of `release/1.5` with `main` fast-forwarded to it.

## 12. Decisions

- **D1.** 1.4.3 folded into 1.5 (10), on the owner's word: its version page renamed, one review; `release/1.5` from
  `feature/caffeine`; `main` fast-forwards with the owner's `/commit`.
- **D2.** The sample: today's 9:15 Cup a coffee, 13:30 Cup a tea; nothing else in it changes.
- **D3.** The keywords as §5.2.
- **D4.** Name and subtitle unchanged in all four listings: the caffeine searches are reached through the keywords, and the
  subtitle's water searches stay the page's lead.
- **D5.** Promotional text unchanged in all four: it changes without a version, so it can follow the release.
- **D6.** The description's changes and cuts as §5.4.
- **D7.** What's New against 1.4.2, the live version: the three features and 1.4.3's Spanish, Spanish first only in
  Spanish (Mexico).
- **D8.** The review notes as §5.5.
- **D9.** The screenshots as §6: one capture run for the app's screens, the pair for `04-lock-screen` alone, `lock.activity`
  a new cut-out, headlines and header unchanged.
- **D10.** The support page's four answers as §7, published with the policy.
- **D11.** The upgrade is walked in **Release** over **1.4.2's** Release build — the version people have — on a new
  simulator: the walk of 2026-11-27 used Debug builds over 1.4.3, and the archive is Release.
- **D12.** One simulator at a time, pinned by UDID, and never `xcrun simctl shutdown all` while other sessions use this Mac
  — `app-dev`'s limit over `CLAUDE.md`'s `shutdown all`, as caffeine's gate ran.
- **D13.** Russian's *«Эфир активности»*, the app's Settings row since the Live Activity, was translated with no ruling on
  record and may not be iOS's own Russian name for the feature. The store text quotes the app's word with *(Live Activity)*
  beside it; **whether the app's word changes is the owner's** — if it does, it is a catalogue change in this release, in
  both catalogues that hold it, before the archive. Taken while they had not ruled: the word stays, flagged in the report.
- **D14.** "Send for review" is read as §11's four steps — the publication, the upload, the version page and the
  submission — with *Manually release this version* kept, so nothing reaches anyone until the owner has checked build 10
  from TestFlight and pressed *Release*. The work stays staged for their `/commit` (`CLAUDE.md`: never commit until the
  owner runs it).

## 13. How it is proved

- `StoreSampleTests`' two, RED then GREEN.
- **The gate**, on an export of the staged index, pinned by UDID: warnings by file and message against a clean build of a
  `HEAD` (`eb2c8bc`) export — nothing new on any scheme; the phone unit tests; the UI suite on 27.0 and on 18.6, the store
  harness skipped; the watch unit tests; both widget schemes. The counts from rule `85-testing`'s greps.
- `bash Tools/VerifyListing.sh`: every field inside its limit; #233 its one known remark.
- **The upgrade (D11):** 1.4.2's Release build from a `release/1.4.2` export on a new simulator, three pours, then 1.5's
  over it:
  the rows, their ids and today's total kept, the store's table gaining its drink column (read with `sqlite3` in the
  simulator's own container), a coffee logged after.
- **The archive**, read: `1.5 (10)` on all four bundles; the App Group on four and HealthKit on the app; the four privacy
  manifests one hash; `NSSupportsLiveActivities`, both Health keys and the four alternate icons in the app's `Info.plist`;
  `es-419.lproj` in every bundle; no `StoreSample` among its symbols.
- Phase 2: `VerifyScreenshots.sh`, and the twenty shots read by eye.

## 14. Not in this work

The release itself — *Release* is pressed by the owner after their TestFlight checks; the commit and the push; prices and
the three products; the header video; the promotional text; a fifth language; Home scrolling on a 375-point phone (#243).
