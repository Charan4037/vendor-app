import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';
import 'package:sixam_mart_store/common/models/config_model.dart' as config;
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/auth/domain/models/module_permission_model.dart';
import 'package:sixam_mart_store/features/auth/domain/services/auth_service_interface.dart';
import 'package:sixam_mart_store/features/bundle_item/controllers/bundle_item_controller.dart';
import 'package:sixam_mart_store/features/bundle_item/domain/models/bundle_item_model.dart';
import 'package:sixam_mart_store/features/bundle_item/domain/services/bundle_item_service_interface.dart';
import 'package:sixam_mart_store/features/bundle_item/screens/bundle_item_details_screen.dart';
import 'package:sixam_mart_store/features/bundle_item/screens/bundle_package_list_screen.dart';
import 'package:sixam_mart_store/features/chat/controllers/chat_controller.dart';
import 'package:sixam_mart_store/features/chat/domain/models/conversation_model.dart';
import 'package:sixam_mart_store/features/chat/domain/models/message_model.dart';
import 'package:sixam_mart_store/features/chat/domain/services/chat_service_interface.dart';
import 'package:sixam_mart_store/features/chat/screens/chat_screen.dart';
import 'package:sixam_mart_store/features/chat/screens/conversation_screen.dart';
import 'package:sixam_mart_store/features/chat/widgets/image_dialog_widget.dart';
import 'package:sixam_mart_store/features/chat/widgets/message_bubble_widget.dart';
import 'package:sixam_mart_store/features/deliveryman/controllers/deliveryman_controller.dart';
import 'package:sixam_mart_store/features/deliveryman/domain/models/delivery_man_model.dart';
import 'package:sixam_mart_store/features/deliveryman/domain/services/deliveryman_service_interface.dart';
import 'package:sixam_mart_store/features/deliveryman/screens/delivery_man_details_screen.dart';
import 'package:sixam_mart_store/features/deliveryman/screens/delivery_man_screen.dart';
import 'package:sixam_mart_store/features/disbursement/controllers/disbursement_controller.dart';
import 'package:sixam_mart_store/features/disbursement/domain/models/disbursement_method_model.dart' as method;
import 'package:sixam_mart_store/features/disbursement/domain/models/disbursement_report_model.dart' as report;
import 'package:sixam_mart_store/features/disbursement/domain/services/disbursement_service_interface.dart';
import 'package:sixam_mart_store/features/disbursement/screens/disbursement_menu_screen.dart';
import 'package:sixam_mart_store/features/disbursement/screens/disbursement_screen.dart';
import 'package:sixam_mart_store/features/disbursement/screens/withdraw_method_screen.dart';
import 'package:sixam_mart_store/features/disbursement/widgets/confirm_dialog_widget.dart';
import 'package:sixam_mart_store/features/disbursement/widgets/disbursement_status_card_widget.dart';
import 'package:sixam_mart_store/features/disbursement/widgets/payment_information_dialog_widget.dart';
import 'package:sixam_mart_store/features/disbursement/widgets/withdraw_method_attention_dialog_widget.dart';
import 'package:sixam_mart_store/features/language/controllers/language_controller.dart';
import 'package:sixam_mart_store/features/language/domain/services/language_service_interface.dart';
import 'package:sixam_mart_store/features/notification/domain/models/notification_body_model.dart';
import 'package:sixam_mart_store/features/payment/controllers/payment_controller.dart';
import 'package:sixam_mart_store/features/payment/domain/services/payment_service_interface.dart';
import 'package:sixam_mart_store/features/payment/screens/bank_info_screen.dart';
import 'package:sixam_mart_store/features/payment/screens/payment_successful_screen.dart';
import 'package:sixam_mart_store/features/payment/widgets/add_bank_bottom_sheet_widget.dart';
import 'package:sixam_mart_store/features/payment/widgets/fund_payment_dialog_widget.dart';
import 'package:sixam_mart_store/features/payment/widgets/payment_method_bottom_sheet_widget.dart';
import 'package:sixam_mart_store/features/payment/widgets/withdraw_request_bottom_sheet_widget.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart' as profile;
import 'package:sixam_mart_store/features/profile/domain/services/profile_service_interface.dart';
import 'package:sixam_mart_store/features/reports/controllers/report_controller.dart';
import 'package:sixam_mart_store/features/reports/domain/models/earning_report_model.dart';
import 'package:sixam_mart_store/features/reports/domain/models/expense_model.dart';
import 'package:sixam_mart_store/features/reports/domain/models/tax_report_model.dart';
import 'package:sixam_mart_store/features/reports/domain/services/report_service_interface.dart';
import 'package:sixam_mart_store/features/reports/earinig/screens/earning_report_screen.dart';
import 'package:sixam_mart_store/features/reports/earinig/widgets/earning_sources_bottom_sheet.dart';
import 'package:sixam_mart_store/features/reports/expense/screens/expense_screen.dart';
import 'package:sixam_mart_store/features/reports/tax/screens/tax_report_screen.dart';
import 'package:sixam_mart_store/features/review/screens/customer_review_screen.dart';
import 'package:sixam_mart_store/features/review/screens/review_reply_screen.dart';
import 'package:sixam_mart_store/features/review/widgets/customer_review_screen_shimmer.dart';
import 'package:sixam_mart_store/features/review/widgets/review_card_widget.dart';
import 'package:sixam_mart_store/features/review/widgets/review_summary_widget.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/splash/domain/services/splash_service_interface.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart' show Customer;
import 'package:sixam_mart_store/features/store/domain/models/review_model.dart';
import 'package:sixam_mart_store/features/store/domain/services/store_service_interface.dart';
import 'package:sixam_mart_store/features/payment/domain/models/widthdrow_method_model.dart';
import 'package:sixam_mart_store/theme/dark_theme.dart' as dark_theme;
import 'package:sixam_mart_store/theme/light_theme.dart' as light_theme;

const String _shots = 'C:/Users/Lenovo/AppData/Local/Temp/claude/430afe0c904578f3/830252de-51df-44ee-97d8-c2ccf2deb429/scratchpad/helper_money';

class _LangSvc implements LanguageServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Loc extends LocalizationController {
  _Loc() : super(languageServiceInterface: _LangSvc());
  @override
  void loadCurrentLanguage() {}
}

class _Svc implements ProfileServiceInterface, SplashServiceInterface, StoreServiceInterface, PaymentServiceInterface, ChatServiceInterface,
    DeliverymanServiceInterface, BundleItemServiceInterface, DisbursementServiceInterface, ReportServiceInterface, AuthServiceInterface {
  @override
  bool isNotificationActive() => true;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Profile extends ProfileController {
  _Profile() : super(profileServiceInterface: _Svc());
  @override
  profile.ProfileModel? get profileModel => profile.ProfileModel(
        bankName: 'State Bank of India', branch: 'Koramangala, Bengaluru', holderName: 'Lakshmi Narayana Rao', accountNo: '0044 2200 1188 7766',
        stores: profile.Store(id: 1, avgRating: 4.6, ratingCount: 128, module: profile.Module(moduleType: 'food')),
      );
  @override
  ModulePermissionModel? get modulePermission => ModulePermissionModel(
        deliveryman: true, deliverymanList: true, disbursementReport: true, walletMethod: true, expenseReport: true, vatReport: true,
      );
  @override
  Future<bool> trialWidgetShow({required String route}) async => true;
  @override
  Future<void> getProfile() async {}
}

class _Splash extends SplashController {
  _Splash() : super(splashServiceInterface: _Svc());
  @override
  config.ConfigModel? get configModel => config.ConfigModel(
        currencySymbol: '₹', currencySymbolDirection: 'left', digitAfterDecimalPoint: 2, storeReviewReply: true, digitalPayment: true,
        language: [config.Language(key: 'en', value: 'English'), config.Language(key: 'kn', value: 'Kannada')],
        activePaymentMethodList: [
          config.PaymentBody(getWay: 'razorpay', getWayTitle: 'Razorpay', getWayImageFullUrl: ''),
          config.PaymentBody(getWay: 'stripe', getWayTitle: 'Stripe', getWayImageFullUrl: ''),
        ],
      );
}

class _Auth extends AuthController {
  _Auth() : super(authServiceInterface: _Svc());
  @override
  bool isLoggedIn() => true;
}

class _Store extends StoreController {
  _Store() : super(storeServiceInterface: _Svc());
  @override
  bool get isSearching => false;
  @override
  List<ReviewModel>? get storeReviewList => _reviews();
  @override
  List<ReviewModel>? get searchReviewList => null;
  @override
  Future<void> getStoreReviewList(int? storeID, String? searchText, {bool willUpdate = true}) async {}
}

List<ReviewModel> _reviews() => [
      ReviewModel(id: 1, reviewId: '1042', itemName: 'Chicken Dum Biriyani with extra raita', rating: 5, customerName: 'Anil Kumar',
          createdAt: '2026-11-20T10:30:00.000000Z', comment: 'Tasted really good and arrived hot. The packing was neat and the portion was generous. Will order again soon, thank you so much for the quick delivery.', itemImageFullUrl: ''),
      ReviewModel(id: 2, reviewId: '1043', itemName: 'Paneer Butter Masala', rating: 3, customerName: 'Meera', reply: 'Thank you for the feedback',
          createdAt: '2026-11-18T10:30:00.000000Z', comment: 'Average.', itemImageFullUrl: ''),
    ];

class _Dm extends DeliveryManController {
  _Dm() : super(deliverymanServiceInterface: _Svc());
  @override
  List<DeliveryManModel>? get deliveryManList => [
        DeliveryManModel(id: 1, fName: 'Ravi', lName: 'Shankar Subramanian', active: 1, status: true, imageFullUrl: '', avgRating: 4.5, ratingCount: 12, ordersCount: 140, cashInHands: 2450),
        DeliveryManModel(id: 2, fName: 'Imran', lName: 'Khan', active: 0, status: true, imageFullUrl: '', avgRating: 3.8, ratingCount: 4, ordersCount: 9, cashInHands: 0),
      ];
  @override
  List<ReviewModel>? get dmReviewList => [
        ReviewModel(id: 1, rating: 5, comment: 'Very polite and quick.', createdAt: '2026-11-20T10:30:00.000000Z', customer: Customer(id: 1, fName: 'Anil', lName: 'Kumar')),
      ];
  @override
  Future<void> getDeliveryManList() async {}
  @override
  Future<void> getDeliveryManReviewList(int? id) async {}
  @override
  void setSuspended(bool value) {}
}

class _Bundle extends BundleItemController {
  _Bundle() : super(bundleItemServiceInterface: _Svc());
  @override
  List<BundlePackage>? get bundleList => [
        BundlePackage(id: 1, name: 'Family feast combo with biriyani and starters', basePrice: 1200, discountedPrice: 999, status: 1, visibilityStatus: 'running', itemCount: 5, imageFullUrl: '',
            items: [BundleItem(itemId: 1, name: 'Biriyani', unitPrice: 300, quantity: 2, imageFullUrl: ''), BundleItem(itemId: 2, name: 'Starter', unitPrice: 200, quantity: 1, imageFullUrl: '')]),
        BundlePackage(id: 2, name: 'Lunch box', basePrice: 200, discountedPrice: 200, status: 0, visibilityStatus: 'ended', itemCount: 2, imageFullUrl: ''),
      ];
  @override
  BundlePackage? get bundleDetails => BundlePackage(
        id: 1, name: 'Family feast combo with biriyani and starters', basePrice: 1200, discountedPrice: 999, discountPercentage: 16.75, status: 1, visibilityStatus: 'scheduled',
        itemCount: 2, imageFullUrl: '', startDate: '2026-11-20 10:00:00', endDate: '2026-12-20 10:00:00',
        items: [
          BundleItem(itemId: 1, name: 'Chicken Dum Biriyani', unitPrice: 300, quantity: 2, imageFullUrl: '', variationSummary: 'Size: Full', addOnSummary: 'Raita x1'),
          BundleItem(itemId: 2, name: 'Starter', unitPrice: 200, quantity: 1, imageFullUrl: ''),
        ],
      );
  @override
  Future<void> getBundleList({required String offset, String? search, bool isUpdate = true}) async {}
  @override
  Future<void> getBundleDetails(int id, {bool isUpdate = true}) async {}
}

class _Chat extends ChatController {
  _Chat() : super(chatServiceInterface: _Svc());
  @override
  ConversationsModel? get conversationModel => ConversationsModel(totalSize: 2, offset: 1, conversations: [
        Conversation(id: 1, senderType: 'vendor', receiverType: 'customer', unreadMessageCount: 2, lastMessageTime: '2026-11-20 10:30:00', receiver: User(id: 5, userId: 5, fName: 'Anil', lName: 'Kumar Subramanian Iyer', imageFullUrl: ''), lastMessage: LastMessage(senderId: 5)),
        Conversation(id: 2, senderType: 'vendor', receiverType: 'delivery_man', unreadMessageCount: 0, lastMessageTime: '2026-11-19 09:00:00', receiver: User(id: 6, fName: 'Ravi', lName: 'S', imageFullUrl: '')),
      ]);
  @override
  MessageModel? get messageModel => MessageModel(totalSize: 3, offset: 1, status: true,
      conversation: Conversation(id: 1, sender: User(id: 1, fName: 'Store', lName: 'Owner', imageFullUrl: ''), receiver: User(id: 5, fName: 'Anil', lName: 'Kumar', phone: '+91 98765 43210', imageFullUrl: '')),
      messages: [
        Message(id: 3, senderId: 1, message: 'Your order is on the way, please be ready to collect it in about ten minutes.', createdAt: '2026-11-20 10:40:00', isSeen: 1),
        Message(id: 2, senderId: 5, message: 'Thanks, how long will it take?', createdAt: '2026-11-20 10:35:00'),
        Message(id: 1, senderId: 5, message: 'Hi', createdAt: '2026-11-20 10:30:00'),
      ]);
  @override
  Future<void> getConversationList(int offset) async {}
  @override
  Future<void> getMessages(int offset, NotificationBodyModel notificationBody, User? user, int? conversationID, {bool firstLoad = false}) async {}
}

class _Disb extends DisbursementController {
  _Disb() : super(disbursementServiceInterface: _Svc());
  @override
  report.DisbursementReportModel? get disbursementReportModel => report.DisbursementReportModel(pending: 1200, completed: 54000.5, canceled: 0, disbursements: [
        report.Disbursements(id: 1, disbursementId: 10234, disbursementAmount: 4500, status: 'completed', createdAt: '2026-11-20T10:30:00.000000Z', withdrawMethod: report.WithdrawMethod(methodName: 'Bank transfer')),
        report.Disbursements(id: 2, disbursementId: 10235, disbursementAmount: 700, status: 'pending', createdAt: '2026-11-21T10:30:00.000000Z'),
        report.Disbursements(id: 3, disbursementId: 10236, disbursementAmount: 300, status: 'canceled', createdAt: '2026-11-22T10:30:00.000000Z', withdrawMethod: report.WithdrawMethod(methodName: 'UPI')),
      ]);
  @override
  method.DisbursementMethodBody? get disbursementMethodBody => method.DisbursementMethodBody(methods: [
        method.Methods(id: 1, methodName: 'Bank transfer', isDefault: true, methodFields: [
          method.MethodFields(userInput: 'account_number', userData: '0044220011887766'),
          method.MethodFields(userInput: 'ifsc_code', userData: 'SBIN0001234'),
        ]),
        method.Methods(id: 2, methodName: 'UPI', isDefault: false, methodFields: [method.MethodFields(userInput: 'upi_id', userData: 'lakshmi@upi')]),
      ]);
  @override
  bool get isDeleteLoading => false;
  @override
  Future<void> getDisbursementReport(int offset) async {}
}

class _Pay extends PaymentController {
  _Pay() : super(paymentServiceInterface: _Svc());
  @override
  Future<List<WidthDrawMethodModel>?> getWithdrawMethodList() async => null;
  @override
  int get paymentIndex => 1;
  @override
  String? get digitalPaymentName => 'razorpay';
  @override
  List<DropdownMenuItem<int>> get methodList => [const DropdownMenuItem<int>(value: 0, child: Text('Bank transfer')), const DropdownMenuItem<int>(value: 1, child: Text('UPI'))];
  @override
  int? get methodIndex => 0;
  @override
  void setMethod({bool isUpdate = true}) {}
}

class _Report extends ReportController {
  _Report() : super(reportServiceInterface: _Svc());
  @override
  EarningReportModel? get getEarningReportModel => EarningReportModel(
        summary: SummaryModel(
          totalEarningsWithAdminCommission: 125000, totalExpenses: 18000, netProfit: 107000, totalTransactionEarningCount: 42, totalTransactionExpenseCount: 12, totalTransactionSubscriptionCount: 1,
          breakdown: BreakdownSummaryModel(orderSales: 100000, taxCollected: 5000, packagingFeeCollected: 2000, adminCommission: 12000, discountOnItem: 3000, subscriptionFee: 3000),
        ),
        trends: TrendsModel(categories: ['Jan', 'Feb', 'Mar', 'Apr'], earningSeries: [1000, 4000, 2500, 6000], expenseSeries: [0, 0, 0, 0]),
        transactions: TransactionContainer(data: [
          TransactionModel(transactionId: 'TXN 10234', date: '20 Nov 2026', reference: 'Order #10234', badge: 'Commission', amount: 450.5, breakdown: {'order_sales': 500, 'tax': 20}, type: 'earning'),
          TransactionModel(transactionId: 'TXN 10235', date: '21 Nov 2026', reference: 'Order #10235 with a rather long reference text', badge: 'Discount', amount: 99, type: 'earning'),
        ]),
        totalSize: 2,
      );
  @override
  List<Expense>? get expenses => [
        Expense(id: 1, orderId: 10234, type: 'discount_on_item', amount: 120, createdAt: '2026-11-20 10:30:00'),
        Expense(id: 2, orderId: 10235, type: 'commission', amount: 8400.75, createdAt: '2026-11-21 10:30:00'),
      ];
  @override
  TaxReportModel? get taxReportModel => TaxReportModel(
        totalOrders: 48, totalOrderAmount: 125000, totalTax: 6250.5,
        taxSummary: [TaxSummary(taxName: 'GST', totalTax: 5000, taxLabel: '5'), TaxSummary(taxName: 'Service tax', totalTax: 1250.5, taxLabel: '2.5')],
      );
  @override
  List<Orders>? get orders => [
        Orders(id: 10234, orderAmount: 1200, totalTaxAmount: 60, createdAt: '2026-11-20T10:30:00.000000Z', orderTaxes: [OrderTaxes(taxName: 'GST'), OrderTaxes(taxName: 'Service tax')]),
        Orders(id: 10235, orderAmount: 300, totalTaxAmount: 0, createdAt: '2026-11-21T10:30:00.000000Z', orderTaxes: []),
      ];
  @override
  String? get from => '2026-01-01';
  @override
  String? get to => '2026-11-29';
  @override
  void initSetDate() {}
  @override
  void initTaxReportDate() {}
  @override
  void setFilter(String filter, {bool campaign = false, bool isEarningReport = false, bool isTaxReport = false, bool order = false, bool transaction = false}) {}
  @override
  Future<void> getExpenseList({required String offset, required String? from, required String? to, required String? searchText}) async {}
  @override
  Future<void> getEarningReport({required String offset, required String? from, required String? to, required String type, bool onlyTransaction = false}) async {}
  @override
  Future<void> getTaxReport({required String offset, required String? from, required String? to}) async {}
  @override
  String get type => 'earning';
}

void main() {
  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'), (MethodCall call) async => Directory.systemTemp.path,
    );
    final FontLoader roboto = FontLoader('Roboto');
    for (final String f in ['Regular', 'Medium', 'Bold']) {
      roboto.addFont(Future.value(ByteData.sublistView(File('assets/font/Roboto-$f.ttf').readAsBytesSync())));
    }
    await roboto.load();
    final FontLoader icons = FontLoader('MaterialIcons');
    icons.addFont(Future.value(ByteData.sublistView(File('C:/Users/Lenovo/fvm/versions/3.47.5/bin/cache/artifacts/material_fonts/materialicons-regular.otf').readAsBytesSync())));
    await icons.load();
  });

  void register() {
    Get.reset();
    Get.put<SplashController>(_Splash());
    Get.put<LocalizationController>(_Loc());
    Get.put<ProfileController>(_Profile());
    Get.put<AuthController>(_Auth());
    Get.put<StoreController>(_Store());
    Get.put<DeliveryManController>(_Dm());
    Get.put<BundleItemController>(_Bundle());
    Get.put<ChatController>(_Chat());
    Get.put<DisbursementController>(_Disb());
    Get.put<PaymentController>(_Pay());
    Get.put<ReportController>(_Report());
  }

  /// Opens [screen] and reports whether Flutter threw anything while laying it out (an overflow stripe is an exception).
  Future<GlobalKey> open(WidgetTester tester, Widget Function() screen, {bool dark = false, double width = 393, double height = 800, double scale = 1}) async {
    register();
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final GlobalKey key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(
      key: key,
      child: MediaQuery(
        data: MediaQueryData(size: Size(width, height), textScaler: TextScaler.linear(scale)),
        child: GetMaterialApp(theme: dark ? dark_theme.dark : light_theme.light, home: screen()),
      ),
    ));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    return key;
  }

  Future<void> shot(WidgetTester tester, GlobalKey key, String name) async {
    await tester.runAsync(() async {
      final RenderRepaintBoundary b = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final ui.Image img = await b.toImage(pixelRatio: 2);
      final ByteData? data = await img.toByteData(format: ui.ImageByteFormat.png);
      File('$_shots/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  /// Every page is opened at 320 and 393 wide, light and dark, with text at 1.4 times: no exception may be thrown.
  void look(String name, Widget Function() screen, {bool takeShots = true, double height = 800}) {
    for (final double width in [320, 393]) {
      for (final bool dark in [false, true]) {
        testWidgets('$name - ${width.toInt()} wide, ${dark ? 'dark' : 'light'}, text 1.4x', (tester) async {
          final GlobalKey key = await open(tester, screen, dark: dark, width: width, height: height, scale: 1.4);
          expect(tester.takeException(), isNull);
          if(takeShots && width == 393) {
            await shot(tester, key, '${name}_${dark ? 'dark' : 'light'}');
          }
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 1));
        });
      }
    }
  }

  Widget sheet(Widget child) => Scaffold(body: Align(alignment: Alignment.bottomCenter, child: child));
  Widget dialog(Widget child) => Scaffold(body: Center(child: child));

  // ---------------------------------------------------------------- reviews
  look('review_list', () => const CustomerReviewScreen());
  look('review_reply', () => ReviewReplyScreen(isGiveReply: true, review: _reviews().first, storeReviewReplyStatus: true));
  look('review_view', () => ReviewReplyScreen(isGiveReply: false, review: _reviews().last, storeReviewReplyStatus: true));
  look('review_pieces', () => Scaffold(body: ListView(padding: const EdgeInsets.all(16), children: [
        const ReviewSummaryWidget(avgRating: 4.5, totalReviews: 128, ratingBreakdown: [80, 30, 10, 5, 3]),
        const SizedBox(height: 12),
        ReviewCardWidget(review: _reviews().first),
        const SizedBox(height: 12),
        const CustomerReviewScreenShimmer(),
      ])), takeShots: false);

  // ---------------------------------------------------------------- delivery man
  look('deliveryman_list', () => const DeliveryManScreen());
  look('deliveryman_details', () => DeliveryManDetailsScreen(deliveryMan: _Dm().deliveryManList!.first));

  // ---------------------------------------------------------------- bundle
  look('bundle_list', () => const BundlePackageListScreen());
  look('bundle_details', () => const BundleItemDetailsScreen(bundleId: 1));

  // ---------------------------------------------------------------- chat
  look('chat_conversations', () => const ConversationScreen());
  look('chat_messages', () => ChatScreen(
        notificationBody: NotificationBodyModel(customerId: 5, type: 'customer'), user: null, conversationId: 1));
  look('chat_image_dialog', () => dialog(const ImageDialogWidget(imageUrl: '')), takeShots: false);
  look('chat_bubble_files', () => Scaffold(body: SingleChildScrollView(child: MessageBubbleWidget(
        message: Message(id: 9, senderId: 1, message: 'See the attached menu', filesFullUrl: ['https://x.test/a.pdf', 'https://x.test/b.mp4'], createdAt: '2026-11-20 10:40:00', isSeen: 0),
        user: User(id: 5, fName: 'A', lName: 'B', imageFullUrl: ''), sender: User(id: 1, imageFullUrl: ''), userType: 'customer'))), takeShots: false);

  // ---------------------------------------------------------------- disbursement
  look('disbursement_menu', () => const DisbursementMenuScreen());
  look('disbursement_history', () => const DisbursementScreen());
  look('disbursement_methods', () => const WithdrawMethodScreen(isFromDashboard: true));
  look('disbursement_dialogs', () => dialog(Column(mainAxisSize: MainAxisSize.min, children: [
        WithdrawMethodAttentionDialogWidget(isFromDashboard: true),
      ])), takeShots: true);
  look('disbursement_info_dialog', () => dialog(PaymentInformationDialogWidget(disbursement: _Disb().disbursementReportModel!.disbursements!.first)));
  look('disbursement_confirm_dialog', () => dialog(const ConfirmDialogWidget(id: 1)));
  look('disbursement_status_cards', () => Scaffold(body: SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
        DisbursementStatusCardWidget(amount: 1200, text: 'Pending disbursements', isPending: true, pendingToolTip: JustTheController()),
        DisbursementStatusCardWidget(amount: 54000.5, text: 'Completed disbursements', isCompleted: true, completeToolTip: JustTheController()),
        DisbursementStatusCardWidget(amount: 0, text: 'Canceled transactions', isCanceled: true, canceledToolTip: JustTheController()),
      ]))), takeShots: false);

  // ---------------------------------------------------------------- payment
  look('payment_bank_info', () => const BankInfoScreen());
  look('payment_success', () => const PaymentSuccessfulScreen(success: true, isWalletPayment: true));
  look('payment_failed', () => const PaymentSuccessfulScreen(success: false, isWalletPayment: true), takeShots: false);
  look('payment_cancel_dialog', () => dialog(const FundPaymentDialogWidget()));
  look('payment_add_bank_sheet', () => sheet(const AddBankBottomSheetWidget()));
  look('payment_edit_bank_sheet', () => sheet(const AddBankBottomSheetWidget(bankName: 'SBI', branchName: 'MG Road', holderName: 'Lakshmi', accountNo: '1234')), takeShots: false);
  look('payment_method_sheet', () => sheet(const PaymentMethodBottomSheetWidget(isWalletPayment: true)));
  look('payment_withdraw_sheet', () => sheet(const WithdrawRequestBottomSheetWidget()));

  // ---------------------------------------------------------------- reports
  look('report_earning', () => const EarningReportScreen(), height: 1400);
  look('report_expense', () => const ExpenseScreen());
  look('report_tax', () => const TaxReportScreen(), height: 1100);
  look('report_sources_sheet', () => sheet(EarningSourcesBottomSheet(index: 0)));
}
