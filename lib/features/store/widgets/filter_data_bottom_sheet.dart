import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/util/styles.dart';

class FilterDataBottomSheet extends StatelessWidget {
  const FilterDataBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<StoreController>(builder: (storeController) {
      return Container(
        width: context.width,
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [

              Center(child: Container(
                height: 4, width: 40,
                decoration: BoxDecoration(color: t.cardBorder, borderRadius: BorderRadius.circular(4)),
              )),
              const SizedBox(height: 18),

              Text('filter_data'.tr, style: robotoBold.copyWith(fontSize: 19, color: t.text)),
              const SizedBox(height: 18),

              Text('foods_type'.tr, style: robotoBold.copyWith(fontSize: 15, color: t.textSecondary)),
              const SizedBox(height: 10),

              ...storeController.itemTypeList.map((type) {
                return FilterButton(
                  title: type == 'all' ? 'all_foods'.tr : type == 'veg' ? 'veg_foods'.tr : 'non_veg_foods'.tr,
                  isSelected: storeController.type == type,
                  onTap: () {
                    storeController.updateSelectedFoodType(type);
                  },
                );
              }),
              const SizedBox(height: 22),

              Row(children: [
                !storeController.isFilterClearLoading ? Expanded(
                  child: AppDialogButton(
                    label: 'clear_filter'.tr,
                    kind: AppDialogButtonKind.quiet,
                    onTap: () {
                      storeController.updateSelectedFoodType('all');
                      storeController.applyFilters(isClearFilter: true);
                    },
                  ),
                ) : const Expanded(child: AppDialogBusy()),
                const SizedBox(width: 12),

                !storeController.isLoading ? Expanded(
                  child: AppDialogButton(
                    label: 'filter'.tr,
                    onTap: () {
                      storeController.applyFilters();
                    },
                  ),
                ) : const Expanded(child: AppDialogBusy()),
              ]),
            ]),
          ),
        ),
      );
    });
  }
}

class FilterButton extends StatelessWidget {
  final String title;
  final bool isSelected;
  final Function onTap;
  const FilterButton({super.key, required this.title, this.isSelected = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => onTap(),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 2, 8, 2),
          decoration: BoxDecoration(
            color: isSelected ? t.tileBg : t.card, borderRadius: BorderRadius.circular(14),
            border: Border.all(color: isSelected ? t.tileBorder : t.cardBorder),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(title, style: (isSelected ? robotoBold : robotoMedium).copyWith(fontSize: 14.5, color: isSelected ? t.brandDark : t.text))),
              RadioGroup(
                groupValue: true,
                onChanged: (bool? value) {
                  onTap();
                },
                child: Radio(value: isSelected),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
