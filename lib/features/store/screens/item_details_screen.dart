import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/models/config_model.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_loader_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_video_player_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_youtube_player_widget.dart';
import 'package:sixam_mart_store/features/category/controllers/category_controller.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/features/store/domain/models/item_model.dart';
import 'package:sixam_mart_store/features/store/widgets/detail_section_widgets.dart';
import 'package:sixam_mart_store/features/store/widgets/information_text_widget.dart';
import 'package:sixam_mart_store/features/store/widgets/review_widget.dart';
import 'package:sixam_mart_store/features/store/widgets/store_settings_widgets.dart';
import 'package:sixam_mart_store/features/store/widgets/update_stock_bottom_sheet.dart';
import 'package:sixam_mart_store/features/store/widgets/variation_view_for_foood_widget.dart';
import 'package:sixam_mart_store/features/store/widgets/variation_view_widget.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/debouncer.dart';
import 'package:sixam_mart_store/util/styles.dart';

class ItemDetailsScreen extends StatefulWidget {
  final Item? product;
  final int? itemId;
  const ItemDetailsScreen({super.key, this.product, this.itemId});

  @override
  State<ItemDetailsScreen> createState() => _ItemDetailsScreenState();
}

class _ItemDetailsScreenState extends State<ItemDetailsScreen> {
  Item item = Item();
  bool _isLoading = false;
  final Debouncer _updateStockDebouncer = Debouncer(delay: const Duration(milliseconds: 500));
  final Debouncer _updateItemDebouncer = Debouncer(delay: const Duration(milliseconds: 500));

  @override
  void initState() {
    super.initState();
    if(widget.product != null) {
      _initItemData(widget.product!);
    } else {
      _isLoading = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.find<StoreController>().getItemDetails(widget.itemId!).then((itemDetails) {
          if(!mounted) {
            return;
          }
          setState(() => _isLoading = false);
          if(itemDetails != null) {
            _initItemData(itemDetails);
          }
        });
      });
    }
  }

  void _initItemData(Item itemDetails) {
    item = itemDetails;

    Get.find<StoreController>().setAvailability(item.status == 1);
    Get.find<StoreController>().setRecommended(item.recommendedStatus == 1);
    if(Get.find<ProfileController>().profileModel!.stores!.module!.moduleType == 'grocery'){
      Get.find<StoreController>().setOrganic(item.organicStatus == 1);
    }
    if(Get.find<ProfileController>().profileModel!.stores!.reviewsSection!) {
      Get.find<StoreController>().getItemReviewList(item.id);
    }
  }

  @override
  void dispose() {
    _updateStockDebouncer.dispose();
    _updateItemDebouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    bool isGrocery = Get.find<ProfileController>().profileModel!.stores!.module!.moduleType == 'grocery';
    final isPharmacy = Get.find<ProfileController>().profileModel!.stores!.module!.moduleType == 'pharmacy';
    final isFood = Get.find<SplashController>().getStoreModuleConfig().newVariation!;

    final String videoFullUrl = item.videoFullUrl?.trim() ?? '';
    final String videoLink = item.videoLink?.trim() ?? '';

    Module? module = Get.find<SplashController>().configModel!.moduleConfig!.module;
    final List<String> additionalImages = (item.imagesFullUrl ?? <String?>[]).whereType<String>().map((image) => image.trim()).where((image) => image.isNotEmpty).toList();
    return Scaffold(
      backgroundColor: t.page,

      appBar: CustomAppBarWidget(title: 'item_details'.tr),

      body: _isLoading ? const CustomLoaderWidget() : item.id == null ? Center(child: Text('no_data_found'.tr, style: robotoBold.copyWith(fontSize: 16, color: t.text))) : SafeArea(
        child: GetBuilder<StoreController>(builder: (storeController) {
          return Column(children: [

            Expanded(child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              physics: const BouncingScrollPhysics(),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                /// Hero: the big picture with the discount and the food type on it, then the name, the price and the quick facts
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 14),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(26), border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                    Stack(children: [
                      InkWell(
                        onTap: () => Get.toNamed(RouteHelper.getItemImagesRoute(item)),
                        child: SizedBox(
                          height: 232, width: double.infinity,
                          child: CustomImageWidget(image: '${item.imageFullUrl}', height: 232, width: double.infinity, fit: BoxFit.cover),
                        ),
                      ),

                      if((item.discount ?? 0) > 0) Positioned(top: 12, left: 12, child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1F7A45), borderRadius: BorderRadius.circular(20),
                          boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 8, offset: Offset(0, 3))],
                        ),
                        child: Text(
                          '${item.discount} ${item.discountType == 'percent' ? '%' : Get.find<SplashController>().configModel!.currencySymbol} ${'off'.tr}',
                          style: robotoBold.copyWith(fontSize: 13, color: Colors.white),
                        ),
                      )),

                      if(Get.find<SplashController>().configModel!.toggleVegNonVeg! && !(module != null && module.unit!)) Positioned(top: 12, right: 12, child: Container(
                        padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
                        decoration: BoxDecoration(
                          color: t.card, borderRadius: BorderRadius.circular(20),
                          boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 3))],
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Container(
                            height: 16, width: 16, padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(4), border: Border.all(color: item.veg == 0 ? const Color(0xFFD64545) : const Color(0xFF1F9D55), width: 1.5)),
                            child: Container(decoration: BoxDecoration(shape: BoxShape.circle, color: item.veg == 0 ? const Color(0xFFD64545) : const Color(0xFF1F9D55))),
                          ),
                          const SizedBox(width: 6),
                          Text(item.veg == 0 ? 'non_veg'.tr : 'veg'.tr, style: robotoBold.copyWith(fontSize: 12.5, color: t.text)),
                        ]),
                      )),
                    ]),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                        Text(item.name!, style: robotoBold.copyWith(fontSize: 22, height: 1.25, color: t.text), maxLines: 3, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 6),

                        Text(PriceConverterHelper.convertPrice(item.price), maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 24, color: t.brand)),
                        const SizedBox(height: 16),

                        LayoutBuilder(builder: (context, constraints) {
                          final double tileWidth = (constraints.maxWidth - 10) / 2;
                          return Wrap(spacing: 10, runSpacing: 10, children: [

                            _FactTile(
                              width: tileWidth, icon: Icons.star_rounded, color: const Color(0xFFF5A623),
                              label: 'ratings'.tr, value: '${item.avgRating!.toStringAsFixed(1)}  (${item.ratingCount})',
                            ),

                            if(module != null && module.stock != null)
                              _FactTile(width: tileWidth, icon: Icons.inventory_2_rounded, color: const Color(0xFF3556C9), label: 'total_stock'.tr, value: '${item.stock ?? '-'}'),

                            if(module != null && module.unit!)
                              _FactTile(width: tileWidth, icon: Icons.straighten_rounded, color: const Color(0xFF1F7A45), label: 'unit'.tr, value: item.unitType ?? '-'),

                            if(module != null && module.itemAvailableTime!)
                              _FactTile(
                                width: constraints.maxWidth, icon: Icons.access_time_filled_rounded, color: const Color(0xFFB86A00), label: 'daily_time'.tr,
                                value: '${DateConverterHelper.convertStringTimeToTime(item.availableTimeStarts!)} - ${DateConverterHelper.convertStringTimeToTime(item.availableTimeEnds!)}',
                              ),

                          ]);
                        }),

                      ]),
                    ),

                  ]),
                ),

                /// Category, brand and (when the shop uses them) its own category
                GetBuilder<CategoryController>(builder: (categoryController) {
                  final bool showMyCategory = categoryController.isMyCategoryFeatureEnabled;
                  return DetailSectionCard(children: [

                    if(item.categoryIds != null && item.categoryIds!.isNotEmpty)
                      InformationTextWidget(title: 'category'.tr, value: item.categoryIds!.map((c) => c.name ?? c.id).join(', ')),

                    if(item.brandName != null || item.brandName != '' || item.brandName!.isNotEmpty)
                      InformationTextWidget(title: 'brand'.tr, value: item.brandName ?? item.brandId.toString()),

                    if(showMyCategory && item.storeCategoryName != null && item.storeCategoryName!.isNotEmpty)
                      InformationTextWidget(title: 'my_category'.tr, value: item.storeCategoryName ?? ''),

                  ]);
                }),

                /// Switches
                DetailSectionCard(children: [

                  ConfigToggleRow(
                    t: t, title: 'available'.tr, value: storeController.isAvailable,
                    onTap: () => storeController.toggleAvailable(item.id),
                  ),

                  ConfigToggleRow(
                    t: t, title: 'recommended'.tr, value: storeController.isRecommended,
                    onTap: () => storeController.toggleRecommendedProduct(item.id),
                  ),

                  if(isGrocery)
                    ConfigToggleRow(
                      t: t, title: 'organic'.tr, value: storeController.isOrganic,
                      onTap: () => storeController.toggleOrganicProduct(item.id),
                    ),

                ]),

                Get.find<SplashController>().getStoreModuleConfig().newVariation! ? FoodVariationView(item: item)
                    : VariationView(item: item, stock: module!.stock),

                if((isFood || isGrocery) && (item.nutrition?.isNotEmpty ?? false))
                  _TextSectionCard(title: 'nutrition'.tr, text: item.nutrition!.join(', ')),

                if((isFood || isGrocery) && (item.allergies?.isNotEmpty ?? false))
                  _TextSectionCard(title: 'allergic_ingredients'.tr, text: item.allergies!.join(', ')),

                if(isPharmacy && (item.genericName?.isNotEmpty ?? false))
                  _TextSectionCard(title: 'generic_name'.tr, text: item.genericName!.join(', ')),

                if((item.addOns?.isNotEmpty ?? false) && module!.addOn!)
                  DetailSectionCard(title: 'addons'.tr, children: [
                    for(int index = 0; index < item.addOns!.length; index++)
                      InformationTextWidget(
                        title: item.addOns![index].name!,
                        value: PriceConverterHelper.convertPrice(item.addOns![index].price),
                      ),
                  ]),

                if(item.description != null && item.description!.isNotEmpty)
                  _TextSectionCard(title: 'description'.tr, text: item.description ?? ''),

                if(additionalImages.isNotEmpty)
                  DetailSectionCard(title: 'additional_images'.tr, children: [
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
                              child: CustomImageWidget(
                                image: additionalImages[index],
                                height: 90,
                                width: 100,
                                fit: BoxFit.cover,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ]),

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

                if(item.taxData != null && item.taxData!.isNotEmpty)
                  DetailSectionCard(title: 'vat_tax'.tr, children: [
                    for(int index = 0; index < item.taxData!.length; index++)
                      InformationTextWidget(
                        title: '${item.taxData?[index].name}',
                        value: '${item.taxData![index].taxRate} %',
                      ),
                  ]),

                if(Get.find<ProfileController>().profileModel!.stores!.reviewsSection! && storeController.itemReviewList != null && storeController.itemReviewList!.isNotEmpty)
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                          child: Text('reviews'.tr, style: robotoBold.copyWith(fontSize: 16, color: t.text)),
                        ),

                        SizedBox(
                          height: 158 + 100 * (MediaQuery.textScalerOf(context).scale(14) / 14 - 1).clamp(0.0, 1.0),
                          child: ListView.builder(
                            itemCount: storeController.itemReviewList!.length,
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.only(left: 16, bottom: 14, top: 12),
                            itemBuilder: (context, index) {
                              return ReviewWidget(
                                review: storeController.itemReviewList![index], fromStore: false,
                                hasDivider: index != storeController.itemReviewList!.length-1,
                              );
                            },
                          ),
                        )
                      ],
                    ),
                  ),

              ]),
            )),

            Container(
              decoration: BoxDecoration(
                color: t.card,
                border: Border(top: BorderSide(color: t.cardBorder)),
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(children: [

                !Get.find<SplashController>().getStoreModuleConfig().newVariation! ? Expanded(
                  child: CustomButtonWidget(
                    transparent: true, isBorder: true, borderColor: t.brand, fontSize: 15,
                    onPressed: () {
                      _updateStockDebouncer.run(() {
                        Get.bottomSheet(
                          UpdateStockBottomSheet(item: item, onSuccess: (bool isSuccess){
                            if(isSuccess) {
                              Get.back();
                            }
                          }),
                          backgroundColor: Colors.transparent, isScrollControlled: true,
                        );
                      });
                    },
                    buttonText: 'update_stock'.tr,
                  ),
                ) : const SizedBox(),
                SizedBox(width: Get.find<SplashController>().getStoreModuleConfig().newVariation! ? 0 : 12),

                Expanded(
                  child: CustomButtonWidget(
                    fontSize: 15,
                    onPressed: () {
                      _updateItemDebouncer.run(() {
                        if(Get.find<ProfileController>().profileModel!.stores!.itemSection!) {
                          Get.toNamed(RouteHelper.getAddItemRoute(item));
                        }else {
                          showCustomSnackBar('this_feature_is_blocked_by_admin'.tr);
                        }
                      });
                    },
                    buttonText: 'update_item'.tr,
                  ),
                ),
              ]),
            ),

          ]);
        }),
      ),
    );
  }
}

/// One quick fact of the item: a coloured round icon, a small label and the value.
class _FactTile extends StatelessWidget {
  final double width;
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  const _FactTile({required this.width, required this.icon, required this.color, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      width: width,
      padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
      decoration: BoxDecoration(color: t.dark ? Colors.white.withValues(alpha: 0.06) : const Color(0xFFF3F6F4), borderRadius: BorderRadius.circular(16), border: Border.all(color: t.cardBorder)),
      child: Row(children: [
        Container(
          height: 36, width: 36,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: t.dark ? 0.2 : 0.14)),
          child: Icon(icon, size: 19, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 11.5, height: 1.2, color: t.textMuted)),
          const SizedBox(height: 2),
          Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 14, height: 1.2, color: t.text)),
        ])),
      ]),
    );
  }
}

/// A card with a bold title and a paragraph under it.
class _TextSectionCard extends StatelessWidget {
  final String title;
  final String text;
  const _TextSectionCard({required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return DetailSectionCard(title: title, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: Text(text, style: robotoRegular.copyWith(fontSize: 14, height: 1.45, color: t.textSecondary)),
      ),
    ]);
  }
}

class FoodVariationView extends StatelessWidget {
  final Item item;
  const FoodVariationView({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return (item.foodVariations != null && item.foodVariations!.isNotEmpty) ? DetailSectionCard(
      title: 'variations'.tr,
      children: [VariationViewForFood(item: item)],
    ) : const SizedBox();
  }
}
