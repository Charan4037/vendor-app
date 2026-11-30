import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/coupon/controllers/coupon_controller.dart';
import 'package:sixam_mart_store/features/coupon/widgets/coupon_card_dialogue_widget.dart';
import 'package:sixam_mart_store/features/coupon/widgets/offer_ui_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_loader_widget.dart';
import 'package:sixam_mart_store/features/coupon/screens/add_coupon_screen.dart';

class CouponScreen extends StatefulWidget {
  const CouponScreen({super.key});

  @override
  State<CouponScreen> createState() => _CouponScreenState();
}

class _CouponScreenState extends State<CouponScreen> {
  @override
  void initState() {
    super.initState();
    Get.find<CouponController>().getCouponList();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(title: 'coupon_list'.tr),
      floatingActionButton: OfferAddButton(heroTag: 'coupon_fab', onPressed: () => Get.to(() => const AddCouponScreen())),
      body: RefreshIndicator(
        onRefresh: ()async{
          await Get.find<CouponController>().getCouponList();
        },
        child: GetBuilder<CouponController>(
          builder: (couponController) {
            if(couponController.coupons == null) {
              return const Center(child: CircularProgressIndicator());
            }
            if(couponController.coupons!.isEmpty) {
              return ListView(physics: const AlwaysScrollableScrollPhysics(), children: [
                OfferEmptyState(
                  icon: Icons.local_offer_outlined,
                  text: couponController.loadFailed ? 'Could not load coupons. Pull down to try again.' : 'no_coupon_found'.tr,
                ),
              ]);
            }

            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: couponController.coupons!.length,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              itemBuilder: (context, index){
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _CouponCard(couponController: couponController, index: index),
                );
              },
            );
          }
        ),
      ),

    );
  }
}

/// One coupon of the list: its picture and the code with the discount on top, the dates and the minimum purchase below, and the
/// "more" menu (status / view / edit / delete) in the corner.
class _CouponCard extends StatelessWidget {
  final CouponController couponController;
  final int index;
  const _CouponCard({required this.couponController, required this.index});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final coupon = couponController.coupons![index];
    final bool isActive = coupon.status == 1;

    final String discountText = '${'${coupon.couponType == 'free_delivery' ? 'free_delivery'.tr : coupon.discountType != 'percent' ?
    PriceConverterHelper.convertPrice(double.parse(coupon.discount.toString())) :
    coupon.discountText}'} ${coupon.couponType == 'free_delivery' ? '' : coupon.discountType == 'percent' ? '% ' : ''}'
        '${coupon.couponType == 'free_delivery' ? '' : 'off'.tr}';

    return OfferSurface(
      padding: const EdgeInsets.all(14),
      onTap: () {
        Get.bottomSheet(CouponCardDialogueWidget(couponBody: coupon, index: index), isScrollControlled: true);
      },
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

          OfferIconTile(size: 52, child: Image.asset(coupon.discountType == 'percent' ? Images.fire : Images.cashIcon, height: 28, width: 28)),
          const SizedBox(width: 12),

          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(coupon.code ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 17, height: 1.25, color: t.text)),
            const SizedBox(height: 4),
            Text(
              discountText.trim(), maxLines: 1, overflow: TextOverflow.ellipsis, textDirection: TextDirection.ltr,
              style: robotoBold.copyWith(fontSize: 15, color: t.brandDark),
            ),
            const SizedBox(height: 2),
            Text(
              'on ${Get.find<ProfileController>().profileModel!.stores?.name ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis,
              style: robotoRegular.copyWith(fontSize: 13, color: t.textMuted),
            ),
          ])),
          const SizedBox(width: 8),

          _CouponMenu(couponController: couponController, index: index),

        ]),
        const SizedBox(height: 12),
        Divider(height: 1, thickness: 1, color: t.divider),
        const SizedBox(height: 12),

        Row(children: [
          Icon(Icons.calendar_today_outlined, size: 15, color: t.textMuted),
          const SizedBox(width: 6),
          Expanded(child: Text(
            '${DateConverterHelper.stringToLocalDateOnly(coupon.startDate!)}  - ${DateConverterHelper.stringToLocalDateOnly(coupon.expireDate!)}',
            maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 13, color: t.textSecondary),
          )),
        ]),
        const SizedBox(height: 8),

        Row(children: [
          Icon(Icons.shopping_bag_outlined, size: 15, color: t.textMuted),
          const SizedBox(width: 6),
          Expanded(child: Text(
            '${'min_purchase'.tr} ${PriceConverterHelper.convertPrice(double.parse(coupon.minPurchase.toString()))}',
            maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 13, color: t.textMuted),
          )),
          const SizedBox(width: 8),
          OfferPill(text: (isActive ? 'running' : 'paused').tr, kind: isActive ? OfferPillKind.success : OfferPillKind.warning, dot: true, fontSize: 11.5),
        ]),

      ]),
    );
  }
}

class _CouponMenu extends StatelessWidget {
  final CouponController couponController;
  final int index;
  const _CouponMenu({required this.couponController, required this.index});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton(
      padding: EdgeInsets.zero,
      itemBuilder: (context) {
        bool status = couponController.coupons![index].status == 1 ? true : false;
        return <PopupMenuEntry>[
          PopupMenuItem(value: 'status', child: OfferMenuRow(icon: Icons.toggle_on_outlined, label: 'status'.tr, trailing: OfferMiniSwitch(value: status))),

          PopupMenuItem(value: 'view', child: OfferMenuRow(icon: Icons.remove_red_eye_outlined, label: 'view'.tr)),

          PopupMenuItem(value: 'edit', child: OfferMenuRow(icon: Icons.edit_outlined, label: 'edit'.tr)),

          PopupMenuItem(value: 'delete', child: OfferMenuRow(icon: CupertinoIcons.trash, label: 'delete'.tr, danger: true)),

        ];
      },
      offset: const Offset(0, 46),
      child: const OfferSquareIcon(icon: Icons.more_vert_rounded),
      onSelected: (dynamic value) {
        if(value == 'status'){
          bool status = couponController.coupons![index].status == 1 ? true : false;
          couponController.changeStatus(couponController.coupons![index].id, !status).then((success) {
            if(success){
              Get.find<CouponController>().getCouponList();
            }
          });
        }
        else if(value == 'view') {
          Get.bottomSheet(CouponCardDialogueWidget(couponBody: couponController.coupons![index], index: index), isScrollControlled: true);
        }
        else if(value == 'delete') {
          Get.dialog(ConfirmationDialogWidget(
            icon: Images.warning, title: 'are_you_sure_to_delete'.tr, description: 'you_want_to_delete_this_coupon'.tr,
            onYesPressed: () {
              couponController.deleteCoupon(couponController.coupons![index].id).then((success) {
                if(success){
                  Get.find<CouponController>().getCouponList();
                }
              });
            },
          ), barrierDismissible: false);
        }else{
          Get.dialog(const CustomLoaderWidget());
          couponController.getCouponDetails(couponController.coupons![index].id!).then((couponDetails) {
            Get.back();
            if(couponDetails != null) {
              Get.to(() => AddCouponScreen(coupon: couponDetails));
            }
          });
        }
      }
    );
  }
}
