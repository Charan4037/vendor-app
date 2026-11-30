import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/common/widgets/not_available_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/features/store/domain/models/item_model.dart';
import 'package:sixam_mart_store/features/store/widgets/store_empty_state_widget.dart';
import 'package:sixam_mart_store/features/store/widgets/update_stock_bottom_sheet.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

class LowStockScreen extends StatefulWidget {
  const LowStockScreen({super.key});

  @override
  State<LowStockScreen> createState() => _LowStockScreenState();
}

class _LowStockScreenState extends State<LowStockScreen> {
  final ScrollController scrollController = ScrollController();
  @override
  void initState() {
    super.initState();

    Get.find<StoreController>().setOffset(1);

    Get.find<StoreController>().getLimitedStockItemList(Get.find<StoreController>().offset.toString(), willUpdate: false);
    scrollController.addListener(() {
      if (scrollController.position.pixels == scrollController.position.maxScrollExtent
          && Get.find<StoreController>().itemList != null
          && !Get.find<StoreController>().isLoading) {
        int pageSize = (Get.find<StoreController>().pageSize! / 10).ceil();
        if (Get.find<StoreController>().offset < pageSize) {
          Get.find<StoreController>().setOffset(Get.find<StoreController>().offset+1);
          debugPrint('end of the page');
          Get.find<StoreController>().showBottomLoader();
          Get.find<StoreController>().getLimitedStockItemList(
            Get.find<StoreController>().offset.toString()
          );
        }
      }

    });
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(title: 'low_stock_products'.tr),
      body: RefreshIndicator(
        onRefresh: () => Get.find<StoreController>().getLimitedStockItemList('1', willUpdate: false),
        child: GetBuilder<StoreController>(builder: (storeController) {
          return Column(children: [
            Expanded(
              child: storeController.stockItemList != null ? storeController.stockItemList!.isNotEmpty ? ListView.builder(
                controller: scrollController,
                itemCount: storeController.stockItemList!.length,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: itemCard(storeController.stockItemList![index]),
                );
              }) : ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [StoreEmptyStateWidget(icon: Icons.inventory_2_outlined, text: 'no_item_found'.tr, topSpace: 90)],
              ) : const Center(child: CircularProgressIndicator()),
            ),

            storeController.isLoading ? Center(child: Padding(
              padding: const EdgeInsets.all(12),
              child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(t.brand)),
            )) : const SizedBox(),
          ]);
        }),
      ),
    );
  }

  void _openStockSheet(Item item) {
    Get.bottomSheet(
      UpdateStockBottomSheet(item: item, onSuccess: (bool isSuccess){}),
      backgroundColor: Colors.transparent, isScrollControlled: true,
    );
  }

  Widget itemCard(Item item) {
    final ProfileTokens t = ProfileTokens.of(context);
    final double discount = ((item.storeDiscount == 0) ? item.discount : item.storeDiscount) ?? 0;
    final String? discountType = (item.storeDiscount == 0) ? item.discountType : 'percent';
    final bool isAvailable = DateConverterHelper.isAvailable(item.availableTimeStarts, item.availableTimeEnds);
    final bool hasRating = item.avgRating != null && item.avgRating != 0.0;

    return Material(
      color: t.card, borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _openStockSheet(item),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow),
          child: Row(children: [

            SizedBox(
              height: 84, width: 84,
              child: Stack(children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: CustomImageWidget(
                    image: item.imageFullUrl != null ? '${item.imageFullUrl}' : Images.image,
                    height: 84, width: 84, fit: BoxFit.cover,
                  ),
                ),
                if(discount > 0)
                  Positioned(
                    top: 6, left: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: const BoxDecoration(color: Color(0xFF1F9D55), borderRadius: BorderRadius.horizontal(right: Radius.circular(8))),
                      child: Text(
                        '${discount % 1 == 0 ? discount.toInt() : discount}${discountType == 'percent' ? '%' : Get.find<SplashController>().configModel!.currencySymbol} ${'off'.tr}',
                        style: robotoBold.copyWith(color: Colors.white, fontSize: 10),
                      ),
                    ),
                  ),
                if(!isAvailable) const NotAvailableWidget(isStore: false, fontSize: 10),
              ]),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [

                Text(item.name ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 15.5, height: 1.25, color: t.text)),

                if(hasRating) ...[
                  const SizedBox(height: 3),
                  Row(children: [
                    Image.asset(Images.starIcon, width: 12),
                    const SizedBox(width: 4),
                    Text(item.avgRating!.toStringAsFixed(1), style: robotoMedium.copyWith(fontSize: 12, color: t.textSecondary)),
                    Text(' (${item.ratingCount})', style: robotoRegular.copyWith(fontSize: 12, color: t.textMuted)),
                  ]),
                ],
                const SizedBox(height: 6),

                FittedBox(
                  fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
                  child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(
                      PriceConverterHelper.convertPrice(item.price, discount: discount, discountType: discountType),
                      style: robotoBold.copyWith(fontSize: 16, color: t.brand),
                    ),
                    if(discount > 0) ...[
                      const SizedBox(width: 6),
                      Text(
                        PriceConverterHelper.convertPrice(item.price),
                        style: robotoRegular.copyWith(fontSize: 12, color: t.textMuted, decoration: TextDecoration.lineThrough),
                      ),
                    ],
                  ]),
                ),

              ]),
            ),
            const SizedBox(width: 8),

            Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(color: t.badgeWarnBg, borderRadius: BorderRadius.circular(20)),
                child: Text('${'stock'.tr}: ${item.stock}', maxLines: 1, style: robotoBold.copyWith(fontSize: 12, color: t.badgeWarnText)),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () => _openStockSheet(item),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 36, width: 36,
                  decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.tileBorder)),
                  child: Icon(Icons.add_rounded, size: 22, color: t.brandDark),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}
