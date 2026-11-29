import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/order_widget.dart';
import '../../../util/styles.dart';
import '../../home/widgets/order_button_widget.dart';
import '../../profile/controllers/profile_controller.dart';
import '../controllers/order_controller.dart';
import 'orders_page_widgets.dart';

/// The "Order History" part of My Orders, as a group of slivers: the Today / Week / Month counts, the status filters
/// (All, Delivered, Refunded) and the orders. Everything scrolls with the page; the page loads the next orders when
/// the end is near.
class OrderHistoryBodyWidget extends StatelessWidget {
  const OrderHistoryBodyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrderController>(builder: (orderController) {
      if(!Get.find<ProfileController>().modulePermission!.order!) {
        return SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.only(top: 80),
          child: Center(child: Text('you_have_no_permission_to_access_this_feature'.tr, style: robotoMedium)),
        ));
      }

      final List? history = orderController.historyOrderList;

      return SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverMainAxisGroup(slivers: [

          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: GetBuilder<ProfileController>(builder: (profileController) {
              return profileController.profileModel != null ? OrderCountsCard(items: [
                (title: 'today'.tr, count: profileController.profileModel!.todaysOrderCount),
                (title: 'this_week'.tr, count: profileController.profileModel!.thisWeekOrderCount),
                (title: 'this_month'.tr, count: profileController.profileModel!.thisMonthOrderCount),
              ]) : const SizedBox();
            }),
          )),

          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 8),
            child: SizedBox(
              height: 50,
              child: ListView.builder(
                clipBehavior: Clip.none,
                scrollDirection: Axis.horizontal,
                itemCount: orderController.statusList.length,
                itemBuilder: (context, index) {
                  return OrderButtonWidget(
                    title: orderController.statusList[index].tr, index: index, orderController: orderController, fromHistory: true,
                  );
                },
              ),
            ),
          )),

          if(history == null)
            const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.only(top: 60, bottom: 60), child: Center(child: CircularProgressIndicator())))
          else if(history.isEmpty)
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.only(top: 50, bottom: 100),
              child: Center(child: Text('no_order_found'.tr)),
            ))
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  return OrderWidget(
                    key: ValueKey(orderController.historyOrderList![index].id),
                    orderModel: orderController.historyOrderList![index],
                    hasDivider: index != orderController.historyOrderList!.length - 1, isRunning: false,
                    showStatus: orderController.historyIndex == 0,
                  );
                },
                childCount: history.length,
              ),
            ),

          /// the next orders are loading
          SliverToBoxAdapter(child: orderController.paginate
              ? const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()))
              : const SizedBox(height: 12)),

        ]),
      );
    });
  }
}
