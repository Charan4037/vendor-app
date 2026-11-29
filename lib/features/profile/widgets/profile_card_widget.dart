import 'package:flutter/material.dart';
import 'package:sixam_mart_store/common/widgets/stroke_icon_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// A small stat tile of the profile page ("449 Days / Since Joining"): a green icon chip, the number, and what it is.
class ProfileCardWidget extends StatelessWidget {
  final String title;
  final String data;
  /// The icon's shapes (see ProfileIcons).
  final String icon;
  const ProfileCardWidget({super.key, required this.data, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Expanded(child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow),
      child: Row(children: [
        Container(
          height: 42, width: 42,
          decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(13), border: Border.all(color: t.tileBorder)),
          child: Center(child: StrokeIconWidget(icon, size: 21, color: t.brandDark, strokeWidth: 2.1)),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FittedBox(
            fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
            child: Text(data, maxLines: 1, style: robotoBold.copyWith(fontSize: 19, height: 1.15, color: t.text)),
          ),
          const SizedBox(height: 2),
          Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, height: 1.2, color: t.textMuted)),
        ])),
      ]),
    ));
  }
}
