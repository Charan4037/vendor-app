import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/coupon/controllers/coupon_controller.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/common/models/config_model.dart';
import 'package:sixam_mart_store/features/coupon/domain/models/coupon_body_model.dart';
import 'package:sixam_mart_store/features/store/domain/models/item_model.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/util/app_constants.dart';
import 'package:sixam_mart_store/features/coupon/widgets/offer_ui_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';

import '../../../common/widgets/custom_text_field_widget.dart';

class AddCouponScreen extends StatefulWidget {
  final CouponBodyModel? coupon;
  const AddCouponScreen({super.key, this.coupon});

  @override
  State<AddCouponScreen> createState() => _AddCouponScreenState();
}

class _AddCouponScreenState extends State<AddCouponScreen> with TickerProviderStateMixin {

  final List<TextEditingController> _titleController = [];
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _limitController = TextEditingController();
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _expireDateController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _maxDiscountController = TextEditingController();
  final TextEditingController _minPurchaseController = TextEditingController();

  final List<FocusNode> _titleNode = [];
  final FocusNode _codeNode = FocusNode();
  final FocusNode _limitNode = FocusNode();
  final FocusNode _minNode = FocusNode();
  final FocusNode _discountNode = FocusNode();
  final FocusNode _maxDiscountNode = FocusNode();
  final List<Language>? _languageList = Get.find<SplashController>().configModel!.language;
  TabController? _tabController;
  final List<Tab> _tabs =[];

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: _languageList!.length, vsync: this);
    _tabs.addAll(_languageList.map((lang) => Tab(text: lang.value)));

    if(widget.coupon != null){
      List<Translation> translation = widget.coupon!.translations!;
      for(int index = 0; index<_languageList.length; index++) {
        Translation? languageTranslation = translation.firstWhereOrNull(
          (trans) => trans.locale == _languageList[index].key,
        );
        _titleController.add(TextEditingController(
          text: languageTranslation?.value ?? '',
        ));
        _titleNode.add(FocusNode());
      }
      _codeController.text = widget.coupon!.code!;
      _limitController.text = widget.coupon!.limit != null ? widget.coupon!.limit.toString() : '';
      _startDateController.text = widget.coupon!.startDate.toString();
      _expireDateController.text = widget.coupon!.expireDate.toString();
      _discountController.text = widget.coupon!.discountText;
      _maxDiscountController.text = widget.coupon!.maxDiscountText;
      _minPurchaseController.text = widget.coupon!.minPurchaseText;
      Get.find<CouponController>().setCouponTypeIndex(widget.coupon!.couponType == 'default' ? 0 : 1 , false);
      Get.find<CouponController>().setDiscountTypeIndex(widget.coupon!.discountType == 'percent' ? 0 : 1, false);
    }else{
      for (var language in _languageList) {
        if (kDebugMode) {
          print(language);
        }
        _titleController.add(TextEditingController());
        _titleNode.add(FocusNode());
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    late bool selfDelivery;
    if(Get.find<ProfileController>().profileModel != null && Get.find<ProfileController>().profileModel!.stores != null){
      selfDelivery = Get.find<ProfileController>().profileModel!.stores!.selfDeliverySystem == 1;
    }
    bool isServiceModule = Get.find<SplashController>().moduleType == AppConstants.service;
    bool showCouponType = selfDelivery && !isServiceModule;
    if(!showCouponType){
      Get.find<CouponController>().setCouponTypeIndex(0, false);
    }
    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(title: widget.coupon != null ? 'update_coupon'.tr : 'add_coupon'.tr),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: GetBuilder<CouponController>(
          builder: (couponController) {
            return Column(children: [

              OfferSectionCard(
                title: 'general_info'.tr,
                subtitle: 'general_info_des'.tr,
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
                    hintText: 'coupon_name'.tr,
                    labelText: 'coupon'.tr,
                    controller: _titleController[_tabController!.index],
                    capitalization: TextCapitalization.words,
                    focusNode: _titleNode[_tabController!.index],
                    showTitle: false,
                    required: true,
                  ),

                ]),
              ),
              const SizedBox(height: 14),

              OfferSectionCard(
                title: 'coupon_details'.tr,
                subtitle: 'coupon_details_des'.tr,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                  showCouponType ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(
                      'coupon_type'.tr,
                      style: robotoMedium.copyWith(fontSize: 13, color: t.textMuted),
                    ),
                    const SizedBox(height: 6),

                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: t.neutralTileBorder)),
                      child: DropdownButton<String>(
                        value: couponController.couponTypeIndex == 0 ? 'default' : 'free_delivery',
                        items: <String>['default', 'free_delivery'].map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value.tr, style: robotoRegular.copyWith(fontSize: 16, color: t.text)),
                          );
                        }).toList(),
                        onChanged: (value) {
                          couponController.setCouponTypeIndex(value == 'default' ? 0 : 1, true);
                        },
                        isExpanded: true,
                        underline: const SizedBox(),
                        borderRadius: BorderRadius.circular(14),
                        icon: Icon(Icons.keyboard_arrow_down_rounded, color: t.textMuted),
                      ),
                    ),
                  ])  : const SizedBox(),
                  SizedBox(height: showCouponType ? 14 : 0),

                  CustomTextFieldWidget(
                    hintText: 'code'.tr,
                    labelText: 'code'.tr,
                    showTitle: false,
                    controller: _codeController,
                    focusNode: _codeNode,
                    nextFocus: _limitNode,
                    required: true,
                  ),
                  const SizedBox(height: 14),

                  CustomTextFieldWidget(
                    hintText: 'limit_for_same_user'.tr,
                    labelText: 'limit_for_same_user'.tr,
                    showTitle: false,
                    controller: _limitController,
                    focusNode: _limitNode,
                    nextFocus: _minNode,
                    isAmount: true,
                  ),
                  const SizedBox(height: 14),

                  CustomTextFieldWidget(
                    hintText: 'min_purchase'.tr,
                    labelText: 'min_purchase'.tr,
                    showTitle: false,
                    controller: _minPurchaseController,
                    isAmount: true,
                    focusNode: _minNode,
                    nextFocus: _discountNode,
                  ),
                  const SizedBox(height: 14),

                  couponController.couponTypeIndex == 0 ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: CustomTextFieldWidget(
                        hintText: 'discount'.tr,
                        labelText: 'discount'.tr,
                        showTitle: false,
                        controller: _discountController,
                        isAmount: true,
                        focusNode: _discountNode,
                        nextFocus: _maxDiscountNode,
                        required: true,
                      ),
                    ),
                    const SizedBox(width: 10),

                    Container(
                      width: 88, height: 52,
                      padding: const EdgeInsets.only(left: 14, right: 4),
                      decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: t.neutralTileBorder)),
                      alignment: Alignment.center,
                      child: DropdownButton<String>(
                        value: couponController.discountTypeIndex == 0 ? 'percent' : 'amount',
                        items: <String>['percent', 'amount'].map((String value) {
                          return DropdownMenuItem<String>(value: value, child: Text(value == 'percent' ? '%' : '\$', style: robotoBold.copyWith(fontSize: 16, color: t.text)));
                        }).toList(),
                        onChanged: (value) {
                          couponController.setDiscountTypeIndex(value == 'percent' ? 0 : 1, true);
                        },
                        underline: const SizedBox(),
                        borderRadius: BorderRadius.circular(14),
                        icon: Icon(Icons.keyboard_arrow_down_rounded, color: t.textMuted),
                        isExpanded: true,
                      ),
                    ),
                  ]) : const SizedBox(),

                  couponController.couponTypeIndex == 0 && couponController.discountTypeIndex == 0 ? Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: CustomTextFieldWidget(
                      hintText: 'max_discount'.tr,
                      labelText: 'max_discount'.tr,
                      showTitle: false,
                      controller: _maxDiscountController,
                      isAmount: true,
                      focusNode: _maxDiscountNode,
                      inputAction: TextInputAction.done,
                    ),
                  ) : const SizedBox(),
                ]) ,
              ),
              const SizedBox(height: 14),

              OfferSectionCard(
                title: 'validity_period'.tr,
                subtitle: 'coupon_active_des'.tr,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                  GestureDetector(
                    onTap: () async{
                      DateTime? pickedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2100),
                      );
                      if (pickedDate != null) {
                        String formattedDate = DateConverterHelper.dateTimeForCoupon(pickedDate);
                        setState(() {
                          _startDateController.text = formattedDate;
                        });
                      }
                    },
                    child: CustomTextFieldWidget(
                      controller: _startDateController,
                      hintText: 'start_date'.tr,
                      labelText: 'start_date'.tr,
                      required: true,
                      showTitle: false,
                      isEnabled: false,
                      suffixChild: Icon(Icons.calendar_month_rounded, color: t.brand),
                    ),
                  ),
                  const SizedBox(height: 14),

                  GestureDetector(
                    onTap: () async{
                      DateTime? pickedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2100),
                      );
                      if (pickedDate != null) {
                        String formattedDate = DateConverterHelper.dateTimeForCoupon(pickedDate);
                        setState(() {
                          _expireDateController.text = formattedDate;
                        });
                      }
                    },
                    child: CustomTextFieldWidget(
                      controller: _expireDateController,
                      hintText: 'expire_date'.tr,
                      labelText: 'expire_date'.tr,
                      showTitle: false,
                      isEnabled: false,
                      required: true,
                      suffixChild: Icon(Icons.calendar_month_rounded, color: t.brand),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 20),

              SafeArea(
                child: !couponController.isLoading ? CustomButtonWidget(
                  buttonText: widget.coupon == null ? 'add'.tr : 'update'.tr,
                  onPressed: (){
                    // Check if default language title (index 0) is filled
                    bool defaultTitleEmpty = _titleController[0].text.trim().isEmpty;

                    String code = _codeController.text.trim();
                    String startDate = _startDateController.text.trim();
                    String expireDate = _expireDateController.text.trim();
                    String discount = _discountController.text.trim();
                    if(defaultTitleEmpty){
                      showCustomSnackBar('please_fill_up_your_coupon_title'.tr);
                    }else if(code.isEmpty){
                      showCustomSnackBar('please_fill_up_your_coupon_code'.tr);
                    }else if(startDate.isEmpty){
                      showCustomSnackBar('please_select_your_coupon_start_date'.tr);
                    }else if(expireDate.isEmpty){
                      showCustomSnackBar('please_select_your_coupon_expire_date'.tr);
                    }else if(couponController.couponTypeIndex == 0 && discount.isEmpty){
                      showCustomSnackBar('please_fill_up_your_coupon_discount'.tr);
                    }else if(_limitController.text.trim().isNotEmpty && (int.parse(_limitController.text.trim()) > 100)){
                      showCustomSnackBar('limit_for_same_user_cant_be_more_then_100'.tr);
                    }else {
                      List<Translation> translation = [];
                      for(int index=0; index<_languageList.length; index++) {
                        translation.add(Translation(
                          locale: _languageList[index].key, key: 'title',
                          value: _titleController[index].text.trim().isNotEmpty ? _titleController[index].text.trim()
                              : _titleController[0].text.trim(),
                        ));
                      }
                      if(widget.coupon == null){
                        couponController.addCoupon(title: jsonEncode(translation), code: code, startDate: startDate, expireDate: expireDate,
                          couponType: couponController.couponTypeIndex == 0 ? 'default' : 'free_delivery', discount: discount,
                          discountType: couponController.discountTypeIndex == 0 ? 'percent' : 'amount',
                          limit: _limitController.text.trim().isEmpty ? null : _limitController.text.trim(),
                          maxDiscount: _maxDiscountController.text.trim(), minPurches: _minPurchaseController.text.trim(),
                        );
                      }else{
                        couponController.updateCoupon(couponId: widget.coupon!.id.toString(), title: jsonEncode(translation), code: code, startDate: startDate, expireDate: expireDate,
                          couponType: couponController.couponTypeIndex == 0 ? 'default' : 'free_delivery', discount: discount,
                          discountType: couponController.discountTypeIndex == 0 ? 'percent' : 'amount',
                          limit: _limitController.text.trim().isEmpty ? null : _limitController.text.trim(),
                          maxDiscount: _maxDiscountController.text.trim(), minPurches: _minPurchaseController.text.trim(),
                        );
                      }
                    }
                  },
                ) : const Center(child: CircularProgressIndicator()),
              ),

            ]);
          }
        ),
      ),
    );
  }
}
