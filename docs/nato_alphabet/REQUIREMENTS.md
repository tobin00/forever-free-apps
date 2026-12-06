# Requirements — Say the Alphabet

Formerly "NATO Alphabet Trainer". Renamed and redesigned in December 2026 (the
Field Notes look). The bundle id `com.foreverfree.natoalphabet` and the
package name are unchanged, so store listings and installs carry over.

---

## App Summary

**One-line description:** A free, ad-free app to learn and practise the NATO
phonetic alphabet, offline.

**Target user:** Anyone who needs to spell things clearly over the phone or
radio: customer service, aviation, ham radio, the military, or curious
learners.

**Core value:** Learn the code words quickly with flashcards, real words and
your own voice, and see your progress, without ads, accounts or network use.

**Look:** "Field Notes", a radio operator's logbook on warm paper. Fraunces for
headings, Inter for interface text, Courier Prime for code words and
pronunciations. Shares its paper, ink, teal and terracotta with Flags of the
World. Light and dark themes.

---

## User Stories

### US-1: Home
**As a** learner, **I want** one place that shows how I'm doing and where to go
next.

- Shows the day streak with a seven-day strip, the letters I know (26 tiles),
  today's word, and the four modes: Flashcards, Spell a word, Say it out loud,
  Learn A to Z.
- Settings and About are one tap away in the header.
- Every other screen opens on top of Home; back returns to Home, and quiz
  progress is kept when I come back.

### US-2: Learn A to Z (reference)
- All 26 letters with the ICAO code word (Alfa, Juliett) and its
  pronunciation, with the stressed syllable in capitals (AL-fah).
- A play button on each row speaks the word.
- Letters I know are marked "Known".
- One to three columns, depending on width.

### US-3: Flashcards
- One letter at a time, in a shuffled order with no repeats in a round of 26.
- "Reveal" and "Next" are always visible; "N of 26" shows progress.
- After a reveal, an optional "Knew it" / "Not yet" self-check, with feedback.
- The last card opens Results. "Restart round" is always available.

### US-4: Spell a word
- A common English word (1,707 words, no duplicates). The learner says the
  code words aloud, then taps "Show me".
- The spelling slides in line by line (letter, code word, pronunciation).
- Optional "Got it all" / "Missed some". "Got it all" counts each letter.
- "Hear the spelling" plays the code words in order.
- **Today's word** on Home is the same for everyone on a given day, chosen on
  the phone. Spelling it marks it done for the day.

### US-5: Say it out loud (voice quiz)
- Off until the learner turns it on (here or in Settings).
- Tap the microphone and say the code word; the app accepts common spellings
  ("alpha", "whisky", "x ray") and extra words around it.
- Feedback: "Copy that!", "Say again" (with what was heard), "Didn't catch
  that". Microphone listening stops when leaving the screen.
- If microphone permission is refused, the screen explains how to allow it and
  offers the flashcards instead.
- Recognition is offline (on the phone) by default. On a phone that can't do
  that (some iPhones; iOS refuses outright), the screen says so and offers
  "Use online recognition" (Apple's or the phone's speech service hears each
  answer) or the flashcards. The choice is saved, and Settings shows a switch
  to turn it off again. Android already falls back to its usual recogniser by
  itself, preferring offline.

### US-6: Results
- A score ring and a headline ("Loud and clear.", "Coming through.", "Static on
  the line."), the day streak, new letters known and the total known.
- "Newly known" letters and "Practise these next".
- A share card (a logbook entry) made on the phone and shared as an image;
  nothing is uploaded.
- "Go again" and "Back to home".

### US-7: Progress
- A letter becomes **known** after 3 right answers in a row, each in a
  different round. Once known it stays known.
- The **day streak** counts days in a row with at least one answer.
- Best scores per kind of round.
- Everything is kept on the phone only (shared preferences). Settings has
  "Start over" to wipe it.

### US-8: Settings and About
- Settings: light, dark or automatic theme; voice quiz on or off; Start over.
- About: the shared Forever Free About page (no donation link on iOS).

### US-9: Offline
- Works fully in airplane mode. The app makes no network calls; fonts are
  bundled. (Only the opt-in online speech recognition above uses the phone's
  own speech service over the internet.)

### US-10: Accessibility
- Every control has a screen-reader label; feedback is announced.
- Usable with system text at 200%: nothing overflows, clips or breaks a word
  in the middle (long words shrink to fit instead).
- Touch targets at least 48×48dp.
- Right and wrong always come with an icon and words, not colour alone.
- Animations (reveal, confetti, score ring) respect "reduce motion".

---

## Screens

| Route | Screen |
|-------|--------|
| `/` | Home |
| `/reference` | Learn A to Z |
| `/letter-quiz` | Flashcards |
| `/word-quiz` | Spell a word / Today's word |
| `/voice-quiz` | Say it out loud |
| `/results` | Results (after a flashcard or voice round) |
| `/settings` | Settings |
| `/about` | About |

---

## Tests

Automated (`flutter test`):

- `test/layout_sizes_test.dart`: every screen, in its main states, at
  320×568, 360×640, 390×844 and two tablet sizes; in dark mode; and with text
  at 200%. Any overflow fails the test.
- Screen tests for Home, flashcards, word quiz and A to Z; provider tests for
  progress, flashcard rating, the word check and voice matching.
- `test/bundled_fonts_test.dart`: every font the theme uses is bundled.

On device (`integration_test/`): a full flow through Home and the modes, and
the App Store screenshot run (Home, flashcard, revealed card, today's word,
Results, A to Z).

Manual checks before release:

| Test | Expected |
|------|----------|
| TalkBack / VoiceOver through every screen | Everything announced meaningfully |
| Airplane mode, launch and use every mode | Works fully |
| Voice quiz on a real phone, permission allowed and refused | Matches, and the refused screen helps |
| Share a Results card, then "Save Image" on iOS | Shares; saving asks for photo access and doesn't crash |

---

## Data

| Data | Source | Storage |
|------|--------|---------|
| NATO alphabet (26 entries, audio clips) | Bundled | App assets |
| Common English words (1,707) | Bundled, public-domain lists | Dart constant |
| Progress (known letters, streak, best scores, today's word done) | The learner's answers | Shared preferences, on the phone only |
| Theme and voice quiz setting | Settings | Shared preferences |

No account, no analytics, nothing sent anywhere.

---

## Out of Scope

- Numbers and punctuation code words (letters only)
- Custom word lists
- Accounts, cloud sync, leaderboards
