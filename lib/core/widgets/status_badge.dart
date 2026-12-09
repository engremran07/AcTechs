import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

/// Semantic status colors resolved from the active theme (dark, light or
/// high contrast) so badges stay readable in every mode.
class StatusPalette {
  const StatusPalette._({
    required this.success,
    required this.warning,
    required this.pending,
    required this.error,
    required this.primary,
  });

  final Color success;
  final Color warning;
  final Color pending;
  final Color error;
  final Color primary;

  static StatusPalette of(BuildContext context) {
    final theme = Theme.of(context);
    if (theme.scaffoldBackgroundColor == ArcticTheme.hcBg) {
      return const StatusPalette._(
        success: ArcticTheme.hcSuccess,
        warning: ArcticTheme.hcWarning,
        pending: ArcticTheme.hcPending,
        error: ArcticTheme.hcError,
        primary: ArcticTheme.hcBlue,
      );
    }
    if (theme.brightness == Brightness.light) {
      return const StatusPalette._(
        success: ArcticTheme.lightSuccess,
        warning: ArcticTheme.lightWarning,
        pending: ArcticTheme.lightPending,
        error: ArcticTheme.lightError,
        primary: ArcticTheme.lightBlue,
      );
    }
    return const StatusPalette._(
      success: ArcticTheme.arcticSuccess,
      warning: ArcticTheme.arcticWarning,
      pending: ArcticTheme.arcticPending,
      error: ArcticTheme.arcticError,
      primary: ArcticTheme.arcticBlue,
    );
  }
}

/// A pill with an icon and a label. The icon shape and the text carry the
/// meaning, so the state is never conveyed by color alone.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    this.fontSize = 12,
  });

  final IconData icon;
  final String label;
  final Color color;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: color,
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
    );
    return Semantics(
      label: label,
      container: true,
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: ArcticSpacing.md,
            vertical: ArcticSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: ArcticRadius.xlAll,
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: fontSize + 4, color: color),
              const SizedBox(width: ArcticSpacing.xs),
              Flexible(
                child: Text(
                  label,
                  style: textStyle,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Job lifecycle badge: open, completed, partial, postponed or cancelled.
class JobStatusBadge extends StatelessWidget {
  const JobStatusBadge({super.key, required this.status, this.fontSize = 12});

  final JobStatus status;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final palette = StatusPalette.of(context);
    final (icon, color, label) = switch (status) {
      JobStatus.open => (
        Icons.play_circle_outline_rounded,
        palette.primary,
        l.jobStatusOpen,
      ),
      JobStatus.completed => (
        Icons.check_circle_rounded,
        palette.success,
        l.completed,
      ),
      JobStatus.partial => (
        Icons.timelapse_rounded,
        palette.pending,
        l.jobStatusPartial,
      ),
      JobStatus.postponed => (
        Icons.pause_circle_outline_rounded,
        palette.warning,
        l.postponed,
      ),
      JobStatus.cancelled => (Icons.cancel_rounded, palette.error, l.cancelled),
    };
    return StatusPill(
      icon: icon,
      label: label,
      color: color,
      fontSize: fontSize,
    );
  }
}

typedef StatusBadge = JobStatusBadge;
