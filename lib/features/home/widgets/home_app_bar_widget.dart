import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/features/notification/controllers/notification_controller.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// Home header: brand mark + name + tagline on the left, notification bell (with unread
/// count) and the vendor's profile photo (with online dot) on the right.
class HomeAppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBarWidget({super.key});

  static const double _height = 64;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color textColor = theme.textTheme.bodyLarge!.color!;

    return AppBar(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: _height,
      titleSpacing: Dimensions.paddingSizeDefault,
      automaticallyImplyLeading: false,
      /// A transparent app bar makes Flutter assume a dark background and draw the status
      /// bar (time, battery, notification icons) in WHITE - invisible on this pale header.
      /// Set the icon colour explicitly: dark icons on the light theme, light icons on dark.
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark, // Android
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,     // iOS (reversed meaning)
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      ),
      /// Pale green wash at the top (behind the status bar too) that fades into the page.
      flexibleSpace: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [
              isDark ? theme.primaryColor.withValues(alpha: 0.14) : const Color(0xFFE8F6EF),
              theme.scaffoldBackgroundColor,
            ],
          ),
        ),
      ),
      title: Row(children: [

        Image.asset(Images.refLogo, height: 40, width: 40, filterQuality: FilterQuality.medium),
        const SizedBox(width: Dimensions.paddingSizeSmall),

        Expanded(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              'Vendor',
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: 20, height: 1.15, color: textColor),
            ),
            /// Scales down instead of cutting the tagline on a narrow phone.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                'grow_your_food_business'.tr,
                maxLines: 1,
                style: robotoRegular.copyWith(fontSize: 12, color: textColor.withValues(alpha: 0.65)),
              ),
            ),
          ]),
        ),
        const SizedBox(width: Dimensions.paddingSizeSmall),

        /// Bell
        GetBuilder<NotificationController>(builder: (notificationController) {
          int unread = 0;
          if(notificationController.hasNotification) {
            unread = (notificationController.notificationList?.length ?? 0) - (notificationController.getSeenNotificationCount() ?? 0);
            if(unread < 1) {
              unread = 1;
            }
          }

          return Semantics(
            button: true, label: 'notification'.tr,
            child: InkWell(
              onTap: () => Get.toNamed(RouteHelper.getNotificationRoute()),
              customBorder: const CircleBorder(),
              child: Stack(clipBehavior: Clip.none, children: [
                Container(
                  height: 38, width: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: theme.cardColor, shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, 3))],
                  ),
                  /// A plain, whole bell. (The old bell picture had a notch cut out of its top-right corner for a dot.)
                  child: Icon(Icons.notifications_rounded, size: 22, color: textColor),
                ),

                if(unread > 0)
                  Positioned(
                    top: -4, right: -4,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5484D),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: theme.cardColor, width: 1.5),
                      ),
                      child: Text(
                        unread > 99 ? '99+' : '$unread',
                        maxLines: 1,
                        style: robotoBold.copyWith(fontSize: 9, color: Colors.white, height: 1.1),
                      ),
                    ),
                  ),
              ]),
            ),
          );
        }),
        const SizedBox(width: Dimensions.paddingSizeSmall),

        /// Profile photo with online dot
        GetBuilder<ProfileController>(builder: (profileController) {
          final String image = profileController.profileModel?.imageFullUrl ?? '';

          return Semantics(
            button: true, label: 'profile'.tr,
            child: InkWell(
              onTap: () => Get.toNamed(RouteHelper.getProfileRoute()),
              customBorder: const CircleBorder(),
              child: Stack(clipBehavior: Clip.none, children: [
                Container(
                  height: 38, width: 38,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle, color: theme.cardColor,
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, 3))],
                  ),
                  child: ClipOval(
                    child: image.isNotEmpty
                        ? CustomImageWidget(image: image, height: 34, width: 34, fit: BoxFit.cover)
                        /// No photo yet: a clear person icon on a soft green disc.
                        : Container(
                            height: 34, width: 34,
                            color: theme.primaryColor.withValues(alpha: isDark ? 0.25 : 0.14),
                            alignment: Alignment.center,
                            child: Icon(Icons.person_rounded, size: 22, color: theme.primaryColor),
                          ),
                  ),
                ),
                Positioned(
                  bottom: 0, right: 0,
                  child: Container(
                    height: 11, width: 11,
                    decoration: BoxDecoration(
                      color: theme.primaryColor, shape: BoxShape.circle,
                      border: Border.all(color: theme.cardColor, width: 1.8),
                    ),
                  ),
                ),
              ]),
            ),
          );
        }),

      ]),
    );
  }
}
