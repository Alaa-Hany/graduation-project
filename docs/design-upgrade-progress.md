# Kinder World — design upgrade progress

Last updated: 2026-11-15. Read this first when resuming. The full audit and
plan (63 numbered items) is in `docs/design-upgrade-plan.md`.

## Where the work lives

- Branch: `design-upgrade`, created from `origin/main` (local `main` was 14
  commits behind).
- Location: a separate git worktree at
  `C:\Graduation Project\.claude\worktrees\design-upgrade`, so the backend
  session working in `C:\Graduation Project` is not disturbed.
- Flutter app only (`kinder_world_child_mode/`). `kinderbackend/` is untouched.
- Nothing pushed, nothing deployed.
- State at stop: `flutter analyze` clean, `flutter test` 629 passed.

## Rules agreed with the owner

- One screen at a time; `flutter analyze` + `flutter test` before each commit.
- App name: "Kinder World" in English, "عالم كيندر" in Arabic, everywhere.
- Mascot: the two kids in `assets/images/boy.png`. One pose only; motion is
  done in code. Collect a list of places that need extra poses.
- Layout: content is width-capped and centered on wide screens — forms 480,
  pages 720, dashboards 1120 (`AppBreakpoints` in `core/theme/app_tokens.dart`).
- Navigation: convert the 118 imperative `Navigator.push` spots to real
  go_router routes **screen by screen, together with each screen's redesign**
  (not all at once). Starts next session.
- After every 2–3 screens, open them in the browser pane in Arabic + dark, at
  desktop and phone width.
- No push, no deploy.

## Done (commits, oldest first)

| Commit | What |
|---|---|
| `aded20a` | Tokens (motion, breakpoints, child palette) + shared components: `KwMaxWidth`, `KwPressable`, `StickerCard`, `StickerButton`, `ChildSkyBackground`, `KwMascot`, `showKwCelebration` |
| `1188d90` | One Arabic app name in l10n and legal text |
| `b597d32` | Splash: white box behind wordmark removed, stray book moved, name localized |
| `ef96aa7` | Onboarding: sheet no longer covers the page title; sheet width capped |
| `de45856` | User-type screen: mascot child door, calm parent door |
| `3aafd0f` | Child login: sky background, mascot header, capped form width |
| `95b61b6` | Splash wordmark measured with app font (superseded by `f549f3c`) |
| `c28d994` | System back button works on every screen + 4 tests; parent-login back target fixed |
| `f549f3c` | Splash rainbow bounded to the text (correct in Arabic) |
| `2e054e4` | Onboarding: app illustrations instead of icon circles |
| `75c08a2` | Welcome: mascot hero, readable feature list, single scroll, capped width |
| `f350266` | Mascot: transparent margins cropped so the kids fill their space |
| `b221064` | Child login: back arrow inside the width-capped form |

| `a6967e4` | This progress file |
| `3cc7610` | Language selection: letter badges instead of flag emoji, mascot header, capped width |
| `c12eea9` | Parent login: quiet `AuthTopBar` instead of the tall gradient header, capped width |
| `1e43dbc` | Parent register: same quiet layout, history-aware back |
| `6b0e80e` | "or" divider localized |

| `f6f6ac3` | Register: "&" in the terms sentence localized |
| `7b4f7ea` | Verify email: fully translated (was hardcoded English), quiet auth layout |
| `59e4f8b` | Forgot / reset password screens (parent and child): width capped at 560 |
| `d52e44e` | Parent PIN: keypad width capped at 420 |
| `493f23d` | Child home: sky background, localized greeting, mascot in hero, top bar reduced to the sound switch; levels page is now the route `/child/home/levels` |
| `323232c` | Lesson and quiz: `showKwCelebration` on quiz completion and on a lesson with no quiz; quiz progress counts answered questions; answer colors adapt to dark mode |
| `03e12ed` | Parent dashboard: children section first, activity sections only when a child exists, width capped at 1120 |
| `b9407ff` | Plan card removed from controls, child management, notifications and reports (dashboard only) |
| `19d9749` | Theme: component text styles (buttons, inputs, chips) now carry the Cairo family; Arabic labels on OutlinedButton/TextButton were rendering as empty boxes on the web |
| (2026-11-13) | Child management + parent child profile: picture password hidden behind a "show" button (`PicturePasswordReveal`), copy-ID and delete moved into a ⋮ menu, reports is a labelled button, mood emoji removed, locked avatars removed from the add-child form, both pages width-capped at 720, profile header card full width |
| `4da9c73` | Add-child form: age is a labelled dropdown and is required, avatar and picture tiles fill the form four per row, Cancel and Add share one row, the dialog cannot be dismissed while saving |
| `ad93a12` | Reports: trend chart on a baseline with weekday/month labels, date range and values (year view sums by month), width capped at 720, four stat cards in one row when there is room, unknown content types left out instead of "Not available", AI Buddy counters named, `general_help` style ids in the server summary shown as words |
| (2026-11-14) | Fonts: Cairo Medium/SemiBold/ExtraBold and Baloo Bhaijaan 2 (400–800) added to `fonts/` with their OFL texts. The Cairo weights are registered in `pubspec.yaml`; Baloo is registered with Bold and ExtraBold only (the web build loads every registered font at startup); register another weight only in the commit that first uses it |
| `758db19` | Child mode headings use Baloo Bhaijaan 2 through `AppFonts.childHeading` (hero name, section headers) |
| `ad20f6a` | Child home: streak badge translated with Arabic plural forms, level stat shows the number only |
| `0b43f76` | Learn main page: own title instead of the repeated greeting, sky background, category cards tinted until the picture loads and card-sized on wide screens, lighter entry motion that respects reduce-motion |
| `9c62058` | Learn category pages (educational, behavioral, skillful, entertaining): shared `_LearnAxisScaffold` (back button, category name, one line), greeting header removed, picture cards reuse `_LearnCategoryCard`, skill rows follow the reading direction and cap very large text. Not seen by eye yet (the preview would not draw while the app window was minimized); covered by `test/learn_axis_screens_design_test.dart` |
| (2026-11-15) | Learn list pages (subject, skill detail, behavioural method, entertainment detail, CMS category): one shared `_LearnPageHeader` (same back button and title everywhere, items 23 and 42) on the sky background via `_LearnSkyPage`; greeting header and per-screen AppBars removed; level chips follow the reading direction; games banner no longer white in dark mode. Not seen by eye; covered by `test/learn_list_screens_header_test.dart`. Still with the old header: level grids, skill video, lesson detail, lesson quiz, CMS quiz, coloring gallery |
| `a37444c` | Learn picture cards: overlay starts lower (no grey haze), title shadow; subject and skill pages use the shared search field; game cards reuse the learn picture card |
| (2026-11-15) | Rest of Learn: lesson detail, lesson quiz, CMS quiz, skill video, CMS text page, game frame (`_GameScaffold`) and level grids (`_LevelGridShell`) use `_LearnPageHeader` on the sky background. Two overflowing titles ("ready for a fun quiz", "let's create") now wrap, the video placeholder is full width, the lesson quiz title is translated, the game banner no longer repeats the title or stays white in dark mode. Seen by eye (phone, Arabic, light): lesson detail, lesson quiz, skill video. Not seen: games, level grids, CMS quiz. Coloring gallery and its video page still have the old header (separate library, item 21) |
| (2026-11-15) | Coloring gallery (item 21): the page header moved to a public `ChildPageHeader` in `kw_components.dart` (learn pages use it too); gallery and its video page use it on the sky background, so the fixed light gradient is gone; coloring cards are dark in dark mode and their corners and arrow follow the reading direction. Seen by eye: gallery, phone, Arabic, light and dark. Not seen: the videos tab, the coloring video page, the coloring canvas itself (not changed) |
| (2026-11-15) | Reward store (items 31-33): sky background and the shared `ChildPageHeader`, so the store has a back button; coin balance is a dark number on a card with a drawn coin (was yellow on orange); the "All" filter has an icon instead of "?"; sticker and theme filters no longer share one emoji; cards follow light/dark, more columns on wide screens, no endless shimmer; a second tap during a purchase no longer spends coins twice. Seen by eye: phone, Arabic, light. Not seen: dark mode, desktop width, the state after buying (covered by tests only) |
| `5d8fc07` | `ChildSkyPage` in `kw_components.dart` is the one frame (sky, safe area, 720 cap) for Learn, coloring and the store; `_LearnSkyPage` removed. Store buttons pick white or near-black text by contrast (light blue, pink, orange were faint); cards read the item kind to screen readers. Child home: XP beside the level bar is white on the blue hero; Arabic streak line "N أيام متتالية، واصل!" with the right plural. Seen by eye (Arabic): store phone dark, desktop light and dark, after buying; child home phone light and dark, desktop light |
| (2026-11-15) | Achievements (items 34, 35): `ChildSkyPage` + `ChildPageHeader` (back button), level card with progress and XP to the next level, three labelled numbers (XP, achievements, badges) instead of "Lv 3" / "5d", streak card, badges wrap three or more per row with two-line names, achievements one column on a phone and two on wide screens, locked items readable (no opacity), unlock date "2 نوفمبر 2026" (Western digits, no weekday). An empty saved badge list shows the whole set locked. Seen by eye: phone and 1280, Arabic, light and dark. `test/achievements_design_test.dart` |

Plan items closed: 1, 13, 15, 16, 17, 18, 19, 20, 24, 26, 27, 28, 37, 38, 53, 55, 56, 57, 59, 61, 63, 68;
partly 2, 3, 5, 54, 58, 60, and the "plan card repeated" finding.

## Local preview with fake data

`lib/main_preview.dart` is an untracked harness (listed in
`.git/info/exclude`, never commit it). It overrides storage, the children
cache, the plan, the child repository, the report service and the AI Buddy
service with fakes, and routes child management, the child profile and
reports. Run it from `kinder_world_child_mode/`:

    flutter run -d web-server --web-port 8123 --web-hostname localhost -t lib/main_preview.dart --no-pub

then open `http://localhost:8123/` (`#/parent/reports` for reports). Add
`--dart-define=PREVIEW_LANG=ar` or `--dart-define=PREVIEW_DARK=true` for
Arabic or dark. Code changes need a restart. "After" screenshots go to
`docs/design-upgrade-after/` (ignored by git).

"Before" screenshots of the signed-in screens (parent, child, admin; English,
light) were taken from the live site on 2026-11-13 and are in
`docs/design-upgrade-before/` — untracked on purpose, they show account emails.
Screenshots without a visible app window: build the preview once
(`flutter build web -t lib/main_preview.dart --dart-define=PREVIEW_LANG=ar`),
serve the output folder with any static server, and capture with headless
Chrome over DevTools after a ~10 s wait (`--screenshot` alone fires before
Flutter draws). `?dark=1` before the `#` switches the preview to dark
(`main_preview.dart` only, never committed).

## Verified by eye vs not

- Seen in the browser (Arabic, dark, phone and 1280 wide): splash (Arabic,
  light only — it has one look), onboarding, welcome, user type, child login.
- **Not seen after the last two commits** (`f350266`, `b221064`): the mascot
  crop and the moved back arrow passed analyze and tests but were not opened
  in the browser. Check these first next session; the crop alignment
  (`Alignment(-0.235, -0.163)`, factors 0.898 x 0.72 in `KwMascot`) is computed
  from the measured visible box x 50..950, y 190..1276 of the 1024x1536 image.
- Back button: verified by widget tests (same event Android sends) and by
  browser back on routed screens. **Not run on an Android emulator** — none is
  installed (`flutter emulators` → "No emulators available").

## Not verified by eye (2026-11-13)

- Child management, the parent child profile, the add-child form and reports
  **were seen** in the local preview with fake data (English, light, 1280 and
  390 wide). Not seen in Arabic or dark, and not against the real backend.
- Child home, lesson/quiz celebration and the parent dashboard changed in
  code and pass analyze + tests, but were **not seen running**: they need a
  signed-in session, the local build has no backend (API_BASE_URL is empty
  locally), and passwords must not be typed into the live site. Options: the
  owner signs in on a build of this branch, or a screenshot test harness with
  fake data is written.
- Seen in the browser on 2026-11-13 (Arabic, dark): register at 390px wide,
  verify email, parent forgot password, child forgot password. Not seen:
  reset password screens (need a token) and the parent PIN (needs a session).

## Next, in order

1. Done 2026-11-12: mascot crop and back arrow confirmed in the browser
   (Arabic, dark, phone width).
2. Done: language selection, parent login, parent register. Still to do in
   this group, with the same `AuthTopBar` layout: parent forgot password,
   reset password, verify email, child forgot password, parent PIN, admin
   login. None of these files use `Navigator.push`.
3. Done in code: child home, lesson + quiz celebration, parent dashboard
   order. Remaining pushes in `child_home_screen.dart`: none.
4. Done: child management and child profile (15, 16, 18), the add-child
   form (19), reports (17, 68), font files. Next: apply Baloo Bhaijaan 2 to
   child-mode headings as each child screen is redesigned (step 5), so every
   change gets its own "after" screenshot.
5. Rest of child mode: learn (22, 23, 42), coloring (21), store (31–33),
   achievements (34, 35), AI buddy (36), profile (40, 41), explore (43).
6. Rest of parent mode: plans (7–10), controls (6), safety (14), language
   (12), desktop layout with side navigation (2).
7. Admin (45–52).
8. System pages, page transitions, `Hero`, reduce-motion pass, sounds.

Each step: redesign, convert that screen's pushes to routes, analyze, test,
commit, then show in the browser.

## Open decisions (need the owner)

- **Sounds**: approved by the owner on 2026-11-20 (five short sounds for
  child mode). Still to pick: the files, from a free source with a clear
  licence (CC0); list them before downloading.
- **Lesson "I finished" button** stays active after finishing and without
  watching the video (item 25). Logic change, not approved. Code check
  (2026-11-20): XP is already given once only (`_rewardGranted` + the
  activity id), so a second press only scrolls to the quiz. Small fix:
  after the first press, relabel it ("إلى الاختبار" / "تم ✓"). Bigger
  fix: unlock it only after watching, which needs the player's end event
  (the mobile player file is on the ask-first list).
- **YouTube embed** in lessons (item 30): decided 2026-11-20 — the videos
  are the project's own channel, so the embed stays as it is.
- **Learning map**: can be drawn as a new view of the same lessons; unlocking
  lessons in sequence would be new logic.
- **Android emulator**: creating one needs a multi-GB system image download.
- **Extra mascot poses** would help in: child login (real wave), celebration
  (jump or clap), error / no-internet pages (confused or sad), empty states
  (pointing at a button).

## Known issues

- 118 `Navigator.push` / `MaterialPageRoute` uses in 23 files do not change
  the browser URL, so refresh and browser back misbehave inside parent and
  child mode. Largest: `learn_support_screens.dart` (24),
  `parent_settings_screen.dart` (15), `child_profile_support_screens.dart`
  (14), `child_profile_overview_screen.dart` (10).
- Hardcoded colors remain in most child-mode files (221 `Color(0x…)`, 434
  `Colors.x`/`AppColors`); only the screens listed under "Done" are cleaned.
- The project already had `AppSpacing` / `AppRadius` in
  `core/constants/app_constants.dart`; the new code reuses them. Do not add a
  second scale.
- Line endings are mixed in the repo (some files CRLF, some LF,
  `core.autocrlf=false`). Keep each file's existing ending; do not run
  `dart format` on whole folders (it rewrote 25 unrelated files once and had
  to be reverted).
- The Bash tool is blocked in this setup by a hook that rewrites commands;
  PowerShell works.
- Local preview: the preview tool now reads the main checkout's
  `.claude/launch.json` (another session's), so start the server by hand from
  `kinder_world_child_mode`: `flutter run -d web-server --web-port 8123
  --web-hostname localhost` in the background, then open
  `http://localhost:8123`. Stop it with
  `Stop-Process` on the owner of port 8123. It needs a restart to pick up
  code changes and about 90 seconds to compile; a blank page with a
  `main.dart.js` MIME error means it is still compiling. Dark mode locally:
  `localStorage.setItem('flutter.theme_mode','2')`.
- `ChildPageHeader`'s back arrow (approved by the owner 2026-11-15): pops
  when a page is under it, otherwise uses `context.appBack()`, so
  `/child/achievements` and `/child/store` opened by URL or refresh go to
  `/child/profile` instead of doing nothing. Seen in the browser; covered by
  `test/child_page_header_back_test.dart`. The shared
  `onColor` (`theme_extensions.dart`) still favours white on light fills on
  other screens; the store has its own contrast helper. Child home: the mood
  card is narrower than the cards around it and its labels are tiny. Keyboard
  access fixed in `16bd597` (`KwPressable` / `StickerCard` take focus and
  open on Enter/Space; seen in the browser: Tab then Enter opens a Learn
  category).
- Learn sub-screens (subject, skill, lesson, quiz), 2026-11-16: dark cards
  use the child palette instead of the parent theme's teal; lesson and video
  thumbnails round on the start side, so the corners are right in Arabic.
  Deep accents (indigo, violet) are lightened on dark cards
  (`_accentOnCard`). Empty lists show the mascot (`_LearnEmptyState`). The
  built-in lesson quiz has Arabic text (`question_ar` / `options_ar`), and its
  answers are 104px tall (scaled with the system text size) instead of
  stretching on desktop. Covered by `test/learn_sub_screens_design_test.dart`.
  Left for later: `_accentOnCard` should move into `ChildPalette` once the
  games and profile need it.
- Games (memory and puzzle), 2026-11-16:
  - The memory game was a black-and-gold page inside the light app. It now
    uses the shared game frame (`_GameScaffold` on `ChildSkyPage`) with
    sticker cards and violet card backs; the game logic is unchanged.
  - The two games no longer share one photo on the Games page: each has a
    cover drawn in code (`_GameCoverArt`). The intro text has no English
    names.
  - Picture puzzle stats showed "x", "/" and empty values; the grid, score,
    placed and moves numbers are back.
  - The level grid is in Arabic, readable in dark mode, and shows the level
    number on locked tiles. Puzzle hub cards use dark ink on yellow/pink, and
    the shuffle board follows the theme.
  - Covered by `test/games_design_test.dart`.
  - Decided by the owner (2026-11-16): child-facing Arabic uses the
    masculine form. The puzzle and arcade game texts were switched from the
    feminine; new child screens follow the same rule.
- Child profile (`/child/profile`, `ChildProfileOverviewScreen`), 2026-11-16:
  - `ChildSkyPage` + `ChildPageHeader` instead of the plain AppBar page; all
    cards are sticker cards and follow light/dark.
  - Avatar in a violet ring with the level pill under it (centred, so it is
    right in Arabic); "customize" is a `StickerButton`.
  - Level card like the achievements page: XP inside the level, bar, and
    "N XP to level M" in Arabic (the old bar said "XP to next level" in
    English). The XP tile shows total XP, the same number as achievements
    (it showed XP inside the level before).
  - Three numbers in one row on a phone (they wrapped 2 + 1). Goal counts
    are laid out left to right so "6 / 10" is not flipped in Arabic.
  - The interests card is left out when there are none (it said "no recent
    activities"). Achievements, store, levels and settings are four big
    coloured tiles, two per row on a phone and four on wide screens; the
    way each one opens is unchanged (`context.push` / `Navigator.push`).
  - No child: mascot and a login `StickerButton` on the sky page.
  - Seen by eye: phone 390 and 1280, Arabic, light and dark.
    `test/child_profile_design_test.dart`.
  - The owner approved (2026-11-16) showing total XP in the XP tile and
    hiding the interests card when it is empty.
  - **Can be deleted later:** the `ChildProfileScreen` class in
    `child_profile_screen.dart` is not routed anywhere. Only the file's
    `part` files (levels, settings, avatar picker) are used, so delete the
    class and the hero/stats/progress/interests/achievements/levels/
    equipped-items/action-button widgets in
    `widgets/child_profile_sections.dart`, keep the library file for its
    parts. Kept for now on the owner's request.
- Keyboard on the Learn category cards, 2026-11-16: the focus ring on
  `KwPressable` / `StickerCard` was a thin primary-blue line that was hard to
  see on the pictures. It is now two-tone (dark outside, white inside),
  drawn inside the card so a grid edge cannot clip it. Tab order on the
  Learn page (search field, then the cards in reading order) and Enter /
  Space were already right; now covered by `test/learn_keyboard_test.dart`.
  Checked in the browser pane with focus logging: search → السلوكي →
  التعليمي → المهاري → الترفيهي. Seen only in the pane: right after Tab
  leaves the search field, the screen sometimes does not redraw until the
  next key (focus is already on the first card). The owner checked with a
  real keyboard (2026-11-16): the ring shows on السلوكي straight away, so
  this is the pane's synthetic keys, not the app.
- Subject path page (`/child/learn/subject/:subject`, `SubjectScreen`),
  2026-11-16: `ChildSkyPage` + `ChildPageHeader` instead of the AppBar;
  subject banner is a coloured sticker card with the path progress
  ("1 / 3" kept left to right); lesson cards are sticker cards with the
  keyboard ring; "min" and "XP" come from l10n (`minutesShort`,
  `gamificationXpReward`); the locked-lesson line says "أكمل درس … أولًا"
  (new key `lessonNeedsFirst`) instead of "ماذا يحدث بعد ذلك؟: …". Empty
  list shows the mascot and "لا توجد دروس".
  - Found while doing it: nothing in the app links to this page (URL
    only), and `lessonsForSubject()` in `lesson_catalog.dart` always
    returns an empty list, so the page always shows "no lessons". Lesson
    cards are styled but cannot be seen until that changes (a logic
    decision for the owner). The catalog titles are English only.
  - Owner's decision (2026-11-16): keep the page hidden and do not bring
    back the English demo lessons. It waits for real Arabic lessons
    before it is linked from the app.
  - Seen by eye: phone 390 and 1280, Arabic, light and dark.
    `test/subject_screen_design_test.dart`.
- Lesson steps (`/child/learn/lesson/:lessonId`, `LessonFlowScreen`),
  2026-11-16: sky page; the top bar is a close button, a green progress
  bar and "1 / 5" (left to right). Each step ends with one big sticker
  button at the bottom (ابدأ التعلّم! / التالي / متابعة) instead of the small
  Next / Finish in the top bar. Intro shows minutes, XP and difficulty from
  l10n ("15 د", "مبتدئ") instead of "15 min" / "beginner". Results use the
  mascot. Answers are sticker cards.
  - Fixed while doing it: the bar opened full and then showed 8% on step
    one (the easing curve was applied twice). It now opens at 1 / 5 and
    moves one step at a time.
  - Left as is (logic, for the owner): the quiz is a placeholder (answer B
    is always picked, taps do nothing); the results card always shows
    "3/3" and "5 أيام".
  - Seen by eye: phone 390 and 1280, Arabic, light and dark, all five
    steps. `test/lesson_flow_design_test.dart`; the smoke test now taps
    the new bottom buttons.
- Coloring page (`ColoringPageScreen`, opened from the coloring gallery),
  2026-11-16: sky page and the shared header instead of the AppBar and the
  old yellow gradient; the drawing sits on a white sticker card (white in
  dark mode too, it is the paper). All 17 colours show at once (three rows
  on a phone, two on a wide screen) instead of a sideways-scrolling strip.
  The chosen colour has a ring and a tick (the old white ring was invisible
  on the white strip). Undo / redo / reset / eraser are four sticker
  buttons; the eraser turns yellow when picked. The "تلوين رائع!" dialog
  uses the mascot and readable text in dark mode (it was dark blue on a
  dark dialog).
  - Fixed while doing it: the gallery card said "صفحة تلوين 2" but the page
    header said "Coloring Page 2" in English. The gallery now passes the
    Arabic name as `displayTitle`; the English `title` saved with the
    progress record is unchanged.
  - Garbled Arabic comments (mojibake) in the SVG outline code were
    replaced with English comments; no code change there.
  - Seen by eye: phone 390 and 1280, Arabic, light and dark, plus the phone
    after colouring a few shapes. `test/coloring_page_design_test.dart`.
- Arcade games (`_FunArcadeGameScreen` in `arcade_fun_games.dart`: stars,
  animal, balloons, turtle, paint, fish), 2026-11-16: the hero card that
  repeated the game name and the how-to line is gone (the shared header and
  the card under it already show both). Levels are five sticker tiles in
  one row ("1" … "5", lock on the locked ones, the current one in the
  game's colour) instead of "L1" chips; screen readers hear "المستوى 2،
  مقفول". Reset is a round button next to the title; Jump is a sticker
  button; the play area sits on a sticker card. The win / lose dialog uses
  the mascot, theme colours and a sticker button.
  - Fixed while doing it: the lose text said "أعيدي المحاولة" (feminine);
    now "أعد المحاولة".
  - Found while doing it: nothing in the app opened these games (the games
    page listed only puzzle and memory). The owner asked (2026-11-16) for
    them to show: the games page now lists all six arcade games after
    puzzle and memory, each with a drawn cover (its play-area colours and
    icon), and fish feeding got its missing case. The page intro mentions
    them. Game names on that page now follow the app language instead of
    the phone's.
  - Also seen (logic, left as is): in Turtle Run a mistake is counted on
    every tick while the obstacle passes, so a round can be lost in a few
    seconds; the runner is a bug icon, not a turtle.
  - Seen by eye: phone 390 and 1280, Arabic, light and dark (stars and
    turtle; the lose dialog shows in the turtle shots).
    `test/arcade_games_design_test.dart`.
- Add-child form, rest (2026-11-16): picked pictures show their place
  (1, 2, 3) in a small badge, since the picture password is the pictures
  in order; the picked avatar shows a tick. Tiles are buttons for screen
  readers with a name and picked state ("صورة 3، رقم 1 من 3", new keys
  `picturePasswordTile` / `picturePasswordTilePicked`). The child
  management page's feature list wraps long lines instead of running off
  a phone screen. Saving, validation and the request are unchanged.
  - Seen by eye: phone 390 and 1280, Arabic, light and dark, with three
    pictures picked on the phone. `test/add_child_form_test.dart`.
  - Corrected 2026-11-16: an earlier note here said the child management
    back arrow points left in Arabic. Checked again in the screenshots: it
    points right (the right way for Arabic). No change needed.
- Reports, Arabic and dark pass (2026-11-16): screen time uses the app
  language ("1 س", "45 د", "1 س 30 د"; new key `hoursShort`) instead of
  "1h"/"45m". The learning progress card shows only the completion rate,
  large, beside its bar (activities and active days were repeated from the
  stat cards). Each recent activity has its score in a chip at the end of
  the row (green from 70%, amber below). AI Buddy pills wrap a long label
  instead of overflowing a narrow phone. Data and loading are unchanged.
  - Seen by eye: phone 390 and 1280, Arabic, light and dark.
    `test/reports_screen_design_test.dart`.
  - Seen, not changed: the AI Buddy summary is the server's text (English
    in the preview data); activity titles come from the content itself.
- Parental controls (`/parent/controls`, 2026-11-17): the sleep mode switch
  has a white knob on the coloured track (the knob was the track's own
  colour, so on and off looked alike). Each row has a round icon, rows are
  split by lines, and the times are tinted pills with a clock ("20:00" kept
  left to right). On a locked plan only the controls are dimmed; the
  heading and the upgrade box stay at full strength. Width capped at 720;
  the loading bar keeps its space so the page does not jump. Loading and
  saving are unchanged.
  - Seen by eye: phone 390 and 1280, Arabic, light and dark, on the paid
    and the free plan. `test/parental_controls_design_test.dart`.
  - Seen, not changed (logic): on a locked plan the dimmed switch and times
    can still be changed and saved.
- Safety dashboard (`/parent/safety-dashboard`, 2026-11-17): width capped
  at 720; the four stat cards are two per row on a phone and one row of
  four when there is room (they were sized from the window, so on a
  computer they were huge). Times read in the app language: "45 د",
  "5 س 40 د", "45 دقيقة اليوم", "2 س يوميًا" (new key `hoursPerDayShort`)
  instead of "45", "5h 40m", "45 min", "2h/day". Alerts no longer show
  their internal type id ("SCREEN TIME LIMIT"); the alert title leads.
  Quick actions are a list of rows with an icon and a chevron instead of
  five solid blue buttons. Loading and links are unchanged.
  - Seen by eye: phone 390 and 1280, Arabic, light and dark.
    `test/safety_dashboard_design_test.dart`.
  - Seen, not changed: the bedtime is shown as the server sends it
    ("8:00 PM" by default, now kept left to right).
- Parent notifications (`/parent/notifications`, 2026-11-17): times are
  counted the Arabic way ("منذ 25 دقيقة", "منذ ساعتين", "أمس",
  "منذ 3 أيام"; new keys `minutesAgoCount`, `hoursAgoCount`) instead of
  "min 25" and "1 أيام مضت". `daysAgoCount` now uses Arabic counted forms
  too ("منذ يومين" instead of "منذ 2 يوم"), which also shows on the child
  home's recent days. Cards are calmer: no drop shadow, unread ones have a
  light tint, a coloured edge, a bold title and the time plus a dot in
  the primary colour at the top. "Mark all read" has an icon and shows
  only while something is unread. Width capped at 720. Loading and
  marking read are unchanged.
  - Seen by eye: phone 390 and 1280, Arabic, light and dark, on the paid
    and the free plan. `test/parent_notifications_design_test.dart`.
- Parent settings (`/parent/settings`, 2026-11-17): width capped at 720
  (the groups ran the full window on a computer). Section labels
  ("الحساب", "العائلة" …) are no longer letter-spaced in Arabic, which
  pulled the letters apart, and sit inset from the start edge; this is in
  the shared `ParentSettingsGroup`, so the accessibility settings page gets
  it too. The edit-profile button is a real button with a tooltip and a
  name for screen readers (it was a bare tap area). The version line is
  readable (it was at half the muted colour). Links and logout unchanged.
  - Seen by eye: phone 390 and 1280, Arabic, light and dark.
    `test/parent_settings_design_test.dart`.
- Subscription plans (`/parent/subscription`, 2026-11-17): width capped at
  720; the two plans sit side by side with their buttons lined up when
  there is room. On the free plan the raw status "free" is gone (the plan
  name already says مجاني; new status label 'free'). Locked features keep
  their own name with a lock and "متاح في الخطة المميزة" under it (two rows
  used to read only that line). The paid header uses a light reward tint
  (the light reward shade turned olive in dark mode). A successful payment
  is no longer repeated in a banner above the plan card; banners stay for
  pending, failed and other states. Plan features list advanced reports
  and AI insights as two lines instead of joining them with "&". The
  monthly/yearly switch is read out as buttons with a picked state.
  - Fixed while doing it: the plan button never showed its spinner while
    checkout opened (the screen stored 'checkout_<tier>' but the card
    looked for 'select_<tier>'). Checkout itself is unchanged.
  - Seen by eye: phone 390 and 1280, Arabic, light and dark, on the paid
    and the free plan. `test/subscription_design_test.dart`.
- Settings sub-pages (language, theme, about, help, privacy, profile,
  change password, contact us, accessibility; 2026-11-17): all capped at
  720 through a shared `parentSidePadding`, and the plain ones share
  `parentSubPageAppBar` (surface bar, bold title, thin line; back button
  untouched). Language rows are calm cards with a tick instead of a solid
  blue fill. About scrolls (its Spacer could run out of room) and lists
  the legal pages as settings rows. Help questions are bordered cards.
  Privacy switches sit in one card with icons, and its error state has a
  normal-size retry button. Profile shows the email as a locked row (the
  old read-only field built a new text controller on every rebuild).
  Password and contact fields are filled and rounded; a ticket shows its
  status once (in the chip), and ticket dates follow the app language.
  The accessibility preview card spoke English only ("Hello, Sara!"); it
  now uses four new l10n keys and greets a boy (عمر) in Arabic.
  - Seen by eye: phone 390 and 1280, Arabic, light and dark.
    `test/parent_language_theme_design_test.dart`,
    `test/parent_settings_subpages_design_test.dart`.
- Admin overview and sidebar (`/admin/dashboard`, 2026-11-20; plan items
  45, 51 and the role part of 48): the stat cards were sized from the full
  width while the page has 24 padding, so two never fitted on a row and
  everything stacked in one narrow column with half the page empty; they
  now sit four to a row on a computer and two on a phone. The welcome
  banner keeps only refresh and the admin's role; its section buttons and
  the sidebar's shortcut buttons repeated the menu. Section links became a
  grid without the numbers the stat cards already show (new key
  `adminDashboardSectionsTitle`). Roles read "المسؤول العام" instead of
  `super_admin` (shared `admin_labels.dart`). Content axes lead with the
  app-language name. Audit dates follow the app language and action keys
  read left to right. The permission list is folded. Sidebar logout is
  the last row of the list, so it no longer covers items, and the sidebar
  border is on the side facing the page in Arabic.
  - Still raw here: audit action keys (`user.disable`); they get names
    with the audit page.
  - Preview fakes: `main_preview.dart` answers the admin API paths for the
    overview, audit, support and categories, and signs in a fake admin.
  - Seen by eye: phone 390 and 1280, Arabic, light and dark.
    `test/admin_dashboard_design_test.dart`.
- Learning map, subject page and the video "I'm done" button (2026-11-21,
  owner's decisions of 2026-11-20):
  - The demo lessons are back (`lessonsForSubject`), so the subject page
    shows; English titles until real Arabic lessons replace them.
  - The educational subject page has a "خريطة التعلّم" card for math,
    science, English (→ reading), history and geography that opens
    `/child/learn/subject/<key>`.
  - Subject page lessons are a winding road with stops (done = tick and
    stars, now = sun ring + mascot, locked = lock). Unlocking is the
    existing prerequisite logic: a lesson opens once the one before it is
    done. New keys `learningMapTitle/Subtitle/Open`.
  - Video lessons: "I'm done" is shut for half the CMS video length (30 s
    when unknown), counted from opening the page since the players do not
    report playback; after the reward, with a quiz below, it reads "إلى
    الاختبار". New keys `videoWatchFirst`, `videoGoToQuiz`.
  - Seen by eye: phone 390 and 1280, Arabic, light and dark.
    `test/subject_screen_design_test.dart`, `test/video_done_button_test.dart`.
- Admin users list and user details (2026-11-21, plan items 46, 47, 48, 52):
  - The list drops the copied dashboard panel and the extra CMS call; the
    header has create and a "Refresh" button (it said "Retry"), the filter
    card holds search plus all / active / disabled chips.
  - Phone shows one card per user; wide shows a table capped at 1100 with
    avatar + name + email, plan pill, children count, status pill, "View"
    and one labelled "More" menu (edit, disable/enable, delete) instead of
    a row of bare icons. Plans read in the app language, not FREE/PREMIUM.
  - An empty search says "No users match these filters"; pagination stays
    when a later page comes back empty so the admin can go back.
  - Details: profile card (name first, email, status / plan / joined
    pills, reset password), four stat tiles, children chips, notifications
    and tickets with dates in the app language, two columns from 900 wide.
  - New: `admin_user_badges.dart`, `adminPlanLabel` / `adminDateLabel` in
    `admin_labels.dart` (the overview now uses it too), keys
    `adminUsersEmpty`, `adminUsersNoChildren`, `adminUsersJoined`.
  - Seen by eye: phone 390 and 1280, Arabic, light and dark.
    `test/admin_users_design_test.dart`.
- Admin children list and child details (2026-11-21):
  - The list follows the users list: capped at 1100, a filter card with
    parent id, age, all / active / disabled chips and one apply button.
    Phone shows one tappable card per child (name, parent, status and age
    pills); wide shows a table with parent name over e-mail, a status pill,
    "View" and one labelled "More" menu (edit, deactivate, delete).
  - Tapping a child now opens `/admin/children/<id>` (asked first; the route
    already existed but nothing linked to it).
  - Details: profile card (name, parent, status / age / birthday / joined /
    id pills), four stat tiles (days since created, chat sessions, messages,
    audit events), AI buddy card (parent summary, answered / redirected /
    refused counts, last chat, recent safety flags with readable topics,
    privacy note) and an activity card with readable actions. Dates read in
    the app language; no raw keys like `child.edit` or `personal_data`.
  - Data fix (Flutter only): the models read the shape the API really sends
    (`items`, `summary.audit_count`, `recent_activity`, `created_at`), so the
    activity and counts were always empty before. Old names still parse.
  - New: `admin_child_badges.dart`, 21 `adminChildren*` keys.
  - Seen by eye: phone 390 and 1280, Arabic, light and dark.
    `test/admin_children_design_test.dart`.
- Admin frame: the empty band above short pages on wide screens (2026-11-22):
  - The sidebar + page `Row` centred its children in the height, so any page
    shorter than the window sat in the middle (about 120 to 330 px of empty
    space above it, more on shorter pages). It now stretches, so every admin
    page starts right under the app bar. One line in
    `admin_dashboard_screen.dart`; a test in
    `test/admin_children_design_test.dart` fails without it.
  - Seen by eye: children and users at 1280, light and dark; the desktop
    "after" shots for both were retaken.
- Admin content (plan item 49, 2026-11-22):
  - Area cards now say what the numbers are ("6 categories • 84 items •
    12 quizzes", proper Arabic counted forms) instead of "6 / 84 / 12", show
    titles in the page language, and mark the chosen one with a tick.
  - Removed the duplicate add buttons, type buttons and filter chips above the
    tabs; each tab has one toolbar with a count and its own add button (content
    add opens a type menu). Refresh says "Refresh", not "Retry".
  - Category, content and quiz rows are cards with an icon, the localized
    title, a status pill and a labelled meta line; edit/publish/delete sit in
    one "More" menu. Empty tabs say so. The fixed 860/980 px tab height is gone,
    so the page scrolls as one. Page capped at 1100 px like users/children.
  - Fixed two filter dropdowns that overflowed with long labels.
  - Dialogs and the video player are untouched. Test:
    	est/admin_content_design_test.dart. Shots show the categories tab; the
    other two tabs are covered by the fit test.
- Admin analytics (plan items 50 and 46, 2026-11-22):
  - Chart axis no longer reads "...Nov": the server's English "Nov 16" labels
    are replaced by the day number from date, and the span ("16 – 22
    November") sits under the card title. Bars now spread across the card
    instead of bunching at one side; a month scrolls on a phone. Each day has
    a tooltip with its numbers.
  - Removed the repeated "Admin dashboard" quick-links/axes panel (item 46)
    from this page; the week/month switch moved into the header next to
    Refresh.
  - KPI cards: 2 per row on a phone (were 4 tall cards with empty space),
    4 on desktop. Plans read "Free"/"Premium", ticket statuses are pills
    ("Open", "In progress"); the garbled "آ·" separator is gone.
  - Usage left, subscriptions and tickets right from 900 px; page capped at
    1100 px. Test: 	est/admin_analytics_design_test.dart.
- Admin support (2026-11-22):
  - Removed the repeated "Admin dashboard" panel (item 46) and the content
    catalog request it needed; "Retry" is now "Refresh".
  - Ticket rows are cards with a two-line subject, status pill, category and
    requester, a preview, the message count and the date; the open one is
    outlined. On a phone, tapping a ticket scrolls to its details.
  - Details show labelled facts (requester name and email, assignee or "Not
    assigned yet", category, last update) instead of "Label: -" text; dates
    follow the page language instead of a fixed English format. Close is a
    red text button apart from Reply / Assign / Resolve.
  - The thread is chat bubbles: requester on the reading side, team on the
    other; a team reply without an email reads "Support team".
  - Empty list shows one empty state and no pager. Phone filters no longer
    overflow. Test: `test/admin_support_design_test.dart`.
- Admin subscriptions (2026-11-22):
  - "Retry" is now "Refresh". Page capped at 1100 px; list left and details
    right from 900 px; on a phone, tapping a row scrolls to its details.
  - Rows are cards with an initial, the name and email, the plan pill, a
    status pill ("Payment overdue", "Canceled", ...; none for free accounts)
    and the number of children.
  - Details: labelled facts (started, renews on / ends on, last payment,
    paid through, member since) instead of the English "Lifecycle" block and
    raw statuses; dates follow the page language. Override / Refund / Cancel
    sit right under the facts, Cancel as a red text button.
  - Enabled features are named ("Advanced reports"), not keys. History is
    "Subscription activity", "Billing" and "Payment attempts" with a count,
    readable event names ("Plan changed: Free → Premium", "By an admin"),
    amounts as $9.99, failed payments in red; one "No billing activity yet."
    when there is none. Test: `test/admin_subscriptions_design_test.dart`.
- Admin audit log (2026-11-22):
  - Every action key the API writes (46 of them: "user.disable",
    "content.publish", "admin_auth.login_failed", ...) reads as a sentence
    ("Disabled a user", "Failed sign-in"); entities read "User #42". Unknown
    keys still show as they are. "Retry" is now "Refresh".
  - The action filter is a list of those names instead of a free text box
    (the API matches the key exactly, so typed text rarely matched). A
    "Clear" button appears once any filter is set.
  - Entries are one card list at every width (the 5-column table is gone):
    an icon by area, red for risky actions (delete, disable, failed sign-in),
    who did it ("By System" when no admin), IP and device only when present,
    and the date in the page language instead of ISO text. Page capped at
    1100 px. Test: `test/admin_audit_design_test.dart`.
- Admin admins (2026-11-22):
  - Roles read as names ("Content Admin", not "content_admin") everywhere:
    list rows, details, the assign dialog, the create dialog and the remove
    confirm. Known roles get a one-line description.
  - Permissions are grouped by area with short actions ("Content: View,
    Add, Edit, Publish, Delete") instead of 24 raw "admin.x.y" chips. An
    admin who holds every permission shows one "All permissions" pill.
    The API groups every permission under "admin", so the screen groups by
    the middle part of the name itself.
  - Role permissions are chips per area with an "n of 24 on" count; Save
    only lights up after a change, and the ticks no longer reset on rebuild.
  - Admin rows are cards (avatar, name, email, role pills); "Disabled" and
    "You" show only when they apply. Details use labelled dates (added on,
    last change) instead of "Name: / ID:" lines and "-" for no name.
  - One page scroll, max width 1100, details beside the list from 900 px;
    on a phone tapping a row scrolls to its details. The three "Retry"
    buttons became one "Refresh" (reloads both tabs); "Create admin" /
    "Create role" sit in the header for the open tab.
  - Test: `test/admin_admins_design_test.dart` (13 tests).
- Admin settings (2026-11-22):
  - The "Admin dashboard" control panel is gone (item 46); it repeated the
    sidebar. The screen no longer loads the content catalog for it.
  - The two sections were both titled "Feature flags"; the first is now
    "App access". Flags read as names ("Support center", not
    "support_center"); unknown flags still show their key.
  - Default plan is a list of plans instead of free text ("FREE"); the
    child limit takes digits only and says what it means. Save lights up
    only after a change.
  - A red note shows while maintenance mode is on, and "Last changed" shows
    the newest setting change. "Retry" is now "Refresh".
  - Max width 1100; switches and defaults side by side from 900 px.
  - `AdminControlCenterPanel` is no longer used by any screen; its file
    stays because three design tests check it is absent.
  - Test: `test/admin_settings_design_test.dart` (12 tests).
- Admin login (2026-11-28):
  - Same layout as parent login: `AuthTopBar` with an "Admin Portal" badge,
    a "Sign In" heading, fields on the page (no faint card), max width 480.
  - The "Create admin" button under sign in looked like anyone could make
    an admin. It now sits in a note that says no admin exists yet, and
    reads "Create the first admin" (the dialog title too).
  - Fields join one autofill group (username/password; new password in the
    first-admin dialog). Enter no longer sends twice while signing in.
  - The spinner is no longer hard-coded white; the footer has a lock icon
    and readable contrast; the error banner is announced to screen readers.
  - `admin_flow_test` now expects "Sign In" twice (heading and button).
  - Test: `test/admin_login_design_test.dart` (13 tests).
- System error / 404 (2026-12-02):
  - A wrong address showed "Something went wrong" with the router's raw
    text ("GoException: no routes for location: ..."). The router now
    passes `notFound: true`: the page says "Page not found", explains
    the link may be old, and offers one "Go back" button.
  - The English-only subtitle is now translated. A reason passed by a
    caller shows in a small note; the generic "unexpected error" text is
    not repeated there.
  - "Report issue" is gone: it only showed "Error reported" and sent
    nothing. The entry shake is gone too.
  - Navigation unchanged: retry reloads the same address, "Go back" pops
    or goes to /child/home as before.
  - Test: `test/system_error_design_test.dart` (20 tests).
- Page transitions and Hero (2026-12-02):
  - Before, each platform moved differently: zoom on desktop and desktop
    web, fade-up on Android, slide on iPhone. None turned around for
    Arabic.
  - `KwPageTransitionsBuilder` (`core/theme/app_page_transitions.dart`):
    the new page fades in and slides 6% forward in the reading direction
    (from the left in Arabic), 280 ms (`AppDurations.medium`). With
    reduce motion on, pages just appear. Used by all four themes on
    Android, Windows, Linux and the web. iOS and macOS keep the platform
    slide for swipe-back.
  - Hero: in Play, a card's picture grows into the detail header. Tags
    name the strip ("featured" or "list") because the same item can show
    in both. Off with reduce motion.
  - No screenshots: motion does not show in a still. Test:
    `test/page_transitions_design_test.dart` (5 tests).
- Reduce motion (2026-12-04):
  - New `loopUnlessReduced` on `AnimationController` (`app_tokens.dart`):
    loops normally; with reduce motion it stops and rests at its normal
    look, and picks up again if the setting changes.
  - Used by every looping decoration: typing dots, streak flame, level-up
    stars, splash float, AI buddy pulse, no-internet pulse, maintenance
    gear. The data-sync icon no longer spins (its progress bar still
    moves). The level-up pop and no-internet fade-in jump to the end.
  - `dart format` also re-wrapped two unrelated spots in
    `ai_buddy_screen.dart`.
  - No screenshots: motion does not show in a still. Test:
    `test/reduce_motion_loops_test.dart` (5 tests).
- Sounds (2026-12-04):
  - 13 short UI clips from three Kenney packs (CC0): Interface Sounds,
    Digital Audio, Music Jingles. Converted from .ogg to mono mp3 so iOS
    and Safari play them. About 50 KB in all, in `assets/sounds/ui/`,
    with `CREDITS.md` naming each original file.
  - `SoundEffectsService` now maps tap, select, navigate, pop, whoosh,
    reward, coin, correct, wrong, success and level-up to these clips
    instead of reusing the games' larger clips. Losing a game keeps
    `memory_lose.mp3`. The existing mute toggle covers them all.
  - Picked by file name: not listened to by Claude. Owner to listen and
    swap any that feel wrong.
  - Test: `test/sound_assets_test.dart` (4 tests).
- Admin dates, Western digits (2026-12-04, owner's call):
  - `adminDateLabel` now writes 17 نوفمبر instead of ١٧ نوفمبر, so dates
    match every other admin number. Month names and ص/م stay Arabic.
    Covers every admin screen that shows a date.
  - Test: `test/admin_date_label_test.dart` (4 tests).
- Backend (not this branch): registration fails with 503 because the Brevo API
  key is disabled ("API Key is not enabled").
- Test data left on the live site during the audit: child "شش" (id 12) has one
  completed lesson and quiz.
