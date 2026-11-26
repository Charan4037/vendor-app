import 'package:flutter/material.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/styles.dart';

class BottomNavItemWidget extends StatelessWidget {
  final String selectedIcon;
  final String unSelectedIcon;
  final String title;
  final Function? onTap;
  final bool isSelected;
  const BottomNavItemWidget({super.key, this.onTap, this.isSelected = false, required this.title, required this.selectedIcon, required this.unSelectedIcon});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    bool isDisabled = onTap == null;

    final Color color = isDisabled
        ? theme.disabledColor
        : (isSelected ? theme.primaryColor : theme.textTheme.bodyMedium!.color!.withValues(alpha: 0.75));

    final String icon = isSelected ? selectedIcon : unSelectedIcon;
    const double iconSize = 22;

    return Expanded(
      child: InkWell(
        onTap: onTap as void Function()?,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        child: Opacity(
          opacity: isDisabled ? 0.5 : 1.0,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [

            Image.asset(icon, height: iconSize, width: iconSize, fit: BoxFit.contain, color: color, filterQuality: FilterQuality.medium),

            const SizedBox(height: 3),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                title,
                maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
                style: (isSelected ? robotoBold : robotoRegular).copyWith(color: color, fontSize: 12),
              ),
            ),
            const SizedBox(height: 3),

            /// Active tab indicator.
            Container(
              height: 2.5, width: 24,
              decoration: BoxDecoration(
                color: isSelected && !isDisabled ? theme.primaryColor : Colors.transparent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

          ]),
        ),
      ),
    );
  }
}
