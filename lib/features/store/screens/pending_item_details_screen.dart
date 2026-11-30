import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/common/models/config_model.dart';
import 'package:sixam_mart_store/features/store/domain/models/item_model.dart';
import 'package:sixam_mart_store/features/store/widgets/detail_section_widgets.dart';
import 'package:sixam_mart_store/features/store/widgets/information_text_widget.dart';
import 'package:sixam_mart_store/features/store/widgets/item_delete_dialog.dart';
import 'package:sixam_mart_store/features/store/widgets/variation_view_for_foood_widget.dart';
import 'package:sixam_mart_store/features/store/widgets/variation_view_for_general_widget.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_video_player_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_youtube_player_widget.dart';

class PendingItemDetailsScreen extends StatefulWidget {
  final int id;
  const PendingItemDetailsScreen({super.key, required this.id});

  @override
  State<PendingItemDetailsScreen> createState() => _PendingItemDetailsScreenState();
}

class _PendingItemDetailsScreenState extends State<PendingItemDetailsScreen> with SingleTickerProviderStateMixin {

  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    Get.find<StoreController>().getPendingItemDetails(widget.id, canUpdate: false);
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

    return GetBuilder<StoreController>(builder: (storeController) {
      final bool rejected = storeController.item != null && storeController.item?.isRejected == 1;

      return Scaffold(
        backgroundColor: t.page,
        appBar: CustomAppBarWidget(
          titleWidget: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('item_details'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 18, height: 1.2, color: t.text)),
            const SizedBox(height: 2),

            Text(rejected ? 'this_item_has_been_rejected'.tr : 'this_item_is_under_review'.tr,
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: robotoMedium.copyWith(fontSize: 12.5, color: rejected ? t.danger : t.brand),
            ),
          ]),
          menuWidget: storeController.item != null ? IconButton(
            onPressed: () {
              Get.dialog(const ItemDeleteDialog(), barrierDismissible: false);
            },
            icon: Icon(Icons.delete_outline_rounded, color: t.danger),
          ) : null,
        ),

        body: storeController.item != null
         ? EnglishLanguageItemTab(item: storeController.item!,storeController: storeController) : const Center(child: CircularProgressIndicator()),
      );
    });
  }
}

class EnglishLanguageItemTab extends StatelessWidget {
  final Item item;
  final StoreController storeController;
  const EnglishLanguageItemTab({super.key, required this.item, required this.storeController});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    final List<Language>? languageList = Get.find<SplashController>().configModel!.language;
    final List<String> additionalImages = (item.imagesFullUrl ?? <String?>[]).whereType<String>().map((image) => image.trim()).where((image) => image.isNotEmpty).toList();
    final String videoFullUrl = item.videoFullUrl?.trim() ?? '';
    final String videoLink = item.videoLink?.trim() ?? '';
    String itemName = '';
    String itemDescription = '';
    for(Translation translation in item.translations!){
      if(translation.locale == languageList![storeController.languageSelectedIndex].key){
        if(translation.key == 'name') {
          itemName = translation.value!;
        }
        if(translation.key == 'description') {
          itemDescription = translation.value!;
        }
      }
    }
    Module? module = Get.find<SplashController>().configModel!.moduleConfig!.module;
    final bool hasNote = (item.isRejected == 1) && item.note != null && item.note!.isNotEmpty;

    return Column(children: [

      SizedBox(
        height: 56,
        child: ListView.builder(
          itemCount: languageList!.length,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
          itemBuilder: (context, index) {
            bool selected = index == storeController.languageSelectedIndex;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => storeController.setLanguageSelect(index),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: selected ? t.brand : t.card,
                      border: Border.all(color: selected ? t.brand : t.cardBorder),
                    ),
                    child: Text(
                      languageList[index].value!, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: (selected ? robotoBold : robotoMedium).copyWith(fontSize: 13.5, color: selected ? Colors.white : t.textSecondary),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),

      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(children: [

            if(hasNote)
              Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 12),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: t.danger.withValues(alpha: t.dark ? 0.14 : 0.07),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: t.dangerBorder),
                ),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.info_outline_rounded, size: 20, color: t.danger),
                  const SizedBox(width: 10),
                  Expanded(
                    child: RichText(
                      text: TextSpan(children: [
                        TextSpan(text: '${'denied_note'.tr} : ', style: robotoBold.copyWith(fontSize: 13.5, height: 1.4, color: t.danger)),
                        TextSpan(text: item.note ?? '', style: robotoRegular.copyWith(fontSize: 13.5, height: 1.4, color: t.textSecondary)),
                      ]),
                    ),
                  ),
                ]),
              ),

            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: CustomImageWidget(image: '${item.imageFullUrl}', fit: BoxFit.cover, width: 76, height: 76),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(itemName, maxLines: 3, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 17, height: 1.25, color: t.text)),
                  ),
                ]),

                if(itemDescription.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(itemDescription, style: robotoRegular.copyWith(fontSize: 14, height: 1.45, color: t.textSecondary)),
                ],
              ]),
            ),

            if(additionalImages.isNotEmpty)
              DetailSectionCard(
                title: 'additional_images'.tr,
                children: [
                  SizedBox(
                    height: 106,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      itemCount: additionalImages.length,
                      separatorBuilder: (context, index) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        return InkWell(
                          onTap: () => Get.toNamed(RouteHelper.getItemImagesRoute(item)),
                          borderRadius: BorderRadius.circular(14),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: CustomImageWidget(image: additionalImages[index], height: 90, width: 100, fit: BoxFit.cover),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),

            if(videoLink.isNotEmpty || videoFullUrl.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: t.card, borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    onTap: (){
                      if(videoLink.isNotEmpty) {
                        Get.to(() => CustomYoutubePlayerPage(
                          videoUrl: videoLink,
                          title: videoLink,
                        ), transition: Transition.fadeIn, duration: const Duration(milliseconds: 200));
                      } else {
                        Get.to(() => CustomVideoPlayerPage(
                          filePath: videoFullUrl,
                          isNetwork: true,
                          title: videoFullUrl,
                        ), transition: Transition.fadeIn, duration: const Duration(milliseconds: 200));
                      }
                    },
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow),
                      child: Row(children: [
                        Container(
                          height: 44, width: 44,
                          decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: t.tileBorder)),
                          child: Icon(Icons.play_arrow_rounded, size: 26, color: t.brandDark),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('video'.tr, style: robotoBold.copyWith(fontSize: 15, color: t.text)),
                            const SizedBox(height: 2),
                            Text('view'.tr, style: robotoRegular.copyWith(fontSize: 13, color: t.textMuted)),
                          ]),
                        ),
                        Icon(Icons.chevron_right_rounded, size: 26, color: t.chevron),
                      ]),
                    ),
                  ),
                ),
              ),

            DetailSectionCard(title: 'general_information'.tr, children: [

              InformationTextWidget(
                title: 'store'.tr,
                value: item.storeName.toString(),
              ),

              InformationTextWidget(
                title: 'category'.tr,
                value: item.categoryIds![0].name.toString(),
              ),

              if(item.categoryIds!.length > 1)
                InformationTextWidget(
                  title: 'sub_category'.tr,
                  value: item.categoryIds![1].name.toString(),
                ),

              InformationTextWidget(
                title: storeController.isFoodModule() ? 'available_time'.tr : 'total_stock'.tr,
                value: storeController.isFoodModule() ? '${DateConverterHelper.convertStringTimeToTime(item.availableTimeStarts!)} - ${DateConverterHelper.convertStringTimeToTime(item.availableTimeEnds!)}' : item.stock.toString(),
              ),

              if(item.unitType != null)
                InformationTextWidget(
                  title: 'product_unit'.tr,
                  value: item.unitType!,
                ),

              InformationTextWidget(
                title: storeController.isFoodModule() ? 'item_type'.tr : 'is_organic'.tr,
                value: storeController.isFoodModule() ? item.veg == 1 ? 'veg'.tr : 'non_veg'.tr : item.veg == 1 ? 'yes'.tr : 'no'.tr,
              ),

            ]),

            DetailSectionCard(title: 'price_information'.tr, children: [

              InformationTextWidget(
                title: 'unit_price'.tr,
                value: PriceConverterHelper.convertPrice(item.price!),
              ),

              InformationTextWidget(
                title: 'discount'.tr,
                value: item.discountType != 'percent' ? PriceConverterHelper.convertPrice(item.discount) : '${item.discount.toString()} %'
              ),

            ]),

            if(item.taxData != null && item.taxData!.isNotEmpty)
              DetailSectionCard(title: 'tax'.tr, children: [
                for(int index = 0; index < item.taxData!.length; index++)
                  InformationTextWidget(
                    title: item.taxData![index].name ?? '',
                    value: '${item.taxData![index].taxRate.toString()} %',
                  ),
              ]),

            if((item.foodVariations != null && item.foodVariations!.isNotEmpty) || (item.variations != null && item.variations!.isNotEmpty))
              DetailSectionCard(title: 'available_variation'.tr, children: [
                Get.find<SplashController>().getStoreModuleConfig().newVariation! ? VariationViewForFood(item: item)
                    : VariationViewForGeneral(item: item, stock: module!.stock),
              ]),

            if(item.addOns!.isNotEmpty && module!.addOn!)
              DetailSectionCard(title: 'addons'.tr, children: [
                for(int index = 0; index < item.addOns!.length; index++)
                  InformationTextWidget(
                    title: item.addOns![index].name!,
                    value: PriceConverterHelper.convertPrice(item.addOns![index].price),
                  ),
              ]),

            if(item.tags != null && item.tags!.isNotEmpty)
              DetailSectionCard(title: 'tags'.tr, children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Wrap(spacing: 8, runSpacing: 8, children: [
                      for(int index = 0; index < item.tags!.length; index++)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: t.tileBorder)),
                          child: Text(item.tags![index].tag!, style: robotoBold.copyWith(fontSize: 12.5, color: t.brandDark)),
                        ),
                    ]),
                  ),
                ),
              ]),

          ]),
        ),
      ),

      Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: t.card,
          border: Border(top: BorderSide(color: t.cardBorder)),
        ),
        child: SafeArea(
          top: false,
          child: CustomButtonWidget(
            onPressed: () =>  Get.toNamed(RouteHelper.getAddItemRoute(item)),
            buttonText: 'edit_and_resubmit'.tr,
          ),
        ),
      ),

    ]);
  }
}
