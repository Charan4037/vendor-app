import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/features/coupon/widgets/offer_ui_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/images.dart';

class LeaveBogoOfferConfirmationBottomSheet extends StatelessWidget {
  final VoidCallback onConfirm;
  const LeaveBogoOfferConfirmationBottomSheet({super.key, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final ThemeData theme = Theme.of(context);

    return OfferSheetFrame(
      child: Column(mainAxisSize: MainAxisSize.min, children: [

        const OfferBubble(image: Images.warning),
        const SizedBox(height: 18),

        AppDialogTexts(description: 'are_you_sure_to_leave'.tr),
        const SizedBox(height: 24),

        OfferButtonRow(
          secondary: CustomButtonWidget(
            buttonText: 'no'.tr,
            color: t.neutralTileBg,
            textColor: t.text,
            isBorder: true,
            borderColor: t.neutralTileBorder,
            onPressed: () => Get.back(),
          ),
          primary: CustomButtonWidget(
            buttonText: 'yes'.tr,
            color: theme.colorScheme.error,
            onPressed: () {
              Get.back();
              onConfirm();
            },
          ),
        ),

      ]),
    );
  }
}
