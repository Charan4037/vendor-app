import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/store/domain/models/item_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_details_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/features/order/widgets/order_card_tokens.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderItemWidget extends StatelessWidget {
  final OrderModel? order;
  final OrderDetailsModel orderDetails;
  const OrderItemWidget({super.key, required this.order, required this.orderDetails});
  
  @override
  Widget build(BuildContext context) {
    String addOnText = '';
    for (var addOn in orderDetails.addOns!) {
      addOnText = '$addOnText${(addOnText.isEmpty) ? '' : ',  '}${addOn.name} (${addOn.quantity})';
    }

    String variationText = '';
    if(orderDetails.variation!.isNotEmpty) {
      if(orderDetails.variation!.isNotEmpty) {
        List<String> variationTypes = orderDetails.variation![0].type!.split('-');
        if(variationTypes.length == orderDetails.itemDetails!.choiceOptions!.length) {
          int index = 0;
          for (var choice in orderDetails.itemDetails!.choiceOptions!) {
            variationText = '$variationText${(index == 0) ? '' : ',  '}${choice.title} - ${variationTypes[index]}';
            index = index + 1;
          }
        }else {
          variationText = orderDetails.itemDetails!.variations![0].type!;
        }
      }
    }else if(orderDetails.foodVariation!.isNotEmpty) {
      for(FoodVariation variation in orderDetails.foodVariation!) {
        variationText += '${variationText.isNotEmpty ? ', ' : ''}${variation.name} (';
        for(VariationValue value in variation.variationValues!) {
          variationText += '${variationText.endsWith('(') ? '' : ', '}${value.level}';
        }
        variationText += ')';
      }
    }
    
    final OrderCardColors c = OrderCardColors.of(context);
    final module = Get.find<SplashController>().configModel!.moduleConfig!.module!;
    /// the veg / non-veg mark (as on the shop's item list) goes in front of the name; a unit ("kg", "pcs") stays a small label
    final int? veg = orderDetails.itemDetails!.veg;
    final bool showVegMark = module.vegNonVeg! && Get.find<SplashController>().configModel!.toggleVegNonVeg! && (veg == 1 || veg == 0);
    final bool showUnit = module.unit! && orderDetails.itemDetails!.unitType != null && orderDetails.itemDetails!.unitType!.isNotEmpty;
    final double lineTotal = (orderDetails.price ?? 0) * (orderDetails.quantity ?? 0);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Stack(clipBehavior: Clip.none, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CustomImageWidget(
              height: 62, width: 62, fit: BoxFit.cover,
              image: orderDetails.itemDetails!.imageFullUrl != null ? '${orderDetails.itemDetails!.imageFullUrl}' : Images.image,
            ),
          ),
          /// quantity badge on the photo
          Positioned(
            right: -6, top: -6,
            child: Container(
              constraints: const BoxConstraints(minWidth: 22),
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(color: c.green, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white, width: 1.5)),
              child: Text('×${orderDetails.quantity}', textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 11, color: Colors.white)),
            ),
          ),
        ]),
        const SizedBox(width: 12),

        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if(showVegMark) ...[
                Padding(padding: const EdgeInsets.only(top: 2), child: Image.asset(veg == 1 ? Images.vegIcon : Images.nonVegIcon, width: 15)),
                const SizedBox(width: 7),
              ],
              Expanded(child: Text(orderDetails.itemDetails!.name!, style: robotoBold.copyWith(fontSize: 15, height: 1.25, color: c.text), maxLines: 2, overflow: TextOverflow.ellipsis)),
            ]),
            const SizedBox(height: 4),
            Row(children: [
              Flexible(child: Text(
                '${orderDetails.quantity} × ${PriceConverterHelper.convertPrice(orderDetails.price)}',
                maxLines: 1, overflow: TextOverflow.ellipsis, textDirection: TextDirection.ltr,
                style: robotoMedium.copyWith(fontSize: 12.5, color: c.mutedSoft),
              )),
              if(showUnit) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 8),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: c.green.withValues(alpha: c.dark ? 0.2 : 0.1)),
                  child: Text(orderDetails.itemDetails!.unitType!, style: robotoMedium.copyWith(fontSize: 11, color: c.green)),
                ),
              ],
            ]),
          ]),
        ),
        const SizedBox(width: 10),

        Text(PriceConverterHelper.convertPrice(lineTotal), textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 15, color: c.text)),
      ]),

      if(variationText.isNotEmpty || addOnText.isNotEmpty) ...[
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(10), border: Border.all(color: c.headerLine)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if(variationText.isNotEmpty) _detailLine(c, '${'variations'.tr}:', variationText),
            if(variationText.isNotEmpty && addOnText.isNotEmpty) const SizedBox(height: 4),
            if(addOnText.isNotEmpty) _detailLine(c, '${'addons'.tr}:', addOnText),
          ]),
        ),
      ],
    ]);
  }

  Widget _detailLine(OrderCardColors c, String label, String value) {
    return Text.rich(TextSpan(children: [
      TextSpan(text: '$label ', style: robotoMedium.copyWith(fontSize: 12.5, color: c.muted)),
      TextSpan(text: value, style: robotoRegular.copyWith(fontSize: 12.5, color: c.text)),
    ]));
  }
}
