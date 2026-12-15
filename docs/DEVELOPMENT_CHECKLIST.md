# JCF App — Development Checklist

Build-order tracker for the JCF platform: the Flutter **mobile app** and its
admin, the **JCFAdmin Django dashboard**. The product vision (every feature in
detail) lives in `FEATURES.md`; architecture & conventions in `HANDOVER.md`.

- **Updated:** 2026-09-19
- **Decision — admin surface:** **JCFAdmin (the Django web dashboard) is the
  admin for the mobile app.** All staff features — programs/fees authoring,
  content studio, master's console, live session console, shop management,
  reports — are built in JCFAdmin. The Flutter desktop app (`apps/desktop`)
  is retired; do not build against it.
- The 2026 retreat ran on the existing website; the app is the registration
  channel from 2027 (no hard deadline — build properly).
- Feature scope is documented in `JCF_App_Feature_Specification.pdf`
  (submitted to the project owner); phases below may shift with the owner's
  decisions (roadmap priority, premium model, streaming/meeting platforms,
  shop delivery scope, translation sourcing).
- Repos: `ebenezerowusu/JCFMobile` (Flutter) · `janprince/JCFAdmin`
  (backend / API / admin dashboard)
- Tick `[x]` as you complete each item.
- **Open decisions:** every unanswered product decision lives in
  `docs/OPEN_DECISIONS.md` (D-01…). They are answered during development;
  build behind the working assumption listed there, and add any new
  question to that file as soon as it comes up.

---

## ✅ Phase 0 — Foundations (DONE)

- [x] JCFAdmin confirmed as backend + admin (Django 6 + DRF, PostgreSQL/Neon)
- [x] Cloudflare R2 media storage; email (Gmail SMTP) + SMS (Arkesel) helpers
- [x] Paystack verify + HMAC webhook; public website API (`/api/…`)
- [x] Flutter monorepo (apps/mobile, packages jcf_ui / jcf_models / jcf_api_client)
- [x] Neon `dev` branch for local work; `flutter analyze` + `flutter test` green

## ✅ Built so far — mobile v0 + backend (verified in code, 2026-09)

- [x] **OTP auth** — request/verify endpoints (`mobile_api`: LoginCode,
      MobileToken), token bound to approved Contact; Flutter login screen,
      secure token store
- [x] **Programs domain** — `programs` app (Program, AccommodationTier,
      CostLineItem, Registration) + admin authoring; audience gating
- [x] **Registration + payment API** — dynamic form schema, Paystack init/
      verify, idempotent references, atomic room allocation, QR to R2
- [x] **Flutter programs flow** — list/detail (fees, tiers, availability),
      register sheet (people stepper, tier picker, dynamic fields), Paystack
      browser flow + verify, confirmation with QR
- [x] **Teachings (v0)** — lessons list/detail, general vs premium gating,
      external media links (YouTube/R2)
- [x] **Donations** — causes list with goal progress, donate sheet, Paystack
      verify (guests can give)
- [x] **Engagement (v0)** — audience-targeted announcements on Home;
      notification inbox with mark-read; appointments list + booking
- [x] **Profile (v0)** — member details, centre, status badges, sign out
- [x] **Onboarding** — splash + 3-page carousel (seen-once)
- [x] **JCFAdmin mobile-app dashboards** — Programs authoring (form-schema
      JSON, fees, tiers, registrations table with cancel/room-free) and
      Engagement (announcements CRUD w/ audience+pin, Send Notification to
      audience or one contact -> mobile inbox); 14 hand-in-hand tests
- [x] **Teachings admin completeness** — tier/series/media/thumbnail
      authoring + Series dashboard pages, matching the Lessons API
- [x] **Sign-in options (design 9)** — Welcome back screen (phone / email /
      guest), restyled localized OTP entry per channel; backend delivers the
      code by SMS (Arkesel) for phone with email fallback
- [x] **Auth flow designs 10-13** — phone entry w/ dial-code picker, email
      entry, six-box verify with masked destination + honest 30s resend
      countdown (server-enforced), didn't-receive/resend screen; API returns
      masked_destination/channel/retry_after
- [x] **Auth outcomes designs 15-16** — record-not-found and
      approval-pending screens; request-code now reports
      sent/not_found/pending (per-IP throttled, 10/min, anti-enumeration)
      with Check Again continuing into verification once approved
- [x] **Premium gate (design 14)** — modal card on locked lessons (sign in
      -> returns to the lesson and refetches unlocked); post-first-run
      sign-ins now unwind back to their origin instead of restarting at
      stay-connected
- [x] **Groups (backend + admin + API)** — admin-created groups with
      approval-gated join requests: dashboard pages (`/groups/`, request
      queue, roster), `/api/mobile/v1/groups/` (+ `/mine/`, `/join/`),
      capacity enforcement, in-app decision notifications

---

## ✅ Track D — New design build (design canvas, sections 1–22)

**All 22 sections are complete in code (Dec 2026).** What remains is
running, deploying and checking on devices: see **D · Before release**
at the end of this track.

The hi-fi design canvas ("JCF App Design", Design artifact) is the source of
truth for every screen. Its **Foundations** page (design-system tokens,
components, navigation & tab bar) comes first: every section is built on it.
Open product questions raised while building go to `OPEN_DECISIONS.md`.

### D0 · Foundations (canvas page "Foundations")
- [x] Fonts — Plus Jakarta Sans (display/headings, 500–800) + Inter (body,
      400–800) bundled as static TTFs in `apps/mobile/assets/fonts`, OFL
      licences registered; `JcfTypography` points at them (Dec 2026)
- [x] Colour tokens — `packages/jcf_ui/lib/src/tokens.dart`: the canvas
      palette (sky, blue, cosmic, ink, line, semantic). The old names
      (`skyPrimary`, `inkOnLight`, `pageCream`, …) are aliases of their
      canvas equivalents so existing screens moved over without a rename
- [x] Type scale — `JcfText.display/h1/h2/h3/title/appBar/body/small/meta/
      eyebrow/link/button`, also wired into the Material `TextTheme`
- [x] Radii (`JcfRadii.sm/md/lg/xl/pill`), shadows (`JcfShadows.s1/s2/
      primary/sheet`), spacing (`JcfSpacing.gutter/minTap`)
- [x] Theme rebuilt from the tokens — sky-25 background, blue-600 primary,
      buttons, fields, chips, switches, sheets, dialogs, snack bars
- [x] Shared components (`src/components.dart`): `JcfButton` (primary/
      outline/soft/white/ghost/danger, regular/small, loading),
      `JcfIconButton`, `JcfCard`, `JcfListRow`, `JcfNote`, `JcfChip`,
      `JcfBadge`, `JcfIconTile`, `JcfProgressBar`, `JcfSegmented`,
      `JcfSwitch`, `JcfTextField`, `showJcfSheet`, `JcfTone`; 15 tests in
      `packages/jcf_ui/test`
- [x] Tab bar — `JcfTabBar` (Home · Learn · Practice · Programs · More,
      active blue with top indicator) used by the app shell
- [ ] Adopt the components screen by screen as each section is rebuilt
      (existing screens still use their own widgets)

### D1 · Launch & Onboarding (canvas section 1)
- [x] First-run order: splash → language → introduction → onboarding →
      notifications → access choice → home; splash routes each launch
- [x] Introduction (1.2), access choice (1.8, new), onboarding copy
      (1.3–1.5), notification benefits (1.7), splash tagline (1.1)
- [x] Update required with version badges (1.9); light maintenance (1.10,
      with `expected_back` from `bootstrap/`) and offline (1.11) screens
- [x] App sends `X-App-Version` / `X-Platform` so update-required can fire
- [ ] Offline "Available on this phone" list — needs downloads & saved
      schedule (later sections)

### D2 · Authentication & Access (canvas section 2)
- [x] Auth screens rebuilt on the Foundations components (`AuthScaffold`,
      `AuthBubble`, `AuthTitle`; old button names are thin wrappers)
- [x] 2.1 method · 2.2/2.3 phone & email entry (GH +233 picker, local-format
      hint, inline email check — Send wakes when complete, privacy line)
- [x] 2.4 code entry (paste + one-time-code autofill, digits only,
      auto-verify at six, fits 320-wide phones) · 2.5 didn't get the code
      (tips, resend, "Send to … instead" via the contact's other route)
- [x] 2.6 not found (echoes what was typed) · 2.7 pending · 2.8 restricted ·
      2.9 session expired · 2.10 sign-out sheet
- [x] Backend: request-code returns `alternate` (masked other route) and
      accepts `channel`; asking for the other route skips the cooldown
- [x] "Continue as Guest" in the auth flow records the guest choice
- [ ] "Contact your centre" for someone not signed in opens the website
      until the centre finder exists (D-95)

### D3 · Navigation & Home (canvas sections 3–4)
- [x] Phase A — 4.1 guest home, 4.2 member home, 4.3 student home and the
      More screen rebuilt on the Foundations components (`home_widgets.dart`)
- [x] Phase A backend — `notifications/unread-count/` for the home bell;
      student-home level and next-step fields (D-102, D-103)
- [x] Phase B — 4.4 inspiration detail, 4.5 share card, 4.6 live player,
      4.7 upcoming activities (compact card, week strip; D-107–D-113)
- [x] Phase C — 4.8 Continue learning: image-topped resume card with
      "Video · 12 min left" badge, four stats (lessons, streak, courses done,
      hours learned in place of the always-zero "Downloaded" — D-114),
      "6 of 10 lessons" course cards, two-line up-next rows; overflow menu
      and unused "Clear all" removed
- [x] Phase C — 4.9 Practice tab: one progress card (ring, streak, ticked
      week), dark "Today's practice" card, practice library with Free /
      Members / Student badges and a full library at `/practice/library`
- [x] Phase C — 4.10 Announcements: Mark all read, unread dots, localized
      relative times (`core/relative_time.dart`), dark pinned card,
      server-side chips All / Everyone / Members / Centre (+ Students for
      students — D-115), centre-name badges, proper error state, paging
- [x] Phase C — 4.12/4.13 Search: in-page "Search JCF" with Cancel, clock
      recent chips, category tiles open that category's results, numbered
      popular rows; results with counted chips, eyebrow + one meta line,
      "Students" lock badge, events open their own detail (`/activities/:id`)
- [x] Phase C backend — practices JSON gains `audience`, `is_free`
      (derived, D-116), `image_url` (new `Practice.image`, practices 0003);
      announcements gain optional `centre` (D-98) and `summary` (engagement
      0008), `?audience=` filter, `centre_name`/`summary` fields and
      `POST announcements/read-all/`; search gains `is_free` and
      `?kind=` category browsing; dashboard forms carry the new fields
- [ ] Private written reflections on inspiration detail (D-97)
- [ ] Live "Questions" tab (D-99), in-app inspiration audio (D-100)
- [ ] Downloads, then restore a "Downloaded" stat if wanted (D-114)
- [ ] Practice categories have no translated labels, so practice meta shows
      minutes only (D-104)
- [ ] Popular searches are stored lower-case, so they show that way (D-117)
- [ ] Run `migrate` for practices 0003 and engagement 0008 on each Neon branch

### D4 · Learn — phase 1 (canvas section 5: 5.1–5.5, 5.13, 5.14, 5.27)
- [x] 5.1 Learn home replaces the old Lessons list at `/lessons`: For you /
      Teachings / Courses / Music & chants chips, teaching-language chip
      (EN), search, continue-watching card (signed-in, from
      `learning/continue/` resume), "Start here" course (D-128), New
      teachings rail; guests get a sign-in card instead of the continue
      card; Courses lists every series with progress for signed-in; Music &
      chants shows a coming-soon state
- [x] 5.2 Library (`/lessons/library`, also the Teachings tab): All / Video
      / Audio / Written chips, filter button with count, result count, sort
      (Newest / Oldest / Shortest / Longest, plus Course order inside a
      course), rows with thumbnail + duration badge + meta and the
      "Students · InnerSpace path" lock line (D-129, D-130)
- [x] 5.3 Learn search (`/lessons/search`): recent + popular chips,
      completions with the typed part in bold, results with the match
      highlighted, locked rows only for readers with a path (D-129)
- [x] 5.4 Filters sheet: format, topic, language, length; "Downloaded only"
      shown disabled until downloads exist; Clear all; "Show n teachings"
      counted by the server for the draft
- [x] 5.5 Teaching detail restyled: hero + play, topic and Free badges,
      meta line, action row Download (soon) / Save / Share / Language,
      chapters; Play and chapters go through `teachingPlaybackProvider`
      (`teaching_playback.dart`), the seam the phase 2 player replaces
- [x] 5.13 Locked preview instead of a bare 403: level badge, meta,
      description, "Part of the student path", About the path (member) or
      Sign in (guest), "See similar free teachings"
- [x] 5.14 Prerequisite sheet ("Finish this first … Open X / Not now"),
      shared by the teaching page and Continue learning
- [x] 5.27 Teaching languages (`/lessons/languages`): languages with counts,
      "Fall back to English" (D-131), stored on the server for signed-in
      and on the device for guests; the library and home use it as the
      default language filter
- [x] Backend — `TeachingTopic` + `Teaching.topics` (D-122),
      `TeachingSeries.start_here` (D-128), `TeachingChapter`, `SavedItem`
      and `ContentPreference` (teachings 0006, mobile_api 0003);
      `teachings/` gains `kind`/`topic`/`length`/`language` (multi),
      `ordering`, `count_only` and per-row `kind`, `topics`, `is_free`,
      `path_name`; `teachings/facets/`; locked-preview detail with
      `chapters`, `saved`, `share_url`, `prerequisite`; `series/start-here/`;
      `saved/` + `saved/toggle/`; `preferences/content-language/`; search
      matches topic names and follows the path rule; dashboard Topics pages,
      topic tagging, chapter editing and Start here / Recommended toggles
- [x] Dead `lessons/lessons_screen.dart` and `lessons/continue_learning_screen.dart`
      removed
- [ ] Run `migrate` for teachings 0006 and mobile_api 0003 on each Neon branch
- [ ] Public `/teachings/<slug>` page on the website for shared links (D-132)
- [x] Learn phase 2 — in-app video/audio player (5.6–5.8), mini player,
      history, continue watching (5.24); replace `teachingPlaybackProvider`
      (see D4b)
- [ ] Learn phase 3 — courses: course detail, modules, enrolment flow
- [ ] Learn phase 4 — Music & chants, playlists and the Saved screen (5.22,
      on `saved/`)
- [ ] Learn phase 5 — downloads (D-123), wake-up chant alarm (D-09),
      wallpapers and media kit (D-126); switch on Download and "Downloaded
      only"

### D4b · Learn — phase 2 (playback) (canvas section 5: 5.6–5.8, 5.23, 5.24, mini player)
- [x] One app-wide media controller (`features/player/media_controller.dart`,
      Riverpod): current item, course queue, position, speed, sleep timer,
      captions; posts progress to `learning/lessons/<id>/progress/` every
      15 s while playing and on pause, end and close (signed-in only), and
      resumes from the saved position (D-133). Engines behind
      `MediaEngine` (`media_engine.dart`) so tests run a fake
- [x] Packages: `just_audio`, `just_audio_background` (audio_service
      underneath), `audio_session`; iOS `UIBackgroundModes` audio; Android
      `WAKE_LOCK`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PLAYBACK`,
      audio_service service + media-button receiver, `MainActivity` →
      `AudioServiceActivity`; `initBackgroundAudio()` in `main()`
- [x] `teachingPlaybackProvider` → `InAppTeachingPlayback`: written opens
      the reader, hosted files open the audio / video player, YouTube-only
      opens YouTube with an "Opens YouTube" action on the page (D-121)
- [x] 5.6 Video player (`/player/video`): play/pause, ±10 s, scrubber,
      speed 0.75–2×, CC from `captions_url` via the shared WebVTT loader
      (`core/webvtt_captions.dart`, D-111), full screen, chapters with
      "Now", Download (soon), Next teaching
- [x] 5.7 Audio player (`/player/audio`): artwork, title, speaker, course
      and "3 of 6", scrubber, ±15 s, speed, sleep timer (off / 15 / 30 /
      45 min / end of track), queue sheet, background playback and
      lock-screen / notification controls; a course plays on to its next
      audio lesson
- [x] 5.8 Written reader (`/read/<slug>`): Markdown body (D-134), read time
      from the server's word count, text size (four steps), reading
      progress line, "Also in Twi" only when a translation is linked
      (D-135), Listen when the teaching has audio (mini player above the
      footer), Mark as read
- [x] Mini player docked above the tab bar on every tab
      (`shell.dart`) and in the reader; tap opens the full player; play /
      pause and close
- [x] 5.24 Continue watching / listening (`/lessons/continue`): All /
      Watching / Listening, "{n} min left", remove (D-136); Learn home's
      continue card has "See All"
- [x] 5.23 History (`/lessons/history`, linked from Learn home for
      signed-in): grouped by day (`relativeDay`), per-item remove and Clear
      all (D-124, D-127)
- [x] D-100 — daily inspiration "Listen" plays in the in-app audio player
- [x] Backend — `Teaching.captions_url`, `body`, `translation_of`;
      `TeachingProgress.history_hidden_at` (teachings 0007); teaching
      detail adds `captions_url`, `body`, `read_minutes`, `translations`,
      `series_position`, `progress`; `learning/continue/` adds
      `in_progress` and per-lesson `kind`; lesson progress keeps the latest
      position (D-133); `learning/history/`, `learning/history/<id>/`
      (DELETE), `learning/history/clear/`; `learning/summary/` recently
      viewed skips hidden rows; dashboard form gains lesson type, captions,
      body and "Translation of"
- [x] Tests — Flutter `test/playback_test.dart` (fake media engine);
      backend `mobile_api/test_playback.py` written, **not run yet**
- [ ] Run the backend tests (`test_playback.py`, `test_continue_learning.py`)
- [ ] Run `migrate` for teachings 0007 on each Neon branch
- [ ] Device check: lock-screen controls and background audio on iOS and
      Android; video in the background (D-140)

### D4c · Learn — phase 3 (courses) (canvas section 5: 5.9–5.12)
- [x] 5.9 Series & courses catalogue (`courses_view.dart`, the Learn home
      Courses tab): category chips (All + categories that have courses),
      course cards with cover, badge (audience for a guest or an unstarted
      course — Free / Members / Students / Free to start, D-141; In
      progress / Completed once started), lessons and length, progress bar
      and percent for a signed-in reader
- [x] 5.10 Series detail (`/lessons/series/:slug`, `course_screens.dart`):
      cover hero, "Course · category", modules · lessons · length · with
      facilitator, description, "n of m" bar, primary action (Start course /
      Continue · Lesson n / Review course), Your progress (signed-in),
      Download all dimmed ("coming in a later update", phase 5); modules as
      sections; lesson rows in five states with icon and words (done,
      in progress with %, up next, not started, waiting on a prerequisite)
      plus students-only; a waiting lesson opens the prerequisite sheet
      (5.14), a students-only one its locked preview (5.13)
- [x] 5.11 Lesson in a course (`/lessons/:slug?course=`,
      `course_lesson_bar.dart`): course bar (close, course title, "Module n ·
      Lesson m of k"), Your progress, Previous / Next lesson footer (D-144);
      Resources on every open teaching page — PDFs and links open outside
      the app, audio in the in-app player
- [x] 5.12 Course progress (`/lessons/series/:slug/progress`): percent
      ring, "n of m lessons", time to go, Time spent / Day streak / Modules
      done (D-143, D-145), last activity, next lesson, by-module rows with
      status badges, certificate rule as text only (D-07); guests are asked
      to sign in (D-124)
- [x] Routing: Learn home Courses tab and "Start here", Continue learning
      course cards and recommendations open the course page (course
      destinations now carry `slug`)
- [x] Backend — `TeachingResource` (teaching, title, kind pdf/link/audio,
      R2 file or URL, order; teachings 0008, **not migrated**);
      `mobile_api/courses_api.py`: `series/` (lesson / module counts,
      length and audience over what the caller may see, `progress` for
      signed-in, `?category=`, `categories`), `series/<slug>/` (modules with
      `lesson_json` rows, `index`, `is_next`, `locked_reason`,
      `resume_lesson`, `primary_action`, flat `teachings` kept),
      `series/<slug>/progress/` (signed-in: percent, done/total, time spent
      / left, streak, per-module status, last activity, next lesson,
      certificate placeholder); teaching detail `series_position` gains the
      module, previous / next and course order (D-146), plus `resources`
      (never on the locked preview)
- [x] Dashboard — teaching form: Module, "Finish first" (prerequisite) and
      a Resources inline; series form: category, facilitator and a Modules
      inline (D-142); Django admin inlines for both
- [x] 52 strings in all five languages
- [x] Tests — Flutter `test/courses_test.dart` (catalogue guest / member,
      chips, module grouping and every state, prerequisite sheet, locked
      preview, course bar + previous / next + resources, progress numbers,
      routing from Learn home, 320×568 at 1.6, RTL German) and a Continue
      learning course-card route test; backend
      `mobile_api/test_courses.py` written, **not run yet**
- [ ] Run the backend tests (`test_courses.py`, and the existing
      `test_learn.py`, `tests.py`, `teachings/tests.py` touched by the
      series changes)
- [ ] Run `migrate` for teachings 0008 on each Neon branch
- [ ] Staff: give live courses modules and set "Finish first" on each
      module's first lesson (D-142)

### D4d · Learn — phase 4 (music, playlists, saved) (canvas section 5: 5.15–5.18, 5.22)
- [x] 5.15 Music & chants (`music_library_view.dart`; the Learn home
      Music & chants tab and `/lessons/music` with search): playlist of the
      week on the cosmic card with its own play button, a way to every
      playlist, Recently played (signed-in), Chants / Songs / Instrumental /
      Sleep chips, track rows (cover, title, credit · length; tap plays the
      list from there, trailing Add to playlist — the design's per-row
      download is phase 5, D-149)
- [x] 5.16 Chant player (`/player/chant`, `chant_player_screen.dart`): a
      view of the one media controller (no second audio stack; lock screen
      from the existing background audio), round artwork, title and
      credit, scrubber with "Repeat 2 of 3", repeat count sheet (once – 10
      times, or until stopped, D-150), previous / next in a list, play /
      pause, save, share, Add to playlist, Words / Meaning sheet. The mini
      player opens it for music. Wake-up chant waits for 5.19 (D-09)
- [x] 5.17 Playlists (`/lessons/playlists`): From JCF grid, Yours with
      New playlist, rename and delete (with confirm); guests get a sign-in
      banner (D-124); member playlists are private (D-125)
- [x] 5.18 Playlist detail (`/lessons/playlists/:id`): cover, title,
      "3 chants · 15 min · Curated by JCF / Your playlist", Play, Shuffle,
      "Download all · 14 MB" dimmed (phase 5), entries with now-playing;
      own playlists: Move up / Move down / Remove (D-151); JCF playlists:
      save, and Add to playlist per track; what plays vs. opens its page
      (D-152)
- [x] 5.22 Saved (`/lessons/saved`; Learn header bookmark and a More
      tile): All n + a chip per kind with something (D-154), rows with
      kind eyebrow, title, length and "Saved Mon", opening their item;
      unsave with Undo; guests asked to sign in (D-124)
- [x] Media controller: a music list (`tracks`), repeat count and pass,
      `playTracks` (shuffle from an injectable `Random`), `skipTrack`,
      `setRepeat`; plays on through the list after the repeats; marks a
      track played for a signed-in reader
- [x] Backend — new `music` app: `Track`, `Playlist`, `PlaylistItem`,
      `TrackPlay` (D-148; music 0001, **not migrated**); `SavedItem` kind
      `chant` → `track` (mobile_api 0004, **not migrated**);
      `mobile_api/music_api.py`: `music/home/`, `music/tracks/`
      (`?kind=`, `?search=`), `music/tracks/<id>/`,
      `music/tracks/<id>/played/`, `playlists/`, `playlists/mine/`
      (GET/POST), `playlists/<id>/` (GET/PATCH/DELETE), `…/items/` (POST),
      `…/items/<item_id>/` (DELETE), `…/items/order/` (PUT) — totals,
      length and known size; `saved/` merges every kind incl. inspirations,
      activities and replays, `saved/toggle/` takes all six (D-147)
- [x] Dashboard — Music & chants (tracks: list with kind filter and
      search, form with R2 upload, size, words, meaning, audience, order)
      and Playlists (JCF only; form with ordered track / teaching items
      inline, playlist of the week); sidebar links; Django admin
- [x] 97 strings in all five languages (the two "coming soon" music
      strings removed)
- [x] Tests — Flutter `test/music_test.dart` (library chips + featured,
      chant player repeat / forever / Words–Meaning / add to playlist /
      save, guest gating, playlists create / rename / delete, detail Play
      and Shuffle order, own reorder / remove, Saved grouping + unsave /
      undo + opening, 320×568 at 1.6) and the Learn home music tab test;
      backend `mobile_api/test_music.py` and `music/tests.py` written,
      **not run yet**
- [ ] Run the backend tests (`test_music.py`, `music/tests.py`, and
      `test_learn.py` for the saved changes)
- [ ] Run `migrate` for music 0001 and mobile_api 0004 on each Neon branch
- [ ] Staff: upload the first chants with words and meaning, and pick a
      playlist of the week

### D4e · Learn — phase 5 (offline, alarm, wallpapers) (canvas section 5: 5.19–5.21, 5.25, 5.26)
- [x] Packages: `background_downloader` (background URLSession / WorkManager
      transfers with pause and resume), `path_provider`, `connectivity_plus`,
      `flutter_local_notifications` + `timezone` + `flutter_timezone`; each
      behind the app's own contract (`FileTransfers`, `ConnectivityProbe`,
      `DownloadStore`, `AlarmScheduler`, `AlarmStore`, `WallpaperGallery`)
      so widget tests run fakes
- [x] Native: Android `ACCESS_NETWORK_STATE`, `SCHEDULE_EXACT_ALARM`,
      `RECEIVE_BOOT_COMPLETED`, `USE_FULL_SCREEN_INTENT`, `VIBRATE`; the
      plugin's scheduled / boot / action receivers; `showWhenLocked` and
      `turnScreenOn` on the activity; core-library desugaring. iOS: the
      notification-centre delegate in `AppDelegate.swift`; the photo-library
      text now covers wallpapers
- [x] Downloads core (`lib/features/downloads/`): `DownloadController`
      queues teachings (video by quality, audio), tracks, a course's and a
      playlist's "Download all"; keeps a JSON index; progress, pause,
      resume (restarts a lost transfer), cancel, retry, delete, remove all;
      Wi-Fi only, the storage cap, signed-in only, 28-day expiry re-checked
      online (D-123, D-155, D-160). The media controller plays the local
      file when there is one, so audio, video and chants work offline
- [x] 5.20 Downloads (`/lessons/downloads`): ready banner, storage bar,
      Teachings / Courses / Music groups with count and size, "Expires in
      12 days", "used by your alarm", tap to play, bin or swipe to remove,
      empty state, guest sign-in (D-124)
- [x] 5.21 Manage downloads (`/lessons/downloads/manage`, also from
      Settings): storage by kind against the cap, the queue with progress
      (announced to screen readers), pause / resume / retry / cancel, Wi-Fi
      only, video quality, storage limit, Remove all with confirm
- [x] Wired: the teaching page's Download (state-aware), the library's
      "Downloaded only" (answered from the device), the Learn header
      button, the course's and the playlist's "Download all · size", the
      More-tab Downloads tile, the chant player's Download
- [x] 5.19 Wake-up chant (`/alarm`, More tile, chant player "Use as
      wake-up chant"): time, repeat days in the locale's week order, a
      downloaded chant (refused otherwise, with Download this chant),
      Rise gently, Snooze, on/off; scheduled with the alarm scheduler;
      opening the alarm plays the chant from the device, repeating, rising
      gently; the iPhone limitation is said on screen (D-09, D-156–D-159)
- [x] 5.25 Wallpapers & media kit (`/lessons/wallpapers`, More tile):
      category chips, a three-across grid (two at large text), media kit
      for members — guests asked to sign in, non-members told (D-126,
      D-161)
- [x] 5.26 Wallpaper preview: full screen with a mock lock-screen clock,
      swipe between wallpapers, Phone / Tablet / Desktop, Save to Photos
      (`gal`, permission asked on save) and Share; "set it from Photos"
- [x] Backend: `Teaching.media_size_bytes`, `media_file_high`,
      `media_high_size_bytes` (teachings 0009, **not migrated**); a
      `download` object on teachings and tracks, course
      `download_total_bytes` / `downloadable_count`, `POST
      downloads/check/` (`mobile_api/downloads_api.py`); new
      `media_library` app — `Wallpaper` (phone / tablet / desktop images,
      category, audience, order) and `MediaKitAsset` (0001, **not
      migrated**), `GET wallpapers/`, `GET media-kit/`
      (`mobile_api/wallpapers_api.py`); dashboard pages for both (staff),
      the teaching form's high-quality file and downloadable switch; admin
- [x] 128 strings in all five languages
- [x] Tests — Flutter `test/downloads_test.dart`, `test/alarm_test.dart`,
      `test/wallpapers_test.dart` (shared fakes in `test/support/`); the
      "coming soon" assertions in the learn, course and music tests now
      check the real behaviour. Backend `mobile_api/test_downloads.py` and
      `mobile_api/test_wallpapers.py` written, **not run yet**
- [ ] Run the backend tests (`test_downloads.py`, `test_wallpapers.py`, and
      `test_continue_learning.py`, `test_courses.py`, `test_music.py`,
      `test_learn.py` for the payload changes)
- [ ] Run `migrate` for teachings 0009 and media_library 0001 on each Neon
      branch
- [ ] Staff: mark teachings downloadable and upload High files where
      wanted; upload the first wallpapers and media-kit files

**Learn (canvas section 5) is complete in code** (D4–D4e). What must still
be checked on real devices:
- [ ] Downloads survive the app being closed mid-transfer (iOS background
      URLSession, Android WorkManager), resume after a restart, and stay
      on Wi-Fi when "Wi-Fi only" is on
- [ ] Offline playback of a downloaded video, audio teaching and chant in
      airplane mode, including the lock-screen controls
- [ ] Expiry: a download older than 28 days renews online and is removed
      when access has gone
- [ ] Android alarm: rings at the exact time with the screen off and
      locked (full-screen intent or heads-up), after a reboot, with
      "Alarms & reminders" refused (inexact), and Snooze from the
      notification
- [ ] iPhone alarm: the notification arrives with sound at the time, in
      and out of Focus modes, and opening it starts the chant from the
      device
- [ ] Save to Photos for wallpapers on iOS (add-only permission) and
      Android 9 and below; Share sheet; media-kit files open

### D5 · Practice — phase 1 (session core) (canvas section 6: 6.1–6.6)
- [x] 6.1 Practice home finished: today's practice hero ("20 min · Breath
      · Level 2", white Begin straight into the session), Timer / Log
      practice / Reminders tiles (Reminders explains it arrives with 6.16,
      D-172), InnerSpace journey card for students (level n + title +
      progress from `home/student/` `continue_course`, opens
      `/lessons/series/<slug>`), the 4.9 week card kept until 6.7 (D-177),
      "For you" row with See All → library
- [x] 6.2 Library (`/practice/library`, "Guided practices"): All /
      Meditation / Breath / Body / Sleep chips, Any / ≤10 / 10–20 / 20+
      length filter, rows with artwork, "Meditation · 10 min" and the badge
      — Free, Members, Student, "Level 2", or dimmed "Opens at Level 3"
      with a lock (D-162, D-167); no-match note with Clear filters
- [x] 6.3 Practice detail (`/practice/:slug`): hero, category + level
      badges, title, "20 min · Guided by … · English, Twi", description,
      "How it unfolds" steps with per-step minutes, before-you-begin note,
      Download shown disabled (D-173), Begin practice; locked state says
      which level opens it and cannot begin; no audio → the timer times it
- [x] 6.4 Guided session (`/practice-session/:slug`): plays through the
      app-wide media controller (the external-app sheet and "Mark as done"
      are gone), breathing orb (still under reduced motion), step caption
      follows `start_seconds` and is a live region, progress + play/pause,
      screen kept on (`wakelock_plus` behind `ScreenAwake`), Do Not Disturb
      tip (D-165), auto-log kind guided on completion → 6.6; ending early
      asks and logs the minutes so far; the mini player reopens it
- [x] 6.5 Timer (`/practice-timer`): dial (drag, or a screen-reader slider
      a minute at a time), 5–30 min presets, interval bell (1–15 min),
      background sound (None / Gentle rain via the media controller),
      start / pause / resume / end, wall-clock timing, app-wide state, end
      bell scheduled as a local notification (id 7200, own range
      7200–7209), screen kept on; logs kind timer → 6.6 (D-175)
- [x] 6.6 Complete & log (`/practice-complete`): "Practice complete",
      title · minutes, streak badge, five moods, private note ("Only you
      can see your notes"), Save to my tracker (PATCH) / Skip; a failed
      auto-log is sent again on Save; guests are asked to sign in. "Log a
      practice" by hand (`/practice-log`, from the Log tile): own practice
      or a library one, 5–60 min, today / yesterday, mood, note (D-176)
- [x] Packages: `wakelock_plus`, `audioplayers` (bells; just_audio_background
      allows one just_audio player). Packaged `assets/audio/practice_bell.wav`
      and `practice_rain.wav` (generated placeholders)
- [x] Backend — `Practice` categories meditation / breath / body / sleep
      with data migration (0005, mapping in D-179), `steps` (JSON, validated),
      `guide`, `languages`, `level` → `teachings.TeachingModule`;
      `PracticeLog` `kind`, `started_at`, `mood`, `note` (migration 0004,
      **not applied**); `practices/?category=&length=` with `length`,
      `steps`, `guide`, `languages`, `level{number,title,series_slug}`,
      `locked` (no audio when locked); `practices/<slug>/`; `practice/log/`
      accepts kind / minutes / started_at / mood / note (403 when locked);
      `practice/logs/<id>/` PATCH mood/note and DELETE (own logs only);
      today's practice never locked; dashboard form gains guide, languages,
      level and "How it unfolds" lines; admin hides mood and note
- [x] Translations: 81 strings in en / fr / es / de / pt
- [x] Tests: `test/practice_session_test.dart` (home tiles + journey card
      for student vs member, library chips / badges / lock, detail steps +
      locked state, session captions + auto-log + wakelock, timer start /
      pause / bells / end notification / log, complete mood + note, manual
      log, 320×568 at 1.6×) and `test/practice_screen_test.dart` updated;
      `flutter analyze` clean, 677 tests pass, iOS simulator build OK.
      Backend `mobile_api/test_practice_session.py` written, **not run yet**
- [ ] Run the backend tests (`test_practice_session.py`, `practices/tests.py`,
      `test_student_home.py`, `test_search.py`)
- [ ] Run `migrate` for practices 0004 and 0005 on each Neon branch; staff
      re-file practices that belong under Body or Sleep, add steps, guide,
      languages and levels
- [ ] Replace the generated bell and rain sounds with recorded ones
- [ ] On devices: timer end bell with the app in the background and the
      phone locked (iOS and Android, exact alarms refused), screen stays
      on during sessions, background sound + bells together, lock-screen
      controls for a guided practice

### D5b · Practice — phase 2 (tracking & reminders) (canvas section 6: 6.7–6.10, 6.16, 6.17)
- [x] Practice home (D-180): the 4.9 week card stays as the summary, its
      ring now against the member's own goal, and opens the tracker ("See
      your tracker"); the Reminders tile opens 6.16 (D-172 retired)
- [x] 6.7 Daily tracker (`/practice/tracker`): practised today + current
      streak (→ 6.9), "This week" bars (minutes per day, "Monday, 20
      minutes"), "n of goal days", goal line with Change (1–7 picker,
      saved to the server, D-164), goal-met note, today's sessions (kind
      icon, practice or "Silent sitting" / "My own practice", time ·
      minutes · kind), "Log a practice by hand", links to calendar,
      streak, statistics, history, reminders
- [x] 6.8 Calendar (`/practice/calendar`): Monday-first month heatmap,
      four shades by minutes (D-185), legend, previous / next month (never
      past this month), month summary; a day opens a sheet with its
      sessions ("2 practices · 35 min"); each day reads "December 3, 40
      minutes"
- [x] 6.9 Streak (`/practice/streak`): hero, longest + total days, 7 / 21
      / 40 / 108 milestones reached (with date for screen readers) or "n
      to go" (D-166), "If you miss a day" — or "A fresh start" for a
      lapsed streak, "Your first day" before any practice
- [x] 6.10 Statistics (`/practice/stats`): Week / Month / Year, time
      practised, sessions, average session, bar chart drawn with widgets
      (no chart package; each bar labelled), most practised (×count),
      when you practise (five parts of the day + peak sentence) (D-184)
- [x] 6.16 Reminders (`/practice/reminders`): cards with time, label,
      switch, days; add / edit (time picker, 48px day toggles, label) /
      delete; up to 10; device-only (D-171); local weekly notifications in
      their own ids 7300–7399 (never the alarm's or the timer's), inexact;
      notifications-off banner (Turn them on / Open settings); a tap opens
      the Practice tab; cleared on sign-out (D-183)
- [x] 6.17 History (`/practice/history`): All / Guided / Timer / Logged,
      grouped by month with "3 days · 1 h 15 min", rows with day, practice,
      time · minutes · mood, private note line, kind badge; tap → mood +
      note edit (PATCH) or Delete (confirm, 5 s Undo, then DELETE) (D-163,
      D-186); "Show older sessions" paging
- [x] Backend — shared streak rule `mobile_api/streaks.py` (current,
      longest, runs, milestones) used by practice summary / log / today /
      streak and by Continue learning + course progress (D-08, D-182);
      `PracticePreference.weekly_goal` (1–7, default 5) with migration
      practices 0006 (**not applied**); summary uses the member's goal;
      new `practice/today/`, `practice/calendar/?month=`,
      `practice/streak/`, `practice/stats/?range=`,
      `practice/history/?kind=&page=&date=`, `practice/preferences/`
      GET/PATCH; log JSON gains `created_at` and `practice_category`
- [x] Translations: 123 strings in en / fr / es / de / pt (D-172 line
      removed)
- [x] Tests: `test/practice_tracking_test.dart` (28: home → tracker,
      tracker today / goal / sessions / empty / goal met, goal picker,
      calendar labels + month nav + day sheet, streak milestones + broken
      copy, stats range switching + chart semantics, reminders add / edit
      / switch off / delete in their own id range + permission denied,
      history grouping / filter / edit / delete + undo, 320×568 at 1.6×
      for each page); `practice_session_test.dart` tile test updated;
      `flutter analyze` clean, 705 tests pass. No native package added.
      Backend `mobile_api/test_practice_tracking.py` written, **not run**;
      `practices/tests.py` goal assertion updated to 5
- [ ] Run the backend tests (`test_practice_tracking.py`,
      `practices/tests.py`, `test_continue_learning.py`, `test_courses.py`,
      `test_practice_session.py`, `test_student_home.py`)
- [ ] Run `migrate` for practices 0006 on each Neon branch
- [ ] On devices: reminder notifications at the set times (iOS and
      Android, app closed), a tap opens the Practice tab, permission flow
      from the banner, Settings round trip

### D5c · Practice — phase 3 (journey & levels) (canvas section 6: 6.11–6.15, 6.18)
- [x] Source of truth (D-06 proposal): levels = the enrolment series'
      published `TeachingModule`s in order (the Learn course modules,
      D-102); Innerspace `accessLevel` plays no part. Opening = lesson
      prerequisites (D-142); states done / current / open / locked (D-188)
- [x] 6.11 Journey map (`/practice/journey`): cosmic page, "Level n of N"
      and course percent, winding path of levels (done ✓ with date,
      current glowing with %, open, locked with "Opens after Level n"),
      solid / dotted connector mirrored right-to-left, each level read as
      "Level 2, Awareness & Balance, current, 68 percent"; My progress and
      Completed levels buttons; empty states for no enrolment / no levels
- [x] 6.12 Level detail (`/practice/journey/levels/:id`): cosmic header
      (state eyebrow, title, % bar, completed date), summary, "To complete
      this level" checklist (lessons n / N, practice days n / N,
      reflection Done / To do; read as "Days of practice: 14 / 20"),
      primary Start level / Continue · Lesson n / Review level (opens the
      lesson through the course rules), lessons preview → 6.13, linked
      practices (`Practice.level`) → practice detail
- [x] 6.13 Lessons in a level (`…/levels/:id/lessons`): the course page's
      `CourseLessonRow` and `openCourseLesson` for the module's rows (six
      states, "Finish this first" sheet 5.14) — no new lesson list
- [x] 6.14 Locked level (same route, locked state): what is inside, "Left
      to open it" (lessons left in the level before, practice days left,
      its reflection struck through when done, else the prerequisite
      lesson), Continue Level n, "Notify me when it opens" switch saved
      on the server (POST / DELETE), reverted with a message on failure
- [x] 6.15 Student progress (`/practice/progress`): enrolment (programme,
      enrolled date, cohort, status), Level n of N with %, lessons done,
      days practised, day streak, assignments n / N, View your journey,
      mentor card (initials, name, role; Message disabled + "Messaging is
      coming soon" when messaging is enabled, D-189), completed levels
      (→ level in its done state, See all); no-enrolment empty state
- [x] 6.18 Completed levels (`/practice/journey/completed`): cards with
      Completed badge, level, started · completed · days taken, lessons /
      practice days / reflections, tap → level detail (done); "Level n is
      next" card with %. Certificate button added in phase 4 (D5d)
- [x] Entry points: Practice home journey card → 6.11 (was the course);
      student home hero level → 6.11 (button + hint "Opens your journey",
      only when the course has levels); More → My progress (signed in)
- [x] Backend — `TeachingModule.summary`, `required_practice_days`,
      `reflection_lesson` (reflection lessons of the course only),
      `icon`; migration teachings 0010 (**not applied**); dashboard series
      form module rows + admin inline gain the fields.
      `studies.LevelCompletion` (contact, module, enrolment, started_at,
      completed_at, lessons / practice days / reflections snapshot; unique;
      written once — what certificates key on) and
      `studies.LevelOpenSubscription`; migration studies 0002 (**not
      applied**); both in the Django admin. `mobile_api/journey.py` (rules,
      D-187/D-188) + `journey_api.py`: `journey/`, `journey/levels/<id>/`,
      `journey/levels/<id>/notify/` (POST / DELETE, 409 unless locked),
      `journey/completed/`, `student/progress/`; empty-state payloads for
      no enrolment / curriculum / levels. Completion and level-open
      notices are synced on journey reads, lesson completion
      (`learning/lessons/<id>/progress/`, `teachings/<slug>/progress/`)
      and practice logs; a level-open notice is an inbox `Notification`
      (`type: level_open`) plus best-effort push (D-171, D-190)
- [x] Translations: 83 new strings in en / fr / es / de / pt; the journey
      card's screen-reader line now says it opens the journey
- [x] Tests: `test/journey_test.dart` (25: map states + semantics + 48px
      + RTL mirror, routing to level / progress / completed, empty states,
      level checklist + primary action, done level, lessons-in-level reuse
      + prerequisite sheet, locked "left to open it", notify toggle calls
      the API on / off and reverts on failure, progress sections + mentor
      Message disabled / absent + no-enrolment state, completed levels +
      next, 320×568 at 1.6× for every page and the map right-to-left);
      `student_home_test.dart` +2 (hero level → journey, no link without
      levels); `practice_session_test.dart` journey card → 6.11.
      `flutter analyze` clean, 732 tests pass. No native package added.
      Backend `mobile_api/test_journey.py` written, **not run**
- [ ] Run `mobile_api/test_journey.py` (and the suites touched by the sync
      hook: `test_continue_learning.py`, `test_practice_session.py`,
      `test_practice_tracking.py`, `test_courses.py`)
- [ ] Run `migrate` for teachings 0010 and studies 0002 on each Neon
      branch; set levels' practice days / reflection / summary / icon in
      the dashboard, and point each level's first lesson at the previous
      level's last (D-142)
- [ ] Settle D-07 (the completion rule as built is D-187) and D-06

### D5d · Practice — phase 4 (certificates) (canvas section 6: 6.19–6.22)
- [x] Rules (D-168, D-191): issued automatically — a level certificate
      when a `LevelCompletion` is written (and for older completions on the
      next journey read), a course certificate when every lesson the
      student can see is done (for the enrolment's course, every level
      too). One per student and level / course. ID JCF-C-YYYY-NNNN from a
      per-year counter under a row lock; holder name = the contact's
      `full_name` when issued, title a snapshot
- [x] 6.19 Certificates (`/practice/certificates`): gold-tile rows with
      title, programme / "Course" · date, Issued / Revoked badge (words +
      colour); the level in progress faded with "68% complete"; empty state
      on how to earn one; footer note; "Verify a certificate" (header icon
      and button)
- [x] 6.20 Certificate (`/practice/certificates/:code`): cream card with
      gold frame, logo, "Certificate of completion", holder, achievement,
      "of the <programme>", issued date, ID and a QR of the verification
      link (`qr_flutter`, D-195); read as one summary. Download PDF and
      Share; a revoked certificate shows a note and no actions (D-192)
- [x] 6.21 Download & share: Download PDF fetches the server PDF and hands
      it to the share sheet (Save to Files, print, mail — D-196) with
      "<file> is ready"; sheet with Download PDF, Save as image (card
      captured to PNG, saved with `gal`, permission asked on save), Share
      image and link, Copy verification link, More options (link)
- [x] 6.22 Verify (`/verify-certificate`, `/verify/:code`, full screen,
      signed out too): camera preview with corner frame (`mobile_scanner`
      behind `CertificateScanner`), typed-ID fallback with validation,
      "not a JCF certificate" for other QR codes; camera refused → "Camera
      access is off" + Open settings; no camera → typing only. Result:
      seal, Verified / Revoked badge, title, the four public facts
      (awarded to, achievement, issued, ID), privacy note, Scan another;
      unknown ID → "We couldn't find this certificate" with no details
- [x] Entry points: More → Certificates (signed in); Completed levels
      (6.18) "View certificate" per level with one; course progress (5.12)
      card shows ready / revoked + View certificate (supersedes D-145's
      rule-only card); student progress (6.15) "Your certificates"
- [x] Native: `mobile_scanner` ^7.5.0, `qr_flutter` ^4.1.0; iOS
      `NSCameraUsageDescription` (and the photo-library text now names
      certificates); Android `CAMERA` + `android.hardware.camera`
      not required. `flutter build ios --simulator --debug` succeeds
- [x] Backend — `studies.Certificate` (code, year/number, contact, kind
      level|course, module / series / level_completion SET_NULL,
      level_number, title, context_title, holder_name, issued_at,
      revoked_at / reason / by, revision, pdf + pdf_revision; unique per
      year+number, contact+module (level), contact+series (course)) and
      `studies.CertificateCounter`; migration studies 0003 (**not
      applied**). `studies/certificates.py` (issuing, codes, revoke /
      restore / refresh name, JSON, reportlab PDF A4 landscape with QR,
      Inter fonts so ɛ / ɔ / ŋ print, cached in default storage per
      revision). Hooks in `journey.py` (level, backfill, practice-log
      course check) and lesson completion (`sync_after_activity(contact,
      teaching)`); `journey/completed/` and level detail carry
      `certificate_code`; `series/<slug>/progress/` carries
      `certificate.code / status`. Endpoints `certificates/`,
      `certificates/<code>/`, `certificates/<code>/pdf/` (owner; 410 when
      revoked), public `verify/<code>/` (30/min per IP, D-193). Public
      page `/verify/` + `/verify/<code>/` on the API host (no login,
      noindex, branded). Dashboard Students → Certificates (sidebar):
      search, status / kind filters, revoke with reason (modal), restore,
      update name, staff PDF. Django admin for both models.
      `reportlab==4.4.10` added to requirements.txt.
      `CERTIFICATE_VERIFY_BASE_URL` setting
- [x] Translations: 67 new strings in en / fr / es / de / pt
- [x] Tests: `test/certificates_test.dart` (37: ID parsing; list with
      level / course / revoked / in progress + semantics; empty state;
      card facts + QR + summary label; Download PDF calls the repo and the
      share sheet, failure message; revoked has no actions; malformed
      route; share sheet's five options each calling the fake; photo
      permission refused; verify valid / revoked / not found / non-JCF QR /
      scan another / typed ID wrong then right / camera refused + Open
      settings / no camera / `/verify/<id>` signed out; entry points from
      completed levels, student progress and More; 320×568 at 1.6× for
      every page and the share sheet; RTL); `courses_test.dart` +2
      (ready → certificate, revoked); `home_screens_test.dart` More shows
      Certificates signed in only. `flutter analyze` clean, **771 tests
      pass**. Backend `mobile_api/test_certificates.py` written, **not
      run**
- [ ] Run `mobile_api/test_certificates.py` (and `test_journey.py`,
      `test_courses.py`, `test_continue_learning.py`,
      `test_practice_session.py` — the sync hooks changed)
- [ ] Run `migrate` for studies 0003 on each Neon branch; `pip install -r
      requirements.txt` (reportlab) on every host
- [ ] **Set `CERTIFICATE_VERIFY_BASE_URL`** to `https://<api host>/verify/`
      until the website has its page — the default
      (`PUBLIC_SITE_URL/verify/`) is a 404 today, and the URL is printed
      into every QR. Website follow-up: build
      jancosmicfoundation.org/verify/<id> reading the public JSON
      (`/api/mobile/v1/verify/<id>/`), then switch the setting (QRs
      already printed keep pointing at the API host page, which stays)
- [ ] Device checks: scan a printed and an on-screen QR (iPhone + Android);
      deny the camera then allow it in Settings; Download PDF → Save to
      Files (iOS) / Drive or Downloads (Android), and print; Save as image
      (photo permission prompt, then Photos); Share image to WhatsApp; Copy
      link; open the PDF and check the QR scans; a Twi name with ɛ / ɔ on
      the PDF; revoke in the dashboard and see it in the app and on the
      public page
- [ ] Universal / app links for `/verify/<id>` (the route exists in the
      app; no associated domains are configured) and a guest entry point to
      the scanner (today it is reached from Certificates, signed in)
- [ ] Settle D-168–D-170 (as built: D-191–D-197)

**Section 6 · Practice is complete in code** (phases 1–4, designs
6.1–6.22). Device checks and backend test runs above and in D5–D5c remain.

### D6 · Programs — phase 1 (integrity & my registrations) (canvas section 7: 7.23–7.28)
- [x] Backend integrity (the live payment path), `programs/services.py`:
      rooms = ceil(people / `AccommodationTier.beds_per_room`) (default 1,
      the old meaning), always taken with one conditional F() UPDATE;
      `Program.capacity` (people) enforced at registration and at
      confirmation, counting unpaid holds (D-208); unpaid registrations
      hold seats and rooms 24 h (`expires_at`, `rooms_held`, D-15), new
      status `expired`; `manage.py expire_registrations` + lazy expiry in
      the endpoints; one lock order everywhere (programme → registration →
      tier), the earlier registration row lock kept; a payment for an
      expired / cancelled registration is recorded with its receipt and
      confirmed only if places are still free, else flagged for staff
      (D-207). Webhook (`causes.services.confirm_registration_payment`) and
      app verify pass the Paystack transaction; one reference per payment
      and metadata-first matching unchanged
- [x] Models: `Participant` (position, name, age group, relationship,
      phone, email, answers, add-ons, unique code `JCF-2026-00142-2`,
      checked_in_at; booker = participant 1), `ReceiptCounter`;
      `Registration` price-line snapshot, rooms_reserved, expires_at,
      paid_at / amount_paid / channel / brand / card_last4, receipt_number,
      payment_issue, cancelled_at; `Program` venue_address, latitude,
      longitude (D-206), max_people_per_registration (D-198, default 6),
      free_cancellation_until. Migrations programs 0003 (schema) + 0004
      (data: participants, rooms, holds — D-211), **not applied**
- [x] Endpoints: `registrations/mine/?when=upcoming|past` (+ counts; no
      `when` = the old list), `registrations/<ref>/` (participants, rooms,
      lines, payment, receipt, cancel_rule), `registrations/<ref>/cancel/`
      (D-209; 403 `contact_centre`), `registrations/<ref>/receipt.pdf`
      (reportlab, D-210); register / initialize / verify return codes
      `full`, `rooms_sold_out`, `too_many_people`, `expired`; programme
      detail adds seats_left, is_full, venue fields,
      my_registration_reference. Registration-level QR kept for older apps
- [x] Dashboard: venue address + coordinates, max people, free
      cancellation on the programme form; beds per room on tiers (and held
      rooms shown); registrations show participants with codes, rooms,
      receipt + method, held-until, Expired and follow-up badges; staff
      cancel uses the service (releases held or confirmed rooms, flags
      refund due). Admin: participants inline, receipt counter
- [x] 7.25–7.27 My registrations (`/programs/registrations`, `?tab=past`):
      unpaid card with held-until + Finish paying, Next up hero with QR
      cards / Details, Upcoming · n / Past · n segments, date-tile rows with
      status and quick action; past rows with picture and Attended / Ended
      / Cancelled / Not paid in time (D-214); empty and signed-out states
- [x] 7.28 Registration detail (`…/<ref>`): status + when badges, dates,
      venue + address, Directions (`DirectionsLauncher`), held-until +
      Finish paying / I have paid, people with per-person QR, rooms (count
      reserved, numbers at check-in — D-200), price lines, paid with,
      receipt link, Cancel my place by rule or "contact your centre"
- [x] 7.23 QR cards (`…/<ref>/cards?person=n`, full screen): one swipeable
      card per person (`qr_flutter`, payload = participant code), tier and
      add-ons, n of m + dots, brightness raised (`CardBrightness`,
      `screen_brightness`), opened from Hive first so they work offline
      (D-212), cleared on sign-out
- [x] 7.24 Receipt (`…/<ref>/receipt`): number, paid on, method ••• digits,
      registration, lines, total; Share (text) and Download PDF (server PDF
      → share sheet)
- [x] Entry points: More → My registrations; programme page "View my
      registration"; register sheet "View my registration" after
      confirming. Register sheet: people capped per programme, "full" /
      rooms / too-many messages, Full button state; Paystack decimals sent
      as strings now parse (`jcf_models`)
- [x] Native: `screen_brightness` ^2.1.12. `flutter build ios
      --simulator --debug` succeeds
- [x] Translations: 90 new strings in en / fr / es / de / pt
- [x] Tests: `test/programs_registrations_test.dart` (35: models + decimal
      strings + directions links; upcoming / past / tab / empty / guest /
      quick action; detail sections, directions, cancel allowed + blocked
      by date, offline save, per-person QR, receipt link, unpaid; cards
      swipe + brightness raise/restore, offline from cache, offline none,
      unpaid; receipt lines, PDF, share; programme page link; register
      sheet full / rooms / people cap; 320×568 at 1.6× for every page and
      RTL). `flutter analyze` clean, **806 tests pass**. Backend
      `programs/test_integrity.py` written, **not run**
      (`programs/tests.py` cancel test updated for `rooms_reserved`)
- [ ] Run `programs/test_integrity.py`, `programs/tests.py`,
      `mobile_api/test_payment_integrity.py`
- [ ] Run `migrate` for programs 0003–0004 on each Neon branch; schedule
      `python manage.py expire_registrations` every 15 minutes (Render cron)
- [ ] Device checks: QR cards in airplane mode after one online open;
      brightness up and back; scan a card at the gate; Directions on iPhone
      and Android; receipt PDF Save to Files / print
- [ ] Settle D-206–D-214

### D6b · Programs — phase 2 (discover) (canvas section 7: 7.1–7.6)
- [x] Backend: `Program.program_type` (retreat / course / workshop /
      gathering, D-215), `centre` FK (null = foundation-wide), `is_online`,
      `online_link` (sent only with a confirmed place), `summary`,
      `whats_included` (list), `is_featured`; `Program.from_price()`
      (D-216) and `price_varies()`. Migration programs 0005, **not applied**
- [x] `programs/` card adds type, summary, centre {name, city}, is_online,
      is_featured, from_price, price_varies, state (registered / closed /
      opening_soon / full / open, D-218), places_left (one annotated
      query), capacity, registration window, eligible. Filters: `type`,
      `centre`, `city`, `online`, `include_online`, `from` / `to`, `cost`,
      `eligible_only`, `featured`, `q`, `include_past`; soonest first;
      ended programmes left out. Signed-in members also see students-only
      programmes, not eligible (D-217). New `programs/facets/` (types,
      cities, online count). Detail adds whats_included, state, eligible,
      online_link; a member opens a students-only programme (guests still
      403). Global search matches summary / venue / place / centre, skips
      ended programmes, sends program_type + is_online
- [x] Dashboard: type, centre, summary, what's included (one per line),
      held online + joining link (validated), featured on the programme
      form; type / centre / online on list and detail
- [x] 7.1 Programs home: header with finder + search, featured hero (else
      the first open programme), type chips → list, My registrations strip
      (n upcoming · next title; guest "Sign in to see yours"), Open for
      registration carousel, Coming up rows, empty state, pull to refresh
- [x] 7.2 Finder (`/programs/find`): what (type tiles, Not sure yet), where
      (centre-city chips + include online), when (any / this month / next 3
      months / pick dates); "Show n programmes" from the server → list
- [x] 7.3 Search (`/programs/search`): recent searches on the device,
      results with the match highlighted, count, empty state → finder
- [x] 7.4 Filters sheet: type + Online, centre city, cost, dates, "Only
      programmes I can join", Clear all, "Show n programmes" (server count
      of the draft, debounced)
- [x] 7.5 List (`/programs/browse?…`, the query in the URL): cover cards
      with state badge, dates · place, type / audience / online badges,
      price; filter button with count; Show more pages; empty → clear
- [x] 7.6 Programme detail: hero + back, type / audience / online badges,
      When / Where / Who / Places facts, students-only note, summary and
      description, venue + Directions, online note or Join online, what's
      included, where you'll stay (tiers, beds, per person, sold out), what
      it costs; pinned bar with from-price and Register (sign in first;
      opens the existing register sheet) / Registered — view / For students
      / Registration closed / Full / Opens <day>. Guest on a gated
      programme: "For members" + Sign in. Schedule teaser waits for phase 3
- [x] Translations: 94 new strings in en / fr / es / de / pt
- [x] Tests: `test/programs_discover_test.dart` (34: query round trip;
      home hero / chips / strip / guest / empty; finder count, type, city,
      dates, in person; search highlight + recent + empty; filter sheet
      counts, can-join, clear, apply; list state badges + empty; detail
      open / guest / registered / closed / full / opening soon / not
      eligible / members-only 403 / online; 320×568 at 1.6× for every page,
      the sheet and RTL). `flutter analyze` clean, **840 tests pass**.
      Backend `mobile_api/test_programs_discover.py` written, **not run**
- [ ] Run `mobile_api/test_programs_discover.py`, `mobile_api/tests.py`
      (ProgramTests), `mobile_api/test_search.py`, `programs/tests.py`
- [ ] Run `migrate` for programs 0005 on each Neon branch; set type /
      centre / summary on existing programmes
- [ ] Settle D-215–D-219

### D6c · Programs — phase 3 (registration wizard) (canvas section 7: 7.7–7.16)
- [x] Backend models: `ProgramSession` (schedule), `TierWaitlist`;
      `CostLineItem.is_optional` / `description` / `age_groups` (D-220,
      D-221); `AccommodationTier.photo`; `Program.guidelines_text` /
      `cancellation_policy_text`; `Registration.consented_at`;
      `Participant.option_ids`. Migration programs 0006, **not applied**
- [x] One price computation: `Program.price_lines(quantity, tier,
      participants)` via `services.price_quote`, used by the quote and by
      `create_registration` (no drift). Lock order, holds, people-based
      capacity and atomic rooms unchanged
- [x] API: `programs/<slug>/quote/`, `programs/<slug>/schedule/`,
      `programs/<slug>/tiers/<id>/waitlist/` (POST / DELETE);
      `register/` takes the wizard payload (participants with options,
      answers validated against `form_schema`, consent required, codes
      `closed` / `not_open` / `consent_required` / `invalid` /
      `invalid_options`); detail adds prefill, session_count, texts, tier
      photo / total / on_waitlist, cost line flags. Released rooms notify
      waitlisters once (inbox + push best effort)
- [x] Dashboard: schedule card (add / remove sessions), fee form with
      optional add-on, description and age groups, tier photo and
      description, waitlist counts, guidelines / policy on the programme
      form, schema types validated; admin inlines for sessions + waitlist
- [x] App: wizard `/programs/<slug>/register` (D-228): header "Step n of
      4" (announced), 7.8 details (all field types, prefilled, validated),
      7.9–7.12 just me / me and others, person sheet (name, age group,
      relationship, optional phone / email, per-person answers), max per
      programme, options per person; 7.13 / 7.14 room cards (photo, beds,
      "3 people → 2 rooms", availability, price) with waitlist join /
      leave; 7.15 live cost bar (debounced quote) + breakdown sheet; 7.16
      review with edit links and both agreements; continue → register →
      phase-1 payment hand-off (`registration_payment.dart`); refusals
      return to their step. 7.7 schedule screen + preview on 7.6.
      `register_sheet.dart` deleted
- [x] Translations: 123 new strings in en / fr / es / de / pt
- [x] Tests: `test/programs_wizard_test.dart` (32); `flutter analyze` clean, **869 tests pass**; the old sheet's 3 tests
      removed from `programs_registrations_test.dart`. Backend
      `programs/test_wizard.py` written, **not run**; existing register
      tests updated to send consent
- [ ] Run `programs/test_wizard.py`, `programs/test_integrity.py`,
      `programs/tests.py`, `mobile_api/tests.py`
- [ ] Run `migrate` for programs 0006 on each Neon branch
- [ ] Settle D-220–D-229

### D6d · Programs — phase 4 (payment & outcome) (canvas section 7: 7.17–7.22)
- [x] Backend: `initialize_transaction(channels, callback_url)`;
      `verify_transaction(failure=…)` keeps Paystack's status / gateway
      response. `initialize/` takes `channel` (D-230), sets `callback_url`
      (`PAYMENT_RETURN_URL` or `/api/mobile/v1/payments/return/`, a public
      "return to the app" page), clears the last failure; already
      confirmed → code `confirmed`. New `registrations/<ref>/status/`
      (pending / confirmed / failed / expired / cancelled /
      paid_not_confirmed, reason, Paystack message, `no_money_taken`,
      receipt, masked method, expires_at), rate-limited Paystack check
      that confirms through the webhook path (D-231, D-232). Verify records
      failure reasons. Confirmation notice once, inbox + push (D-233)
- [x] Models: `Program.before_you_go`; `Registration.payment_method_requested`,
      `payment_failure_status`, `payment_failure_reason`,
      `payment_checked_at`, `confirmation_notified_at`. Migration programs
      0007, **not applied**. Dashboard: "Before you go" on the programme form
- [x] Payment rules unchanged: one Paystack reference per payment,
      registration from metadata, webhook confirms with the app closed,
      late payments recorded + flagged (never overbooked), 24 h holds, lock
      order programme → registration → tier
- [x] App, reusable `lib/features/payments/` (for giving and the shop
      later): 7.17 method (mobile money / card, amount, Paystack lock
      note), 7.18 Paystack page in a `webview_flutter` web view that closes
      at the callback URL (Close = not completed, never paid), 7.19
      processing with live-region steps and back-off polling → 7.20
      success (receipt, masked method, Paystack ref) / 7.21 failed (reason,
      "no money taken" only from the server, held until, try again, other
      method, cancel) / pending ("we'll notify you"). Web view, clock and
      poll policy behind providers
- [x] App, programmes: `/programs/registrations/<ref>/pay` (wizard
      hand-off and "Finish paying" from 7.28) and `/…/confirmed` 7.22
      (programme, dates, venue, people, before you go, QR cards, Add to
      calendar via `add_2_calendar`, details). Old "I have paid" flow
      removed. iOS calendar / contacts usage strings; Android calendar
      `<queries>`
- [x] Translations: 53 new strings in en / fr / es / de / pt (9 obsolete removed)
- [x] Tests: `test/payments_test.dart` (33); `flutter analyze` clean,
      **901 tests pass**; `flutter build ios --simulator --debug` builds.
      Backend `mobile_api/test_payment_checkout.py` written, **not run**
- [ ] Run `mobile_api/test_payment_checkout.py`,
      `mobile_api/test_payment_integrity.py`, `programs/test_*.py`
- [ ] Run `migrate` for programs 0007 on each Neon branch; set
      `PAYMENT_RETURN_URL` if the API sits behind a proxy
- [ ] Test the web view against Paystack test mode on a device (MoMo
      prompt, card 3-D Secure, callback close); settle D-230–D-233

### D6e · Events — phase 5 (canvas section 8: 8.1–8.7)
Sections 7–8 are now complete in code (Programs phases 1–5).
- [x] Backend models: `Activity.category` (centre / online / programme /
      special_day, blank derived on save, D-234), `centre` FK (blank =
      foundation-wide), `program` FK, `repeats_weekly`, `repeats_yearly`,
      `repeat_until`, `online_url`. Special days are Activities (always
      public, all day, D-235). Migration activities 0006 (+ category
      backfill), **not applied**. `activities/recurrence.py` expands
      series per occurrence in local time (cap 60, D-237)
- [x] Backend API: `activities/upcoming/` takes `category`, `centre`
      (id | mine), `include_special_days`, `from`/`to`; one row per
      occurrence (`occurrence_key`, `recurrence`), programmes as
      programme entries (D-236), `my_centre` when asked. Rows carry
      `centre` (address, coordinates, leader), `online_join` (D-239).
      `activities/calendar/` counts by category per day (multi-day
      programmes on each day). Detail dated at the next occurrence or
      `?on=`. New `centres/<id>/events/` (weekly + coming up, 8.6)
- [x] Dashboard: activity form gains category, centre, programme, all day,
      weekly + last date, format, platform, joining link; list shows
      category / centre / recurrence. New Special days list + form
      (`/activities/special-days/`, sidebar). Admin updated
- [x] App: 8.1 month calendar with a dot per category, legend, spoken
      day counts, opens on today with the day's events below; 8.2 chips
      All / My centre / Online / Live / Special days / Programmes / In
      person, category stripe and recurring line on cards, special days
      link (D-240); 8.3 full event page at `/activities/:id` (hero, share,
      save, category + audience badges, date + recurrence, venue + Map →
      directions, hybrid / online join, leader, register, centre events
      link, Add to calendar, Remind me) — the detail sheet is removed;
      8.4 reminder sheet, multi-select lead times, device-only ids
      7400–7799 with the primer's permission flow (D-238); 8.5 Add to
      calendar sheet via the shared `core/device_calendar.dart` helper
      (programmes 7.22 use it too); 8.6 `/centres/:id/events`; 8.7
      `/events/special-days` with all-day "Remind me". Notification taps
      `event:/…` route to the event. Event reminders cleared on sign-out
- [x] Translations: 78 new strings in en / fr / es / de / pt
- [x] Tests: `test/events_calendar_test.dart` (35) + updated
      `test/upcoming_activities_test.dart`; `flutter analyze` clean, **936 tests pass**. Backend `mobile_api/test_events_calendar.py` written,
      **not run**
- [ ] Run `mobile_api/test_events_calendar.py` and
      `mobile_api/test_upcoming_activities.py`; run `migrate` for
      activities 0006 on each Neon branch
- [ ] Device checks: reminders fire at the chosen lead times (iOS and
      Android, app closed) and a tap opens the event; turning reminders
      off removes them; the practice / alarm reminders are untouched;
      Add to calendar opens the system editor with times, place, notes and
      (iOS) the alert; Map opens Apple / Google Maps at the centre;
      joining link opens the meeting app; calendar dots and VoiceOver /
      TalkBack day labels; 320-wide phone at largest text
- [ ] Staff: enter centres' weekly gatherings and the year's special days
      in the dashboard; decide whether ProgramSession moves into Activity
      (D-227, D-236)

### D7 · Live streaming & replays (section 9)
Section 9 (9.1–9.14) is complete in code; device checks below.
- [x] Gap analysis: 9.3 / 9.4 player, captions, full screen, chat with
      pinned + report / block, waiting room countdown and access gate
      already existed (design 4.6). Built: 9.1 hub, 9.2 stream detail,
      9.5 upcoming, 9.6 reminder confirmation, 9.8 live giving, 9.9 ended,
      9.10–9.12 replays, 9.13 restricted page; aligned 9.7 (host badge,
      announced slow mode with a countdown on Send, Copy text, "Hide
      messages from …") and 9.14 (tips card, chat open, refresh at zero)
- [x] Backend models: `LiveSession.cause` (FK, optional), `giving_enabled`,
      `replay_published`, `replay_chapters` (JSON); new
      `LiveReplayProgress`; `Donation.live_session` (FK). Migrations
      activities 0007 and causes 0005, **not applied**. Admin list shows
      the new flags
- [x] Backend API: `live/` (hub), `live/upcoming/?category=`,
      `live/replays/?category=&page=`, `events/<id>/replay-progress/`,
      `events/<id>/give/` (Paystack initialize, channel + callback),
      `events/<id>/give/<ref>/status/` (rate-limited verify → recorded by
      `record_paystack_donation`, which now also reads `live_event_id` and
      `is_anonymous` from metadata, so the webhook records the stream too,
      and posts a generic thank-you in chat while live, D-243).
      `events/<id>/live/` gains `giving`, `joined_count`,
      `replay.chapters`, `replay.progress_seconds`
- [x] App: routes `/live`, `/live/upcoming`, `/live/replays`,
      `/live/replays/:id`, `/live/replays/:id/play?t=`; stream reminders
      are device-only in 7400–7799 through the events' reminder service
      (`saveFor`), tap opens `/live/<id>`; Add to calendar via
      `core/device_calendar.dart`; give sheet → shared `PaymentFlow` above
      the player (stream keeps playing); replay player with chapters,
      speed, captions, chat as it happened, progress on device + server;
      More → "Live & replays"; home live cards open the player for a live
      destination
- [x] Translations: 101 new strings in en / fr / es / de / pt
- [x] Tests: `test/live_streaming_test.dart` (new) + `test/live_player_test.dart`
      (harness updated); `flutter analyze` clean, **975 tests pass** (was 936).
      Backend `mobile_api/test_live_replays_giving.py` written, **not run**
- [ ] Run `mobile_api/test_live_replays_giving.py` and
      `mobile_api/test_live.py`; run `migrate` for activities 0007 and
      causes 0005 on each Neon branch
- [ ] Device checks: give during a live stream on iOS and Android (mobile
      money and card, the stream keeps playing under the checkout, the
      thank-you appears in chat, the gift shows in Donations with the
      stream); stream reminders fire at the chosen lead times with the
      app closed and open the player; replay resumes on a second device
      for the same member; chapters / speed / captions on a real HLS
      replay; full screen in landscape; waiting room opens the stream by
      itself at the start; VoiceOver / TalkBack on the give sheet and
      reminder chips; 320-wide phone at largest text
- [ ] Staff: set a cause on live sessions that raise for one; enter replay
      chapters; untick "replay published" until a replay is checked;
      decide D-245 (replays in Continue watching) and D-246 (replay-ready
      notification)

### D8 · Online Q&A & meetings (section 10)
Section 10 (10.1–10.14) is complete in code; device checks below.
- [x] Gap analysis: nothing of section 10 existed — no RSVP, questions,
      votes or attendance models or endpoints, and the live player's
      Questions tab was hidden (D-99). Reused: online `Activity` as the one
      source (D-14), `online_url` gating, the live player + replay player,
      the events' device reminders (7400–7799), `core/device_calendar.dart`,
      `eventLinkOpenerProvider`, the engagement inbox + push helper
- [x] Backend models: `Activity.session_type`, `questions_enabled`,
      `meeting_id`, `meeting_passcode`, `recording_url`,
      `recording_duration_seconds`; new `SessionRSVP`, `SessionQuestion`,
      `SessionQuestionVote`, `SessionAttendance`
      (`activities/session_models.py`). Migration activities 0008,
      **not applied**. Admin registered
- [x] Backend API (`mobile_api/sessions_api.py`): `sessions/`,
      `sessions/<id>/`, `…/rsvp/` (PUT/DELETE), `…/questions/` (GET
      top/new/answered, POST), `…/join/` (link + ID + passcode only for
      people who may attend, inside the window; `opening: true` notes
      when they left), `…/attendance/`, `…/recording/`; `questions/mine/`,
      `questions/upvoted/`, `questions/<id>/` (GET/PATCH/DELETE own in
      review), `questions/<id>/vote/` (toggle). `events/<id>/live/` gains
      `questions {enabled, open}`
- [x] Dashboard: Activities → "Q&A & attendance" per online session
      (`/activities/<id>/session/`): approve, hide with a reason / merge,
      answering now (one at a time), mark answered with recording time and
      written answer (notifies the asker once), RSVP counts, attendance
      list with host marks that win (D-19); session fields on the form
- [x] App (`lib/features/sessions/`): 10.1 list, 10.2 detail, 10.3 RSVP
      sheet, 10.4 ask / edit, 10.5 queue, 10.6 question, 10.7 upvoted,
      10.8 my questions (edit, withdraw, reasons), 10.9 live player
      Questions tab (`/live/<id>?tab=questions`), 10.10 join, 10.11
      leaving sheet (platform from the link host), 10.12 attendance,
      10.13 recording (chapters → replay player `?t=`), 10.14 reminders.
      Entry points: Live hub row, More, event detail
- [x] Translations: 225 new strings in en / fr / es / de / pt
- [x] Tests: `test/online_sessions_test.dart` (new),
      `test/live_player_test.dart` (Questions tab); `flutter analyze` clean,
      **1024 tests pass** (was 975). Backend `mobile_api/test_sessions.py`
      written, **not run**
- [ ] Run `mobile_api/test_sessions.py`; run `migrate` for activities 0008
      on each Neon branch
- [ ] Device checks: Zoom / Meet / Jitsi links open their apps from the
      leaving sheet; coming back opens attendance; passcode copied;
      reminders fire with the app closed and open the session; VoiceOver /
      TalkBack on upvotes and the RSVP radios; 320-wide phone at largest
      text
- [ ] Staff: mark sessions "Questions open", add meeting ID / passcode,
      moderate questions, set answer times so recordings get chapters;
      decide D-253 (per-session notification toggles) and D-255
      (questions on repeating sessions)

### D9 · Consultations & guidance (sections 11–12)
Sections 11 (11.1–11.16) and 12 (12.1–12.11) are complete in code, except
guidance attachments (12.5, D-267); device checks below.
- [x] Gap analysis: section 11 had only a date-only `Consultation`
      (mode, `scheduled_date`, status, note) behind `appointments/` +
      `appointments/book/` and a one-dialog screen at `/appointments` — no
      slots, times, proposals, history, reschedule / cancel, join,
      reminders or notifications. Section 12 had nothing: the Guidance
      tile said "Coming soon" and `members.Inquiry` is a staff-only note.
      Reused: event device reminders (7400–7799), `core/device_calendar.dart`,
      `eventLinkOpenerProvider` (join link, `tel:`), the programmes'
      directions launcher, the engagement inbox + push helper
- [x] Backend models: `Consultation` gains centre, topic, first_time,
      contact_phone, `starts_at` (confirmed), `requested_start`,
      `duration_minutes`, proposal (`proposed_start`, note, `answer_by`),
      `location_note`, `meeting_url`, cancellation (by, reason, note, at),
      `follow_up_of`, `staff_notes` (never in the API), `source`; status
      `proposed` added. New `ConsultationHours` (weekly slots per centre,
      blank = video) and `ConsultationEvent` (history, who changed it).
      New app `guidance`: `GuidanceCategory` (6 seeded), `GuidanceRequest`
      (reference G-YYYY-NNNN), `GuidanceMessage` (read state). Migrations
      consultations 0003, guidance 0001–0002, **not applied**
- [x] Backend API: `consultations/options/`, `…/availability/`,
      `…/slots/`, `consultations/` (GET upcoming/past, POST),
      `consultations/<id>/`, `…/reschedule/`, `…/cancel/`, `…/accept/`,
      `…/join/` (link only from 15 min before to the end);
      `guidance/options/`, `guidance/` (GET by status, POST),
      `guidance/<id>/`, `…/read/`, `…/messages/`, `…/withdraw/`,
      `…/close/`, `…/helpful/`. Own records only (others 404). Old
      `appointments/` endpoints left for old builds
- [x] Dashboard: Consultations list with tabs (needs action / waiting for
      member / confirmed / past) and a detail page to confirm (with video
      link or "where to go"), suggest another time, keep the time on a
      move, cancel, complete, and keep private notes; hours in Django
      admin. Guidance inbox (`/guidance/`, permission
      `guidance.view_guidancerequest`) with thread, reply (optional
      suggested teaching), "with the master" and close. Every office
      action notifies the member (inbox + push), never with the topic or
      the letter
- [x] App (`lib/features/consultations/`, `lib/features/guidance/`): 11.1
      home, 11.2 information, 11.3–11.7 booking wizard (type and centre,
      month of free days, crossed-out taken times, details, review), 11.8
      sent, 11.9 / 11.11 my consultations + follow-up, 11.10 / 11.12
      detail with status steps and accept / pick another, 11.13
      reschedule, 11.14 cancel, 11.15 join, 11.16 automatic reminders
      (a day and 15 minutes before) + add to calendar; 12.1 home, 12.2–12.6
      new request (draft saved on the device), 12.7 sent, 12.8 my requests,
      12.9–12.11 thread (add, withdraw, reply letter, helpful, close,
      follow-ups). More tiles, member home shortcut and the student
      mentor card open them; `/appointments` redirects
- [x] Translations: 271 new strings in en / fr / es / de / pt
- [x] Tests: `test/consultations_test.dart`, `test/guidance_test.dart`
      (new), `test/home_screens_test.dart` (tiles, shortcut);
      `flutter analyze` clean, **1100 tests pass** (was 1024). Backend
      `mobile_api/test_consultations.py`, `mobile_api/test_guidance.py`
      written, **not run**
- [ ] Run both backend test files; `migrate` consultations 0003 and
      guidance 0001–0002 on each Neon branch
- [ ] Staff: add consultation hours per centre (and video) in admin; set
      `CONSULTATION_OFFICE_PHONE`; give the guidance team the guidance
      permissions; settle D-257–D-270
- [ ] Device checks: reminders fire with the app closed and open the
      consultation; calendar entry; join link opens Meet / Zoom; `tel:`
      fallback; VoiceOver / TalkBack on the calendar days and slots;
      320-wide phone at largest text
- [ ] Not built: guidance attachments (D-267), SMS on confirmation
      (D-263). (Tapping an inbox notification to open its screen: done in D10)

### D10 · Notifications & centre finder (sections 13–14)
Sections 13 (13.1–13.7) and 14 (14.1–14.10) are complete in code; device
checks and backend test runs below.
- [x] Gap analysis: 13.1 / 13.2 / 13.5 — the section 4 list had no "All
      pinned", no pinned page, no pin end date, and opened a sheet, not a
      page. 13.3 / 13.4 / 13.6 / 13.7 — the inbox was a plain list with no
      groups, types, filters, routing, detail, delete, mark all or
      preferences; creators sent ad-hoc `data` (some with a route, most
      without). 14.1–14.10 — no finder, no centre API; "Find a centre"
      opened the website (D-95); `/centres/<id>/events` existed (8.6)
- [x] Backend contract (D-271): `engagement/notify.py`
      (`notification_data`, `deliver`, `deliver_many`, topics,
      `ALWAYS_SENT`); every creator now uses it — announcements broadcast,
      guidance reply, consultation office actions, Q&A answered, group
      decisions, staff compose, level open, registration confirmed,
      waitlist room freed, and the new certificate-issued notice
- [x] Backend models: `Announcement.pinned_until`, `NotificationPreference`
      (engagement 0009); `Centre.kind / area / wheelchair_access /
      childrens_programme / directions_note / first_visit_note /
      timezone_name / office_days / office_opens / office_closes` and
      `CentreFollow` (centres 0003). Migrations **not applied**
- [x] Backend API: `announcements/<id>/`, `announcements/?pinned=1`;
      `notifications/?unread=1`, `notifications/<id>/` (GET, DELETE),
      `notifications/read-all/` (returns ids), `notifications/mark-unread/`,
      `notifications/preferences/` (GET, PATCH); `centres/` (distance with
      `lat`/`lng`, `q`, `country`, `kind`, `meets`, `wheelchair`,
      `children`, countries + cities), `centres/<id>/` (service times,
      next sitting, office hours open now / next open, leader, contacts,
      group links for signed-in only, events count),
      `centres/<id>/follow/` (POST, DELETE)
- [x] Dashboard: centre form "Finder & visiting" and "Office hours" cards;
      announcement "Pinned until"; admin for follows and preferences
- [x] App: inbox grouped by day with type tiles, chips (All, Unread (n),
      Replies, Reminders), menu with Mark all as read + Undo and
      preferences; tap routing through `notification_routes.dart` (also for
      push taps, cold start, and `notification:` local payloads); 13.4
      detail with Delete; 13.7 preferences (phone permission banner, five
      topics, SMS / email chips, quiet hours sheet); 13.2 announcement page,
      13.5 pinned page, "All pinned (n)", thumbnails. Centre finder
      (`lib/features/centres/`): search with centres / cities / recent,
      list and schematic map (D-272), filters sheet with count, "Near me"
      with a primer (`geolocator`, D-272); 14.5 centre page (Directions,
      Call, Follow, next sitting, first visit, leader), 14.6 service times,
      14.7 contact, 14.8 map-app sheet (D-277), 14.9 office-hours call
      sheet (D-276), 14.10 follow card on the centre's events. All "Find a
      centre" links open the finder (D-95)
- [x] Native: `geolocator` (coarse location; iOS
      `NSLocationWhenInUseUsageDescription`, Android
      `ACCESS_COARSE_LOCATION`, launch `<queries>`);
      `flutter build ios --simulator --debug` passes
- [x] Translations: 169 new strings in en / fr / es / de / pt
- [x] Tests: `test/notifications_inbox_test.dart`,
      `test/centre_finder_test.dart` (new), `test/announcements_screen_test.dart`;
      `flutter analyze` clean, **1152 tests pass** (was 1100). Backend
      `mobile_api/test_notifications_inbox.py`, `mobile_api/test_centres.py`
      written, `mobile_api/test_journey.py` adjusted, **not run**
- [ ] Run the backend test files; `migrate` engagement 0009 and centres
      0003 on each Neon branch
- [ ] Staff: fill kind, area, facts, first-visit note and office hours for
      every centre; set weekly events as service times; settle D-271–D-279
- [ ] Push: connect FCM (a `NotificationTapSource` and `PushTokenProvider`
      implementation); honour quiet hours when sending (D-43)
- [ ] Device checks: location prompt and "Near me" on iOS / Android; map
      apps open; `tel:` / `mailto:`; VoiceOver / TalkBack on the map pins;
      320-wide phone at largest text
- [x] 14.6 "This Sunday only" note (`Activity.note_for_one_date` /
      `note_date`, activities 0009, dashboard activity form, API
      `note_for_next`) and "Add Sundays to my calendar" (weekly repeating
      calendar entry; a sheet picks the gathering when there are several
      days) — D-333. Tests: `mobile_api/test_centres.py`,
      `activities/tests.py` (form), `test/centre_finder_test.dart`,
      `test/events_calendar_test.dart`
- [ ] Not built: announcement "Remind me" / linked call to action (13.2),
      inbox retention (D-43), SMS / email delivery from the 13.7 choices

### D11 · Groups, volunteering & testimonies (sections 15–17)
Sections 15 (15.1–15.12), 16 (16.1–16.10) and 17 (17.1–17.7) are complete
in code; device checks and backend test runs below.
- [x] Gap analysis: 15 — the API had list / mine / join only (no detail,
      withdraw, leave, follow, members, notes, meeting facts, type, picture,
      leaders or decline message); `IsStudent` already admitted members
      (D-280). 16 — `VolunteerOpportunity` had no shifts, sign-ups, hours,
      approval, age or coordinator (D-56). 17 — `Testimonial` was a
      staff-entered website quote with no writer, status, consent or theme
      (D-61). App: the More tiles and the member home "My groups" opened
      Coming soon; no screens existed
- [x] Backend models: `Group` kind / image / meeting weekday, start, end,
      note / location / online / leader name / `leaders` / WhatsApp link,
      `GroupMembership.decision_note`, `GroupNote`, `GroupWatch` (groups
      0002); `VolunteerOpportunity` app fields, `VolunteerShift`,
      `VolunteerSignup`, `ServiceHours`, `Testimonial` source / contact /
      centre / title / theme / status / name display / website consent /
      consented at / suggested text / editor note / decline reason / health
      note (website 0002). Migrations **not applied**
- [x] Backend API: `groups/<id>/`, `groups/<id>/join/` (POST, DELETE),
      `leave/`, `watch/` (POST, DELETE), `members/`; `groups/mine/` adds
      `requests`; `volunteer/`, `volunteer/opportunities/` (+ `<id>/`,
      `<id>/signup/`), `volunteer/shifts/` (+ `<id>/`, `<id>/cancel/`),
      `volunteer/hours/` (GET, POST); `testimonies/` (GET for guests, POST),
      `testimonies/<id>/`, `testimonies/mine/` (+ `<id>/`, `approve-edit/`,
      `keep-original/`, `withdraw/`). New `IsAccountHolder` permission.
      Website testimonials API shows member testimonies only with consent
- [x] Dashboard: group form (type, picture, meetings, leaders, WhatsApp),
      leader-only decisions with a decline message, notes to members,
      follower count; volunteer role form (app fields), shifts page (add /
      edit — volunteers told of changes — / call off, confirm / decline
      sign-ups, mark done with absentees → hours), hours queue, testimony
      moderation queue and review (suggest edit, publish with health note,
      decline with reason, take down); sidebar links
- [x] Notifications (D-288): `group` → `/groups/<id>`; `volunteer_shift`,
      `volunteer_hours`, `testimony` added server-side and to the app's
      allowlist (`notification_routes.dart`), topics and tiles
- [x] App: `lib/features/groups/` (15.1 directory with type chips and "My
      groups" card, 15.2 search + filter sheet with count, 15.3 detail, 15.4
      join sheet, 15.5 note with ideas and 255 limit, 15.6 sent, 15.7 status
      steps + withdraw, 15.8 my groups, 15.9 member page with next meeting,
      calendar, leader note, WhatsApp, members, 15.10 full + follow + similar,
      15.11 declined + ask again, 15.12 leave sheet);
      `lib/features/volunteer/` (16.1–16.10; automatic day-before reminders,
      add to calendar, cancel, hours log / history / summary);
      `lib/features/testimonies/` (17.1–17.7; guests read; device draft
      cleared at sign-out). More tiles and member home "My groups" wired
- [x] Translations: 312 new strings in en / fr / es / de / pt
- [x] Tests: `test/groups_test.dart`, `test/volunteering_test.dart`,
      `test/testimonies_test.dart` (new), `test/notifications_inbox_test.dart`,
      `test/home_screens_test.dart`; `flutter analyze` clean, **1274 tests
      pass** (was 1152). Backend `mobile_api/test_groups_app.py`,
      `mobile_api/test_volunteering.py`, `mobile_api/test_testimonies.py`
      written and `mobile_api/test_notifications_inbox.py` adjusted, **not run**
- [ ] Run the backend test files; `migrate` groups 0002 and website 0002 on
      each Neon branch
- [ ] Staff: set group types, meetings, leaders and links; add shifts to
      volunteer roles; settle D-280–D-293
- [ ] Device checks: calendar entries, shift reminders firing the day
      before, WhatsApp link, `tel:` / maps from a shift; VoiceOver /
      TalkBack on the shift checkboxes; 320-wide phone at largest text
- [ ] Not built: testimony photos (D-283), service letter and summary share
      (D-289), in-app group chat (D-53), activity-linked shifts

### D12 · Donations & giving (section 18)
Section 18 (18.1–18.20) is complete in code; device checks, Paystack
subscription checks and backend test runs below.
- [x] Gap analysis: captions 18.1 Give home, 18.2 Causes directory, 18.3
      Cause detail, 18.4 Donation amount, 18.5 Donor details (guest), 18.6
      Donation review, 18.7 Paystack checkout, 18.8 Donation processing, 18.9
      Donation successful, 18.10 Donation failed, 18.11 Donation receipt,
      18.12 Recurring giving plans, 18.13 Set up monthly partnership, 18.14
      Recurring giving confirmation, 18.15 Manage recurring giving, 18.16
      Cancel recurring giving, 18.17 My giving, 18.18 Giving history, 18.19
      Giving transaction detail, 18.20 Annual giving summary. Before: a plain
      causes list and a donate sheet that opened Paystack in the browser with
      an "I have paid" button; no receipts, featured cause, givers count,
      updates, monthly giving, history filters or summary; More "Monthly
      partner" was Coming soon; staff could not link a cash gift to a member
- [x] Backend models (causes 0006, 0007 seeds plans): `Cause.is_featured`,
      `suggested_amounts`, `amount_impacts`, `givers_count`, `latest_update`;
      `CauseUpdate`; `GivingPlan` (D-67); `DonationReceiptCounter` (DR-,
      D-294); `MonthlyGift`; `PaystackPlan`; `Donation.receipt_number`,
      `payment_channel`, `card_last4`, `monthly_gift`, `centre`. Migrations
      **not applied**
- [x] Backend API (`mobile_api/giving_api.py`): `giving/home/`,
      `giving/causes/` (+ `<slug>/`), `giving/plans/`, `giving/give/` +
      `<ref>/status/`, `giving/receipts/<ref>/` (+ `receipt.pdf`),
      `giving/mine/summary/` (+ `<year>.pdf`, `<year>/email/`),
      `giving/mine/history/`, `giving/mine/gifts/<id>/` (+ `receipt.pdf`),
      `giving/monthly/` (GET, POST), `<ref>/status/`, `<id>/` (PATCH),
      `pause/`, `resume/`, `cancel/`, `card-link/`. Old `donations/…`
      endpoints unchanged
- [x] Payment rules unchanged (`causes/services.py`): one Paystack reference =
      one Donation; cause and member from the transaction's metadata;
      registration payments never gifts; webhook records gifts with the app
      closed; live gifts keep `live_event_id` + `is_anonymous`. Additions:
      guest name/phone from metadata, channel/last4, receipt number, member
      notification, and a server-found `monthly_gift` for subscription charges
- [x] Monthly giving (`causes/monthly.py`, D-66, D-295–D-297): card-only first
      gift through the shared checkout, subscription created server-side from
      the authorization; webhook `subscription.create`, `charge.success`
      (setup and subscription invoices, once per reference),
      `invoice.payment_failed` (notify once), `subscription.disable` /
      `not_renew`; change amount/day/cause, pause 1–3 months, resume, cancel,
      Paystack card page
- [x] Dashboard: cause form (featured, amounts, impact lines), cause updates
      on the cause page, donation form member + centre (D-69), Monthly
      partners list, Giving plans; sidebar links; admin registrations
- [x] Notifications (D-298): `donation_receipt`, `monthly_gift_charged`,
      `monthly_gift_failed` server-side and in the app allowlist, topics and
      tiles
- [x] App: `lib/features/donations/` rebuilt (give_models, give_repository,
      give_screens 18.1–18.5, give_pay 18.6–18.10 + 18.13→18.14 through the
      shared `PaymentFlow`, give_receipt_screen 18.11, monthly_screens
      18.12–18.16, my_giving_screens 18.17–18.20, give_routes); old causes
      screen and donate sheet removed; `PaymentFlow` gained details rows,
      title/button labels, channel list, note, success builder and auto-start
      (no second checkout); More "Give" and "Monthly partner" wired. Live
      giving unchanged
- [x] Translations: 201 new strings in en / fr / es / de / pt
- [x] Tests: `test/giving_test.dart` (new, 67), `test/support/give_fakes.dart`,
      `test/notifications_inbox_test.dart`; `flutter analyze` clean, **1341
      tests pass** (was 1274). Backend `mobile_api/test_giving.py`,
      `mobile_api/test_monthly_giving.py` written and
      `mobile_api/test_notifications_inbox.py` adjusted, **not run**
- [ ] Run the backend test files; `migrate` causes 0006–0007 on each Neon
      branch
- [ ] Paystack test mode: a real subscription end to end (create, charge,
      invoice failed, disable, manage link); confirm webhook events are
      enabled for the subscription events
- [ ] Staff: featured cause, amounts and impact lines, first cause updates,
      check plan names and amounts (D-67); settle D-294–D-301
- [ ] Device checks: Paystack page in the web view for card-only, PDF save
      and share sheet, VoiceOver / TalkBack on plan radios and the cancel
      sheet, 320-wide phone at largest text
- [ ] Not built: per-gift receipt email from JCF, reminder 3 days before a
      monthly gift and the MoMo monthly reminder (D-300), USD/GBP (D-70)

### D13 · JCF Organic shop (section 19)
Section 19 (19.1–19.22) is complete in code; device checks, Paystack test
mode and backend test runs below.
- [x] Captions: 19.1 Shop home, 19.2 Product categories, 19.3 Category
      products, 19.4 Product search, 19.5 Filters and sorting, 19.6 Product
      detail, 19.7 Product image gallery, 19.8 Cart, 19.9 Empty cart, 19.10
      Delivery or centre pickup, 19.11 Delivery address, 19.12 Select pickup
      centre, 19.13 Order summary, 19.14 Paystack checkout, 19.15 Payment
      processing, 19.16 Order successful, 19.17 Payment failed, 19.18 My
      orders, 19.19 Order detail, 19.20 Order tracking, 19.21 Order receipt,
      19.22 Empty orders. Before: no shop app; More “JCF Organic” was Coming
      soon
- [x] Backend `shop` app (migrations `shop/0001_initial`, `0002_default_delivery_zones`,
      `accounts/0002_alter_profile_role`, **not applied**): Category, Product,
      ProductImage (R2), ProductVariant (price + stock), DeliveryZone,
      PickupCentre, Order (JCF-SHOP-YYYY-NNNN, guest contact + access token,
      address + landmark + GhanaPost GPS, 30-minute hold, pickup code + held
      until, SR- receipt, channel/last4, rider, refund fields), OrderItem
      (snapshot), OrderPayment (one-use references), OrderEvent (history with
      who and when), ShopOrderCounter, ShopReceiptCounter
- [x] API (`shop/api.py`, `/api/mobile/v1/shop/…`): `home/`, `categories/`,
      `products/` (category, q, sort, price, in_stock, deliverable),
      `products/<slug>/`, `checkout-options/`, `quote/`, `orders/` (GET, POST),
      `orders/<ref>/`, `pay/`, `status/`, `cancel/`, `receipt.pdf`
- [x] Rules (`shop/services.py`): server re-pricing (D-302), atomic stock
      reservation that refuses short stock, fresh produce pickup only, fee by
      zone (D-304), one-use Paystack reference per attempt tagged
      `kind: shop_order` (D-303), record once per reference, paid after the
      hold → re-reserve or `refund_due` (D-305, D-308), cancel before packing
      (D-312), staff steps with pickup code check (D-310)
- [x] Payment routing: webhook routes shop payments (metadata or JCF-SHOP-
      reference) to their order after registrations and before monthly giving
      and the donation fallback; `causes.services.record_paystack_donation`
      refuses shop payments (`NotADonation`) and every donation verify/status
      path checks `reference_not_a_gift` / `is_not_a_gift`. Registration and
      donation routing otherwise unchanged
- [x] `manage.py expire_shop_orders` — schedule every 15 minutes (Render cron)
- [x] Dashboard (`/shop/`, sidebar “JCF Organic”): orders with status steps
      and rider, pickup desk code check, refunds due, products with sizes and
      photos, categories, delivery zones, pickup centres; Shop manager role
      (D-311); Django admin registrations
- [x] Notifications (D-307): five `order_*` types server-side, app allowlist,
      tiles
- [x] App: `lib/features/shop/` (shop_models, shop_repository, shop_cart,
      shop_widgets, shop_browse_screens 19.1–19.5, shop_product_screens
      19.6–19.7, shop_cart_screen 19.8–19.9, shop_checkout_screens
      19.10–19.17 through the shared `PaymentFlow`, shop_order_screens
      19.18–19.22, shop_routes); cart + saved address + guest order keys in
      Hive; More “JCF Organic” wired
- [x] Translations: 223 new strings in en / fr / es / de / pt
- [x] Tests: `test/shop_test.dart` (new, 53), `test/support/shop_fakes.dart`,
      `test/notifications_inbox_test.dart`, `test/home_screens_test.dart`;
      `flutter analyze` clean. Backend `shop/tests.py` written and
      `mobile_api/test_notifications_inbox.py` adjusted, **not run**
- [ ] Run `python manage.py test shop mobile_api.test_notifications_inbox`;
      `migrate` shop 0001–0002 and accounts 0002 on each Neon branch
- [ ] Schedule `expire_shop_orders` every 15 minutes
- [ ] Paystack test mode: shop payment end to end (webhook, status poll,
      failed MoMo, paid after hold), confirm it never appears in Donations
- [ ] Staff: pickup centres + desk hours, products, photos (D-78), check
      zone fees; settle D-302–D-313 (refunds via Paystack API? help channel?)
- [ ] Device checks: Paystack page in the web view, PDF save/share, maps
      directions, VoiceOver / TalkBack on the filter sheet and steppers
- [ ] Not built: Paystack refund API call (D-305), SMS pickup code (the
      code is in the app and the push), shop help channel (D-313), website
      shop

### D14 · Profile & membership (section 20)
Section 20 (20.1–20.13) is complete in code; backend test runs, the private
photo bucket and device checks below.
- [x] Captions: 20.1 My profile, 20.2 Edit personal information, 20.3 Change
      profile photo, 20.4 Contact information, 20.5 Select preferred centre,
      20.6 Submit profile changes, 20.7 Changes awaiting approval, 20.8
      Membership / student status, 20.9 Digital membership card, 20.10
      Membership QR code, 20.11 Full-screen QR card, 20.12 My activity, 20.13
      Activity details. Before: a v0 profile list; More “Membership card” was
      Coming soon and “My activity” opened Activities (D-105)
- [x] Owner rule S-09 applied: the sign-in detail is the **email** (code to
      the new address, D-315); the phone is a contact detail. Member/Student
      badges describe the person, never sign-in rights (D-03)
- [x] Backend `profiles` app (migration `profiles/0001_initial`, **not
      applied**): MemberProfile (membership number, private photo, card key /
      revoked, leader-may-contact), MembershipNumberCounter,
      ProfileChangeRequest (before/after items with per-field status and
      reason, note, private photo, reviewed by/at, withdrawn), EmailChangeCode,
      ActivityHide; signal + `manage.py issue_membership_numbers` (D-82, D-314)
- [x] API (`profiles/api.py`, `/api/mobile/v1/profile/…`): `` (GET),
      `preferences/`, `changes/` (GET, POST JSON or multipart with photo),
      `changes/<id>/withdraw/`, `email/request-code/`, `email/confirm/`,
      `photo/` (DELETE), `photo/file/<signed>/`, `card/`, `card/reissue/`,
      `activity/`, `activity/<source>/<id>/`, `…/hide/` (POST, DELETE)
- [x] Photos private (D-316): never the public bucket; `PROFILE_PHOTO_BUCKET`
      (private R2) or a local folder in development, else uploads off;
      re-encoded without metadata; 10-minute signed links for the member,
      login-only views for staff
- [x] Dashboard: sidebar “Profile changes” queue (`/contacts/profile/changes/`)
      with per-field approve / decline + reason, photo review, atomic apply,
      stale warning; contact page panel (number, issue, stop / reissue card QR,
      remove photo); staff scan page `/contacts/profile/card/<code>/` (D-321)
- [x] Notifications (D-320): `profile_change_approved`,
      `profile_change_declined`, `membership_number_issued`; app allowlist,
      topics and tiles
- [x] App: `lib/features/profile/` (profile_models — repository, draft,
      card cache, photo picker seam; profile_widgets; profile_screens
      20.1–20.7 + email change; card_screens 20.8–20.11; activity_screens
      20.12–20.13; profile_routes). `image_picker` added behind
      `ProfilePhotoPicker`; iOS photo-library / camera strings; card cache
      cleared at sign-out; More + member home “Membership card” and More “My
      activity” wired
- [x] Translations: 216 new strings in en / fr / es / de / pt
- [x] Tests: `test/profile_test.dart` (new, 55), `test/support/profile_fakes.dart`,
      `test/notifications_inbox_test.dart`, `test/home_screens_test.dart`;
      `flutter analyze` clean; full suite 1452 passing;
      `flutter build ios --simulator --debug` OK. Backend `profiles/tests.py`
      written and `mobile_api/test_notifications_inbox.py` adjusted, **not run**
- [ ] Run `python manage.py test profiles mobile_api.test_notifications_inbox`;
      `migrate` profiles 0001 on each Neon branch; run
      `manage.py issue_membership_numbers` once per branch
- [ ] Create the private R2 bucket and set `PROFILE_PHOTO_BUCKET` (photos stay
      off in production until then, D-316)
- [ ] Device checks: camera / photo picker permissions (iOS + Android),
      brightness on the full-screen QR, scanning a card QR with a staff phone,
      VoiceOver / TalkBack on the photo sheet and review screen
- [ ] Not built: in-app staff scanner (the QR opens the dashboard page),
      a real joined date (D-84), centre-leader view of contact consent
      (D-317), consultations / guidance / testimonies in My activity (D-323)

### D15 · Settings & system states (sections 21–22)
Sections 21 (21.1–21.16) and 22 (22.1–22.20) are complete in code; backend
test runs, migrations, office settings and device checks below.
- [x] Captions 21: 21.1 Settings home, 21.2 UI language, 21.3 Preferred
      content languages, 21.4 Notification preferences, 21.5 Practice
      reminder times, 21.6 Streaming and download quality, 21.7 Offline
      download settings, 21.8 Storage management, 21.9 Data and privacy,
      21.10 Terms and conditions, 21.11 Privacy policy, 21.12 About JCF,
      21.13 Contact and support, 21.14 App version, 21.15 Delete downloaded
      content, 21.16 Sign out. Before: a 3-row settings v0; 21.2–21.8, 21.10,
      21.11 and 21.16 existed in other sections and are now linked from one
      grouped home with current values; 21.9 and 21.12–21.15 were missing
- [x] Captions 22: 22.1 Empty state, 22.2 Loading, 22.3 Error state, 22.4
      Offline content available, 22.5 Content not available offline, 22.6
      Access denied, 22.7 Member-only content (guest), 22.8 Student-only
      content (member), 22.9 Payment pending, 22.10 Transaction
      verification, 22.11 QR scanner permission, 22.12 Camera permission
      (blocked), 22.13 Media permission, 22.14 Download progress, 22.15 Share
      sheet, 22.16 Confirmation dialog, 22.17 Success message, 22.18 Help &
      support, 22.19 Frequently asked questions, 22.20 Report a problem.
      Before: each section drew its own; no help hub, FAQ or problem report
- [x] Shared widgets: `packages/jcf_ui/lib/src/states.dart` (JcfStateMessage,
      JcfSkeleton, JcfLoadingState, JcfOfflineBanner, JcfDetailRows,
      JcfStepList, JcfPermissionPrompt, JcfDownloadProgressTile,
      JcfShareSheetBody, showJcfConfirmDialog, JcfSuccessPanel,
      JcfSettingsGroup / Row / SwitchRow) and `lib/core/states/app_states.dart`
      (AppEmptyState, AppLoadingState, AppErrorState with Try again + Report
      a problem, AppOfflineBanner, NotAvailableOfflineState,
      AccessDeniedState, TierGate, PaymentPendingState,
      TransactionVerificationState, QrScannerPermissionState,
      CameraBlockedState, MediaPermissionState, showAppShareSheet over
      share_plus, confirmAction, AppSuccessState)
- [x] Adopted (mechanical swaps, behaviour kept): ProfileMessage,
      ShopMessage, SessionMessage, LiveMessage now render JcfStateMessage;
      PaymentProcessingView uses JcfStepList. Left as they are (own shapes,
      worth a later pass): HomeLoadError / _EmptyNote (student home),
      InspirationDetailError, LearningPlaceholder, ActivityPlaceholder,
      registration cards' _Message, live/share-card _ErrorView,
      _SessionError, the lessons access gate, the certificate scanner's
      camera states, the per-feature skeletons and ad-hoc share calls
- [x] App: `lib/features/settings/` (settings_screen 21.1, privacy_screens
      21.9 + delete-account, about_screens 21.12–21.14,
      delete_downloads_sheet 21.15, settings_widgets), `lib/features/support/`
      (support_models — repository, local improve prefs, screenshot picker
      seam; support_screens 22.18–22.20 + Your reports; support_routes).
      Sign-out sheet (21.16) now lists downloads, card and reminders;
      `DownloadController.deleteAll(keepCourse:)`; group lists show “A
      member” for hidden names; testimony composer starts anonymous when the
      switch is off; `appBuildNumber` in config
- [x] Backend `support` app (migration `support/0001_initial`, **not
      applied**): SupportSettings, FaqEntry, ProblemReport (private
      screenshot), DataExportRequest, AccountDeletionRequest; profiles
      `0002` (show_name_in_groups, show_name_on_testimonies, **not applied**);
      groups members list hides names
- [x] API: `support/`, `support/faq/`, `support/faq/<id>/helpful/`,
      `support/problems/` (GET, POST JSON or multipart), `privacy/`,
      `privacy/data-export/`, `privacy/account-deletion/`,
      `privacy/account-deletion/cancel/`; `profile/preferences/` takes the two
      new switches. Throttles `problem_report` 10/hour, `faq_helpful` 60/hour
- [x] Dashboard: sidebar “Support” — `/support/problems/` (reply, status,
      login-only screenshot), `/support/requests/` (exports and deletions,
      overdue badge, complete / decline with note), `/support/faq/`,
      `/support/settings/`
- [x] Notifications (D-331): `data_export_ready`, `account_deletion_update`
      (always sent), `problem_report_reply`; app allowlist, topics and tiles
- [x] Decisions: D-86–D-92 marked built; new D-324–D-332
- [x] Translations: 230 new strings in en / fr / es / de / pt
- [x] Tests: `test/settings_test.dart` (28), `test/system_states_test.dart`
      (35), `test/support/settings_fakes.dart`, `test/session_test.dart` and
      `test/notifications_inbox_test.dart` updated, jcf_ui
      `test/states_test.dart` (10; package 25); `flutter analyze` clean; full
      suite 1515 passing. No native package added (no iOS build needed).
      Backend `support/tests.py` (49) written and
      `mobile_api/test_notifications_inbox.py`, `mobile_api/test_groups_app.py`
      adjusted, **not run**
- [ ] Run `python manage.py test support profiles mobile_api.test_notifications_inbox mobile_api.test_groups_app`;
      `migrate` support 0001 and profiles 0002 on each Neon branch
- [ ] Office: fill `/support/settings/` (WhatsApp, email, phone, hours,
      website, social) and write the first FAQs in English (then fr/es/de/pt);
      decide who answers problem reports and data requests within 30 days
- [ ] Device checks: WhatsApp / mailto / tel from Contact; Copy details;
      licences page; screenshot picker permission; delete downloads keeps the
      level’s lessons; VoiceOver / TalkBack on switches and the delete sheet
- [ ] Not built: an analytics / crash tool (D-90, D-330), an automatic data
      export file (D-89), phone model in support details (D-332), quiet
      hours row on the settings home (it lives in 13.7), adoption of the
      remaining ad-hoc states listed above

### D · Before release (all of Track D, gathered from D0–D15)
Everything below is outside the code: run, deploy, configure, check.

**Backend tests to run** (written, never run):
- [ ] `mobile_api`: test_playback, test_continue_learning, test_courses,
      test_learn, tests, test_music, test_downloads, test_wallpapers,
      test_practice_session, test_practice_tracking, test_student_home,
      test_search, test_journey, test_certificates, test_payment_integrity,
      test_programs_discover, test_payment_checkout, test_events_calendar,
      test_upcoming_activities, test_live_replays_giving, test_live,
      test_sessions, test_consultations, test_guidance, test_centres,
      test_announcements, test_notifications_inbox, test_groups_app,
      test_volunteering, test_testimonies, test_giving, test_monthly_giving
- [ ] Apps: teachings, music, practices, programs (tests, test_integrity,
      test_wizard), shop, profiles, support, and any engagement / centres /
      groups / causes suites touched (see each D-block)

**Migrations to apply** (`migrate` on each Neon branch, dev then production):
- [ ] practices 0003–0006 · engagement 0008–0009 · teachings 0006–0010 ·
      mobile_api 0003–0004 · music 0001 · media_library 0001 · studies
      0002–0003 · programs 0003–0007 · activities 0006–0008 · causes
      0005–0007 · consultations 0003 · guidance 0001–0002 · centres 0003 ·
      groups 0002 · website 0002 · shop 0001–0002 · accounts 0002 · profiles
      0001–0002 · support 0001
- [ ] One-off commands: `manage.py issue_membership_numbers` per branch

**Cron jobs** (Render):
- [ ] `python manage.py expire_registrations` every 15 minutes
- [ ] `python manage.py expire_shop_orders` every 15 minutes

**Server settings / infrastructure:**
- [ ] `CERTIFICATE_VERIFY_BASE_URL` (printed into every certificate QR)
- [ ] `PAYMENT_RETURN_URL` if the API sits behind a proxy
- [ ] `CONSULTATION_OFFICE_PHONE`
- [ ] Private R2 bucket + `PROFILE_PHOTO_BUCKET` (profile photos and
      problem-report screenshots stay off until set)
- [ ] Paystack: live keys, webhook events incl. subscriptions; test-mode
      runs for programmes, giving (monthly), shop
- [ ] FCM push: `NotificationTapSource` / `PushTokenProvider` and server
      credentials; quiet hours when sending (D-43)
- [ ] Universal / app links for `/verify/<id>`; website `/verify/` and
      `/teachings/<slug>` pages

**Packages to install on servers:**
- [ ] `pip install -r requirements.txt` on every host (reportlab for
      certificates and receipts; Pillow for photos and screenshots)

**Content to upload (staff / office):**
- [ ] Teachings: downloadable flags, High files, course modules and
      “Finish first”; level settings and first lessons (D-142)
- [ ] Chants with words and meaning, playlist of the week; wallpapers and
      media kit; recorded bells and rain sounds
- [ ] Practices re-filed (Body / Sleep), steps, guides, languages, levels
- [ ] Programmes (type, centre, summary), weekly gatherings, special days,
      live-session causes and replay chapters, Q&A sessions and passcodes
- [ ] Consultation hours per centre; guidance team permissions
- [ ] Centres: kind, area, facts, first-visit note, office hours, service
      times; groups (types, meetings, leaders, links); volunteer shifts
- [ ] Giving: featured cause, amounts, impact lines, plans; shop: pickup
      centres, products, photos, zone fees
- [ ] Support settings, FAQs in five languages, legal documents per language

**Device checks** (iOS + Android, 320-wide phone at largest text,
VoiceOver / TalkBack): background audio and lock-screen controls;
downloads surviving app close and offline playback; alarms and every kind
of reminder with the app closed; camera / photo permissions (scanner,
profile photo, Save to Photos, screenshots); Paystack web view (MoMo,
3-D Secure); PDFs save / share / print; maps, `tel:`, `mailto:`, WhatsApp;
QR cards in airplane mode with brightness; calendar entries; meeting links.

**Decisions still open** (working assumptions built; settle with the
owner): D-06, D-07, D-168–D-170, D-206–D-233, D-245, D-246, D-253, D-255,
D-257–D-301, D-302–D-313, D-84, D-90 — see `OPEN_DECISIONS.md`.

## 🟦 Track 0R — Main-app redesign epic (designs 19-31)

Studied 2026-09-20. Canonical bottom nav from the comps: **Home · Learn ·
Practice · Programs · More** (supersedes the current 5 tabs and the 4-tab
hint in design 18; "More" = the Quick Actions screen, design 29). The comps
confirm three owner decisions: live chat YES, live giving YES, level
prerequisites YES ("Complete Level 2 to unlock").

- [x] 1. New shell: 5-tab nav + **role-adaptive Home** (guest #19 /
      member #20 / student #21) + Quick Actions "More" screen (#29) —
      v1: inspiration hero carries a built-in quote until step 2; member
      Continue-Learning card shows latest lesson until step 3; student
      journey hero fills with level data in step 4
- [x] 2. Daily Inspiration (#22-23): model+admin+API -> live Home hero,
      detail screen (dated quote card, reflection, related-teaching link),
      share-card generator (Light/Cosmic/Minimal, rendered in-app and
      shared as PNG via the share sheet — download rides the share sheet's
      Save Image)
- [x] 3. Continue Learning (#26): TeachingProgress + recently-viewed API,
      author on Teaching, view counts; screen with stats header, featured +
      small series progress cards, Resume, recently-viewed w/ media filters;
      lesson detail gains Mark-as-complete (explicit until the in-app
      player reports playback); member home card + student hero -> /learning
- [x] 4. Continue Practice (#27): Practice + PracticeLog models, streaks,
      weekly-goal ring, today's practice, practice library + logging;
      student-home Today's Practice card shows real practice + streak.
      Notes: "Mark as done" stands in until an in-app audio player reports
      playback; practice history screen and student-home level %/next-step
      lock still pending (need the journey/levels backend)
- [x] 5. Upcoming Activities (#25): unified feed (programmes+live+practice
      +gatherings) w/ filters, audience chips, per-item reminders; entry
      points on guest/member home + More tile. Notes: reminders are stored
      server-side; push delivery lands with the FCM track
- [x] 6. Announcements screen restyle (#28): /announcements with audience
      filter chips, pinned card, unread dots backed by AnnouncementRead
      (cleared on open); detail bottom sheet; home announcement card links
      through. Guests see no dots (read state is per-member)
- [x] 7. Global search (#30-31): GET /search/ across teachings/practices/
      programmes/events(activities)/centres/announcements (audience-
      filtered, premium flagged locked), logged queries power
      /search/popular/; /search screen with recent chips (on-device),
      category grid, popular list, typed result cards + kind filters.
      Notes: centres open an info sheet until a Find a Centre screen
      exists; "Most Relevant" sort dropdown omitted (single relevance)
- [x] 8. Live Now (#24 + owner spec, Sep 2026): LiveSession on top of
      Activity (stream/replay/chat/access/facilitator), moderated
      LiveChatMessage with server-side sanitising, slow mode, mute, block
      and report, LiveReaction, LiveViewerSession heartbeats, LiveSave;
      GET /events/<id>/live/ withholds the playback URL until access is
      confirmed and the join window opens. App: /live/:eventId focused
      route with waiting room + countdown + backing-off status poll,
      live/replay/ended/cancelled/processing/access states, player
      controls behind a LivePlaybackController interface (video_player),
      chat tab, about tab, reactions, save and canonical-link share.
      DEFERRED, needs owner decisions: real-time chat needs Django
      Channels + ASGI + Redis (polling for now, behind the same cursor
      contract); Picture-in-Picture needs native platform channels;
      quality selection needs an engine that exposes variants; no
      streaming vendor chosen — staff paste any HLS URL
- [x] 9. Member Home rebuild (owner spec, Sep 2026): GET /home/member/
      aggregate (summary, welcome, resumable learning+practice, member-
      exclusive teaching, inspirations, next event, quick actions,
      announcements, unread count) + MemberHomeBody with six packaged
      artworks used as fallbacks behind CMS image URLs. Notes: assets ship
      as .webp not .png (3.1MB -> 389KB); no offline cache or analytics
      layer yet (neither exists in the project); welcome copy is served
      from the API but has no dashboard editor yet; Downloads quick action
      withheld until offline downloads ship
- [x] 10. Student Home rebuild (owner spec, Sep 2026): new `studies` Django
      app (Enrolment, PracticeAssignment with derived statuses, Milestone,
      Mentorship) + one dashboard page; GET /home/student/ aggregate with
      server-computed programme progress, resume lesson, assignment states,
      time-gated live-class join, milestone, mentor and priority updates;
      StudentHomeBody with six packaged artworks behind CMS URLs. Notes:
      assets are .webp not .png (see step 9); paused/expired/suspended
      enrolments are explained in-screen rather than erroring; mentor
      messaging routes to appointments until a messaging feature exists;
      Downloads withheld; no offline cache or analytics layer yet
- [x] 11. Daily Inspiration Detail rebuild (owner spec, Sep 2026):
      DailyInspiration gains slug/category/title/share_excerpt/hero/prompt/
      audio + InspirationBlock (structured body, no raw HTML) +
      InspirationSave/InspirationReflection; GET /inspirations/<id-or-slug>/
      is public (shared links open for anyone) with members-only save and
      reflection endpoints; reading time computed server-side; previous/next
      and related come from the server. App: focused reading route
      /inspirations/:identifier with collapsing app bar, 16:9 hero, block
      reader (unknown blocks skipped safely), pull quote, Pause and Reflect,
      share sheet with a live-rendered 1080px card, related carousel and
      end actions. Notes: assets are .webp (see step 9); audio opens in the
      external handler until an in-app player exists; no offline cache or
      analytics layer yet; deep links work in-app but the OS-level
      https://…/inspirations/<slug> handler still needs store config
- [x] 12. Share Card composer (owner spec, Sep 2026): GET
      /inspirations/<id-or-slug>/share-data/ (public) returns an
      editorially trimmed excerpt, canonical URL, sharing flag and the
      template registry; /inspirations/:id/share-card composer with square
      and story formats, four styles, alignment/colour/size controls,
      logo/source/website switches, Reset, and a preview that is the same
      widget as the export (no upscaling). Save to gallery via `gal`
      (permission asked only on Save; iOS Info.plist + Android manifest
      configured); share sends the PNG plus the canonical link and falls
      back to link-only when rendering fails. Notes: assets .webp (see
      step 9); a template with no artwork for a format is hidden rather
      than stretched; "Light" is both a style and a text colour per the
      spec — section headings and semantic labels disambiguate; no
      analytics layer yet
- [x] 13. Upcoming Activities (owner spec + designs 37-41, Sep 2026):
      Activity extended with activity_type, activity_format, city/country,
      online_platform, facilitator, language, artwork, fee and the
      registration fields; ActivityRegistration (seats + waitlist) and
      ActivitySave (a bookmark that holds no seat) added. GET
      /activities/upcoming/ rebuilt as a keyset page over (starts_at, id)
      with from/to day bounds, the four primary chips, type/language/fee/
      access filters, search, window-wide facet counts and a
      server-selected featured_activity; GET /activities/calendar/?month=
      returns per-day density; /activities/save/ and /activities/register/
      added. App: /activities rebuilt with a locale-aware week selector,
      list/calendar toggle persisted locally, a draft-state filter sheet,
      debounced search, cursor pagination with id dedup and a cursor reset
      on every filter change, optimistic reminder and save, a
      non-optimistic registration, offline first page from disk, and
      empty/loading/error states. 73 backend tests (suite 261 green), 52
      app tests (suite 158 green), analyze clean. Notes and deviations:
      hybrid activities answer to BOTH the Online and the In person chip,
      since they genuinely are both; visibility is a ladder rather than a
      filter (a guest sees members-only activities locked, a member sees
      students-only ones locked, a student sees everything open) but the
      featured banner never advertises something the reader cannot open;
      programmes left this feed, because a union of two tables cannot be
      keyset-paged and a programme is a course rather than a dated card
      with a seat and a format - programmes keep their own screen and
      reminders on them still work; a non-live card opens a detail sheet
      built from the row already in hand rather than a separate screen,
      since nothing further needs fetching; assets are .webp (see step 9);
      no analytics layer yet, and only the unfiltered first page is
      cached offline
- [x] 14. Continue Learning (owner spec + designs 43-47, Sep 2026):
      TeachingSeries gained a category (which picks the packaged artwork),
      a facilitator and a recommendation flag; TeachingModule added between
      series and lesson; Teaching gained lesson_type (video/audio/written/
      reflection/practice/quiz/live/resource, backfilled from media_kind),
      a self-referencing prerequisite and a downloadable flag. GET
      /learning/continue/ returns the resume item, an aggregate summary,
      keyset-paginated active courses and up-next lessons, and
      recommendations; POST /learning/lessons/<id>/progress/ records
      position. App: /learning and /learning/continue open the rebuilt hub
      with a resume hero, summary card, horizontal course rail, Up Next
      rows, recommendations, prerequisite sheet, offline first page and
      loading/empty/error states. 51 backend tests (suite 318 green), 41
      app tests (suite 199 green), analyze clean, strings in all five
      Wave-1 locales. Notes and deviations: assets are .webp (see step 9);
      the server picks the resume lesson and owns all progress, and a
      lapsed streak reads as zero rather than carrying forward; THERE IS
      NO DOWNLOAD MANAGER - every download state is modelled, parsed and
      rendered, but the server reports only not_downloaded/unavailable and
      no file is ever fetched, so offline lesson playback, checksums,
      encrypted storage and the pause/resume/retry actions are still to
      build; likewise there is no offline write queue, so progress made
      offline is not yet synced and conflict resolution is unexercised;
      search and the advanced filter sheet are modelled in LearningFilter
      and wired through the controller but have no UI on this screen yet
      (the app bar's search opens the existing global search); the
      overflow menu shows only Help, because My Downloads, Learning
      History and Completed Courses have no screens and a menu entry that
      opens nothing is worse than no entry; no analytics layer exists, so
      none of the listed events are emitted. The old learning/continue/
      endpoint became learning/summary/, which is what it always was - the
      compact payload the home card reads.
- [x] 15. Splash experience (owner spec + designs 48-49, Sep 2026):
      two-stage. Stage one is the OS launch screen - a static logo on
      #102454, regenerated via flutter_native_splash; it is deliberately
      NOT the cosmic comp, because a full-bleed photograph is letterboxed
      differently on every aspect ratio, which is what produced the bands
      above and below the old launch frame. Stage two is
      StartupSplashScreen at /splash: cosmic background, logo, and native
      localized name/tagline/status - nothing is baked into the artwork.
      GET /bootstrap/ added (version gate, maintenance, validated session,
      allowlisted initial_route). 19 backend tests (suite 337 green), 30
      app tests (suite 229 green), analyze clean, strings in all five
      Wave-1 locales. Notes and decisions: the old hardcoded 2000ms delay
      is gone - a fast launch is held only ~400ms so it does not flash,
      and a slow one says "Still preparing..." after 4s rather than
      spinning forever; a malformed X-App-Version sorts lowest so a bad
      header cannot slip past the version gate, and a client sending no
      header at all is not force-updated; initial_route and the store URL
      are both checked against allowlists, so the API can never navigate
      the app or open an arbitrary link; a first-run user with no network
      goes to onboarding rather than an error, since they have nothing to
      "continue offline" into and the gate re-applies next launch;
      Continue Offline appears only when there is genuinely something
      cached. Deviations: assets are .webp for the background only (121KB
      against 1586KB as PNG) - the logo stays PNG because
      flutter_native_splash generates the native drawables from it;
      splash_screen_ui.png is NOT shipped, per the spec; no analytics
      layer exists so none of the listed bootstrap events are emitted;
      deep-link restoration is not implemented (nothing saves an intended
      route yet); there is no integration-test target in this project, so
      the listed integration cases are covered as widget tests instead.
- [x] 16. Welcome screen (owner spec + design 50, Sep 2026): hero with
      logo and language pill over it, warm-white panel with the invitation,
      two actions and separate Terms/Privacy links. LegalDocument model
      (kind/version/language/published/effective_from) + admin + GET
      /legal/<kind>/ with English fallback. 10 backend tests, 19 app tests
      (suite 248 green), analyze clean, strings in all five Wave-1 locales.
      FLOW CHANGE: the spec places Welcome AFTER onboarding, the reverse of
      what shipped. The startup decision is now onboarding incomplete ->
      /onboarding; signed in -> /home; guest already chosen -> /home;
      otherwise -> /welcome. A new welcome.guest_chosen pref is what stops
      Welcome reappearing every launch - deliberately separate from the
      onboarding flag, since finishing the carousel and deciding how to
      enter are different facts. The old pre-onboarding welcome screen is
      deleted and /language now leads to /welcome. CONSEQUENCE: /path and
      /stay-connected are no longer in the default first-run chain. Their
      routes still work, but /stay-connected was the notification opt-in,
      so that prompt no longer appears anywhere - worth an owner decision.
      Notes: no legal text is invented; the screen renders only what staff
      publish, and says "not published yet" otherwise. Guest mode is purely
      local - no guest-session endpoint was added because guest access
      grants nothing (every protected surface still asks the server), so
      there is nothing to create or store. The logo points at the splash
      asset rather than shipping the same artwork twice. Hero is .webp (see
      step 9); welcome_screen_ui.png is not shipped. No analytics layer, so
      none of the listed events are emitted; deep-link restoration is still
      unimplemented.
- [x] 17. Onboarding rebuilt (owner spec + designs 51-53, Sep 2026): three
      pages (Teachings / InnerSpace / Community & Service) in one PageView
      with per-page hero, logo and Skip over it, warm-white panel, animated
      three-dot indicator, Back hidden on page 1, Skip hidden on page 3,
      Get started on page 3. 25 app tests (suite 273 green), analyze clean,
      strings in all five Wave-1 locales. VERSIONED COMPLETION: the old
      `onboarding_seen` boolean is replaced by `onboarding_seen_version`
      against `currentOnboardingVersion = 1`, so a materially new
      onboarding can be shown later without clearing app data. The old
      boolean is still read and treated as "saw version 1", so nobody who
      already onboarded is asked again; a stored version NEWER than the
      current one also counts as seen, so a downgrade does not drag
      someone back through it. Raise the constant only for genuinely new
      content, never for wording. CONSEQUENCE: onboarding now goes
      straight to /welcome, so /language has left the default chain too -
      joining /path and /stay-connected as orphaned routes. The Welcome
      screen carries a language selector, so language is still reachable
      before sign-in, but the dedicated chooser and the notification
      opt-in now appear nowhere. Worth one owner decision covering all
      three. Notes: heroes are .webp (see step 9); the three
      *_screen_ui.png references are not shipped; the logo points at the
      splash asset rather than a fourth copy of the same artwork; no
      analytics layer, so the listed events are not emitted; completion
      is local-only and never blocks on the network.
- [x] 18. Language Selection (owner spec, Sep 2026): /language-selection
      (first launch, no Back) and /settings/language (Settings, Back
      discards). Header, search, rows with code badge + native name +
      localized name + RTL badge + check, empty state, sticky Continue
      with inline save-failure retry. 39 app tests (suite 312 green),
      analyze clean, strings in all five Wave-1 locales. SINGLE SOURCE:
      the supported-language list existed in TWO places
      (core/locale_prefs supportedAppLocales and welcome_state
      appLanguages). Both now re-export
      features/language_selection/supported_languages.dart, which the
      delegate, the startup resolver, the Welcome picker and this screen
      all read. A test asserts the delegate list and the selectable list
      match exactly. FLOW: language selection now precedes onboarding, so
      the chain is splash -> /language-selection -> /onboarding ->
      /welcome -> home. This RESOLVES the orphaned /language screen
      flagged in steps 16-17; /path and /stay-connected remain orphaned
      (notification opt-in still appears nowhere). Notes and deviations:
      the header artwork arrived after the first pass and is now in place
      as .webp (146KB against 1568KB as PNG); it is drawn with
      Alignment.topCenter because the art is portrait and its globe sits
      in the upper fifth - a default centre crop into a short header band
      showed empty blue and lost the subject entirely; ARABIC AND
      SWAHILI ARE CONFIGURED BUT NOT SELECTABLE, because their ARB files
      do not exist and the spec forbids offering a language whose
      translations are unavailable - RTL support, the RTL badge and the
      resolver are all built and tested against Arabic's config, so
      enabling it is adding app_ar.arb and flipping isFullyTranslated;
      no country flags anywhere (a test counts flag code points and
      asserts zero); the logo points at the splash asset rather than a
      fifth copy; no analytics layer, so the listed events are not
      emitted; profile sync to Django is not implemented (device choice
      is authoritative and local-only).
- [x] 19. Notification Permission Primer (owner spec, Oct 2026):
      /notification-permission (end of the first run) and
      /settings/notifications (More tab). An explanation, never a fake
      system dialog: the OS is asked only from Enable notifications, and
      Not now records a versioned deferral without touching the platform
      at all. Bell over a soft blue glow, gold eyebrow, three compact
      benefit rows, result states for granted / denied / blocked /
      restricted / unsupported, Settings guidance where asking again
      would do nothing, retryable failure line. The explanation scrolls
      and the decision does not: both actions and the "change this
      anytime" line are pinned, because a simulator run showed that line
      falling below the fold on a 390x844 phone and nobody should have
      to scroll to learn that saying no is easy. 50 new tests (suite 363
      green, 306 backend green), analyze clean, strings in all five
      Wave-1 locales. Verified on the iPhone 16e simulator: the system
      prompt appears only on Enable, a Don't Allow answer lands on the
      blocked state with Settings guidance, and a clean install returns
      to Enable / Not now. THIS RESOLVES the orphaned /stay-connected flagged
      in steps 16-18: that screen is DELETED, along with its
      notification_prefs stub, because it wrote notify_opted_in = true
      without ever asking the operating system - consent recorded that
      the system never received. /stay-connected now redirects to the
      primer, and the four call sites (verify-code success, the two auth
      outcome screens, sign-in options) point at it directly. /path
      remains orphaned. BACKEND (same pass): DeviceToken gains
      registration_key / locale / timezone / app_version /
      permission_status (migration 0006); DeviceRegisterView accepts
      them through an explicit allowlist, retires the previous row on
      token rotation so one install cannot hold two active
      registrations, and now answers DELETE keyed on the registration
      key - the token-in-the-path endpoint is kept for older clients but
      documented as the wrong one to use, since request paths persist in
      access logs and crash reports. Notes and deviations: PERMISSION IS
      NOT DELIVERY, and the screen says so - there is no Firebase/APNs
      in this project, so PushTokenProvider has one implementation that
      returns null, registration reports noProvider, and a granted
      permission shows "sending notifications isn't switched on in this
      version of the app yet" rather than claiming push works; the
      registration key is 16 bytes from Random.secure() kept in
      preferences, not a hardware identifier, because it is the handle
      that can deactivate a registration; app_version is NOT sent (the
      app has no version source of its own yet - add it with the
      force-upgrade check, which needs the same value); bell shipped as
      .webp (117KB against 1340KB as PNG) and the logo points at the
      splash asset rather than a sixth copy; iOS needed no native change
      because this project links plugins with SWIFT PACKAGE MANAGER, not
      CocoaPods - there is no Podfile at all, permission_handler_apple
      9.6.2 is a dependency of the generated
      FlutterGeneratedPluginSwiftPackage, and the PERMISSION_X=0 Podfile
      macros do not apply; Android declares POST_NOTIFICATIONS;
      no analytics layer, so the listed events are not emitted; in-app
      notification categories (NotificationPreferences) are NOT built -
      OS permission is deliberately not treated as consent to daily
      reminders, and the reminder-time screen is still owed.

- [x] 20. Two tiers: guest and student (owner decision, Oct 2026). The
      member tier is gone from the app. BUT `Contact.is_member` STAYS —
      it is a JCFAdmin CRM flag, written by the public website at
      registration (website/views.py) and counted on the dashboard, and
      it still marks an approved contact. Anyone approved by either flag
      gets the student experience, so nobody who could use the app
      yesterday is locked out and no CRM data was rewritten. Backend:
      new mobile_api/tiers.py owns the rules, which were previously
      re-derived in six modules, each slightly differently; IsMember was
      never a tier test (it only asked whether a token was present) and
      is honestly named IsSignedIn; IsStudent and IsStudentOrMember were
      the same question twice and are one class. The `members` audience
      value is removed from announcements, programmes, activities,
      practices and live sessions, with DATA MIGRATIONS moving those
      rows to `students` — not cosmetic, because once `members` is not a
      valid choice the API filters on ['public','students'] and a row
      left behind would not have become public, it would have stopped
      being returned at all. home/member/ is DELETED; home/student/ is
      the home for everyone signed in. ONE DELIBERATE BEHAVIOUR CHANGE:
      a guest used to see member-tier content locked as a reason to sign
      in, while students-only content was hidden outright; with one
      gated tier those merged and this takes the strict side, so a guest
      is never told gated content exists and the locked-teaser prompt is
      gone from the feed (access.allowed still carries the locked state
      for a direct link or a lapsed contact). Flutter: member_home
      screen/widgets/repository deleted along with the dead MemberHome
      and StudentHome layouts in home_screen; MemberImage was NOT
      member-specific - six other features import it - so it is
      lib/core/remote_image.dart as RemoteImage; Member.hasPremiumAccess
      is Member.isApproved; the student home gained the daily
      inspiration section the member home had (the only thing it lacked)
      and now hides Progress and Mentor when there is no enrolment,
      because a 0% bar and an empty mentor card read as a broken screen
      rather than an empty one. 10 dead ARB keys removed and 10 reworded
      across all five locales. 356 backend tests and 359 app tests
      green, analyze clean. Still open: `membership_card` strings are
      kept on purpose (a membership card is a JCF record, not an app
      tier); the Dart model class is still named `Member` because it
      mirrors the API's MemberSerializer, and renaming it is a separate
      sweep.
- [x] 21. Align the approval flag with the web (owner decision, Oct 2026).
      WHAT THE WEB ACTUALLY DOES, checked before changing anything:
      `is_member` is the ONLY flag any automated web flow writes —
      approving a join-centre request on the website sets it
      (website/views.py:392,403). NOTHING sets `is_student`: staff tick a
      checkbox on the contact form, and legacy rows came from
      import_data.py. Two things that looked like they would set it and
      do not — creating a `studies.Enrolment` never touched the contact,
      and the Innerspace platform (drbaffourjan.com) gates on its own
      `users.accessLevel` / `Membership` in a separate Prisma database and
      never writes back to Contact. JCFAdmin keeps the two as distinct
      populations: separate list pages at /contacts/members/ and
      /contacts/students/, separate dashboard counts. SO: `is_member` is
      now THE approval flag in tiers.is_approved, `is_student` is read
      only as a documented TEMPORARY BRIDGE for hand-flagged contacts
      (delete the second half of is_approved once those are reconciled),
      and the app's interface still says "Student" — the label is the
      product's word for the reader, the flag is the database's word for
      the approval, and they do not have to match. The predicate had
      three copies (tiers, otp.is_approved, IsStudent.has_permission);
      there is one now and the other two call it. GAP CLOSED: enrolling
      someone now sets is_member in Enrolment.save, because a person
      could previously hold a programme, a curriculum, assignments and a
      mentor and still be refused at the sign-in screen for want of a
      ticked box. Only on creation, and only that flag — re-saving must
      not re-admit someone staff unflagged since, and is_active is their
      decision to make. 361 backend tests green.

- [x] 22. Splash brand motion (owner request, Oct 2026). The splash
      already animated — fd3237c made it an 800 ms three-phase handover
      from the native launch frame — so this adds a brand moment WITHOUT
      spending more startup time. A second, outer orbit traces itself
      around the mark as the logo lands, then drifts while startup
      finishes. GOVERNING RULE: entrance motion costs every launch,
      ambient motion costs nothing because the reader is already waiting.
      So the trace rides the existing _handoff controller in the 560-800
      ms window the logo already spent parked (Interval(0.7, 1)), and the
      drift loop does not start until _handoffDone. _handoffDuration is
      unchanged; time-to-first-screen is unchanged. GEOMETRY: the ring is
      concentric with the mark's own, tilted -30.2 and sized to fit
      INSIDE the existing logo box (12-17 px margin at every logo width),
      which is why there is no layout change and the handover's measured
      target does not move — splashOrbitBounds and its test hold that
      line. Two painters sandwich the logo so the planet occludes the
      travelling point as it passes behind. Two RepaintBoundaries, image
      between them, so the mark is never re-rasterised; no blur, no
      shadow, no saveLayer, no shader — the frames here are contested by
      bootstrap. Reduced motion falls out for free: the handover already
      snaps to its end, so the ring is drawn complete and the point parks
      at the visible tip. TWO THINGS FOUND BY LOOKING, not by testing:
      the track sweep was tied to the spin angle, so after tracing it
      collapsed to a short arc chasing the point instead of persisting;
      and gold at any readable alpha vanished into a nebula that is
      itself gold and blue, so the ring is warm white, echoing the mark's
      own ring, with the gold kept for the travelling point. Verified on
      the iPhone 16e against a blackholed host so the splash held: ring
      visible, point moving, "Still preparing..." at 4 s. 371 tests green
      (6 new), analyze clean. First CustomPaint in the app.

- [x] 23. Bug sweep from the Dec 2026 code study (six app bugs).
      (1) Continue Learning opened /lessons/<int id>, but the lesson
      screen and teachings/<slug>/ are addressed by slug, so every lesson
      opened from the hub 404'd; a `live` lesson was also sent to
      /live/<teaching id> as if it were an event. The API now sends
      `slug` in each destination and `prerequisite_lesson_slug` beside the
      ids (additive), and the app routes by slug; a live lesson is a
      teaching and opens the lesson screen. (2) A refresh that failed for
      any reason - offline, timeout, 5xx - cleared the tokens and showed
      Session Expired. Only a 400/401/403 from auth/refresh/ ends a
      session now; and the last /me profile is kept in secure storage
      beside the tokens, so an offline launch is still the signed-in
      member rather than a guest. (3) A signed-in member opening a
      students-only lesson was told "Sign in to continue"; the gate now
      says the lesson is for students and drops the sign-in button.
      (4) Sign-out and session expiry now share SessionCleanup: the
      learning and activities caches (per-person progress, saves,
      reminders, registrations) are cleared and the device is
      unregistered. The learning cache comment claimed it was keyed per
      member; it never was. (5) Language could not be changed after the
      first run; the More tab's Settings tile opens a Settings screen with
      Language and Notifications instead of Coming Soon. (6) The
      Activities back button fell back to '/', which is not a route.
      384 app tests (13 new), 5 new jcf_api_client tests (the package's
      first), 366 backend tests green, analyze clean, 4 new strings in all
      five Wave-1 locales.

## 🟦 Track 1 — Learn & Practice (recommended lead pillar)

### 1A. Teachings depth (backend + JCFAdmin)
- [ ] `TeachingSeries` (ordered series/levels, prerequisites) + admin authoring
- [ ] `TeachingProgress` (per-Contact complete/resume position) + API
- [ ] `Bookmark` model + API
- [ ] Daily Inspiration model (scheduled entries) + admin + API
- [ ] Content studio polish in JCFAdmin: bulk media upload to R2 with
      progress, series organizer, schedule announcements/inspiration ahead

### 1B. Teachings depth (Flutter)
- [ ] In-app media player — background audio, resume, speed
- [ ] Series/levels browsing + "Continue learning" card on Home
- [ ] Bookmarks & history
- [ ] Offline downloads (Hive + R2 URLs)
- [ ] Daily Inspiration card on Home + shareable branded quote card
- [ ] Music & chants section; wake-up-to-chant alarm
- [ ] Wallpapers / media kit

### 1C. Practice — the InnerSpace path
- [ ] Backend: guided practice content (tiered: free intro / level-gated),
      `practice_logs`, `innerspace_progress`; admin authoring in JCFAdmin
- [ ] Flutter: guided practice player; daily tracker (one-tap/timer, streaks,
      calendar history, reminder time)
- [ ] Flutter: InnerSpace journey map (levels, what unlocks next)
- [ ] Certificates on level completion — server-generated, QR-verifiable

## 🟦 Track 2 — Programs & events completion

- [ ] **My Registrations screen** (provider exists; no screen yet) — QR
      tickets, receipts
- [ ] Events calendar (backend events exist) — list + add-to-calendar +
      reminders
- [ ] Live cost summary in the register sheet as choices change
- [x] Refresh-on-401 in the Dio interceptor (was already implemented) +
      session-expired UX (design 17): onSessionExpired hook -> auth state
      reset -> /session-expired screen; backend 401-on-invalid-refresh
      covered by tests
- [x] **Sign-out confirmation (design 18)** — dialog with the
      new-code-needed warning, destructive Sign Out (revokes the token via
      the existing logout endpoint) vs Stay Signed In; wired into Profile.
      Auth design family 9-18 COMPLETE
- [ ] Online programs (paid multi-session courses on series + payment infra)

## 🟦 Track 3 — Streaming & online sessions (pending owner decisions 9–12)

- [ ] Backend: Stream/Session models (type, audience, schedule, status),
      question queue (submit, upvote, moderate), RSVP + attendance
- [ ] JCFAdmin: **live session console** — schedule, go live, question queue
      (approve/merge/reorder/mark answered), RSVPs, chat moderation
- [ ] Flutter: "Live now" banner + stream schedule + in-app playback
      (YouTube embed for public; signed URLs for gated — per decision)
- [ ] Flutter: Q&A session flow — submit/upvote questions, statuses
- [ ] Online meetings — integrate chosen platform (Jitsi/Meet/Zoom); app owns
      schedule/RSVP/attendance
- [ ] Replay library; promote replays into teachings

## 🟦 Track 4 — Connect completion

- [ ] Guidance requests — member submits, master answers in-app (extends
      Inquiries); master's console queue in JCFAdmin
- [ ] Consultation reminders (before session)
- [ ] Centre finder — map, contact info, service times (centres data exists)
- [ ] Volunteering — service tasks/opportunities, sign-up, hours logging
- [ ] Testimonies — read + submit with staff moderation
- [ ] Groups Flutter screens — browse groups, request to join (with note),
      my groups, request-status states (API is live)

## 🟦 Track 5 — Give & shop

- [ ] Recurring giving (Paystack subscriptions) + manage/cancel in-app
- [ ] My Giving — history, yearly totals, receipts (link donations to Contact)
- [ ] **Shop backend** — `shop` app: ProductCategory, Product (images→R2,
      stock), Order (`JCF-SHOP-#####`, delivery/pickup), OrderItem; atomic
      stock decrement; webhook handling; email/SMS confirmations
- [ ] **Shop admin in JCFAdmin** — product CRUD, stock, order fulfillment
- [ ] **Shop Flutter** — catalogue, cart (Hive-persisted), checkout
      (delivery/pickup per owner decision 4), My Orders tracking

## 🟦 Track 6 — Me & engagement completion

- [ ] Profile self-service edits (phone, photo, contact) with admin approval
      flow in JCFAdmin
- [ ] Digital membership card (QR member ID)
- [ ] Firebase project + FCM: device tokens (backend models exist),
      server-side send, `firebase_messaging` handlers in Flutter

## 🟦 Track 7 — Multi-language (worldwide)

- [x] Flutter l10n scaffolding (ARB + gen-l10n, delegate wired) — RTL layout
      audit still pending
- [x] Language picker in onboarding (device-locale default; Settings entry
      pending)
- [x] Wave 1 UI translations (EN, FR, ES, DE, PT) for the onboarding flow —
      remaining screens (home, lessons, give, programs, profile) pending
- [ ] Content language preferences + filtering + per-teaching language
      switcher; English fallback everywhere
- [x] API honours `Accept-Language` (LocaleMiddleware + LANGUAGES; built-in
      Django/DRF messages translate; custom API strings gettext-wrapped —
      .po files pending); app sends the header from the chosen locale
- [ ] Translatable content fields authored in JCFAdmin (announcements,
      daily inspiration, program form labels)
- [ ] Wave 2 UI: IT, RU, NL, AR (RTL), HI, ZH · Home: Twi, Ewe, Ga,
      Dagbani, Hausa
- [ ] Translation sourcing per owner decision 7

## 🟦 Track 8 — Reports & analytics (JCFAdmin)

- [ ] Extend dashboard: registrations, giving, shop sales, practice adoption,
      streams/attendance; CSV/PDF export

## 🟦 Track 9 — Packaging & release

- [ ] Bundle fonts (Cormorant Garamond, Inter) in `jcf_ui`
- [ ] CI: GitHub Actions — analyze + test on PR; build artifacts (APK/IPA)
- [ ] App icons + splash; Apple Developer + Google Play accounts (owner
      decision 5 from the old list — accounts/owners still needed)
- [ ] TestFlight + Play internal testing → store listings, privacy policy →
      launch
- [ ] Remove/archive `apps/desktop` from the monorepo (desktop retired)

---

## Cross-cutting / always-on

- [ ] **Translation-first development**: every new screen ships with its
      strings in ARB (all Wave-1 languages) from day one — never hardcoded
      copy "to localize later"; direction-aware widgets (`start`/`end`) only;
      new server-side text (errors, templates, form labels) must honour
      `Accept-Language`
- [ ] **API hand-in-hand**: every mobile feature is built together with its
      JCFAdmin API in the same pass — Django tests + Flutter screen against
      the real endpoint, tested end to end before moving on
- [ ] Keep `flutter analyze` + `flutter test` green on every change
- [ ] No hardcoded fees/dates/tiers/strings in Flutter — all from API/l10n
- [ ] Secrets never in Flutter (Paystack secret, R2, signing keys — server only)
- [ ] Payments idempotent (unique refs; webhook in one transaction)
- [ ] Run migrations on the Neon `dev` branch before `production`
- [ ] Guest-gated surfaces always degrade to a sign-in invitation
