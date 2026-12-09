import 'package:material_ui/material_ui.dart';
import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';

class ArcticCard extends StatelessWidget {
  const ArcticCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.onLongPress,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin ?? const EdgeInsets.only(bottom: ArcticSpacing.md),
      child: Material(
        color:
            color ??
            Theme.of(context).cardTheme.color ??
            ArcticTheme.arcticCard,
        borderRadius: ArcticRadius.lgAll,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: ArcticRadius.lgAll,
          child: Padding(
            padding: padding ?? const EdgeInsets.all(ArcticSpacing.lg),
            child: child,
          ),
        ),
      ),
    );
  }
}
