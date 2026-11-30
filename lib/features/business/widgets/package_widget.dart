import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// One feature line of a plan: a small tick in a round chip and the feature text. [isSelect] is true on the green (chosen) card,
/// where everything is drawn in white.
class PackageWidget extends StatelessWidget {
  final String title;
  final bool isSelect;
  const PackageWidget({super.key, required this.title, this.isSelect = false});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Container(
          height: 20, width: 20,
          margin: const EdgeInsets.only(top: 1),
          decoration: BoxDecoration(shape: BoxShape.circle, color: isSelect ? Colors.white.withValues(alpha: 0.22) : t.tileBg),
          child: Icon(Icons.check_rounded, size: 14, color: isSelect ? Colors.white : t.brandDark),
        ),
        const SizedBox(width: 10),

        Expanded(child: Text(
          title.tr, style: robotoMedium.copyWith(fontSize: 14, height: 1.3, color: isSelect ? Colors.white : t.textSecondary),
        )),

      ]),
    );
  }
}
