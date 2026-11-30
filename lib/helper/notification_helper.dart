import 'dart:convert';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:sixam_mart_store/features/advertisement/controllers/advertisement_controller.dart';
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/chat/controllers/chat_controller.dart';
import 'package:sixam_mart_store/features/dashboard/screens/dashboard_screen.dart';
import 'package:sixam_mart_store/features/dashboard/widgets/new_request_dialog_widget.dart';
import 'package:sixam_mart_store/features/notification/controllers/notification_controller.dart';
import 'package:sixam_mart_store/features/happy_hour/controllers/happy_hour_controller.dart';
import 'package:sixam_mart_store/features/bogo_offer/controllers/bogo_offer_controller.dart';
import 'package:sixam_mart_store/helper/bogo_offer_action_helper.dart';
import 'package:sixam_mart_store/features/notification/domain/models/notification_body_model.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/rental_module/chat/controllers/taxi_chat_controller.dart';
import 'package:sixam_mart_store/features/rental_module/chat/screens/taxi_chat_screen.dart';
import 'package:sixam_mart_store/features/rental_module/trips/controllers/trip_controller.dart';
import 'package:sixam_mart_store/features/rental_module/trips/screens/trip_details_screen.dart';
import 'package:sixam_mart_store/features/service_module/order/controllers/booking_controller.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/helper/alarm_sound_helper.dart';
import 'package:sixam_mart_store/helper/custom_print_helper.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/app_constants.dart';

class NotificationHelper {

  /// The notification channel every alert (new order, chat message, offers, ...) is shown on.
  ///
  /// The server names this channel ("6ammart") inside every push message, so it is the one that must be loud. It used to be
  /// created first by the background service (low importance, no sound), and Android never lets an app change a channel
  /// after it exists - so every push arrived silently. It is now created loud here, before anything else can create it,
  /// and the background service has its own quiet channel ([serviceChannelId]).
  static const String alertChannelId = '6ammart';
  static const String serviceChannelId = '6ammart_service';

  static const MethodChannel _settingsChannel = MethodChannel('vendor/notification_settings');
  static bool _soundPromptShown = false;

  static Future<void> createAlertChannel(FlutterLocalNotificationsPlugin plugin) async {
    if(!GetPlatform.isAndroid) {
      return;
    }
    await plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(
      const AndroidNotificationChannel(
        alertChannelId, 'Order and message alerts',
        description: 'New orders, chat messages and other alerts from the store.',
        importance: Importance.max, playSound: true, enableVibration: true,
        sound: RawResourceAndroidNotificationSound('notification'),
      ),
    );
  }

  /// True when this phone already has the alert channel in its old quiet form. Android keeps that setting for good, so only
  /// the seller (or reinstalling the app) can switch the sound on - see [openAlertChannelSettings].
  static Future<bool> isAlertChannelSilent(FlutterLocalNotificationsPlugin plugin) async {
    if(!GetPlatform.isAndroid) {
      return false;
    }
    try {
      final List<AndroidNotificationChannel>? channels = await plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.getNotificationChannels();
      for(final AndroidNotificationChannel channel in channels ?? <AndroidNotificationChannel>[]) {
        if(channel.id == alertChannelId) {
          return channel.importance.value < Importance.defaultImportance.value || !channel.playSound;
        }
      }
    }catch(_) {}
    return false;
  }

  /// Opens the phone's own settings page of the alert channel (where the seller picks "Alerting").
  static Future<void> openAlertChannelSettings() async {
    try {
      await _settingsChannel.invokeMethod('openChannel', {'channelId': alertChannelId});
    }catch(_) {
      await openAppSettings();
    }
  }

  /// Once per app start: if the alert sound is switched off on this phone, say so and offer the shortcut to fix it.
  static Future<void> askToTurnOnAlertSound(FlutterLocalNotificationsPlugin plugin) async {
    if(_soundPromptShown || !await isAlertChannelSilent(plugin)) {
      return;
    }
    _soundPromptShown = true;
    Get.dialog(AppDialogShell(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const AppDialogIconBubble(icon: Icons.notifications_off_rounded),
        const SizedBox(height: 18),
        AppDialogTexts(title: 'notification_sound_is_off'.tr, description: 'turn_on_notification_sound_message'.tr),
        const SizedBox(height: 24),
        Row(children: [
          Expanded(child: AppDialogButton(label: 'not_now'.tr, kind: AppDialogButtonKind.quiet, onTap: () => Get.back())),
          const SizedBox(width: 12),
          Expanded(child: AppDialogButton(label: 'open_sound_settings'.tr, onTap: () {
            Get.back();
            openAlertChannelSettings();
          })),
        ]),
      ]),
    ));
  }

  static Future<void> initialize(FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin) async {
    var androidInitialize = const AndroidInitializationSettings('notification_icon');
    var iOSInitialize = const DarwinInitializationSettings();
    var initializationsSettings = InitializationSettings(android: androidInitialize, iOS: iOSInitialize);
    flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation < AndroidFlutterLocalNotificationsPlugin>()!.requestNotificationsPermission();
    await createAlertChannel(flutterLocalNotificationsPlugin);
    flutterLocalNotificationsPlugin.initialize(initializationsSettings, onDidReceiveNotificationResponse: (NotificationResponse load) async{
      try{
        if(load.payload!.isNotEmpty){
          NotificationBodyModel payload = NotificationBodyModel.fromJson(jsonDecode(load.payload!));

          final Map<NotificationType, Function> notificationActions = {
            NotificationType.order: () {
              if(Get.find<AuthController>().getModuleType() == 'rental'){
                Get.to(()=> TripDetailsScreen(tripId: payload.orderId!, fromNotification: true));
              }else if(Get.find<AuthController>().getModuleType() == AppConstants.service){
                Get.toNamed(RouteHelper.getBookingDetailsRoute(payload.orderId!, fromNotification: true));
              }else{
                Get.toNamed(RouteHelper.getOrderDetailsRoute(payload.orderId, fromNotification: true));
              }
            },
            NotificationType.service_booking: () => Get.toNamed(RouteHelper.getBookingDetailsRoute(payload.orderId!, fromNotification: true)),
            NotificationType.custom_service_request: () => Get.toNamed(RouteHelper.getCustomServiceRequestDetailsRoute(payload.orderId!)),
            NotificationType.custom_service_bid_selected: () => Get.toNamed(RouteHelper.getCustomServiceRequestDetailsRoute(payload.orderId!)),
            NotificationType.custom_service_bid_denied: () => Get.toNamed(RouteHelper.getCustomServiceRequestDetailsRoute(payload.orderId!)),
            NotificationType.advertisement: () => Get.toNamed(RouteHelper.getAdvertisementDetailsScreen(advertisementId: payload.advertisementId, fromNotification: true)),
            NotificationType.block: () => Get.offAllNamed(RouteHelper.getSignInRoute()),
            NotificationType.unblock: () => Get.offAllNamed(RouteHelper.getSignInRoute()),
            NotificationType.withdraw: () => Get.to(const DashboardScreen(pageIndex: 3)),
            NotificationType.campaign: () => Get.toNamed(RouteHelper.getCampaignDetailsRoute(id: payload.campaignId, fromNotification: true)),
            NotificationType.happy_hour: () {
              if(payload.happyHourId != null) {
                Get.toNamed(RouteHelper.getHappyHourDetailsRoute(id: payload.happyHourId!, fromNotification: true));
              }
            },
            NotificationType.bogo_offer: () => Get.toNamed(payload.bogoOfferId != null
                ? RouteHelper.getBogoOfferDetailsRoute(id: payload.bogoOfferId!, fromNotification: true)
                : RouteHelper.getBogoOfferRoute(fromNotification: true)),
            NotificationType.message: () {
              if(Get.find<AuthController>().getModuleType() == 'rental'){
                Get.to(()=> TaxiChatScreen(notificationBody: payload, conversationId: payload.conversationId, fromNotification: true));
              }else{
                Get.toNamed(RouteHelper.getChatRoute(notificationBody: payload, conversationId: payload.conversationId, fromNotification: true));
              }
            },
            NotificationType.subscription: () async {
              if (Get.find<SplashController>().configModel == null) {
               await Get.find<SplashController>().getConfigData(closeRoute: true);
              }
              if (Get.find<ProfileController>().profileModel == null) {
                 await Get.find<ProfileController>().getProfile();
              }
              return Get.toNamed(RouteHelper.getMySubscriptionRoute(fromNotification: true));
            },
            NotificationType.product_approve: () => Get.offAll(const DashboardScreen(pageIndex: 2)),
            NotificationType.product_rejected: () => Get.toNamed(RouteHelper.getPendingItemRoute(fromNotification: true)),
            NotificationType.general: () => Get.toNamed(RouteHelper.getNotificationRoute(fromNotification: true)),
          };

          notificationActions[payload.notificationType]?.call();
        }
      }catch(_){}
      return;
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint("onMessage message type:${message.data['type']}");
      debugPrint("onMessage message :${message.data}");

      if(message.data['type'] == 'maintenance'){

        Get.find<SplashController>().getConfigData();
      }

      if(message.data['type'] == 'message' && (Get.currentRoute.startsWith(RouteHelper.chatScreen) || Get.currentRoute.startsWith('/TaxiChatScreen'))) {
        if(Get.find<AuthController>().getModuleType() == 'rental'){
          if(Get.find<AuthController>().isLoggedIn()) {
            Get.find<TaxiChatController>().getConversationList(1);
            if(Get.find<TaxiChatController>().messageModel!.conversation!.id.toString() == message.data['conversation_id'].toString()) {
              Get.find<TaxiChatController>().getMessages(
                1, NotificationBodyModel(
                notificationType: NotificationType.message,
                customerId: message.data['sender_type'] == AppConstants.user ? 0 : null,
                deliveryManId: message.data['sender_type'] == AppConstants.deliveryMan ? 0 : null,
              ),
                null, int.parse(message.data['conversation_id'].toString()),
              );
            }else {
              NotificationHelper.showNotification(message, flutterLocalNotificationsPlugin);
            }
          }
        }else{
          if(Get.find<AuthController>().isLoggedIn()) {
            Get.find<ChatController>().getConversationList(1);
            if(Get.find<ChatController>().messageModel!.conversation!.id.toString() == message.data['conversation_id'].toString()) {
              Get.find<ChatController>().getMessages(
                1, NotificationBodyModel(
                notificationType: NotificationType.message,
                customerId: message.data['sender_type'] == AppConstants.user ? 0 : null,
                deliveryManId: message.data['sender_type'] == AppConstants.deliveryMan ? 0 : null,
              ),
                null, int.parse(message.data['conversation_id'].toString()),
              );
            }else {
              NotificationHelper.showNotification(message, flutterLocalNotificationsPlugin);
            }
          }
        }
      }else if(message.data['type'] == 'message' && (Get.currentRoute.startsWith(RouteHelper.conversationListScreen) || Get.currentRoute.startsWith('/TaxiConversationScreen'))) {
        if(Get.find<AuthController>().getModuleType() == 'rental'){
          if(Get.find<AuthController>().isLoggedIn()) {
            Get.find<TaxiChatController>().getConversationList(1);
          }
          NotificationHelper.showNotification(message, flutterLocalNotificationsPlugin);
        }else{
          if(Get.find<AuthController>().isLoggedIn()) {
            Get.find<ChatController>().getConversationList(1);
          }
          NotificationHelper.showNotification(message, flutterLocalNotificationsPlugin);
        }
      } else if(message.data['type'] == 'maintenance'){
      }else {
        NotificationHelper.showNotification(message, flutterLocalNotificationsPlugin);

        if (message.data['type'] == 'new_order' || message.data['title'] == 'New order placed') {
          if(Get.find<AuthController>().getModuleType() == 'rental'){
            TripController tripController = Get.find<TripController>();
            tripController.getTripList(status: 'pending', offset: '1');
            tripController.getTripList(status: 'confirmed', offset: '1');
            tripController.getTripList(status: 'ongoing', offset: '1');
          }else if(Get.find<AuthController>().getModuleType() == AppConstants.service){
            Get.find<BookingController>().getRunningBookings();
          }else{
            Get.find<OrderController>().getPaginatedOrders(1, true);
            Get.find<OrderController>().getCurrentOrders();
          }
          NewRequestDialogWidget.show(int.parse(message.data['order_id'].toString()));
        }else if(message.data['type'] == 'advertisement') {
          Get.find<AdvertisementController>().getAdvertisementList('1', 'all');
        }else if(message.data['type'] == 'happy_hour') {
          _refreshHappyHour(message.data['data_id']);
        }else if(message.data['type'] == 'bogo_offer') {
          _refreshBogoOffer(message.data['data_id']);
        }
        Get.find<NotificationController>().getNotificationList();
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint("onOpenApp message type:${message.data['type']}");
      debugPrint("onOpenApp message :${message.data}");

      try{
        NotificationBodyModel notificationBody = convertNotification(message.data);

        final Map<NotificationType, Function> notificationActions = {
          NotificationType.order: () {
            if(Get.find<AuthController>().getModuleType() == 'rental'){
              Get.to(()=> TripDetailsScreen(tripId: int.parse(message.data['order_id']), fromNotification: true));
            }else if(Get.find<AuthController>().getModuleType() == AppConstants.service){
              Get.toNamed(RouteHelper.getBookingDetailsRoute(int.parse(message.data['order_id']), fromNotification: true));
            }else{
              Get.toNamed(RouteHelper.getOrderDetailsRoute(int.parse(message.data['order_id']), fromNotification: true));
            }
          },
          NotificationType.service_booking: () => Get.toNamed(RouteHelper.getBookingDetailsRoute(notificationBody.orderId!, fromNotification: true)),
          NotificationType.custom_service_request: () => Get.toNamed(RouteHelper.getCustomServiceRequestDetailsRoute(notificationBody.orderId!)),
          NotificationType.custom_service_bid_selected: () => Get.toNamed(RouteHelper.getCustomServiceRequestDetailsRoute(notificationBody.orderId!)),
          NotificationType.custom_service_bid_denied: () => Get.toNamed(RouteHelper.getCustomServiceRequestDetailsRoute(notificationBody.orderId!)),
          NotificationType.advertisement: () => Get.toNamed(RouteHelper.getAdvertisementDetailsScreen(advertisementId:  notificationBody.advertisementId, fromNotification: true)),
          NotificationType.block: () => Get.offAllNamed(RouteHelper.getSignInRoute()),
          NotificationType.unblock: () => Get.offAllNamed(RouteHelper.getSignInRoute()),
          NotificationType.withdraw: () => Get.to(const DashboardScreen(pageIndex: 3)),
          NotificationType.campaign: () => Get.toNamed(RouteHelper.getCampaignDetailsRoute(id: notificationBody.campaignId, fromNotification: true)),
          NotificationType.happy_hour: () {
            if(notificationBody.happyHourId != null) {
              Get.toNamed(RouteHelper.getHappyHourDetailsRoute(id: notificationBody.happyHourId!, fromNotification: true));
            }
          },
          NotificationType.bogo_offer: () => Get.toNamed(notificationBody.bogoOfferId != null
              ? RouteHelper.getBogoOfferDetailsRoute(id: notificationBody.bogoOfferId!, fromNotification: true)
              : RouteHelper.getBogoOfferRoute(fromNotification: true)),
          NotificationType.message: () {
            if(Get.find<AuthController>().getModuleType() == 'rental'){
              Get.to(()=> TaxiChatScreen(notificationBody: notificationBody, conversationId: notificationBody.conversationId, fromNotification: true));
            }else{
              Get.toNamed(RouteHelper.getChatRoute(notificationBody: notificationBody, conversationId: notificationBody.conversationId, fromNotification: true));
            }
          },
          NotificationType.subscription: () => Get.toNamed(RouteHelper.getMySubscriptionRoute(fromNotification: true)),
          NotificationType.product_approve: () => Get.offAll(const DashboardScreen(pageIndex: 2)),
          NotificationType.product_rejected: () => Get.toNamed(RouteHelper.getPendingItemRoute(fromNotification: true)),
          NotificationType.general: () => Get.toNamed(RouteHelper.getNotificationRoute(fromNotification: true)),
        };

        notificationActions[notificationBody.notificationType]?.call();
      }catch (_){}
    });
  }

  static Future<void> showNotification(RemoteMessage message, FlutterLocalNotificationsPlugin fln) async {
    if(!GetPlatform.isIOS) {
      String? title;
      String? body;
      String? image;
      NotificationBodyModel notificationBody = convertNotification(message.data);

      title = message.data['title'];
      body = message.data['body'];

      /// A new order from a store module says the same flat sentence the server sends for every order;
      /// the vendor gets a title that names the order and tells them what to do.
      final String module = Get.find<AuthController>().getModuleType();
      if(notificationBody.notificationType == NotificationType.order && module != 'rental' && module != AppConstants.service
          && (message.data['type'] == 'new_order' || message.data['title'] == 'New order placed') && (notificationBody.orderId ?? 0) > 0) {
        title = '🔔 New order #${notificationBody.orderId}';
        body = 'The customer is waiting. Open the app to accept it.';
      }

      image = (message.data['image'] != null && message.data['image'].isNotEmpty) ? message.data['image'].startsWith('http') ? message.data['image']
        : '${AppConstants.baseUrl}/storage/app/public/notification/${message.data['image']}' : null;

      if(image != null && image.isNotEmpty) {
        try{
          await showBigPictureNotificationHiddenLargeIcon(title, body, notificationBody, image, fln);
        }catch(e) {
          await showBigTextNotification(title, body!, notificationBody, fln);
        }
      }else {
        await showBigTextNotification(title, body!, notificationBody, fln);
      }
    }
  }

  static Future<void> showTextNotification(String title, String body, NotificationBodyModel notificationBody, FlutterLocalNotificationsPlugin fln) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
      alertChannelId, 'Order and message alerts', playSound: true,
      importance: Importance.max, priority: Priority.max, sound: RawResourceAndroidNotificationSound('notification'),
    );
    const NotificationDetails platformChannelSpecifics = NotificationDetails(android: androidPlatformChannelSpecifics);
    await fln.show(0, title, body, platformChannelSpecifics, payload: jsonEncode(notificationBody.toJson()));
  }

  static Future<void> showBigTextNotification(String? title, String body, NotificationBodyModel notificationBody, FlutterLocalNotificationsPlugin fln) async {
    BigTextStyleInformation bigTextStyleInformation = BigTextStyleInformation(
      body, htmlFormatBigText: true,
      contentTitle: title, htmlFormatContentTitle: true,
    );
    AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
      alertChannelId, 'Order and message alerts', importance: Importance.max,
      styleInformation: bigTextStyleInformation, priority: Priority.max, playSound: true,
      sound: const RawResourceAndroidNotificationSound('notification'),
    );
    NotificationDetails platformChannelSpecifics = NotificationDetails(android: androidPlatformChannelSpecifics);
    await fln.show(0, title, body, platformChannelSpecifics, payload: jsonEncode(notificationBody.toJson()));
  }

  static Future<void> showBigPictureNotificationHiddenLargeIcon(String? title, String? body, NotificationBodyModel notificationBody, String image, FlutterLocalNotificationsPlugin fln) async {
    final String largeIconPath = await _downloadAndSaveFile(image, 'largeIcon');
    final String bigPicturePath = await _downloadAndSaveFile(image, 'bigPicture');
    final BigPictureStyleInformation bigPictureStyleInformation = BigPictureStyleInformation(
      FilePathAndroidBitmap(bigPicturePath), hideExpandedLargeIcon: true,
      contentTitle: title, htmlFormatContentTitle: true,
      summaryText: body, htmlFormatSummaryText: true,
    );
    final AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
      alertChannelId, 'Order and message alerts',
      largeIcon: FilePathAndroidBitmap(largeIconPath), priority: Priority.max, playSound: true,
      styleInformation: bigPictureStyleInformation, importance: Importance.max,
      sound: const RawResourceAndroidNotificationSound('notification'),
    );
    final NotificationDetails platformChannelSpecifics = NotificationDetails(android: androidPlatformChannelSpecifics);
    await fln.show(0, title, body, platformChannelSpecifics, payload: jsonEncode(notificationBody.toJson()));
  }

  static Future<String> _downloadAndSaveFile(String url, String fileName) async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final String filePath = '${directory.path}/$fileName';
    final http.Response response = await http.get(Uri.parse(url));
    final File file = File(filePath);
    await file.writeAsBytes(response.bodyBytes);
    return filePath;
  }

  static void _refreshBogoOffer(dynamic dataId) {
    if(!Get.find<AuthController>().isLoggedIn()) {
      return;
    }

    final BogoOfferController bogoOfferController = Get.find<BogoOfferController>();

    if(Get.currentRoute.startsWith(RouteHelper.bogoOffer)) {
      bogoOfferController.getBogoOfferList(offset: '1');
    }

    final int? id = int.tryParse(dataId?.toString() ?? '');
    if(id == null) {
      return;
    }

    /// Keeps an open offer-details screen in step with the admin's decision, so its
    /// status pill and action buttons change without the vendor reopening it.
    bogoOfferController.syncBogoOffer(id);

    /// An admin invitation is raised wherever the store is in the app; the helper
    /// reads the offer back first and stays quiet for anything else.
    BogoOfferActionHelper.showAdminRequestForOffer(id);
  }

  /// Keeps an open happy hour list or details screen in step with the admin's
  /// decision, so its status pill and action buttons change without the store
  /// reopening the screen.
  static void _refreshHappyHour(dynamic dataId) {
    if(!Get.find<AuthController>().isLoggedIn() || !Get.currentRoute.startsWith(RouteHelper.happyHour)) {
      return;
    }

    final int? id = int.tryParse(dataId?.toString() ?? '');
    if(id == null) {
      return;
    }

    Get.find<HappyHourController>().syncHappyHour(id);
  }

  /// The notification the app was launched from, when this app drew it itself.
  ///
  /// There are two notifications that can sit in the tray and they are read in
  /// two different places. Firebase's own — the one Android draws from a
  /// message's `notification` block — comes back from `getInitialMessage()`.
  /// But every message that lands while the app is on screen is drawn by
  /// [showNotification] through flutter_local_notifications, and that one is
  /// Firebase's only by origin: tapping it after the app has been killed
  /// launches the app with no Firebase involvement at all, so
  /// `getInitialMessage()` answers null and the payload is only here.
  ///
  /// This is also why the tap worked while the app was running. A tap on a live
  /// app reaches `onDidReceiveNotificationResponse`; the launch tap never does,
  /// and nothing read these details, so the payload was dropped and the splash
  /// screen routed as though no notification had been tapped.
  static Future<NotificationBodyModel?> getLaunchNotification(FlutterLocalNotificationsPlugin fln) async {
    try {
      final NotificationAppLaunchDetails? details = await fln.getNotificationAppLaunchDetails();
      if(details == null || !details.didNotificationLaunchApp) {
        return null;
      }

      final String? payload = details.notificationResponse?.payload;
      if(payload == null || payload.isEmpty) {
        return null;
      }

      debugPrint('====> Launch local notification payload: $payload');
      return NotificationBodyModel.fromJson(jsonDecode(payload));
    } catch(e) {
      debugPrint('====> Launch local notification failed: $e');
      return null;
    }
  }

  /// An id arrives as an int, as a quoted string, or not at all.
  ///
  /// A missing one must never throw. main() converts the launch notification
  /// inside a silent `catch`, so an exception here is indistinguishable from
  /// "no notification arrived" — the body comes out null and the splash screen
  /// runs its default routing, dropping the vendor on the dashboard instead of
  /// the screen they tapped. `int.tryParse` takes a non-nullable String, so
  /// handing it a missing key is exactly that exception.
  static int? _asId(dynamic value) {
    if(value is int) return value;
    if(value is double) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  static NotificationBodyModel convertNotification(Map<String, dynamic> data) {
    final String type = data['type']?.toString() ?? '';

    switch (type) {
      case 'advertisement':
        return NotificationBodyModel(notificationType: NotificationType.advertisement, advertisementId: _asId(data['advertisement_id']));
      case 'block':
        return NotificationBodyModel(notificationType: NotificationType.block);
      case 'unblock':
        return NotificationBodyModel(notificationType: NotificationType.unblock);
      case 'withdraw':
        return NotificationBodyModel(notificationType: NotificationType.withdraw);
      case 'product_approve':
        return NotificationBodyModel(notificationType: NotificationType.product_approve);
      case 'product_rejected':
      return NotificationBodyModel(notificationType: NotificationType.product_rejected);
      case 'campaign':
        return NotificationBodyModel(notificationType: NotificationType.campaign, campaignId: _asId(data['data_id']));
      case 'happy_hour':
        return NotificationBodyModel(notificationType: NotificationType.happy_hour, happyHourId: _asId(data['data_id'] ?? data['happy_hour_id']));
      case 'bogo_offer':
        return NotificationBodyModel(notificationType: NotificationType.bogo_offer, bogoOfferId: _asId(data['data_id'] ?? data['bogo_offer_id']));
      case 'subscription':
      return NotificationBodyModel(notificationType: NotificationType.subscription);
      case 'new_order':
      case 'New order placed':
      case 'order_status':
        return _handleOrderNotification(data);
      case 'message':
        return _handleMessageNotification(data);
      case 'service_booking':
        return _handleServiceBookingNotification(data);
      case 'custom_service_request':
        return _handleCustomServiceNotification(data, NotificationType.custom_service_request);
      case 'custom_service_bid_selected':
        return _handleCustomServiceNotification(data, NotificationType.custom_service_bid_selected);
      case 'custom_service_bid_denied':
        return _handleCustomServiceNotification(data, NotificationType.custom_service_bid_denied);
      default:
        /// An offer raises more than one kind of notification — a join approved,
        /// a resubmission acknowledged, an enrolment removed — and each can carry
        /// a longer type than the plain `bogo_offer` / `happy_hour` matched above.
        /// Falling through to `general` sends the vendor to the notification list
        /// rather than the offer, so anything naming one of these features routes
        /// to it and reads its id from the same key the plain type uses.
        if(type.startsWith('bogo')) {
          return NotificationBodyModel(
            notificationType: NotificationType.bogo_offer,
            bogoOfferId: _asId(data['data_id'] ?? data['bogo_offer_id']),
          );
        }
        if(type.startsWith('happy_hour')) {
          return NotificationBodyModel(
            notificationType: NotificationType.happy_hour,
            happyHourId: _asId(data['data_id'] ?? data['happy_hour_id']),
          );
        }
        return NotificationBodyModel(notificationType: NotificationType.general);
    }
  }

  static NotificationBodyModel _handleOrderNotification(Map<String, dynamic> data) {
    final orderId = data['order_id'];
    return NotificationBodyModel(
      orderId: _asId(orderId) ?? 0,
      notificationType: NotificationType.order,
    );
  }

  static NotificationBodyModel _handleServiceBookingNotification(Map<String, dynamic> data) {
    final orderId = data['order_id'];
    return NotificationBodyModel(
      orderId: _asId(orderId) ?? 0,
      notificationType: NotificationType.service_booking,
    );
  }

  static NotificationBodyModel _handleCustomServiceNotification(Map<String, dynamic> data, NotificationType type) {
    final orderId = data['order_id'];
    return NotificationBodyModel(
      orderId: _asId(orderId) ?? 0,
      notificationType: type,
    );
  }

  static NotificationBodyModel _handleMessageNotification(Map<String, dynamic> data) {
    final orderId = data['order_id'];
    final conversationId = data['conversation_id'];
    final senderType = data['sender_type'];

    return NotificationBodyModel(
      orderId: _asId(orderId),
      conversationId: _asId(conversationId),
      notificationType: NotificationType.message,
      type: senderType == AppConstants.deliveryMan ? AppConstants.deliveryMan : AppConstants.customer,
    );
  }

}


final AudioPlayer _audioPlayer = AudioPlayer();

/// Background FCM message handler
@pragma('vm:entry-point')
Future<dynamic> myBackgroundMessageHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  customPrint("onBackground: ${message.data}");

  NotificationBodyModel notificationBody = NotificationHelper.convertNotification(message.data);

  if(notificationBody.notificationType == NotificationType.order) {

    FlutterForegroundTask.initCommunicationPort();
    await _initService();
    await _startService(notificationBody.orderId.toString());
  }
}

/// Initialize Foreground Service
@pragma('vm:entry-point')
Future<void> _initService() async {
  FlutterForegroundTask.init(
    androidNotificationOptions: AndroidNotificationOptions(
      channelId: NotificationHelper.serviceChannelId,
      channelName: 'Foreground Service Notification',
      channelDescription: 'This notification appears when the foreground service is running.',
      onlyAlertOnce: false,
    ),
    iosNotificationOptions: const IOSNotificationOptions(
      showNotification: false,
      playSound: false,
    ),
    foregroundTaskOptions: ForegroundTaskOptions(
      eventAction: ForegroundTaskEventAction.repeat(5000),
      autoRunOnBoot: false,
      autoRunOnMyPackageReplaced: false,
      allowWakeLock: true,
      allowWifiLock: true,
    ),
  );
}

/// Start Foreground Service
@pragma('vm:entry-point')
Future<ServiceRequestResult> _startService(String? orderId) async {
  if (await FlutterForegroundTask.isRunningService) {
    return FlutterForegroundTask.restartService();
  } else {
    return FlutterForegroundTask.startService(
      serviceId: 256,
      notificationTitle: '🔔 New order #$orderId',
      notificationText: 'The customer is waiting. Tap to accept it.',
      callback: startCallback,
    );
  }
}

/// Makes sure the new-order alarm is ringing in the background service - which keeps ringing (with its notification) even when the
/// app is closed or swiped away. Returns true when it is running (started now, or already running).
Future<bool> ensureNewOrderAlarm(int orderId) async {
  try {
    if(await FlutterForegroundTask.isRunningService) {
      return true;
    }
    await _initService();
    final ServiceRequestResult result = await _startService(orderId.toString());
    return result is ServiceRequestSuccess;
  } catch(e) {
    customPrint('Could not start new order alarm: $e');
    return false;
  }
}

/// Stop Foreground Service
@pragma('vm:entry-point')
Future<ServiceRequestResult> stopService() async {
  try {
    await _audioPlayer.stop();
    await _audioPlayer.dispose();
  } catch (e) {
    customPrint('Audio dispose error: $e');
  }
  return FlutterForegroundTask.stopService();
}

/// Silences the new-order alarm if it is running. Called when the vendor taps
/// Confirm or Cancel on an order, which is what ends the alarm.
Future<void> silenceNewOrderAlarm() async {
  try {
    if (await FlutterForegroundTask.isRunningService) {
      await FlutterForegroundTask.stopService();
    }
  } catch (e) {
    customPrint('Could not stop new order alarm: $e');
  }
}

/// Foreground Service entry point
@pragma('vm:entry-point')
void startCallback() {
  FlutterForegroundTask.setTaskHandler(MyTaskHandler());
}

/// Foreground Service Task Handler
class MyTaskHandler extends TaskHandler {
  AudioPlayer? _localPlayer;
  DateTime? _startedAt;

  /// A safety net: an alarm nobody answers (the order was answered on another phone, or cancelled) does not ring for ever.
  static const Duration _longestRing = Duration(minutes: 30);

  /// The alarm: sound (as an alarm, so a phone call does not hold it back) and a buzz.
  Future<void> _playAudio() async {
    _localPlayer = await AlarmSound.ring(_localPlayer);
    AlarmSound.buzz();
  }

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    _startedAt = timestamp;
    await _playAudio();
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    if(_startedAt != null && timestamp.difference(_startedAt!) > _longestRing) {
      stopService();
      return;
    }
    _playAudio();
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {
    await _localPlayer?.dispose();
    await stopService();
  }

  @override
  void onReceiveData(Object data) {
    _playAudio();
  }

  @override
  void onNotificationButtonPressed(String id) {
    customPrint('onNotificationButtonPressed: $id');
    if (id == '1') {
      FlutterForegroundTask.launchApp('/');
    }
    stopService();
  }

  @override
  void onNotificationPressed() {
    customPrint('onNotificationPressed');
    FlutterForegroundTask.launchApp('/');
    stopService();
  }

  @override
  void onNotificationDismissed() {
    FlutterForegroundTask.updateService(
      notificationTitle: '🔔 New order waiting',
      notificationText: 'The customer is waiting. Tap to accept it.',
    );
  }
}