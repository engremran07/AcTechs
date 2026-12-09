---
description: Code quality, dead-code, and large-file edit rules for AC Techs (solo model).
paths:
  - lib/**/*.dart
  - pubspec.yaml
---

# Code Quality Rules — AC Techs

## Zero problems

`flutter analyze` ("No issues found!") and the Problems panel must be clean for every file type before building, deploying, or committing. Check each edited file for errors first, then run `flutter analyze`. One issue is a hard stop.

## Large-File Edit Protocol (REG-018)

For files over 800 lines (for example `job_repository.dart`, `settings_screen.dart`, `whats_new_dialog.dart`):

1. One logical block per edit; never apply multi-hunk structural patches.
2. Check for errors after every edit; fix before the next edit.
3. After three failed or drifting patches on one file, run `git checkout HEAD -- <file>` and re-apply incrementally.
4. Anchor each edit with at least three unique context lines.

Prefer splitting new work into extracted files under 800 lines.

## Dead code

- A provider needs at least one `ref.watch/read/listen` consumer outside its definition. `ref.invalidate()` on sign-out is not a consumer.
- A widget in `lib/core/widgets/` needs at least one instantiation in `lib/features/`.
- A package in `pubspec.yaml` must be imported in `lib/`. Add dependencies only after confirming no existing one does the job.

## Reuse before writing

- Utilities: `lib/core/utils/` (`AppFormatters`, `InvoiceUtils`, `NumeralNormalizer`). Never call `DateFormat(...)` ad hoc.
- UI: `lib/core/widgets/`. Colors and spacing from `AppColors`, `AppSpacing`, `DesignTokens`; never inline `Color(0x…)` or `TextStyle(…)`.
- Errors: `AppFeedback.error` and custom error cards; never a raw `SnackBar` for errors.
- Persistence: `AppConstants.*` for every collection and document name; never string literals.
- Strings: `context.l10n.*` only. Check all three ARB files before adding a key.

## Domain boundaries

- Repositories wrap every Firestore call and throw `AppException` subclasses; no raw Firebase errors reach the UI, and failures are never turned into silent `null` or empty results.
- No role vocabulary in code or strings (admin, approval, workspace, tenant). A technician is only a roster profile.

## Debt signals

| Signal | Action |
| --- | --- |
| Provider only invalidated | Remove it |
| Widget with no usage | Remove it |
| Collection string literal in `lib/` | Replace with `AppConstants.*` |
| `Navigator.push()` | Use `context.push()` |
| Ad hoc bottom padding to clear the nav bar | Use `ShellInsets` / `AppScaffoldBody` |
| Two providers on the same Firestore path | Consolidate |
| `print()` | Use the project logger |
