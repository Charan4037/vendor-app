import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/models/config_model.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/features/coupon/widgets/offer_ui_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/features/banner/controllers/banner_controller.dart';
import 'package:sixam_mart_store/features/banner/domain/models/store_banner_list_model.dart';
import 'package:sixam_mart_store/helper/url_validator.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_text_field_widget.dart';
import 'package:sixam_mart_store/features/store/domain/models/item_model.dart';

class AddBannerScreen extends StatefulWidget {
final StoreBannerListModel? storeBannerListModel;
const AddBannerScreen({super.key, this.storeBannerListModel});

  @override
  State<AddBannerScreen> createState() => _AddBannerScreenState();
}

class _AddBannerScreenState extends State<AddBannerScreen> with TickerProviderStateMixin {
  final TextEditingController _urlController = TextEditingController();
  final List<TextEditingController> _titleController = [];

  final List<FocusNode> _titleFocusNode = [];
  final FocusNode _urlFocusNode = FocusNode();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final List<Language>? _languageList = Get.find<SplashController>().configModel!.language;

  TabController? _tabController;
  final List<Tab> _tabs = [];

  late bool _update;
  StoreBannerListModel? _storeBannerListModel;

  @override
  void initState() {
    super.initState();
    Get.find<StoreController>().pickImage(true, true);
    _update = widget.storeBannerListModel != null;
    _storeBannerListModel = widget.storeBannerListModel;

    _tabController = TabController(length: _languageList!.length, vsync: this);
    for (var language in _languageList) {
      _tabs.add(Tab(text: language.value));
    }

    if(_update) {
      List<Translation> translation = _storeBannerListModel!.translations!;
      for(int index = 0; index<_languageList.length; index++) {
        _titleController.add(TextEditingController(
          text: translation.isNotEmpty ? translation[index].value : '',
        ));
        _titleFocusNode.add(FocusNode());
        for (var translation in widget.storeBannerListModel!.translations!) {
          if(_languageList[index].key == translation.locale && translation.key == 'name') {
            _titleController[index] = TextEditingController(text: translation.value);
          }
        }
      }
      _urlController.text = widget.storeBannerListModel!.defaultLink ?? '';
    }else{
      for(int index = 0; index<_languageList.length; index++) {
        _titleController.add(TextEditingController());
        _titleFocusNode.add(FocusNode());
      }
      _storeBannerListModel = StoreBannerListModel();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(title: _update ? 'update_banner'.tr : 'add_banner'.tr),

      body: GetBuilder<BannerController>(builder: (bannerController) {
        return GetBuilder<StoreController>(builder: (storeController) {
          return Column(children: [
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                    OfferSectionCard(
                      title: 'title'.tr, required: true,
                      child: Column(children: [

                        OfferSlidingTabs(
                          labels: _languageList!.map((language) => '${language.value}').toList(),
                          selectedIndex: _tabController!.index,
                          onChanged: (int value) {
                            _tabController!.index = value;
                            setState(() {});
                          },
                        ),
                        const SizedBox(height: 16),

                        CustomTextFieldWidget(
                          hintText: 'enter_title'.tr,
                          showLabelText: false,
                          controller: _titleController[_tabController!.index],
                          capitalization: TextCapitalization.words,
                          focusNode: _titleFocusNode[_tabController!.index],
                          nextFocus: _tabController!.index == _languageList.length-1 ? _urlFocusNode : _titleFocusNode[_tabController!.index+1],
                          showTitle: false,
                          required: true,
                          validator: (value) {
                            if (_tabController!.index == 0 && (value == null || value.trim().isEmpty)) {
                              return 'enter_title'.tr;
                            }
                            return null;
                          },
                        ),

                      ]),
                    ),
                    const SizedBox(height: 14),

                    OfferSectionCard(
                      title: 'redirection_url_link'.tr, required: true,
                      child: CustomTextFieldWidget(
                        hintText: 'enter_url'.tr,
                        showLabelText: false,
                        controller: _urlController,
                        focusNode: _urlFocusNode,
                        inputType: TextInputType.url,
                        inputAction: TextInputAction.done,
                        required: true,
                        prefixIcon: Icons.link_rounded,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'enter_url'.tr;
                          } else if (!UrlValidator.isValidUrl(value.trim())) {
                            return 'enter_valid_url'.tr;
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 14),

                    OfferSectionCard(
                      title: 'upload_banner'.tr, required: true,
                      child: Column(children: [

                        DottedBorder(
                          options: RoundedRectDottedBorderOptions(
                            color: t.dark ? t.tileBorder : t.brand.withValues(alpha: 0.55),
                            strokeWidth: 1.2,
                            dashPattern: const [6, 4],
                            radius: const Radius.circular(16),
                          ),
                          child: Container(
                            height: 140, width: double.infinity,
                            decoration: BoxDecoration(color: t.tileBg.withValues(alpha: t.dark ? 0.5 : 0.45), borderRadius: BorderRadius.circular(16)),
                            child: Stack(children: [

                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: storeController.rawLogo != null ? GetPlatform.isWeb ? Image.network(
                                  storeController.rawLogo!.path, width: double.infinity, height: 140, fit: BoxFit.cover,
                                ) : Image.file(
                                  File(storeController.rawLogo?.path ?? ''), width: double.infinity, height: 140, fit: BoxFit.cover,
                                ) : widget.storeBannerListModel == null ? const SizedBox(width: double.infinity, height: 140) : CustomImageWidget(
                                  image: widget.storeBannerListModel?.imageFullUrl ?? '',
                                  height: 140, width: double.infinity, fit: BoxFit.cover,
                                ),
                              ),

                              Positioned.fill(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () => storeController.pickImage(true, false),
                                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                    if (storeController.rawLogo == null && (widget.storeBannerListModel?.imageFullUrl == null || widget.storeBannerListModel!.imageFullUrl!.isEmpty)) ...[
                                      Container(
                                        height: 46, width: 46,
                                        decoration: BoxDecoration(color: t.card, shape: BoxShape.circle, border: Border.all(color: t.tileBorder)),
                                        child: Icon(Icons.cloud_upload_outlined, color: t.brandDark, size: 24),
                                      ),
                                      const SizedBox(height: 10),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 12),
                                        child: Text(
                                          "drag_drop_file_or_browse_file".tr, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
                                          style: robotoMedium.copyWith(color: t.textSecondary, fontSize: 13),
                                        ),
                                      ),
                                    ],
                                  ]),
                                ),
                              ),

                            ]),
                          ),
                        ),
                        const SizedBox(height: 14),

                        Align(
                          alignment: Alignment.center,
                          child: Text(
                            "banner_images_ration_3:1".tr, textAlign: TextAlign.center,
                            style: robotoBold.copyWith(fontSize: 13, color: t.text),
                          ),
                        ),
                        const SizedBox(height: 4),

                        Align(
                          alignment: Alignment.center,
                          child: Text(
                            "image_format_maximum_size_2mb".tr, textAlign: TextAlign.center,
                            style: robotoRegular.copyWith(fontSize: 12.5, color: t.textMuted),
                          ),
                        ),

                      ]),
                    ),

                  ]),
                ),
              ),
            ),

            Container(
              decoration: BoxDecoration(color: t.card, border: Border(top: BorderSide(color: t.cardBorder))),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: CustomButtonWidget(
                    isLoading: bannerController.isLoading,
                    buttonText: _update ? 'update_banner'.tr : 'add_banner'.tr,
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        if (!_update && storeController.rawLogo == null) {
                          showCustomSnackBar('upload_a_banner'.tr);
                        } else {
                          List<Translation> translations = [];
                          for(int index = 0; index < _languageList.length; index++) {
                            translations.add(Translation(
                              locale: _languageList[index].key, key: 'name',
                              value: _titleController[index].text.trim().isNotEmpty ? _titleController[index].text.trim() : _titleController[0].text.trim(),
                            ));
                          }
                          _storeBannerListModel?.id = _storeBannerListModel?.id;
                          _storeBannerListModel?.translations = [];
                          _storeBannerListModel?.translations!.addAll(translations);
                          _storeBannerListModel?.defaultLink = _urlController.text.trim();
                          if(_update){
                            bannerController.updateBanner(banner: _storeBannerListModel, image: storeController.rawLogo);
                          }else{
                            bannerController.addBanner(banner: _storeBannerListModel, image: storeController.rawLogo!);
                          }
                        }
                      }
                    },
                  ),
                ),
              ),
            ),
          ]);
        });
      }),
    );
  }
}
