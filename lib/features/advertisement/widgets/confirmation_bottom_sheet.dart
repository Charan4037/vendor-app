import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_text_field_widget.dart';
import 'package:sixam_mart_store/features/advertisement/controllers/advertisement_controller.dart';
import 'package:sixam_mart_store/features/coupon/widgets/offer_ui_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';

class ConfirmationBottomSheet extends StatefulWidget {
  final String image;
  final String title;
  final String description;
  final String status;
  final Color? yesTestColor;
  final bool isShowNotNowButton;
  final Function()? yesButtonPressed;
  final String? confirmButtonText;
  const ConfirmationBottomSheet({super.key, this.confirmButtonText, this.isShowNotNowButton = true, required this.image, required this.title, required this.description, required this.yesButtonPressed, required this.status, this.yesTestColor});

  @override
  State<ConfirmationBottomSheet> createState() => _ConfirmationBottomSheetState();
}

class _ConfirmationBottomSheetState extends State<ConfirmationBottomSheet> {

  @override
  void initState() {
    super.initState();

    Get.find<AdvertisementController>().noteController?.text = '';
  }

  @override
  void dispose() {
    super.dispose();

  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<AdvertisementController>(
      builder: (advertisementController) {
        return OfferSheetFrame(
          footer: Row(children: [
            widget.isShowNotNowButton ? Expanded(flex: 2, child: CustomButtonWidget(
              buttonText: "not_now".tr,
              onPressed: (){
                if(!advertisementController.isLoading){
                  Get.back();
                }
              },
              color: t.neutralTileBg,
              textColor: t.text,
              isBorder: true,
              borderColor: t.neutralTileBorder,
            )): const SizedBox(),


            SizedBox(width: widget.isShowNotNowButton ? 12 : 0),

            Expanded(flex: 2, child: advertisementController.isLoading ? const AppDialogBusy() : CustomButtonWidget(
              buttonText: widget.confirmButtonText?.tr ?? "yes".tr,
              onPressed: !advertisementController.isLoading? widget.yesButtonPressed : (){},
              color: widget.yesTestColor ?? Theme.of(context).colorScheme.error,
            )),

          ]),
          child: Column(mainAxisSize: MainAxisSize.min, children: [

            OfferBubble(imageWidget: Image.asset(widget.image, height: 44, width: 44, fit: BoxFit.contain), positive: widget.yesTestColor != null),
            const SizedBox(height: 18),

            AppDialogTexts(title: widget.title.tr, description: widget.description.tr),

            widget.status == 'cancel_ads' || widget.status == 'pause_ads' ? Padding(
              padding: const EdgeInsets.only(top: 18),
              child: Form(
                key: advertisementController.noteFormKey,
                child: CustomTextFieldWidget(
                  inputType: TextInputType.text,
                  controller: advertisementController.noteController,
                  hintText: widget.status == 'cancel_ads' ? "cancelation_note".tr.replaceAll(":", "") : 'pause_note'.tr,
                  capitalization: TextCapitalization.words,
                  showLabelText: false,
                  maxLines: 3,
                  validator: (value){
                    return (value == null || value.isEmpty) ? widget.status == 'cancel_ads' ? 'enter_cancellation_note'.tr : 'enter_paused_note'.tr : null ;
                  },
                ),
              ),
            ) : const SizedBox(),

          ]),
        );
      }
    );
  }
}
