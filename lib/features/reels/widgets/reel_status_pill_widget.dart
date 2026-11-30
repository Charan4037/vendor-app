import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// The colours of a reel's status: live = green, upcoming = blue, expired = red, deactivated (or unknown) = grey.
class ReelStatusColors {
  final Color text;
  final Color background;
  const ReelStatusColors(this.text, this.background);

  factory ReelStatusColors.of(BuildContext context, String? status) {
    final ProfileTokens t = ProfileTokens.of(context);
    switch (status) {
      case 'live':
        return ReelStatusColors(t.brandDark, t.tileBg);
      case 'upcoming':
        final Color blue = t.dark ? const Color(0xFF7DB2FF) : const Color(0xFF1D5FBF);
        return ReelStatusColors(blue, blue.withValues(alpha: t.dark ? 0.16 : 0.1));
      case 'expired':
        return ReelStatusColors(t.danger, t.danger.withValues(alpha: t.dark ? 0.16 : 0.09));
      default:
        return ReelStatusColors(t.textMuted, t.neutralTileBg);
    }
  }
}

/// A small rounded pill with the reel's status ("Live", "Upcoming", ...), with a dot in front.
class ReelStatusPillWidget extends StatelessWidget {
  final String? status;
  const ReelStatusPillWidget({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final ReelStatusColors c = ReelStatusColors.of(context, status);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 9),
      decoration: BoxDecoration(color: c.background, borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(height: 6, width: 6, decoration: BoxDecoration(color: c.text, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Flexible(child: Text(
          (status ?? '').tr, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: robotoBold.copyWith(fontSize: 11, color: c.text),
        )),
      ]),
    );
  }
}
