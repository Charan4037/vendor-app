import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/util/images.dart';

class ItemDeleteDialog extends StatelessWidget {
  const ItemDeleteDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AppDialogShell(
      child: GetBuilder<StoreController>(builder: (storeController) {
        return SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [

            const AppDialogIconBubble(image: Images.deleteDialogIcon),
            const SizedBox(height: 18),

            AppDialogTexts(title: 'are_you_sure'.tr, description: 'you_want_to_delete_this_item_request'.tr),
            const SizedBox(height: 24),

            storeController.isLoading ? const AppDialogBusy() : Row(children: [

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
                    storeController.deleteItem(storeController.item!.id, pendingItem: true);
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
