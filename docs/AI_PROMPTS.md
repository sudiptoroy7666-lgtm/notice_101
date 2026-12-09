# AI usage log

Record each AI prompt used for project work. Keep the original wording and add a brief note about what was accepted or changed manually.

## 1. Project implementation

- **Tool:** ChatGPT
- **Prompt:** “Use this to make the full project”
- **Result:** Created the Notice 101 Flutter project structure, implementation, mock data, localization, tests, README, and delivery notes from the agreed blueprint and supplied assessment brief.
- **Manual verification still required:** Run dependency resolution, code generation, formatting, analysis, tests, and the application on a Flutter 3.41.3 / Dart 3.11.1 environment.

## Implementation notes

- Added a serialized SharedPreferences write queue after reviewing concurrent optimistic saves; this prevents independent read-state writes from losing each other.
- Pinned the Dart 3.11-compatible code-generation toolchain: `riverpod_generator` 4.0.4, `freezed` 3.2.6-dev.1, and `build_runner` 2.15.1.
