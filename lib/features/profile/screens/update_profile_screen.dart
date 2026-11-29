import 'dart:io';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:sixam_mart_store/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_popup_menu_button.dart';
import 'package:sixam_mart_store/common/widgets/stroke_icon_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_icons.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/profile/widgets/setting_widgets.dart';
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/language/controllers/language_controller.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/helper/custom_validator_helper.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/common/widgets/text_field_widget.dart';
import 'package:sixam_mart_store/features/profile/widgets/profile_bg_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/util/styles.dart';

class UpdateProfileScreen extends StatefulWidget {
  const UpdateProfileScreen({super.key});

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {
  final FocusNode _firstNameFocus = FocusNode();
  final FocusNode _lastNameFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  bool _isOwner = false;
  String? _countryDialCode;
  bool _isPhoneLoading = true;

  @override
  void initState() {
    super.initState();

    if(Get.find<ProfileController>().profileModel == null) {
      Get.find<ProfileController>().getProfile();
    }
    _isOwner = Get.find<AuthController>().getUserType() == 'owner';
    _countryDialCode = CountryCode.fromCountryCode(Get.find<SplashController>().configModel!.country!).dialCode;
  }

  void _splitPhoneNumber(String number) async {
    _isPhoneLoading = true;
    try{
      PhoneValid phoneNumber = await CustomValidatorHelper.isPhoneValid(number);
      _phoneController.text = phoneNumber.phone.replaceFirst('+${phoneNumber.countryCode}', '');
      _countryDialCode = '+${phoneNumber.countryCode}';
    }catch(_) {}
    setState(() {
      _isPhoneLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final List<MenuItem> items = [
      MenuItem('delete_account'.tr, Icons.delete_forever_rounded, 1, Colors.red),
    ];
    return Scaffold(
      backgroundColor: t.page,
      body: GetBuilder<ProfileController>(builder: (profileController) {

        if(profileController.profileModel != null && _phoneController.text.isEmpty && _isPhoneLoading) {
          if(profileController.profileModel?.phone != null && profileController.profileModel!.phone!.isNotEmpty){
            _splitPhoneNumber(profileController.profileModel!.phone!);
          }
        }

        if(profileController.profileModel != null && _emailController.text.isEmpty) {
          _firstNameController.text = profileController.profileModel!.fName ?? '';
          _lastNameController.text = profileController.profileModel!.lName ?? '';
          _phoneController.text = profileController.profileModel!.phone ?? '';
          _emailController.text = profileController.profileModel!.email ?? '';
        }

        return profileController.profileModel != null ? ProfileBgWidget(
          backButton: true,

          /// the photo: tap it (or the little camera) to change it
          circularImage: Center(child: GestureDetector(
            onTap: () => profileController.pickImage(),
            child: Stack(clipBehavior: Clip.none, children: [

              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: t.page, shape: BoxShape.circle,
                  boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 14, offset: Offset(0, 6))],
                ),
                child: ClipOval(child: profileController.pickedFile != null ? GetPlatform.isWeb ? Image.network(
                  profileController.pickedFile!.path, width: 104, height: 104, fit: BoxFit.cover) : Image.file(
                  File(profileController.pickedFile!.path), width: 104, height: 104, fit: BoxFit.cover) : FadeInImage.assetNetwork(
                    placeholder: Images.placeholder,
                    image: '${profileController.profileModel!.imageFullUrl}',
                    height: 104, width: 104, fit: BoxFit.cover,
                    imageErrorBuilder: (c, o, s) => Image.asset(Images.placeholder, height: 104, width: 104, fit: BoxFit.cover),
                )),
              ),

              Positioned(
                bottom: 2, right: 2,
                child: Container(
                  height: 36, width: 36,
                  decoration: BoxDecoration(
                    color: t.brand, shape: BoxShape.circle, border: Border.all(color: t.page, width: 3),
                    boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 3))],
                  ),
                  child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 17),
                ),
              ),

            ]),
          )),

          menuButton: CustomPopupMenuButton(
            items: items,
            onSelected: (int value) {
              if(value == 1) {
                Get.dialog(ConfirmationDialogWidget(icon: Images.warning, title: 'are_you_sure_to_delete_account'.tr,
                    description: 'it_will_remove_your_all_information'.tr, isLogOut: true,
                    onYesPressed: () => profileController.deleteVendor()),
                  useSafeArea: false,
                );
              }
            },
            child: Container(
              height: 40, width: 40,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.18)),
              child: const Icon(Icons.more_vert_rounded, color: Colors.white, size: 22),
            ),
          ),

          mainWidget: Column(children: [

            Expanded(child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [

                  /// the details
                  Container(
                    decoration: BoxDecoration(
                      color: t.card, borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
                    ),
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                      Row(children: [
                        Container(
                          height: 36, width: 36,
                          decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(11), border: Border.all(color: t.tileBorder)),
                          child: Center(child: StrokeIconWidget(ProfileIcons.user, size: 19, color: t.brandDark, strokeWidth: 2.1)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text('basic_information'.tr, style: robotoBold.copyWith(fontSize: 16.5, color: t.text))),
                      ]),
                      const SizedBox(height: 24),

                      TextFieldWidget(
                        hintText: 'first_name'.tr,
                        labelText: 'first_name'.tr,
                        controller: _firstNameController,
                        focusNode: _firstNameFocus,
                        nextFocus: _lastNameFocus,
                        inputType: TextInputType.name,
                        capitalization: TextCapitalization.words,
                        required: true,
                        showLabelText: true,
                        showTitle: false,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeLarge),

                      TextFieldWidget(
                        hintText: 'last_name'.tr,
                        labelText: 'last_name'.tr,
                        controller: _lastNameController,
                        focusNode: _lastNameFocus,
                        nextFocus: _phoneFocus,
                        inputType: TextInputType.name,
                        capitalization: TextCapitalization.words,
                        required: true,
                        showLabelText: true,
                        showTitle: false,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeLarge),

                      TextFieldWidget(
                        hintText: 'phone'.tr,
                        labelText: 'phone'.tr,
                        controller: _phoneController,
                        focusNode: _phoneFocus,
                        inputType: TextInputType.phone,
                        inputAction: TextInputAction.done,
                        required: true,
                        showLabelText: true,
                        showTitle: false,
                        isPhone: true,
                        onCountryChanged: (CountryCode countryCode) => _countryDialCode = countryCode.dialCode,
                        countryDialCode: _countryDialCode ?? Get.find<LocalizationController>().locale.countryCode,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeLarge),

                      /// the e-mail is shown but cannot be changed: a quiet, locked box with a short explanation
                      Stack(clipBehavior: Clip.none, children: [
                        Container(
                          height: 50, width: double.infinity,
                          decoration: BoxDecoration(
                            color: t.neutralTileBg,
                            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                            border: Border.all(color: t.neutralTileBorder, width: 1),
                          ),
                          padding: const EdgeInsets.only(left: 18, right: 14),
                          child: Row(children: [
                            Expanded(child: Text(
                              _emailController.text, maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: robotoRegular.copyWith(color: t.textMuted, fontSize: Dimensions.fontSizeDefault),
                            )),
                            const SizedBox(width: 8),
                            Icon(Icons.lock_outline_rounded, size: 18, color: t.textMuted),
                          ]),
                        ),

                        Positioned(
                          left: 10, top: -10,
                          child: Container(
                            decoration: BoxDecoration(color: t.card),
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: Text('email'.tr, style: robotoRegular.copyWith(color: t.textMuted, fontSize: Dimensions.fontSizeSmall)),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Row(children: [
                          Icon(Icons.info_outline_rounded, size: 14, color: t.textMuted),
                          const SizedBox(width: 6),
                          Expanded(child: Text('email_can_not_be_edited'.tr, style: robotoRegular.copyWith(fontSize: 12, color: t.textMuted))),
                        ]),
                      ),
                    ]),
                  ),

                  if(_isOwner) ...[
                    const SizedBox(height: 22),
                    SettingSectionCard(t: t, title: 'account'.tr, rows: [
                      SettingRow(
                        t: t, icon: ProfileIcons.lock, title: 'change_password'.tr, trailing: SettingChevron(t: t),
                        onTap: () => Get.toNamed(RouteHelper.getResetPasswordRoute('', '', 'password-change')),
                      ),
                    ]),
                  ],
                ],
              ))),
            )),

            /// the Update button waits at the bottom
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: t.card, border: Border(top: BorderSide(color: t.cardBorder)),
                boxShadow: t.dark ? null : const [BoxShadow(color: Color(0x1214201A), blurRadius: 12, offset: Offset(0, -3))],
              ),
              child: SafeArea(
                top: false,
                child: CustomButtonWidget(
                  isLoading: profileController.isLoading,
                  onPressed: () => _updateProfile(profileController),
                  buttonText: 'update'.tr, radius: 14, height: 52,
                ),
              ),
            ),

          ]),
        ) : const Center(child: CircularProgressIndicator());
      }),
    );
  }

  void _updateProfile(ProfileController profileController) async {
    String firstName = _firstNameController.text.trim();
    String lastName = _lastNameController.text.trim();
    String email = _emailController.text.trim();
    String phoneNumber = _phoneController.text.trim();
    String numberWithCountryCode = _countryDialCode! + phoneNumber;
    PhoneValid phoneValid = await CustomValidatorHelper.isPhoneValid(numberWithCountryCode);
    numberWithCountryCode = phoneValid.phone;

    if(!phoneValid.isValid) {
      showCustomSnackBar('invalid_phone_number'.tr);
    } else if (profileController.profileModel!.fName == firstName &&
        profileController.profileModel!.lName == lastName && profileController.profileModel!.phone == phoneNumber &&
        profileController.profileModel!.email == _emailController.text && profileController.pickedFile == null) {
      showCustomSnackBar('change_something_to_update'.tr);
    }else if (firstName.isEmpty) {
      showCustomSnackBar('enter_your_first_name'.tr);
    }else if (lastName.isEmpty) {
      showCustomSnackBar('enter_your_last_name'.tr);
    }else if (email.isEmpty) {
      showCustomSnackBar('enter_email_address'.tr);
    }else if (!GetUtils.isEmail(email)) {
      showCustomSnackBar('enter_a_valid_email_address'.tr);
    }else if (phoneNumber.isEmpty) {
      showCustomSnackBar('enter_phone_number'.tr);
    }/*else if (phoneNumber.length < 6) {
      showCustomSnackBar('enter_a_valid_phone_number'.tr);
    } */else {
      ProfileModel updatedUser = ProfileModel(fName: firstName, lName: lastName, email: email, phone: numberWithCountryCode);
      await profileController.updateUserInfo(updatedUser, Get.find<AuthController>().getUserToken());
    }
  }
}
