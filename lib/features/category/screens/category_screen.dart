import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/features/category/controllers/category_controller.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/category/domain/models/category_model.dart';
import 'package:sixam_mart_store/features/category/screens/add_my_category_screen.dart';
import 'package:sixam_mart_store/features/category/screens/assign_my_category_screen.dart';
import 'package:sixam_mart_store/features/category/screens/category_product_screen.dart';
import 'package:sixam_mart_store/features/category/screens/my_category_product_screen.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/util/app_constants.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/styles.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> with SingleTickerProviderStateMixin {

  final TextEditingController _mainCategorySearchController = TextEditingController();
  final TextEditingController _myCategorySearchController = TextEditingController();
  late final TabController _tabController;

  bool get _showMyCategory {
    final splashController = Get.find<SplashController>();
    if (splashController.moduleType == AppConstants.service) {
      return splashController.configModel?.serviceModule?.providerCategoryStatus ?? false;
    }
    return splashController.configModel?.storeCategoryStatus ?? false;
  }
  bool get _isMyCategory => _tabController.index == 1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {});
      if (!_tabController.indexIsChanging) {
        if (_tabController.index == 0) {
          if (Get.find<CategoryController>().categoryList?.isEmpty ?? true) {
            Get.find<CategoryController>().getCategoryList(isRestaurantWise: true, search: '');
          }
        } else if (_showMyCategory) {
          if (Get.find<CategoryController>().myCategories?.isEmpty ?? true) {
            Get.find<CategoryController>().getMyCategoryList();
          }
        }
      }
    });
    Get.find<CategoryController>().getCategoryList(isRestaurantWise: true, search: '');
    if(_showMyCategory) Get.find<CategoryController>().getMyCategoryList();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _mainCategorySearchController.dispose();
    _myCategorySearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    return Scaffold(
      backgroundColor: t.page,

      appBar: CustomAppBarWidget(title: 'categories'.tr),

      floatingActionButton: _showMyCategory && _isMyCategory ? FloatingActionButton(
        heroTag: 'category_fab',
        backgroundColor: t.brand,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        onPressed: () => Get.to(() => const AddMyCategoryScreen()),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ) : null,

      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [

          SliverPersistentHeader(
            pinned: true,
            delegate: _SplashAwareTabButtonDelegate(
              tabController: _tabController,
              isMyCategory: _isMyCategory,
              showMyCategory: _showMyCategory,
            ),
          ),

          // SliverPersistentHeader(
          //   pinned: true,
          //   delegate: _SearchBarDelegate(
          //     searchController: _isMyCategory ? _myCategorySearchController : _mainCategorySearchController,
          //     isMyCategory: _isMyCategory,
          //   ),
          // ),

        ],

        body: TabBarView(
          controller: _tabController,
          children: [
            _MainCategoryTab(searchController: _mainCategorySearchController),
            _MyCategoryTab(searchController: _myCategorySearchController),
          ],
        ),
      ),
    );
  }
}

class _SearchBarDelegate extends SliverPersistentHeaderDelegate {
  final TextEditingController searchController;
  final bool isMyCategory;

  _SearchBarDelegate({required this.searchController, required this.isMyCategory});

  static const double _height = 63.0;

  @override
  double get minExtent => _height;

  @override
  double get maxExtent => _height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: 8),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: searchController,
        builder: (context, value, child) {
          return SearchBar(
            controller: searchController,
            backgroundColor: WidgetStatePropertyAll(Theme.of(context).disabledColor.withValues(alpha: 0.1)),
            elevation: const WidgetStatePropertyAll(0),
            side: WidgetStatePropertyAll(BorderSide(color: Theme.of(context).hintColor.withValues(alpha: 0.3))),
            shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.radiusMedium))),
            onChanged: (v) {
              if (isMyCategory) {
                Get.find<CategoryController>().getMyCategoryList(search: v);
              } else {
                Get.find<CategoryController>().getCategoryList(isRestaurantWise: true, search: v);
              }
            },
            onSubmitted: (v) {
              if (isMyCategory) {
                Get.find<CategoryController>().getMyCategoryList(search: v);
              } else {
                Get.find<CategoryController>().getCategoryList(isRestaurantWise: true, search: v);
              }
            },
            hintText: 'search_by_category_name'.tr,
            hintStyle: WidgetStatePropertyAll(robotoRegular.copyWith(color: Theme.of(context).hintColor)),
            padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16.0)),
            leading: Icon(CupertinoIcons.search, color: Theme.of(context).hintColor),
            trailing: value.text.isEmpty
                ? [const SizedBox()]
                : [InkWell(
              child: Icon(Icons.clear, color: Theme.of(context).hintColor),
              onTap: () {
                searchController.clear();
                if (isMyCategory) {
                  Get.find<CategoryController>().getMyCategoryList(search: '');
                } else {
                  Get.find<CategoryController>().clearSearch();
                  Get.find<CategoryController>().update();
                }
              },
            )],
          );
        },
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _SearchBarDelegate oldDelegate) =>
      oldDelegate.isMyCategory != isMyCategory;
}

class _SplashAwareTabButtonDelegate extends SliverPersistentHeaderDelegate {
  final TabController tabController;
  final bool isMyCategory;
  final bool showMyCategory;

  _SplashAwareTabButtonDelegate({
    required this.tabController,
    required this.isMyCategory,
    required this.showMyCategory,
  });

  static const double _heightWithTabs = 72.0;

  @override
  double get minExtent => showMyCategory ? _heightWithTabs : 0;

  @override
  double get maxExtent => showMyCategory ? _heightWithTabs : 0;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final ProfileTokens t = ProfileTokens.of(context);

    /// without "My Category" there is nothing to switch between, so no tabs are drawn
    if(!showMyCategory) {
      return const SizedBox.shrink();
    }

    final List<String> labels = ['main_category'.tr, 'my_category'.tr];

    return Container(
      color: t.page,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: t.segmentTrack, borderRadius: BorderRadius.circular(18)),
        child: AnimatedBuilder(
          animation: tabController.animation!,
          builder: (context, _) {
            final double position = tabController.animation!.value;   // 0 .. 1, moves with the swipe

            return Stack(children: [

              /// the chip under the chosen tab
              Align(
                alignment: Alignment(-1 + 2 * position, 0),
                child: FractionallySizedBox(
                  widthFactor: 0.5, heightFactor: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      color: t.brand, borderRadius: BorderRadius.circular(14),
                      boxShadow: t.segmentChipShadow,
                    ),
                  ),
                ),
              ),

              Row(children: [
                for(int i = 0; i < 2; i++)
                  Expanded(child: Semantics(
                    button: true, selected: (position.round() == i), label: labels[i],
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => tabController.animateTo(i),
                      child: Center(child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          labels[i], maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: (position.round() == i ? robotoBold : robotoMedium).copyWith(
                            fontSize: 14, color: Color.lerp(t.textSecondary, Colors.white, (1 - (position - i).abs()).clamp(0.0, 1.0)),
                          ),
                        ),
                      )),
                    ),
                  )),
              ]),

            ]);
          },
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _SplashAwareTabButtonDelegate oldDelegate) => true;
}

class _MainCategoryTab extends StatelessWidget {
  final TextEditingController searchController;

  const _MainCategoryTab({required this.searchController});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CategoryController>(builder: (categoryController) {

      List<CategoryModel>? categories;
      if (categoryController.categoryList != null) {
        categories = [...categoryController.categoryList!];
      }

      return RefreshIndicator(
        onRefresh: () async {
          await categoryController.getCategoryList(isRestaurantWise: true, search: searchController.text);
        },
        child: categories != null
            ? categories.isNotEmpty
            ? ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _MainCategoryItem(category: categories![index], isService: categoryController.isServiceModule),
            );
          },
        )
            : ListView(physics: const AlwaysScrollableScrollPhysics(), children: [_CategoryEmpty(text: 'no_category_found'.tr)])
            : const Center(child: CircularProgressIndicator()),
      );
    });
  }
}

/// A category of the shop's main list: its picture, the name, how many sub categories it has and how many items are in it.
class _MainCategoryItem extends StatelessWidget {
  final CategoryModel category;
  final bool isService;
  const _MainCategoryItem({required this.category, required this.isService});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final int count = category.productsCount ?? 0;

    return Material(
      color: t.card, borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Get.to(() => CategoryProductScreen(categoryId: category.id!, categoryName: category.name ?? '')),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow),
          child: Row(children: [

            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CustomImageWidget(image: '${category.imageFullUrl}', height: 64, width: 64, fit: BoxFit.cover),
            ),
            const SizedBox(width: 14),

            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(category.name?.trim() ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 15.5, height: 1.25, color: t.text)),
              const SizedBox(height: 4),
              Text(
                (category.childesCount ?? 0) > 0 ? '${category.childesCount} ${'sub_category'.tr}' : 'no_sub_category'.tr,
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoRegular.copyWith(fontSize: 13, color: t.textMuted),
              ),
              const SizedBox(height: 8),
              _CountPill(text: count > 0 ? '$count ${isService ? 'services'.tr : 'items'.tr}' : (isService ? 'no_service_available'.tr : 'no_item_available'.tr), active: count > 0),
            ])),
            const SizedBox(width: 8),

            Icon(Icons.chevron_right_rounded, size: 26, color: t.chevron),

          ]),
        ),
      ),
    );
  }
}

/// "12 Items": a small pill, green when there are items and grey when there are none.
class _CountPill extends StatelessWidget {
  final String text;
  final bool active;
  const _CountPill({required this.text, required this.active});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: active ? t.tileBg : t.neutralTileBg, borderRadius: BorderRadius.circular(20),
        border: Border.all(color: active ? t.tileBorder : t.neutralTileBorder),
      ),
      child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 12, color: active ? t.brandDark : t.textMuted)),
    );
  }
}

class _CategoryEmpty extends StatelessWidget {
  final String text;
  const _CategoryEmpty({required this.text});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 90, 32, 40),
      child: Column(children: [
        Container(
          height: 84, width: 84,
          decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
          child: Icon(Icons.category_outlined, size: 38, color: t.brandDark),
        ),
        const SizedBox(height: 18),
        Text(text, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 17, color: t.text)),
      ]),
    );
  }
}

class _MyCategoryTab extends StatelessWidget {
  const _MyCategoryTab({required this.searchController});
  final TextEditingController searchController;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CategoryController>(builder: (controller) {

      if (controller.myCategories == null) {
        return const Center(child: CircularProgressIndicator());
      }

      final items = controller.myCategories!;

      return RefreshIndicator(
        onRefresh: () => controller.getMyCategoryList(search: searchController.text),
        child: items.isNotEmpty ? ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
          itemCount: items.length + 2,
          itemBuilder: (context, index) {
            if (index == 0) {
              return const _CategoryInfoBanner();
            }
            if (index == 1) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12, top: 4),
                child: Text('available_category'.tr, style: robotoBold.copyWith(fontSize: 17, color: ProfileTokens.of(context).text)),
              );
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _MyCategoryItem(category: items[index - 2], controller: controller),
            );
          },
        ) : ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            const _CategoryInfoBanner(),
            _CategoryEmpty(text: 'no_category_found'.tr),
          ],
        ),
      );
    });
  }
}

class _CategoryInfoBanner extends StatelessWidget {
  const _CategoryInfoBanner();

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final bool isServiceModule = Get.find<CategoryController>().isServiceModule;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.badgeWarnBg.withValues(alpha: t.dark ? 1 : 0.6),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.planAccent.withValues(alpha: t.dark ? 0.4 : 0.55)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Container(
          height: 30, width: 30,
          decoration: BoxDecoration(color: t.planAccent, shape: BoxShape.circle),
          child: Icon(Icons.info_outline_rounded, color: t.dark ? const Color(0xFF3A2A06) : Colors.white, size: 18),
        ),
        const SizedBox(width: 12),

        Expanded(
          child: Text(
            isServiceModule ? 'my_service_list_note'.tr : 'my_category_list_note'.tr,
            style: robotoMedium.copyWith(fontSize: 13, height: 1.4, color: t.badgeWarnText),
          ),
        ),
      ]),
    );
  }
}

class _MyCategoryItem extends StatelessWidget {
  final CategoryModel category;
  final CategoryController controller;
  const _MyCategoryItem({required this.category, required this.controller});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Material(
      color: t.card, borderRadius: BorderRadius.circular(20),
      child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => Get.to(() => MyCategoryProductScreen(
        categoryId: category.id!,
        categoryName: category.name ?? '',
      )),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow),
        child: Row(children: [

          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CustomImageWidget(
              image: category.imageFullUrl ?? '',
              height: 64, width: 64, fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 14),

          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(category.name ?? '', style: robotoBold.copyWith(fontSize: 15.5, height: 1.25, color: t.text), maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text('ID #${category.id}', style: robotoRegular.copyWith(fontSize: 13, color: t.textMuted)),
              const SizedBox(height: 8),
              _CountPill(
                text: '${category.productsCount ?? 0} ${controller.isServiceModule ? 'services'.tr : 'items'.tr}',
                active: (category.productsCount ?? 0) > 0,
              ),
            ]),
          ),
          const SizedBox(width: 6),

          Container(
            height: 40, width: 40,
            decoration: BoxDecoration(
              color: t.neutralTileBg,
              shape: BoxShape.circle,
            ),
            child: PopupMenuButton<String>(
              icon: Icon(Icons.more_vert_rounded, color: t.neutralIcon),
              iconSize: 24,
              padding: EdgeInsets.zero,
              menuPadding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.radiusDefault)),
              onSelected: (value) {
                if (value == 'edit') {
                  Get.to(() => AddMyCategoryScreen(category: category));
                } else if (value == 'delete') {
                  _confirmDelete(context, controller);
                } else if (value == 'assign_item') {
                  AssignMyCategoryScreen.show(
                    categoryId: category.id!,
                    categoryName: category.name ?? '',
                  );
                }
              },
              itemBuilder: (popupContext) => [
                PopupMenuItem(
                  enabled: false,
                  padding: EdgeInsets.zero,
                  child: Row(children: [
                    Padding(
                      padding: const EdgeInsets.only(left: Dimensions.paddingSizeDefault),
                      child: Text('status'.tr, style: robotoMedium.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color)),
                    ),
                    const Spacer(),
                    Transform.scale(
                      scale: 0.75,
                      child: Switch(
                        value: (category.status ?? 0) == 1,
                        activeThumbColor: Theme.of(context).primaryColor,
                        onChanged: (_) {
                          controller.toggleCategoryStatus(category.id!, category.status ?? 0);
                          Navigator.pop(popupContext);
                        },
                      ),
                    ),
                  ]),
                ),
                PopupMenuItem(
                  value: 'edit',
                  child: Row(children: [
                    Text('edit'.tr, style: robotoMedium),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                      child: const Icon(Icons.edit, color: Colors.white, size: 16),
                    ),
                  ]),
                ),
                PopupMenuItem(
                  value: 'assign_item',
                  child: Row(children: [
                    Text(controller.isServiceModule ? 'assign_service'.tr : 'assign_item'.tr, style: robotoMedium),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(color: Colors.deepOrangeAccent, shape: BoxShape.circle),
                      child: const Icon(Icons.add_circle_outline, color: Colors.white, size: 16),
                    ),
                  ]),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(children: [
                    Text('delete'.tr, style: robotoMedium),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                      child: const Icon(Icons.delete, color: Colors.white, size: 16),
                    ),
                  ]),
                ),
              ],
            ),
          ),

        ]),
      ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, CategoryController controller) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.radiusDefault)),
        title: Text('delete'.tr, style: robotoBold),
        content: Text('are_you_sure_to_delete'.tr, style: robotoRegular),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr)),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deleteMyCategory(category.id!);
            },
            child: Text('delete'.tr, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}