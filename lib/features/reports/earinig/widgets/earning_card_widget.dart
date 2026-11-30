import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';


/// One total of the earning report (earnings / expenses / net profit): a white card with a soft coloured icon tile, the amount
/// in that colour, and - when there is a breakdown - small chips under it. [cardColor] is the soft tile colour, [iconColor] the strong one.
class EarningCardWidget extends StatelessWidget {
  final Color cardColor;
  final String icon;
  final Color iconColor;
  final String title;
  final double amount;
  final List<Map<String,dynamic>>? data;
  final String? profitText;
  const EarningCardWidget({super.key, required this.cardColor, required this.icon, required this.iconColor, required this.title, this.data, this.profitText, required this.amount});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    /// the strong colour is lifted a little on the dark theme so it stays readable
    final Color strong = t.dark ? Color.lerp(iconColor, Colors.white, 0.45)! : iconColor;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.cardBorder),
        boxShadow: t.cardShadow,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Row(children: [

          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: robotoMedium.copyWith(color: t.textMuted, fontSize: 13, height: 1.3)),
              const SizedBox(height: 4),

              FittedBox(
                fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
                child: Text(PriceConverterHelper.convertPrice(amount,), textDirection: TextDirection.ltr, style: robotoBold.copyWith(color: strong, fontSize: 24, height: 1.15)),
              ),

            ]),
          ),
          const SizedBox(width: 10),

          _IconWidget(icon: icon, color: strong, background: cardColor),

        ]),

        if(data != null) ...[
          const SizedBox(height: 14),
          SizedBox(
            height: 46,
            child: ListView.builder(
              itemCount: data!.length,
              shrinkWrap: true,
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  margin: EdgeInsets.only(right: index == (data?.length ?? 0) - 1 ? 0 : 10),
                  width: 240,
                  decoration: BoxDecoration(
                    color: t.neutralTileBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: t.neutralTileBorder),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [

                    Expanded(
                      child: Text(
                        '${data![index]['label']}'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: robotoMedium.copyWith(color: t.textMuted, fontSize: 12.5),
                      ),
                    ),
                    const SizedBox(width: Dimensions.paddingSizeSmall),

                    Text(PriceConverterHelper.convertPrice(data![index]['value']?.toDouble() ?? 0.0), textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 13.5, color: t.text)),

                  ]),
                );
              },
            ),
          ),
        ],

        if(profitText != null) ...[
          const SizedBox(height: 14),
          Container(
            height: 46,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: t.neutralTileBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: t.neutralTileBorder),
            ),
            child: Row(
              children: [
                CustomAssetImageWidget(Images.noteIconTwo, height: 14, width: 14, color: strong,),
                const SizedBox(width: Dimensions.paddingSizeSmall),

                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Text(
                      profitText!,
                      maxLines: 1,
                      style: robotoMedium.copyWith(color: t.textMuted, fontSize: 12.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

      ]),
    );
  }
}

class _IconWidget extends StatelessWidget {
  final String icon;
  final Color color;
  final Color background;
  const _IconWidget({required this.icon, required this.color, required this.background});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48, width: 48, alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1.5),
      ),
      child: CustomAssetImageWidget(
          icon,
          height: 22,
          width: 22,
          color: color,
      ),
    );
  }
}
