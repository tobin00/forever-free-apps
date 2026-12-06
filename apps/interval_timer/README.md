# Interval Timer (Forever Free)

A free, offline interval timer with clear 3-2-1 audio cues, ported to Flutter
from the web app in the separate `interval-timer` repo (its `docs/design.md`
is the product design).

- Work/Rest phases starting on Work. Rounds and total duration are linked
  through `work + rest`, and a non-dividing total ends with a partial round.
- Last three seconds of each phase: short beep, short beep, then a final
  beep that's 50% longer. Tones are generated in memory, so there are no
  audio files and no network use.
- Time comes from a monotonic clock (`TimerSession`), never from counting
  ticks. Cues missed while the app was in the background are dropped rather
  than played late.
- The screen stays on during a workout (`wakelock_plus`).
- Saved workouts and settings are stored only on the device
  (`shared_preferences`).
- Dial looks: Ring, Big numbers, Calm (the Field Day design).

Ids: Android `com.foreverfree.interval_timer`, iOS `com.foreverfree.intervalTimer`.

Store builds: `git tag timer-v1.0.0` (see `.github/workflows/store-release.yml`);
listing in `docs/interval_timer/STORE-LISTING.md`. Not yet: the app icon, and
beeps while the phone is locked (iOS background audio mode).
