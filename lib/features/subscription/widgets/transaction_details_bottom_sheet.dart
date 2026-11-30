import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/auth/widgets/flow_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/subscription/domain/models/subscription_transaction_model.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/util/app_constants.dart';
import 'package:sixam_mart_store/util/styles.dart';

class TransactionDetailsBottomSheet extends StatelessWidget {
  final Transactions transactions;
  const TransactionDetailsBottomSheet({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final String status = transactions.planType == 'renew' ? 'renewed'.tr : transactions.planType == 'new_plan' ? 'migrated'.tr : transactions.planType == 'free_trial' ? 'free_trial'.tr : 'purchased'.tr;

    return FlowSheet(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
        child: SafeArea(top: false, child: Column(mainAxisSize: MainAxisSize.min, children: [

          const FlowIconTile(icon: Icons.check_rounded, size: 64, round: true),
          const SizedBox(height: 14),

          Text('${'transaction_successful'.tr}!', textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 20, height: 1.25, color: t.text)),
          const SizedBox(height: 4),

          Text('${'for'.tr} ${transactions.package!.packageName} ${'package'.tr}', textAlign: TextAlign.center, style: robotoMedium.copyWith(fontSize: 14, color: t.textMuted)),
          const SizedBox(height: 12),

          FlowPill(label: '${'purchase_status'.tr} : $status'),

          if((transactions.store?.name ?? '').isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(transactions.store!.name!, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 16, color: t.text)),
          ],
          const SizedBox(height: 8),

          Text.rich(
            textAlign: TextAlign.center,
            TextSpan(children: [
              TextSpan(text: 'thank_you_for_transaction_with'.tr, style: robotoRegular.copyWith(color: t.textMuted, fontSize: 13.5, height: 1.45)),
              TextSpan(text: ' ${AppConstants.appName} ', style: robotoBold.copyWith(color: t.brandDark, fontSize: 13.5)),
              TextSpan(text: '${'in'.tr} ${transactions.package!.packageName} ${'package'.tr}', style: robotoRegular.copyWith(color: t.textMuted, fontSize: 13.5, height: 1.45)),
            ]),
          ),
          const SizedBox(height: 18),

          FlowCard(
            radius: 18,
            padding: const EdgeInsets.all(16),
            shadow: false,
            color: t.neutralTileBg,
            borderColor: t.neutralTileBorder,
            child: Column(children: [

              FlowInfoRow(label: 'transaction_id'.tr, value: transactions.id!),
              Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, color: t.divider)),

              FlowInfoRow(label: 'package_name'.tr, value: transactions.package?.packageName ?? ''),
              Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, color: t.divider)),

              FlowInfoRow(label: 'time'.tr, value: DateConverterHelper.utcToDate(transactions.createdAt!)),
              Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, color: t.divider)),

              FlowInfoRow(label: 'validity'.tr, value: '${transactions.validity} ${'days'.tr}'),
              Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, color: t.divider)),

              FlowInfoRow(label: 'amount'.tr, value: PriceConverterHelper.convertPrice(transactions.paidAmount), bold: true),

            ]),
          ),
          const SizedBox(height: 16),

        ])),
      ),
    );
  }
}
