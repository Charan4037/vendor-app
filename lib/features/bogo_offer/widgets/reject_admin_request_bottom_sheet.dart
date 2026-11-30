import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_text_field_widget.dart';
import 'package:sixam_mart_store/features/coupon/widgets/offer_ui_widgets.dart';

class RejectAdminRequestBottomSheet extends StatefulWidget {
  final ValueChanged<String> onSubmit;
  const RejectAdminRequestBottomSheet({super.key, required this.onSubmit});

  @override
  State<RejectAdminRequestBottomSheet> createState() => _RejectAdminRequestBottomSheetState();
}

class _RejectAdminRequestBottomSheetState extends State<RejectAdminRequestBottomSheet> {
  final TextEditingController _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OfferSheetFrame(
      title: 'rejection_reason'.tr,
      footer: CustomButtonWidget(
        buttonText: 'submit'.tr,
        onPressed: () {
          Get.back();
          widget.onSubmit(_reasonController.text.trim());
        },
      ),
      child: CustomTextFieldWidget(
        controller: _reasonController,
        hintText: 'write_the_reason_for_rejection'.tr,
        maxLines: 4,
        maxLength: 255,
        inputType: TextInputType.multiline,
        inputAction: TextInputAction.newline,
        capitalization: TextCapitalization.sentences,
      ),
    );
  }
}
