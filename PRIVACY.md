<!--
  WaterBuddy's privacy policy — the repository's copy. Its published form is
  `Tools/PrivacyPolicy.html`, served at https://sardorallaberganov.github.io/waterbuddy/privacy/
  (`PaywallView.privacyPolicy`). The two change together: an edit to one is an edit to both.
  Written from the code (spec `docs/superpowers/specs/2026-10-24-privacy-policy-design.md`).
  The contact address is the owner's, chosen on 2026-10-29.
-->

# WaterBuddy Privacy Policy

**App:** WaterBuddy, for iPhone and Apple Watch
**Developer:** Sardor Allaberganov
**Contact:** [sardorallaberganov96@gmail.com](mailto:sardorallaberganov96@gmail.com)
**Effective date:** 24 October 2026
**Last updated:** 15 December 2026

---

## In short

WaterBuddy keeps what you log on your own iPhone and Apple Watch. It has no account and no server, and it sends nothing to us. Your water travels only between your iPhone and your Watch, and into Apple Health if you turn that on. Anything else that leaves a device goes through Apple (a purchase, a Siri request) or leaves because you chose to share it (a monthly recap image, or a file of your servings).

---

## Why nothing is collected

Most of this policy follows from how the app is built.

**WaterBuddy has no server and no networking code.** Its source contains no `URLSession`, no `Network` framework, no web view and no HTTP request of any kind. It holds three web addresses: Apple's standard Terms of Use, this page, and WaterBuddy's page in Apple's App Store. They open in Safari or the App Store when you tap them, and the app never loads them itself.

The app is built from these Apple frameworks: Foundation, SwiftUI, SwiftData, Observation, WidgetKit, AppIntents, UserNotifications, WatchConnectivity, UIKit, Core Graphics, StoreKit, FoundationModels and HealthKit. The last three need a word each:

- **StoreKit** is Apple's in-app purchase system. It talks to Apple's App Store, never to us, when you look at or buy Premium, restore a purchase, or when the app asks iOS to show its rating request. See *Premium* and *The rating request* below.
- **FoundationModels** is Apple's on-device language model. It runs on your iPhone. See *Personal insights* below.
- **HealthKit** is Apple Health's framework. WaterBuddy uses it only if you turn on *Apple Health* in Settings, and only to write your servings there. It reads nothing from Health. See *Apple Health, if you turn it on* below.

The project has **no third-party libraries**: no Swift packages, no CocoaPods, no embedded frameworks. Nothing in it was added by anyone but the developer, so there is no outside code that could send your data anywhere.

We have no server, no database with your name in it, and no way to receive what you log. We do not have your name.

---

## What the app stores, and where

Everything below stays on your own devices, in WaterBuddy's own storage. The app uploads none of it.

**On your iPhone:**

| What | Details |
|---|---|
| Your servings | For each serving you log: the amount in millilitres, the moment you logged it, what you drank (water, tea, coffee, juice, milk or another drink) and a random identifier made for that serving. This is your history. |
| Today's total | Worked out again from your servings after every change, and kept so the widgets can show it at once. |
| The last seven days' totals | Seven daily figures, kept for the week widget, which cannot read your history directly. |
| Your daily goal | A number of millilitres. |
| The current day | A date marker, used to start a new day at midnight. |
| Your three quick-add amounts | Three amounts in millilitres: the Cup, the Glass and the Bottle. |
| Your vessels | Each vessel you keep: its icon, its amount and, for one of your own, the name you gave it. Cup, Glass and Bottle are always there. |
| Your chosen language | English, Russian, Uzbek or Spanish, or nothing at all if the app follows your device's language. |
| Your theme | Which of the five themes you chose, or nothing if you kept Aurora. |
| Your unit | Millilitres or fluid ounces, once you choose one in Settings. Until then nothing is stored, and your device's region decides. Every amount is stored in millilitres either way. |
| Your reminders setting | Whether you turned reminders on, the schedule they follow if you set your own, and whether they come only when you're behind. |
| Your caffeine settings | Your daily caffeine limit, how many milligrams your coffee and your tea carry in every 100 ml, and the hour of the caffeine cut-off reminder if you turned it on. Nothing at all while you keep the standard settings and the cut-off off. |
| Your Apple Health setting | Whether you turned Apple Health on. |
| Two internal flags | Whether you have chosen a goal yet, and whether a one-time move of older settings has already happened. |
| The rating request | The app version in which WaterBuddy last asked iOS to show its rating request, so it never asks twice in one version. |
| Which Watch servings are already counted | The identifiers of servings your Watch sent, grouped by day, so that none is counted twice or comes back after you delete it. Entries older than about 90 days are dropped the next time a Watch serving is recorded. |

**On your Apple Watch:**

| What | Details |
|---|---|
| Servings logged on the Watch that your iPhone has not confirmed yet | The amount, the moment and the identifier of each. Removed as soon as your iPhone confirms it. |
| A copy of what your iPhone last sent | Today's total, your goal, your three amounts, your language, your theme, your unit, the icons and names of the three vessels on WaterBuddy's Home screen, whether you have chosen a goal, when the copy was made, when your iPhone's day starts and ends, and the identifiers of up to 256 Watch servings your iPhone has already counted. The Watch and its complications use it to show the right figures before the next sync. |

**Held by iOS itself, on your iPhone:** up to 64 pending reminder notifications, if you turn reminders on. See *Notifications*.

**Worked out when shown, and stored nowhere:** your streak, your month view, your patterns, your insights, your monthly recap, your pace and your caffeine. Each is computed from your servings on your iPhone every time it is drawn.

**Never stored:** whether you have Premium (the app asks Apple's StoreKit each time it starts and keeps the answer in memory); the weight, the activity level and whether the weather is hot, which you may enter in the first-run goal calculator (they suggest a goal on screen and are forgotten when the screen closes; only the goal you then choose is saved); the wording Apple's on-device model writes for an insight (kept in memory until the app closes); the recap image (made in memory when you open the recap); the export file (made in memory when you tap *Export your servings*); and which app icon you chose (iOS keeps that choice, and WaterBuddy stores nothing about it).

**That is the complete list.** WaterBuddy stores no personal name, no email address, no account, no password, no payment details, no device identifier, no advertising identifier, no location, no health record of its own, no contacts, no photos, no audio, no IP address, no crash report and no analytics event. None of these is ever created, so none can be stored.

**Copied to Apple Health, only if you turn it on:** each serving's amount and moment, as Water, whatever you drank. See *Apple Health, if you turn it on* below.

The app uses no Keychain, no iCloud storage and no CloudKit sync, so it does not back up your history itself. If your device's own backups are on, Apple makes them under Apple's terms.

**Where it is kept.** On your iPhone, WaterBuddy shares one storage container with its widgets (the Home Screen, week and Lock Screen widgets and the Control Center control), because they show you the same numbers. Only the app reads your history itself. On your Apple Watch, the Watch app and its complications share a second container on the Watch. Apple restricts each container to WaterBuddy, so no other company's app can read it.

---

## What leaves your device

**Nothing is ever sent to us, to a server of ours, or to a third party chosen by us.** Here is what does leave a device, and how.

### 1. Between your iPhone and your own Apple Watch

Your iPhone and the Apple Watch paired with it exchange data through Apple's WatchConnectivity, which links two devices you own and paired yourself. It needs no account, no server and no special permission. This is everything that travels over it.

**From your Watch to your iPhone**, when you log water on your wrist:
- the amount in millilitres
- the moment you logged it
- a random identifier for that serving
- a batch identifier and a few numbers used to put a split message back together
- a "wake" signal that carries no data at all, so your iPhone takes the serving promptly

**From your iPhone to your Watch**, so the Watch shows the right figures:
- today's total, your goal and your three amounts, in millilitres
- your language (or nothing, if you follow your device's language)
- your theme, and the icons and names of the three vessels on WaterBuddy's Home screen
- your unit, millilitres or fluid ounces, as your iPhone shows it
- whether you have chosen a goal
- when the message was composed, and when your iPhone's day starts and ends
- the identifiers of servings your iPhone has already counted, so your Watch can stop resending them

Your iPhone may also send the same summary directly to your Watch's complication. Nothing else travels between the two: no personal name, no device identifier, no account, no location.

**One caveat.** When your Watch hands a serving to iOS for delivery, iOS holds it in a system queue outside the app until your iPhone can be reached, and the queue survives the app being closed. If you delete a serving on your iPhone before its Watch copy arrives, the copy is not cancelled. Your iPhone recognises it when it arrives and discards it, so the deleted serving does not come back.

### 2. Premium, through Apple

WaterBuddy is free, and logging water is free for everyone, always. **Premium** is an optional purchase (monthly, yearly or once) that adds a month view and full history, patterns, personal insights, a monthly recap, your own reminder schedule, a pace line, reminders only when you're behind, a file of your servings, and themes, app icons and your own vessels.

Premium is sold and paid for entirely through Apple's App Store, under your Apple Account. When you open the Premium screen, the app asks the App Store for the plans, their prices in your country, and whether a free week is open to you. Buying, restoring a purchase, asking a parent to approve one (*Ask to Buy*) and managing a subscription all happen in Apple's own sheets. Apple processes the payment, and StoreKit checks the purchase on your iPhone.

**We receive nothing about you from any of this**: not your name, your email, your Apple Account or your payment details. The app stores nothing about a purchase. It asks StoreKit whether you have Premium each time it starts, and keeps the answer in memory. Apple gives developers anonymous, aggregate sales reports through App Store Connect, which are not tied to anything you log. If a subscription ends, Premium's extras are locked again, and no serving, setting or figure is lost or hidden.

### 3. The rating request

At most once per app version, WaterBuddy asks iOS to show Apple's standard rating request: after a pour on the Home screen reaches your daily goal, or when the Home screen next appears on a day you reached your goal another way (a widget, Siri, Control Center, a reminder, the Live Activity or your Apple Watch). iOS decides whether it appears. If you rate the app or write a review, that goes to Apple under Apple's terms, and the app learns nothing of what you chose. The app keeps only the version number in which it asked.

### 4. Siri and the Shortcuts app

WaterBuddy offers three actions in the Shortcuts app. You can also ask Siri for the first two by phrase, and they appear in Spotlight.

- **Log a Glass** logs your Glass amount. Siri gives the same two-word reply every time, *"Water logged."*, with no number in it. It works on a locked iPhone, because logging water reveals nothing.
- **Today's Water**: Siri says today's total and how much is left to your goal out loud, so people near you may hear it. On a locked iPhone, Siri asks you to unlock first, so your figures are spoken only after you have authenticated.
- **Log Water** logs an amount you choose, in a Shortcut. The widgets' buttons and the Control Center control run it too.

Apple handles your request to Siri under Apple's privacy policy. WaterBuddy does not volunteer or donate your activity to Siri. If you build a Shortcut with one of these actions, Apple's Shortcuts app stores it, and it may sync through your own iCloud if Shortcuts syncing is on. That is your Shortcut in your iCloud, under Apple's terms, and WaterBuddy does not send it.

### 5. A monthly recap you choose to share

The monthly recap (Premium) can be shared as an image, **only when you tap *Share as an image***. The image shows the month's name, the days you met your goal out of the days counted, a dot for each day, the litres you drank, your daily average and the change from the month before. It never shows your streak, a single serving, a time of day or your goal. The app makes it in memory and writes it to no file. You choose where it goes in iOS's share sheet, and once it arrives, what happens to it is up to the app or person you sent it to. WaterBuddy does not ask for access to your photo library, so iOS does not offer to save the image to Photos.

### 6. Links you tap

*Terms of Use* (Apple's standard licence) and *Privacy Policy* (this page) open in Safari when you tap them, and *Rate WaterBuddy* opens WaterBuddy's page in Apple's App Store, where a rating or review you write goes to Apple under Apple's terms. GitHub Pages hosts this page, so GitHub handles a visit to it under GitHub's privacy statement, and that may include your IP address. The app itself sends nothing when you tap, and learns nothing of what you do there.

### 7. Apple Health, if you turn it on

*Apple Health* in Settings is **off until you turn it on**. When you do, iOS asks whether WaterBuddy may write **Water** to Health. WaterBuddy asks to read nothing.

- What is written: each serving you log, as a Water entry with its amount in millilitres and the moment you logged it. The entry also carries the serving's random identifier, a version number and a mark that you entered it yourself, so that correcting or deleting the serving in WaterBuddy corrects or deletes its entry in Health. Nothing else is written: no goal, no streak, no name, no language.
- When you turn it on, everything you have logged is written once. After that, each new serving is written, whichever way you log it. A serving logged from a widget or Control Center reaches Health the next time WaterBuddy opens. Entries WaterBuddy wrote before, from an earlier install or on another iPhone, are left as they are.
- WaterBuddy's log leads. While Apple Health is on, an entry you delete in Health comes back as long as its serving is still in WaterBuddy. To remove water from both, delete the serving in WaterBuddy.
- **Nothing is read.** WaterBuddy reads back only the entries it wrote itself, to keep them in step. It never reads water that other apps write to Health, and no figure WaterBuddy shows comes from Health.
- Health is Apple's. It keeps its data on your iPhone, encrypted, and syncs it through iCloud only if Health is turned on in your iCloud settings. That happens under Apple's terms, not ours, and nothing is sent to us.
- Turning it off stops the writing and deletes nothing. What is in Health is yours: you can delete it in your iPhone's Settings, under *Privacy & Security*, then *Health*, then *WaterBuddy*, then *Data from "WaterBuddy"*. Deleting WaterBuddy leaves it in Health too.

### 8. A file of your servings you choose to share

*Export your servings* (Premium) makes a CSV file of every serving you have logged, **only when you tap it**. The file leaves your iPhone **only when you tap *Share as a CSV file*** and choose where it goes. For each serving it holds the date, the time, the amount in millilitres, whichever unit the app shows, and what you drank, as one word in English — water, tea, coffee, juice, milk or other — and nothing else: no goal, no streak, no identifier, no time zone and no device name. Times are given in the time zone your iPhone is in when you export. The app keeps no copy: the file is made in memory, and iOS writes whatever copy your destination asks for. You choose where it goes in iOS's share sheet, and once it arrives, what happens to it is up to the app or person you sent it to. WaterBuddy does not learn where it went, or that you sent it.

---

## Personal insights, written on your iPhone

Insights (Premium) describe your last finished week: what changed, what went well, and one suggestion. **WaterBuddy decides what an insight says.** It writes its own sentences on your iPhone, from your weekly figures: averages, the days you met your goal, and when in the day you drank.

When the app is in English, on an iPhone where Apple's on-device model is available and turned on, WaterBuddy may hand those sentences and the name of the vessel it suggests — which may be a name you typed — to Apple's on-device language model, to word them more naturally. It never hands over your servings, their times or anything else. The model runs on your iPhone. WaterBuddy uses only the on-device model, never Apple's Private Cloud Compute and never any other provider. The wording it returns is kept in memory until the app closes. It is shown only if every number in it is one the app gave it; otherwise the app's own sentences are shown. Each insight says who wrote it: WaterBuddy or Apple's on-device model. **An insight is not medical advice.**

---

## Where your figures appear outside the app

Widgets, complications and the Live Activity show your figures because you put them there.

- Home Screen widgets, including the week widget, show today's progress and your last seven days.
- The Lock Screen widget and StandBy show your percentage and total. If you turn off *Allow Access When Locked → Lock Screen Widgets* in iOS Settings, they show no figure until your iPhone is unlocked.
- Your Watch's complications show today's figures, and hide them whenever watchOS asks apps to hide private data.
- The Control Center control shows a button and a name, and no figure.
- The Live Activity, only if you turn it on in Settings, shows your percentage, today's total and your goal on the Lock Screen and in the Dynamic Island. iOS also shows it in StandBy, on your Watch, in CarPlay and on your Mac. WaterBuddy starts, updates and ends it on your iPhone, and nothing is sent to a server. To take it away, turn the switch off, or turn off Live Activities for WaterBuddy in iOS Settings.

Your caffeine is shown only inside the app, on its Home and History screens. A notification never shows a figure. See *Notifications*.

---

## Notifications

Reminders are **optional, and off until you turn them on**.

- They are local notifications only. WaterBuddy has no push service and no server that could message you.
- When you turn them on, the app asks iOS for permission to show alerts and play a sound, and nothing else: no badge, no critical alerts, no provisional permission. If you decline, reminders stay off.
- They follow the standard daily schedule, or one you set on your iPhone, and at most 64 are pending at once. A reminder due within an hour of a drink is skipped. So is one whose share of your goal you have already drunk, if you choose *only when behind*. Once you reach your goal, the rest of today's water reminders are skipped.
- If you turn on the caffeine cut-off, one more reminder comes each day at the hour you chose, telling you to switch to water.
- **A reminder contains no number and no personal information.** Each kind uses its own fixed title and line, in your language. Your total, your goal, your amounts, your caffeine and your times never appear in a reminder, because anyone near your iPhone can read its lock screen.
- Each reminder has a *Log a Glass* button. Pressing it logs your Glass amount without opening the app or unlocking your iPhone, and shows nothing in return.
- iOS may group reminders into its Notification Summary, and may show them on your Apple Watch. Either way, the text carries no number.
- Turning reminders off removes WaterBuddy's pending reminders from your device.

---

## Analytics, tracking and advertising

WaterBuddy does **no tracking of any kind**.

- It does not use Apple's advertising identifier, the vendor identifier or any other device identifier. It never shows the App Tracking Transparency prompt, because it has nothing to ask for.
- It has no analytics, no usage counting, no session logging, no telemetry and no crash reporting of its own.
- It writes nothing to the clipboard, and no file outside its own storage.
- The only identifiers it creates are random ones for a single serving or a single sync message. They identify a serving or a message, not a person, and they go no further than your own Watch.
- The app's privacy manifest, which Apple requires and which ships inside every part of the app, declares tracking **off**, no tracking domains and **no collected data**. As Apple asks, it also declares the two system features the app reads, and why: its own settings storage, to share your figures with its widgets; and the time since your device started, used only to measure time passing inside the app so the background's slow lights move smoothly.

---

## The App Store privacy label

WaterBuddy's App Store privacy label says **"Data Not Collected."** The label, this policy and the code agree: the developer collects, receives and shares nothing.

---

## Apple's own role

WaterBuddy is distributed through Apple's App Store, and Apple provides some of what it offers: payments and subscriptions, Siri, notifications, the link between your iPhone and Watch, and the on-device model. Apple handles those under its own privacy policy, which we do not control: <https://www.apple.com/legal/privacy/>.

---

## Children's privacy

WaterBuddy is a hydration tracker for a general audience. It collects no personal information from anyone, including children. There is no sign-up, no profile, no messaging, no advertising, and no way for the app to send anything to us. A purchase by a child in a Family Sharing group goes through Apple's *Ask to Buy*, which Apple runs. If you are a parent or guardian with a question, write to [sardorallaberganov96@gmail.com](mailto:sardorallaberganov96@gmail.com).

---

## How long data is kept, and how to delete it

**We keep nothing, because we receive nothing.** Anything kept is on your own devices, and you control it.

- Your servings are kept until you delete them. The app never prunes your history: if you have logged water for years, every serving is still on your iPhone.
- Delete or correct a serving in History's week view, which shows the last seven days. A serving you have just logged can also be taken back with *Undo* on the Home screen. If a deleted serving came from your Watch and iOS still has a copy queued, your iPhone discards the copy when it arrives. Servings older than a week are shown read-only in the month view, and cannot be removed one by one in the app.
- To delete everything, delete WaterBuddy from your iPhone and the Watch app from your Apple Watch. iOS removes an app's storage with it. That includes the container the app shares with its widgets, once no app that uses it is left on the device, and no other app of ours uses it. Your servings, your goal, your settings, the Watch's copies and any pending reminders go with it.
- The record of which Watch servings are already counted keeps about 90 days and drops older days.
- Copies in Apple Health, if you turned it on, belong to Health, and deleting WaterBuddy leaves them there. Delete them in your iPhone's Settings, under *Privacy & Security*, then *Health*, then *WaterBuddy*, then *Data from "WaterBuddy"*.
- A file you exported is yours, wherever you saved or sent it. Deleting WaterBuddy does not touch it and WaterBuddy cannot reach it, so delete it where it is.

Nothing was ever sent to us, so there is no copy on a server to chase. Deleting the app removes everything, except copies you chose to make in Apple Health and any file you exported.

---

## Your rights under GDPR, UK GDPR, CCPA/CPRA and similar laws

These laws give you rights over personal information that a company **collects, processes or holds about you**: to access, correct, delete and port it, to object to its processing, and, under CCPA/CPRA, to know whether it is sold or shared and to opt out.

**WaterBuddy's developer collects, processes and holds none of your personal information.** There is no server, no account, no database and no code that could send us your data. So:

- **Access and portability:** there is nothing on our side to give you. What the app knows is shown in the app, on your device, and Premium can export every serving as a file.
- **Correction:** correct a serving in History's week view, and your goal and amounts in Settings.
- **Deletion:** delete a serving, or delete the app (see above). We hold no other copy to erase, and a file you exported is yours to delete.
- **Sale or sharing:** your personal information has never been sold or shared, for any purpose including cross-context behavioural advertising, because we never receive it. There is nothing to opt out of.
- **Objection and restriction:** there is no processing by us to object to.
- **Non-discrimination:** logging water is free for everyone, and nothing you do about your privacy changes what you get.

Apple answers for purchases, Siri and the other services it provides, under Apple's privacy policy.

If you think anything here is wrong, or want it confirmed in writing, write to [sardorallaberganov96@gmail.com](mailto:sardorallaberganov96@gmail.com) and you will get an answer. In the EU, the EEA or the UK you can also complain to your national data protection authority.

Where a legal basis is needed at all: the app keeps your water log on your own device to do what you opened it for; reminders and insights run only when you turn them on or open them; and a purchase is a contract you make with Apple.

---

## Changes to this policy

If WaterBuddy changes in a way that affects this page, the page is updated before or with that change, and its *Last updated* date changes. If a version ever added a network connection, an account, analytics or a third-party service, this page would say so plainly, and the App Store privacy label would change to match.

An edit to this page does not change a version already installed on your device. What that version does is fixed by the code it shipped with.

---

## Contact

Questions, corrections or concerns about privacy in WaterBuddy:

**[sardorallaberganov96@gmail.com](mailto:sardorallaberganov96@gmail.com)**

---

## About this document

This page describes how WaterBuddy works, written from a reading of the app's own source code. It is not legal advice and not a certificate of compliance with any law. If your situation calls for one, have it reviewed by a qualified lawyer.
