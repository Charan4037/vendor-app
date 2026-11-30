import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

class AdsCard extends StatelessWidget {
  final String img;
  final String title;
  final String subTitle;
  final TextStyle? subtitleTextStyle;
  final MainAxisAlignment mainAxisAlignment;
  const AdsCard({super.key, required this.img, required this.title, required this.subTitle, this.mainAxisAlignment = MainAxisAlignment.start,  this.subtitleTextStyle});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Row(
      children: [
        Container(
          height: 34, width: 34, alignment: Alignment.center,
          decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(11), border: Border.all(color: t.tileBorder)),
          child: CustomAssetImageWidget(img, height: 16, width: 16),
        ),
        const SizedBox(width: 12),

        Expanded(
          child: Row(
            mainAxisAlignment: mainAxisAlignment,
            children: [
              Flexible(
                flex: 2,
                child: Text(title.tr,
                  style: robotoRegular.copyWith(fontSize: 13.5, color: t.textMuted),
                  maxLines: 2, overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                flex: 3,
                child: Text(subTitle,
                  style: subtitleTextStyle ?? robotoBold.copyWith(fontSize: 13.5, color: t.text),
                  textAlign: TextAlign.end,
                  maxLines: 2, overflow: TextOverflow.ellipsis, textDirection: TextDirection.ltr,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
