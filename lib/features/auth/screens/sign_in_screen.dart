import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/auth/widgets/store_registartion_success_bottom_sheet.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/store/widgets/add_item_section_selector_widget.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/rental_module/profile/controllers/taxi_profile_controller.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/helper/validate_check.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_text_field_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {

  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  GlobalKey<FormState>? _formKeyLogin;

  @override
  void initState() {
    super.initState();
    _formKeyLogin = GlobalKey<FormState>();
    _emailController.text = Get.find<AuthController>().getUserNumber();
    _passwordController.text = Get.find<AuthController>().getUserPassword();
    if(Get.find<AuthController>().getUserType() == 'employee'){
      Get.find<AuthController>().changeVendorType(1, isUpdate: false);
    }else{
      Get.find<AuthController>().changeVendorType(0, isUpdate: false);
    }

    _showRegistrationSuccessBottomSheet();
  }

  @override
  void dispose() {
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showRegistrationSuccessBottomSheet() {
    bool canShowBottomSheet = Get.find<AuthController>().getIsStoreRegistrationSharedPref();
    if(canShowBottomSheet){
      Future.delayed(const Duration(seconds: 1), () {
        showModalBottomSheet(
          context: Get.context!, isScrollControlled: true, backgroundColor: Colors.transparent,
          builder: (con) => const StoreRegistrationSuccessBottomSheet(),
        ).then((value) {
          Get.find<AuthController>().saveIsStoreRegistrationSharedPref(false);
          setState(() {});
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final double topInset = MediaQuery.of(context).padding.top;
    final bool storeRegistration = Get.find<SplashController>().configModel != null && Get.find<SplashController>().configModel!.toggleStoreRegistration!;

    return Scaffold(
      backgroundColor: t.page,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Stack(children: [

                /// green header with the logo
                Positioned(
                  top: 0, left: 0, right: 0, height: topInset + 250,
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF135B33), Color(0xFF2A9849)]),
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
                      boxShadow: t.dark ? null : const [BoxShadow(color: Color(0x331F7A45), blurRadius: 18, offset: Offset(0, 8))],
                    ),
                    child: Stack(children: [
                      Positioned(top: -50, right: -40, child: Container(height: 170, width: 170, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.08)))),
                      Positioned(bottom: -30, left: -50, child: Container(height: 140, width: 140, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.07)))),
                    ]),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.fromLTRB(20, topInset + 36, 20, 28),
                  child: Column(children: [

                    Image.asset(Images.logoWhite, width: 168),
                    const SizedBox(height: 8),
                    Text('grow_your_food_business'.tr, textAlign: TextAlign.center, style: robotoMedium.copyWith(fontSize: 14.5, color: Colors.white.withValues(alpha: 0.88))),
                    const SizedBox(height: 40),

                    /// the sign in card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
                      decoration: BoxDecoration(
                        color: t.card, borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: t.cardBorder),
                        boxShadow: t.dark ? null : const [BoxShadow(color: Color(0x1F14201A), blurRadius: 28, offset: Offset(0, 12))],
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                        Text('sign_in'.tr, style: robotoBold.copyWith(fontSize: 24, height: 1.2, color: t.text)),
                        const SizedBox(height: 18),

                        GetBuilder<AuthController>(builder: (authController) {
                          return AddItemSectionSelectorWidget(
                            sectionTitles: ['vendor_owner'.tr, 'vendor_employee'.tr],
                            selectedIndex: authController.vendorTypeIndex,
                            onSelect: (int index) => authController.changeVendorType(index),
                          );
                        }),
                        const SizedBox(height: 22),

                        Form(
                          key: _formKeyLogin,
                          child: Column(children: [

                            CustomTextFieldWidget(
                              labelText: 'email'.tr,
                              hintText: 'enter_email'.tr,
                              controller: _emailController,
                              focusNode: _emailFocus,
                              nextFocus: _passwordFocus,
                              inputType: TextInputType.emailAddress,
                              prefixImage: Images.mail,
                              required: true,
                              validator: (value) => ValidateCheck.validateEmail(value),
                            ),
                            const SizedBox(height: 18),

                            CustomTextFieldWidget(
                              labelText: 'password'.tr,
                              hintText: 'minimum_8_characters'.tr,
                              controller: _passwordController,
                              focusNode: _passwordFocus,
                              inputAction: TextInputAction.done,
                              inputType: TextInputType.visiblePassword,
                              prefixIcon: Icons.lock_outline_rounded,
                              iconSize: 24,
                              isPassword: true,
                              required: true,
                              onSubmit: (text) => GetPlatform.isWeb ? _login(Get.find<AuthController>()) : null,
                              validator: (value) => ValidateCheck.validatePassword(value, null),
                            ),

                          ]),
                        ),
                        const SizedBox(height: 10),

                        GetBuilder<AuthController>(builder: (authController) {
                          return Row(children: [

                            Expanded(
                              child: InkWell(
                                onTap: () => authController.toggleRememberMe(),
                                borderRadius: BorderRadius.circular(10),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(children: [
                                    Checkbox(
                                      activeColor: Theme.of(context).primaryColor,
                                      visualDensity: VisualDensity.compact,
                                      value: authController.isActiveRememberMe,
                                      onChanged: (bool? isChecked) => authController.toggleRememberMe(),
                                    ),
                                    Flexible(child: Text('remember_me'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 14, color: t.textSecondary))),
                                  ]),
                                ),
                              ),
                            ),

                            authController.vendorTypeIndex == 1 ? const SizedBox() : Flexible(
                              child: TextButton(
                                onPressed: () => Get.toNamed(RouteHelper.getForgotPassRoute()),
                                child: Text('${'forgot_password'.tr}?', maxLines: 2, textAlign: TextAlign.end, style: robotoBold.copyWith(fontSize: 14, color: t.brand)),
                              ),
                            ),

                          ]);
                        }),
                        const SizedBox(height: 14),

                        GetBuilder<AuthController>(builder: (authController) {
                          return CustomButtonWidget(
                            isLoading: authController.isLoading,
                            buttonText: 'sign_in'.tr,
                            onPressed: () => _login(authController),
                          );
                        }),

                      ]),
                    ),
                    SizedBox(height: storeRegistration ? 18 : 0),

                    /// "New here?": says what joining means and is clearly a button
                    storeRegistration ? Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: t.card, borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: t.tileBorder),
                        boxShadow: t.cardShadow,
                      ),
                      child: Column(children: [

                        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                          Container(
                            height: 48, width: 48,
                            decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(15), border: Border.all(color: t.tileBorder)),
                            child: Icon(Icons.storefront_rounded, size: 26, color: t.brandDark),
                          ),
                          const SizedBox(width: 14),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('new_here'.tr, style: robotoBold.copyWith(fontSize: 16.5, height: 1.2, color: t.text)),
                            const SizedBox(height: 3),
                            Text('register_your_store_and_start_receiving_orders'.tr, style: robotoRegular.copyWith(fontSize: 13.5, height: 1.35, color: t.textMuted)),
                          ])),
                        ]),
                        const SizedBox(height: 14),

                        Semantics(
                          button: true,
                          child: Material(
                            color: t.tileBg, borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => Get.toNamed(RouteHelper.getRestaurantRegistrationRoute()),
                              child: Container(
                                height: 50, alignment: Alignment.center,
                                decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: t.brand, width: 1.4)),
                                child: Row(mainAxisSize: MainAxisSize.min, children: [
                                  Flexible(child: Text('${'join_as'.tr} ${'vendor'.tr}', maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 15.5, color: t.brandDark))),
                                  const SizedBox(width: 8),
                                  Icon(Icons.arrow_forward_rounded, size: 20, color: t.brandDark),
                                ]),
                              ),
                            ),
                          ),
                        ),

                      ]),
                    ) : const SizedBox(),

                  ]),
                ),

              ]),
            ),
          ),
        ),
      ),
    );
  }

  void _login(AuthController authController) async {
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();
    String type = authController.vendorTypeIndex == 0 ? 'owner' : 'employee';

    if(_formKeyLogin!.currentState!.validate()) {
      if (email.isEmpty) {
        showCustomSnackBar('enter_email_address'.tr);
      }else if (!GetUtils.isEmail(email)) {
        showCustomSnackBar('enter_a_valid_email_address'.tr);
      }else if (password.isEmpty) {
        showCustomSnackBar('enter_password'.tr);
      }else if (password.length < 6) {
        showCustomSnackBar('password_should_be'.tr);
      }else {
        authController.login(email, password, type).then((status) async {
          if(status != null){
            if (status.isSuccess) {
              if (authController.isActiveRememberMe) {
                authController.saveUserNumberAndPassword(email, password, type);
              } else {
                authController.clearUserNumberAndPassword();
              }
              authController.getModuleType() == 'rental' ? await Get.find<TaxiProfileController>().getProfile() : await Get.find<ProfileController>().getProfile();
              Get.find<ProfileController>().initTrialWidgetNotShow();
              Get.offAllNamed(RouteHelper.getInitialRoute());
            }else {
              showCustomSnackBar(status.message);
            }
          }
        });
      }
    }
  }
}
