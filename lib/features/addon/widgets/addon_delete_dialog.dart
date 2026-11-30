import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_store/features/addon/controllers/addon_controller.dart';
import 'package:sixam_mart_store/util/images.dart';

class AddonDeleteDialog extends StatelessWidget {
  final int addonID;
  const AddonDeleteDialog({super.key, required this.addonID});

  @override
  Widget build(BuildContext context) {
    return AppDialogShell(
      child: GetBuilder<AddonController>(builder: (addonController) {
        return SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [

            const AppDialogIconBubble(image: Images.deleteDialogIcon),
            const SizedBox(height: 18),

            AppDialogTexts(title: 'are_you_sure'.tr, description: 'you_want_to_delete_this_addon'.tr),
            const SizedBox(height: 24),

            addonController.isLoading ? const AppDialogBusy() : Row(children: [

              Expanded(
                child: AppDialogButton(
                  label: 'cancel'.tr,
                  kind: AppDialogButtonKind.quiet,
                  onTap: () {
                    Get.back();
                  },
                ),
              ),
              const SizedBox(width: 12),

              Expanded(
                child: AppDialogButton(
                  label: 'yes_delete'.tr,
                  kind: AppDialogButtonKind.danger,
                  onTap: () {
                    addonController.deleteAddon(addonID);
                  },
                ),
              ),

            ]),

          ]),
        );
      }),
    );
  }
}
