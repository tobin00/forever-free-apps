# Store Listing — Interval Timer

> Status: first listing, version 1.0.0 (2026-12-06), for the Field Day
> redesign. Icon done. The name stays **Interval Timer** for now (owner, 2026-12-06); a
> unique name comes with a later store update. Ids: Android
> `com.foreverfree.interval_timer`, iOS `com.foreverfree.intervalTimer`.

"Interval Timer" is taken on the App Store, so Apple gets the placeholder
"Forever Free Interval Timer", as Country Flags did before its rename. Play
allows the plain name.

---

## Google Play Store

**App name** (max 30 chars, 14):
> Interval Timer

**Short description** (max 80 chars, 70):
> A simple interval timer with clear 3-2-1 beeps. Works offline, no ads.

**Full description** (max 4000 chars, about 1,600):
```
A simple interval timer for workouts: set your work time, rest time and rounds, press Start, and follow the beeps. No ads, no tracking, no internet needed.

BUILD A WORKOUT IN SECONDS
• Work and rest in 5-second steps, or tap a time to type it
• Rounds and total time stay in sync: change one and the other follows
• Save the workouts you use most, and start them with one tap

EASY TO FOLLOW MID-WORKOUT
• A big dial you can read from across the room, with a second ring for the whole workout
• Work and rest look different: colour, icon and words all change, so you never have to guess
• 3-2-1 beeps before every change, the last one longer, so you can keep your eyes off the screen
• See what's next, pause and resume, or end early and see your summary
• The screen stays on while the timer runs

YOUR WAY
• Three dial looks: Ring, Big numbers and Calm
• Three beep sounds, with a volume control and a mute button
• Light and dark mode

AFTER EACH WORKOUT
A summary of your time, rounds, work and rest, and a card you can share. The card is made on your phone and nothing is uploaded.

MADE TO BE TRUSTED
• Completely free: no ads, no subscriptions, no in-app purchases
• Works fully offline
• Collects no data: no accounts, no tracking, no analytics. Your workouts stay on your phone.
• Phones and tablets, large text and screen readers

Good for HIIT, Tabata, circuits, boxing rounds, running intervals, stretching, planks, or anything you do in rounds.

Interval Timer is part of Forever Free, a small collection of useful apps made in the spirit of early internet shareware. No tricks, just a good tool made with care.
```

**Release notes, 1.0.0** (max 500 chars, 152):
> First release: work and rest intervals with 3-2-1 beeps, saved workouts, three dial looks, a workout summary with a share card, and light and dark mode.

**Category:** Health & Fitness. Tags: pick the closest fitness and workout
tags Play offers.

**Contact email:** makeitforeverfree@gmail.com

**Website:** https://coziahr.com/foreverfree

**Privacy policy:** https://tobin00.github.io/forever-free-apps/privacy/

**App content:**
- Privacy policy: the URL above.
- Ads: none. Sign-in: none (all functionality available without access).
- Advertising ID: not used.
- Data safety: collects nothing, shares nothing.
- Government, financial, health declarations: none. (A timer is not a
  health app under Play's definition: it reads no health or body data.)
- Content rating (IARC): the owner answers and accepts the terms; every
  answer is No → Everyone.
- Target audience: the owner's call. Flags and NATO chose all ages.
- Permissions in the manifest: only the ones Flutter and `wakelock_plus`
  add (`WAKE_LOCK`). No internet permission in release builds.

---

## Graphics

All in `store_assets/`:

- **Icon** (`icon_512.png` and the launcher icons): a cream paper stopwatch
  with printed ticks and a terracotta wedge on teal, from the owner's ChatGPT
  art (2026-12-06). Sources in `apps/interval_timer/assets/icon/source/`;
  `make_icons.py` there recentres the adaptive foreground inside the safe
  circle (62% of the canvas) and makes the monochrome layer for themed
  icons; adaptive background #1E5A60. Then `dart run flutter_launcher_icons`
  (and revert its `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS`
  change to `project.pbxproj`, a known bug).
- **Feature graphic** (`feature_graphic_1024x500.png`): Field Day paper with
  airmail stripes, the icon, "Interval Timer", "Work, rest, repeat. Follow
  the beeps.", "FREE · OFFLINE · NO ADS". Made by `make_store_graphics.py`.
- **Screenshots** (`screenshots/<slot>/`) from
  `apps/interval_timer/integration_test/screenshots_test.dart`, which sets
  the workout clock itself so every picture shows the same moment. Taken on
  the Tablet_10inch emulator resized with `adb shell wm size` / `wm density`
  to each slot (Play phone 1080×2400 at 420, Play 7" and 10" 1440×2560 at
  320, iPhone 1206×2622 at 480, iPad 13" 2064×2752 at 320), flattened to RGB:
  1. The builder
  2. Running: work, round 3
  3. Running: rest
  4. Running: the last three seconds, Big numbers dial
  5. Workout complete, with the share card
  6. Saved workouts
  7. Running in dark mode

---

## Apple App Store

**Name** (max 30, 27):
> Forever Free Interval Timer

**Subtitle** (max 30, 27):
> Work, rest, repeat. No ads.

**Promotional text** (max 170, 149):
> Set work, rest and rounds, press Start, and follow the beeps. A big, clear dial you can read from across the room. Free forever: no ads, no tracking.

**Keywords** (max 100, no spaces after commas; words in the name left out):
> hiit,tabata,workout,rounds,boxing,circuit,stopwatch,emom,fitness,exercise,beep,rest,running,yoga

**Description:** the Play full description above.

**Category:** Health & Fitness (secondary: Utilities). Age rating 4+. Not in
the Kids category.

**Support URL:** https://coziahr.com/foreverfree

**Privacy policy:** https://tobin00.github.io/forever-free-apps/privacy/

**App Privacy:** Data Not Collected.

**Availability:** every country except China mainland (it needs a Security
Assessment report; see the runbook).

**App Review notes:**
> No sign-in or account. Everything works offline and the app collects no
> data. All features are free; there are no purchases and no external
> payment links on iOS.
>
> To try it: press Start on the first screen. The timer counts down work
> and rest phases and beeps 3-2-1 before each change. "End" shows a summary
> with a share card; "Share" shares an image made on the device, and saving
> it to Photos asks for photo library add access.

**Age rating questionnaire:** every answer None / No → 4+.
