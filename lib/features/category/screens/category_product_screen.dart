import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/item_shimmer_widget.dart';
import 'package:sixam_mart_store/common/widgets/item_widget.dart';
import 'package:sixam_mart_store/features/category/controllers/category_controller.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/store/widgets/store_empty_state_widget.dart';
import 'package:sixam_mart_store/features/service_module/store/widgets/service_widget.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/styles.dart';

class CategoryProductScreen extends StatefulWidget {
  final int categoryId;
  final String categoryName;
  const CategoryProductScreen({super.key, required this.categoryId, required this.categoryName});

  @override
  State<CategoryProductScreen> createState() => _CategoryProductScreenState();
}

class _CategoryProductScreenState extends State<CategoryProductScreen> {

  final ScrollController scrollController = ScrollController();
  
  @override
  void initState() {
    super.initState();

    Get.find<CategoryController>().getSubCategoryList(widget.categoryId, isRestaurantWise: true);
    Get.find<CategoryController>().clearSelectedSubCategoryId();
    Get.find<CategoryController>().setSelectedSubCategoryIndex(0, false);
    Get.find<CategoryController>().setOffset(1);
    Get.find<CategoryController>().getCategoryItemList(offset: '1', id: widget.categoryId, willUpdate: false);

    scrollController.addListener(() {
      final CategoryController categoryController = Get.find<CategoryController>();
      final bool listLoaded = categoryController.isServiceModule ? categoryController.serviceItemList != null : categoryController.itemList != null;
      if (scrollController.position.pixels == scrollController.position.maxScrollExtent
          && listLoaded && !Get.find<CategoryController>().isLoading) {
        int pageSize = (Get.find<CategoryController>().pageSize! / 10).ceil();
        if (Get.find<CategoryController>().offset < pageSize) {
          Get.find<CategoryController>().setOffset(Get.find<CategoryController>().offset+1);
          debugPrint('end of the page');
          Get.find<CategoryController>().showBottomLoader();
          Get.find<CategoryController>().getCategoryItemList(
            offset : Get.find<CategoryController>().offset.toString(), id:  widget.categoryId,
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
      appBar: CustomAppBarWidget(title: widget.categoryName),

      body: GetBuilder<CategoryController>(builder: (categoryController) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(children: [

            categoryController.subCategoryList != null ? categoryController.subCategoryList!.isNotEmpty ? SizedBox(
              height: 40,
              child: ListView.builder(
                  controller: scrollController,
                  scrollDirection: Axis.horizontal,
                  itemCount: categoryController.subCategoryList!.length + 1,
                  itemBuilder: (context, index) {
                    final isSelected = index == categoryController.selectedSubCategoryIndex;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            categoryController.setSelectedSubCategoryIndex(index, true);
                            if (index == 0) {
                              categoryController.clearSelectedSubCategoryId();
                              categoryController.getCategoryItemList(offset: '1', id: widget.categoryId, willUpdate: true);
                            } else {
                              categoryController.setSelectedSubCategoryId(
                                categoryController.subCategoryList![index - 1].id,
                              );
                            }
                          },
                          child: Container(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: isSelected ? t.brand : t.card,
                              border: Border.all(color: isSelected ? t.brand : t.cardBorder),
                            ),
                            child: Text(
                              index == 0 ? 'all'.tr : categoryController.subCategoryList![index - 1].name ?? '',
                              maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: (isSelected ? robotoBold : robotoMedium).copyWith(fontSize: 13.5, color: isSelected ? Colors.white : t.textSecondary),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
            ) : const SizedBox() : SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 5,
                itemBuilder: (context, index) {
                  return Container(
                    width: 70,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: t.neutralTileBg,
                      border: Border.all(color: t.neutralTileBorder),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: categoryController.subCategoryList != null && categoryController.subCategoryList!.isNotEmpty ? Dimensions.paddingSizeDefault : 0),

            () {
              final bool isServiceModule = categoryController.isServiceModule;
              final bool listLoaded = isServiceModule ? categoryController.serviceItemList != null : categoryController.itemList != null;
              final int listLength = isServiceModule ? (categoryController.serviceItemList?.length ?? 0) : (categoryController.itemList?.length ?? 0);

              return listLoaded ? listLength > 0 ? ListView.builder(
                key: UniqueKey(),
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: listLength,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
                    child: isServiceModule ? ServiceWidget(
                      service: categoryController.serviceItemList![index],
                      index: index, length: listLength,
                    ) : ItemWidget(
                      item: categoryController.itemList![index],
                      index: index, length: listLength, isCampaign: false,
                      inStore: true,
                    ),
                  );
                },
              ) : Padding(
                padding: const EdgeInsets.only(top: 60),
                child: StoreEmptyStateWidget(icon: Icons.restaurant_menu_rounded, text: isServiceModule ? 'no_service_available'.tr : 'no_item_available'.tr),
              ) : ListView.builder(
                key: UniqueKey(),
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: 20,
                itemBuilder: (context, index) {
                  return ItemShimmerWidget(
                    isEnabled: !listLoaded, hasDivider: index != 19,
                  );
                },
              );
            } (),

            categoryController.isLoading ? Center(child: Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
              child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(t.brand)),
            )) : const SizedBox(),
          ]),
        );
      }),
    );
  }
}
