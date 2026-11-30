import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_store/util/images.dart';

/// "Do you want to cancel this payment?" - the standard dialog look, with one clear red button.
class FundPaymentDialogWidget extends StatelessWidget {
  const FundPaymentDialogWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return AppDialogShell(
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          const AppDialogIconBubble(image: Images.warning),
          const SizedBox(height: 18),

          AppDialogTexts(description: 'do_you_want_to_cancel_this_payment'.tr),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: AppDialogButton(
              label: 'cancel_payment'.tr,
              kind: AppDialogButtonKind.danger,
              onTap: () {
                Get.back();
                Get.back();
              },
            ),
          ),

        ]),
      ),
    );
  }
}
