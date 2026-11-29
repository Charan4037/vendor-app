import 'package:sixam_mart_store/common/widgets/custom_ink_well_widget.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/order/widgets/order_card_tokens.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Status chip used in the horizontal status list (Home: running orders, History: order history).
///
///   Running orders, selected:  ( Pending  (1) )   status gradient, white text, white count bubble, soft glow
///   Not selected:              ( Confirmed (0) )  light grey chip, grey count bubble
///   History: the same chip without a count; selected = soft green.
///
/// There is no underline under the selected chip. Needs about 44 px of height (40 chip + room for the glow).
/// When a chip becomes the selected one it slides to the middle of the list, so its neighbours on both sides stay visible.
class OrderButtonWidget extends StatefulWidget {
  final String title;
  final int index;
  final OrderController orderController;
  final bool fromHistory;
  const OrderButtonWidget({super.key, required this.title, required this.index, required this.orderController, required this.fromHistory});

  /// Height of the chip itself.
  static const double chipHeight = 40;

  @override
  State<OrderButtonWidget> createState() => _OrderButtonWidgetState();
}

class _OrderButtonWidgetState extends State<OrderButtonWidget> {
  bool _wasSelected = false;

  /// Slides the horizontal list so this chip sits in the middle (or as near as the list ends allow).
  /// Only the chip list is moved - not the page around it (Scrollable.ensureVisible would scroll both).
  void _slideToCentre() {
    if(!mounted) {
      return;
    }
    final RenderObject? box = context.findRenderObject();
    final ScrollableState? scrollable = Scrollable.maybeOf(context);
    if(box == null || !box.attached || scrollable == null) {
      return;
    }
    final ScrollPosition position = scrollable.position;
    final double target = RenderAbstractViewport.of(box).getOffsetToReveal(box, 0.5).offset
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    if((target - position.pixels).abs() > 1) {
      position.animateTo(target, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String title = widget.title;
    final int index = widget.index;
    final OrderController orderController = widget.orderController;
    final bool fromHistory = widget.fromHistory;
    const double chipHeight = OrderButtonWidget.chipHeight;
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    int selectedIndex;
    int length = 0;
    if(fromHistory) {
      selectedIndex = orderController.historyIndex;
    }else {
      selectedIndex = orderController.orderIndex;
      length = orderController.runningOrders![index].orderList.length;
    }
    final bool isSelected = selectedIndex == index;
    if(isSelected && !_wasSelected) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _slideToCentre());
    }
    _wasSelected = isSelected;

    /// running-order tabs wear their status colour when selected (pending amber, confirmed blue, cooking orange, ...)
    final OrderStatusStyle? status = fromHistory ? null : OrderStatusStyle.of(orderController.runningOrders![index].status, dark: isDark);
    final bool filled = isSelected && status != null;
    final Color textColor = filled ? Colors.white
        : isSelected ? theme.primaryColor
        : theme.textTheme.bodyLarge!.color!.withValues(alpha: 0.75);
    /// the count bubble: solid white with the status colour as the number on the selected chip, soft grey on the others
    final Color bubbleColor = filled ? Colors.white : theme.textTheme.bodyLarge!.color!.withValues(alpha: isDark ? 0.14 : 0.08);
    final Color bubbleTextColor = filled ? status.badgeText : textColor;

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Align(
        alignment: Alignment.topCenter,
        child: CustomInkWellWidget(
          radius: 22,
          onTap: () => fromHistory ? orderController.setHistoryIndex(index) : orderController.setOrderIndex(index),
          child: Container(
            height: chipHeight,
            padding: EdgeInsets.only(left: Dimensions.paddingSizeDefault + 2, right: fromHistory ? Dimensions.paddingSizeDefault + 2 : 8),
            decoration: BoxDecoration(
              gradient: filled ? status.gradient : null,
              color: filled ? null
                  : isSelected ? theme.primaryColor.withValues(alpha: isDark ? 0.22 : 0.12)
                  : (isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFF1F4F2)),
              borderRadius: BorderRadius.circular(22),
              border: isSelected ? null : Border.all(color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFE3E9E5)),
              boxShadow: filled ? [BoxShadow(color: status.to.withValues(alpha: isDark ? 0.35 : 0.38), blurRadius: 10, offset: const Offset(0, 4))] : null,
            ),
            alignment: Alignment.center,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(
                title, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: (isSelected ? robotoBold : robotoMedium).copyWith(fontSize: 14, color: textColor),
              ),

              /// the number of orders in this status, in a small round bubble
              if(!fromHistory) ...[
                const SizedBox(width: 8),
                /// fixed height: without it the bubble stretches to the whole chip and turns into a tall oval
                Container(
                  height: 24,
                  constraints: const BoxConstraints(minWidth: 24),
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: bubbleColor, borderRadius: BorderRadius.circular(12)),
                  child: Text('$length', style: robotoBold.copyWith(fontSize: 12.5, height: 1.1, color: bubbleTextColor)),
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}
