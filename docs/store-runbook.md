# Store runbook: NATO Alphabet and Country Flags

## What already exists (inventory, 2026-12-04)

Checked in Chrome on 2026-12-04. This changes Part A for NATO: it is already
in Play closed testing and **already live on the App Store**, so NATO's Part A
is mostly an update, not a launch. Country Flags exists nowhere yet.

**Play Console** (account "Forever Free Apps", personal, id `8189396787504700336`):

- **NATO Phonetic Alphabet Trainer**, `com.foreverfree.nato_alphabet`, app id
  `4975327485583669122`. Production inactive.
  - Closed testing - Alpha: 1.1.1 (version code 31), "Available to testers",
    178 countries, since 2026-04-04. Testers: email list "Forever Free
    testers" (10 people). Dashboard: **7 testers currently opted-in** (12 needed).
  - Internal testing: 1.1.1 (31) live; 1.1.1 (79) as a draft.
  - Highest version code uploaded: **79** (2026-04-12). New builds must be
    above it; the repo's commit count is already 92.
  - App integrity: Play App Signing on; upload key reset is available
    ("Request reset").
- **Country Flags:** no Play app.
- Other email lists in the account: "reda fiverr" (36), "Tiki Passport
  internal" (1), "Tiki Torch internal" (1).

**App Store Connect:**

- **NATO Phonetic Alphabet Trainer**, Apple ID `6761741775`: iOS 1.0 **Ready
  for Distribution** (live), build 78, version 1.1.1, manual release. Notices
  to answer: the new age-rating questions (location sharing, dating) by
  2027-01-15.
- **Country Flags:** no record.

**Apple Developer → Identifiers** (team `67DAFT673K`): `com.foreverfree.natoalphabet`
("NATO Phonetic Alphabet Trainer") exists. **No App ID for Country Flags**
(`com.foreverfree.countryFlags`).

**Codemagic** (personal account):

- App `forever-free-apps` (id `69cc88df4f3871c66c4d3b80`). App-level groups
  `android_credentials` (`CM_KEYSTORE`, `CM_KEYSTORE_PASSWORD`, `CM_KEY_ALIAS`,
  `CM_KEY_PASSWORD`, `GCLOUD_SERVICE_ACCOUNT_CREDENTIALS`, `CM_API_KEY`) and
  `ios_credentials` (`APP_STORE_CONNECT_*` and `CERTIFICATE_PRIVATE_KEY`). No
  Country Flags keystore variables, although `codemagic.yaml` expects
  `CM_KEYSTORE_COUNTRY_FLAGS`.
- `nato-alphabet-android` runs on **every push to `main`** on `mac_mini_m2`. It
  exits early unless `apps/nato_alphabet` changed, but still uses ~2 macOS
  minutes per push (builds #71–#73 on 2026-12-04). Stage 2 should remove
  this trigger.
- Account-wide code signing: iOS certificates `foreverfree` and
  `foreverfree_distribution` (both expire 2027-12-01); Android keystores
  `tikitorch_upload`, `tikipassport_upload`. No NATO or Country Flags keystore.

**Local keys** (`%USERPROFILE%\Dropbox\private\androidkeys\`): `nato_alphabet.jks`
(alias `nato_alphabet_key`, the leaked one), plus a plain-text password file
and a base64 copy beside it. No Country Flags keystore.

How to get both Forever Free Flutter apps onto the App Store and Google Play,
then give them better names, icons and UI. It supersedes the stale publishing
plan in `TODO.md` (written in April 2026, before Tiki Torch shipped) for this
work.

It is based on what took Tiki Torch from website to both stores in three days
(2026-11-30 to 2026-12-02). The record of that is in the tiki-torch repo
(`C:\Users\tcozi\Documents\projects\tiki-torch`):

- `docs/native.md`: signing, CI, releasing, Codemagic setup.
- `docs/store-listing.md`: every store field and the answers given.

Tiki Passport's `docs/launch-playbook.md` (`C:\Users\tcozi\Documents\projects\tikipassport`)
is the same sequence, generalised. Read those three before starting. This
runbook only adds what is different here.

## Two parts, in this order

1. **Part A: get both apps into testing on both stores, as they are.** Use
   the current names and UI, with only the fixes needed to pass review. The
   point is to start Play's 14-day clock now.
2. **Part B: rename and redesign with the owner.** Then ship the result as
   updates to the same store apps. Play testers receive updates automatically,
   and the 14-day count does not restart.

Part B can start as soon as Part A's closed tests are submitted. It does not
have to wait for the 14 days.

## The long pole

The owner's Play account is a personal developer account. Each app needs its
own closed test with **12+ opted-in testers for 14 consecutive days** before
Play allows production. Google also reviews the closed test first, which can
take up to about 7 days. Run both apps' closed tests at the same time, with
the same testers (one Google Group or email list). Apple has no equivalent
wait.

## How the work is split

Claude does all the console work itself, in the owner's real Chrome, using
the Claude in Chrome tools (`mcp__claude-in-chrome__*`), not the built-in
browser pane. That covers:

- Apple Developer
- App Store Connect
- Play Console
- Google Cloud
- Codemagic
- GitHub

Don't write "owner steps" and wait. The owner is usually signed in already;
if a page asks for a sign-in, ask the owner to do it and carry on when they
say so.

The owner only:

- signs in;
- types passwords and pastes secrets (keystore passwords, anything a
  secrets script prompts for). Claude never types a password, key or token,
  and never repeats one in chat, files or commits;
- agrees to terms (IARC content rating, new agreements);
- publishes the App Privacy label or sets EU trader status if Apple
  requires the account holder;
- clicks the final submit for App Review, and approves production releases.

Ask in chat before anything irreversible or outward-facing: submitting for
review, publishing a release, accepting terms, creating a paid resource,
making the repo private, or deleting anything. Fill in everything else, then
let the owner review and submit.

After every save, reload and check the field. Don't trust the toast.

## Ground rules for this repo

- The repo is **public** (`tobin00/forever-free-apps`).
- Pushing changes under `website/` to `main` deploys https://coziahr.com/foreverfree.
- `CLAUDE.md` here says to run `flutter test` and push after changes. Follow
  it for app code, but ask before any push that touches `website/`.
- The owner develops on **Windows with no Mac**. iOS builds and signing happen
  in CI.
- **Actions budget is $0.** The tiki-torch repo is private and stays inside
  the free minutes by building iOS on the standard `macos-26` runner only.
  This repo's existing `codemagic.yaml` uses `mac_mini_m2` even for Android.
  Prefer a GitHub Actions `store-release.yml` like tiki-torch's (Android on
  `ubuntu-latest`), with Codemagic as the by-hand fallback. If the repo goes
  private (Stage 0), the free-minutes budget applies, so check it.
- Record what was done, with dates, as you go. Per-app details go in
  `docs/<app>/STORE-LISTING.md` (and `IOS-STORE-LISTING.md`), and progress
  goes in this file. Mark each step **Done (date)** with ids and names,
  the way Tiki Passport's playbook does.

## Stage 0: inventory and the leaked key (do first)

1. **Find out what already exists.** Don't trust `TODO.md`'s status. Check in
   Chrome:
   - **Play Console:** does "NATO Phonetic Alphabet Trainer" exist, and which
     tracks and builds does it have? (It was believed to be in closed or
     internal testing.) Does Country Flags exist?
   - **App Store Connect:** is there a record for NATO (the bundle id
     `com.foreverfree.natoalphabet`), and its state? For Country Flags
     (`com.foreverfree.countryFlags`)?
   - **Apple Developer → Identifiers:** which App IDs exist?
   - **Codemagic:** the forever-free-apps app, its environment groups and
     keystores.

   Write the findings at the top of this file.
2. **Rotate the NATO Android upload key.** Its password has been in `TODO.md`
   (Phase 8, step 8.6) in this public repo since the first commit. The `.jks`
   file itself is not in the repo. Don't quote the password anywhere. Steps:
   - Remove the line from `TODO.md` and commit.
   - Ask the owner whether to make the repo private. If so, check the
     website deploy workflow and the Actions budget still work.
   - The owner generates a new upload keystore and sets its password (see
     tiki-torch `docs/native.md` for the `keytool` command and the
     `%USERPROFILE%\Dropbox\private\androidkeys\` location). Back it up.
   - Play Console → Test and release → App integrity → **request an upload
     key reset** with the new certificate. Google takes a day or two, so
     start this early.
   - Update the Codemagic keystore and the GitHub secrets.
   - If NATO turns out to have no Play app or uploads yet, skip the reset:
     just use the new key.

   Country Flags gets its own new upload key.
3. **Keep the existing package and bundle ids.** Users never see them, and
   once an app exists on Play its package name can never change. Display names
   change freely in Part B.
   - Android: `com.foreverfree.nato_alphabet`, `com.foreverfree.country_flags`
   - iOS: `com.foreverfree.natoalphabet`, `com.foreverfree.countryFlags`

## Stage 1: identities for both apps (day one)

For each app, create whatever Stage 0 found missing:

1. Apple App ID (team `67DAFT673K`), with no capabilities needed.
2. App Store Connect app record. Use the current name for now; it can be
   renamed in a later version. Note the Apple ID it assigns.
3. Play Console app (an app, not a game, so Samsung doesn't hide the icon in
   Gaming Hub; category Education). Free.
4. Play Console → Users and permissions: grant the existing publishing
   service account (from `google-codemagic-publisher-servicepwd.json`)
   release access to the app. Without this, CI uploads fail.
5. Codemagic: the account-wide Apple Distribution certificate and the
   `foreverfree_apple` App Store Connect integration already exist. Add only
   what this repo needs.

There's no sign-in or Supabase: both apps are offline with no accounts. That
removes Tiki Torch's OAuth client and account-deletion work entirely.

## Stage 2: bring the apps up to date and through CI

1. **Update Flutter and the dependencies**, then run `flutter analyze` and
   `flutter test` for both apps and `packages/shared_app_core`.
2. **Fixes that review needs:**
   - **Turn off `google_fonts` runtime fetching.** Bundle the fonts as assets
     and set `GoogleFonts.config.allowRuntimeFetching = false`. The apps
     promise no network use.
   - **Hide the Ko-fi donation link on iOS.** Apple rejects tipping an
     individual developer through an external link (guideline 3.1.1, whether
     tips must use in-app purchase). Keep it on Android and the website.
     Check the About screens for other external links.
   - **Support iPad and Android tablets** at launch, as Tiki Torch and Passport
     do. Check layouts at tablet sizes, and in landscape if it's allowed.
   - **iOS:** `ITSAppUsesNonExemptEncryption = NO`, a privacy manifest if any
     plugin needs one, and current minimum OS versions.
   - Simplify the iOS signing script now that the tiki-torch one works
     (`scripts/ci/` there).
3. **CI:** copy tiki-torch's approach.
   - Tag-triggered `store-release.yml`.
   - Shared `scripts/ci/` used by both Actions and Codemagic.
   - Build number from the commit count.
   - `scripts/set-store-secrets.ps1`, which prompts the owner for secrets.

   Two apps in one repo need per-app tags (e.g. `nato-v1.2.0` and
   `flags-v1.0.0`), or a workflow input saying which app. Android goes to
   Play internal testing, iOS to TestFlight.
4. **Install and test:** Play internal testing on the owner's Android phone,
   and TestFlight on the owner's iPad and iPhone.

## Stage 3: store assets

- **Screenshots** from the real app at device resolution, as 24-bit RGB with
  no alpha. App Store Connect accepts PNGs with an alpha channel and then
  fails with "Your file couldn't be saved". Sizes:

  | Slot | Size |
  |---|---|
  | App Store iPhone (6.1"/6.3") | **1206×2622** (it rejects 6.9" there) |
  | App Store iPad 13" | **2064×2752** |
  | Play phone | 1080×1920 |
  | Play 7" and 10" tablet | **exactly 9:16**, 1440×2560 |
  | Play feature graphic | 1024×500 |
  | Play icon | 512×512 |

  This repo already has a simulator screenshot workflow in `codemagic.yaml`
  and older assets under `docs/*/store_assets`. Reuse what's useful.
- **Listing copy** goes in each app's `STORE-LISTING.md`, laid out like
  tiki-torch's `docs/store-listing.md`, with character counts:
  - subtitle: 30
  - promotional text: 170
  - keywords: 100, no spaces after commas
  - short description: 80
  - full description: 4,000
  - App Review notes
- **Privacy policy URL:** `privacy/` or a page on coziahr.com/foreverfree.
  There is no account, so no deletion URL is needed.

## Stage 4: Play closed tests (both apps, as early as possible)

Follow the Passport playbook's Stage 4. For both apps:

- **Listing:** name, short and full description, icon, feature graphic, phone
  and tablet screenshots.
- **Store settings:** contact email makeitforeverfree@gmail.com and the
  website. The contact dialog only saves after a *second* "Save and publish"
  confirmation.
- **App content:**
  - privacy policy;
  - no ads;
  - all functionality available without special access;
  - content rating (the owner agrees to the IARC terms);
  - target audience;
  - data safety: collects nothing, shares nothing;
  - no advertising ID;
  - government, financial and health declarations.
- **Closed testing (Alpha) track:** every country except China mainland,
  the shared tester list, the latest build. Then Publishing overview →
  Send for review.
- **After approval:** add the testers on the Testers tab and send them the
  "Join on the web" link. Watch Dashboard → "N testers currently opted-in".
  Recruit 15–20, so it stays at 12 or more.

**Target audience decision (ask the owner):**

- Tiki Torch chose 13+ to keep Google's Families policy out of scope. These
  apps collect nothing, which removes the COPPA reason.
- But Families brings extra review rules, and an external donation link
  aimed at children is a problem.
- Recommend 13+ unless the owner wants the apps listed for kids.

## Stage 5: App Store Connect (both apps)

Follow the Passport playbook's Stage 5:

- **App Information:** subtitle; category Education (Reference as the
  secondary); age rating 4+; not in the Kids category.
- **Pricing:** free; every region except China mainland.
- **App Privacy:** no data collected. Publish it.
- **1.0 version page:**
  - copy;
  - iPhone and iPad screenshots;
  - the build;
  - App Review contact (the phone number is entered only in App Store
    Connect, never committed);
  - notes: no sign-in, fully offline;
  - **manual release.**

The owner clicks **Add for Review** and submits. To change anything after
submitting: withdraw, update, and have the owner resubmit with "Update Review".

Whether to submit for App Review in Part A or wait for Part B's names is the
owner's call:

- Apple names are only changeable with a new version.
- TestFlight alone needs no App Review for internal testers. External
  TestFlight testers need a short beta review.

Ask before submitting.

## Part B: names and UI, with the owner

Work interactively. The owner makes every taste decision; Claude brings
options, evidence and prototypes. Use modern AI throughout, but ground the
choices in what the store shows.

### B1. Names

1. **Brief.** Ask the owner what each app should feel like, who it's for
   (pilots, radio amateurs, travelers, geography fans, kids?), and what
   Forever Free means for the brand. Tiki Torch's tone is a reference:
   warm, playful, specific.
2. **Shortlist.** Propose 10–15 names per app across a few directions
   (descriptive, playful, branded). For each, give the store title, a
   subtitle that carries the search keywords, and a one-line rationale.
   Store titles should be short and memorable. Keywords go in the subtitle
   or short description, not in a keyword-stuffed title.
3. **Check availability in Chrome** for the owner's top 3–5 per app:
   - Play search;
   - App Store web search;
   - a general web search for trademark-like conflicts.

   Report crowded or taken names. App Store Connect only truly confirms a
   name when it is saved on the record.
4. **The owner picks.** Record the decision and the reasons in each app's
   `STORE-LISTING.md`.

### B2. Visual identity and UI

1. **Audit the current screens.** Take screenshots of every screen and list
   what feels dated, cramped or inconsistent.
2. **Two or three design directions per app**, each with a color palette,
   typography, an icon concept and a mock home screen plus one quiz screen.
   Show them as HTML mockups in an Artifact so the owner can compare them on
   a phone. Give each direction a name and a sentence of reasoning. Keep both
   apps in one recognizable Forever Free family unless the owner wants
   otherwise.
3. **Icons and art.**
   - Write detailed prompts for the owner's image generator, or draw vector
     art directly.
   - Iterate on what the owner likes.
   - Check the icon at 48px and in the Android adaptive circle mask
     (foreground at about 85%).
   - Generate every size from one 1024px master.
4. **Build it.**
   - Implement the chosen direction in Flutter, through `shared_app_core`
     for anything both apps share.
   - Keep the apps offline, accessible (semantic labels, 48dp targets,
     large-text safe, no information by color alone) and correct in light
     and dark mode.
   - Run `flutter test` before every commit.
5. **Review on devices.** Ship builds to Play internal testing and TestFlight.
   The owner tries them on real devices, and Claude takes the feedback and
   iterates.

Stay on Flutter unless the owner decides otherwise. The apps are working and
offline, and a rewrite would cost weeks for no visible gain. If a redesign
calls for a different stack, raise it as a decision with costs, not as a
default.

### B3. Ship the new identity

- Change the display names:
  - Android: `android:label`;
  - iOS: `CFBundleDisplayName`;
  - `pubspec` description;
  - the in-app strings.
- Regenerate screenshots and the feature graphic.
- Update both store listings, `website/` (ask before pushing), the privacy
  page and the Ko-fi bio if it names the apps.
- Ship as the next version to the Play closed tracks (a new review; the
  testers stay) and to App Store Connect. A new name on Apple goes out with
  a new version.

## Stage 6: launch

- **Apple** approves → the owner presses **Release**.
- **Play:** after 14 days with 12+ testers, Dashboard → **Apply for
  production**, and answer Google's questions about the test (how testers
  were recruited, what feedback came in, what changed). Then promote the
  tested build to production after the owner confirms.

## Console gotchas (learned on Tiki Torch)

- **App Store Connect** text fields ignore values set by script; type into
  them. Buttons respond to JS `.click()`.
- **Play Console** (Angular) ignores JS clicks on checkboxes and tags; use
  real clicks. Some dialogs need a second confirm before they save.
- **Play asset uploads** go through a side-panel library, where files added
  together can land out of order. Add them one at a time.
- **Avoid triggering JavaScript alert or confirm dialogs.** They freeze the
  Chrome extension until someone dismisses them by hand.
- **Samsung phones** move apps that Play lists as games into Gaming Hub and
  can hide their icons. Education apps are unaffected.

## Progress

(Record findings and **Done (date)** entries here, newest last.)

- **Stage 0 step 1 — Done (2026-12-04).** Inventory written at the top of
  this file.
- **Stage 0 step 2, first part — Done (2026-12-04).** The keystore password
  lines removed from `TODO.md` (commit `ced1ea6`). They remain in git history
  and the repo is public, so the key is still treated as leaked. Next: the
  owner makes the new NATO upload key and the Country Flags key, then Claude
  requests the Play upload key reset.
- **New upload keys — Done (2026-12-04, owner).** In
  `%USERPROFILE%\Dropbox\private\androidkeys\`: `nato-upload.jks` (alias
  `nato-upload`; certificate SHA-1
  `C7:F0:4A:BB:A9:BB:00:0B:7E:13:46:A3:95:72:CA:FD:8A:C4:7F:BA`, exported as
  `nato-upload-certificate.pem`) and `countryflags-upload.jks` (alias
  `countryflags-upload`). Passwords are in the owner's password manager.
- **Stage 1 step 1, Country Flags — Done (2026-12-04).** Apple App ID
  "Country Flags", `com.foreverfree.countryFlags` (explicit), no capabilities.
- **Stage 1 step 2, Country Flags — Done (2026-12-04).** App Store Connect app
  **"Forever Free Country Flags"**, Apple ID `6842828317`, SKU
  `countryflags-ios`, English (U.S.). "Country Flags" was already taken on the
  App Store, so this is a placeholder until Part B. As with Passport, Apple
  could not save Full Access, but every user has access anyway.
- **Stage 0 step 2, NATO upload key reset — Requested (2026-12-04, owner
  uploaded the certificate).** Reason given: "My upload key has been
  compromised". Play confirmed with "We've received a request to reset your
  upload key"; approval takes a day or two. Until then, NATO uploads must
  still be signed with the old key, so wait for approval before the first
  NATO build. On the same day Play switched NATO's app signing key to
  "Quantum-ready (beta)" and listed the old one under "Previous app signing
  keys", as it did for Tiki Torch and Passport.
- **Stage 1 step 3, Country Flags — Done (2026-12-04).** Play app "Country
  Flags", `com.foreverfree.country_flags`, app id `4975539674871009276`, App,
  Free. The owner accepted the declarations.
- **Stage 1 step 4 — Done (2026-12-04).** The service account
  `codemagic-publisher@nth-aggregator-492019-t9.iam.gserviceaccount.com` now
  has Country Flags with draft apps, both release permissions and testing
  tracks (Play adds the read-only and quality permissions with them). It
  already had NATO.
- Stage 1 step 5 (Codemagic keystores `nato_upload`, `countryflags_upload`)
  is postponed. GitHub Actions is the main builder, and Codemagic is only the
  manual fallback.
- Other notices seen: Play wants the trader status declared by 2027-02-01.
- **Stage 2, first part — Done (2026-12-04)** (commits `1a550de`, `54e4f66`):
  - Flutter 3.50.1 (Dart 3.14). Dependencies upgraded, including go_router 18,
    flutter_lints 6 and google_fonts 9. Imports moved to `package:material_ui`,
    which replaces `material.dart` from Flutter 3.47. `flutter analyze` is clean
    for all three packages, and the tests pass (NATO 39, Country Flags 17).
  - Ko-fi paragraph and button hidden on iOS (`Brand.donationAllowedOn`, with a
    test). The other external links are the contact `mailto:` and NATO's
    Wikipedia link, which are fine.
  - Tablets: NATO now targets iPad too (`TARGETED_DEVICE_FAMILY = "1,2"`), so its
    next App Store version needs 13" iPad screenshots. Content width is capped
    on wide screens (`ContentWidth`). `layout_sizes_test.dart` in each app
    renders the screens at phone and tablet sizes. NATO's quiz screens did not
    fit phone landscape, so NATO phones are locked to portrait (Dart and
    Info.plist) while tablets rotate freely. Country Flags fits in every
    orientation.
  - iOS: `ITSAppUsesNonExemptEncryption = NO` was already in both apps. No
    app-level privacy manifest is needed: the plugins ship their own.
  - CI: `.github/workflows/store-release.yml` builds from `nato-v*` and
    `flags-v*` tags, or by hand from the Actions tab. The steps are in
    `scripts/ci/` (`app.sh` maps an app key to its ids). The build number is
    the commit count. Gradle signs from `CM_KEYSTORE_*`. `codemagic.yaml` is
    now four manual workflows (NATO/Country Flags × Android/iOS) plus the
    screenshot workflow, with no push trigger. NATO's version is now 1.2.0.
  - Left for Stage 2: bundle the fonts (`google_fonts` still fetches them at
    run time); the owner runs `scripts/set-store-secrets.ps1`; then the first
    builds. Country Flags can build now. NATO waits until Play approves the
    upload key reset.
- **Stage 2, fonts — Done (2026-12-04).** The five weights the theme uses
  (Nunito Bold, Sora SemiBold, Inter Regular/Medium/SemiBold) are bundled in
  `packages/shared_app_core/assets/google_fonts/` with their OFL licenses.
  The owner approved the download. They were fetched from `fonts.gstatic.com`
  and match google_fonts 9.0.0's SHA-256 hashes. `AppTypography.buildTextTheme`
  sets `GoogleFonts.config.allowRuntimeFetching = false`. A test checks
  both. A theme change that uses a new weight must bundle that file too, or
  the text falls back to the system font.
- **Stage 2 step 3, secrets — Done (2026-12-04, owner).** The owner ran
  `scripts/set-store-secrets.ps1`; all 12 store secrets are set on the repo.
- **Stage 2 step 3, first Country Flags build — Done (2026-12-04).** The
  `flags-v1.0.0` tag was pushed. Its run failed on analyze: the pubspec listed
  two empty asset folders, which git does not keep. Fixed in `3604523`. The
  tag was left on the old commit because moving a pushed tag needs the
  owner's OK; the later runs were started by hand from main (Actions → Store
  release → app flags). The second run failed on both platforms:
  - Android: Flutter 3.50 needs Gradle 9.3.1 or newer. Both apps now match
    the Flutter 3.50 template (Gradle 9.5.0, AGP 9.3.1, Kotlin 2.4.20,
    `android.newDsl=false`, `android.builtInKotlin=false`). The wrapper's
    properties had been gitignored, so CI never saw them; only that file is
    tracked now. AGP 9 dropped `proguard-android.txt`, and the named
    `proguard-rules.pro` never existed.
  - iOS: `xcode-project use-profiles` does not create the export plist's
    folder; `scripts/ci/ios-ipa.sh` now runs `mkdir -p build` first.

  Fixed in `e913bc6`. Run 47381268845 passed: Play internal testing has a
  draft release (edit 03059026444069681339; Play accepted the API upload with
  no manual first bundle), and App Store Connect accepted build 102
  (1.0.0). Country Flags still has the default Flutter launcher icon until
  Part B.
- **Deadline, April 2027:** Apple warned on upload that iOS apps must be built
  with the iOS 27 SDK (Xcode 27) from April 2027. The `macos-26` runner has the
  iOS 26.5 SDK. Before then, move the iOS job to a runner image with Xcode 27.
- **Stage 2 step 4, Country Flags testing setup — Done (2026-12-04).**
  - Play internal testing: testers are the account-wide email list "Tiki
    Torch internal", which holds only the owner. Release 1.0.0 (version code
    102) shows "Ready to release" and needed no app content first. It
    stays a draft until the owner OKs the rollout.
  - TestFlight: build 102 is "Ready to Submit"; no export compliance question
    (the plist declares no encryption). Internal group "Internal" with
    automatic distribution; the owner was added and invited.
- **Country Flags Play internal release — Done (2026-12-04, owner OK).**
  Release 1.0.0 (102) published to internal testing; the track is Active.
  Opt-in link: https://play.google.com/apps/internaltest/4700944474804011618
  Until the store listing is filled, Play shows the temporary name
  `com.foreverfree.country_flags`.
- **Stage 4, Country Flags closed test — sent for review (2026-12-05, owner OK).** Owner
  decisions: target audience all ages, like NATO (Families policy: no ads,
  SDKs or identifiers, so it fits; keep the Ko-fi link on the About screen
  with no pressure); testers "Forever Free testers" (10) + "reda fiverr"
  (36) + the owner's list; a placeholder icon until the redesign.
  - Done: privacy policy URL, ads (none), sign-in (none), advertising ID
    (no), government (no), financial features (none), health (none).
  - Data safety: answered "collects nothing" and saved as a draft; it can
    only be submitted after target audience.
  - Waiting on the owner: content rating (contact email and IARC terms
    first), then target audience, which allows under-13 only once the
    rating exists. Also the store listing's AI asset declaration (all done 2026-12-05, below).
  - Store listing drafted: name "Country Flags", short and full text from
    `docs/country_flags/STORE-LISTING.md`, 512 icon, feature graphic, 7
    phone screenshots (`apps/country_flags/integration_test/screenshots_test.dart`,
    Medium Phone emulator).
  - Placeholder icon in the app (`433ea23`); build 107 uploaded by run
    47479880972 (Play internal draft and TestFlight).
  - Closed testing - Alpha: all countries, the three tester lists, feedback
    to makeitforeverfree@gmail.com; release 107 (1.0.0) drafted with notes.
    Ask before sending it for review.
  - Privacy page updated (`d0f24d4`): Country Flags added, NATO's optional
    microphone use for the Voice Quiz described.
  - 2026-12-05: the owner finished content rating, target audience (6-8
    through 18+) and data safety, and the AI asset declaration ("Don't
    label assets"). Store settings: App / Education; tags Education,
    Encyclopedia, Primary education, Study guide, Test preparation (Play has
    no geography or quiz tags); contact email makeitforeverfree@gmail.com.
    Phone screenshots re-attached in order 01 to 07; tablet screenshots are
    optional and left empty. The listing and the closed release (no errors,
    "Ready to release") are saved: Publishing overview shows 15 changes
    waiting to be sent for review.
  - Sent for review 2026-12-05 with the owner's OK (Publishing overview:
    "Changes in review"; Google's quick checks run first, then review takes
    up to about 7 days). Next: once approved, get 12+ testers opted in and
    keep them for 14 days before applying for production.
- **Part B, Country Flags redesign — in progress (2026-12-05).** Owner
  decisions: name **Flags of the World**; the Atlas look is the default, with
  Arcade selectable in Settings; light and dark for both; phones and tablets
  on Android and iOS; every flashcard teaches the flag's story.
  - Built: Atlas/Arcade themes (`lib/theme/flags_theme.dart`, bundled
    Fraunces, Bungee, Sora and Inter weights checked by SHA-256), new home
    with the flag passport (a dot per country at its real place, filled with
    its continent's color once mastered; `lib/data/country_geo.dart`, from
    mledoze/countries, ODbL), the daily set of 10 (same for everyone each
    day, offline), the day streak, restyled quizzes and results, flashcards
    that flip and swipe, a flag page from the A to Z list, Settings with the
    look picker and "Start over".
  - Mastery: right 3 times in a row, each in a different quiz session; the
    stamp stays after a later miss, which sends the flag back to Mistakes.
  - Flag stories: researched in their own session on branch
    `claude/flag-history-053ba6` (`assets/data/flag_history.json`, schema in
    `lib/data/flag_history.dart`); until merged the app ships an empty
    placeholder and the cards say the story is coming. Merged into main
    on 2026-12-05 (2c912e4): all 197 stories ship.
  - Launcher label and in-app name changed to Flags of the World. The Play
    and App Store listing names change with the update, not before.
  - Checked on the Android phone and 10-inch tablet emulators (profile
    builds of the store screenshot test). TestFlight build 114 (1.0.0,
    redesign plus stories) uploaded on 2026-12-05 from Actions run
    47547032310 for checking on iPhone and iPad.
- **Part B, Flags of the World update to the stores (2026-12-05, owner OK
  to build, update listings and send for review).**
  - Builds: Android 1.0.0 build 115 (run 47548913246), iOS 1.0.0 build 114
    (run 47547032310).
  - New assets in `docs/country_flags/store_assets/`: Atlas feature graphic,
    and 7 screenshots per slot (Play phone 1080×2400, Play 7" and 10"
    1440×2560, iPhone 1206×2622, iPad 13" 2064×2752). Taken on the
    Tablet_10inch emulator resized with `adb shell wm size` and `wm density`,
    then flattened to RGB. Copy in `docs/country_flags/STORE-LISTING.md`.
  - Play: listing renamed Flags of the World with the new short and full
    text, feature graphic, phone and 7"/10" tablet screenshots. Closed
    testing release 115 (1.0.0) saved with notes; Publishing overview lists
    it. The listing's review step asks for the AI asset declaration again:
    the owner picks it and saves, then "Submit changes for review".
  - Play dashboard showed 0 testers opted in on 2026-12-05: the 14-day
    clock starts only once 12+ testers join from the opt-in link.
- **Part B, new icon and App Store listing (2026-12-05).**
  - New globe-and-flag icon from the owner's ChatGPT art (4bef60f): source
    files in `apps/country_flags/assets/icon/source/`; adaptive foreground
    recentered inside the safe zone, cream background #F2E7D4, monochrome
    layer for themed icons. flutter_launcher_icons also rewrites
    `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS` in
    `project.pbxproj` to `AppIcon`: a known bug, so that change is reverted.
  - Builds 119 (run 47566978518): iOS on TestFlight; Android failed once
    on a corrupt NDK download on the runner, re-run of the failed job
    passed.
  - Play: closed testing 115 cleared review and is available to testers.
    Closed testing release 119 saved (Publishing overview, not yet sent).
    Listing icon and feature graphic swapped and saved as a draft; the
    review step needs the owner's AI asset declaration (the icon art is
    AI-made), then Save and "Submit changes for review".
  - App Store: name "Flags of the World - Free" (the plain name and
    "Flags of the World: Quiz" were taken), subtitle, Education/Reference.
    Version 1.0 filled: promotional text, description, keywords, support
    URL, 7 iPhone 6.3" and 7 iPad 13" screenshots, build 119, review notes,
    no sign-in, manual release. Left for the owner: copyright, review
    contact (name, phone, email), Content Rights, age rating, App Privacy,
    then "Add for Review" and submit.
  - Later on 2026-12-05: owner submitted the Play changes (closed testing
    119, new icon and feature graphic) and filled copyright and review
    contact. Claude set the App Store price to Free, availability to all
    175 countries, and the privacy policy URL. Game Center stays off (the
    box had been ticked by mistake). Claude's permission checks block it
    from answering Apple's declarations, so the owner does Content Rights
    (yes: third-party content with rights; the flag art is from the MIT
    country_flags package and the fonts are OFL), the age rating (all
    "None", 4+), App Privacy ("No, we do not collect data", then Publish),
    then Add for Review and Submit.
  - 2026-12-06: the submit step was blocked by China mainland ("proof of a
    completed Security Assessment and a report"). Removed China mainland under
    Pricing and Availability → App Availability → Manage Availability, so the
    app is now in 174 countries. Do the same for future apps unless they get
    that paperwork.
  - 2026-12-06: owner submitted iOS 1.0 (build 119). App Store status:
    **Waiting for Review**. Play: Flags of the World is in closed testing and
    the latest update (build 119, new icon and feature graphic) is published;
    nothing in production yet. China mainland banners (Security Assessment,
    AIGC declaration) only matter if we re-add China.
- **Part B, Say the Alphabet update to the stores (2026-12-06, owner asked
  to update the stores and make new builds).** Owner decisions earlier the
  same day: name **Say the Alphabet**, the Field Notes look (commits
  `a6c86f9`, `60d2e9c`).
  - Version **2.0.0**. New telegram-slip icon drawn in code
    (`apps/nato_alphabet/assets/icon/source/make_icon.py`), with an adaptive
    foreground and a monochrome layer. Store copy in
    `docs/nato_alphabet/STORE-LISTING.md` (the iOS file was folded into it).
    Feature graphic, 512 icon and 7 screenshots per slot in
    `docs/nato_alphabet/store_assets/`, taken on the Tablet_10inch emulator
    as for Flags (phone 1080×2400 at density 420, 7"/10" 1440×2560 at 320,
    iPhone 1206×2622 at 480, iPad 2064×2752 at 320).
  - Play upload key reset: still only "We've received a request" (4 Dec);
    the App signing page shows no upload key section while it is pending.
    Android builds wait for approval.
  - Play: default listing renamed "Say the Alphabet: NATO Code", new short
    and full description, new icon and feature graphic, saved as a draft.
    Screenshots still to swap.
  - App Store: version 2.0.0 created (Prepare for Submission). App
    Information: name "Say the Alphabet: NATO Code" (saved, so Apple
    accepted it) and subtitle "NATO phonetic alphabet trainer". Typing into
    the version page's text areas froze the Chrome tab twice (likely a
    dialog); promotional text typed, the rest still to fill.
  - iOS build: the first 2.0.0 run failed with "The sandbox is not in sync
    with the Podfile.lock"; removing the tracked `ios/Podfile` (`faa9bd5`,
    every plugin is a Swift package) fixed it. Run 47622671975 uploaded
    build **130** (2.0.0); only warning is the iOS 27 SDK rule from April
    2027.
  - App Store 2.0.0 page complete (2026-12-06, fresh tab, text typed a
    paragraph at a time with Enter pressed separately: no freeze):
    promotional text, description, What's New, keywords, review notes,
    build 130 attached, **manual release**, 7 iPhone (1206×2622) and 7 iPad
    13" screenshots. Saved and checked after a reload. Not submitted.
  - China mainland: removed with the owner's OK (2026-12-06); 174
    countries, China "Processing to Not Available" (takes up to 24 hours).
  - Store name: the owner wants just **"Say the Alphabet"** (2026-12-06).
    Changed on App Store Connect (App Information, saved, checked after a
    reload) and in the Play listing draft (saved, checked after a reload).
    Play warned that "No ads." in the short description may stop it
    promoting the app; reworded (owner OK) to "Learn the NATO phonetic
    alphabet with flashcards, words and your own voice." and the warning
    went away.
  - Play upload key reset: done with no second email. The 4 Dec email said
    the new key becomes valid on 6 Dec 07:22 UTC; Play sends nothing more,
    and the App signing page still shows no upload key section. The local
    `nato-upload-certificate.pem` matches the SHA-1 in that email, and the
    `NATO_KEYSTORE_*` secrets date from 4 Dec. Proof (2026-12-09): run
    48239222406 (app nato, platform android) built 2.0.0 and Play accepted
    the bundle on the internal track as a draft ("Successfully committed").
    Android builds work again.
  - Closed testing 2.0.0 (2026-12-09, owner OK): Play warned that build
    144 dropped 19 devices, because RECORD_AUDIO implies a required
    microphone. Fixed with `uses-feature android.hardware.microphone
    required="false"` (`1efbaff`); run 48240712517 built **146**, which
    keeps every device. Release "146 (2.0.0)" on Closed testing - Alpha,
    with the 2.0.0 release notes, sent for review from Publishing overview
    ("Changes in review"). Build 144 stays unused in the bundle library.
  - Play listing draft: 7 phone, 7 seven-inch and 7 ten-inch screenshots
    in order, old ones removed, saved and checked after a reload. Not sent
    for review. How: clear the slot with the X on the first item, open the
    slot's asset library, then upload one file at a time to the library's
    hidden file input (a multi-file upload attaches in random order);
    "Attach to listing" in the library's selection bar adds existing
    assets. Play reuses an existing asset when the bytes match.
  - 2.0.1 / 2.0.2 (2026-12-10): 2.0.0 closed testing was approved on
    9 Dec. 2.0.1 (`f01fa4a`, Android "Checking…" fix, build 156) was held
    as a draft so it could ship with the review fixes in 2.0.2 (`a9ce3e0`,
    run 48607150814, build **157**; the iOS job sat 15 min without a Mac
    runner and was re-run). Release "157 (2.0.2)" on Closed testing -
    Alpha plus the description fix (PRACTISE/practise to practice, "Say it
    out loud" to "Say it!") sent for review together ("Changes in review").
    App Store (2026-12-10): 2.0.0 was approved ("Ready for Distribution").
    Version 2.0.2 created with build 157, What's New, and the same
    description and review-notes fixes; saved and checked after a reload.
    Submitted to App Review (owner OK, "Waiting for Review"). Play approved
    the same day: 157 (2.0.2) is "Available to testers on Google Play".
- **Interval Timer, first store setup (2026-12-06).** Field Day redesign
  built in `a92270e`; name stays Interval Timer for now (owner).
  - Repo: release signing in `android/app/build.gradle.kts` (as Flags),
    `ITSAppUsesNonExemptEncryption = NO` and a Photos-add usage string in
    Info.plist, app key `timer` in `scripts/ci/app.sh`, `timer-v*` tags in
    `store-release.yml` (secrets `TIMER_KEYSTORE_BASE64`,
    `TIMER_KEYSTORE_PASSWORD`, `TIMER_KEY_ALIAS`), and
    `scripts/set-store-secrets.ps1 -TimerOnly`. Privacy page lists the app.
  - Copy and screenshots: `docs/interval_timer/STORE-LISTING.md` and
    `docs/interval_timer/store_assets/screenshots/` (7 per slot, from
    `apps/interval_timer/integration_test/screenshots_test.dart`, which sets
    the workout clock through `runClockProvider`).
  - Apple Developer: App ID "Interval Timer", `com.foreverfree.intervalTimer`,
    no capabilities.
  - App Store Connect: **"Forever Free Interval Timer"**, Apple ID
    `6843713339`, SKU `intervaltimer-ios`, English (U.S.) (Full Access could
    not be saved, as before). Subtitle, Health & Fitness / Utilities, price
    Free, 174 countries (China mainland off), privacy policy URL, and the 1.0
    page's promotional text, description, keywords, support URL, review
    notes, no sign-in, manual release. Typing the description took over 30
    seconds and timed out the Chrome tool, but it finished and saved.
  - Icon and keystore done 2026-12-07: owner's ChatGPT art in
    `apps/interval_timer/assets/icon/source/` (`make_icons.py` builds the
    1024 icon, adaptive foreground and monochrome layer); store graphics in
    `556255e`. Owner set the three `TIMER_*` secrets.
  - Play Console: app id `4976157527270223020`. Service account given access
    (view, draft apps, release to production, testing tracks, manage testing
    tracks). Default store listing (name, descriptions, icon, feature graphic,
    7 phone + 7 seven-inch + 7 ten-inch screenshots) and store settings
    (Health & Fitness, email, https website) saved. App content: privacy
    policy, no ads, no restricted access, no advertising ID, not a government
    app, no financial features, health "Activity and fitness" (there is no
    "none" option), data safety "collects/shares nothing" saved as a draft
    (it cannot be submitted before target audience). Internal testing testers:
    "Tiki Torch internal".
  - `timer-v1.0.0` (build 132, `556255e`) pushed 2026-12-07 with the owner's
    OK: run 47742611131 green; Play internal testing has draft release 1.0.0;
    the iOS upload was accepted (warning 90725: iOS 27 SDK required from
    April 2027).
  - Waiting on the owner: Play content rating (IARC) and target audience, then submit
    data safety; App Store Connect copyright, review contact, Content Rights,
    age rating, App Privacy. App Store Connect screenshots (7 iPhone 6.3",
    7 iPad 13") uploaded; build 132 attached to 1.0 and saved. Health &
    Fitness apps also get App Compliance → "Regulated Medical Device" (owner
    declares it is not one); the China mainland rows there can stay, since
    China is excluded.
  - 2026-12-07: owner filled the App Store declarations and submitted; iOS
    1.0 is Waiting for Review (App Store name now shows "Free Interval
    Timer"). Play: owner did content rating (all lowest, ESRB E), target
    audience 13+ and data safety. Play's target audience page shows a stale
    "rating is Teen or higher" note until it is reloaded after IARC. Still
    open on Play: the default store listing was only a draft, and its new
    Review step needs the owner's AI asset declaration, then Save; the
    internal 1.0.0 release (notes added) waits on the owner's "Save and
    publish"; then "Send app for review" in Publishing overview.
  - Later 2026-12-07: owner did the listing and internal release and sent
    them for review. Claude set up Closed testing - Alpha: every country
    except China (plus "rest of world"), testers "Forever Free testers",
    "reda fiverr", "Tiki Torch internal", feedback makeitforeverfree@gmail.com,
    release 132 (1.0.0) with notes, saved to Publishing overview ("Submit 7
    changes for review" is the owner's click). Then recruit 12+ opted-in
    testers for 14 days before applying for production.
  - 2026-12-07: Apple rejected iOS 1.0 (132) under Guideline 2.1
    "Information Needed": a screen recording on a physical device starting
    at launch, plus purpose/audience, setup steps, external services,
    regional differences, regulated/third-party material, IAP. Answers
    drafted in `docs/interval_timer/APP-REVIEW-REPLY.md` and saved in the
    1.0 App Review Notes (Apple asks for both). Owner records the video,
    replies with it attached, then resubmits. Expect this for future apps:
    have the recording and answers ready before the first submission.
- **2026-12-07 review of all five apps.**
  - **Apple's new age-rating questions** (Shared Location, Dating and Relationships) are already answered No for all five apps, so the Jan 15 notice needs nothing more. Checked in each questionnaire: Save was disabled because nothing had changed.
    - Ratings: 4+ for Say the Alphabet, Interval Timer, Flags and Tiki Torch; 13+ for Tiki Passport.
  - **Play trader status** is already declared: Non-trader.
  - **Flags iOS 1.0 rejected under 2.1 (Information Needed).** Apple wanted a screen recording from a physical device. The owner sent one and resubmitted, along with Interval Timer and Tiki Torch, on 2026-12-10. All three are waiting for review.
  - **Tiki Torch** has app code changes since store build 162 (account progress, tutorial, party invite). Build them after 1.0 is approved.
- **Flags of the World 1.0.1 (2026-12-10, owner asked for new builds).** Wife's feedback fixes (`db251d9`), with American spelling in all apps (`0d644d0`, `0d7d98c`).
  - The `flags-v1.0.1` tag ran 48482876239, which built **150** for both stores. iOS 150 is on TestFlight, not attached to any version.
  - Play: release "150 (1.0.1)" on Closed testing - Alpha (replaces 119, no devices dropped, with release notes). The listing's "recognise/colours" is fixed to American spelling. The owner sent both for review on 2026-12-10.
  - App Store: the owner sent the recording and resubmitted Flags, Interval Timer and Tiki Torch, which are now waiting for Apple review. Build 150 waits on TestFlight. Submit it as version 1.0.1 after 1.0 is approved.
  - 2026-12-10 status check (owner asked): Apple approved Flags 1.0, Interval Timer 1.0 and Tiki Passport 1.1.0; Tiki Torch 1.0 (171) still waits. Flags 1.0.1 created with build 150, What's New, and description/review notes in American spelling (recognize, colors, practice); submitted with the owner's OK ("Waiting for Review"). Tiki Torch Play: closed testing still had 162, so release "171 (1.0.0)" with notes was sent to Google for review (only warning: no deobfuscation file).
