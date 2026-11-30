import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/store/domain/models/item_model.dart';
import 'package:sixam_mart_store/features/store/widgets/information_text_widget.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// The food variations of an item (for example "Size", "Crust"), each with its options and prices, for the inside of a details card.
class VariationViewForFood extends StatelessWidget {
  final Item item;
  const VariationViewForFood({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return (item.foodVariations != null && item.foodVariations!.isNotEmpty) ? Column(children: [
      for(int index = 0; index < item.foodVariations!.length; index++) ...[
        if(index != 0) Divider(height: 1, thickness: 1, indent: 16, endIndent: 16, color: t.divider),

        Container(
          width: double.infinity,
          color: t.neutralTileBg.withValues(alpha: t.dark ? 0.6 : 0.7),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text(item.foodVariations![index].name ?? '', style: robotoBold.copyWith(fontSize: 14.5, color: t.text)),
            Text(
              '${item.foodVariations![index].type == 'multi' ? 'multiple_select'.tr : 'single_select'.tr}'
                  ' (${item.foodVariations![index].required == 'on' ? 'required'.tr : 'optional'.tr})',
              style: robotoRegular.copyWith(fontSize: 12.5, color: t.textMuted),
            ),
          ]),
        ),

        for(int i = 0; i < (item.foodVariations![index].variationValues?.length ?? 0); i++) ...[
          Divider(height: 1, thickness: 1, indent: 16, endIndent: 16, color: t.divider),
          InformationTextWidget(
            title: '${item.foodVariations![index].variationValues![i].level}',
            value: PriceConverterHelper.convertPrice(double.parse(item.foodVariations![index].variationValues![i].optionPrice!)),
          ),
        ],
      ],
    ]) : const SizedBox();
  }
}
