import 'package:sixam_mart_store/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomAppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final bool isBackButtonExist;
  final Widget? menuWidget;
  final Function? onTap;
  final Widget? titleWidget;
  final PreferredSizeWidget? bottom;
  final double elevation;
  const CustomAppBarWidget({super.key, this.title, this.isBackButtonExist = true, this.menuWidget, this.onTap, this.titleWidget, this.bottom, this.elevation = 2});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: titleWidget ?? Text(title!, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 18, height: 1.2, color: Theme.of(context).textTheme.bodyLarge!.color)),
      centerTitle: true,
      leading: isBackButtonExist ? IconButton(
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        color: Theme.of(context).textTheme.bodyLarge!.color,
        onPressed: onTap as void Function()? ?? () => Get.back(),
      ) : const SizedBox(),
      backgroundColor: Theme.of(context).cardColor,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.black.withValues(alpha: Get.isDarkMode ? 0.0 : 0.10),
      shape: Border(bottom: BorderSide(color: Get.isDarkMode ? Colors.white.withValues(alpha: 0.1) : const Color(0xFFE3E9E5))),
      elevation: elevation > 1 ? 1 : elevation,
      scrolledUnderElevation: elevation > 1 ? 1 : elevation,
      actions: menuWidget != null ? [menuWidget!] : null,
      bottom: bottom,
    );
  }

  @override
  Size get preferredSize => Size(1170, GetPlatform.isDesktop ? (bottom != null ? 120 : 70) : (bottom != null ? 100 : 60));
}
