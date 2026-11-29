import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// The green top of the profile pages: a soft gradient with a few light circles, the page title, a round back button, an
/// optional menu button, and the round photo that sits half on the green and half on the page below it.
class ProfileBgWidget extends StatelessWidget {
  final Widget circularImage;
  final Widget mainWidget;
  final bool backButton;
  final Widget? menuButton;
  /// The page title on the green (the default is "Edit Profile").
  final String? title;
  const ProfileBgWidget({super.key, required this.mainWidget, required this.circularImage, required this.backButton, this.menuButton, this.title});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final double top = MediaQuery.of(context).padding.top;

    return Column(children: [

      Stack(clipBehavior: Clip.none, children: [

        /// the green
        Container(
          width: double.infinity, height: 260,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: t.dark ? [const Color(0xFF1B6B3E), const Color(0xFF0F4A2B)] : [const Color(0xFF2A9A56), const Color(0xFF14603A)],
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(children: [
            Positioned(right: -50, top: -40, child: Container(height: 200, width: 200, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.07)))),
            Positioned(left: -60, top: 70, child: Container(height: 160, width: 160, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.05)))),
            Positioned(right: 60, bottom: 10, child: Container(height: 90, width: 90, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.05)))),
          ]),
        ),

        /// the page's own colour rising over the bottom of the green, with rounded corners
        Positioned(
          top: 200, left: 0, right: 0, bottom: 0,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              color: t.page,
            ),
          ),
        ),

        Positioned(
          top: top + 12, left: 64, right: 64,
          child: Text(
            title ?? 'edit_profile'.tr, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge + 2, color: Colors.white),
          ),
        ),

        if(backButton) Positioned(
          top: top + 4, left: 12,
          child: Material(
            color: Colors.white.withValues(alpha: 0.18), shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(), onTap: () => Get.back(),
              child: const SizedBox(height: 40, width: 40, child: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18)),
            ),
          ),
        ),

        if(menuButton != null) Positioned(
          top: top + 4, right: 12,
          child: menuButton!,
        ),

        Positioned(
          top: 148, left: 0, right: 0,
          child: circularImage,
        ),

      ]),

      Expanded(
        child: mainWidget,
      ),

    ]);
  }
}
