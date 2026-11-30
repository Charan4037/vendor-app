import 'package:flutter/material.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// A soft tinted circle with an icon and one bold line under it: shown when a list has nothing to show.
class StoreEmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String text;
  final double topSpace;
  const StoreEmptyStateWidget({super.key, required this.icon, required this.text, this.topSpace = 0});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(32, topSpace, 32, 24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          height: 84, width: 84,
          decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
          child: Icon(icon, size: 38, color: t.brandDark),
        ),
        const SizedBox(height: 18),
        Text(text, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 17, color: t.text)),
      ]),
    );
  }
}
