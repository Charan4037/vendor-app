import 'package:sixam_mart_store/features/store/domain/models/item_model.dart';
import 'package:sixam_mart_store/features/store/widgets/detail_section_widgets.dart';
import 'package:sixam_mart_store/features/store/widgets/information_text_widget.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// The simple variations of an item as one card: type on the left, price (and stock) on the right.
class VariationView extends StatelessWidget {
  final Item item;
  final bool? stock;
  const VariationView({super.key, required this.item, required this.stock});

  @override
  Widget build(BuildContext context) {
    return (item.variations != null && item.variations!.isNotEmpty) ? DetailSectionCard(
      title: 'variations'.tr,
      children: [
        for(int index = 0; index < item.variations!.length; index++)
          InformationTextWidget(
            title: item.variations![index].type!,
            value: '${PriceConverterHelper.convertPrice(item.variations![index].price)}${stock! ? ' (${item.variations![index].stock})' : ''}',
          ),
      ],
    ) : const SizedBox();
  }
}
