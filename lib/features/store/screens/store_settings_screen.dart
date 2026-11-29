import 'package:sixam_mart_store/common/widgets/custom_text_field_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_tool_tip_widget.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/common/models/config_model.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart' as profile;
import 'package:sixam_mart_store/helper/data_parser_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/features/store/widgets/daily_time_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/store/widgets/pickup_time_input.dart';
import 'package:sixam_mart_store/features/store/widgets/store_settings_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_icons.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';

import '../../../common/widgets/confirmation_dialog_widget.dart';
import '../../../util/images.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../profile/controllers/profile_controller.dart';

class StoreSettingsScreen extends StatefulWidget {
  final profile.Store store;
  const StoreSettingsScreen({super.key, required this.store});

  @override
  State<StoreSettingsScreen> createState() => _StoreSettingsScreenState();
}

class _StoreSettingsScreenState extends State<StoreSettingsScreen> {

  final TextEditingController _orderAmountController = TextEditingController();
  final TextEditingController _minimumDeliveryFeeController = TextEditingController();
  final TextEditingController _maximumDeliveryFeeController = TextEditingController();
  final TextEditingController _processingTimeController = TextEditingController();
  final TextEditingController _gstController = TextEditingController();
  final TextEditingController _minimumController = TextEditingController();
  final TextEditingController _maximumController = TextEditingController();
  final TextEditingController _deliveryChargePerKmController = TextEditingController();
  final TextEditingController _extraPackagingController = TextEditingController();
  final TextEditingController _minimumStockController = TextEditingController();

  final FocusNode _orderAmountNode = FocusNode();
  final FocusNode _minimumDeliveryFeeNode = FocusNode();
  final FocusNode _maximumDeliveryFeeNode = FocusNode();
  final FocusNode _minimumNode = FocusNode();
  final FocusNode _minimumProcessingTimeNode = FocusNode();
  final FocusNode _deliveryChargePerKmNode = FocusNode();
  final FocusNode _minimumStockNode = FocusNode();
  late profile.Store _store;
  final Module? _module = Get.find<SplashController>().configModel!.moduleConfig!.module;

  // Initial values for reset functionality
  late String _initialMinimumOrder;
  late String _initialMinDeliveryFee;
  late String _initialMaxDeliveryFee;
  late String _initialPerKmCharge;
  late String _initialGstCode;
  late String _initialProcessingTime;
  late String _initialExtraPackaging;
  late String _initialMinimumStock;
  late bool _initialShowLowStockCount;
  late String _initialMinTime;
  late String _initialMaxTime;
  late String? _initialDurationType;
  late bool _initialIsGstEnabled;
  late bool _initialIsStoreVeg;
  late bool _initialIsStoreNonVeg;
  late bool _initialIsExtraPackagingEnabled;
  late bool _initialIsScheduleOrderEnabled;
  late bool _initialIsDeliveryEnabled;
  late bool _initialIsCutleryEnabled;
  late bool _initialIsFreeDeliveryEnabled;
  late bool _initialIsTakeAwayEnabled;
  late bool _initialIsPrescriptionStatusEnable;
  late bool _initialIsHalalEnabled;

  @override
  void initState() {
    super.initState();

    StoreController storeController = Get.find<StoreController>();
    storeController.initStoreData(widget.store);

    _orderAmountController.text = widget.store.minimumOrder.toString();
    _minimumDeliveryFeeController.text = widget.store.minimumShippingCharge.toString();
    _maximumDeliveryFeeController.text = widget.store.maximumShippingCharge != null ? widget.store.maximumShippingCharge.toString() : '';
    _deliveryChargePerKmController.text = widget.store.perKmShippingCharge.toString();
    _gstController.text = widget.store.gstCode!;
    _processingTimeController.text = widget.store.orderPlaceToScheduleInterval.toString();
    _extraPackagingController.text = widget.store.extraPackagingAmount.toString();
    _minimumStockController.text = widget.store.minimumStockForWarning?.toString() ?? '';
    if(widget.store.deliveryTime != null && widget.store.deliveryTime!.isNotEmpty) {
      try {
        _minimumController.text = getDeliveryData(widget.store.deliveryTime!, 'min');
        _maximumController.text = getDeliveryData(widget.store.deliveryTime!, 'max');
        storeController.setSelectedDurationInitData(getDeliveryData(widget.store.deliveryTime!, 'type'));
      }catch(_) {
        _minimumController.text = '';
        _maximumController.text = '';
      }
    }
    _store = widget.store;
    print("hala tag :: ${_store.isHalalActive}");

    // Store initial values for reset functionality
    _initialMinimumOrder = _orderAmountController.text;
    _initialMinDeliveryFee = _minimumDeliveryFeeController.text;
    _initialMaxDeliveryFee = _maximumDeliveryFeeController.text;
    _initialPerKmCharge = _deliveryChargePerKmController.text;
    _initialGstCode = _gstController.text;
    _initialProcessingTime = _processingTimeController.text;
    _initialExtraPackaging = _extraPackagingController.text;
    _initialMinimumStock = _minimumStockController.text;
    _initialShowLowStockCount = storeController.showLowStockCount ?? true;
    _initialMinTime = _minimumController.text;
    _initialMaxTime = _maximumController.text;
    _initialDurationType = storeController.selectedDuration;
    _initialIsGstEnabled = storeController.isGstEnabled!;
    _initialIsStoreVeg = storeController.isStoreVeg!;
    _initialIsStoreNonVeg = storeController.isStoreNonVeg!;
    _initialIsExtraPackagingEnabled = storeController.isExtraPackagingEnabled!;
    _initialIsScheduleOrderEnabled = storeController.isScheduleOrderEnabled!;
    _initialIsDeliveryEnabled = storeController.isDeliveryEnabled!;
    _initialIsCutleryEnabled = storeController.isCutleryEnabled!;
    _initialIsFreeDeliveryEnabled = storeController.isFreeDeliveryEnabled!;
    _initialIsTakeAwayEnabled = storeController.isTakeAwayEnabled!;
    _initialIsPrescriptionStatusEnable = storeController.isPrescriptionStatusEnable!;
    _initialIsHalalEnabled = storeController.isHalalEnabled!;
  }

  void resetToInitialData() {
    StoreController storeController = Get.find<StoreController>();
    
    // Reset text controllers
    _orderAmountController.text = _initialMinimumOrder;
    _minimumDeliveryFeeController.text = _initialMinDeliveryFee;
    _maximumDeliveryFeeController.text = _initialMaxDeliveryFee;
    _deliveryChargePerKmController.text = _initialPerKmCharge;
    _gstController.text = _initialGstCode;
    _processingTimeController.text = _initialProcessingTime;
    _extraPackagingController.text = _initialExtraPackaging;
    _minimumStockController.text = _initialMinimumStock;
    _minimumController.text = _initialMinTime;
    _maximumController.text = _initialMaxTime;
    
    // Reset controller toggle states
    storeController.setGstEnabled(_initialIsGstEnabled);
    storeController.setStoreVeg(_initialIsStoreVeg, true);
    storeController.setStoreNonVeg(_initialIsStoreNonVeg, true);
    storeController.setExtraPackagingEnabled(_initialIsExtraPackagingEnabled);
    storeController.setScheduleOrderEnabled(_initialIsScheduleOrderEnabled);
    storeController.setDeliveryEnabled(_initialIsDeliveryEnabled);
    storeController.setCutleryEnabled(_initialIsCutleryEnabled);
    storeController.setFreeDeliveryEnabled(_initialIsFreeDeliveryEnabled);
    storeController.setTakeAwayEnabled(_initialIsTakeAwayEnabled);
    storeController.setPrescriptionStatusEnable(_initialIsPrescriptionStatusEnable);
    storeController.setHalalEnabled(_initialIsHalalEnabled);
    storeController.setShowLowStockCount(_initialShowLowStockCount);
    storeController.setSelectedDuration(_initialDurationType);
    showCustomSnackBar('reset_successful'.tr, isError: false);
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,

      appBar: CustomAppBarWidget(title: _module!.showRestaurantText! ? 'restaurant_configure'.tr : 'store_configure'.tr),

      body: GetBuilder<StoreController>(builder: (storeController) {
        return GetBuilder<ProfileController>(builder: (profileController) {
          return GetBuilder<SplashController>(builder: (splashController) {
              bool isEnableTemporarilyClosed = false;
              ConfigModel? configModel = splashController.configModel;
              bool isFood = widget.store.module!.moduleType! == 'food';
              bool isPharmacy = widget.store.module!.moduleType! == 'pharmacy';
              bool isGrocery = widget.store.module!.moduleType! == 'grocery';

              return Column(children: [

                Expanded(child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    /// Restaurant Availability
                    StoreAvailabilityCard(
                      t: t,
                      title: 'restaurant_availability'.tr,
                      notice: 'restaurant_availability_status_notice'.tr,
                      isOpen: profileController.isStoreActive,
                      canChange: profileController.modulePermission != null && profileController.modulePermission!.storeSetup!,
                      loading: profileController.profileModel == null,
                      onOpenChanged: (bool open) {
                        bool? showRestaurantText = Get.find<SplashController>().configModel!.moduleConfig!.module!.showRestaurantText;
                        isEnableTemporarilyClosed ? Get.dialog(ConfirmationDialogWidget(
                          icon: Images.warning,
                          isOnNoPressedShow: false,
                          onYesButtonText: 'ok'.tr,
                          description: 'you_can_not_close_the_store_because_you_already_have_running_orders'.tr,
                          onYesPressed: () {
                            Get.back();
                          },
                        )) : Get.dialog(ConfirmationDialogWidget(
                          icon: Images.warning,
                          description: open ? showRestaurantText! ? 'are_you_sure_to_open_restaurant'.tr : 'are_you_sure_to_open_store'.tr
                              : showRestaurantText! ? 'are_you_sure_to_close_restaurant'.tr : 'are_you_sure_to_close_store'.tr,
                          onYesPressed: () async {
                            Get.back();
                            profileController.setStoreStatus(open);
                            final bool success = await Get.find<AuthController>().toggleStoreClosedStatus();
                            /// The reloaded profile is the truth; if it is not what was asked for, go back and say so.
                            final bool real = profileController.profileModel?.stores?.active ?? open;
                            profileController.setStoreStatus(real);
                            if(!success || real != open) {
                              showCustomSnackBar('store_status_not_changed'.tr);
                            }
                          },
                        ));
                      },
                    ),
                    const SizedBox(height: 20),
                    /// Order Options
                    ConfigSection(
                      t: t, icon: ProfileIcons.delivery, title: 'order_options'.tr,
                      children: [
                        if(configModel!.scheduleOrder!) ConfigToggleRow(
                          t: t, title: 'schedule_order'.tr, description: 'schedule_order_description'.tr,
                          value: storeController.isScheduleOrderEnabled ?? false,
                          onTap: () => storeController.toggleScheduleOrder(),
                        ),
                        ConfigToggleRow(
                          t: t, title: 'home_delivery'.tr, description: 'home_delivery_description'.tr,
                          value: storeController.isDeliveryEnabled ?? false,
                          onTap: () => storeController.toggleDelivery(),
                        ),
                        ConfigToggleRow(
                          t: t, title: 'take_away'.tr, description: 'take_away_description'.tr,
                          value: storeController.isTakeAwayEnabled ?? false,
                          onTap: () => storeController.toggleTakeAway(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    /// Product labels & Preference
                    if(isFood || isGrocery) ...[
                      ConfigSection(
                        t: t, icon: ProfileIcons.offer, title: 'product_labels_preferences'.tr,
                        children: [
                          ConfigToggleRow(
                            t: t, title: 'halal_tag_status'.tr, description: 'halal_tag_description'.tr,
                            value: storeController.isHalalEnabled ?? false,
                            onTap: () => storeController.toggleHalalTag(),
                          ),
                          if(_module.vegNonVeg! && configModel.toggleVegNonVeg!) ConfigToggleRow(
                            t: t, title: 'veg'.tr, description: 'veg_description'.tr,
                            value: storeController.isStoreVeg ?? false,
                            onTap: () => storeController.toggleStoreVeg(),
                          ),
                          if(_module.vegNonVeg! && configModel.toggleVegNonVeg!) ConfigToggleRow(
                            t: t, title: 'non_veg'.tr, description: 'non_veg_description'.tr,
                            value: storeController.isStoreNonVeg ?? false,
                            onTap: () => storeController.toggleStoreNonVeg(),
                          ),
                          if(isFood) ConfigToggleRow(
                            t: t, title: 'cutlery'.tr, description: 'cutlery_description'.tr,
                            value: storeController.isCutleryEnabled ?? false,
                            onTap: () => storeController.toggleCutlery(),
                          ),
                          if(_store.selfDeliverySystem == 1) ConfigToggleRow(
                            t: t, title: 'free_delivery'.tr,
                            value: storeController.isFreeDeliveryEnabled ?? false,
                            onTap: () => storeController.toggleFreeDelivery(),
                          ),
                          if(isPharmacy && configModel.prescriptionOrderStatus!) ConfigToggleRow(
                            t: t, title: 'prescription_order'.tr,
                            value: storeController.isPrescriptionStatusEnable ?? false,
                            onTap: () => storeController.togglePrescription(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                    /// Pricing & Charges
                    ConfigSection(
                      t: t, icon: ProfileIcons.setup, title: 'pricing_and_charges'.tr,
                      children: [Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(children: [

                        CustomTextFieldWidget(
                          hintText: 'minimum_order_amount'.tr,
                          // labelText: '${'minimum_order_amount'.tr} (${Get.find<SplashController>().configModel!.currencySymbol})',
                          controller: _orderAmountController,
                          focusNode: _orderAmountNode,
                          nextFocus: _store.selfDeliverySystem == 1 ? _deliveryChargePerKmNode : _minimumNode,
                          inputType: TextInputType.number,
                          isAmount: true,
                        ),
                        const SizedBox(height: Dimensions.paddingSizeExtraLarge),

                        PickupTimeInput(
                          minTimeController: _minimumController,
                          maxTimeController: _maximumController,
                        ),
                        SizedBox(height: _store.selfDeliverySystem == 1 ? Dimensions.paddingSizeExtraLarge : 0),

                        _store.selfDeliverySystem == 1 ? Column(children: [

                          CustomTextFieldWidget(
                            hintText: 'delivery_charge_per_unit'.trParams({'unit': splashController.distanceUnit}),
                            labelText: '${'delivery_charge_per_unit'.trParams({'unit': splashController.distanceUnit})} (${configModel.currencySymbol})',
                            controller: _deliveryChargePerKmController,
                            focusNode: _deliveryChargePerKmNode,
                            nextFocus: _minimumDeliveryFeeNode,
                            inputType: TextInputType.number,
                            isAmount: true,
                          ),
                          const SizedBox(height: Dimensions.paddingSizeExtraLarge),

                          CustomTextFieldWidget(
                            hintText: 'minimum_delivery_charge'.tr,
                            labelText: '${'minimum_delivery_charge'.tr} (${Get.find<SplashController>().configModel!.currencySymbol})',
                            controller: _minimumDeliveryFeeController,
                            focusNode: _minimumDeliveryFeeNode,
                            nextFocus: _maximumDeliveryFeeNode,
                            inputType: TextInputType.number,
                            isAmount: true,
                          ),
                          const SizedBox(height: Dimensions.paddingSizeExtraLarge),

                          CustomTextFieldWidget(
                            hintText: 'maximum_delivery_charge'.tr,
                            labelText: '${'maximum_delivery_charge'.tr} (${Get.find<SplashController>().configModel!.currencySymbol})',
                            controller: _maximumDeliveryFeeController,
                            focusNode: _maximumDeliveryFeeNode,
                            inputAction: TextInputAction.done,
                            inputType: TextInputType.number,
                            nextFocus: _minimumNode,
                            isAmount: true,
                          ),

                        ]) : const SizedBox(),
                        SizedBox(height: _module.orderPlaceToScheduleInterval! ? Dimensions.paddingSizeExtraLarge : 0),

                        _module.orderPlaceToScheduleInterval! ? CustomTextFieldWidget(
                          hintText: 'minimum_processing_time'.tr,
                          labelText: 'minimum_processing_time'.tr,
                          controller: _processingTimeController,
                          focusNode: _minimumProcessingTimeNode,
                          nextFocus: _minimumStockNode,
                          inputType: TextInputType.number,
                          isAmount: true,
                        ) : const SizedBox(),

                      ]),
                    )],
                    ),
                    const SizedBox(height: 20),
                    /// Stock Setup
                    if(!_module.showRestaurantText!) ...[
                      ConfigSection(
                        t: t, icon: ProfileIcons.bundle, title: 'stock_setup'.tr,
                        children: [
                          ConfigToggleRow(
                            t: t, title: 'show_low_stock_count'.tr,
                            value: storeController.showLowStockCount ?? false,
                            onTap: () => storeController.toggleShowLowStockCount(),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: CustomTextFieldWidget(
                              hintText: 'minimum_stock_for_warning'.tr,
                              labelText: 'minimum_stock_for_warning'.tr,
                              controller: _minimumStockController,
                              focusNode: _minimumStockNode,
                              inputAction: TextInputAction.done,
                              inputType: TextInputType.number,
                              isNumber: true,
                              suffixChild: Padding(
                                padding: const EdgeInsetsDirectional.only(end: Dimensions.paddingSizeSmall),
                                child: CustomToolTip(
                                  preferredDirection: AxisDirection.up,
                                  message: 'minimum_stock_for_warning_tooltip'.tr,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                    /// Taxes and packaging
                    ConfigSection(
                      t: t, icon: ProfileIcons.terms, title: '${'gst'.tr} & ${'extra_packaging_charge'.tr}',
                      children: [
                        ConfigToggleWithField(
                          t: t, title: 'gst'.tr, description: 'gst_description'.tr,
                          value: storeController.isGstEnabled!,
                          onTap: () => storeController.toggleGst(),
                          field: CustomTextFieldWidget(
                            hintText: 'XXX XXXX XXXX'.tr,
                            labelText: 'gst_number'.tr,
                            controller: _gstController,
                            inputAction: TextInputAction.done,
                            showTitle: false,
                            isEnabled: storeController.isGstEnabled!,
                            hideEnableText: true,
                            isAmount: true,
                          ),
                        ),
                        ConfigToggleWithField(
                          t: t, title: 'extra_packaging_charge'.tr, description: 'extra_packaging_charge_description'.tr,
                          value: storeController.isExtraPackagingEnabled!,
                          onTap: () => storeController.toggleExtraPackaging(),
                          field: CustomTextFieldWidget(
                            hintText: 'eg_18'.tr,
                            labelText: '${'charge_amount'.tr} (${configModel.currencySymbol})',
                            controller: _extraPackagingController,
                            inputAction: TextInputAction.done,
                            isEnabled: storeController.isExtraPackagingEnabled!,
                            hideEnableText: true,
                            isAmount: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    /// Operating hours
                    if(!_module.alwaysOpen!)
                      ConfigSection(
                        t: t, icon: ProfileIcons.pending, title: 'operating_hours'.tr,
                        children: [Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                          child: ListView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            itemCount: 7,
                            itemBuilder: (context, index) {
                              return Column(children: [
                                DailyTimeWidget(weekDay: index, store: _store),

                                index != 6 ? Divider(color: t.divider) : const SizedBox(),
                              ]);
                            },
                          ),
                        )],
                      ),

                  ]),
                )),

                ConfigBottomBar(
                  t: t,
                  reset: CustomButtonWidget(
                    buttonText: 'reset'.tr,
                    color: t.neutralTileBg,
                    textColor: t.text,
                    isBorder: true, borderColor: t.neutralTileBorder,
                    onPressed: () {
                      resetToInitialData();
                    },
                  ),
                  update: CustomButtonWidget(
                        isLoading: storeController.isLoading,
                        onPressed: () async {

                      String minimumOrder = _orderAmountController.text.trim();
                      String deliveryFee = _minimumDeliveryFeeController.text.trim();
                      String minimum = _minimumController.text.trim();
                      String maximum = _maximumController.text.trim();
                      String processingTime = _processingTimeController.text.trim();
                      String deliveryChargePerKm = _deliveryChargePerKmController.text.trim();
                      String gstCode = _gstController.text.trim();
                      String extraPackagingAmount = _extraPackagingController.text.trim();
                      String maximumFee = _maximumDeliveryFeeController.text.trim();
                      String minimumStockForWarning = _minimumStockController.text.trim();

                      if(minimumOrder.isEmpty) {
                        showCustomSnackBar('enter_minimum_order_amount'.tr);
                      }else if(minimum.isEmpty) {
                        showCustomSnackBar('enter_minimum_delivery_time'.tr);
                      }else if(maximum.isEmpty) {
                        showCustomSnackBar('enter_maximum_delivery_time'.tr);
                      }else if(storeController.selectedDuration == null) {
                        showCustomSnackBar('select_delivery_time_type'.tr);
                      }else if(deliveryChargePerKm.isEmpty) {
                        showCustomSnackBar('enter_delivery_charge_per_unit'.trParams({'unit': Get.find<SplashController>().distanceUnit}));
                      }else if(_store.selfDeliverySystem == 1 && deliveryFee.isEmpty) {
                        showCustomSnackBar('enter_minimum_delivery_charge'.tr);
                      }else if(_store.selfDeliverySystem == 1 && deliveryFee.isEmpty && maximumFee.isNotEmpty) {
                        showCustomSnackBar('enter_minimum_delivery_charge'.tr);
                      }else if(_store.selfDeliverySystem == 1 && maximumFee.isNotEmpty && double.parse(maximumFee) == 0) {
                        showCustomSnackBar('enter_maximum_delivery_charge_more_than_0'.tr);
                      }else if(_store.selfDeliverySystem == 1 && deliveryFee.isNotEmpty && maximumFee.isNotEmpty && double.parse(maximumFee) != 0 && (double.parse(deliveryFee) >= double.parse(maximumFee))) {
                        showCustomSnackBar('minimum_charge_can_not_be_more_then_maximum_charge'.tr);
                      }else if(_module.orderPlaceToScheduleInterval! && processingTime.isEmpty) {
                        showCustomSnackBar('enter_minimum_processing_time'.tr);
                      }else if((_module.vegNonVeg! && Get.find<SplashController>().configModel!.toggleVegNonVeg!) &&
                          !storeController.isStoreVeg! && !storeController.isStoreNonVeg!){
                        showCustomSnackBar('select_at_least_one_item_type'.tr);
                      }else if(_module.orderPlaceToScheduleInterval! && processingTime.isEmpty) {
                        showCustomSnackBar('enter_minimum_processing_time'.tr);
                      }else if(storeController.isGstEnabled! && gstCode.isEmpty) {
                        showCustomSnackBar('enter_gst_code'.tr);
                      } else if(storeController.isExtraPackagingEnabled! && extraPackagingAmount.isEmpty) {
                        showCustomSnackBar('enter_extra_packaging_amount_more_than_0'.tr);
                      }else if(storeController.isExtraPackagingEnabled! && extraPackagingAmount.isNotEmpty && double.parse(extraPackagingAmount) == 0) {
                        showCustomSnackBar('enter_extra_packaging_amount_more_than_0'.tr);
                      }else {
                        _store.minimumOrder = minimumOrder.isNotEmpty ? double.parse(minimumOrder) : 0;
                        _store.gstStatus = storeController.isGstEnabled;
                        _store.gstCode = gstCode;
                        _store.orderPlaceToScheduleInterval = _module.orderPlaceToScheduleInterval! ? double.parse(_processingTimeController.text).toInt() : 0;
                        _store.minimumShippingCharge = deliveryFee.isNotEmpty ? double.parse(deliveryFee) : null;
                        _store.maximumShippingCharge = maximumFee.isNotEmpty ? double.parse(maximumFee) : null;
                        _store.perKmShippingCharge = deliveryChargePerKm.isNotEmpty ? double.parse(deliveryChargePerKm) : 0;
                        _store.veg = (_module.vegNonVeg! && storeController.isStoreVeg!) ? 1 : 0;
                        _store.nonVeg = (!_module.vegNonVeg! || storeController.isStoreNonVeg!) ? 1 : 0;
                        _store.isHalalActive = storeController.isHalalEnabled;
                        _store.extraPackagingStatus = storeController.isExtraPackagingEnabled;
                        _store.extraPackagingAmount = extraPackagingAmount.isNotEmpty ? DataParserHelper.parseDouble(extraPackagingAmount) : 0;
                        _store.scheduleOrder = storeController.isScheduleOrderEnabled;
                        _store.delivery = storeController.isDeliveryEnabled;
                        _store.cutlery = storeController.isCutleryEnabled;
                        _store.freeDelivery = storeController.isFreeDeliveryEnabled;
                        _store.takeAway = storeController.isTakeAwayEnabled;
                        _store.prescriptionStatus = storeController.isPrescriptionStatusEnable;
                        _store.showLowStockCount = storeController.showLowStockCount;
                        _store.minimumStockForWarning = int.tryParse(minimumStockForWarning) ?? 0;

                        print('Halal Tag: ${_store.isHalalActive}');
                        await storeController.updateStore(_store, minimum, maximum);
                      }
                    },
                        buttonText: 'update'.tr,
                  ),
                ),

              ]);
            });
          }
        );
      }),
    );
  }

  dynamic getDeliveryData(String deliveryTime, String type) {
    RegExp regExp = RegExp(r'(\d+)-(\d+) (hours|days|min)');
    RegExpMatch? match = regExp.firstMatch(deliveryTime);

    if (match != null) {
      switch (type) {
        case 'min':
          return match.group(1)!;
        case 'max':
          return match.group(2)!;
        case 'type':
          return match.group(3)!;
        default:
          throw ArgumentError('Invalid type requested');
      }
    } else {
      throw const FormatException('Invalid delivery time format');
    }
  }

}
