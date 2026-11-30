import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/reports/controllers/report_controller.dart';
import 'package:sixam_mart_store/features/reports/domain/models/earning_report_model.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/util/styles.dart';


class EarningSourcesBottomSheet extends StatelessWidget {
  final int index;
  EarningSourcesBottomSheet({super.key, required this.index});
  final ReportController reportController = Get.find<ReportController>();

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final bool isEarning = reportController.type == 'earning';
    final bool isExpense = reportController.type == 'expense';
    final TransactionModel transactionModel =  reportController.getEarningReportModel!.transactions!.data[index];
    final Map<dynamic, dynamic>? breakdown = transactionModel.breakdown is Map ? transactionModel.breakdown as Map : null;
    final Color signColor = isEarning ? (t.dark ? const Color(0xFF5FD08D) : const Color(0xFF1F7A45)) : t.danger;

    Widget line(String label, String amount) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: t.neutralTileBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: t.neutralTileBorder),
      ),
      child: Row(children: [
        Expanded(child: Text(label, style: robotoMedium.copyWith(fontSize: 14, color: t.textSecondary))),
        const SizedBox(width: 10),
        Text(amount, textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 14, color: signColor)),
      ]),
    );

    return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: SingleChildScrollView(child: SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [

          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Container(
              height: 4, width: 40,
              decoration: BoxDecoration(color: t.neutralTileBorder, borderRadius: BorderRadius.circular(4)),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [

              Row(children: [
                const SizedBox(width: 36),
                Expanded(child: Text(
                  isEarning ? "earning_source".tr : isExpense ? "expense_source".tr : "subscription".tr,
                  textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: robotoBold.copyWith(fontSize: 19, color: t.text),
                )),
                InkWell(
                  onTap: () => Get.back(),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 36, width: 36,
                    decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.neutralTileBorder)),
                    child: Icon(Icons.close_rounded, color: t.textMuted, size: 19),
                  ),
                ),
              ]),
              const SizedBox(height: 4),
              Text(transactionModel.transactionId ?? "", textAlign: TextAlign.center, style: robotoRegular.copyWith(color: t.textMuted, fontSize: 12.5)),
              const SizedBox(height: 18),

              if (breakdown != null && breakdown.isNotEmpty) ...List.generate(breakdown.length, (index){
                return Column(
                  children: [
                    line(
                      '${breakdown.keys.toList()[index]}'.tr,
                      '${isEarning ? '+' : '-'} ${PriceConverterHelper.convertPrice(double.tryParse(breakdown.values.toList()[index].toString()) ?? 0.0,)}',
                    ),

                    if (index != (breakdown.length - 1)) const SizedBox(height: 8),
                  ],
                );
              }),

              if(!isEarning && (breakdown == null || breakdown.isEmpty)) line(
                isExpense ? (transactionModel.badge ?? '') : transactionModel.transactionType ??  'subscription_fee'.tr,
                '${'-'} ${PriceConverterHelper.convertPrice((transactionModel.amount ??  0.0),)}',
              ),

            ]),
          )]
        ))),
    );
  }
}

