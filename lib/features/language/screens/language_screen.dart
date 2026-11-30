import 'package:sixam_mart_store/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart_store/features/auth/widgets/flow_widgets.dart';
import 'package:sixam_mart_store/features/language/controllers/language_controller.dart';
import 'package:sixam_mart_store/features/language/widgets/language_card_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/app_constants.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LanguageScreen extends StatelessWidget {
  final bool fromMenu;
  const LanguageScreen({super.key, required this.fromMenu});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          Expanded(
            child: GetBuilder<LocalizationController>(
              builder: (localizationController) {
                return ListView.builder(
                  /// the picture and the two lines of text scroll away with the list, so a short phone still shows several languages
                  itemCount: localizationController.languages.length + 1,
                  padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 32, 16, 16),
                  itemBuilder: (context, index) {
                    if(index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                          const Align(alignment: Alignment.center,
                            child: CustomAssetImageWidget(Images.languageBg, height: 190, width: 190, fit: BoxFit.contain),
                          ),
                          const SizedBox(height: 20),

                          Text('choose_your_language'.tr, style: robotoBold.copyWith(fontSize: 24, height: 1.2, color: t.text)),
                          const SizedBox(height: 6),

                          Text(
                            'choose_your_language_to_proceed'.tr,
                            style: robotoRegular.copyWith(fontSize: 14.5, height: 1.4, color: t.textMuted),
                          ),

                        ]),
                      );
                    }
                    return LanguageCardWidget(
                      languageModel: localizationController.languages[index - 1],
                      localizationController: localizationController,
                      index: index - 1,
                    );
                  },
                );
              },
            ),
          ),

          FlowActionBar(
            child: GetBuilder<LocalizationController>(
              builder: (localizationController) {
                return CustomButtonWidget(
                  buttonText: 'next'.tr,
                  onPressed: () {
                    if (localizationController.languages.isNotEmpty && localizationController.selectedLanguageIndex != -1) {
                      localizationController.setLanguage(
                        Locale(
                          AppConstants.languages[localizationController.selectedLanguageIndex].languageCode!,
                          AppConstants.languages[localizationController.selectedLanguageIndex].countryCode,
                        ),
                      );
                      if (fromMenu) {Navigator.pop(context);} else {
                        Get.find<SplashController>().setIntro(false);
                        Get.offNamed(RouteHelper.getSignInRoute());
                      }
                    } else {showCustomSnackBar('select_a_language'.tr);}
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
