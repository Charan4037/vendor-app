import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/features/category/controllers/category_controller.dart';
import 'package:sixam_mart_store/features/category/domain/models/assignable_food_model.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/styles.dart';

class AssignMyCategoryScreen extends StatefulWidget {
  final int categoryId;
  final String categoryName;
  const AssignMyCategoryScreen({super.key, required this.categoryId, required this.categoryName});

  static Future<T?> show<T>({required int categoryId, required String categoryName}) {
    return Get.bottomSheet<T>(
      AssignMyCategoryScreen(categoryId: categoryId, categoryName: categoryName),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  State<AssignMyCategoryScreen> createState() => _AssignMyCategoryScreenState();
}

class _AssignMyCategoryScreenState extends State<AssignMyCategoryScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final List<int> _selectedIds = [];
  Timer? _searchDebounce;
  String _lastSearchText = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.find<CategoryController>().getAssignableFoods(offset: '1', categoryId: widget.categoryId, search: _lastSearchText);

      _scrollController.addListener(() {
        final ctrl = Get.find<CategoryController>();
        if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent
            && ctrl.assignableFoodList != null
            && !ctrl.isAssignableFoodLoading) {
          final int pageSize = (ctrl.assignableFoodPageSize! / 25).ceil();
          if (ctrl.assignableFoodOffset < pageSize) {
            ctrl.setAssignableFoodOffset(ctrl.assignableFoodOffset + 1);
            ctrl.showAssignableFoodBottomLoader();
            ctrl.getAssignableFoods(offset: ctrl.assignableFoodOffset.toString(), categoryId: widget.categoryId, search: _lastSearchText);
          }
        }
      });
    });

    _initializeAssignedItems();
  }

  void _initializeAssignedItems() {
    final ctrl = Get.find<CategoryController>();
    if (ctrl.assignableFoodList != null) {
      for (final food in ctrl.assignableFoodList!) {
        if (food.isAssigned == true && !_selectedIds.contains(food.id)) {
          _selectedIds.add(food.id!);
        }
      }
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _searchItem(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      final String search = value.trim();
      if (_lastSearchText == search) return;
      _lastSearchText = search;
      Get.find<CategoryController>().getAssignableFoods(offset: '1', categoryId: widget.categoryId, search: search);
    });
  }

  void _toggleSelection(int id) {
    final ctrl = Get.find<CategoryController>();
    final food = ctrl.assignableFoodList?.firstWhere((f) => f.id == id, orElse: () => AssignableFood());

    if (food?.isAssigned == true) {
      return;
    }

    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _reset() {
    setState(() => _selectedIds.clear());
  }

  Future<void> _save() async {
    if (_selectedIds.isEmpty) {
      final bool isServiceModule = Get.find<CategoryController>().isServiceModule;
      showCustomSnackBar(isServiceModule ? 'please_select_service'.tr : 'please_select_item'.tr, isError: true);
      return;
    }
    final bool success = await Get.find<CategoryController>().assignFoodsToCategory(widget.categoryId, _selectedIds);
    if (success) {
      Get.find<CategoryController>().getMyCategoryList();
      Get.until((route) => route.isFirst || route.settings.name == '/categories');
      showCustomSnackBar('category_updated_successfully'.tr, isError: false);
    } else {
      showCustomSnackBar('failed_to_assign_items'.tr, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    return GetBuilder<CategoryController>(builder: (ctrl) {
        final List<AssignableFood>? foods = ctrl.assignableFoodList;
        if (foods == null) {
          return Center(child: CircularProgressIndicator(color: t.brand));
        }

        return AnimatedPadding(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.92,
            ),
            child: Material(
              color: t.page,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              clipBehavior: Clip.antiAlias,
              child: Column(children: [

                _BottomSheetHeader(title: widget.categoryName),

                Expanded(
                  child: CustomScrollView(
                    controller: _scrollController,
                    slivers: [

                      SliverToBoxAdapter(
                        child: _TopMessagesSection(
                          unassignedCount: ctrl.assignableUnassignedCount ?? 0, uncategorised: foods,
                        ),
                      ),

                     foods.isEmpty ? SliverToBoxAdapter(child: SizedBox.shrink()) : SliverPersistentHeader(
                        pinned: true,
                        delegate: _SearchHeaderDelegate(
                          child: _SearchAndListHeader(
                            controller: _searchController,
                            selectedCount: _selectedIds.length,
                            onChanged: _searchItem,
                          ),
                        ),
                      ),

                      foods.isEmpty ? SliverFillRemaining(
                        hasScrollBody: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(32, 24, 32, 24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                height: 84, width: 84,
                                decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
                                child: Icon(Icons.inventory_2_outlined, size: 38, color: t.brandDark),
                              ),
                              const SizedBox(height: 18),
                              Text(
                                'all_items_assigned_title'.tr,
                                textAlign: TextAlign.center,
                                style: robotoBold.copyWith(fontSize: 17, color: t.text),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'all_items_assigned_subtitle'.tr,
                                textAlign: TextAlign.center,
                                style: robotoRegular.copyWith(fontSize: 13.5, height: 1.4, color: t.textMuted),
                              ),
                            ],
                          ),
                        ),
                      ) : SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              if (index == foods.length) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(t.brand),
                                    ),
                                  ),
                                );
                              }

                              final food = foods[index];
                              final bool userSelected = _selectedIds.contains(food.id);
                              final bool alreadyAssigned = food.isAssigned == true;

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _AssignItemCard(
                                  food: food,
                                  alreadyAssigned: alreadyAssigned,
                                  userSelected: userSelected,
                                  onTap: alreadyAssigned ? null : () => _toggleSelection(food.id!),
                                ),
                              );
                            },
                            childCount: foods.length + (ctrl.isAssignableFoodLoading ? 1 : 0),
                          ),
                        ),
                      ),

                    ],
                  )
                ),

                foods.isEmpty ? SizedBox.shrink() : GetBuilder<CategoryController>(
                  builder: (ctrl) => _BottomActionBar(
                    onReset: _reset,
                    onSave: _save,
                    isSaveLoading: ctrl.isAssignSubmitLoading,
                  ),
                ),

              ]),
            ),
          ),
        );
      }
    );
  }
}

class _BottomSheetHeader extends StatelessWidget {
  final String title;
  const _BottomSheetHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        child: Column(children: [

          Container(
            height: 4,
            width: 40,
            decoration: BoxDecoration(
              color: t.neutralTileBorder,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 12),

          Row(children: [

            const SizedBox(width: 40),

            Expanded(
              child: Text(
                title,
                style: robotoBold.copyWith(fontSize: 19, color: t.text),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            InkWell(
              onTap: () => Get.back(),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 40, width: 40,
                decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.neutralTileBorder)),
                child: Icon(Icons.close_rounded, size: 20, color: t.neutralIcon),
              ),
            ),

          ]),
          const SizedBox(height: 2),

          Text(
            'assign_unassigned_items'.tr,
            style: robotoRegular.copyWith(fontSize: 13.5, color: t.textMuted),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),

        ]),
      ),
    );
  }
}

class _TopMessagesSection extends StatelessWidget {
  final int unassignedCount;
  final List<AssignableFood> uncategorised;
  const _TopMessagesSection({required this.unassignedCount, required this.uncategorised});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final bool isServiceModule = Get.find<CategoryController>().isServiceModule;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(children: [

        _MessageCard(
          icon: Icons.info_outline_rounded,
          iconColor: t.planAccent,
          backgroundColor: t.badgeWarnBg.withValues(alpha: t.dark ? 1 : 0.6),
          borderColor: t.planAccent.withValues(alpha: t.dark ? 0.4 : 0.55),
          child: Text(
            isServiceModule ? 'assign_service_note'.tr : 'assign_category_note'.tr,
            style: robotoMedium.copyWith(fontSize: 13, height: 1.4, color: t.badgeWarnText),
          ),
        ),
        const SizedBox(height: 12),
        if (uncategorised.isNotEmpty && unassignedCount > 0) _MessageCard(
          icon: Icons.warning_amber_rounded,
          iconColor: t.danger,
          backgroundColor: t.danger.withValues(alpha: t.dark ? 0.14 : 0.07),
          borderColor: t.dangerBorder,
          child: RichText(
            text: TextSpan(
              style: robotoRegular.copyWith(fontSize: 13, height: 1.4, color: t.textSecondary),
              children: [
                TextSpan(text: '${'there_are'.tr} '),
                TextSpan(text: '$unassignedCount ${(isServiceModule ? 'services'.tr : 'items'.tr).toLowerCase()}', style: robotoBold.copyWith(fontSize: 13, color: t.text)),
                TextSpan(text: ' ${isServiceModule ? 'unassigned_services_message'.tr : 'unassigned_items_message'.tr}'),
              ],
            ),
          ),
        ),

      ]),
    );
  }
}

class _MessageCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final Color borderColor;
  final Widget child;
  const _MessageCard({required this.icon, required this.iconColor, required this.backgroundColor, required this.borderColor, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Icon(icon, color: iconColor, size: 22),
        const SizedBox(width: 12),

        Expanded(child: child),

      ]),
    );
  }
}

class _SearchHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  const _SearchHeaderDelegate({required this.child});

  @override
  double get minExtent => 118;

  @override
  double get maxExtent => 118;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: ProfileTokens.of(context).page,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _SearchHeaderDelegate oldDelegate) {
    return child != oldDelegate.child;
  }
}

class _SearchAndListHeader extends StatelessWidget {
  final TextEditingController controller;
  final int selectedCount;
  final ValueChanged<String> onChanged;
  const _SearchAndListHeader({required this.controller, required this.selectedCount, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final bool isServiceModule = Get.find<CategoryController>().isServiceModule;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Column(children: [

        TextField(
          controller: controller,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: isServiceModule ? 'search_by_service_name'.tr : 'search_by_item_name'.tr,
            hintStyle: robotoRegular.copyWith(color: Theme.of(context).hintColor),
            prefixIcon: Icon(Icons.search, color: Theme.of(context).hintColor),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            filled: true,
            fillColor: t.card,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: t.neutralTileBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: t.brand, width: 1.6),
            ),
          ),
        ),
        const SizedBox(height: 10),

        Row(children: [

          Expanded(child: Text(isServiceModule ? 'service_list'.tr : 'item_list'.tr, style: robotoBold.copyWith(fontSize: 17, color: t.text))),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: selectedCount > 0 ? t.tileBg : t.neutralTileBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: selectedCount > 0 ? t.tileBorder : t.neutralTileBorder)),
            child: Text('$selectedCount ${'selected'.tr}', style: robotoBold.copyWith(fontSize: 12, color: selectedCount > 0 ? t.brandDark : t.textMuted)),
          ),

        ]),

      ]),
    );
  }
}

class _AssignItemCard extends StatelessWidget {
  final AssignableFood food;
  final bool alreadyAssigned;
  final bool userSelected;
  final VoidCallback? onTap;
  const _AssignItemCard({
    required this.food,
    required this.alreadyAssigned,
    required this.userSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    Color cardColor;
    Color borderColor;
    List<BoxShadow>? shadow;
    IconData checkIcon;
    Color checkColor;

    if (alreadyAssigned) {
      cardColor = t.neutralTileBg;
      borderColor = t.neutralTileBorder;
      shadow = null;
      checkIcon = Icons.check_box_rounded;
      checkColor = t.textMuted;
    } else if (userSelected) {
      cardColor = t.tileBg;
      borderColor = t.brand;
      shadow = null;
      checkIcon = Icons.check_box_rounded;
      checkColor = t.brand;
    } else {
      cardColor = t.card;
      borderColor = t.cardBorder;
      shadow = t.cardShadow;
      checkIcon = Icons.check_box_outline_blank_rounded;
      checkColor = t.chevron;
    }

    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: alreadyAssigned ? SystemMouseCursors.forbidden : SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor, width: userSelected ? 1.5 : 1),
            boxShadow: shadow,
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [

          Opacity(
            opacity: alreadyAssigned ? 0.5 : 1.0,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: food.imageFullUrl != null
                  ? CustomImageWidget(image: food.imageFullUrl!, height: 70, width: 70, fit: BoxFit.cover)
                  : Container(
                      height: 70, width: 70,
                      decoration: BoxDecoration(
                        color: t.neutralTileBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(Icons.shopping_bag_outlined, color: t.textMuted),
                    ),
            ),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              Text(
                'ID #${food.id}',
                style: robotoRegular.copyWith(
                  fontSize: 12.5,
                  color: t.textMuted,
                ),
              ),
              const SizedBox(height: 2),

              Text(
                food.name ?? '',
                style: robotoBold.copyWith(
                  fontSize: 15,
                  color: alreadyAssigned ? t.textMuted : t.text,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),

              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: RichText(
                  maxLines: 1,
                  text: TextSpan(
                    children:[
                      TextSpan(
                      text: '${'price'.tr} : ${PriceConverterHelper.convertPrice(food.price)}',
                      style: robotoMedium.copyWith(
                        fontSize: 13.5,
                        color: alreadyAssigned ? t.textMuted : t.textSecondary,
                      )),
                      food.variationsCount! > 0 ? TextSpan(
                        text: ' |  ${'variation'.tr} : ${food.variationsCount}',
                        style: robotoRegular.copyWith(
                          fontSize: 13.5,
                          color: t.textMuted,
                        )) : const TextSpan(),
                    ],
                  ),
                ),
              ),

            ]),
          ),
          const SizedBox(width: 6),

          Icon(checkIcon, color: checkColor, size: 26),

        ]),
        ),
      ),
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  final VoidCallback onReset;
  final VoidCallback onSave;
  final bool isSaveLoading;
  const _BottomActionBar({required this.onReset, required this.onSave, required this.isSaveLoading});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        Dimensions.paddingSizeDefault,
        Dimensions.paddingSizeSmall,
        Dimensions.paddingSizeDefault,
        MediaQuery.of(context).padding.bottom + Dimensions.paddingSizeSmall,
      ),
      decoration: BoxDecoration(
        color: ProfileTokens.of(context).card,
        border: Border(top: BorderSide(color: ProfileTokens.of(context).cardBorder)),
      ),
      child: Row(children: [

        Expanded(
          child: CustomButtonWidget(
            buttonText: 'reset'.tr,
            transparent: true,
            isBorder: true,
            borderColor: ProfileTokens.of(context).brand,
            height: 50,
            onPressed: onReset,
          ),
        ),
        const SizedBox(width: Dimensions.paddingSizeDefault),

        Expanded(
          child: CustomButtonWidget(
            buttonText: 'save'.tr,
            height: 50,
            isLoading: isSaveLoading,
            onPressed: isSaveLoading ? null : onSave,
          ),
        ),

      ]),
    );
  }
}
