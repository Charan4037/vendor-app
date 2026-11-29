import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/stroke_icon_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_icons.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/notification/controllers/notification_controller.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// "Profile" title on the left, a bordered bell button on the right (56px tall bar).
class ProfileTopBarWidget extends StatelessWidget {
  const ProfileTopBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [

          Expanded(
            child: Text(
              'profile'.tr, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: 22, letterSpacing: -0.2, color: t.text),
            ),
          ),

          GetBuilder<NotificationController>(builder: (notificationController) {
            return Semantics(
              button: true, label: 'notification'.tr,
              child: InkWell(
                onTap: () => Get.toNamed(RouteHelper.getNotificationRoute()),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 44, width: 44,
                  decoration: BoxDecoration(
                    color: t.card, borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
                  ),
                  child: Stack(alignment: Alignment.center, children: [
                    StrokeIconWidget(ProfileIcons.bell, size: 20, color: t.text, strokeWidth: 1.8),

                    /// Small dot when there is something unread.
                    if(notificationController.hasNotification)
                      Positioned(
                        top: 10, right: 11,
                        child: Container(
                          height: 9, width: 9,
                          decoration: BoxDecoration(color: t.brand, shape: BoxShape.circle, border: Border.all(color: t.card, width: 1.5)),
                        ),
                      ),
                  ]),
                ),
              ),
            );
          }),

        ]),
      ),
    );
  }
}
