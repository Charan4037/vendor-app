import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:sixam_mart_store/features/auth/domain/models/module_permission_model.dart';
import 'package:sixam_mart_store/features/bundle_item/controllers/bundle_item_controller.dart';
import 'package:sixam_mart_store/features/menu/domain/models/menu_model.dart';
import 'package:sixam_mart_store/features/menu/helper/menu_action_helper.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_card_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_icons.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_plan_card_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_section_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_top_bar_widget.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/app_constants.dart';

/// The Menu tab, laid out like the "Profile & settings" design: a title bar, the profile card
/// (with the store's open / closed switch), the business plan card, then the Catalog, Operations,
/// Marketing and Account lists, and a quiet Log out at the end.
class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  /// Widest the content gets (centred on tablets and the web build).
  static const double _maxContentWidth = 760;

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: t.dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: t.dark ? Brightness.dark : Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: t.page,
        body: GetBuilder<ProfileController>(builder: (profileController) {
          final Store? store = profileController.profileModel?.stores;
          final ModulePermissionModel? permission = profileController.modulePermission;

          /// The profile is still loading (or failed): nothing to show yet.
          if(store == null || permission == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final List<MenuModel> entries = buildMenu(store, permission);
          List<MenuModel> inGroup(int group) => entries.where((e) => e.group == group && !e.isLogout).toList();
          final List<MenuModel> catalog = inGroup(0);
          final List<MenuModel> marketing = inGroup(1);
          final List<MenuModel> operations = inGroup(2);
          final List<MenuModel> account = inGroup(3);
          final MenuModel? logout = entries.where((e) => e.isLogout).firstOrNull;

          /// A fixed strip the height of the status bar, so the page can never slide underneath
          /// the clock / battery icons while scrolling.
          return Column(children: [
            Container(height: MediaQuery.viewPaddingOf(context).top, width: double.infinity, color: t.page),

            Expanded(child: LayoutBuilder(builder: (context, constraints) {
              final double side = constraints.maxWidth > _maxContentWidth + 32 ? (constraints.maxWidth - _maxContentWidth) / 2 : 16;

              return ListView(
                padding: EdgeInsets.fromLTRB(side, 0, side, 40),
                children: [

                  const ProfileTopBarWidget(),
                  const SizedBox(height: 20),

                  ProfileCardWidget(store: store, canEditStore: permission.storeSetup ?? false),

                  if(permission.businessPlan ?? false) ...[
                    const SizedBox(height: 20),
                    ProfilePlanCardWidget(subtitle: planSubtitle(store, profileController.profileModel?.subscription)),
                  ],

                  if(catalog.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    ProfileSectionWidget(title: 'menu_catalog'.tr, items: catalog),
                  ],
                  if(operations.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    ProfileSectionWidget(title: 'menu_operations'.tr, items: operations),
                  ],
                  if(marketing.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    ProfileSectionWidget(title: 'menu_marketing'.tr, items: marketing),
                  ],
                  if(account.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    ProfileSectionWidget(title: 'menu_account'.tr, items: account, neutral: true),
                  ],

                  if(logout != null) ...[
                    const SizedBox(height: 20),
                    ProfileLogoutWidget(onLogout: () => MenuActionHelper.open(logout)),
                  ],

                ],
              );
            })),
          ]);
        }),
      ),
    );
  }

  /// "Premium · renews 12 Dec 2026" for a subscription store, "Commission based" otherwise.
  @visibleForTesting
  static String planSubtitle(Store store, Subscription? subscription) {
    if(store.storeBusinessModel == 'subscription' && subscription != null) {
      final String name = (subscription.package?.packageName ?? '').trim();
      final DateTime? date = DateTime.tryParse(subscription.expiryDate ?? '');
      final String when = date == null ? '' : (subscription.isCanceled == true ? 'plan_ends_on' : 'plan_renews_on')
          .trParams({'date': DateFormat('dd MMM yyyy').format(date)});
      return [name, when].where((s) => s.isNotEmpty).join(' · ');
    }
    if(store.storeBusinessModel == 'commission') {
      return 'commission_based'.tr;
    }
    return '';
  }

  /// Which entries the vendor sees. The rules are the ones the old menu sheet used.
  @visibleForTesting
  static List<MenuModel> buildMenu(Store store, ModulePermissionModel permission) {
    final List<MenuModel> menuList = [];
    final SplashController splash = Get.find<SplashController>();
    final String? moduleType = store.module?.moduleType;

    void add(int group, String shapes, String title, String route, {bool isBlocked = false, bool isNotSubscribe = false, bool isLanguage = false}) {
      menuList.add(MenuModel(
        icon: '', iconShapes: shapes, title: title.tr, route: route, group: group,
        isBlocked: isBlocked, isNotSubscribe: isNotSubscribe, isLanguage: isLanguage,
      ));
    }

    /// --- Catalog ---
    if(permission.item ?? false) {
      add(0, ProfileIcons.allItems, 'all_items', RouteHelper.getAllItemsRoute(), isBlocked: !(store.itemSection ?? true));
      add(0, ProfileIcons.pending, 'pending_item', RouteHelper.getPendingItemRoute());
    }
    if(permission.category ?? false) {
      add(0, ProfileIcons.categories, 'categories', RouteHelper.getCategoriesRoute());
    }
    if(moduleType == 'food' && (permission.addon ?? false)) {
      add(0, ProfileIcons.addons, 'addons', RouteHelper.getAddonsRoute());
    }

    /// --- Marketing ---
    if(permission.banner ?? false) {
      add(1, ProfileIcons.banner, 'banner', RouteHelper.getBannerListRoute());
    }
    if(permission.advertisementList ?? false) {
      add(1, ProfileIcons.advertisements, 'advertisements', RouteHelper.getAdvertisementListRoute());
    }
    if(permission.campaign ?? false) {
      add(1, ProfileIcons.campaign, 'campaign', RouteHelper.getCampaignRoute());
    }

    /// Happy hour is a discount window over the whole store, which only means
    /// something where customers buy items. Service bookings and rental trips
    /// are priced per booking, so the entry is hidden for those modules.
    final bool supportsOfferCampaigns = moduleType != null && moduleType != 'rental' && moduleType != AppConstants.service;
    if(supportsOfferCampaigns) {
      add(1, ProfileIcons.offer, 'bogo_offer', RouteHelper.getBogoOfferRoute());
      add(1, ProfileIcons.happyHour, 'happy_hour', RouteHelper.getHappyHourRoute());
    }

    // supportedModuleTypes is the structural constraint (a bundle needs per-line
    // pricing, so parcel/rental/ride-share can never have one); the config flags
    // are the admin's separate on/off switch on top of that.
    final bool bundleFeatureEnabled = moduleType != null && BundleItemController.supportedModuleTypes.contains(moduleType)
        && (splash.configModel?.productBundleStatus ?? false)
        && (splash.configModel?.productBundleModuleTypes?.contains(moduleType) ?? false);
    if(bundleFeatureEnabled) {
      add(1, ProfileIcons.bundle, 'bundle_item', RouteHelper.getBundlePackageListRoute());
    }

    if(permission.coupon ?? false) {
      add(1, ProfileIcons.coupon, 'coupon', RouteHelper.getCouponRoute());
    }
    if((permission.reels ?? false) && splash.configModel?.reelsModule?.vendorCanUploadReels == true) {
      add(1, ProfileIcons.reels, 'reels', RouteHelper.getReelsRoute());
    }

    /// --- Operations ---
    final Subscription? subscription = Get.find<ProfileController>().profileModel?.subscription;
    final bool isSubscriptionStore = store.storeBusinessModel == 'subscription';

    if(permission.storeSetup ?? false) {
      add(2, ProfileIcons.setup,
        (splash.configModel?.moduleConfig?.module?.showRestaurantText ?? false) ? 'restaurant_config' : 'store_config',
        RouteHelper.getStoreSettingsRoute(store),
      );
    }

    if((permission.deliveryman ?? false) || (permission.deliverymanList ?? false)) {
      if(store.selfDeliverySystem == 1 && !isSubscriptionStore) {
        add(2, ProfileIcons.delivery, 'delivery_man', RouteHelper.getDeliveryManRoute());
      } else if(store.selfDeliverySystem == 1 && isSubscriptionStore && subscription?.selfDelivery == 1) {
        add(2, ProfileIcons.delivery, 'delivery_man', RouteHelper.getDeliveryManRoute(), isNotSubscribe: subscription?.selfDelivery == 0);
      }
    }

    if(permission.reviews ?? false) {
      add(2, ProfileIcons.reviews, 'reviews', RouteHelper.getCustomerReviewRoute(), isNotSubscribe: isSubscriptionStore && subscription?.review == 0);
    }
    if(permission.chat ?? false) {
      add(2, ProfileIcons.conversations, 'conversation', RouteHelper.getConversationListRoute(), isNotSubscribe: isSubscriptionStore && subscription?.chat == 0);
    }
    if((permission.expenseReport ?? false) || (permission.vatReport ?? false)) {
      add(2, ProfileIcons.reports, 'reports', RouteHelper.getReportsRoute());
    }
    if(((permission.disbursementReport ?? false) || (permission.walletMethod ?? false)) && splash.configModel?.disbursementType == 'automated') {
      add(2, ProfileIcons.disbursement, 'disbursement', RouteHelper.getDisbursementMenuRoute());
    }
    if(moduleType != 'food') {
      add(2, ProfileIcons.lowStock, 'low_stock', RouteHelper.getLowStockRoute());
    }

    /// --- Account ---
    /// The vendor's own details (name, phone, password, photo). The profile card's button edits the
    /// restaurant instead, so this stays reachable here, as it was in the old menu.
    add(3, ProfileIcons.user, 'edit_profile', RouteHelper.getUpdateProfileRoute());
    add(3, ProfileIcons.language, 'language', '', isLanguage: true);
    add(3, ProfileIcons.appSettings, 'settings', RouteHelper.getSettingRoute());
    add(3, ProfileIcons.privacy, 'privacy_policy', RouteHelper.getPrivacyRoute());
    add(3, ProfileIcons.terms, 'terms_condition', RouteHelper.getTermsRoute());

    menuList.add(MenuModel(icon: '', iconShapes: ProfileIcons.logout, title: 'logout'.tr, route: '', isLogout: true, group: 4));

    return menuList;
  }
}
