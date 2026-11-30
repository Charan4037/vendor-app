import 'package:sixam_mart_store/common/widgets/custom_popup_menu_button.dart';
import 'package:sixam_mart_store/features/addon/controllers/addon_controller.dart';
import 'package:sixam_mart_store/features/addon/widgets/addon_delete_dialog.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/features/store/widgets/store_empty_state_widget.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddonScreen extends StatefulWidget {
  const AddonScreen({super.key});

  @override
  State<AddonScreen> createState() => _AddonScreenState();
}

class _AddonScreenState extends State<AddonScreen> {

  @override
  void initState() {
    super.initState();
    Get.find<AddonController>().getAddonList();
    Get.find<AddonController>().getAddonCategoryList();

    if(Get.find<SplashController>().configModel!.systemTaxType == 'product_wise'){
      Get.find<StoreController>().getVatTaxList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,

      appBar: CustomAppBarWidget(title: 'addons'.tr),

      floatingActionButton: FloatingActionButton(
        heroTag: 'addon_fab',
        backgroundColor: t.brand,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        onPressed: () {
          if(Get.find<ProfileController>().profileModel!.stores!.itemSection!) {
            Get.toNamed(RouteHelper.getAddAddonRoute(null));
          }else {
            showCustomSnackBar('this_feature_is_blocked_by_admin'.tr);
          }
        },
        child: const Icon(Icons.add_rounded, size: 28, color: Colors.white),
      ),

      body: GetBuilder<AddonController>(builder: (addonController) {
        final List<MenuItem> items = [
          MenuItem('edit'.tr, Icons.edit_outlined, 1, t.brand),
          MenuItem('delete'.tr, Icons.delete_outline_rounded, 2, t.danger),
        ];
        return addonController.addonList != null ? addonController.addonList!.isNotEmpty ? RefreshIndicator(
          onRefresh: () async {
            await addonController.getAddonList();
          },
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
            itemCount: addonController.addonList!.length,
            itemBuilder: (context, index) {
              String categoryName = 'no_category'.tr;

              if(addonController.addonCategoryList != null) {
                for(var category in addonController.addonCategoryList!) {
                  if(category.id == addonController.addonList?[index].addonCategoryId) {
                    categoryName = category.name!;
                    break;
                  }
                }
              }
              final bool isFree = !(addonController.addonList![index].price! > 0);

              return Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow),
                child: Row(children: [

                  Container(
                    height: 48, width: 48,
                    decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: t.tileBorder)),
                    child: Icon(Icons.add_circle_outline_rounded, size: 24, color: t.brandDark),
                  ),
                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(
                        addonController.addonList?[index].name ?? '',
                        maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: robotoBold.copyWith(fontSize: 15.5, height: 1.25, color: t.text),
                      ),
                      const SizedBox(height: 3),

                      Text(
                        '${'category'.tr}: $categoryName',
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: robotoRegular.copyWith(fontSize: 13, color: t.textMuted),
                      ),
                      const SizedBox(height: 8),

                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isFree ? t.neutralTileBg : t.tileBg, borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: isFree ? t.neutralTileBorder : t.tileBorder),
                        ),
                        child: Text(
                          isFree ? 'free'.tr : PriceConverterHelper.convertPrice(addonController.addonList![index].price),
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: robotoBold.copyWith(fontSize: 12.5, color: isFree ? t.textMuted : t.brandDark),
                        ),
                      ),

                    ]),
                  ),
                  const SizedBox(width: 8),

                  CustomPopupMenuButton(
                    items: items,
                    onSelected: (int value) {
                      if(value == 1) {
                        Get.toNamed(RouteHelper.getAddAddonRoute(addonController.addonList![index]));
                      }
                      else if(value == 2) {
                        Get.dialog(AddonDeleteDialog(addonID: addonController.addonList![index].id!), barrierDismissible: false);
                      }
                    },
                    child: Container(
                      height: 36, width: 36,
                      decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(11), border: Border.all(color: t.neutralTileBorder)),
                      child: Icon(Icons.more_vert_rounded, size: 20, color: t.neutralIcon),
                    ),
                  ),

                ]),
              );
            },
          ),
        ) : RefreshIndicator(
          onRefresh: () async {
            await addonController.getAddonList();
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [StoreEmptyStateWidget(icon: Icons.add_circle_outline_rounded, text: 'no_addon_found'.tr, topSpace: 90)],
          ),
        ) : const Center(child: CircularProgressIndicator());
      }),
    );
  }
}
