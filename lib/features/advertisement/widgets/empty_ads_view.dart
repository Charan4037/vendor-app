import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/features/coupon/widgets/offer_ui_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

class EmptyAdsView extends StatelessWidget {
  final List<int>? counts;
  const EmptyAdsView({super.key, this.counts});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    bool isAdsEmpty = false;

    for(int i=0; i<counts!.length; i++){
      if(counts![i] > 0){
        isAdsEmpty = false;
        break;
      }else{
        isAdsEmpty = true;
      }
    }

    final Widget icon = CustomAssetImageWidget(Images.adsListImage, height: 44, width: 44);

    return !isAdsEmpty ? SingleChildScrollView(
      child: OfferEmptyState(image: icon, text: 'no_data_available'.tr),
    ) : SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 40, 0, 20),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [

          OfferEmptyState(
            image: icon,
            text: 'advertisement_list'.tr,
            subText: 'uh_oh_You_didnt_created_any_advertisement_yet'.tr,
            action: SizedBox(
              width: 260,
              child: CustomButtonWidget(
                buttonText: 'create_ads'.tr,
                onPressed: (){
                  Get.toNamed(RouteHelper.getCreateAdvertisementRoute());
                },
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.neutralTileBorder)),
              child: Text(
                'by_creating_advertisement'.tr,
                textAlign: TextAlign.center,
                style: robotoRegular.copyWith(fontSize: 13, height: 1.45, color: t.textMuted),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
