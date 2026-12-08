import 'dart:async';
import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:photo_view/photo_view.dart';
import 'package:sixam_mart_store/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/common/widgets/order_widget.dart';
import 'package:sixam_mart_store/features/chat/domain/models/conversation_model.dart';
import 'package:sixam_mart_store/features/notification/domain/models/notification_body_model.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_details_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_store/features/order/helper/eta_helper.dart';
import 'package:sixam_mart_store/features/order/helper/order_countdown.dart';
import 'package:sixam_mart_store/features/order/helper/order_status_actions.dart';
import 'package:sixam_mart_store/features/order/screens/invoice_print_screen.dart';
import 'package:sixam_mart_store/features/order/widgets/amount_input_dialogue_widget.dart';
import 'package:sixam_mart_store/features/order/widgets/bogo_order_item_widget.dart';
import 'package:sixam_mart_store/features/order/widgets/bundle_order_item_widget.dart';
import 'package:sixam_mart_store/features/order/widgets/camera_button_sheet_widget.dart';
import 'package:sixam_mart_store/features/order/widgets/cancellation_dialogue_widget.dart';
import 'package:sixam_mart_store/features/order/widgets/collect_money_delivery_sheet_widget.dart';
import 'package:sixam_mart_store/features/order/widgets/dialogue_image_widget.dart';
import 'package:sixam_mart_store/features/order/widgets/edit_history_log_bottom_sheet_widget.dart';
import 'package:sixam_mart_store/features/order/widgets/order_card_tokens.dart';
import 'package:sixam_mart_store/features/order/widgets/order_details_widgets.dart';
import 'package:sixam_mart_store/features/order/widgets/order_item_widget.dart';
import 'package:sixam_mart_store/features/order/widgets/order_swipe_button_widget.dart';
import 'package:sixam_mart_store/features/order/widgets/verify_delivery_sheet_widget.dart';
import 'package:sixam_mart_store/features/order_edit/controllers/order_edit_controller.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/app_constants.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:url_launcher/url_launcher_string.dart';

class OrderDetailsScreen extends StatefulWidget {
  final int orderId;
  final bool isRunningOrder;
  final bool fromNotification;
  const OrderDetailsScreen({super.key, required this.orderId, required this.isRunningOrder, this.fromNotification = false});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> with WidgetsBindingObserver {
  Timer? _timer;
  bool selfDelivery = false;
  bool _isExpanded = true;
  bool _isViewMore = false;

  Future<void> loadData() async {

    if(Get.find<ProfileController>().profileModel == null) {
      Get.find<ProfileController>().getProfile();
    }
    Get.find<OrderController>().pickPrescriptionImage(isRemove: true, isCamera: false);
    await Get.find<OrderController>().getOrderDetails(widget.orderId); ///order

    Get.find<OrderController>().getOrderItemsDetails(widget.orderId); ///order details

    if(Get.find<OrderController>().showDeliveryImageField){
      Get.find<OrderController>().changeDeliveryImageStatus(isUpdate: false);
    }

    _startApiCalling();
  }

  void _startApiCalling() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 10), (timer) {
      Get.find<OrderController>().getOrderDetails(widget.orderId);
    });
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);
    Get.find<OrderController>().clearPreviousData();
    loadData();
  }

  @override
  void didChangeAppLifecycleState(final AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startApiCalling();
    }else if(state == AppLifecycleState.paused){
      _timer?.cancel();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    _timer?.cancel();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stores = Get.find<ProfileController>().profileModel?.stores;
    bool? cancelPermission = Get.find<SplashController>().configModel!.canceledByStore;
    final OrderCardColors c = OrderCardColors.of(context);

    if(Get.find<ProfileController>().profileModel != null) {
      selfDelivery = Get.find<ProfileController>().profileModel!.stores!.selfDeliverySystem == 1;
    }

    return PopScope(
      canPop: Navigator.canPop(context),
      onPopInvokedWithResult: (didPop, result) async{
        if(widget.fromNotification && !didPop) {
          Get.offAllNamed(RouteHelper.getInitialRoute());
        } else {
          return;
        }
      },
      child: Scaffold(
        backgroundColor: orderDetailsPageColor(context),
        appBar: CustomAppBarWidget(
          title: 'order_details'.tr,
          menuWidget: GetBuilder<OrderController>(builder: (controller) {
            final bool canEditOrder = stores != null && (stores.canEditOrder ?? false);
            final bool showEditButton = (controller.orderModel?.orderStatus == 'pending' && canEditOrder);
            return Row(mainAxisSize: MainAxisSize.min, children: [

                  if(showEditButton) Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: OrderIconAction(
                      tooltip: 'edit'.tr,
                      icon: Icon(Icons.edit_outlined, size: 20, color: c.green),
                      onTap: () {
                        Get.dialog(ConfirmationDialogWidget(
                          icon: Images.warning,
                          title: 'edit_this_order'.tr,
                          description: 'you_want_to_edit_this_order'.tr,
                          onYesPressed: () {
                            Get.back();
                            Get.find<OrderEditController>().initializeEditOrder(controller.orderDetailsModel);
                            Get.toNamed(RouteHelper.getEditOrderRoute(controller.orderModel!.id!));
                          },
                        ));
                      },
                    ),
                  ),

                  /// download (print invoice) button
                  if(Platform.isAndroid) Padding(
                    padding: const EdgeInsetsDirectional.only(end: 12),
                    child: OrderIconAction(
                      tooltip: 'print'.tr,
                      icon: Image.asset(Images.downloadIcon, width: 20, height: 20, color: c.green),
                      onTap: () {
                        _allowPermission().then((access) {
                          Get.dialog(Dialog(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.radiusSmall)),
                            child: InVoicePrintScreen(order: controller.orderModel, orderDetails: controller.orderDetailsModel, isPrescriptionOrder: controller.orderModel?.prescriptionOrder, dmTips: controller.orderModel!.dmTips!),
                          ));
                        });
                      },
                    ),
                  ),
                ]);
              }
            ),
            onTap: (){
              if(widget.fromNotification) {
                Get.offAllNamed(RouteHelper.getInitialRoute());
              } else {
                Get.back();
              }
            }
        ),
        body: SafeArea(
          child: GetBuilder<OrderController>(builder: (orderController) {
            OrderModel? controllerOrderModel = orderController.orderModel;
            bool restConfModel = Get.find<SplashController>().configModel!.orderConfirmationModel != 'deliveryman';
            bool showSlider = controllerOrderModel != null ? (controllerOrderModel.orderStatus == 'pending' && (controllerOrderModel.orderType == 'take_away' || restConfModel || selfDelivery))
                || controllerOrderModel.orderStatus == 'confirmed' || controllerOrderModel.orderStatus == 'processing'
                || (controllerOrderModel.orderStatus == 'accepted' && controllerOrderModel.confirmed != null)
                || (controllerOrderModel.orderStatus == 'handover' && (selfDelivery || controllerOrderModel.orderType == 'take_away')) : false;
            bool showBottomView = controllerOrderModel != null ? showSlider || controllerOrderModel.orderStatus == 'picked_up' || widget.isRunningOrder : false;
            bool showDeliveryConfirmImage = orderController.showDeliveryImageField;

            double? deliveryCharge = 0;
            double itemsPrice = 0;
            double? discount = 0;
            double? couponDiscount = 0;
            double? tax = 0;
            double addOns = 0;
            double? dmTips = 0;
            double additionalCharge = 0;
            double extraPackagingAmount = 0;
            double referrerBonusAmount = 0;
            bool? isPrescriptionOrder = false;
            bool? taxIncluded = false;
            OrderModel? order = controllerOrderModel;
            if(order != null && orderController.orderDetailsModel != null) {
              if(order.orderType == 'delivery') {
                deliveryCharge = order.deliveryCharge;
                dmTips = order.dmTips;
                isPrescriptionOrder = order.prescriptionOrder;
              }
              discount = order.storeDiscountAmount! + order.flashAdminDiscountAmount! + order.flashStoreDiscountAmount!;
              tax = order.totalTaxAmount;
              taxIncluded = order.taxStatus;
              additionalCharge = order.additionalCharge!;
              extraPackagingAmount = order.extraPackagingAmount!;
              referrerBonusAmount = order.referrerBonusAmount!;
              couponDiscount = order.couponDiscountAmount;
              if(isPrescriptionOrder!){
                double orderAmount = order.orderAmount ?? 0;
                itemsPrice = (orderAmount + discount) - ((taxIncluded! ? 0 : tax!) + deliveryCharge! + additionalCharge) - dmTips!;
              }else {
                for (OrderDetailsModel orderDetails in orderController.orderDetailsModel!) {
                  for (AddOn addOn in orderDetails.addOns!) {
                    if(orderDetails.bogoGroupId != null || orderDetails.bundleGroupId != null){
                      // vent calculation of addons for bogo item.
                    }else{
                      addOns = addOns + (addOn.price! * addOn.quantity!);
                    }
                  }
                  itemsPrice = itemsPrice + (orderDetails.price! * orderDetails.quantity!);
                }
              }
            }
            double subTotal = itemsPrice + addOns;
            double deliveryTypeChargeAmount = (order?.deliveryTypeCharge ?? 0);
            double deliveryTypeAdjustment = (order?.deliveryType == 'slightly_delay') ? -deliveryTypeChargeAmount : deliveryTypeChargeAmount;
            double proDiscountAmount = (order?.benefitType == 'discount') ? (order?.proDiscount ?? 0) : 0;
            double total = itemsPrice + addOns - discount + (taxIncluded! ? 0 : tax!) + deliveryCharge! - couponDiscount! + dmTips! + additionalCharge + extraPackagingAmount - referrerBonusAmount + deliveryTypeAdjustment - proDiscountAmount;
            final bool isPaid = order?.paymentStatus == 'paid';

            if(orderController.orderDetailsModel == null || controllerOrderModel == null) {
              return const Center(child: CircularProgressIndicator());
            }

            final OrderModel o = controllerOrderModel;
            final bool addOnEnabled = Get.find<SplashController>().getModuleConfig(o.moduleType).addOn!;

            return Column(children: [

              Expanded(child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

                  /// Status header
                  _buildHeader(o, c),
                  const SizedBox(height: 12),

                  /// What the customer asked for: highlighted, right at the top
                  if(_buildInstructions(o) != null) ...[
                    _buildInstructions(o)!,
                    const SizedBox(height: 14),
                  ],

                  /// General info
                  _buildInfoCard(o, c),
                  const SizedBox(height: 14),

                  /// Items
                  _buildItemsCard(o, orderController, c),

                  /// Customer and delivery address
                  if(o.deliveryAddress != null) ...[
                    const SizedBox(height: 14),
                    _buildCustomerCard(o, c),
                  ],
                  const SizedBox(height: 14),

                  /// Bill
                  _buildBillCard(
                    o, c, isPaid: isPaid, restConfModel: restConfModel, addOnEnabled: addOnEnabled,
                    itemsPrice: itemsPrice, addOns: addOns, subTotal: subTotal, discount: discount, couponDiscount: couponDiscount,
                    referrerBonusAmount: referrerBonusAmount, taxIncluded: taxIncluded, tax: tax, dmTips: dmTips,
                    extraPackagingAmount: extraPackagingAmount, deliveryCharge: deliveryCharge, proDiscountAmount: proDiscountAmount, total: total,
                  ),

                  /// Cancel: its own card at the very end, away from the swipe button (only for a new order the store may still cancel)
                  if(o.orderStatus == 'pending' && showSlider && (cancelPermission ?? false)) ...[
                    const SizedBox(height: 14),
                    OrderCancelCard(onCancel: () {
                      orderController.setOrderCancelReason('');
                      Get.dialog(CancellationDialogueWidget(orderId: o.id));
                    }),
                  ],

                ])))),
              ),

              _buildBottom(o, orderController, c, showDeliveryConfirmImage: showDeliveryConfirmImage, showBottomView: showBottomView,
                  showSlider: showSlider, restConfModel: restConfModel),

            ]);
          }),
        ),
      ),
    );
  }

  /// ───────────────────────── header ─────────────────────────

  Widget _buildHeader(OrderModel o, OrderCardColors c) {
    /// The clock line: "Ready in 18 min" while cooking, otherwise the real delivery moment - "Deliver by today, 8:57 AM",
    /// or, when late, "Overdue - was due 27 Nov, 8:52 AM". Never a bare minutes range.
    String? timeLine;
    bool late = false;
    final DateTime? readyAt = OrderCountdown.readyAt(o);
    final ({DateTime at, bool overdue})? due = EtaHelper.deliveryMoment(o);
    if(readyAt != null) {
      timeLine = null;   // the header shows the live countdown instead
    } else if(due != null) {
      late = due.overdue;
      timeLine = due.overdue
          ? 'overdue_was_due'.trParams({'time': OrderWidget.momentText(due.at, pastMoment: true)})
          : '${'deliver_by'.tr} ${OrderWidget.momentText(due.at)}';
    }
    final String orderType = o.orderType == 'delivery' ? 'home_delivery'.tr : (o.orderType ?? '').tr;

    /// The steps an order goes through (a take-away order has no "on the way"); a cancelled / failed order has no progress bar.
    final bool takeAway = o.orderType == 'take_away';
    final List<String> path = takeAway ? ['pending', 'confirmed', 'processing', 'handover', 'delivered']
        : ['pending', 'confirmed', 'processing', 'handover', 'picked_up', 'delivered'];
    final String key = o.orderStatus == 'accepted' ? 'confirmed' : (o.orderStatus ?? '');

    return OrderStatusHeader(
      orderNumber: '${'order'.tr} #${o.id}',
      status: o.orderStatus,
      placedLine: '${OrderWidget.placedText(o.createdAt!)}  ·  $orderType${(o.edited ?? false) ? '  ·  ${'edited'.tr}' : ''}',
      timeLine: timeLine, late: late, readyAt: readyAt,
      onEditHistory: (o.edited ?? false) ? () => _showEditHistoryLog(o.id!) : null,
      steps: path.length, step: path.indexOf(key),
    );
  }

  /// How the customer pays, in words: "Cash On Delivery", "Wallet Payment", "Digital Payment" ...
  String _paymentModeText(String? method) {
    switch(method) {
      case 'cash_on_delivery': return 'cash_on_delivery'.tr;
      case 'wallet': return 'wallet_payment'.tr;
      case 'cash': return 'cash'.tr;
      case 'digital_payment': return 'digital_payment'.tr;
      case 'partial_payment': return 'partial_payment'.tr;
      default: return (method ?? '').replaceAll('_', ' ').capitalizeFirst ?? '';
    }
  }

  /// ───────────────────────── general info ─────────────────────────

  /// Everything the customer asked for when ordering (a note, what to do about an unavailable item, delivery instructions),
  /// kept apart from the plain facts and drawn in amber so the seller cannot miss it. Null when the customer wrote nothing.
  Widget? _buildInstructions(OrderModel o) {
    final List<({String title, String text, IconData icon})> notes = [
      if(o.orderNote != null && o.orderNote!.trim().isNotEmpty) (title: 'additional_note'.tr, text: o.orderNote!.trim(), icon: Icons.sticky_note_2_outlined),
      if(o.unavailableItemNote != null && o.unavailableItemNote!.trim().isNotEmpty) (title: 'unavailable_item_note'.tr, text: o.unavailableItemNote!.trim(), icon: Icons.swap_horiz_rounded),
      if(o.deliveryInstruction != null && o.deliveryInstruction!.trim().isNotEmpty) (title: 'delivery_instruction'.tr, text: '${o.deliveryInstruction}'.trim().tr, icon: Icons.assistant_direction_rounded),
    ];
    return notes.isEmpty ? null : OrderInstructionsCard(notes: notes);
  }

  Widget _buildInfoCard(OrderModel o, OrderCardColors c) {
    final OrderStatusStyle tone = OrderStatusStyle.of(o.orderStatus, dark: c.dark);

    /// When it is due: the real moment (in the phone's time zone) with its date, and "Overdue" when it has passed.
    /// Once delivered, when it was delivered instead.
    final ({DateTime at, bool overdue})? due = EtaHelper.deliveryMoment(o);
    final DateTime? deliveredAt = o.orderStatus == 'delivered' ? EtaHelper.parseServerTime(o.delivered) : null;
    String fullMoment(DateTime at) => DateFormat('d MMM yyyy, h:mm a').format(at);

    return OrderSectionCard(
      tone: tone,
      icon: Icons.receipt_long_rounded, title: 'general_info'.tr,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

        OrderInfoLine(tone: tone, icon: Icons.event_note_rounded, label: '${'order_placed_on'.tr}:', value: _orderDateText(o.createdAt!)),

        if(o.scheduled == 1) ...[
          const OrderHairline(),
          OrderInfoLine(tone: tone, icon: Icons.event_available_rounded, label: '${'scheduled_at'.tr}:', value: DateConverterHelper.dateTimeStringToDateTime(o.scheduleAt!)),
        ],

        if(due != null) ...[
          const OrderHairline(),
          OrderInfoLine(
            tone: tone, icon: Icons.schedule_rounded, label: '${'deliver_by'.tr}:', alert: due.overdue,
            valueWidget: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(fullMoment(due.at), textAlign: TextAlign.end, style: robotoBold.copyWith(fontSize: 13.5, height: 1.25, color: due.overdue ? c.red : c.text)),
              if(due.overdue) Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: c.red.withValues(alpha: c.dark ? 0.2 : 0.1), borderRadius: BorderRadius.circular(999)),
                child: Text('overdue'.tr, style: robotoBold.copyWith(fontSize: 11, color: c.red)),
              ),
            ]),
          ),
        ],

        if(deliveredAt != null) ...[
          const OrderHairline(),
          OrderInfoLine(tone: tone, icon: Icons.task_alt_rounded, label: '${'delivered'.tr}:', value: fullMoment(deliveredAt)),
        ],

        const OrderHairline(),
        OrderInfoLine(
          tone: tone, icon: Icons.delivery_dining_rounded, label: '${'order_type'.tr}:',
          valueWidget: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: tone.buttonBackground, borderRadius: BorderRadius.circular(999), border: Border.all(color: tone.buttonBorder)),
            child: Text(o.orderType == 'delivery' ? 'home_delivery'.tr : o.orderType!.tr, maxLines: 1, softWrap: false, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 12.5, color: tone.buttonText)),
          ),
        ),

        if(Get.find<SplashController>().getModuleConfig(o.moduleType).newVariation!) ...[
          const OrderHairline(),
          OrderInfoLine(
            tone: tone, icon: Icons.restaurant_rounded, label: '${'cutlery'.tr}:',
            valueWidget: OrderValuePill(
              key: const ValueKey('cutlery_value'),
              text: (o.cutlery ?? false) ? 'yes'.tr : 'no'.tr,
              color: (o.cutlery ?? false) ? c.green : c.red,
            ),
          ),
        ],


      ]),
    );
  }

  /// ───────────────────────── items ─────────────────────────

  Widget _buildItemsCard(OrderModel o, OrderController orderController, OrderCardColors c) {
    final List<Object> groupedItems = groupBundleOrderDetails(groupBogoOrderDetails(orderController.orderDetailsModel!));

    /// How many items in all (every piece ordered), e.g. "3 items"
    final List<OrderDetailsModel> lines = orderController.orderDetailsModel!;
    final int pieces = lines.isNotEmpty ? lines.fold<int>(0, (int sum, OrderDetailsModel l) => sum + (l.quantity ?? 1)) : (o.detailsCount ?? 0);

    return OrderSectionCard(
      tone: OrderStatusStyle.of(o.orderStatus, dark: c.dark), icon: Icons.shopping_bag_outlined, title: 'item_info'.tr,
      subtitle: pieces > 0 ? '$pieces ${pieces == 1 ? 'item'.tr : 'items'.tr}' : null,
      trailing: IconButton(
        visualDensity: VisualDensity.compact,
        onPressed: () => setState(() => _isExpanded = !_isExpanded),
        icon: AnimatedRotation(
          turns: _isExpanded ? 0.5 : 0, duration: const Duration(milliseconds: 220),
          child: Icon(Icons.keyboard_arrow_down_rounded, color: c.muted),
        ),
      ),
      padding: EdgeInsets.zero,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 240), curve: Curves.easeOutCubic, alignment: Alignment.topCenter,
        child: _isExpanded ? Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          child: Column(children: [
            /// every item sits in its own soft tile
            for(int index = 0; index < groupedItems.length; index++) ...[
              if(index > 0) const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: c.text.withValues(alpha: c.dark ? 0.06 : 0.035), borderRadius: BorderRadius.circular(16)),
                child: () {
                  final Object item = groupedItems[index];
                  return item is BogoOrderItemGroup
                      ? BogoOrderItemWidget(group: item)
                      : item is BundleOrderItemGroup
                          ? BundleOrderItemWidget(group: item)
                          : OrderItemWidget(order: o, orderDetails: item as OrderDetailsModel);
                }(),
              ),
            ],
          ]),
        ) : const SizedBox(width: double.infinity, height: 8),
      ),
    );
  }

  /// ───────────────────────── customer + address ─────────────────────────

  Widget _buildCustomerCard(OrderModel o, OrderCardColors c) {
    final address = o.deliveryAddress!;
    final OrderStatusStyle tone = OrderStatusStyle.of(o.orderStatus, dark: c.dark);
    final bool hasMoreAddress = (address.streetNumber != null && address.streetNumber!.isNotEmpty)
        || (address.house != null && address.house!.isNotEmpty)
        || (address.floor != null && address.floor!.isNotEmpty);
    final bool canChat = o.orderStatus != 'delivered' && o.orderStatus != 'failed' && Get.find<ProfileController>().modulePermission!.chat!
        && o.orderStatus != 'canceled' && o.orderStatus != 'refunded' && !(o.isGuest ?? false);
    final bool showDirections = o.orderType == 'take_away' && (o.orderStatus == 'pending' || o.orderStatus == 'confirmed' || o.orderStatus == 'processing');

    Widget detailLine(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 16, color: c.green),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: robotoMedium.copyWith(fontSize: 13, color: c.muted))),
      ]),
    );

    return OrderSectionCard(
      tone: tone, icon: Icons.person_outline_rounded, title: 'customer_details'.tr,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

        /// who: photo, name, phone number
        Row(children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: tone.buttonBorder, width: 2)),
            child: ClipOval(child: CustomImageWidget(image: '${o.customer != null ? o.customer!.imageFullUrl : ''}', height: 50, width: 50, fit: BoxFit.cover)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(address.contactPersonName ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 16, height: 1.2, color: c.text)),
              if(address.contactPersonNumber != null) ...[
                const SizedBox(height: 4),
                Row(children: [
                  Icon(Icons.phone_rounded, size: 14, color: c.muted),
                  const SizedBox(width: 6),
                  Flexible(child: Text(address.contactPersonNumber!, maxLines: 1, overflow: TextOverflow.ellipsis, textDirection: TextDirection.ltr, style: robotoMedium.copyWith(fontSize: 13.5, color: c.muted))),
                ]),
              ],
            ]),
          ),
        ]),

        /// what you can do: labelled buttons, easy to read and to hit
        if(canChat || showDirections) ...[
          const SizedBox(height: 14),
          Row(children: [
            if(canChat && o.customer?.phone != null && o.customer?.phone != '') ...[
              Expanded(child: OrderActionPill(
                icon: Icons.call_rounded, label: 'call'.tr, filled: true,
                onTap: () async {
                  if(Get.find<ProfileController>().profileModel!.subscription != null && Get.find<ProfileController>().profileModel!.subscription!.chat == 0
                      && Get.find<ProfileController>().profileModel!.stores!.storeBusinessModel == 'subscription') {
                    showCustomSnackBar('you_have_no_available_subscription'.tr);
                  } else {
                    _timer?.cancel();
                    if(await canLaunchUrlString('tel:${o.customer?.phone ?? '' }')) {
                      launchUrlString('tel:${o.customer?.phone ?? '' }', mode: LaunchMode.externalApplication);
                    }else {
                      showCustomSnackBar('${'can_not_launch'.tr} ${o.customer?.phone ?? ''}');
                    }
                  }
                },
              )),
              const SizedBox(width: 10),
            ],
            if(canChat) Expanded(child: OrderActionPill(
              icon: Icons.chat_bubble_outline_rounded, label: 'chat'.tr,
              onTap: () async {
                if(Get.find<ProfileController>().profileModel!.subscription != null && Get.find<ProfileController>().profileModel!.subscription!.chat == 0
                    && Get.find<ProfileController>().profileModel!.stores!.storeBusinessModel == 'subscription') {
                  showCustomSnackBar('you_have_no_available_subscription'.tr);
                } else {
                  _timer?.cancel();
                  await Get.toNamed(RouteHelper.getChatRoute(
                    notificationBody: NotificationBodyModel(orderId: o.id, customerId: o.customer!.id),
                    user: User(
                      id: o.customer!.id, fName: o.customer!.fName,
                      lName: o.customer!.lName, imageFullUrl: o.customer!.imageFullUrl,
                    ),
                  ));
                  _startApiCalling();
                }
              },
            )),
            if(showDirections) ...[
              if(canChat) const SizedBox(width: 10),
              Expanded(child: OrderActionPill(
                icon: Icons.directions_rounded, label: 'directions'.tr,
                onTap: () async {
                  String url ='https://www.google.com/maps/dir/?api=1&destination=${address.latitude}'
                      ',${address.longitude}&mode=d';
                  if (await canLaunchUrlString(url)) {
                    await launchUrlString(url, mode: LaunchMode.externalApplication);
                  }else {
                    showCustomSnackBar('unable_to_launch_google_map'.tr);
                  }
                },
              )),
            ],
          ]),
        ],

        if(address.address != null || hasMoreAddress) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: c.text.withValues(alpha: c.dark ? 0.08 : 0.04), borderRadius: BorderRadius.circular(14)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  height: 34, width: 34,
                  decoration: BoxDecoration(color: tone.buttonBackground, borderRadius: BorderRadius.circular(11), border: Border.all(color: tone.buttonBorder)),
                  child: Icon(Icons.location_on_rounded, size: 19, color: tone.buttonText),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('address'.tr, style: robotoBold.copyWith(fontSize: 12.5, color: c.muted)),
                  if(address.address != null) ...[
                    const SizedBox(height: 3),
                    Text(address.address!, maxLines: _isViewMore ? 6 : 3, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 14.5, height: 1.3, color: c.text)),
                  ],
                ])),
              ]),

              AnimatedSize(
                duration: const Duration(milliseconds: 220), curve: Curves.easeOutCubic, alignment: Alignment.topCenter,
                child: _isViewMore ? Padding(
                  padding: const EdgeInsets.only(left: 46),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if(address.streetNumber != null && address.streetNumber!.isNotEmpty) detailLine(Icons.signpost_outlined, '${'street_number'.tr}: ${address.streetNumber!}'),
                    if(address.house != null && address.house!.isNotEmpty) detailLine(Icons.home_outlined, '${'house'.tr}: ${address.house!}'),
                    if(address.floor != null && address.floor!.isNotEmpty) detailLine(Icons.stairs_outlined, '${'floor'.tr}: ${address.floor!}'),
                  ]),
                ) : const SizedBox(width: double.infinity),
              ),

              if(hasMoreAddress) InkWell(
                onTap: () => setState(() => _isViewMore = !_isViewMore),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(_isViewMore ? 'view_less'.tr : 'view_more'.tr, style: robotoBold.copyWith(color: c.green, fontSize: 12.5)),
                    Icon(_isViewMore ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded, size: 18, color: c.green),
                  ]),
                ),
              ),
            ]),
          ),
        ],

      ]),
    );
  }

  /// ───────────────────────── bill ─────────────────────────

  Widget _buildBillCard(OrderModel o, OrderCardColors c, {
    required bool isPaid, required bool restConfModel, required bool addOnEnabled, required double itemsPrice, required double addOns,
    required double subTotal, required double? discount, required double? couponDiscount, required double referrerBonusAmount,
    required bool? taxIncluded, required double? tax, required double? dmTips, required double extraPackagingAmount,
    required double? deliveryCharge, required double proDiscountAmount, required double total,
  }) {
    String money(num? v) => PriceConverterHelper.convertPrice(v?.toDouble());
    final Color paidColor = isPaid ? c.green : c.red;

    Widget editIcon(VoidCallback onTap) => InkWell(
      onTap: onTap, borderRadius: BorderRadius.circular(8),
      child: Padding(padding: const EdgeInsets.all(5), child: Icon(Icons.edit_outlined, size: 16, color: c.green)),
    );

    return OrderSectionCard(
      tone: OrderStatusStyle.of(o.orderStatus, dark: c.dark), icon: Icons.payments_outlined, title: 'billing_summary'.tr,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: paidColor.withValues(alpha: c.dark ? 0.2 : 0.1), borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(height: 6, width: 6, decoration: BoxDecoration(color: paidColor, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text((o.paymentStatus ?? '').tr, style: robotoBold.copyWith(fontSize: 12, color: paidColor)),
        ]),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

        /// How the customer pays: the real payment mode, and whether it is paid yet (the chip in the title)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(color: c.text.withValues(alpha: c.dark ? 0.08 : 0.04), borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            Image.asset(Images.mdiCashIcon, width: 24, height: 24),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('payment_method'.tr, style: robotoMedium.copyWith(fontSize: 12, color: c.muted)),
              const SizedBox(height: 2),
              Text(_paymentModeText(o.paymentMethod), maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 15, height: 1.2, color: c.text)),
            ])),
            const SizedBox(width: 10),
            Text(money(total), textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 15, color: c.text)),
          ]),
        ),
        const SizedBox(height: 10),

        OrderBillLine(
          label: 'item_price'.tr, amount: money(itemsPrice),
          amountPrefix: o.prescriptionOrder! ? editIcon(() => Get.dialog(AmountInputDialogueWidget(orderId: widget.orderId, isItemPrice: true, amount: itemsPrice, additionalCharge: o.additionalCharge ?? 0), barrierDismissible: true)) : null,
        ),

        if(addOnEnabled) ...[
          OrderBillLine(label: 'addons'.tr, amount: '(+) ${money(addOns)}'),
          const Padding(padding: EdgeInsets.symmetric(vertical: 4), child: OrderHairline()),
          OrderBillLine(label: 'subtotal'.tr, amount: money(subTotal), strong: true),
        ],

        OrderBillLine(
          label: 'discount'.tr, amount: '(-) ${money(discount)}', amountColor: c.green,
          amountPrefix: o.prescriptionOrder! ? editIcon(() => Get.dialog(AmountInputDialogueWidget(orderId: widget.orderId, isItemPrice: false, amount: discount), barrierDismissible: true)) : null,
        ),

        if(couponDiscount! > 0)
          OrderBillLine(label: o.benefitType == 'coupon' ? 'pro_coupon_discount'.tr : 'coupon_discount'.tr, amount: '(-) ${money(couponDiscount)}', amountColor: c.green),

        if(referrerBonusAmount > 0)
          OrderBillLine(label: 'referral_discount'.tr, amount: '(-) ${money(referrerBonusAmount)}', amountColor: c.green),

        if(!taxIncluded! && tax != 0)
          OrderBillLine(label: 'vat_tax'.tr, amount: '(+) ${money(tax)}'),

        OrderBillLine(label: 'delivery_man_tips'.tr, amount: '(+) ${money(dmTips)}'),

        if(extraPackagingAmount > 0)
          OrderBillLine(label: 'extra_packaging'.tr, amount: '(+) ${money(extraPackagingAmount)}'),

        if(o.additionalCharge != null && o.additionalCharge! > 0)
          OrderBillLine(label: Get.find<SplashController>().configModel!.additionalChargeName!, amount: '(+) ${money(o.additionalCharge)}'),

        OrderBillLine(label: o.benefitType == 'delivery_fee' ? 'pro_delivery_fee'.tr : 'delivery_fee'.tr, amount: '(+) ${money(deliveryCharge)}'),

        if(o.deliveryTypeCharge != null && o.deliveryTypeCharge! > 0)
          OrderBillLine(
            label: '${o.deliveryType!.replaceAll('_', ' ').capitalize} ${'delivery'.tr}',
            amount: (o.deliveryType == 'slightly_delay') ? '(-) ${money(o.deliveryTypeCharge!)}' : '(+) ${money(o.deliveryTypeCharge!)}',
          ),

        if(o.benefitType == 'discount' && proDiscountAmount > 0)
          OrderBillLine(label: 'pro_discount'.tr, amount: '(-) ${money(proDiscountAmount)}', amountColor: c.green),

        const SizedBox(height: 8),

        /// Total (and, for a part-paid order, who paid what)
        if(o.paymentMethod == 'partial_payment') DottedBorder(
          options: RoundedRectDottedBorderOptions(
            color: c.green, strokeWidth: 1, strokeCap: StrokeCap.butt, dashPattern: const [8, 5],
            padding: const EdgeInsets.all(0), radius: const Radius.circular(Dimensions.radiusDefault),
          ),
          child: Container(
            padding: const EdgeInsets.all(12),
            color: c.green.withValues(alpha: 0.05),
            child: Column(children: [
              OrderBillLine(label: 'total_amount'.tr, amount: money(total), strong: true),
              OrderBillLine(label: 'paid_by_wallet'.tr, amount: money(o.payments![0].amount)),
              OrderBillLine(
                label: '${o.payments?[1].paymentStatus == 'paid' ? 'paid_by'.tr : 'due_amount'.tr} (${o.payments![1].paymentMethod?.tr})',
                amount: money(o.payments![1].amount),
              ),
            ]),
          ),
        ) else Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(color: c.green.withValues(alpha: c.dark ? 0.16 : 0.08), borderRadius: BorderRadius.circular(14), border: Border.all(color: c.green.withValues(alpha: 0.25))),
          child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('total_amount'.tr, style: robotoBold.copyWith(fontSize: 15, color: c.text)),
              if(taxIncluded || tax == 0) Text('inc_vat_tax'.tr, style: robotoRegular.copyWith(fontSize: 11.5, color: c.muted)),
            ])),
            const SizedBox(width: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 190),
              child: FittedBox(fit: BoxFit.scaleDown, child: Text(money(total), textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 24, color: c.text))),
            ),
          ]),
        ),

      ]),
    );
  }

  /// ───────────────────────── bottom: swipe / buttons ─────────────────────────

  Widget _buildBottom(OrderModel o, OrderController orderController, OrderCardColors c, {
    required bool showDeliveryConfirmImage, required bool showBottomView, required bool showSlider, required bool restConfModel,
  }) {
    Widget bar(Widget child) => Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: c.card, border: Border(top: BorderSide(color: c.border)),
        boxShadow: c.dark ? null : const [BoxShadow(color: Color(0x1410181A), blurRadius: 16, offset: Offset(0, -4))],
      ),
      child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: child)),
    );

    final bool dmPicture = Get.find<SplashController>().configModel!.dmPictureUploadStatus!;

    /// After "swipe to deliver" on an order that needs proof: the delivery photo and the Complete delivery button
    if(showDeliveryConfirmImage && o.orderStatus != 'delivered') {
      return bar(Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [

        if(dmPicture) ...[
          Text('completed_after_delivery_picture'.tr, style: robotoMedium.copyWith(fontSize: 13.5, color: c.text)),
          const SizedBox(height: 8),
          Container(
            height: 80,
            decoration: BoxDecoration(color: c.green.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(14)),
            padding: const EdgeInsets.all(10),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: orderController.pickedPrescriptions.length+1,
              itemBuilder: (context, index) {
                XFile? file = index == orderController.pickedPrescriptions.length ? null : orderController.pickedPrescriptions[index];
                if(index < 5 && index == orderController.pickedPrescriptions.length) {
                  return InkWell(
                    onTap: () {
                      if(GetPlatform.isIOS) {
                        Get.find<OrderController>().pickPrescriptionImage(isRemove: false, isCamera: false);
                      }else {
                        Get.bottomSheet(const CameraButtonSheetWidget());
                      }
                    },
                    child: Container(
                      height: 60, width: 60, alignment: Alignment.center,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: c.green.withValues(alpha: 0.12)),
                      child: Icon(Icons.camera_alt_rounded, color: c.green, size: 28),
                    ),
                  );
                }
                return file != null ? Container(
                  margin: const EdgeInsets.only(right: 8),
                  child: Stack(children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: GetPlatform.isWeb ? Image.network(file.path, width: 60, height: 60, fit: BoxFit.cover, cacheWidth: (60 * MediaQuery.of(context).devicePixelRatio).round()) : Image.file(
                        File(file.path), width: 60, height: 60, fit: BoxFit.cover, cacheWidth: (60 * MediaQuery.of(context).devicePixelRatio).round())),
                    Positioned(
                      right: 0, top: 0,
                      child: InkWell(
                        onTap: () => orderController.removePrescriptionImage(index),
                        child: Container(
                          margin: const EdgeInsets.all(3), padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                          child: const Icon(Icons.close_rounded, color: Colors.red, size: 14),
                        ),
                      ),
                    ),
                  ]),
                ) : const SizedBox();
              },
            ),
          ),
          const SizedBox(height: 12),
        ],

        CustomButtonWidget(
          buttonText: 'complete_delivery'.tr, radius: 14, height: 52,
          onPressed: () {
            if(Get.find<SplashController>().configModel!.orderDeliveryVerification!) {
              orderController.sendDeliveredNotification(o.id);

              Get.bottomSheet(VerifyDeliverySheetWidget(
                orderID: o.id, verify: Get.find<SplashController>().configModel!.orderDeliveryVerification,
                orderAmount: o.paymentMethod == 'partial_payment' ? o.payments![1].amount!.toDouble() : o.orderAmount,
                cod: o.paymentMethod == 'cash_on_delivery' || (o.paymentMethod == 'partial_payment' && o.payments![1].paymentMethod == 'cash_on_delivery'),
              ), isScrollControlled: true).then((isSuccess) {

                /// isSuccess is null when the sheet was just pulled down; only a delivered cash-on-delivery order goes on to collect the money
                if(isSuccess == true && (o.paymentMethod == 'cash_on_delivery' || (o.paymentMethod == 'partial_payment' && o.payments![1].paymentMethod == 'cash_on_delivery'))){
                  Get.bottomSheet(CollectMoneyDeliverySheetWidget(
                    orderID: o.id, verify: Get.find<SplashController>().configModel!.orderDeliveryVerification,
                    orderAmount: o.paymentMethod == 'partial_payment' ? o.payments![1].amount!.toDouble() : o.orderAmount,
                    cod: o.paymentMethod == 'cash_on_delivery' || (o.paymentMethod == 'partial_payment' && o.payments![1].paymentMethod == 'cash_on_delivery'),
                  ), isScrollControlled: true, isDismissible: false);
                }
              });
            } else {
              Get.bottomSheet(CollectMoneyDeliverySheetWidget(
                orderID: o.id, verify: Get.find<SplashController>().configModel!.orderDeliveryVerification,
                orderAmount: o.paymentMethod == 'partial_payment' ? o.payments![1].amount!.toDouble() : o.orderAmount,
                cod: o.paymentMethod == 'cash_on_delivery' || (o.paymentMethod == 'partial_payment' && o.payments![1].paymentMethod == 'cash_on_delivery'),
              ), isScrollControlled: true);
            }
          },
        ),

      ]));
    }

    if(!showBottomView) {
      return const SizedBox.shrink();
    }

    final OrderStatusStyle style = OrderStatusStyle.of(o.orderStatus, dark: c.dark);

    /// Item is on the way: nothing to swipe, just a calm note in the status colours
    if(o.orderStatus == 'picked_up') {
      return bar(Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(color: style.buttonBackground, borderRadius: BorderRadius.circular(16), border: Border.all(color: style.buttonBorder, width: 1.5)),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.delivery_dining_rounded, size: 22, color: style.buttonText),
          const SizedBox(width: 10),
          Flexible(child: Text('item_is_on_the_way'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 14.5, color: style.buttonText))),
        ]),
      ));
    }

    if(!showSlider) {
      return const SizedBox.shrink();
    }

    final bool pendingAccept = o.orderStatus == 'pending';
    final String label = pendingAccept ? 'swipe_to_confirm_order'.tr
        : (o.orderStatus == 'confirmed' || (o.orderStatus == 'accepted' && o.confirmed != null))
        ? (Get.find<SplashController>().configModel!.moduleConfig!.module!.showRestaurantText! ? 'swipe_to_cooking'.tr : 'swipe_to_process'.tr)
        : (o.orderStatus == 'processing') ? 'swipe_if_ready_for_handover'.tr
        : 'swipe_to_deliver_order'.tr;

    /// Only the swipe button lives down here (Cancel has its own card at the end of the page).
    return bar(
      /// the swipe button changes colour and wording with every step
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        switchInCurve: Curves.easeOutCubic, switchOutCurve: Curves.easeIn,
        transitionBuilder: (Widget child, Animation<double> animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(position: Tween<Offset>(begin: const Offset(0, 0.25), end: Offset.zero).animate(animation), child: child),
        ),
        child: KeyedSubtree(
          key: ValueKey('swipe_${o.orderStatus}'),
          child: OrderSwipeButton(
            label: label, style: style,
            onSwipe: () => _onSwipe(o, orderController),
          ),
        ),
      ),
    );
  }

  /// What a swipe does, by status. Returns true when the step went through (the screen then shows the new status), false when
  /// the seller backed out or the server refused (the handle springs back).
  Future<bool> _onSwipe(OrderModel o, OrderController orderController) async {
    final bool restConfModel = Get.find<SplashController>().configModel!.orderConfirmationModel != 'deliveryman';
    final String? status = o.orderStatus;

    if(status == 'pending' && (o.orderType == 'take_away' || restConfModel || selfDelivery)) {
      return OrderStatusActions.confirm(o);
    }

    if(status == 'processing') {
      return OrderStatusActions.handover(o, confirmFirst: false);
    }

    if(status == 'confirmed' || (status == 'accepted' && o.confirmed != null)) {
      return OrderStatusActions.startProcessing(o, confirmFirst: false);
    }

    if(status == 'handover' && (o.orderType == 'take_away' || selfDelivery)) {
      if(Get.find<SplashController>().configModel!.orderDeliveryVerification! || o.paymentMethod == 'cash_on_delivery') {
        /// proof of delivery comes first: the screen switches to the photo + "Complete delivery" step
        orderController.changeDeliveryImageStatus();
        if(Get.find<SplashController>().configModel!.dmPictureUploadStatus!) {
          Get.dialog(const DialogImageWidget(), barrierDismissible: false);
        }
        return true;
      }
      return orderController.updateOrderStatus(o.id, AppConstants.delivered);
    }

    return false;
  }

  /// "27 Nov 2026, 8:28 AM": the server sends the order time in UTC, shown here in the phone's own time zone.
  String _orderDateText(String createdAt) {
    final DateTime? created = EtaHelper.parseServerTime(createdAt);
    return created == null ? DateConverterHelper.dateTimeStringToDateTime(createdAt) : DateFormat('d MMM yyyy, h:mm a').format(created);
  }

  void _showEditHistoryLog(int orderId) {
    Get.bottomSheet(
      EditHistoryLogBottomSheetWidget(orderId: orderId),
      isScrollControlled: true, backgroundColor: Colors.transparent,
    );
  }

  void openDialog(BuildContext context, String imageUrl) => showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
        child: Stack(children: [

          ClipRRect(
            borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
            child: PhotoView(
              tightMode: true,
              imageProvider: NetworkImage(imageUrl),
              heroAttributes: PhotoViewHeroAttributes(tag: imageUrl),
            ),
          ),

          Positioned(top: 0, right: 0, child: IconButton(
            splashRadius: 5,
            onPressed: () => Get.back(),
            icon: const Icon(Icons.cancel, color: Colors.red),
          )),

        ]),
      );
    },
  );
}


Future<bool> _allowPermission() async {
  if (!await _requestAndCheckPermission(Permission.location)) {
    return false;
  }
  if (!await _requestAndCheckPermission(Permission.bluetooth)) {
    return false;
  }
  if (!await _requestAndCheckPermission(Permission.bluetoothConnect)) {
    return false;
  }
  if (!await _requestAndCheckPermission(Permission.bluetoothScan)) {
    return false;
  }

  return true;
}

Future<bool> _requestAndCheckPermission(Permission permission) async {
  await permission.request();
  var status = await permission.status;
  return !status.isDenied;
}
