import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/features/store/widgets/store_empty_state_widget.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/features/store/widgets/edit_button_widget.dart';

class PendingItemScreen extends StatefulWidget {
  final bool fromNotification;
  const PendingItemScreen({super.key, this.fromNotification = false});

  @override
  State<PendingItemScreen> createState() => _PendingItemScreenState();
}

class _PendingItemScreenState extends State<PendingItemScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  @override
  void initState() {
    super.initState();
    Get.find<StoreController>().getPendingItemList(
      Get.find<StoreController>().offset.toString(), Get.find<StoreController>().type, canNotify: false,
    );
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return PopScope(
      canPop: Navigator.canPop(context),
      onPopInvokedWithResult: (didPop, result) {
        if(widget.fromNotification && !didPop) {
          Get.offAllNamed(RouteHelper.getInitialRoute());
        } else {
          return;
        }
      },
      child: Scaffold(
        backgroundColor: t.page,
        appBar: CustomAppBarWidget(title: 'pending_for_approval'.tr, onTap: (){
          if(widget.fromNotification){
            Get.offAllNamed(RouteHelper.getInitialRoute());
          }else{
            Get.back();
          }
        }),
        body: RefreshIndicator(
          onRefresh: () async {
            await Get.find<StoreController>().getPendingItemList(
              Get.find<StoreController>().offset.toString(), Get.find<StoreController>().type, canNotify: false,
            );
          },
          child: GetBuilder<StoreController>(builder: (storeController) {
                return Column(children: [

                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                    child: Row(children: [

                      Expanded(
                        child: Text('new_product'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 17, color: t.text)),
                      ),
                      const SizedBox(width: 16),
                      PopupMenuButton(
                        color: t.card,
                        surfaceTintColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: t.cardBorder)),
                        itemBuilder: (context) {
                          return <PopupMenuEntry>[
                            getMenuItem(Get.find<StoreController>().statusList[0], context),
                            const PopupMenuDivider(),
                            getMenuItem(Get.find<StoreController>().statusList[1], context),
                            const PopupMenuDivider(),
                            getMenuItem(Get.find<StoreController>().statusList[2], context),
                          ];
                        },
                        child: Container(
                          height: 40, width: 40,
                          decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.neutralTileBorder)),
                          child: Icon(Icons.filter_list_rounded, color: t.neutralIcon, size: 20),
                        ),

                        onSelected: (dynamic value) {
                          int index = Get.find<StoreController>().statusList.indexOf(value);
                          Get.find<StoreController>().getPendingItemList(
                            Get.find<StoreController>().offset.toString(), Get.find<StoreController>().statusList[index],
                          );
                        },
                      )
                    ]),
                  ),

                  Expanded(
                    child: storeController.pendingItem != null ? storeController.pendingItem!.isNotEmpty ? ListView.builder(
                      itemCount: storeController.pendingItem!.length,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemBuilder: (context, index) {
                        final bool isPending = storeController.pendingItem![index].isRejected == 0;
                        final Color statusColor = isPending ? t.brandDark : t.danger;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Material(
                            color: t.card, borderRadius: BorderRadius.circular(18),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () {
                                Get.toNamed(RouteHelper.getPendingItemDetailsRoute(storeController.pendingItem![index].id!));
                              },
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow),
                                child: Row(children: [

                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: CustomImageWidget(
                                      image: '${storeController.pendingItem![index].imageFullUrl}',
                                      fit: BoxFit.cover, width: 78, height: 78,
                                    ),
                                  ),
                                  const SizedBox(width: 12),

                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [

                                        Text(storeController.pendingItem![index].name.toString(), style: robotoBold.copyWith(fontSize: 15.5, height: 1.25, color: t.text), maxLines: 2, overflow: TextOverflow.ellipsis),
                                        const SizedBox(height: 4),

                                        /// The item's own first category. `[index]` here was the row
                                        /// number of the list view, so any row past the first indexed
                                        /// off the end of that item's category list.
                                        Text.rich(
                                          TextSpan(children: [
                                            TextSpan(text: '${'category'.tr} : ', style: robotoRegular.copyWith(color: t.textMuted, fontSize: 12.5)),
                                            TextSpan(
                                              text: (storeController.pendingItem![index].categoryIds ?? []).isNotEmpty
                                                  ? storeController.pendingItem![index].categoryIds!.first.name ?? ''
                                                  : '',
                                              style: robotoMedium.copyWith(fontSize: 12.5, color: t.textSecondary),
                                            ),
                                          ]),
                                          overflow: TextOverflow.ellipsis, maxLines: 1,
                                        ),
                                        const SizedBox(height: 6),

                                        Text(PriceConverterHelper.convertPrice(storeController.pendingItem![index].price), maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 15, color: t.brand)),

                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),

                                  Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [

                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(20),
                                        color: isPending ? t.tileBg : t.danger.withValues(alpha: 0.1),
                                        border: Border.all(color: isPending ? t.tileBorder : t.dangerBorder),
                                      ),
                                      child: Text(
                                        isPending ? 'pending'.tr : 'rejected'.tr,
                                        maxLines: 1,
                                        style: robotoBold.copyWith(color: statusColor, fontSize: 12),
                                      ),
                                    ),
                                    const SizedBox(height: 10),

                                    EditButtonWidget(
                                      onTap: () async{
                                        await storeController.getPendingItemDetails(storeController.pendingItem![index].id!).then((success) {
                                          if(success){
                                            Get.toNamed(RouteHelper.getAddItemRoute(storeController.item));
                                          }
                                        });
                                      },
                                    ),
                                  ]),

                                ]),
                              ),
                            ),
                          ),
                        );
                      },
                    ) : ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [StoreEmptyStateWidget(icon: Icons.hourglass_empty_rounded, text: 'no_item_available'.tr, topSpace: 90)],
                    ) : const Center(child: CircularProgressIndicator()),

                  ),
                ]);
              }
          ),
        ),
      ),
    );
  }

  PopupMenuItem getMenuItem(String status, BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    return PopupMenuItem(
      value: status,
      height: 36,
      child: Text(status.toLowerCase().tr, style: robotoMedium.copyWith(
        color: status == 'pending' ? t.brand : status == 'rejected' ? t.danger : t.text,
      )),
    );
  }
}
