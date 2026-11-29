import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// The two tabs of "My Orders" (Running orders / Order history) as a light switch that is part of the page. The raised
/// white chip slides to the chosen side, and the running tab carries the number of orders in progress.
class OrdersTabSwitch extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;
  const OrdersTabSwitch({super.key, required this.labels, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final int n = labels.length;

    return Container(
      height: 52, padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.neutralTileBorder)),
      child: Stack(children: [

        /// the chip under the chosen label
        AnimatedAlign(
          duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic,
          alignment: Alignment(n < 2 ? 0 : -1 + 2 * selected / (n - 1), 0),
          child: FractionallySizedBox(
            widthFactor: 1 / n, heightFactor: 1,
            child: Container(
              decoration: BoxDecoration(
                color: t.card, borderRadius: BorderRadius.circular(14),
                boxShadow: t.dark ? null : const [BoxShadow(color: Color(0x1A14201A), blurRadius: 6, offset: Offset(0, 2))],
              ),
            ),
          ),
        ),

        Row(children: [
          for(int i = 0; i < n; i++)
            Expanded(child: Semantics(
              button: true, selected: selected == i, label: labels[i],
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: _TabLabel(label: labels[i], isSelected: selected == i, showCount: i == 0),
              ),
            )),
        ]),

      ]),
    );
  }
}

class _TabLabel extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool showCount;
  const _TabLabel({required this.label, required this.isSelected, required this.showCount});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color color = isSelected ? t.brand : t.textMuted;

    return Center(child: Row(mainAxisSize: MainAxisSize.min, children: [
      Flexible(child: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 220),
        style: (isSelected ? robotoBold : robotoMedium).copyWith(fontSize: 14, color: color),
        child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      )),

      /// how many orders are in progress right now
      if(showCount) GetBuilder<OrderController>(builder: (orderController) {
        final int running = orderController.runningOrderList?.length ?? 0;
        if(running == 0) {
          return const SizedBox.shrink();
        }
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsetsDirectional.only(start: 8),
          height: 22, constraints: const BoxConstraints(minWidth: 22),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: isSelected ? t.brand : t.textMuted.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(11)),
          child: Text('$running', style: robotoBold.copyWith(fontSize: 12, height: 1.1, color: isSelected ? Colors.white : t.textMuted)),
        );
      }),
    ]));
  }
}

/// "Campaign orders only": a small pill you can switch on, with a tick when it is on.
class CampaignOnlyChip extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  const CampaignOnlyChip({super.key, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Semantics(
      button: true, selected: selected, label: 'campaign_orders_only'.tr,
      child: GestureDetector(
        onTap: onTap, behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220), curve: Curves.easeOut,
          height: 38, padding: const EdgeInsetsDirectional.only(start: 10, end: 14),
          decoration: BoxDecoration(
            color: selected ? t.tileBg : t.card, borderRadius: BorderRadius.circular(999),
            border: Border.all(color: selected ? t.brand : t.cardBorder, width: selected ? 1.5 : 1),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: 22, width: 22,
              decoration: BoxDecoration(color: selected ? t.brand : t.neutralTileBg, shape: BoxShape.circle),
              child: Icon(selected ? Icons.check_rounded : Icons.campaign_outlined, size: 15, color: selected ? Colors.white : t.neutralIcon),
            ),
            const SizedBox(width: 8),
            Text('campaign_orders_only'.tr, style: (selected ? robotoBold : robotoMedium).copyWith(fontSize: 13.5, color: selected ? t.brandDark : t.textSecondary)),
          ]),
        ),
      ),
    );
  }
}

/// Three order counts (today / this week / this month) in one soft card.
class OrderCountsCard extends StatelessWidget {
  final List<({String title, int? count})> items;
  const OrderCountsCard({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow),
      child: IntrinsicHeight(child: Row(children: [
        for(int i = 0; i < items.length; i++) ...[
          if(i > 0) VerticalDivider(width: 1, thickness: 1, indent: 4, endIndent: 4, color: t.divider),
          Expanded(child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('${items[i].count ?? 0}', style: robotoBold.copyWith(fontSize: 24, height: 1.1, color: t.brand)),
            const SizedBox(height: 4),
            Text(items[i].title, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, color: t.textMuted)),
          ])),
        ],
      ])),
    );
  }
}
