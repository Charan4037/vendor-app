import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

class AnnouncementStatusBottomSheet extends StatefulWidget {
  const AnnouncementStatusBottomSheet({super.key});

  @override
  State<AnnouncementStatusBottomSheet> createState() => _AnnouncementStatusBottomSheetState();
}

class _AnnouncementStatusBottomSheetState extends State<AnnouncementStatusBottomSheet> {
  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      width: context.width,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: GetBuilder<StoreController>(builder: (storeController) {
            return Column(mainAxisSize: MainAxisSize.min, children: [

              Container(
                height: 4, width: 40,
                decoration: BoxDecoration(color: t.cardBorder, borderRadius: BorderRadius.circular(4)),
              ),
              const SizedBox(height: 24),

              const AppDialogIconBubble(image: Images.cautionDialogIcon),
              const SizedBox(height: 18),

              Text('are_you_sure'.tr, style: robotoBold.copyWith(fontSize: 19, color: t.text), textAlign: TextAlign.center),
              const SizedBox(height: 8),

              Text(
                storeController.announcementStatus ? 'you_want_to_disable_announcement'.tr : 'you_want_to_enable_announcement'.tr,
                style: robotoRegular.copyWith(fontSize: 14.5, height: 1.45, color: t.textMuted), textAlign: TextAlign.center,
              ),
              const SizedBox(height: 26),

              Row(children: [
                Expanded(
                  child: AppDialogButton(
                    label: 'no'.tr,
                    kind: AppDialogButtonKind.quiet,
                    onTap: () {
                      Get.back();
                    },
                  ),
                ),
                const SizedBox(width: 12),

                Expanded(
                  child: AppDialogButton(
                    label: 'yes'.tr,
                    kind: AppDialogButtonKind.danger,
                    onTap: () async {
                      storeController.setAnnouncementStatus(!storeController.announcementStatus);
                      Get.back();
                    },
                  ),
                ),

              ]),

            ]);
          }),
        ),
      ),
    );
  }
}
