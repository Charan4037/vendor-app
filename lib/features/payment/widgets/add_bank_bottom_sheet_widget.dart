import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/payment/controllers/payment_controller.dart';
import 'package:sixam_mart_store/features/payment/domain/models/bank_info_body_model.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddBankBottomSheetWidget extends StatefulWidget {
  final String? bankName;
  final String? branchName;
  final String? holderName;
  final String? accountNo;
  const AddBankBottomSheetWidget({super.key, this.bankName, this.branchName, this.holderName, this.accountNo});

  @override
  State<AddBankBottomSheetWidget> createState() => _AddBankBottomSheetWidgetState();
}

class _AddBankBottomSheetWidgetState extends State<AddBankBottomSheetWidget> {

  final TextEditingController _bankNameController = TextEditingController();
  final TextEditingController _branchNameController = TextEditingController();
  final TextEditingController _holderNameController = TextEditingController();
  final TextEditingController _accountNoController = TextEditingController();
  final FocusNode _bankNameFocus = FocusNode();
  final FocusNode _branchNameFocus = FocusNode();
  final FocusNode _holderNameFocus = FocusNode();
  final FocusNode _accountNoFocus = FocusNode();

  @override
  void initState() {
    super.initState();

    _bankNameController.text = widget.bankName ?? '';
    _branchNameController.text = widget.branchName ?? '';
    _holderNameController.text = widget.holderName ?? '';
    _accountNoController.text = widget.accountNo ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      padding: EdgeInsets.fromLTRB(20, 10, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [

        InkWell(
          onTap: () => Get.back(),
          child: Container(
            height: 4, width: 40, margin: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(color: t.neutralTileBorder, borderRadius: BorderRadius.circular(4)),
          ),
        ),
        const SizedBox(height: 10),

        Text(
          widget.bankName != null ? 'bank_info'.tr : 'add_bank'.tr, textAlign: TextAlign.center,
          style: robotoBold.copyWith(fontSize: 19, color: t.text),
        ),
        const SizedBox(height: 18),

        _BankField(
          hintText: 'bank_name'.tr,
          controller: _bankNameController,
          focusNode: _bankNameFocus,
          nextFocus: _branchNameFocus,
          capitalization: TextCapitalization.words,
        ),

        _BankField(
          hintText: 'branch_name'.tr,
          controller: _branchNameController,
          focusNode: _branchNameFocus,
          nextFocus: _holderNameFocus,
          capitalization: TextCapitalization.words,
        ),

        _BankField(
          hintText: 'holder_name'.tr,
          controller: _holderNameController,
          focusNode: _holderNameFocus,
          nextFocus: _accountNoFocus,
          capitalization: TextCapitalization.words,
        ),

        _BankField(
          hintText: 'account_no'.tr,
          controller: _accountNoController,
          focusNode: _accountNoFocus,
          inputAction: TextInputAction.done,
        ),

        const SizedBox(height: 6),

        GetBuilder<PaymentController>(builder: (paymentController) {
          return !paymentController.isLoading ? CustomButtonWidget(
            buttonText: widget.bankName != null ? 'update'.tr : 'add_bank'.tr,
            onPressed: () {
              String bankName = _bankNameController.text.trim();
              String branchName = _branchNameController.text.trim();
              String holderName = _holderNameController.text.trim();
              String accountNo = _accountNoController.text.trim();
              if(widget.bankName != null && bankName == widget.bankName && branchName == widget.branchName && holderName == widget.holderName
                  && accountNo == widget.accountNo) {
                showCustomSnackBar('change_something_to_update'.tr);
              }else if(bankName.isEmpty) {
                showCustomSnackBar('enter_bank_name'.tr);
              }else if(branchName.isEmpty) {
                showCustomSnackBar('enter_branch_name'.tr);
              }else if(holderName.isEmpty) {
                showCustomSnackBar('enter_holder_name'.tr);
              }else if(accountNo.isEmpty) {
                showCustomSnackBar('enter_account_no'.tr);
              }else {
                Get.find<PaymentController>().updateBankInfo(BankInfoBodyModel(
                  bankName: bankName, branch: branchName, holderName: holderName, accountNo: accountNo,
                ));
              }
            },
          ) : const SizedBox(height: 52, child: Center(child: CircularProgressIndicator()));
        }),

      ])),
    );
  }
}

/// A labelled field of the bank form: small muted label, rounded white box with a thin border and a green focus ring.
class _BankField extends StatelessWidget {
  final String hintText;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final FocusNode? nextFocus;
  final TextInputAction inputAction;
  final TextCapitalization capitalization;
  const _BankField({required this.hintText, this.controller, this.focusNode, this.nextFocus, this.inputAction = TextInputAction.next,
    this.capitalization = TextCapitalization.none});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: color, width: width));

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

      Text(hintText, style: robotoMedium.copyWith(fontSize: 13, color: t.textMuted)),
      const SizedBox(height: 6),

      TextField(
        controller: controller,
        focusNode: focusNode,
        style: robotoRegular.copyWith(color: t.text),
        textInputAction: inputAction,
        cursorColor: t.brand,
        textCapitalization: capitalization,
        autofocus: false,
        decoration: InputDecoration(
          hintText: hintText,
          isDense: true,
          filled: true,
          fillColor: t.card,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          border: border(t.neutralTileBorder),
          enabledBorder: border(t.neutralTileBorder),
          focusedBorder: border(t.brand, 1.4),
          hintStyle: robotoRegular.copyWith(color: t.textMuted),
        ),
      ),
      const SizedBox(height: 14),

    ]);
  }
}
