import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/store/domain/models/item_model.dart';
import 'package:sixam_mart_store/features/store/widgets/update_stock_bottom_sheet.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/app_constants.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/common/widgets/not_available_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// One dish / product card: picture with the discount on it, name with the veg mark, rating,
/// price and stock, and a "more" button (stock / edit / delete).
class ItemWidget extends StatelessWidget {
  final Item item;
  final int index;
  final int length;
  final bool inStore;
  final bool isCampaign;
  final bool showMenu;
  const ItemWidget({super.key, required this.item, required this.index,
   required this.length, this.inStore = false, this.isCampaign = false, this.showMenu = true});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final double discount = ((item.storeDiscount == 0 || isCampaign) ? item.discount : item.storeDiscount) ?? 0;
    final String? discountType = (item.storeDiscount == 0 || isCampaign) ? item.discountType : 'percent';
    final bool isAvailable = DateConverterHelper.isAvailable(item.availableTimeStarts, item.availableTimeEnds);
    final bool hasRating = item.avgRating != null && item.avgRating != 0.0;
    final bool hasStock = item.stock != null && item.stock != 0;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Get.toNamed(RouteHelper.getItemDetailsRoute(itemId: item.id!)),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: t.card, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [

          /// Picture
          SizedBox(
            height: 84, width: 84,
            child: Stack(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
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
                    decoration: const BoxDecoration(
                      color: Color(0xFF1F9D55),
                      borderRadius: BorderRadius.horizontal(right: Radius.circular(8)),
                    ),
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

          /// Details
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [

              /// The veg / non-veg mark comes first, on the left of the name.
              Row(children: [
                if(item.veg == 1 || item.veg == 0) ...[
                  Image.asset(item.veg == 1 ? Images.vegIcon : Images.nonVegIcon, width: 14),
                  const SizedBox(width: 6),
                ],
                Flexible(child: Text(
                  item.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: robotoBold.copyWith(fontSize: 16, color: t.text),
                )),
              ]),

              /// Rating and stock share one line, so the card never grows taller than its slot.
              if(hasRating || hasStock) ...[
                const SizedBox(height: 3),
                Row(children: [
                  if(hasRating) ...[
                    Image.asset(Images.starIcon, width: 12),
                    const SizedBox(width: 4),
                    Text(item.avgRating!.toStringAsFixed(1), style: robotoMedium.copyWith(fontSize: 12, color: t.textSecondary)),
                    Text(' (${item.ratingCount})', style: robotoRegular.copyWith(fontSize: 12, color: t.textMuted)),
                    if(hasStock) const SizedBox(width: 8),
                  ],
                  if(hasStock)
                    Flexible(child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                      decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(8)),
                      child: Text(
                        '${'stock'.tr}: ${item.stock}', maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: robotoMedium.copyWith(fontSize: 11, color: t.textSecondary),
                      ),
                    )),
                ]),
              ],
              const SizedBox(height: 6),

              /// Shrinks a little on very narrow screens rather than wrapping.
              FittedBox(
                fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  if(discount > 0) ...[
                    Text(
                      PriceConverterHelper.convertPrice(item.price),
                      style: robotoRegular.copyWith(fontSize: 12, color: t.textMuted, decoration: TextDecoration.lineThrough),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    PriceConverterHelper.convertPrice(item.price, discount: discount, discountType: discountType),
                    style: robotoBold.copyWith(fontSize: 17, color: t.brand),
                  ),
                ]),
              ),

            ]),
          ),

          /// More
          if(showMenu) ...[
            const SizedBox(width: 6),
            PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              color: t.card,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: t.cardBorder)),
              onSelected: _onMenuSelected,
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                if(!Get.find<SplashController>().getStoreModuleConfig().newVariation!)
                  _menuEntry('1', 'stock'.tr, Icons.add_circle_outline_rounded, Colors.indigo, t),
                _menuEntry('2', 'edit'.tr, Icons.edit_outlined, t.brand, t),
                _menuEntry('3', 'delete'.tr, Icons.delete_outline_rounded, t.danger, t),
              ],
              child: Container(
                height: 36, width: 36,
                decoration: BoxDecoration(
                  color: t.neutralTileBg, borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: t.neutralTileBorder),
                ),
                child: Icon(Icons.more_vert_rounded, size: 20, color: t.neutralIcon),
              ),
            ),
          ],

        ]),
      ),
    );
  }

  PopupMenuEntry<String> _menuEntry(String value, String label, IconData icon, Color color, ProfileTokens t) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 12),
        Text(label, style: robotoMedium.copyWith(color: t.text)),
      ]),
    );
  }

  void _onMenuSelected(String result) {
    if(result == '1') {
      Get.bottomSheet(
        UpdateStockBottomSheet(item: item, onSuccess: (bool isSuccess){}),
        backgroundColor: Colors.transparent, isScrollControlled: true,
      );
    } else if(result == '2') {
      if(Get.find<SplashController>().moduleType == AppConstants.service) {
        if(Get.find<ProfileController>().profileModel!.stores!.canManageServiceSetup!) {
          Get.toNamed(RouteHelper.getUpdateServiceRoute(item.id!));
        } else {
          showCustomSnackBar('this_feature_is_blocked_by_admin'.tr);
        }
      } else if(Get.find<ProfileController>().profileModel!.stores!.itemSection!) {
        Get.find<StoreController>().getItemDetails(item.id!).then((itemDetails) {
          if(itemDetails != null){
            Get.toNamed(RouteHelper.getAddItemRoute(itemDetails));
          }
        });
      } else {
        showCustomSnackBar('this_feature_is_blocked_by_admin'.tr);
      }
    } else if(result == '3') {
      if(Get.find<ProfileController>().profileModel!.stores!.itemSection!) {
        Get.dialog(ConfirmationDialogWidget(
          icon: Images.warning, description: 'are_you_sure_want_to_delete_this_product'.tr,
          onYesPressed: () => Get.find<StoreController>().deleteItem(item.id),
        ));
      } else {
        showCustomSnackBar('this_feature_is_blocked_by_admin'.tr);
      }
    }
  }
}
