import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/features/coupon/widgets/offer_ui_widgets.dart';
import 'package:sixam_mart_store/features/happy_hour/domain/models/happy_hour_model.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Bottom sheet shown when the store taps the action button of a happy
/// hour the admin has invited them to.
class HappyHourRequestBottomSheetWidget extends StatelessWidget {
  final HappyHourModel happyHourModel;
  final Function()? onViewDetails;
  const HappyHourRequestBottomSheetWidget({super.key, required this.happyHourModel, this.onViewDetails});

  static Future<T?> show<T>({required HappyHourModel happyHourModel, Function()? onViewDetails}) {
    return showModalBottomSheet<T>(
      context: Get.context!,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => HappyHourRequestBottomSheetWidget(happyHourModel: happyHourModel, onViewDetails: onViewDetails),
    );
  }

  @override
  Widget build(BuildContext context) {
    return OfferSheetFrame(
      onClose: () => Get.back(),
      child: Column(mainAxisSize: MainAxisSize.min, children: [

        const OfferBubble(image: Images.warning),
        const SizedBox(height: 18),

        AppDialogTexts(
          title: 'happy_hour_campaign_request'.tr,
          description: 'happy_hour_campaign_request_description'.tr,
        ),
        const SizedBox(height: 24),

        CustomButtonWidget(
          buttonText: 'view_details'.tr,
          onPressed: () {
            Get.back();
            onViewDetails?.call();
          },
        ),

      ]),
    );
  }
}
