import 'package:flutter/material.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/store/domain/models/item_model.dart';
import 'package:sixam_mart_store/features/store/widgets/information_text_widget.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';

/// The simple variations of an item (type, price and, when the shop tracks stock, the stock), for the inside of a details card.
class VariationViewForGeneral extends StatelessWidget {
  final Item item;
  final bool? stock;
  const VariationViewForGeneral({super.key, required this.item, required this.stock});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return (item.variations != null && item.variations!.isNotEmpty) ? Column(children: [
      for(int index = 0; index < item.variations!.length; index++) ...[
        if(index != 0) Divider(height: 1, thickness: 1, indent: 16, endIndent: 16, color: t.divider),
        InformationTextWidget(
          title: item.variations![index].type!,
          value: '${PriceConverterHelper.convertPrice(item.variations![index].price)}${stock! ? ' (${item.variations![index].stock})' : ''}',
        ),
      ],
    ]) : const SizedBox();
  }
}
