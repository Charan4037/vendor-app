import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/reports/domain/models/expense_model.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/util/styles.dart';

class ExpenseCardWidget extends StatelessWidget {
  final Expense expense;
  const ExpenseCardWidget({super.key, required this.expense});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color typeColor = t.dark ? const Color(0xFF9DB1FF) : const Color(0xFF3556C9);

    return Container(
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.cardBorder),
        boxShadow: t.cardShadow,
      ),
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Text('${'order_id'.tr}: #${expense.orderId}', maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 15, color: t.text)),
        const SizedBox(height: 4),
        Text(
          DateConverterHelper.dateTimeStringToDateTime(expense.createdAt!),
          style: robotoRegular.copyWith(fontSize: 12.5, color: t.textMuted),
        ),

        Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, thickness: 1, color: t.divider)),

        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Expanded(child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 6, runSpacing: 4, children: [
            Text('${'expense_type'.tr} - ', style: robotoMedium.copyWith(fontSize: 13, color: t.textMuted)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: typeColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20),
                border: Border.all(color: typeColor.withValues(alpha: 0.35)),
              ),
              child: Text(expense.type!.tr, style: robotoBold.copyWith(fontSize: 11.5, color: typeColor)),
            ),
          ])),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('amount'.tr, style: robotoRegular.copyWith(fontSize: 12, color: t.textMuted)),
            Text(PriceConverterHelper.convertPrice(expense.amount), textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 16.5, color: t.text)),
          ]),
        ]),
      ]),
    );
  }
}
