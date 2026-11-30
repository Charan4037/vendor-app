import 'package:flutter/material.dart';
import 'package:sixam_mart_store/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// One line of the billing card: a soft tile with the icon, the small label and the value under it.
class BillingInfoWidget extends StatelessWidget {
  final String imageIcon;
  final String title;
  final String value;
  const BillingInfoWidget({super.key, required this.imageIcon, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Row(children: [

      Container(
        height: 46, width: 46, alignment: Alignment.center,
        decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: t.tileBorder)),
        child: CustomAssetImageWidget(imageIcon, width: 24, height: 24),
      ),
      const SizedBox(width: 14),

      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 13.5, height: 1.25, color: t.textMuted)),
        const SizedBox(height: 3),

        Text(value, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 16, height: 1.25, color: t.text)),

      ])),

    ]);
  }
}
