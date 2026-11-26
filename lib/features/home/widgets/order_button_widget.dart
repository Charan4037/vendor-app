import 'package:sixam_mart_store/common/widgets/custom_ink_well_widget.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:flutter/material.dart';

/// Status pill used in the horizontal status list (Home: running orders, History: order history).
/// Selected: soft green pill with green text and a green underline. Others: neutral grey pill.
class OrderButtonWidget extends StatelessWidget {
  final String title;
  final int index;
  final OrderController orderController;
  final bool fromHistory;
  const OrderButtonWidget({super.key, required this.title, required this.index, required this.orderController, required this.fromHistory});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    int selectedIndex;
    int length = 0;
    if(fromHistory) {
      selectedIndex = orderController.historyIndex;
      length = 0;
    }else {
      selectedIndex = orderController.orderIndex;
      length = orderController.runningOrders![index].orderList.length;
    }
    bool isSelected = selectedIndex == index;
    final Color textColor = isSelected ? theme.primaryColor : theme.textTheme.bodyLarge!.color!.withValues(alpha: 0.75);
    final TextStyle style = (isSelected ? robotoBold : robotoMedium).copyWith(fontSize: 12.5, color: textColor);

    return Padding(
      padding: const EdgeInsets.only(right: Dimensions.paddingSizeSmall),
      child: IntrinsicWidth(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [

          CustomInkWellWidget(
            radius: Dimensions.radiusExtraLarge,
            onTap: () => fromHistory ? orderController.setHistoryIndex(index) : orderController.setOrderIndex(index),
            child: Container(
              height: 30,
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
              decoration: BoxDecoration(
                color: isSelected
                    ? theme.primaryColor.withValues(alpha: isDark ? 0.22 : 0.12)
                    : (isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFF1F4F2)),
                borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
                boxShadow: isSelected ? null : [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6, offset: const Offset(0, 2))],
              ),
              alignment: Alignment.center,
              child: Text(
                fromHistory ? title : '$title ($length)',
                maxLines: 1, overflow: TextOverflow.ellipsis, style: style,
              ),
            ),
          ),

          const SizedBox(height: 3),
          Container(
            height: 2.5,
            decoration: BoxDecoration(
              color: isSelected ? theme.primaryColor : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

        ]),
      ),
    );
  }
}
