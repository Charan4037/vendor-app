import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/payment/controllers/payment_controller.dart';
import 'package:sixam_mart_store/features/payment/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';

class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({super.key});

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {

  @override
  void initState() {
    Get.find<PaymentController>().getWalletPaymentList();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfileTokens.of(context).page,
      appBar: CustomAppBarWidget(title: 'payment_history'.tr),

      body: GetBuilder<PaymentController>(builder: (paymentController) {
        return paymentController.transactions != null ? paymentController.transactions!.isNotEmpty ? SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: WalletListCard(children: [
            for(int index = 0; index < paymentController.transactions!.length; index++)
              WalletTxnRow(
                moneyOut: false, amount: paymentController.transactions![index].amount,
                subtitle: '${'paid_via'.tr} ${paymentController.transactions![index].method?.replaceAll('_', ' ').capitalize ?? ''}',
                date: paymentController.transactions![index].paymentTime.toString(),
                showDivider: index != paymentController.transactions!.length - 1,
              ),
          ]),
        ) : Center(child: WalletEmpty(text: 'no_transaction_found'.tr)) : const Center(child: CircularProgressIndicator());
      }),
    );
  }
}
