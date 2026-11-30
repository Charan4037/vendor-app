import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sixam_mart_store/common/models/response_model.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/api/api_client.dart';
import 'package:sixam_mart_store/helper/notification_helper.dart';
import 'package:sixam_mart_store/util/app_constants.dart';
import 'package:sixam_mart_store/features/order/domain/models/update_status_body_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_cancellation_body_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_details_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/running_order_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/edit_history_log_model.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/order/domain/services/order_service_interface.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';

class OrderController extends GetxController implements GetxService {
  final OrderServiceInterface orderServiceInterface;
  OrderController({required this.orderServiceInterface});

  List<OrderModel>? _orderList;
  List<OrderModel>? get orderList => _orderList;

  List<OrderModel>? _runningOrderList;
  List<OrderModel>? get runningOrderList => _runningOrderList;

  List<RunningOrderModel>? _runningOrders;
  List<RunningOrderModel>? get runningOrders => _runningOrders;

  List<OrderModel>? _historyOrderList;
  List<OrderModel>? get historyOrderList => _historyOrderList;

  List<OrderDetailsModel>? _orderDetailsModel;
  List<OrderDetailsModel>? get orderDetailsModel => _orderDetailsModel;

  List<EditLog>? _editLogList;
  List<EditLog>? get editLogList => _editLogList;

  int _editLogTotalSize = 0;
  int get editLogTotalSize => _editLogTotalSize;

  int _editLogOffset = 1;
  int get editLogOffset => _editLogOffset;

  bool _editLogPaginating = false;
  bool get editLogPaginating => _editLogPaginating;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  int _orderIndex = 0;
  int get orderIndex => _orderIndex;

  /// How many orders are waiting to be accepted (the number on the Orders tab of the bottom bar). Counts all pending orders, whatever
  /// the "campaign orders only" filter on Home says, using the same rule as the Pending tab.
  int get pendingOrderCount {
    if(_runningOrderList == null) {
      return 0;
    }
    final bool isDeliveryman = Get.find<SplashController>().configModel?.orderConfirmationModel == 'deliveryman';
    final bool selfDelivery = Get.find<ProfileController>().profileModel?.stores?.selfDeliverySystem == 1;
    return _runningOrderList!.where((order) => order.orderStatus == 'pending' && (!isDeliveryman || order.orderType == 'take_away' || selfDelivery)).length;
  }

  /// Positions (in [runningOrders]) of the status tabs to show on Home and the Orders screen. "Confirmed" is only a stop
  /// for orders that were confirmed some other way (Accept order goes straight to Cooking), so that tab is shown only while an
  /// order is actually sitting in it - which also means no order can ever be hidden.
  List<int> get visibleRunningTabs {
    final List<RunningOrderModel>? tabs = _runningOrders;
    if(tabs == null) {
      return const <int>[];
    }
    return <int>[
      for(int i = 0; i < tabs.length; i++)
        if(tabs[i].status != 'confirmed' || tabs[i].orderList.isNotEmpty) i,
    ];
  }

  /// Position of the Cooking tab (named "cooking", or "processing" for kitchens without that word).
  int get _cookingTabIndex {
    final int found = _runningOrders?.indexWhere((tab) => tab.status == 'cooking' || tab.status == 'processing') ?? -1;
    return found < 0 ? 0 : found;
  }

  bool _campaignOnly = false;
  bool get campaignOnly => _campaignOnly;

  String _otp = '';
  String get otp => _otp;

  int _historyIndex = 0;
  int get historyIndex => _historyIndex;

  final List<String> _statusList = ['all', 'delivered', 'refunded'];
  List<String> get statusList => _statusList;

  bool _paginate = false;
  bool get paginate => _paginate;

  int? _pageSize;
  int? get pageSize => _pageSize;

  List<int> _offsetList = [];

  int _offset = 1;
  int get offset => _offset;

  String _orderType = 'all';
  String get orderType => _orderType;

  OrderModel? _orderModel;
  OrderModel? get orderModel => _orderModel;

  List<Data>? _orderCancelReasons;
  List<Data>? get orderCancelReasons => _orderCancelReasons;

  String? _cancelReason = '';
  String? get cancelReason => _cancelReason;

  bool _showDeliveryImageField = false;
  bool get showDeliveryImageField => _showDeliveryImageField;

  List<XFile> _pickedPrescriptions = [];
  List<XFile> get pickedPrescriptions => _pickedPrescriptions;

  bool _hideNotificationButton = false;
  bool get hideNotificationButton => _hideNotificationButton;

  int get totalOrderCount => runningOrders?.fold<int>(0,  (sum, r) => sum + r.orderList.length) ?? 0;

  // Future<bool> sendDeliveredNotification(int? orderID) async {
  //   _hideNotificationButton = true;
  //   update();
  //   bool isSuccess = await orderServiceInterface.sendDeliveredNotification(orderID);
  //   _hideNotificationButton = false;
  //   update();
  //   return isSuccess;
  // }

  Future<bool> sendDeliveredNotification(int? orderID) async {
    _hideNotificationButton = true;
    update(['notification_button']); 
    
    bool isSuccess = await orderServiceInterface.sendDeliveredNotification(orderID);
    
    _hideNotificationButton = false;
    update(['notification_button']);
    return isSuccess;
  }

  void changeDeliveryImageStatus({bool isUpdate = true}){
    _showDeliveryImageField = !_showDeliveryImageField;
    if(isUpdate) {
      update();
    }
  }

  void pickPrescriptionImage({required bool isRemove, required bool isCamera}) async {
    if(isRemove) {
      _pickedPrescriptions = [];
    }else {
      XFile? xFile = await ImagePicker().pickImage(source: isCamera ? ImageSource.camera : ImageSource.gallery, imageQuality: 50);
      if(xFile != null) {
        _pickedPrescriptions.add(xFile);
        if(Get.isDialogOpen!){
          Get.back();
        }
      }
      update();
    }
  }

  void removePrescriptionImage(int index) {
    _pickedPrescriptions.removeAt(index);
    update();
  }

  void setOrderCancelReason(String? reason){
    _cancelReason = reason;
    update();
  }

  Future<void> getOrderCancelReasons() async {
    OrderCancellationBodyModel? orderCancellationBody = await orderServiceInterface.getCancelReasons();
    if (orderCancellationBody != null) {
      _orderCancelReasons = [];
      for (var element in orderCancellationBody.data!) {
        _orderCancelReasons!.add(element);
      }
    }
    update();
  }

  void clearPreviousData(){
    _orderDetailsModel = null;
    _orderModel = null;
  }

  Future<void> getOrderDetails(int orderId) async {
    print('🔄 [GET_ORDER_DETAILS] Fetching order status for OrderID: $orderId');
    OrderModel? orderModel = await orderServiceInterface.getOrderWithId(orderId);
    if(orderModel != null) {
      print('✅ [GET_ORDER_DETAILS] Order fetched - Current Status: ${orderModel.orderStatus}, Edited: ${orderModel.edited}');
      _orderModel = orderModel;
    } else {
      print('❌ [GET_ORDER_DETAILS] Failed to fetch order');
    }
    update();
  }

  /// The order details screen shows [_orderModel]. When a status change went through for exactly that order, show the
  /// new status at once (the server said yes) and then read the order again for everything else that changed
  /// (times, payment ...), so the seller never has to refresh by hand.
  Future<void> _refreshOpenOrder(int? orderID, {String? status}) async {
    if(orderID == null || _orderModel?.id != orderID) {
      return;
    }
    if(status != null) {
      _orderModel!.orderStatus = status;
      update();
    }
    await getOrderDetails(orderID);
  }

  /// Reads one order for the new-order pop-up. It keeps the result to itself, so an order-details screen
  /// that happens to be open is not disturbed (getOrderDetails would replace what that screen shows).
  Future<OrderModel?> fetchOrderForAlert(int orderId) => orderServiceInterface.getOrderWithId(orderId);

  Future<void> getCurrentOrders() async {
    List<OrderModel>? runningOrderList = await orderServiceInterface.getCurrentOrders();
    if(runningOrderList != null) {
      _runningOrderList = [];
      _runningOrders = [
        RunningOrderModel(status: 'pending', orderList: []),
        RunningOrderModel(status: 'confirmed', orderList: []),
        RunningOrderModel(status: Get.find<SplashController>().configModel!.moduleConfig!.module!.showRestaurantText! ? 'cooking' : 'processing', orderList: []),
        RunningOrderModel(status: 'ready_for_handover', orderList: []),
        RunningOrderModel(status: 'food_on_the_way', orderList: []),
      ];
      _runningOrderList!.addAll(runningOrderList);
      _applyCampaignFilter();
    } else {
      update();
    }
  }

  Future<void> getPaginatedOrders(int offset, bool reload) async {
    if(offset == 1 || reload) {
      _offsetList = [];
      _offset = 1;
      if(reload) {
        _historyOrderList = null;
      }
      update();
    }
    if (!_offsetList.contains(offset)) {
      _offsetList.add(offset);
      PaginatedOrderModel? historyOrderModel = await orderServiceInterface.getPaginatedOrderList(offset, _statusList[_historyIndex]);
      if (historyOrderModel != null) {
        if (offset == 1) {
          _historyOrderList = [];
        }
        _historyOrderList!.addAll(historyOrderModel.orders!);
        _pageSize = historyOrderModel.totalSize;
        _paginate = false;
        update();
      }
    } else {
      if(_paginate) {
        _paginate = false;
        update();
      }
    }
  }

  void showBottomLoader() {
    _paginate = true;
    update();
  }

  void setOffset(int offset) {
    _offset = offset;
  }

  void setOrderType(String type) {
    _orderType = type;
    getPaginatedOrders(1, true);
  }

  Future<bool> updateOrderStatus(int? orderID, String status, {bool back = false, String? reason, String? processingTime, bool fromNotification = false}) async {
    // Confirm or Cancel is the vendor's answer to the new-order alarm: stop it now.
    if(status == AppConstants.confirmed || status == AppConstants.canceled) {
      silenceNewOrderAlarm();
    }
    _isLoading = true;
    update();
    List<MultipartBody> pickedPrescriptions = orderServiceInterface.processMultipartData(_pickedPrescriptions);
    UpdateStatusBodyModel updateStatusBody = UpdateStatusBodyModel(
      orderId: orderID, status: status, otp: status == 'delivered' ? _otp : null, processingTime: processingTime, reason: reason,
    );
    ResponseModel responseModel = await orderServiceInterface.updateOrderStatus(updateStatusBody, pickedPrescriptions);
    // Only close dialog if one is open (like confirmation dialogs)
    if(Get.isDialogOpen == true) {
      Get.back(result: responseModel.isSuccess);
    }
    if(responseModel.isSuccess) {
      if(back && fromNotification) {
        Get.offAllNamed(RouteHelper.getInitialRoute());
      }else if(back && !fromNotification){
        Get.back();
      }
      getCurrentOrders();
      if(status == AppConstants.delivered || status == AppConstants.canceled) {
        /// these two leave the running orders for the history list, which is only read when the Orders screen opens - read it again now,
        /// or the Orders tab keeps showing the old status until the seller pulls to refresh
        getPaginatedOrders(1, false).catchError((Object e) => debugPrint('order history not refreshed: $e'));
      }
      Get.find<ProfileController>().getProfile();
      showCustomSnackBar(responseModel.message, isError: false);
      if(!back) {
        /// the screen stays open: let it show the new status now
        _refreshOpenOrder(orderID, status: status);
      }
    }else {
      showCustomSnackBar(responseModel.message, isError: true);
    }
    _isLoading = false;
    update();
    return responseModel.isSuccess;
  }

  /// "Accept order" for kitchens that give a preparation time: the order is confirmed AND moved to cooking in one go, so the
  /// seller never has to press a separate "Start cooking". The server still records both steps (confirmed, then processing).
  /// If the first step works but the second does not, the order stays "confirmed" (it shows the "Start cooking" button) and the
  /// seller is told so.
  Future<bool> acceptAndStartProcessing(int? orderID, String processingTime) async {
    silenceNewOrderAlarm();
    _isLoading = true;
    update();
    final List<MultipartBody> noFiles = <MultipartBody>[];

    ResponseModel confirmedResponse = await orderServiceInterface.updateOrderStatus(
      UpdateStatusBodyModel(orderId: orderID, status: AppConstants.confirmed), noFiles,
    );
    if(!confirmedResponse.isSuccess) {
      /// nothing changed: keep the dialog open so the seller can try again
      showCustomSnackBar(confirmedResponse.message, isError: true);
      _isLoading = false;
      update();
      return false;
    }

    ResponseModel startedResponse = await orderServiceInterface.updateOrderStatus(
      UpdateStatusBodyModel(orderId: orderID, status: AppConstants.processing, processingTime: processingTime), noFiles,
    );
    if(!startedResponse.isSuccess) {
      /// the server may still be settling the first step: try the cooking step once more after a moment
      debugPrint('order #$orderID accepted, cooking step refused (${startedResponse.message}); trying once more');
      await Future.delayed(const Duration(milliseconds: 1200));
      startedResponse = await orderServiceInterface.updateOrderStatus(
        UpdateStatusBodyModel(orderId: orderID, status: AppConstants.processing, processingTime: processingTime), noFiles,
      );
    }
    if(Get.isDialogOpen == true) {
      Get.back(result: startedResponse.isSuccess);
    }
    Get.find<ProfileController>().getProfile();
    if(startedResponse.isSuccess) {
      showCustomSnackBar(startedResponse.message, isError: false);
    }else {
      debugPrint('order #$orderID accepted but cooking could not be started: ${startedResponse.message}');
      final String reason = (startedResponse.message ?? '').trim();
      showCustomSnackBar(reason.isEmpty ? 'order_accepted_start_cooking_failed'.tr : '${'order_accepted_start_cooking_failed'.tr} ($reason)', isError: true);
    }
    _isLoading = false;
    update();

    /// Refresh the lists. If that was the LAST pending order, the Pending tab is empty now, so show the seller where the order
    /// went (the Cooking tab). While other orders are still pending the seller stays on Pending to deal with the next one.
    await getCurrentOrders();
    /// accepted (and maybe cooking too): the open details screen shows the real status
    await _refreshOpenOrder(orderID, status: startedResponse.isSuccess ? AppConstants.processing : AppConstants.confirmed);
    if(startedResponse.isSuccess && _runningOrders != null && _orderIndex < _runningOrders!.length
        && _runningOrders![_orderIndex].status == 'pending' && _runningOrders![_orderIndex].orderList.isEmpty) {
      _orderIndex = _cookingTabIndex;
      update(['running_header', 'running_list']);
      update();
    }
    return startedResponse.isSuccess;
  }

  Future<bool> updateOrderAmount(int orderID, String amount, bool isItemPrice) async {
    _isLoading = true;
    update();
    Map<String, String> body = <String,String>{};
    if(isItemPrice){
      body['_method'] = 'PUT';
      body['order_id'] = orderID.toString();
      body['order_amount'] = amount;
    }else{
      body['_method'] = 'PUT';
      body['order_id'] = orderID.toString();
      body['discount_amount'] = amount;
    }
    ResponseModel responseModel = await orderServiceInterface.updateOrderAmount(body);
    if(responseModel.isSuccess) {
      await getOrderDetails(orderID);
      Get.back();
      showCustomSnackBar(responseModel.message, isError: false);
    }else {
      showCustomSnackBar(responseModel.message, isError: true);
    }
    _isLoading = false;
    update();
    return responseModel.isSuccess;
  }

  final Map<String, List<OrderDetailsModel>> _orderItemsCache = {};
  final Set<String> _orderItemsLoading = {};
  final Set<String> _orderItemsFailed = {};

  /// An edited order gets a new updatedAt, so it is loaded again instead of showing old items.
  String _orderItemsKey(OrderModel order) => '${order.id}_${order.updatedAt}';

  /// The items shown on an order's list card, or null while they are still loading.
  List<OrderDetailsModel>? cachedOrderItems(OrderModel order) => _orderItemsCache[_orderItemsKey(order)];

  /// True once loading the items was tried and gave nothing (offline, server error): the card then shows no placeholders.
  bool orderItemsFailed(OrderModel order) => _orderItemsFailed.contains(_orderItemsKey(order));

  /// Loads one order's items for its list card, once. It has its own cache and never touches the data of
  /// the order-details screen. A failed load (no network ...) is simply not cached, so the card falls back
  /// to the item count and a later card build tries again.
  Future<void> loadOrderItems(OrderModel order) async {
    final String key = _orderItemsKey(order);
    if(order.id == null || order.prescriptionOrder == true || _orderItemsCache.containsKey(key) || !_orderItemsLoading.add(key)) {
      return;
    }
    try {
      final List<OrderDetailsModel>? items = await orderServiceInterface.getOrderDetails(order.id!);
      if(items != null) {
        _orderItemsFailed.remove(key);
        _orderItemsCache[key] = items;
      } else {
        _orderItemsFailed.add(key);
      }
      update(['order_items_${order.id}']);
    } catch (e) {
      debugPrint('order items of #${order.id} not loaded: $e');
      _orderItemsFailed.add(key);
      update(['order_items_${order.id}']);
    } finally {
      _orderItemsLoading.remove(key);
    }
  }

  Future<void> getOrderItemsDetails(int orderID) async {
    _orderDetailsModel = null;
    if(_orderModel != null && !_orderModel!.prescriptionOrder!){
      List<OrderDetailsModel>? orderDetailsModel = await orderServiceInterface.getOrderDetails(orderID);
      if(orderDetailsModel != null) {
        _orderDetailsModel = [];
        _orderDetailsModel!.addAll(orderDetailsModel);
      }
      update();
    }else{
      _orderDetailsModel = [];
    }
  }

  Future<void> getEditHistoryLog(int orderId, int offset, {bool reload = false}) async {
    if(offset == 1 || reload) {
      _editLogOffset = 1;
      _editLogList = null;
      update();
    }
    EditHistoryLogModel? editHistoryLogModel = await orderServiceInterface.getEditHistoryLog(orderId, offset);
    if(editHistoryLogModel != null) {
      if(offset == 1) {
        _editLogList = [];
      }
      _editLogList ??= [];
      _editLogList!.addAll(editHistoryLogModel.editLogs ?? []);
      _editLogTotalSize = editHistoryLogModel.totalSize ?? 0;
      _editLogOffset = offset;
    } else if(offset == 1) {
      _editLogList = [];
    }
    _editLogPaginating = false;
    update();
  }

  void showEditLogBottomLoader() {
    _editLogPaginating = true;
    update();
  }

void setOrderIndex(int index) {
  if (_orderIndex == index) return;
  _orderIndex = index;
  
  // Frame 1: Updates ONLY the tab highlight (~2 ms)
  update(['running_header']); 

  // Frame 2: Updates the list on the VERY NEXT engine frame (~10 ms)
  SchedulerBinding.instance.addPostFrameCallback((_) {
    update(['running_list']);
  });
}

  void setOtp(String otp) {
    _otp = otp;
    if(otp != '') {
      update();
    }
  }

  void setHistoryIndex(int index) {
    _historyIndex = index;
    getPaginatedOrders(offset, true);
    update();
  }

  String? getBluetoothMacAddress() => orderServiceInterface.getBluetoothAddress();

  void setBluetoothMacAddress(String? address) => orderServiceInterface.setBluetoothAddress(address);

  List<OrderModel> get currentOrderList {
    if (_runningOrders != null && _runningOrders!.isNotEmpty && _orderIndex < _runningOrders!.length) {
      return _runningOrders![_orderIndex].orderList;
    }
    return [];
  }

  void toggleCampaignOnly({bool notify = true}) {
    _campaignOnly = !_campaignOnly;
    _applyCampaignFilter(notify: notify);
  }

  /// Sorts the running orders into their status tabs, keeping only campaign orders while the filter is on.
  /// The counts on the tabs are the lengths of these lists, so counts and list always agree.
  void _applyCampaignFilter({bool notify = true}) {
    if (_runningOrderList == null || _runningOrders == null) return;

    // Reset lists efficiently
    for (var runningOrder in _runningOrders!) {
      runningOrder.orderList.clear();
    }

    final isDeliveryman = Get.find<SplashController>().configModel!.orderConfirmationModel == 'deliveryman';
    final selfDelivery = Get.find<ProfileController>().profileModel?.stores?.selfDeliverySystem == 1;
    
    for (final order in _runningOrderList!) {
      if (_campaignOnly && order.itemCampaign != 1) continue;

      final status = order.orderStatus;
      if (status == 'pending' && (!isDeliveryman || order.orderType == 'take_away' || selfDelivery)) {
        _runningOrders![0].orderList.add(order);
      } else if (status == 'confirmed' || (status == 'accepted' && order.confirmed != null)) {
        _runningOrders![1].orderList.add(order);
      } else if (status == 'processing') {
        _runningOrders![2].orderList.add(order);
      } else if (status == 'handover') {
        _runningOrders![3].orderList.add(order);
      } else if (status == 'picked_up') {
        _runningOrders![4].orderList.add(order);
      }
    }

    /// "Confirmed" was selected and its last order moved on (e.g. to Cooking): that tab is gone now, so show Cooking
    if(_orderIndex < _runningOrders!.length && _runningOrders![_orderIndex].status == 'confirmed' && _runningOrders![_orderIndex].orderList.isEmpty) {
      _orderIndex = _cookingTabIndex;
    }

    if (notify) {
      update(['campaign_checkbox', 'running_header', 'running_list']);
    }
  }


}