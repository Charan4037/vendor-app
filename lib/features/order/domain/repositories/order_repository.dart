import 'package:flutter/foundation.dart';
import 'dart:developer';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixam_mart_store/api/api_client.dart';
import 'package:sixam_mart_store/common/models/response_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_cancellation_body_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/edit_history_log_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_details_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/update_status_body_model.dart';
import 'package:sixam_mart_store/features/order/domain/repositories/order_repository_interface.dart';
import 'package:sixam_mart_store/util/app_constants.dart';
import 'package:sixam_mart_store/api/api_response.dart';

class OrderRepository implements OrderRepositoryInterface {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  OrderRepository({required this.apiClient, required this.sharedPreferences});

  @override
  Future<List<OrderModel>?> getList() async {
    List<OrderModel>? runningOrderList;
    Response response = await apiClient.getData(AppConstants.currentOrdersUri);
    if (response.statusCode == 200) {
      runningOrderList = [];
      for (dynamic order in response.dataList) {
        runningOrderList.add(OrderModel.fromJson(order));
      }
    }
    return runningOrderList;
  }

  @override
  Future<PaginatedOrderModel?> getPaginatedOrderList(int offset, String status) async {
    PaginatedOrderModel? historyOrderModel;
    Response response = await apiClient.getData('${AppConstants.completedOrdersUri}?status=$status&offset=$offset&limit=10');
    if (response.statusCode == 200) {
      historyOrderModel = PaginatedOrderModel.fromJson(response.contentMap);
    }
    return historyOrderModel;
  }

  @override
  Future<ResponseModel> updateOrderStatus(UpdateStatusBodyModel updateStatusBody, List<MultipartBody> proofAttachment) async {
    ResponseModel responseModel;
    Response response = await apiClient.postMultipartData(AppConstants.updatedOrderStatusUri, updateStatusBody.toJson(), proofAttachment, handleError: false);
    if (response.statusCode == 200) {
      responseModel = ResponseModel(true, response.body['message']);
    } else {
      /// the server explains why it refused ({"errors": [{"message": ...}]} or {"message": ...}); keep that, not just "Bad Request"
      String? message = response.statusText;
      final dynamic body = response.body;
      if(body is Map) {
        final dynamic errors = body['errors'];
        if(errors is List && errors.isNotEmpty && errors.first is Map && (errors.first as Map)['message'] != null) {
          message = (errors.first as Map)['message'].toString();
        }else if(body['message'] != null) {
          message = body['message'].toString();
        }
      }
      debugPrint('update-order-status refused: ${response.statusCode} $message');
      responseModel = ResponseModel(false, message);
    }
    return responseModel;
  }

  @override
  Future<List<OrderDetailsModel>?> getOrderDetails(int orderID) async {
    List<OrderDetailsModel>? orderDetailsModel;
    Response response = await apiClient.getData('${AppConstants.orderDetailsUri}$orderID');
    if(response.statusCode == 200) {
      orderDetailsModel = [];
      for (final orderDetails in response.dataList) {
        orderDetailsModel.add(OrderDetailsModel.fromJson(orderDetails));
      }
      log( "Order details: ${orderDetailsModel.first.toJson()}");
    }
    return orderDetailsModel;
  }

  @override
  Future<EditHistoryLogModel?> getEditHistoryLog(int orderId, int offset) async {
    EditHistoryLogModel? editHistoryLogModel;
    Response response = await apiClient.getData('${AppConstants.orderEditLogUri}$orderId&limit=10&offset=$offset');
    if (response.statusCode == 200) {
      editHistoryLogModel = EditHistoryLogModel.fromJson(response.contentMap);
    }
    return editHistoryLogModel;
  }

  @override
  Future<OrderModel?> get(int? id) async {
    OrderModel? orderModel;
    Response response = await apiClient.getData('${AppConstants.currentOrderDetailsUri}$id');
    if (response.statusCode == 200) {
      orderModel = OrderModel.fromJson(response.contentMap);
    }
    return orderModel;
  }

  @override
  Future<ResponseModel> update(Map<String, dynamic> body) async {
    ResponseModel responseModel;
    Response response = await apiClient.postData(AppConstants.updateOrderUri, body, handleError: false);
    if (response.statusCode == 200) {
      responseModel = ResponseModel(true, response.body['message']);
    } else {
      responseModel = ResponseModel(false, response.statusText);
    }
    return responseModel;
  }

  @override
  Future<OrderCancellationBodyModel?> getCancelReasons() async {
    OrderCancellationBodyModel? orderCancellationBody;
    Response response = await apiClient.getData('${AppConstants.orderCancellationUri}?offset=1&limit=30&type=store');
    if (response.statusCode == 200) {
      orderCancellationBody = OrderCancellationBodyModel.fromJson(response.contentMap);
    }
    return orderCancellationBody;
  }

  @override
  Future<bool> sendDeliveredNotification(int? orderID) async {
    Response response = await apiClient.postData(AppConstants.deliveredOrderNotificationUri, {"_method": "put", 'token': _getUserToken(), 'order_id': orderID});
    return (response.statusCode == 200);
  }

  String _getUserToken() {
    return sharedPreferences.getString(AppConstants.token) ?? "";
  }

  @override
  Future add(value) {
    throw UnimplementedError();
  }

  @override
  Future delete(int? id) {
    throw UnimplementedError();
  }

  @override
  Future<void> setBluetoothAddress(String? address) async {
    await sharedPreferences.setString(AppConstants.bluetoothMacAddress, address ?? '');
  }
  @override
  String? getBluetoothAddress() => sharedPreferences.getString(AppConstants.bluetoothMacAddress);

}