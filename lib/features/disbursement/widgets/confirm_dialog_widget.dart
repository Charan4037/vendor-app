import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_store/features/disbursement/controllers/disbursement_controller.dart';
import 'package:sixam_mart_store/util/images.dart';

/// "Are you sure you want to delete this method?" - the standard dialog look.
class ConfirmDialogWidget extends StatelessWidget {
  final int id;
  const ConfirmDialogWidget({super.key, required this.id, });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DisbursementController>(
        builder: (disbursementController) {
          return AppDialogShell(
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [

                const AppDialogIconBubble(image: Images.warning),
                const SizedBox(height: 18),

                AppDialogTexts(description: 'are_you_sure_to_delete_this_method'.tr),
                const SizedBox(height: 24),

                !disbursementController.isDeleteLoading ? Row(children: [
                  Expanded(
                    child: AppDialogButton(
                      label: 'cancel'.tr,
                      kind: AppDialogButtonKind.quiet,
                      onTap: () => Get.back(),
                    ),
                  ),
                  const SizedBox(width: 12),

                  Expanded(
                    child: AppDialogButton(
                      label: 'ok'.tr,
                      onTap: () => disbursementController.deleteMethod(id),
                    ),
                  ),
                ]) : const AppDialogBusy(),

              ]),
            ),
          );
        }
    );
  }
}
