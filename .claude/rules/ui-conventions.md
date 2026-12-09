---
description: UI conventions for presentation-layer files — AppShell, floating bar insets, l10n, WhatsApp.
paths:
  - lib/features/*/presentation/**
  - lib/core/widgets/**
---

# UI Conventions — AC Techs

## Shell and floating bar

- One `AppShell`; tabs and standard side drawer follow [D-009](../../docs/governance/DECISION_REGISTER.md). Settings, Technicians, Companies, Reports, Import and Company Payments are pushed secondary routes. Tablet/desktop show a `NavigationRail`.
- The bar floats, is inset and rounded, hides on scroll-down, and returns on scroll-up, at scroll top, on tab change, and when the keyboard hides. Honor `MediaQuery.disableAnimations`, RTL order, ≥ 48dp targets, and semantics. Tokens live in `design_tokens.dart`.
- **Every screen respects the bar inset.** Wrap list/form bodies in `AppScaffoldBody`; position FABs and sticky actions from `ShellInsets`. Never add ad hoc bottom padding to clear the bar.
- `shellIndex` resolution returns `-1` for pushed non-tab routes.
- Shell-root back uses `ShellBackNavigationScope` (double-back to exit only on a tab root); no standalone `PopScope` for this. Use `context.go` only for tab and auth changes, `context.push` for details; never `Navigator.push`.
- A standard side drawer replaces More (D-009); no zoom drawer or role shells.

## Look and behavior

- Material 3 dark, arctic blue seed `#00D4FF`; Arctic* widgets (`ArcticCard`, `ArcticButton`, `ArcticInput`, `ArcticBadge`); glass-style cards with subtle borders.
- Status colors: cyan = info/open, amber = partial/postponed/unpaid, green = completed/paid, red = cancelled/error.
- Errors use custom error cards or `AppFeedback`, not default SnackBars. Loading prefers shimmer skeletons. Refresh uses `ArcticRefreshIndicator`.
- Animation: `flutter_animate`, 220ms entrance, 180ms exit, 60ms stagger; no motion when animations are disabled.
- Page padding `EdgeInsets.symmetric(horizontal: 16)`; 10–12px between cards.
- Destructive actions (reset my data, delete) carry a warning color, icon, and typed or explicit confirmation.

## Text, locale, digits

- All text via `context.l10n`; new keys go in en, ur, and ar together. Test RTL (Urdu, Arabic) for every screen.
- Western digits everywhere ([numerals-and-excel](numerals-and-excel.md)).

## Technician and contact UI

- A saved job card always shows the technician's name and contact number. Use the central searchable technician picker; never a one-off dropdown.
- WhatsApp action is a `wa.me` link with the **WhatsApp icon**, never an SMS icon, using the normalized E.164 number (PK default, SA selectable). The call action is separate. Use the existing `whatsapp_launcher.dart`.
- Company receipt and per-technician payout are separate (D-009); aggregate job payout must not bypass individual technician evidence. Job lifecycle is independent.
- Swipe cards need `ValueKey(item.id)`; never `UniqueKey()`.

## Tests

A widget test asserts that no interactive element overlaps the bar rect at three screen sizes and three locales.
