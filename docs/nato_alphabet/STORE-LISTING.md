# Store Listing — Say the Alphabet

> Status: listing for the Say the Alphabet redesign, version 2.0.0
> (2026-12-06). Formerly "NATO Phonetic Alphabet Trainer". The package and
> bundle ids stay the same: Android `com.foreverfree.nato_alphabet`, iOS
> `com.foreverfree.natoalphabet` (Apple ID `6761741775`, SKU
> `nato-alphabet-ios`).

The owner chose the name **Say the Alphabet** and the Field Notes look on
2026-12-06. The launcher label is the plain name. The store titles add
": NATO Code" so search still finds the app by "NATO" (the old title
started with it). If App Store Connect refuses the title, try
"Say the Alphabet - NATO Code", then "Say the Alphabet - Free".

---

## Google Play Store

**App name** (max 30 chars, 27):
> Say the Alphabet: NATO Code

**Short description** (max 80 chars, 74):
> Learn the NATO phonetic alphabet with flashcards, words and voice. No ads.

**Full description** (max 4000 chars):
```
Learn the NATO phonetic alphabet, the code words used on radios and phone lines around the world: Alfa, Bravo, Charlie, all the way to Zulu. No ads, no tracking, no internet needed.

Say the Alphabet teaches it the way radio operators learn it: see a letter, say the word, check yourself, and come back tomorrow.

FOUR WAYS TO PRACTISE
• Flashcards: a letter appears, you say its code word, then reveal it. Mark "Knew it" or "Not yet".
• Spell a word: spell real English words in code, letter by letter, and hear the spelling read back.
• Say it out loud: say the code word into the microphone and the app checks you. Optional, and nothing is recorded or kept.
• Learn A to Z: every code word with how to say it (the stressed syllable in capitals) and a recording of each one.

WATCH IT STICK
• Letters you know: get a letter right three times in a row, in three different rounds, and it's yours.
• A day streak, and today's word: the same word for everyone, every day.
• Results after every round, with your score, the letters to practise next and a logbook card you can share.

MADE TO BE TRUSTED
• Completely free: no ads, no subscriptions, no in-app purchases
• Works offline
• Collects no data: no accounts, no tracking, no analytics. Your progress stays on your phone.
• Light and dark, phones and tablets, large text and screen readers

Useful for pilots, ham radio operators, call centres, the military, scouts, or anyone who has ever had to spell their name over the phone.

Say the Alphabet is part of Forever Free, a small collection of useful apps made in the spirit of early internet shareware. No tricks, just a good tool made with care.
```

**Release notes, 2.0.0** (Play max 500 chars, 306):
> A new look and a new name: Say the Alphabet. Home now shows your day streak, the letters you know and today's word. Mark flashcards Knew it or Not yet, see your results after each round and share them. Pronunciations show the stressed syllable, and the voice quiz understands more ways of saying each word.

**Category:** Education. Tags as for Flags of the World (Education, Study
guide, Test preparation).

**Contact email:** makeitforeverfree@gmail.com

**Website:** https://coziahr.com/foreverfree

**Privacy policy:** https://tobin00.github.io/forever-free-apps/privacy/

**App content:** unchanged from the v1 closed test (no ads, no data
collected or shared, no sign-in). The microphone is optional and only for
the voice quiz; speech is recognised on the phone, or by the phone's own
speech service if the learner turns on online recognition.

---

## Graphics

All in `store_assets/`:

- **Icon** (`icon_512.png`, and the launcher icons in the app): a cream
  telegram slip with an airmail edge, a teal Fraunces "A" and "ALFA" in
  Courier Prime, on teal #1F5C63. Drawn in code by
  `apps/nato_alphabet/assets/icon/source/make_icon.py`; the adaptive
  foreground keeps the slip inside the safe circle, and a monochrome layer
  serves Android themed icons.
- **Feature graphic** (`feature_graphic_1024x500.png`): paper with airmail
  stripes, the icon, "Say the Alphabet", "The NATO alphabet, out loud",
  "FREE · OFFLINE · NO ADS". Made by `make_store_graphics.py`.
- **Screenshots** (`screenshots/<slot>/`): from
  `apps/nato_alphabet/integration_test/screenshots_test.dart`, run on the
  Tablet_10inch emulator resized with `adb shell wm size` / `wm density` to
  each slot (Play phone 1080×2400, Play 7" and 10" 1440×2560, iPhone
  1206×2622, iPad 13" 2064×2752), flattened to RGB:
  1. Home: streak, letters you know, today's word
  2. Flashcard
  3. Flashcard revealed and logged
  4. Today's word spelled out
  5. Results after a round
  6. Learn A to Z
  7. Home in dark mode

---

## Apple App Store

**Name** (max 30, 27):
> Say the Alphabet: NATO Code

**Subtitle** (max 30, 30):
> NATO phonetic alphabet trainer

**Promotional text** (max 170, 157):
> Learn Alfa to Zulu with flashcards, real words and your own voice. See the letters you know grow, and keep a daily streak. Free forever: no ads, no tracking.

**Keywords** (max 100, 98; words already in the name are left out):
> nato,phonetic,alfa,bravo,charlie,military,radio,pilot,ham,spelling,flashcards,quiz,icao,code,words

**Description:** the Play full description above.

**What's New in 2.0:** the Play release notes above.

**Category:** Education (secondary: Reference). Age rating 4+. Not in the
Kids category.

**Support URL:** https://coziahr.com/foreverfree

**Privacy policy:** https://tobin00.github.io/forever-free-apps/privacy/

**App Privacy:** Data Not Collected (unchanged).

**App Review notes:**
> No sign-in or account. Everything works offline and the app collects no
> data. All features are free; there are no purchases and no external
> payment links on iOS.
>
> The voice quiz ("Say it out loud") is optional and off until the user
> turns it on. It uses the microphone and Apple's Speech framework,
> on-device by default. On devices without on-device recognition the app
> explains this and offers "Use online recognition", which uses Apple's
> speech service; the user can turn it off in Settings. No audio is
> recorded or kept by the app.
>
> "Share" on the results screen shares an image made on the device. Saving
> it to Photos asks for photo library add access.

**Age rating questionnaire:** every answer None / No → 4+. Answer Apple's
new questions (location sharing, dating) with No before 2027-01-15.
