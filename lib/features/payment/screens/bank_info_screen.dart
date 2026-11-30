import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/features/payment/widgets/add_bank_bottom_sheet_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BankInfoScreen extends StatelessWidget {
  const BankInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {

    if(Get.find<ProfileController>().profileModel == null) {
      Get.find<ProfileController>().getProfile();
    }

    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,

      appBar: CustomAppBarWidget(title: 'bank_info'.tr),

      body: GetBuilder<ProfileController>(builder: (profileController) {
        return Center(child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: profileController.profileModel != null ? profileController.profileModel!.bankName != null ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: t.card, borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
                ),
                child: Column(children: [
                  _BankInfoRow(icon: Images.bank, title: 'bank_name'.tr, data: profileController.profileModel!.bankName),
                  Divider(height: 1, color: t.divider),
                  _BankInfoRow(icon: Images.branch, title: 'branch_name'.tr, data: profileController.profileModel!.branch),
                  Divider(height: 1, color: t.divider),
                  _BankInfoRow(icon: Images.user, title: 'holder_name'.tr, data: profileController.profileModel!.holderName),
                  Divider(height: 1, color: t.divider),
                  _BankInfoRow(icon: Images.creditCard, title: 'account_no'.tr, data: profileController.profileModel!.accountNo),
                ]),
              ),
              const SizedBox(height: Dimensions.paddingSizeExtraLarge),

              CustomButtonWidget(
                buttonText: 'edit'.tr,
                onPressed: () => Get.bottomSheet(AddBankBottomSheetWidget(
                  bankName: profileController.profileModel!.bankName, branchName: profileController.profileModel!.branch,
                  holderName: profileController.profileModel!.holderName, accountNo: profileController.profileModel!.accountNo,
                ), isScrollControlled: true, backgroundColor: Colors.transparent),
              ),

            ],
          ) : Column(mainAxisAlignment: MainAxisAlignment.center, children: [

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
              child: Image.asset(Images.bankInfo, width: (context.width - 100).clamp(120.0, 240.0)),
            ),
            const SizedBox(height: 24),

            Text(
              'currently_no_bank_account_added'.tr, textAlign: TextAlign.center,
              style: robotoBold.copyWith(fontSize: 16, height: 1.35, color: t.text),
            ),
            const SizedBox(height: 28),

            CustomButtonWidget(
              buttonText: 'add_bank'.tr,
              onPressed: () => Get.bottomSheet(const AddBankBottomSheetWidget(), isScrollControlled: true, backgroundColor: Colors.transparent),
            ),

          ]) : const Center(child: CircularProgressIndicator()),
        ));
      }),
    );
  }
}

/// One line of the bank card: a soft green icon tile, what it is, and the value.
class _BankInfoRow extends StatelessWidget {
  final String icon;
  final String title;
  final String? data;
  const _BankInfoRow({required this.icon, required this.title, required this.data});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(children: [

        Container(
          height: 40, width: 40, alignment: Alignment.center,
          decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(13), border: Border.all(color: t.tileBorder)),
          child: Image.asset(icon, height: 20, width: 20, color: t.brandDark),
        ),
        const SizedBox(width: 12),

        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 12.5, color: t.textMuted)),
          const SizedBox(height: 2),
          Text(data ?? '', style: robotoBold.copyWith(fontSize: 15, color: t.text)),
        ])),

      ]),
    );
  }
}
