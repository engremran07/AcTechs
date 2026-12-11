---
applyTo: lib/features/shell/**,lib/routing/**,lib/core/widgets/**,lib/core/theme/**,lib/features/*/presentation/**
---

# Shell, Navigation, and UI — AC Techs (solo model)

Contract: [solo contract section 4](../../docs/governance/SOLO_CONTRACT.md) and
[plan section 2.3](../../docs/governance/SOLO_MODEL_PLAN.md).

## Single shell

- One `AppShell` using `StatefulShellRoute.indexedStack`. Navigation follows
  [D-009](../../docs/governance/DECISION_REGISTER.md): tabs `/today`, `/jobs`,
  `/invoices`, `/money`, `/billing`, plus a standard side drawer for secondary
  destinations. Customer Invoices and Company Payments are the two financial
  domains; invoice documents belong to Customer Invoices, while invoice-profile
  and header/footer configuration is managed from Settings via the existing
  `/billing/setup` route. See [the solo contract](../../docs/governance/SOLO_CONTRACT.md)
  for the canonical route map. Tablet/desktop uses a `NavigationRail` at
  existing breakpoints.
- No `TechShell`, `AdminShell`, `/tech/*`, `/admin/*`, role redirects, or zoom
  drawer. Auth redirects only gate on signed-in, verified, and profile state.
- `context.go` is only for tab changes and auth redirects; detail/edit flows
  (`/jobs/:id`, `/jobs/:id/edit`, `/technicians`, `/settings`, …) use
  `context.push`. Never `Navigator.push` in presentation code.
- `ShellBackNavigationScope` is kept: double-back exit only on the shell root;
  non-root tabs return to the Today tab first.

## Floating bottom bar

- A custom floating container (inset, rounded, safe-area gap) around the
  Material 3 `NavigationBar`. It hides on scroll-down and returns on
  scroll-up via a depth-0, active-tab-filtered `NotificationListener` at the
  shell; always visible at scroll top, on tab change, route return, and when
  the keyboard hides.
- Honor `MediaQuery.disableAnimations`, RTL order, ≥ 48dp targets, and
  semantics. Height, radius, margin, and motion are `design_tokens.dart`
  values.

## ShellInsets (single source of bottom clearance)

- Only `ShellInsets` publishes the bar's current extent; lists and forms use
  `AppScaffoldBody`. FABs and sticky actions position from `ShellInsets`.
  Never add ad-hoc bottom padding or fixed `SizedBox` spacers to dodge the bar.
- A widget test asserts no interactive element overlaps the bar at three screen
  sizes × three locales.

## Conventions

- Colors from `AppColors`/`Theme`, spacing from `AppSpacing`, motion and sizes
  from `DesignTokens`; no inline `Color(0x…)` or `TextStyle(…)`.
- All user text via `context.l10n.*`; numbers via `AppFormatters`
  (Western digits). Pull-to-refresh uses `ArcticRefreshIndicator`.
- Swipe cards use a stable `ValueKey(item.id)`, never `UniqueKey()`.
- Widgets are stateless unless holding local animation/form state; business
  logic lives in repositories, not widgets.
- Errors render a custom localized card with icon, title, description, and an
  action; never a raw exception or default SnackBar.
- Every provider needs a consumer; every `core/widgets` class needs a feature
  usage.
