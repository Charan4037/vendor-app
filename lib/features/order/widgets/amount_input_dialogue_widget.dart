import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_store/common/widgets/custom_text_field_widget.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// "Update order amount / discount amount": the standard dialog - bold title, one rounded amount field and a
/// green Submit button (a spinner replaces it while saving).
class AmountInputDialogueWidget extends StatefulWidget {
  final int orderId;
  final bool isItemPrice;
  final double? amount;
  final double? additionalCharge;
  const AmountInputDialogueWidget({super.key, required this.orderId, required this.isItemPrice, required this.amount, this.additionalCharge});

  @override
  State<AmountInputDialogueWidget> createState() => _AmountInputDialogueWidgetState();
}

class _AmountInputDialogueWidgetState extends State<AmountInputDialogueWidget> {
  final TextEditingController _amountController = TextEditingController();
  final FocusNode _amountNode = FocusNode();

  @override
  void initState() {
    super.initState();

    _amountController.text = widget.amount.toString();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _amountNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppDialogColors c = AppDialogColors.of(context);
    final String label = widget.isItemPrice ? 'order_amount'.tr : 'discount_amount'.tr;

    return AppDialogShell(
      maxWidth: 440,
      child: Column(mainAxisSize: MainAxisSize.min, children: [

        Text(
          widget.isItemPrice ? 'update_order_amount'.tr : 'update_discount_amount'.tr, textAlign: TextAlign.center,
          style: robotoBold.copyWith(fontSize: 19, height: 1.25, color: c.text),
        ),
        const SizedBox(height: 20),

        CustomTextFieldWidget(
          hintText: label,
          labelText: label,
          controller: _amountController,
          focusNode: _amountNode,
          inputAction: TextInputAction.done,
          isAmount: true,
        ),
        const SizedBox(height: 22),

        GetBuilder<OrderController>(
          builder: (orderController) {
            return !orderController.isLoading ? SizedBox(
              width: double.infinity,
              child: AppDialogButton(
                label: 'submit'.tr,
                onTap: () {
                  double amount = _amountController.text.trim().isNotEmpty ? double.parse(_amountController.text.trim()) : 0;
                  double finalAmount = amount;
                  orderController.updateOrderAmount(widget.orderId, widget.isItemPrice ? finalAmount.toString() : _amountController.text.trim(), widget.isItemPrice);
                },
              ),
            ) : const AppDialogBusy();
          }
        ),

      ]),
    );
  }
}
