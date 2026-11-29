import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_details_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_store/features/order/widgets/order_card_tokens.dart';
import 'package:sixam_mart_store/features/store/domain/models/item_model.dart' show FoodVariation, Variation, VariationValue;
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// The items of an order, inside its list card (design "Order card A – refined"):
///
///   [photo x1]  (veg) Chicken Dum Biryani                 Rs 180
///               1 x Rs 180
///   ...
///   [thumb][thumb]  +2 more items                              v
///                   Onion Raita, Coca-Cola 300 ml
///
/// The first [visibleItems] are always shown; the rest fold into the "+N more items" row, which opens them.
/// The items are loaded when the card first appears (once per order, see OrderController.loadOrderItems).
/// The widget carries its own space below (16), so a card with no items has no empty gap.
class OrderCardItemsWidget extends StatefulWidget {
  final OrderModel order;
  const OrderCardItemsWidget({super.key, required this.order});

  /// How many items a card shows before "+N more items" (the design shows three).
  static const int visibleItems = 3;

  /// Sum of the quantities ("7 items" counts pieces, not lines).
  static int totalQuantity(List<OrderDetailsModel> items) => items.fold(0, (sum, item) => sum + (item.quantity ?? 1));

  /// The size / variation and add-ons of one line on one small line ("Large, Extra cheese  ·  Raita ×2"); empty when there are none.
  static String extrasText(OrderDetailsModel item) => _ItemRow._extras(item);

  /// Price of one line: unit price x quantity, plus its add-ons.
  static double linePrice(OrderDetailsModel item) => (item.price ?? 0) * (item.quantity ?? 1) + (item.totalAddOnPrice ?? 0);

  @override
  State<OrderCardItemsWidget> createState() => _OrderCardItemsWidgetState();
}

class _OrderCardItemsWidgetState extends State<OrderCardItemsWidget> {
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    /// after the first frame, so the controller is not changed while the list is being built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if(mounted) {
        Get.find<OrderController>().loadOrderItems(widget.order);
      }
    });
  }

  @override
  void didUpdateWidget(OrderCardItemsWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if(oldWidget.order.id != widget.order.id) {
      _expanded = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if(mounted) {
          Get.find<OrderController>().loadOrderItems(widget.order);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    /// prescription orders have no item lines
    if(widget.order.prescriptionOrder == true) {
      return const SizedBox.shrink();
    }

    return GetBuilder<OrderController>(key: ValueKey(widget.order.id), id: 'order_items_${widget.order.id}', builder: (orderController) {
      final List<OrderDetailsModel>? items = orderController.cachedOrderItems(widget.order);

      /// still loading: grey placeholder rows. Could not be loaded: nothing (the total below still tells the item count).
      if(items == null) {
        return orderController.orderItemsFailed(widget.order) ? const SizedBox.shrink() : const _ItemsSkeleton();
      }
      if(items.isEmpty) {
        return const SizedBox.shrink();
      }

      final int hidden = items.length - OrderCardItemsWidget.visibleItems;
      final List<OrderDetailsModel> shown = _expanded || hidden <= 0 ? items : items.take(OrderCardItemsWidget.visibleItems).toList();
      final List<OrderDetailsModel> folded = hidden > 0 ? items.skip(OrderCardItemsWidget.visibleItems).toList() : const <OrderDetailsModel>[];
      final bool showVegMark = widget.order.moduleType == 'food';

      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for(int i = 0; i < shown.length; i++) ...[
            if(i > 0) const SizedBox(height: 16),
            _ItemRow(item: shown[i], showVegMark: showVegMark),
          ],

          if(hidden > 0) ...[
            const SizedBox(height: 16),
            _MoreItemsButton(folded: folded, expanded: _expanded, onTap: () => setState(() => _expanded = !_expanded)),
          ],
        ]),
      );
    });
  }
}

class _ItemRow extends StatelessWidget {
  final OrderDetailsModel item;
  final bool showVegMark;
  const _ItemRow({required this.item, required this.showVegMark});

  /// Variation and add-ons on one small line ("Large, Extra cheese - Raita x1"). The kitchen needs them,
  /// so they are shown (only when there are some) even though the design has no such line.
  static String _extras(OrderDetailsModel item) {
    final List<String> parts = _variationTexts(item);
    for(final AddOn addOn in item.addOns ?? const <AddOn>[]) {
      if((addOn.name ?? '').isNotEmpty) {
        parts.add('${addOn.name} ×${addOn.quantity ?? 1}');
      }
    }
    return parts.join('  ·  ');
  }

  static List<String> _variationTexts(OrderDetailsModel item) {
    final List<String> texts = [];
    for(final FoodVariation food in item.foodVariation ?? const <FoodVariation>[]) {
      final String levels = (food.variationValues ?? const <VariationValue>[]).map((VariationValue value) => value.level ?? '').where((String level) => level.isNotEmpty).join(', ');
      if(levels.isNotEmpty) {
        texts.add(levels);
      }
    }
    for(final Variation variation in item.variation ?? const <Variation>[]) {
      if((variation.type ?? '').isNotEmpty) {
        texts.add(variation.type!);
      }
    }
    return texts;
  }

  @override
  Widget build(BuildContext context) {
    final OrderCardColors c = OrderCardColors.of(context);
    final int quantity = item.quantity ?? 1;
    final String name = item.itemDetails?.name ?? item.bundleName ?? '';
    final String extras = _extras(item);
    final String? image = item.itemDetails?.imageFullUrl;
    final int? veg = item.itemDetails?.veg;

    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [

      /// Photo with the quantity badge hanging off its bottom-right corner
      Stack(clipBehavior: Clip.none, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CustomImageWidget(image: (image ?? '').isNotEmpty ? image! : Images.image, height: 48, width: 48, fit: BoxFit.cover),
        ),
        Positioned(
          right: -6, bottom: -6,
          child: Container(
            constraints: const BoxConstraints(minWidth: 22, minHeight: 20),
            padding: const EdgeInsets.symmetric(horizontal: 5),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.card, borderRadius: BorderRadius.circular(10), border: Border.all(color: c.badgeBorder),
              boxShadow: c.dark ? null : const [BoxShadow(color: Color(0x1F101814), blurRadius: 3, offset: Offset(0, 1))],
            ),
            child: Text('×$quantity', maxLines: 1, style: robotoBlack.copyWith(fontSize: 10, height: 1.2, color: c.text)),
          ),
        ),
      ]),
      const SizedBox(width: 14),

      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            if(showVegMark && veg != null) ...[
              _VegMark(veg: veg == 1, color: veg == 1 ? c.veg : c.nonVeg),
              const SizedBox(width: 7),
            ],
            Expanded(child: Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 14, height: 1.25, color: c.text))),
          ]),
          const SizedBox(height: 4),
          Text(
            '$quantity × ${PriceConverterHelper.convertPrice(item.price)}${item.isFree ? '  ·  ${'free'.tr}' : ''}',
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoRegular.copyWith(fontSize: 12, color: c.mutedSoft),
          ),
          if(extras.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(extras, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 12, height: 1.3, color: c.muted)),
          ],
        ]),
      ),
      const SizedBox(width: 10),

      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 110),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            PriceConverterHelper.convertPrice(OrderCardItemsWidget.linePrice(item)), maxLines: 1, textDirection: TextDirection.ltr,
            style: robotoBold.copyWith(fontSize: 14, color: c.text),
          ),
        ),
      ),
    ]);
  }
}

/// The small veg (green dot) / non-veg (red triangle) mark in a square, 12 x 12 like the design.
class _VegMark extends StatelessWidget {
  final bool veg;
  final Color color;
  const _VegMark({required this.veg, required this.color});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: veg ? 'Veg' : 'Non-veg',
      child: CustomPaint(size: const Size(12, 12), painter: _VegMarkPainter(veg: veg, color: color)),
    );
  }
}

class _VegMarkPainter extends CustomPainter {
  final bool veg;
  final Color color;
  _VegMarkPainter({required this.veg, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(0.6, 0.6, 10.8, 10.8), const Radius.circular(2)),
      Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = color,
    );
    final Paint fill = Paint()..color = color;
    if(veg) {
      canvas.drawCircle(const Offset(6, 6), 2.6, fill);
    } else {
      canvas.drawPath(Path()..moveTo(6, 3.2)..lineTo(9, 8.4)..lineTo(3, 8.4)..close(), fill);
    }
  }

  @override
  bool shouldRepaint(_VegMarkPainter old) => old.veg != veg || old.color != color;
}

/// "+2 more items" row: thumbnails of the folded items, their names, a chevron. Opens / closes the rest.
class _MoreItemsButton extends StatelessWidget {
  final List<OrderDetailsModel> folded;
  final bool expanded;
  final VoidCallback onTap;
  const _MoreItemsButton({required this.folded, required this.expanded, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final OrderCardColors c = OrderCardColors.of(context);
    final BorderRadius radius = BorderRadius.circular(12);
    final String names = folded.map((OrderDetailsModel item) => item.itemDetails?.name ?? item.bundleName ?? '').where((String name) => name.isNotEmpty).join(', ');

    /// Container draws the box, the transparent Material + InkWell sit inside it so the tap ripple shows (and scrolls with the card).
    return Container(
      decoration: BoxDecoration(color: c.moreBackground, borderRadius: radius, border: Border.all(color: c.border)),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(children: [
              if(!expanded) ...[
                _Thumbs(items: folded.take(2).toList(), color: c.card),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(
                    expanded ? 'show_less'.tr : 'more_items_count'.trParams({'count': '${folded.length}'}),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: robotoBold.copyWith(fontSize: 13, color: c.green),
                  ),
                  if(!expanded && names.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(names, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 12, color: c.mutedSoft)),
                  ],
                ]),
              ),
              const SizedBox(width: 8),
              Icon(expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded, size: 20, color: c.green),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Up to two overlapping 30 px photos (each framed by a 2 px ring in the card colour).
class _Thumbs extends StatelessWidget {
  final List<OrderDetailsModel> items;
  final Color color;
  const _Thumbs({required this.items, required this.color});

  @override
  Widget build(BuildContext context) {
    if(items.isEmpty) {
      return const SizedBox.shrink();
    }
    const double size = 34; // 30 photo + 2 ring each side
    const double step = 24; // the next one overlaps by 10

    return SizedBox(
      width: size + (items.length - 1) * step, height: size,
      child: Stack(children: [
        for(int i = 0; i < items.length; i++)
          Positioned(
            left: i * step,
            child: Container(
              decoration: BoxDecoration(color: color, border: Border.all(color: color, width: 2), borderRadius: BorderRadius.circular(10)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: CustomImageWidget(
                  image: (items[i].itemDetails?.imageFullUrl ?? '').isNotEmpty ? items[i].itemDetails!.imageFullUrl! : Images.image,
                  height: 30, width: 30, fit: BoxFit.cover,
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

/// Grey rows shown while the items load.
class _ItemsSkeleton extends StatelessWidget {
  const _ItemsSkeleton();

  @override
  Widget build(BuildContext context) {
    final Color grey = Theme.of(context).hintColor.withValues(alpha: 0.14);

    Widget row() => Row(children: [
      Container(height: 48, width: 48, decoration: BoxDecoration(color: grey, borderRadius: BorderRadius.circular(12))),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(height: 13, width: 140, decoration: BoxDecoration(color: grey, borderRadius: BorderRadius.circular(6))),
        const SizedBox(height: 8),
        Container(height: 11, width: 80, decoration: BoxDecoration(color: grey, borderRadius: BorderRadius.circular(6))),
      ])),
      Container(height: 13, width: 44, decoration: BoxDecoration(color: grey, borderRadius: BorderRadius.circular(6))),
    ]);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(children: [row(), const SizedBox(height: 16), row()]),
    );
  }
}
