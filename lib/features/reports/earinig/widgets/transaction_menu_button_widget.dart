import 'package:flutter/material.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// One choice of the Earnings / Expenses / Subscription switch: a soft pill with the name and how many transactions it holds.
class TransactionsMenuButton extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const TransactionsMenuButton({
    super.key,
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color bgColor = isSelected ? t.tileBg : t.card;
    final Color borderColor = isSelected ? t.brand : t.neutralTileBorder;
    final Color labelColor = isSelected ? t.brandDark : t.textMuted;
    final Color badgeBg = isSelected ? t.brand : t.neutralTileBg;
    final Color badgeText = isSelected ? Colors.white : t.textMuted;

    return Semantics(
      button: true, selected: isSelected, label: label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor, width: isSelected ? 1.5 : 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: (isSelected ? robotoBold : robotoMedium).copyWith(fontSize: 14, color: labelColor),
              ),
              const SizedBox(width: 8),
              // Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$count',
                  style: robotoBold.copyWith(fontSize: 12, color: badgeText),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
