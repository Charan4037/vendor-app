import 'package:permission_handler/permission_handler.dart';
import 'package:sixam_mart_store/common/widgets/custom_bottom_sheet_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/common/controllers/theme_controller.dart';
import 'package:sixam_mart_store/features/profile/widgets/notification_status_change_bottom_sheet.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/app_constants.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_icons.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/profile/widgets/profile_bg_widget.dart';
import 'package:sixam_mart_store/features/profile/widgets/setting_widgets.dart';
import 'package:sixam_mart_store/features/profile/widgets/profile_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late bool _isOwner;

  @override
  void initState() {
    super.initState();

    Get.find<ProfileController>().getProfile();
    _isOwner = Get.find<AuthController>().getUserType() == 'owner';
  }

  void checkBatteryPermission() async {
    Future.delayed(const Duration(milliseconds: 400), () async {
      if(await Permission.ignoreBatteryOptimizations.status.isDenied) {
        Get.find<ProfileController>().setBackgroundNotificationActive(false);
      } else {
        Get.find<ProfileController>().setBackgroundNotificationActive(true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      body: GetBuilder<ProfileController>(builder: (profileController) {
        if(profileController.profileModel == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final String name = _isOwner
            ? '${profileController.profileModel!.fName ?? ''} ${profileController.profileModel!.lName ?? ''}'.trim()
            : '${profileController.profileModel!.employeeInfo!.fName ?? ''} ${profileController.profileModel!.employeeInfo!.lName ?? ''}'.trim();
        final String email = (_isOwner ? profileController.profileModel!.email : profileController.profileModel!.employeeInfo!.email) ?? '';
        final bool showOrders = Get.find<ProfileController>().modulePermission!.order!;

        return ProfileBgWidget(
          backButton: true,
          title: 'profile'.tr,
          circularImage: Center(child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: t.page, shape: BoxShape.circle,
              boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 14, offset: Offset(0, 6))],
            ),
            child: ClipOval(child: CustomImageWidget(
              image: _isOwner ? '${profileController.profileModel!.imageFullUrl}' : '${profileController.profileModel!.employeeInfo!.imageFullUrl}',
              height: 104, width: 104, fit: BoxFit.cover,
            )),
          )),
          mainWidget: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Center(child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

                  /// who this is
                  Text(name, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 21, height: 1.2, color: t.text)),
                  if(email.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(email, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 13.5, color: t.textMuted)),
                  ],
                  const SizedBox(height: 18),

                  /// the numbers
                  if((_isOwner) || showOrders) IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    if(_isOwner) ProfileCardWidget(icon: ProfileIcons.calendar, title: 'since_joining'.tr, data: '${profileController.profileModel!.memberSinceDays} ${'days'.tr}'),
                    if(_isOwner && showOrders) const SizedBox(width: 12),
                    if(showOrders) ProfileCardWidget(icon: ProfileIcons.terms, title: 'total_order'.tr, data: profileController.profileModel!.orderCount.toString()),
                  ])),
                  const SizedBox(height: 22),

                  /// how the app behaves
                  SettingSectionCard(t: t, title: 'preferences'.tr, rows: [

                    GetBuilder<ThemeController>(builder: (themeController) {
                      return SettingRow(
                        t: t, icon: ProfileIcons.moon, title: 'dark_mode'.tr,
                        trailing: SettingSwitch(t: t, value: Get.isDarkMode, onChanged: () => Get.find<ThemeController>().toggleTheme()),
                        onTap: () => Get.find<ThemeController>().toggleTheme(),
                      );
                    }),

                    GetBuilder<AuthController>(builder: (authController) {
                      return SettingRow(
                        t: t, icon: ProfileIcons.bell, title: 'system_notification'.tr,
                        trailing: SettingSwitch(t: t, value: authController.notification, onChanged: () => showCustomBottomSheet(child: const NotificationStatusChangeBottomSheet())),
                        onTap: () => showCustomBottomSheet(child: const NotificationStatusChangeBottomSheet()),
                      );
                    }),

                    if(GetPlatform.isAndroid) SettingRow(
                      t: t, icon: ProfileIcons.bellRing, title: 'background_notification'.tr,
                      trailing: SettingSwitch(t: t, value: profileController.backgroundNotification, onChanged: () => showBgNotificationBottomSheet(profileController.backgroundNotification)),
                      onTap: () => showBgNotificationBottomSheet(profileController.backgroundNotification),
                    ),

                  ]),

                  /// the account itself (only the owner can change these)
                  if(_isOwner) ...[
                    const SizedBox(height: 22),
                    SettingSectionCard(t: t, title: 'account'.tr, rows: [

                      SettingRow(
                        t: t, icon: ProfileIcons.lock, title: 'change_password'.tr, trailing: SettingChevron(t: t),
                        onTap: () => Get.toNamed(RouteHelper.getResetPasswordRoute('', '', 'password-change')),
                      ),

                      SettingRow(
                        t: t, icon: ProfileIcons.pencil, title: 'edit_profile'.tr, trailing: SettingChevron(t: t),
                        onTap: () => Get.toNamed(RouteHelper.getUpdateProfileRoute()),
                      ),

                      SettingRow(
                        t: t, icon: ProfileIcons.trash, title: 'delete_account'.tr, danger: true, trailing: SettingChevron(t: t),
                        onTap: () {
                          Get.dialog(ConfirmationDialogWidget(icon: Images.warning, title: 'are_you_sure_to_delete_account'.tr,
                            description: 'it_will_remove_your_all_information'.tr, isLogOut: true,
                            onYesPressed: () => profileController.deleteVendor()),
                            useSafeArea: false,
                          );
                        },
                      ),

                    ]),
                  ],
                  const SizedBox(height: 24),

                  Text('${'version'.tr}: ${AppConstants.appVersion}', textAlign: TextAlign.center, style: robotoMedium.copyWith(fontSize: 12.5, color: t.versionText)),

                ]),
              ),
            )),
          ),
        );
      }),
    );
  }

  void showBgNotificationBottomSheet(bool allow) {
    Get.bottomSheet(Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(Dimensions.radiusExtraLarge), topRight: Radius.circular(Dimensions.radiusExtraLarge)),
      ),
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      child: SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          Container(
            height: 5, width: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
              color: Theme.of(context).disabledColor,
            ),
          ),
          const SizedBox(height: Dimensions.paddingSizeLarge),

          Text(
            '${!allow ? 'allow'.tr : 'disable'.tr} ${AppConstants.appName} ${'to_run_notification_in_background'.tr}',
            textAlign: TextAlign.center,
            style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge),
          ),

          Text(
            allow ? '(${AppConstants.appName} -> Battery -> Select Optimized or any Recommended)' : 'Or (${AppConstants.appName} ->  Battery -> No restriction)',
            textAlign: TextAlign.center,
            style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).primaryColor),
          ),
          const SizedBox(height: Dimensions.paddingSizeLarge),

          _buildInfoText("you_will_be_able_to_get_order_notification_even_if_you_are_not_in_the_app".tr),
          _buildInfoText("${AppConstants.appName} ${!allow ? 'will_run_notification_service_in_the_background_always'.tr : 'will_not_run_notification_service_in_the_background_always'.tr}"),
          _buildInfoText(!allow ? "notification_will_always_send_alert_from_the_background".tr : 'notification_will_not_always_send_alert_from_the_background'.tr),
          const SizedBox(height: 20.0),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("cancel".tr, style: robotoMedium),
              ),
              const SizedBox(width: Dimensions.paddingSizeSmall),

              ElevatedButton(
                onPressed: () async {
                  if(await Permission.ignoreBatteryOptimizations.status.isGranted) {
                    openAppSettings();
                  } else {
                    await Permission.ignoreBatteryOptimizations.request();
                  }
                  Get.back();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
                child: Text(
                  "okay".tr,
                  style: robotoMedium.copyWith(color: Theme.of(context).cardColor),
                ),
              ),
            ],
          ),
        ]),
      ),
    ), isScrollControlled: true).then((value) {
      checkBatteryPermission();
    });
  }

  Widget _buildInfoText(String text) {
    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        color: Theme.of(context).disabledColor.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Text(
        text,
        style: robotoRegular,
      ),
    );
  }

}