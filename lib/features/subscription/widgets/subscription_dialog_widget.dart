import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_store/features/subscription/controllers/subscription_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// The "Are you sure?" dialog of the subscription pages (cancel the plan, move to commission): same look as every other
/// dialog in the app.
class SubscriptionDialogWidget extends StatelessWidget {
  final String icon;
  final String? title;
  final String description;
  final Function onYesPressed;
  const SubscriptionDialogWidget({super.key,
    required this.icon, this.title, required this.description, required this.onYesPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AppDialogShell(
      maxWidth: 500,
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          AppDialogIconBubble(image: icon),
          const SizedBox(height: 18),

          AppDialogTexts(title: title, description: description),
          const SizedBox(height: 24),

          GetBuilder<SubscriptionController>(builder: (subscriptionController) {
            return subscriptionController.isLoading ? const AppDialogBusy() : Row(children: [

              Expanded(child: AppDialogButton(
                label: 'no'.tr, kind: AppDialogButtonKind.quiet,
                onTap: () => Get.back(),
              )),
              const SizedBox(width: 12),

              Expanded(child: AppDialogButton(
                label: 'yes'.tr,
                onTap: () => onYesPressed(),
              )),

            ]);
          }),

        ]),
      ),
    );
  }
}
