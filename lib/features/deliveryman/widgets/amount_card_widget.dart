import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:flutter/material.dart';

class AmountCardWidget extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final IconData? icon;
  const AmountCardWidget({super.key, required this.title, required this.value, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    /// The accent colour is a dark navy in one place, so it is lifted a little on the dark theme to stay visible.
    final Color accent = t.dark ? Color.lerp(color, Colors.white, 0.55)! : color;

    return Expanded(child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.card, borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Container(
          height: 36, width: 36,
          decoration: BoxDecoration(color: accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12), border: Border.all(color: accent.withValues(alpha: 0.35))),
          child: Icon(icon ?? Icons.insights_rounded, size: 19, color: accent),
        ),
        const SizedBox(height: 12),

        FittedBox(
          fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
          child: Text(value, textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 20, height: 1.15, color: t.text)),
        ),
        const SizedBox(height: 3),

        Text(
          title, maxLines: 2, overflow: TextOverflow.ellipsis,
          style: robotoMedium.copyWith(fontSize: 12.5, height: 1.25, color: t.textMuted),
        ),

      ]),
    ));
  }
}
