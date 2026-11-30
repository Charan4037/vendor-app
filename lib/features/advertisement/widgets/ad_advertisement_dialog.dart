import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_store/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart_store/features/coupon/widgets/offer_ui_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/images.dart';

class AddAdvertisementDialog extends StatelessWidget {
  const AddAdvertisementDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return AppDialogShell(
      maxWidth: 500,
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          Align(
            alignment: Alignment.topRight,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: (){
                Get.back();
              },
              child: Padding(padding: const EdgeInsets.all(2), child: Icon(Icons.close_rounded, size: 22, color: t.textMuted)),
            ),
          ),

          OfferBubble(positive: true, size: 96, imageWidget: CustomAssetImageWidget(Images.adsImage, height: 56, width: 56)),
          const SizedBox(height: 18),

          AppDialogTexts(
            title: 'want_to_get_highlighted'.tr,
            description: 'create_ads_to_get_highlighted_on_the_app_and_web_browser'.tr,
          ),
          const SizedBox(height: 22),

          AppDialogButton(
            label: 'create_ads'.tr,
            onTap: (){
              Get.back();
              // Get.find<AdvertisementController>().resetAllValues();
              // Get.to(()=>const CreateAdvertisementScreen(isEditScreen: false));
            },
          ),

        ]),
      ),
    );
  }
}
