import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/payment/controllers/payment_controller.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/text_field_widget.dart';

class WithdrawRequestBottomSheetWidget extends StatefulWidget {
  const WithdrawRequestBottomSheetWidget({super.key});

  @override
  State<WithdrawRequestBottomSheetWidget> createState() => _WithdrawRequestBottomSheetWidgetState();
}

class _WithdrawRequestBottomSheetWidgetState extends State<WithdrawRequestBottomSheetWidget> {
  final TextEditingController _amountController = TextEditingController();
  final FocusNode _amountFocus = FocusNode();

  @override
  void initState() {
    super.initState();

    Get.find<PaymentController>().setMethod(isUpdate: false);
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
      child: GetBuilder<PaymentController>(builder: (paymentController) {
        return SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [

            Container(
              height: 4, width: 40, margin: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(color: t.neutralTileBorder, borderRadius: BorderRadius.circular(4)),
            ),
            const SizedBox(height: 10),

            Text('withdraw'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 19, color: t.text)),
            const SizedBox(height: 16),

            Container(
              height: 52, width: 52, alignment: Alignment.center,
              decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: t.tileBorder, width: 1.5)),
              child: Image.asset(Images.bank, height: 28, width: 28, color: t.brandDark),
            ),
            const SizedBox(height: 14),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: t.neutralTileBorder)),
              child: DropdownButton(
                value: paymentController.methodIndex,
                items: paymentController.methodList,
                isExpanded: true,
                underline: const SizedBox(),
                dropdownColor: t.card,
                borderRadius: BorderRadius.circular(14),
                icon: Icon(Icons.keyboard_arrow_down_rounded, color: t.textMuted),
                style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.text),
                onChanged: (int? index){
                  paymentController.setMethodIndex(index);
                  paymentController.setMethod();
                },
              ),
            ),
            const SizedBox(height: 20),

            ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: paymentController.methodFields.length,
              shrinkWrap: true,
              itemBuilder: (context, index) {
                return Column(children: [

                  Row(children: [

                    Expanded(
                      child: TextFieldWidget(
                        titleText: paymentController.methodFields[index].inputName.toString().replaceAll('_', ' '),
                        hintText: paymentController.methodFields[index].placeholder??'',
                        controller: paymentController.textControllerList[index],
                        capitalization: TextCapitalization.words,
                        inputType: paymentController.methodFields[index].inputType == 'phone' ? TextInputType.phone : paymentController.methodFields[index].inputType == 'number'
                            ? TextInputType.number : paymentController.methodFields[index].inputType == 'email' ? TextInputType.emailAddress : TextInputType.name,
                        focusNode: paymentController.focusList[index],
                        nextFocus: index != paymentController.methodFields.length-1 ? paymentController.focusList[index + 1] : _amountFocus,
                        required: paymentController.methodFields[index].isRequired == 1,
                      ),
                    ),

                    paymentController.methodFields[index].inputType == 'date' ?
                    IconButton(
                      onPressed: () async {
                        DateTime? pickedDate = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2100),
                        );
                        if (pickedDate != null) {
                          String formattedDate = DateConverterHelper.dateTimeForCoupon(pickedDate);
                          setState(() {
                            paymentController.textControllerList[index].text = formattedDate;
                          });
                        }

                      },
                      icon: Icon(Icons.date_range_rounded, color: t.brandDark),
                    ) : const SizedBox(),

                  ]),
                  SizedBox(height: index != paymentController.methodFields.length-1 ? Dimensions.paddingSizeLarge : 0),

                ]);
              }),

            const SizedBox(height: Dimensions.paddingSizeSmall),

            TextFieldWidget(
              hintText: 'enter_amount'.tr,
              controller: _amountController,
              capitalization: TextCapitalization.words,
              inputType: TextInputType.number,
              focusNode: _amountFocus,
              inputAction: TextInputAction.done,
              required: true,
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge),


            GetBuilder<PaymentController>(builder: (paymentController) {
              return !paymentController.isLoading ? CustomButtonWidget(
                buttonText: 'withdraw'.tr,
                onPressed: () {
                  bool fieldEmpty = false;
                  for (var element in paymentController.methodFields) {
                    if(element.isRequired == 1){
                      if(paymentController.textControllerList[paymentController.methodFields.indexOf(element)].text.isEmpty){
                        fieldEmpty = true;
                      }
                    }
                  }

                  if(fieldEmpty){
                    showCustomSnackBar('required_fields_can_not_be_empty'.tr);
                  }else if(_amountController.text.trim().isEmpty){
                    showCustomSnackBar('enter_amount'.tr);
                  }else if(paymentController.widthDrawMethods!.isEmpty){
                    showCustomSnackBar('currently_no_withdraw_method_available'.tr);
                  }else {
                    Map<String?, String> data = {};
                    data['id'] = paymentController.widthDrawMethods![paymentController.methodIndex!].id.toString();
                    data['amount'] = _amountController.text.trim();
                    for (var result in paymentController.methodFields) {
                      data[result.inputName] = paymentController.textControllerList[paymentController.methodFields.indexOf(result)].text.trim();
                    }
                    paymentController.requestWithdraw(data);
                  }
                },
              ) : const SizedBox(height: 52, child: Center(child: CircularProgressIndicator()));
            }),

          ]),
        );
      }),
    );
  }
}
