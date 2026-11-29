import 'package:sixam_mart_store/features/payment/domain/models/withdraw_model.dart';
import 'package:sixam_mart_store/features/payment/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// One withdraw request in a list: amount, the bank it went to, when it was asked for and where it stands.
class WithdrawWidget extends StatelessWidget {
  final WithdrawModel withdrawModel;
  final bool showDivider;
  const WithdrawWidget({super.key, required this.withdrawModel, required this.showDivider});

  @override
  Widget build(BuildContext context) {
    return WalletTxnRow(
      moneyOut: true, amount: withdrawModel.amount,
      subtitle: '${'transferred_to'.tr} ${withdrawModel.bankName}',
      date: DateConverterHelper.dateTimeStringToDateTime(withdrawModel.requestedAt!),
      status: withdrawModel.status,
      showDivider: showDivider,
    );
  }
}
