import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/features/bogo_offer/screens/bogo_offer_setup_screen.dart';
import 'package:sixam_mart_store/features/coupon/widgets/offer_ui_widgets.dart';
import 'package:sixam_mart_store/util/images.dart';

class BogoCampaignRequestBottomSheet extends StatelessWidget {
  final int? offerId;
  final String? status;
  final int buyQuantity;
  final int getQuantity;
  const BogoCampaignRequestBottomSheet({super.key, this.offerId, this.status, required this.buyQuantity, required this.getQuantity});

  @override
  Widget build(BuildContext context) {
    return OfferSheetFrame(
      onClose: () => Get.back(),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [

        const OfferBubble(image: Images.alert),
        const SizedBox(height: 18),

        AppDialogTexts(title: 'bogo_campaign_request'.tr, description: 'the_admin_has_invited_you_to_join_a_bogo_offer'.tr),
        const SizedBox(height: 24),

        CustomButtonWidget(
          buttonText: 'view_details'.tr,
          onPressed: () {
            Get.back();
            Get.to(() => BogoOfferSetupScreen(
              buyQuantity: buyQuantity, getQuantity: getQuantity, offerId: offerId, status: status,
            ));
          },
        ),

      ]),
    );
  }
}
