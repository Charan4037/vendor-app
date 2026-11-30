import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/order_edit/controllers/order_edit_controller.dart';
import 'package:sixam_mart_store/features/order_edit/widgets/edit_order_item_widget.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/styles.dart';

class EditOrderScreen extends StatelessWidget {
  final int orderId;
  const EditOrderScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(
        titleWidget: GetBuilder<OrderController>(builder: (controller) {
          return Column(mainAxisSize: MainAxisSize.min, children: [
            Text(
              '${'edit_item'.tr} #${orderId.toString()}',
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: 17, color: t.text),
            ),
            if(controller.orderModel != null)
              Text(
                '${'order_is'.tr} ${controller.orderModel!.orderStatus == 'picked_up' ? 'on_the_way'.tr : controller.orderModel!.orderStatus!.tr}',
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoMedium.copyWith(fontSize: 13, color: t.brandDark),
              ),
          ]);
        }),
      ),
      body: SafeArea(child: GetBuilder<OrderEditController>(builder: (orderEditController) {
        final items = orderEditController.editOrderItemList ?? [];

        return Column(children: [

          Expanded(child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Center(child: SizedBox(width: 1170, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              /// "Item list" and how many items there are
              Row(children: [
                Flexible(child: Text('item_list'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 17, color: t.text))),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(999), color: t.tileBg, border: Border.all(color: t.tileBorder)),
                  child: Text(items.length.toString(), style: robotoBold.copyWith(fontSize: 12.5, color: t.brandDark)),
                ),
              ]),
              const SizedBox(height: 14),

              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) => EditOrderItemWidget(orderDetails: items[index], index: index),
              ),
              const SizedBox(height: 16),

              /// add more items: a full-width soft green button
              Container(
                decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: t.tileBorder)),
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: () => Get.toNamed(RouteHelper.getAddNewItemsRoute()),
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.add_circle_rounded, color: t.brandDark, size: 22),
                        const SizedBox(width: 8),
                        Flexible(child: Text('add_more_items'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 14.5, color: t.brandDark))),
                      ]),
                    ),
                  ),
                ),
              ),

            ]))),
          )),

          /// Cancel / Update
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(
              color: t.card,
              border: Border(top: BorderSide(color: t.cardBorder)),
            ),
            child: Center(child: SizedBox(width: 1170, child: Row(children: [
              Expanded(child: CustomButtonWidget(
                buttonText: 'cancel'.tr,
                color: t.neutralTileBg, isBorder: true, borderColor: t.neutralTileBorder,
                textColor: t.text,
                onPressed: () => Get.back(),
              )),
              const SizedBox(width: 12),
              Expanded(child: CustomButtonWidget(
                buttonText: 'update'.tr,
                isLoading: orderEditController.isOrderEditLoading,
                onPressed: () => orderEditController.updateOrder(orderId),
              )),
            ]))),
          ),
        ]);
      })),
    );
  }
}
