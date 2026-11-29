import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/order_shimmer_widget.dart';
import '../../../common/widgets/order_widget.dart';
import '../../home/widgets/order_button_widget.dart';
import '../../profile/controllers/profile_controller.dart';
import '../controllers/order_controller.dart';
import 'orders_page_widgets.dart';

/// The "Running Orders" part of My Orders, as a group of slivers: the campaign filter, the status chips (Pending,
/// Confirmed, Cooking ...) and the orders. Nothing here sticks to the top - it all scrolls with the page.
class RunningOrderBodyWidget extends StatelessWidget {
  const RunningOrderBodyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverMainAxisGroup(slivers: [

        const SliverToBoxAdapter(child: _CampaignFilterSection()),

        /// the status chips (they scroll away with everything else)
        GetBuilder<OrderController>(
          id: 'running_header',
          builder: (orderController) {
            if (orderController.runningOrders == null) {
              return const SliverToBoxAdapter(child: SizedBox.shrink());
            }

            return SliverToBoxAdapter(
              child: SizedBox(
                height: 54,
                child: ListView.builder(
                  key: const PageStorageKey('running_order_tabs'),
                  padding: const EdgeInsets.only(top: 4, bottom: 10),
                  clipBehavior: Clip.none,   // the glow of the chosen chip may spill past the list edge
                  scrollDirection: Axis.horizontal,
                  itemCount: orderController.visibleRunningTabs.length,
                  itemBuilder: (context, position) => OrderButtonWidget(
                    title: orderController.runningOrders![orderController.visibleRunningTabs[position]].status.tr,
                    index: orderController.visibleRunningTabs[position],
                    orderController: orderController,
                    fromHistory: false,
                  ),
                ),
              ),
            );
          },
        ),

        /// the orders
        GetBuilder<OrderController>(
          id: 'running_list',
          builder: (orderController) {
            if (orderController.runningOrders == null) {
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => const OrderShimmerWidget(isEnabled: true),
                  childCount: 10,
                ),
              );
            }

            final orderList = orderController.currentOrderList;

            if (orderList.isEmpty) {
              return SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 50, bottom: 100),
                  child: Center(child: Text('no_order_found'.tr)),
                ),
              );
            }

            return SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  return OrderWidget(
                    key: ValueKey(orderList[index].id),
                    orderModel: orderList[index],
                    hasDivider: index != orderList.length - 1,
                    isRunning: true,
                  );
                },
                childCount: orderList.length
              ),
            );
          },
        ),

      ]),
    );
  }
}

// Extracted Widget to isolate Profile updates
class _CampaignFilterSection extends StatelessWidget {
  const _CampaignFilterSection();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(
      builder: (profileController) {
        final hasPermission = profileController.modulePermission?.order ?? false;
        if (!hasPermission) return const SizedBox.shrink();

        return GetBuilder<OrderController>(
          id: 'campaign_checkbox',
          builder: (orderController) {
            return Padding(
              padding: const EdgeInsets.only(top: 14, bottom: 8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: CampaignOnlyChip(selected: orderController.campaignOnly, onTap: () => orderController.toggleCampaignOnly()),
              ),
            );
          },
        );
      },
    );
  }
}
