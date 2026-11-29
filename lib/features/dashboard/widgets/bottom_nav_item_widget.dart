import 'package:flutter/material.dart';
import 'package:sixam_mart_store/common/widgets/stroke_icon_widget.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// One tab of the bottom bar: an icon, and under it the name. The selected tab gets a soft green pill behind its icon
/// (which slides open smoothly) and a bold green name - no underline. Disabled tabs (while the profile is still loading) are dimmed.
///
/// The icon is a picture ([selectedIcon] / [unSelectedIcon]) or, when [iconShapes] is given, a line icon drawn from SVG shapes.
class BottomNavItemWidget extends StatelessWidget {
  final String selectedIcon;
  final String unSelectedIcon;
  final String? iconShapes;
  final String title;
  final Function? onTap;
  final bool isSelected;
  const BottomNavItemWidget({super.key, this.onTap, this.isSelected = false, required this.title, required this.selectedIcon, required this.unSelectedIcon, this.iconShapes});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final bool isDisabled = onTap == null;
    final bool active = isSelected && !isDisabled;

    final Color color = isDisabled
        ? theme.disabledColor
        : (isSelected ? theme.primaryColor : theme.textTheme.bodyMedium!.color!.withValues(alpha: 0.7));

    final String icon = isSelected ? selectedIcon : unSelectedIcon;
    const double iconSize = 23;

    return Expanded(
      child: InkWell(
        onTap: onTap as void Function()?,
        borderRadius: BorderRadius.circular(20),
        child: Opacity(
          opacity: isDisabled ? 0.5 : 1.0,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [

            /// the icon, on a soft pill that opens up when this tab is the selected one
            AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              width: active ? 58 : 36, height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? theme.primaryColor.withValues(alpha: isDark ? 0.22 : 0.13) : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: iconShapes != null
                  ? StrokeIconWidget(iconShapes!, size: iconSize, color: color, strokeWidth: isSelected ? 2.1 : 1.9)
                  : Image.asset(icon, height: iconSize, width: iconSize, fit: BoxFit.contain, color: color, filterQuality: FilterQuality.medium),
            ),
            const SizedBox(height: 3),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                title,
                maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
                style: (isSelected ? robotoBold : robotoMedium).copyWith(color: color, fontSize: 11.5, height: 1.1),
              ),
            ),

          ]),
        ),
      ),
    );
  }
}
