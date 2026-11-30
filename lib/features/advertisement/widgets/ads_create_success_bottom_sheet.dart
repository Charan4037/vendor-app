import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/features/coupon/widgets/offer_ui_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

class AdsCreateSuccessBottomSheet extends StatelessWidget {
  const AdsCreateSuccessBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return OfferSheetFrame(
      footer: CustomButtonWidget(
        buttonText: 'okay'.tr,
        onPressed: () => Get.back(),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [

        OfferBubble(
          positive: true, size: 132,
          imageWidget: CustomAssetImageWidget(Images.adsSuccess, height: 84, width: 84),
        ),
        const SizedBox(height: 18),

        Text('ads_created_successfully'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 19, height: 1.25, color: t.text)),
        const SizedBox(height: 8),

        Text('congratulation_description'.tr, textAlign: TextAlign.center, style: robotoRegular.copyWith(fontSize: 14.5, height: 1.45, color: t.textMuted)),

      ]),
    );
  }
}
