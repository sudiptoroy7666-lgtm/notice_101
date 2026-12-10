# AI-Assisted Development Record

**Project:** Notice 101 — Flutter Assessment  
**Purpose:** Document how AI tools were used during requirements analysis, architecture design, implementation planning, and source review.  
**Prepared:** 10 December 2026

---

## 1. AI-use approach

AI assistance was used as a development aid, not as a substitute for understanding or verification. The workflow followed these principles:

- **Requirements first:** The supplied assessment brief and wireframes were treated as the source of truth. Suggestions that were not required were kept out of the core scope unless they supported an explicitly requested bonus or a reliable demonstration.
- **Iterative design:** The initial architecture was reviewed and reduced to a proportionate solution for a single-screen application. A second AI-generated review was considered as a critique, not accepted automatically.
- **Technical review:** Recommendations were checked for practical consequences, including optimistic-update rollback, concurrent saves, persistence failures, refresh behaviour, dependency compatibility, and provider retry behaviour.
- **Human judgement:** The project owner selected the final scope and design decisions. AI-generated suggestions were accepted, modified, or rejected based on the brief and implementation needs.
- **Honest verification:** AI-generated source was statically inspected, but no claim is made that Flutter code generation, `flutter analyze`, or `flutter test` passed in the generation environment. Those checks remain part of the local verification procedure in the README.

## 2. Tools used

| Tool | Role in this project | Use in the workflow |
|---|---|---|
| ChatGPT (GPT-6) | Requirements analysis, architecture refinement, implementation, and source review | Produced the project blueprint and source package; reviewed design trade-offs and corrected implementation details. |
| Claude (model/version not recorded) | Independent design critique supplied by the project owner | Its review was compared against the assessment requirements. Useful points were incorporated selectively; unnecessary complexity was not adopted. |

*The Claude review was provided in the conversation by the project owner. This record does not imply that Claude generated or verified the submitted source code.*

## 3. Prompt and task record

The entries below record the substantive AI-assisted tasks in chronological order. Quotation marks are used only where the original user wording is available in the conversation; earlier requests are summarized rather than reconstructed as verbatim prompts.

### 3.1 Requirements analysis and initial architecture

- **Tool:** ChatGPT (GPT-6)
- **Task:** Analyse the supplied Notice 101 assessment PDF and prepare a system-design and implementation approach covering the required functionality and optional bonus features.
- **Prompt record:** The project owner requested a thorough architecture and coding-approach plan based on the supplied assessment PDF, including optional bonus features.
- **AI contribution:** Mapped the assessment scope into application layers, data flow, state management, mock API behaviour, persistence, UI states, testing, and delivery tasks.
- **Project-owner review:** Asked for a correctness and scope review, then requested a rewrite to remove inaccuracies and unnecessary complexity.
- **Outcome:** The initial design was not treated as final. It was simplified in later review rounds.

### 3.2 Scope reduction for a single-screen assignment

- **Tool:** ChatGPT (GPT-6)
- **Prompt (verbatim):** “This is a simple assignment why it the document Soo big ? Rewrite it appropriately”
- **AI contribution:** Reworked the plan around a small feature-first structure and prioritised core requirements before optional bonuses.
- **Project-owner review:** Supplied an alternative Claude blueprint and its critique of the shorter plan, asking for a comparison.
- **Outcome:** Kept the concise build order while retaining the technical safeguards that prevent visible state-management and demonstration bugs.

### 3.3 Independent critique and design reconciliation

- **Tool:** Claude (model/version not recorded), review supplied by the project owner; ChatGPT (GPT-6) for evaluation
- **Task:** Compare the alternative blueprint with the current design and identify which recommendations were technically justified for the assessment.
- **Review areas:** Offline error demonstration, presentation/domain/data dependency direction, the optional mark-unread endpoint, relative-time labels, unread-state visibility while expanding, concurrent operations, targeted rollback, provider retry behaviour, refresh handling, and test coverage.
- **Project-owner review:** Challenged the design with subsequent Claude revisions and requested a final assessment of the more complete blueprint.
- **Outcome:** Adopted per-notice in-flight tracking, targeted rollback, preservation of in-flight values during refresh, a mock unread endpoint for the swipe bonus, and disabled automatic provider retry for deterministic error demonstrations. Rejected extra DTO, use-case, and effects layers as disproportionate to the task.

### 3.4 Full project implementation

- **Tool:** ChatGPT (GPT-6)
- **Prompt (verbatim):** “Use this to make the full project”
- **AI contribution:** Generated the Flutter source structure, notice model, mock data, Dio mock adapter, repository, local read-state storage, Riverpod controller, UI components, localization resources, tests, README, and this AI-use record.
- **Implementation review:** Corrected source issues identified during review, including duplicated `const` keywords and a possible lost-update race when concurrent local read-state writes occur. The local persistence writes were serialized. The Dart 3.11 code-generation dependency set was pinned together rather than left to unconstrained resolution.
- **Outcome:** A source archive was assembled for local setup and verification. Generated code and platform runner folders are created by the setup commands in the README.

### 3.5 AI-use documentation refinement

- **Tool:** ChatGPT (GPT-6)
- **Prompt (verbatim):** “the ai prompt file seems unprofessional , make it proper and make it look like an good ai agent was used properly”
- **AI contribution:** Reorganised this file into a professional development record with tool roles, task-level prompt history, AI contributions, project-owner decisions, and verification boundaries.
- **Outcome:** The record describes the actual collaboration without inventing prompts, model versions, tests, or human verification that cannot be substantiated.

## 4. Key decisions made after AI review

| Area | Final decision | Reason |
|---|---|---|
| Architecture | Three layers: presentation, domain, and data | Clear separation without adding unnecessary use-case or service layers. |
| Notice model | One immutable Freezed model | Separate DTO/domain models were not justified for this static mock API. |
| Repository access | Presentation depends on a repository interface; `main.dart` supplies the implementation | Keeps data implementation details out of the UI and controller. |
| Optimistic updates | Track in-flight notice IDs and ignore duplicate operations on the same notice | Allows independent notices to save concurrently. |
| Rollback | Restore only the IDs changed by the failed operation | Avoids overwriting unrelated updates that occur while a request is pending. |
| Local persistence | Serialize writes; persist only after mock API success | Prevents concurrent preference writes from losing updates and avoids persisting failed operations. |
| Persistence failure | Keep an API-acknowledged change in the current session and show a separate warning | A local storage failure must not falsely reverse a successful API operation. |
| Refresh | Preserve existing data and in-flight values | A refresh failure should not replace a usable list with a full-screen error. |
| Error demonstration | Connectivity check plus deterministic fail-next controls | Supports the requested offline demonstration and repeatable testing. |
| Provider retry | Disable automatic retry for this assessment | Ensures fail-once scenarios reach the intended Error state predictably. |
| Bonus swipe | Add a mock mark-unread endpoint and use `Dismissible` with Undo | Supports the optional read/unread swipe interaction without another UI dependency. |
| Scope | Implement the required single-screen workflow before bonuses | Keeps effort aligned with the assessment rather than production-scale requirements. |

## 5. Verification status and remaining work

### Completed during source preparation

- Reviewed the project structure and import direction.
- Checked the project YAML/JSON resources and translation-key references.
- Checked that the fixture contains the intended 12 notice records.
- Reviewed the source for the identified concurrency and persistence concerns.
- Documented setup, dependency constraints, test commands, and manual demonstration steps in `README.md`.

### Must be completed in a Flutter environment

The generation environment did not have the Flutter/Dart SDK available. The following checks must therefore be run locally before submission:

1. `flutter pub get`
2. `dart run build_runner build --delete-conflicting-outputs`
3. `dart format --set-exit-if-changed .`
4. `flutter analyze`
5. `flutter test`
6. Run the app on a device/emulator and manually verify Loading, Empty, Error, retry, persistence, language/theme switching, and the optional interactions.

Do not mark these checks as passed in the submission until they have actually been run successfully.

## 6. Responsible-use statement

AI assistance supported planning, implementation, review, and documentation. The project owner remains responsible for understanding the code, checking that it matches the assessment brief, running the application and tests, reviewing generated output, and making the final submission decisions. AI-generated code and recommendations should be treated as proposals until verified in the target Flutter environment.
