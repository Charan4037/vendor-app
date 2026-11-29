import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:marquee/marquee.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/common/widgets/sliver_delegate.dart';
import 'package:sixam_mart_store/common/widgets/stroke_icon_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_icons.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/features/store/widgets/announcement_bottom_sheet_widget.dart';
import 'package:sixam_mart_store/features/store/widgets/store_header_widgets.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

import '../../../common/widgets/item_shimmer_widget.dart';
import '../widgets/filter_popup_widget.dart';
import '../widgets/item_view_widget.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  /// Carried by each sliver rather than by the scroll view around them: a
  /// viewport clips at its own bounds, so a card sitting flush against a padded
  /// viewport edge has its shadow sliced off level with the card.
  static const EdgeInsets _horizontalPadding = EdgeInsets.symmetric(horizontal: 16);

  final ScrollController _scrollController = ScrollController();

  Timer? _coverPhotoTimer;
  bool _showCoverShimmer = true;

  @override
  void initState() {
    super.initState();
    _coverPhotoTimer = Timer(Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showCoverShimmer = false;
        });
      }
    });

    Get.find<ProfileController>().getProfile();
    Get.find<StoreController>().getItemList(offset: '1', type: 'all', search: '', categoryId: 0, willUpdate: false);
  }

  @override
  void dispose() {
    _coverPhotoTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StoreController>(builder: (storeController) {
      return GetBuilder<ProfileController>(builder: (profileController) {
        final theme = Theme.of(context);
        final ProfileTokens t = ProfileTokens.of(context);

        /// Guarded before the unwraps below rather than after them: the profile
        /// is still null on the first frame after a sign in, and `stores` is
        /// null until the account has one attached.
        if (profileController.profileModel == null || profileController.profileModel!.stores == null
            || profileController.modulePermission == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final store = profileController.profileModel!.stores!;
        bool isShowingTrialContent = profileController.profileModel!.subscription != null
            && profileController.profileModel!.subscription!.isTrial == true
            && DateConverterHelper.differenceInDaysIgnoringTime(DateTime.parse(profileController.profileModel!.subscription!.expiryDate!), null) > 0;

        return profileController.modulePermission?.myShop == true ? Scaffold(
          backgroundColor: t.page,

          appBar: CustomAppBarWidget(title: 'my_shop'.tr, isBackButtonExist: false),

          floatingActionButton: storeController.isFabVisible && (storeController.tabIndex == 0 && profileController.modulePermission?.item == true) ? Padding(
            padding: EdgeInsets.only(bottom: isShowingTrialContent ? 100 : 0),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), spreadRadius: 1, blurRadius: 8, offset: const Offset(0, 4))],
              ),
              child: FloatingActionButton(
                heroTag: 'store_fab',
                onPressed: () {
                  if(Get.find<ProfileController>().profileModel!.stores!.itemSection!) {
                    Get.toNamed(RouteHelper.getAddItemRoute(null));
                  }else {
                    showCustomSnackBar('this_feature_is_blocked_by_admin'.tr);
                  }
                },
                backgroundColor: t.brand,
                child: const Icon(Icons.add, color: Colors.white, size: 30),
              ),
            ),
          ) : const SizedBox(),

          body: RefreshIndicator(
              onRefresh: () async {
                _coverPhotoTimer?.cancel();
                setState(() {
                  _showCoverShimmer = true;
                });
                _coverPhotoTimer = Timer(Duration(seconds: 3), () {
                  if (mounted) {
                    setState(() {
                      _showCoverShimmer = false;
                    });
                  }
                });
                await Get.find<ProfileController>().getProfile();
                await Get.find<StoreController>().getItemList(offset: '1', type: 'all', search: '', categoryId: 0, willUpdate: false);
              },
            /// No padding wrapper around the scroll view: every sliver already
            /// carries its own inset, and the list ends where its last card ends.
            child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                controller: _scrollController,
                slivers: [

                  /// Store Info Section
                  SliverPadding(padding: _horizontalPadding, sliver: SliverToBoxAdapter(child: Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: t.card, borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
                      ),
                      child: Column(children: [

                        /// Cover image, with the logo sitting on its lower edge
                        Stack(clipBehavior: Clip.none, children: [
                          /// Never collapses to zero height: the logo below is a
                          /// `Positioned` child of this Stack, so an empty cover
                          /// would drag it out of the card and over the details row.
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(19)),
                            child: (store.coverPhotoFullUrl ?? '').isNotEmpty ?
                              CustomImageWidget(
                                fit: BoxFit.cover,
                                placeholder: Images.restaurantCover,
                                image: '${store.coverPhotoFullUrl}',
                                width: double.infinity,
                                height: 110
                              ) : _showCoverShimmer ? Shimmer(
                                color: theme.disabledColor,
                                colorOpacity: 0.4,
                                child: SizedBox(height: 110, width: double.infinity),
                            ) : Image.asset(Images.restaurantCover, height: 110, width: double.infinity, fit: BoxFit.cover),
                          ),

                          /// Soft dark fade at the bottom of the photo, and the open / closed pill on top of it.
                          Positioned.fill(child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(19)),
                            child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
                              begin: Alignment.topCenter, end: Alignment.bottomCenter,
                              colors: [Colors.black.withValues(alpha: 0.28), Colors.transparent, Colors.black.withValues(alpha: 0.18)],
                              stops: const [0, 0.5, 1],
                            ))),
                          )),
                          Positioned(top: 12, left: 14, child: StoreStatusPill(open: store.active ?? true)),

                          Positioned(bottom: -34, left: 16,
                            child: Container(
                              height: 68, width: 68,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: t.card,
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.14), blurRadius: 10, offset: const Offset(0, 4))],
                              ),
                              child: ClipRRect(borderRadius: BorderRadius.circular(15),
                                child: (store.logoFullUrl ?? '').isNotEmpty
                                    ? CustomImageWidget(image: '${store.logoFullUrl}', height: 62, width: 62, fit: BoxFit.cover)
                                : _showCoverShimmer ? Shimmer(color: theme.disabledColor, colorOpacity: 0.4, child: SizedBox(height: 62, width: 62))
                                : Image.asset(Images.placeholder, height: 62, width: 62, fit: BoxFit.cover),
                              )
                            ),
                          ),

                        ]),

                        /// Store details
                        store.name != null && store.address != null ? Padding(
                          padding: const EdgeInsets.fromLTRB(96, 10, 16, 0),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 40),
                            child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Row(mainAxisSize: MainAxisSize.min, children: [
                                  Flexible(child: Text(store.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
                                    style: robotoBold.copyWith(fontSize: 18, color: t.text))),
                                  const SizedBox(width: 6),

                                  if(store.verifiedSeller ?? false) Image.asset(Images.verifyedBadge, width: 18, height: 18)
                                ]),
                                const SizedBox(height: 2),
                                Text(store.address ?? '', maxLines: 2, overflow: TextOverflow.ellipsis,
                                  style: robotoRegular.copyWith(fontSize: 12.5, color: t.textMuted)),
                              ])),
                              const SizedBox(width: 10),
                              Semantics(
                                button: true, label: 'edit'.tr,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(11),
                                  onTap: () {
                                    if(Get.find<ProfileController>().modulePermission!.myShop!){
                                      Get.toNamed(RouteHelper.getStoreEditRoute(store));
                                    }else{
                                      showCustomSnackBar('access_denied'.tr);
                                    }
                                  },
                                  child: Container(
                                    height: 38, width: 38,
                                    decoration: BoxDecoration(
                                      color: t.tileBg, borderRadius: BorderRadius.circular(11),
                                      border: Border.all(color: t.tileBorder, width: 1.5),
                                    ),
                                    child: Center(child: StrokeIconWidget(ProfileIcons.pencil, size: 17, color: t.brandDark, strokeWidth: 2.1)),
                                  ),
                                ),
                              ),
                            ]),
                          ),
                        ) : _showCoverShimmer ? Padding(
                          padding: const EdgeInsets.fromLTRB(96, 10, 16, 0),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Shimmer(color: theme.disabledColor, colorOpacity: 0.4, child: SizedBox(height: 20, width: double.infinity)),
                                SizedBox(height: 6),
                                Shimmer(color: theme.disabledColor, colorOpacity: 0.4, child: SizedBox(height: 14, width: double.infinity)),
                              ]),
                            ),
                            SizedBox(width: Dimensions.paddingSizeSmall),
                            Shimmer(color: theme.disabledColor, colorOpacity: 0.4, child: SizedBox(height: 38, width: 38)),
                          ]),
                        ) : const SizedBox(height: 40),

                        const SizedBox(height: 14),

                        /// Store Info
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                          child: store.totalItems != null && store.totalOrder != null && store.avgRating != null && store.ratingCount != null ? Row(children: [
                            Expanded(child: StoreStatTile(
                              t: t, label: 'items'.tr, icon: ProfileIcons.bundle, tone: StoreStatTone.green,
                              value: Text((store.totalItems ?? 0).toString(), style: robotoBold.copyWith(fontSize: 24, color: t.text)),
                            )),
                            const SizedBox(width: 10),
                            Expanded(child: StoreStatTile(
                              t: t, label: 'orders'.tr, icon: ProfileIcons.terms, tone: StoreStatTone.blue,
                              value: Text(store.totalOrder.toString(), style: robotoBold.copyWith(fontSize: 24, color: t.text)),
                            )),
                            const SizedBox(width: 10),
                            Expanded(child: StoreStatTile(
                              t: t, label: 'ratings'.tr, icon: ProfileIcons.reviews, tone: StoreStatTone.amber,
                              onTap: () => Get.toNamed(RouteHelper.customerReview),
                              value: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                                Text('${store.avgRating}', style: robotoBold.copyWith(fontSize: 24, color: t.text)),
                                const SizedBox(width: 3),
                                Flexible(child: Padding(
                                  padding: const EdgeInsets.only(bottom: 2),
                                  child: Text('(${store.ratingCount})', maxLines: 1, overflow: TextOverflow.ellipsis,
                                    style: robotoMedium.copyWith(fontSize: 12, color: t.textMuted)),
                                )),
                              ]),
                            )),
                          ]) : _showCoverShimmer ? Row(children: [
                            Expanded(child: Shimmer(color: theme.disabledColor, colorOpacity: 0.4, child: SizedBox(height: 70))),
                            const SizedBox(width: 10),
                            Expanded(child: Shimmer(color: theme.disabledColor, colorOpacity: 0.4, child: SizedBox(height: 70))),
                            const SizedBox(width: 10),
                            Expanded(child: Shimmer(color: theme.disabledColor, colorOpacity: 0.4, child: SizedBox(height: 70))),
                          ]) : const SizedBox.shrink(),
                        ),

                      ]),
                    ),
                  ))),

                  /// Store discount banner
                  if(store.discount != null)
                    SliverPadding(padding: _horizontalPadding, sliver: SliverToBoxAdapter(child: Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: t.tileBg, borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: t.tileBorder),
                        ),
                        child: Row(children: [
                          const SizedBox(width: 12),
                          Image.asset(Images.discountIcon, width: 18, height: 18),
                          const SizedBox(width: 10),
                          Expanded(child: Marquee(
                            text: '${store.discount!.discountType == 'percent' ? '${store.discount!.discount}% '
                              : PriceConverterHelper.convertPrice(store.discount!.discount)} '
                              '${'discount_will_be_applicable_when_order_amount_exceeds_is_more_than'.tr} ${PriceConverterHelper.convertPrice(store.discount!.minPurchase)},'
                              ' ${'max'.tr}: ${PriceConverterHelper.convertPrice(store.discount!.maxDiscount)} ${'discount_is_applicable'.tr}',
                            style: robotoMedium.copyWith(fontSize: 13, color: t.brandDark),
                            scrollAxis: Axis.horizontal,
                            velocity: 40.0,
                            blankSpace: 100.0,
                            pauseAfterRound: const Duration(seconds: 1),
                            startAfter: const Duration(milliseconds: 500),
                            fadingEdgeStartFraction: 0.1,
                            fadingEdgeEndFraction: 0.1,
                          )),
                        ]),
                      ),
                    ))),

                  /// Make Announcement Section
                  SliverPadding(padding: _horizontalPadding, sliver: SliverToBoxAdapter(child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: StoreAnnouncementCard(
                      t: t,
                      onCreate: () => showAnnouncementBottomSheet(announcementStatus: store.isAnnouncementActive!, announcementMessage: store.announcementMessage ?? '', context: context),
                    ),
                  ))),

                  /// Items
                  SliverPersistentHeader(pinned: true, delegate: SliverDelegate(height: 56, child: Container(
                    width: 1170,
                    color: t.page,
                    padding: _horizontalPadding,
                    child: storeController.itemSize != null
                    ? Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                        Text('items'.tr, style: robotoBold.copyWith(fontSize: 18, color: t.text)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: t.tileBorder)),
                          child: Text('${storeController.itemSize}', style: robotoBold.copyWith(fontSize: 12.5, color: t.brandDark)),
                        ),
                        Spacer(),
                        store.module?.moduleType == 'food' ? GestureDetector(onTapDown: (details) {
                            showFilterPopup(
                              context: context,
                              offset: details.globalPosition,
                              selectedType: storeController.type,
                              onSelected: (val) {
                                storeController.setType(val);
                                storeController.getItemList(offset: '1', type: val, search: '', categoryId: storeController.categoryId);
                              },
                            );
                          }, child: Container(
                            height: 38, width: 38,
                            decoration: BoxDecoration(
                              color: t.card, borderRadius: BorderRadius.circular(11),
                              border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
                            ),
                            child: Icon(Icons.filter_list_rounded, size: 20, color: t.neutralIcon),
                          ))
                        : SizedBox.shrink(),
                      ])
                    : Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Shimmer(color: theme.disabledColor, colorOpacity: 0.4, child: SizedBox(width: 86, height: 30)),
                      Shimmer(color: theme.disabledColor, colorOpacity: 0.4, child: SizedBox(width: 32, height: 30)),
                    ]),
                  ))),
                  /// `itemList` is null while the request is in flight and only
                  /// becomes `[]` once the server has actually answered with
                  /// none — so the empty message follows the data rather than a
                  /// timer that can expire mid request.
                  if (storeController.itemList == null)
                    SliverPadding(padding: _horizontalPadding, sliver: SliverToBoxAdapter(child: ItemShimmerWidget(isEnabled: true, hasDivider: false)))
                  else if (storeController.itemList!.isNotEmpty)
                    SliverPadding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 90), sliver: SliverToBoxAdapter(child: profileController.modulePermission?.item == true
                      ? ItemViewWidget(scrollController: _scrollController, type: storeController.type,
                      onVegFilterTap: (String type) {
                        Get.find<StoreController>().getItemList(offset: '1', type: type, search: '', categoryId: 0);
                      },
                    ) : Center(child: Padding(padding: const EdgeInsets.only(top: 100),
                        child: Text('you_have_no_permission_to_access_this_feature'.tr, style: robotoMedium),
                      )),
                    ))
                  else SliverPadding(padding: _horizontalPadding, sliver: SliverToBoxAdapter(child: Center(child: Padding(padding: const EdgeInsets.only(top: 100),
                    child: Text('no_item_available'.tr, style: robotoMedium.copyWith(color: t.textMuted)),
                  ))))
                ],
            ),
          ),
        ) : Scaffold(
          body: Center(child: Text('you_have_no_permission_to_access_this_feature'.tr, style: robotoMedium)),
        );
      });
    });
  }
}
