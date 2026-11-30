import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/features/auth/widgets/flow_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/app_constants.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

class StoreRegistrationSuccessBottomSheet extends StatelessWidget {
  const StoreRegistrationSuccessBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return FlowSheet(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: SafeArea(top: false, child: Column(mainAxisSize: MainAxisSize.min, children: [

          Container(
            height: 128, width: 128, alignment: Alignment.center,
            decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder)),
            child: const CustomAssetImageWidget(Images.storeRegistrationSuccess, height: 80, width: 100),
          ),
          const SizedBox(height: 20),

          Text(
            '${'welcome_to'.tr} ${AppConstants.appName}!', textAlign: TextAlign.center,
            style: robotoBold.copyWith(fontSize: 21, height: 1.25, color: t.text),
          ),
          const SizedBox(height: 10),

          Text(
            'thanks_for_joining_us_your_registration_is_under_review_hang_tight_we_ll_notify_you_once_approved'.tr,
            textAlign: TextAlign.center,
            style: robotoRegular.copyWith(fontSize: 14.5, height: 1.45, color: t.textMuted),
          ),
          const SizedBox(height: 24),

          CustomButtonWidget(
            buttonText: 'okay'.tr,
            onPressed: () => Get.back(),
          ),

        ])),
      ),
    );
  }
}
