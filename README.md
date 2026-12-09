# Notice 101

A single-screen bilingual Flutter notice board built for the supplied assessment brief. It uses a local JSON fixture behind a Dio mock adapter; there is no real backend, authentication, API key, or external service dependency.

## Requirements

- Flutter 3.41.3 or later
- Dart 3.11.0 or later
- Android Studio or another Flutter-supported IDE

The code-generation tools are intentionally pinned for the Dart 3.11 / Analyzer 12 toolchain: `riverpod_generator` 4.0.4 is paired with `freezed` 3.2.6-dev.1 and `build_runner` 2.15.1. The stable Freezed 3.2.5 release has an Analyzer upper bound below 11, which conflicts with the Analyzer 12 required by this Riverpod generator. `intl: any` is intentional because `flutter_localizations` pins the compatible `intl` version for the selected Flutter SDK. Do not casually upgrade only one of the build tools; update the complete toolchain together after checking version constraints.

## Run the project

From the project directory. This source package does not include generated platform runner folders; create the Android/Web runners once if they are not already present:

```bash
flutter create --platforms=android,web .
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Run tests and quality checks:

```bash
flutter test
dart format --set-exit-if-changed .
flutter analyze
```

The generated `*.g.dart` and `*.freezed.dart` files are produced by `build_runner`. Run code generation before analysis, tests, or launching the app after a clean checkout. `pubspec.lock` is produced by the first successful `flutter pub get`; commit that resolved lockfile with your final submission.

## Features

### Required

- One notice screen with All and Unread filters and an unread count.
- 12 English/Bangla mock notices, including the five starter records from the assessment.
- Expand a notice in place; opening an unread notice marks it read optimistically.
- Mark all read with optimistic updates.
- Roll back only the affected notice IDs when an API save fails.
- Retry snackbars with friendly messages; no raw exception text is shown.
- Read-state persistence using SharedPreferences.
- Pull to refresh.
- Loading skeleton, Empty state, Error state, and “You're all caught up” state.
- English and Bangla interface, light and dark themes.

### Optional bonuses

- Exams, Classes, and General category filters.
- Swipe right to mark read and left to mark unread, with Undo.
- Attachment chips on notices with a link. They are display-only, as the brief only requests a chip.

## Architecture

The project has three feature layers:

```text
Presentation  ->  Domain  <-  Data
```

- **Presentation:** screen, reusable notice widgets, and the Riverpod controller.
- **Domain:** one immutable Freezed `Notice` model and the `NoticeRepository` interface.
- **Data:** Dio mock adapter, repository implementation, and SharedPreferences storage.

`main.dart` creates the concrete repository and overrides `noticeRepositoryProvider`. Presentation depends only on the domain interface and never imports the data implementation.

The controller uses a per-notice in-flight ID set. Different notices can save concurrently; duplicate actions on the same notice are ignored. Rollback updates only the affected IDs, rather than restoring an old copy of the entire list.

## Mock API

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/notices` | Fetch all notices |
| GET | `/notices?filter=unread` | Fetch unread notices |
| POST | `/notices/{id}/read` | Mark one notice read |
| POST | `/notices/read-all` | Mark all notices read |
| POST | `/notices/{id}/unread` | Bonus extension for marking one notice unread |

The mock adapter keeps server read flags in memory. A successful API operation is persisted locally afterward. Local writes are serialized so concurrent notice saves cannot overwrite each other’s read-state entries. If the API succeeds but local storage fails, the app keeps the acknowledged state for the current session and shows a persistence warning instead of rolling back a successful API operation.

GET has a configurable five-second delay so the skeleton can be verified. POST has a 500 ms delay. Dio's receive timeout is 15 seconds.

## Demonstrating the states

Long-press the screen title to open **Mock API controls**:

- **Fail the next load:** enable it and choose Reload now to show the initial Error state. For the offline check, launch the app while the device is in airplane mode, then reconnect and tap Retry.
- **Fail the next save:** enable it, return to the list, and open an unread notice. The card should roll back to unread and show Retry.
- **Return an empty notice list:** enable it and choose Reload now to show the Empty state. Turn it off and reload to restore the fixtures.

A pull-to-refresh failure with existing data keeps the current list visible and displays a snackbar. This avoids replacing useful content with a full-screen error during refresh.

## Important implementation decisions

- **Five-second versus half-second delay:** the brief specifies five seconds in the states and Must Have sections, but about half a second in its Mock API paragraph. GET uses five seconds for the explicit skeleton verification; POST uses 500 ms for responsive optimistic actions.
- **12 records versus five examples:** the original five sample records are retained and seven fictional bilingual records are added.
- **Offline mode with an in-process mock:** the adapter checks `connectivity_plus` so airplane mode produces a connection error. Connectivity status detects connection types, not guaranteed internet reachability; normal request failures are also mapped to a friendly network error.
- **Relative-time labels:** fixture-only `age_minutes` values are converted by the mock adapter to full ISO timestamps at response time. The original time-only `published_at` values remain in the JSON fixture and are also accepted by the model parser.
- **Unread filter while expanding:** a notice remains visible when unread or when it is the currently expanded card. It leaves the Unread list when collapsed after being marked read. If an Unread filter is combined with a category and no notice matches, the screen offers the filtered-empty state rather than claiming the entire inbox is caught up.
- **Swipe-to-unread endpoint:** the brief does not define an unread endpoint. The project adds `/notices/{id}/unread` only to support the optional swipe bonus.
- **Retry behaviour:** provider automatic retry is disabled so a deterministic fail-once demo reaches the Error state instead of being retried automatically.

## What was intentionally cut

No authentication, real server, pagination, search, separate detail route, deep links, background synchronization, attachments download/opening, or production analytics. Those are outside the single-screen assessment scope.

## Tests

The included tests cover:

- Optimistic read state and rollback after a failed save.
- Concurrent saves for different notice IDs.
- Mark-all rollback.
- Keeping an expanded read notice visible in the Unread filter.
- Saving and restoring read-state overrides through SharedPreferences.

Manual verification should also cover the Loading, Empty, Error, retry, theme, and language states, plus the optional swipe and attachment behaviours.

## Submission checklist

- [ ] Run `dart run build_runner build --delete-conflicting-outputs`.
- [ ] Run `dart format --set-exit-if-changed .`.
- [ ] Run `flutter analyze` with no issues.
- [ ] Run `flutter test` successfully.
- [ ] Make at least three meaningful Git commits (five are planned).
- [ ] Capture screenshots for Notices, Expanded, Save failed, Loading, Empty, Error, Unread empty, Bangla, and Dark.
- [ ] Record a short walkthrough (approximately 30 seconds).
- [ ] Keep this README and `docs/AI_PROMPTS.md` with the submission.

## AI usage log

See [`docs/AI_PROMPTS.md`](docs/AI_PROMPTS.md) for the project prompt log.
