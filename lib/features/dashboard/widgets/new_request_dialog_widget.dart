import 'dart:async';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback, SystemUiOverlayStyle;
import 'package:get/get.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/common/widgets/order_widget.dart' show OrderWidget;
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_details_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_store/features/order/helper/eta_helper.dart';
import 'package:sixam_mart_store/features/order/helper/order_countdown.dart';
import 'package:sixam_mart_store/features/order/helper/order_status_actions.dart';
import 'package:sixam_mart_store/features/order/widgets/live_countdown_widget.dart';
import 'package:sixam_mart_store/features/order/widgets/cancellation_dialogue_widget.dart';
import 'package:sixam_mart_store/features/order/widgets/order_action_buttons_widget.dart';
import 'package:sixam_mart_store/features/order/widgets/order_card_items_widget.dart';
import 'package:sixam_mart_store/features/order/widgets/order_card_tokens.dart';
import 'package:sixam_mart_store/features/rental_module/trips/screens/trip_details_screen.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/helper/alarm_sound_helper.dart';
import 'package:sixam_mart_store/helper/notification_helper.dart' show ensureNewOrderAlarm, silenceNewOrderAlarm;
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/app_constants.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// What the vendor sees when a new order arrives: a full page over whatever screen the app is on (the way the Swiggy / Zomato partner
/// apps do it). It opens when the order arrives while the app is open, and when the app is opened or brought to the front while an
/// order is still waiting (see [NewRequestDialogWidget.showWaitingOrder]).
///
///   (bell)  New Order Arrived
///   +-----------------------------------------------------+
///   | Order ID: #100154                          2:49 PM  |
///   | [img] 2 x Chicken Dum Biryani                 Rs 360 |
///   | (Send cutlery)             VEG ONLY ORDER            |
///   | Total bill  [PAID]                            Rs 390 |
///   +-----------------------------------------------------+
///   | Home delivery - Priya - 12, Park Street ...          |
///   | Delivery time: Deliver by today, 8:57 PM             |
///   +-----------------------------------------------------+
///   ( Swipe to accept order  >>> )          <- stay at the bottom
///   [ Cancel ]
///
/// The seller has to answer: there is no cross, the back button does nothing and the alarm rings (nothing is rejected by
/// itself; a 3-minute "Accept within mm:ss" countdown sits above the swipe bar) until the order is accepted or rejected - or until it is no longer waiting (the customer cancelled it), when the page stops
/// ringing and offers "View order". Swiping to accept asks for the preparation time in a dialog (kitchens) and then moves the order
/// straight to Cooking; Reject asks for the reason. The order is read from the server when the page opens; until it arrives (or if it
/// cannot be read, e.g. no network) the page offers "View order", so the vendor is never left without a way in.
///
/// Trips (rental) and bookings (service) have no items or preparation time, so they keep the short pop-up.
class NewRequestDialogWidget extends StatefulWidget {
  final int orderId;
  /// False in tests (no sound).
  final bool alarm;
  /// The clock the accept countdown reads (a fixed one in tests).
  final DateTime Function()? now;

  const NewRequestDialogWidget({super.key, required this.orderId, this.alarm = true, this.now});

  /// How often the page asks the server whether the order is still waiting (the customer may cancel it, or another phone may answer).
  static const Duration checkEvery = Duration(seconds: 8);

  /// Orders older than this are not put on the page when the app is opened (they are in the Pending list).
  static const Duration waitingOrderMaxAge = Duration(minutes: 60);

  static bool _pageIsOpen = false;
  static final Set<int> _alreadyShown = <int>{};

  /// How the alarm is started and stopped (replaced in tests, which have no phone to ring).
  static Future<bool> Function(int orderId) alarmStarter = ensureNewOrderAlarm;
  static Future<void> Function() alarmStopper = silenceNewOrderAlarm;

  /// Opens the page for this order - unless the page is already open (the next waiting order follows when it closes). This is
  /// the one way the page is opened, whether the order arrived while the app was open or while it was in the background.
  static Future<void> show(int orderId) async {
    if(_pageIsOpen) {
      return;
    }
    _pageIsOpen = true;
    _alreadyShown.add(orderId);
    try {
      /// useSafeArea: false - the page paints itself edge to edge (under the status bar) and keeps clear of it on its own
      await Get.dialog(NewRequestDialogWidget(orderId: orderId), useSafeArea: false);
    } finally {
      _pageIsOpen = false;
    }
    await showWaitingOrder();
  }

  /// Opens the page for a recent Pending order the seller has not seen on it yet. Called when the app is opened or brought back to
  /// the front: an order that arrived while the app was in the background only rang the alarm, so this is what shows it.
  static Future<void> showWaitingOrder() async {
    try {
      if(_pageIsOpen || !Get.find<AuthController>().isLoggedIn()) {
        return;
      }
      final String module = Get.find<AuthController>().getModuleType();
      if(module == 'rental' || module == AppConstants.service) {
        return;
      }
      final OrderController controller = Get.find<OrderController>();
      await controller.getCurrentOrders();
      if(_pageIsOpen) {
        return;
      }
      final List<OrderModel> pending = controller.runningOrders?.firstWhereOrNull((tab) => tab.status == 'pending')?.orderList ?? <OrderModel>[];
      final DateTime now = DateTime.now();
      for(final OrderModel order in pending) {
        final int? id = order.id;
        final DateTime? placed = EtaHelper.parseServerTime(order.createdAt);
        if(id == null || _alreadyShown.contains(id) || !OrderActionButtonsWidget.canConfirm(order)) {
          continue;
        }
        if(placed != null && now.difference(placed) > waitingOrderMaxAge) {
          continue;
        }
        await show(id);
        return;
      }
    } catch(e) {
      debugPrint('new order page: waiting order not shown: $e');
    }
  }

  @override
  State<NewRequestDialogWidget> createState() => _NewRequestDialogWidgetState();
}

class _NewRequestDialogWidgetState extends State<NewRequestDialogWidget> with SingleTickerProviderStateMixin {
  Timer? _timer;
  Timer? _check;
  AudioPlayer? _audioPlayer;
  late final AnimationController _pulse;

  OrderModel? _order;
  List<OrderDetailsModel>? _items;
  bool _itemsFailed = false;
  bool _accepting = false;

  late final bool _isRental = Get.find<AuthController>().getModuleType() == 'rental';
  late final bool _isService = Get.find<AuthController>().getModuleType() == AppConstants.service;

  /// Only a regular order has items and an Accept step; trips and bookings are opened to be handled.
  bool get _isPlainOrder => !_isRental && !_isService;

  /// Kitchens that give a preparation time (food): Accept asks for it, and the order goes straight to Cooking.
  bool get _asksPreparationTime {
    final OrderModel? order = _order;
    return order != null && (Get.find<SplashController>().getModuleConfig(order.moduleType).newVariation ?? false);
  }

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();
    if(widget.alarm) {
      _startAlarm();
    }
    if(_isPlainOrder) {
      _loadOrder();
      _check = Timer.periodic(NewRequestDialogWidget.checkEvery, (_) => _checkStillWaiting());
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _check?.cancel();
    _audioPlayer?.dispose();
    _pulse.dispose();
    super.dispose();
  }

  /// The alarm rings in the background service, not in this page: it keeps ringing (and keeps its notification) if the seller closes
  /// the app or swipes it away, and goes on until the order is accepted, rejected or no longer waiting. Only if the service cannot
  /// start does the page ring by itself.
  Future<void> _startAlarm() async {
    final bool inService = await NewRequestDialogWidget.alarmStarter(widget.orderId);
    if(!inService && mounted && _timer == null) {
      _ring();
      _timer = Timer.periodic(const Duration(seconds: 3), (timer) => _ring());
    }
  }

  void _stopAlarm() {
    _timer?.cancel();
    _timer = null;
    _audioPlayer?.stop();
    if(widget.alarm) {
      NewRequestDialogWidget.alarmStopper();
    }
  }

  Future<void> _ring() async {
    final AudioPlayer? player = await AlarmSound.ring(_audioPlayer);
    if(!mounted) {
      player?.dispose();
      return;
    }
    _audioPlayer = player;
    AlarmSound.buzz();
  }

  Future<void> _loadOrder() async {
    try {
      final OrderController controller = Get.find<OrderController>();
      final OrderModel? order = await controller.fetchOrderForAlert(widget.orderId);
      if(order == null || !mounted) {
        return;
      }
      setState(() => _order = order);

      await _loadItems(order);
    } catch (e) {
      debugPrint('new order page: order #${widget.orderId} not loaded: $e');
    }
  }

  /// The dishes. The Home list may already be reading the same order, in which case loadOrderItems returns at once with nothing
  /// stored yet - so this looks again, and again, instead of giving up; after a few tries it says so and offers "Try again".
  Future<void> _loadItems(OrderModel order) async {
    final OrderController controller = Get.find<OrderController>();
    for(int attempt = 0; attempt < 6 && mounted; attempt++) {
      await controller.loadOrderItems(order);
      final List<OrderDetailsModel>? items = controller.cachedOrderItems(order);
      if(items != null) {
        if(mounted) {
          setState(() {
            _items = items;
            _itemsFailed = false;
          });
        }
        return;
      }
      await Future.delayed(Duration(milliseconds: attempt == 0 ? 700 : 1500));
    }
    if(mounted) {
      setState(() => _itemsFailed = true);
    }
  }

  void _retryItems() {
    final OrderModel? order = _order;
    if(order == null) {
      return;
    }
    setState(() => _itemsFailed = false);
    _loadItems(order);
  }

  /// The order can leave "waiting" while the page is open (the customer cancels, or it is answered on another phone). The page then
  /// stops ringing and offers "View order" instead of Accept / Reject.
  Future<void> _checkStillWaiting() async {
    if(_accepting || !mounted || _order == null) {
      return;
    }
    try {
      final OrderModel? fresh = await Get.find<OrderController>().fetchOrderForAlert(widget.orderId);
      if(fresh == null || !mounted || _accepting) {
        return;
      }
      if(!OrderActionButtonsWidget.canConfirm(fresh)) {
        _stopAlarm();
        setState(() => _order = fresh);
      } else if(widget.alarm && _timer == null) {
        /// still waiting: make sure the alarm is still going (tapping its notification stops it)
        NewRequestDialogWidget.alarmStarter(widget.orderId);
      }
    } catch(e) {
      debugPrint('new order page: status check failed: $e');
    }
  }

  /// Closes this page itself. (Not Get.back(): while a message such as "order cancelled" is still showing, Get.back() only
  /// dismisses that message and leaves the page open.)
  void _close() {
    _stopAlarm();
    if(mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
      Navigator.of(context).pop();
    }
  }

  void _viewOrder() {
    _stopAlarm();
    if(Get.isDialogOpen ?? false) {
      Get.back();
    }
    if(_isRental) {
      Get.offAll(() => TripDetailsScreen(tripId: widget.orderId, fromNotification: true));
    } else if(_isService) {
      Get.offAllNamed(RouteHelper.getBookingDetailsRoute(widget.orderId, fromNotification: true));
    } else {
      Get.offAllNamed(RouteHelper.getOrderDetailsRoute(widget.orderId, fromNotification: true));
    }
  }

  /// Accept (the slide). Kitchens that give a preparation time first ask for it in the same dialog the order cards use (15 / 30 / 60 / 90
  /// min or typed); the order is then accepted AND moved to Cooking, and this page closes. Other stores just confirm. If the seller backs
  /// out of the dialog, or the order cannot be accepted, the page stays - still ringing - and the knob returns so it can be slid again.
  Future<void> _accept() async {
    final OrderModel? order = _order;
    if(_accepting || order == null) {
      return;
    }
    setState(() => _accepting = true);
    try {
      if(_asksPreparationTime) {
        final bool done = await OrderStatusActions.confirm(order);
        if(done && mounted) {
          _close();
        }
      } else {
        /// closes this page itself when it works
        await Get.find<OrderController>().updateOrderStatus(widget.orderId, AppConstants.confirmed);
      }
    } finally {
      if(mounted) {
        setState(() => _accepting = false);
      }
    }
  }

  /// Reject: asks for the reason first (the same list as everywhere); once the order is cancelled this page closes too.
  Future<void> _reject() async {
    if(_accepting) {
      return;
    }
    Get.find<OrderController>().setOrderCancelReason('');
    final dynamic cancelled = await Get.dialog(CancellationDialogueWidget(orderId: widget.orderId, back: false));
    if(cancelled == true && mounted) {
      _close();
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isPlainOrder ? _buildPage(context) : _buildShortPopup(context);
  }

  // ----------------------------------------------------------------------------------------------------------------------------
  // the full page (regular orders)
  // ----------------------------------------------------------------------------------------------------------------------------

  Widget _buildPage(BuildContext context) {
    final OrderCardColors c = OrderCardColors.of(context);
    final ThemeData theme = Theme.of(context);
    final OrderModel? order = _order;
    final bool canAccept = order != null && OrderActionButtonsWidget.canConfirm(order);
    final bool canReject = canAccept && (Get.find<SplashController>().configModel?.canceledByStore ?? false);

    /// While the order is waiting the seller has to answer it (Accept or Reject): no cross, and the back button does nothing.
    final SystemUiOverlayStyle overlay = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: c.dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: c.dark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: c.card,
      systemNavigationBarIconBrightness: c.dark ? Brightness.light : Brightness.dark,
    );

    return PopScope(
      canPop: !canAccept,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: overlay,
        child: Dialog.fullscreen(
        backgroundColor: theme.scaffoldBackgroundColor,
        child: Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(children: [

                  /// top: bell, title
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 16, 6),
                    child: Row(children: [
                      _SmallBell(animation: _pulse, color: _pageBlue(c)),
                      const SizedBox(width: 10),
                      Expanded(child: Text('new_order_arrived'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 20, color: c.text))),
                      if(!canAccept)
                        Material(
                          color: c.chip, shape: const CircleBorder(),
                          child: InkWell(
                            key: const ValueKey('new_order_close'),
                            customBorder: const CircleBorder(), onTap: _close,
                            child: Padding(padding: const EdgeInsets.all(9), child: Icon(Icons.close_rounded, size: 22, color: c.text)),
                          ),
                        ),
                    ]),
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        _OrderCard(orderId: widget.orderId, order: order, items: _items, itemsFailed: _itemsFailed, onRetryItems: _retryItems, colors: c),
                        if(order != null) ...[
                          if((order.orderNote ?? '').trim().isNotEmpty) ...[
                            const SizedBox(height: 14),
                            _NoteCard(note: order.orderNote!.trim(), colors: c),
                          ],
                          const SizedBox(height: 14),
                          _DeliveryCard(order: order, colors: c),
                          if(canReject) ...[
                            const SizedBox(height: 20),
                            _AnswerButton(
                              key: const ValueKey('new_order_reject'),
                              label: 'cancel'.tr, kind: _AnswerKind.reject, colors: c, onTap: _accepting ? null : _reject,
                            ),
                          ],
                        ],
                      ]),
                    ),
                  ),

                  /// bottom: the answer - slide to accept, or reject
                  Container(
                    padding: EdgeInsets.fromLTRB(16, 14, 16, 16 + MediaQuery.viewPaddingOf(context).bottom),
                    decoration: BoxDecoration(
                      color: c.card,
                      border: Border(top: BorderSide(color: c.border)),
                      boxShadow: c.dark ? null : const [BoxShadow(color: Color(0x14101814), blurRadius: 14, offset: Offset(0, -4))],
                    ),
                    child: canAccept
                        ? Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                            /// the 3 minutes the seller has to answer, counting down right above the bar
                            if(OrderCountdown.acceptDeadline(order) != null) ...[
                              _AcceptCountdown(key: const ValueKey('accept_countdown'), deadline: OrderCountdown.acceptDeadline(order)!, colors: c, now: widget.now),
                              const SizedBox(height: 12),
                            ],
                            _SlideToAccept(
                              key: const ValueKey('new_order_accept'),
                              label: 'swipe_to_accept'.tr, colors: c, busy: _accepting, onAccepted: _accept,
                            ),
                          ])
                        : _AnswerButton(
                            key: const ValueKey('new_order_view'),
                            label: 'view_order'.tr, kind: _AnswerKind.accept, colors: c, onTap: _viewOrder,
                          ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }

  // ----------------------------------------------------------------------------------------------------------------------------
  // the short pop-up (trips and bookings)
  // ----------------------------------------------------------------------------------------------------------------------------

  Widget _buildShortPopup(BuildContext context) {
    final OrderCardColors c = OrderCardColors.of(context);

    return Dialog(
      backgroundColor: c.card,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [

            Center(child: _RingingBell(animation: _pulse, color: c.green)),
            const SizedBox(height: 18),

            Text(
              _isRental ? 'new_trip_booked_title'.tr : 'new_booking_title'.tr,
              textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 22, color: c.text),
            ),
            const SizedBox(height: 6),
            Text(
              '#${widget.orderId}  ·  ${'just_now'.tr}',
              textAlign: TextAlign.center, style: robotoMedium.copyWith(fontSize: 13, color: c.muted),
            ),
            const SizedBox(height: 10),
            Text(
              _isRental ? 'new_trip_booked'.tr : 'new_order_placed'.tr,
              textAlign: TextAlign.center, style: robotoRegular.copyWith(fontSize: 14, height: 1.4, color: c.muted),
            ),
            const SizedBox(height: 20),

            _AnswerButton(label: 'view_order'.tr, kind: _AnswerKind.accept, colors: c, onTap: _viewOrder),

            const SizedBox(height: 12),
            Text(
              'customer_is_waiting'.tr, textAlign: TextAlign.center,
              style: robotoRegular.copyWith(fontSize: 12, color: c.mutedSoft),
            ),
          ]),
        ),
      ),
    );
  }
}

/// The blue of the New Order page: the card header, the bell, the swipe bar, the icons and the "View order" button. (The accept
/// countdown keeps its own green and red, and the veg / cutlery marks keep their food colours.)
Color _pageBlue(OrderCardColors c) => c.dark ? const Color(0xFF6EA8FF) : const Color(0xFF1D4ED8);

/// A small bell in a blue disc with a spreading ring - the page title's icon.
class _SmallBell extends StatelessWidget {
  final Animation<double> animation;
  final Color color;
  const _SmallBell({required this.animation, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44, height: 44,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          final double t = animation.value;
          return Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
            Opacity(
              opacity: (1 - t) * 0.5,
              child: Container(width: 34 + 10 * t, height: 34 + 10 * t, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color, width: 2))),
            ),
            Container(
              width: 34, height: 34,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              child: Transform.rotate(
                angle: t < 0.35 ? 0.35 * (1 - t / 0.35) * ((t * 24).floor().isEven ? 1 : -1) : 0,
                child: const Icon(Icons.notifications_active_rounded, color: Colors.white, size: 19),
              ),
            ),
          ]);
        },
      ),
    );
  }
}

/// A bell inside a soft green disc, with two rings that spread out and fade - it reads as "something just happened".
/// (Used by the short pop-up for trips and bookings.)
class _RingingBell extends StatelessWidget {
  final Animation<double> animation;
  final Color color;
  const _RingingBell({required this.animation, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 104, height: 104,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          Widget ring(double offset) {
            final double t = (animation.value + offset) % 1.0;
            return Opacity(
              opacity: (1 - t) * 0.5,
              child: Container(
                width: 64 + 40 * t, height: 64 + 40 * t,
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color, width: 2)),
              ),
            );
          }

          return Stack(alignment: Alignment.center, children: [
            ring(0), ring(0.5),
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              child: Transform.rotate(
                /// a short shake in the first third of every cycle, then still
                angle: animation.value < 0.35 ? 0.35 * (1 - animation.value / 0.35) * ((animation.value * 24).floor().isEven ? 1 : -1) : 0,
                child: const Icon(Icons.notifications_active_rounded, color: Colors.white, size: 32),
              ),
            ),
          ]);
        },
      ),
    );
  }
}

/// A white rounded card of the page.
class _Card extends StatelessWidget {
  final OrderCardColors colors;
  final Widget child;
  final EdgeInsetsGeometry padding;
  const _Card({required this.colors, required this.child, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: colors.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: colors.border),
        boxShadow: colors.dark ? null : const [BoxShadow(color: Color(0x0F101814), blurRadius: 14, offset: Offset(0, 5))],
      ),
      child: child,
    );
  }
}

/// The order itself, in the same look as the order cards on Home: an orange band on top with the order number, the time and how many
/// items; then every dish (picture, veg mark, quantity, name, extras, price); cutlery / veg-only tags; and the total in a soft grey
/// panel with how it is paid. Grey bars while the order is still being read.
class _OrderCard extends StatelessWidget {
  final int orderId;
  final OrderModel? order;
  final List<OrderDetailsModel>? items;
  final bool itemsFailed;
  final VoidCallback onRetryItems;
  final OrderCardColors colors;
  const _OrderCard({required this.orderId, required this.order, required this.items, required this.itemsFailed, required this.onRetryItems, required this.colors});

  static String? paymentTag(String? method) {
    switch(method) {
      case 'cash_on_delivery': return 'cod'.tr.toUpperCase();
      case 'digital_payment': return 'paid_online'.tr.toUpperCase();
      case 'wallet': return 'wallet_payment'.tr.toUpperCase();
      case 'cash': return 'cash'.tr.toUpperCase();
      default: return (method ?? '').isEmpty ? null : method!.replaceAll('_', ' ').toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final OrderCardColors c = colors;
    final OrderStatusStyle status = OrderStatusStyle.of('confirmed', dark: c.dark);
    final List<OrderDetailsModel> lines = items ?? const <OrderDetailsModel>[];
    final DateTime? placed = order == null ? null : EtaHelper.parseServerTime(order!.createdAt);
    final String? tag = order == null ? null : paymentTag(order!.paymentMethod);
    final bool vegOnly = order?.moduleType == 'food' && lines.isNotEmpty && lines.every((OrderDetailsModel item) => item.itemDetails?.veg == 1);
    final bool cutlery = order?.cutlery ?? false;
    final bool loadingItems = order == null || (items == null && order!.prescriptionOrder != true);

    Widget chip({required IconData icon, required String text, required Color color}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(color: color.withValues(alpha: c.dark ? 0.16 : 0.09), borderRadius: BorderRadius.circular(10), border: Border.all(color: color.withValues(alpha: 0.4))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 6),
        Flexible(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 12, color: color))),
      ]),
    );

    return _Card(
      colors: c,
      padding: EdgeInsets.zero,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

        /// the orange band: order number, time, how many items
        Container(
          padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
          decoration: BoxDecoration(gradient: status.gradient, borderRadius: const BorderRadius.vertical(top: Radius.circular(19))),
          child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${'order'.tr} #$orderId', maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 18, color: Colors.white)),
              const SizedBox(height: 3),
              Row(children: [
                Icon(Icons.access_time_rounded, size: 14, color: Colors.white.withValues(alpha: 0.9)),
                const SizedBox(width: 5),
                Flexible(child: Text(
                  placed == null ? 'just_now'.tr : DateFormat('h:mm a').format(placed),
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: robotoMedium.copyWith(fontSize: 13, color: Colors.white.withValues(alpha: 0.92)),
                )),
              ]),
            ])),
            if(lines.isNotEmpty) ...[
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: Text('${lines.length} ${(lines.length == 1 ? 'item' : 'items').tr}', maxLines: 1, style: robotoBold.copyWith(fontSize: 12.5, color: status.badgeText)),
              ),
            ],
          ]),
        ),

        /// the dishes
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: loadingItems
              ? Padding(padding: const EdgeInsets.only(top: 14), child: itemsFailed ? _ItemsRetry(colors: c, onRetry: onRetryItems) : const _Bars())
              : Column(children: [
                  for(int i = 0; i < lines.length; i++) ...[
                    if(i > 0) Divider(height: 1, color: c.border),
                    _ItemLine(item: lines[i], colors: c, showFoodMark: order?.moduleType == 'food'),
                  ],
                ]),
        ),

        /// cutlery / veg only
        if(order != null && (cutlery || vegOnly))
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 14),
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              if(cutlery) chip(icon: Icons.restaurant_rounded, text: 'send_cutlery'.tr, color: c.green),
              if(vegOnly) chip(icon: Icons.eco_rounded, text: 'veg_only_order'.tr, color: c.veg),
            ]),
          )
        else
          const SizedBox(height: 4),

        /// the total, in a soft grey panel
        if(order != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: BoxDecoration(color: c.moreBackground, borderRadius: BorderRadius.circular(14)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('total_bill'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 15, color: c.text)),
                  if(tag != null) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(color: c.chip, borderRadius: BorderRadius.circular(6)),
                      child: Text(tag, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 11, color: c.chipText)),
                    ),
                  ],
                ])),
                const SizedBox(width: 10),
                Text(PriceConverterHelper.convertPrice(order!.orderAmount), textDirection: TextDirection.ltr, style: robotoBlack.copyWith(fontSize: 24, color: c.text)),
              ]),
            ),
          ),
      ]),
    );
  }
}

/// One dish: a bigger picture, then (veg mark) "2 x name", "2 x unit price" and extras (size, add-ons) under it, and the line price on
/// the right - all centred on the picture.
class _ItemLine extends StatelessWidget {
  final OrderDetailsModel item;
  final OrderCardColors colors;
  final bool showFoodMark;
  const _ItemLine({required this.item, required this.colors, required this.showFoodMark});

  @override
  Widget build(BuildContext context) {
    final OrderCardColors c = colors;
    final String extras = OrderCardItemsWidget.extrasText(item);
    final String? image = item.itemDetails?.imageFullUrl;
    final int? veg = item.itemDetails?.veg;
    final int quantity = item.quantity ?? 1;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CustomImageWidget(image: (image ?? '').isNotEmpty ? image! : Images.image, height: 58, width: 58, fit: BoxFit.cover),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            if(showFoodMark && veg != null) ...[
              Container(
                width: 14, height: 14, alignment: Alignment.center,
                decoration: BoxDecoration(border: Border.all(color: veg == 1 ? c.veg : c.nonVeg, width: 1.4), borderRadius: BorderRadius.circular(3)),
                child: Container(width: 7, height: 7, decoration: BoxDecoration(color: veg == 1 ? c.veg : c.nonVeg, shape: BoxShape.circle)),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(child: Text.rich(
              TextSpan(children: [
                TextSpan(text: '$quantity × ', style: robotoBlack.copyWith(color: _pageBlue(c))),
                TextSpan(text: item.itemDetails?.name ?? item.bundleName ?? ''),
              ]),
              maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 15.5, height: 1.3, color: c.text),
            )),
          ]),
          const SizedBox(height: 3),
          Text(
            '$quantity × ${PriceConverterHelper.convertPrice(item.price)}',
            textDirection: TextDirection.ltr, style: robotoRegular.copyWith(fontSize: 12.5, color: c.mutedSoft),
          ),
          if(extras.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(extras, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, height: 1.35, color: c.muted)),
          ],
        ])),
        const SizedBox(width: 12),
        Text(
          PriceConverterHelper.convertPrice(OrderCardItemsWidget.linePrice(item)),
          textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 16, color: c.text),
        ),
      ]),
    );
  }
}

/// Where the order goes (customer and address, or "take away") and when it should get there.
class _DeliveryCard extends StatelessWidget {
  final OrderModel order;
  final OrderCardColors colors;
  const _DeliveryCard({required this.order, required this.colors});

  /// "Deliver by today, 8:57 AM" / "Scheduled for tomorrow, 1:30 PM" / "As soon as possible" (null for take-away).
  static ({String text, bool late})? deliveryTime(OrderModel order) {
    if(order.orderType == 'take_away') {
      return null;
    }
    final DateTime? scheduled = order.scheduled == 1 ? EtaHelper.parseServerTime(order.scheduleAt) : null;
    if(scheduled != null) {
      return (text: '${'scheduled_for'.tr} ${OrderWidget.momentText(scheduled)}', late: false);
    }
    final ({DateTime at, bool overdue})? due = EtaHelper.deliveryMoment(order);
    if(due != null) {
      return due.overdue
          ? (text: 'overdue_was_due'.trParams({'time': OrderWidget.momentText(due.at, pastMoment: true)}), late: true)
          : (text: '${'deliver_by'.tr} ${OrderWidget.momentText(due.at)}', late: false);
    }
    return (text: 'as_soon_as_possible'.tr, late: false);
  }

  @override
  Widget build(BuildContext context) {
    final OrderCardColors c = colors;
    final bool takeAway = order.orderType == 'take_away';
    final String name = (order.deliveryAddress?.contactPersonName ?? '').trim().isNotEmpty
        ? order.deliveryAddress!.contactPersonName!.trim()
        : '${order.customer?.fName ?? ''} ${order.customer?.lName ?? ''}'.trim();
    final String address = (order.deliveryAddress?.address ?? '').trim();
    final ({String text, bool late})? when = deliveryTime(order);

    Widget tile(IconData icon, Color tint) => Container(
      width: 42, height: 42, alignment: Alignment.center,
      decoration: BoxDecoration(color: tint.withValues(alpha: c.dark ? 0.2 : 0.1), borderRadius: BorderRadius.circular(13)),
      child: Icon(icon, size: 22, color: tint),
    );

    return _Card(
      colors: c,
      padding: EdgeInsets.zero,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            tile(takeAway ? Icons.storefront_rounded : Icons.location_on_rounded, _pageBlue(c)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(takeAway ? 'take_away'.tr : 'home_delivery'.tr, style: robotoMedium.copyWith(fontSize: 12.5, color: c.muted)),
              if(name.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 16, color: c.text)),
              ],
              if(!takeAway && address.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(address, maxLines: 3, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 13, height: 1.4, color: c.muted)),
              ],
            ])),
          ]),
        ),
        if(when != null) ...[
          Divider(height: 1, color: c.border),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              tile(Icons.schedule_rounded, when.late ? c.red : _pageBlue(c)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('delivery_time'.tr, style: robotoMedium.copyWith(fontSize: 12.5, color: c.muted)),
                const SizedBox(height: 2),
                Text(when.text, key: const ValueKey('delivery_time_text'), style: robotoBold.copyWith(fontSize: 15, color: when.late ? c.red : c.text)),
              ])),
            ]),
          ),
        ],
      ]),
    );
  }
}

/// The customer's special instructions, picked out in amber so the kitchen cannot miss them (an allergy, "less spicy", "no onion").
class _NoteCard extends StatelessWidget {
  final String note;
  final OrderCardColors colors;
  const _NoteCard({required this.note, required this.colors});

  @override
  Widget build(BuildContext context) {
    final OrderCardColors c = colors;
    const Color amber = Color(0xFFE8890C);
    final Color background = c.dark ? amber.withValues(alpha: 0.14) : const Color(0xFFFFF6E5);
    final Color border = amber.withValues(alpha: c.dark ? 0.55 : 0.5);
    final Color title = c.dark ? const Color(0xFFFFB44D) : const Color(0xFFB45F06);

    return Container(
      key: const ValueKey('special_instructions_card'),
      width: double.infinity,
      decoration: BoxDecoration(
        color: background, borderRadius: BorderRadius.circular(20), border: Border.all(color: border, width: 1.4),
      ),
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          /// the strip on the left
          Container(width: 6, decoration: const BoxDecoration(
            color: amber, borderRadius: BorderRadius.only(topLeft: Radius.circular(18), bottomLeft: Radius.circular(18)),
          )),
          Expanded(child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 38, height: 38, alignment: Alignment.center,
                decoration: BoxDecoration(color: amber.withValues(alpha: c.dark ? 0.25 : 0.16), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.priority_high_rounded, size: 22, color: amber),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('special_instructions'.tr, style: robotoBold.copyWith(fontSize: 13.5, letterSpacing: 0.2, color: title)),
                const SizedBox(height: 4),
                Text(note, style: robotoBold.copyWith(fontSize: 15.5, height: 1.4, color: c.text)),
              ])),
            ]),
          )),
        ]),
      ),
    );
  }
}

/// "Accept within 02:42" with a bar that empties over the 3 minutes: green, and both the text and the bar turn red in the last minute.
/// When the time is over it says so in red - the order can still be accepted (nothing is rejected by itself), but the customer has
/// been waiting longer than promised.
class _AcceptCountdown extends StatelessWidget {
  final DateTime deadline;
  final OrderCardColors colors;
  final DateTime Function()? now;
  const _AcceptCountdown({super.key, required this.deadline, required this.colors, this.now});

  @override
  Widget build(BuildContext context) {
    final OrderCardColors c = colors;
    return LiveCountdown(deadline: deadline, now: now, builder: (context, left) {
      final bool over = left.inSeconds <= 0;
      final Color color = over || left < OrderCountdown.urgentBelow ? c.red : c.green;
      final double fraction = over ? 0 : (left.inMilliseconds / OrderCountdown.acceptWindow.inMilliseconds).clamp(0.0, 1.0);
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(over ? Icons.warning_amber_rounded : Icons.timer_outlined, size: 20, color: color),
          const SizedBox(width: 8),
          Flexible(child: Text(
            over ? 'accept_time_over'.tr : 'accept_within'.trParams({'time': OrderCountdown.clock(left)}),
            maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: 15, color: color, fontFeatures: const [FontFeature.tabularFigures()]),
          )),
        ]),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: over ? 1 : fraction, minHeight: 6,
            backgroundColor: color.withValues(alpha: 0.18), valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ]);
    });
  }
}

/// "Swipe to accept order": a green knob the seller drags along the bar. Past 85% the order is accepted (the knob goes to the end and
/// shows a spinner until the server answers); let go earlier and it slides back. If the order cannot be accepted the knob returns.
class _SlideToAccept extends StatefulWidget {
  final String label;
  final OrderCardColors colors;
  final bool busy;
  final VoidCallback onAccepted;
  const _SlideToAccept({super.key, required this.label, required this.colors, required this.busy, required this.onAccepted});

  @override
  State<_SlideToAccept> createState() => _SlideToAcceptState();
}

class _SlideToAcceptState extends State<_SlideToAccept> with TickerProviderStateMixin {
  static const double _trackHeight = 62;
  static const double _gap = 5;
  static const double _knob = _trackHeight - _gap * 2;

  late final AnimationController _hint = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..repeat();
  late final AnimationController _settle = AnimationController(vsync: this, duration: const Duration(milliseconds: 260));
  double _progress = 0;
  double _from = 0;
  double _to = 0;
  bool _sent = false;
  bool _dragging = false;

  @override
  void initState() {
    super.initState();
    _settle.addListener(() {
      setState(() => _progress = _from + (_to - _from) * Curves.easeOutCubic.transform(_settle.value));
    });
  }

  @override
  void didUpdateWidget(covariant _SlideToAccept oldWidget) {
    super.didUpdateWidget(oldWidget);
    /// the answer came back without closing the page (the order could not be accepted): the knob goes back
    if(oldWidget.busy && !widget.busy && _sent) {
      _sent = false;
      _animateTo(0);
    }
  }

  @override
  void dispose() {
    _hint.dispose();
    _settle.dispose();
    super.dispose();
  }

  void _animateTo(double target) {
    _from = _progress;
    _to = target;
    _settle..reset()..forward();
  }

  void _release() {
    if(_sent) {
      return;
    }
    if(_progress >= 0.85) {
      _sent = true;
      HapticFeedback.mediumImpact();
      _animateTo(1);
      widget.onAccepted();
    } else {
      _animateTo(0);
    }
  }

  /// A tap only shows how it works: the knob nudges forward and back.
  void _nudge() {
    if(_sent || widget.busy) {
      return;
    }
    _from = 0;
    _to = 0.22;
    _settle.reset();
    _settle.forward().then((_) {
      if(mounted && !_sent) {
        _animateTo(0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final OrderCardColors c = widget.colors;
    final bool busy = widget.busy;
    final Color textColor = c.dark ? Colors.white : _pageBlue(c);
    final Color shine = c.dark ? Colors.white : Color.lerp(_pageBlue(c), Colors.white, 0.8)!;

    return LayoutBuilder(builder: (context, box) {
      final double travel = (box.maxWidth - _knob - _gap * 2).clamp(1.0, double.infinity);

      return Semantics(
        button: true, label: widget.label, onTap: busy ? null : () { _sent = true; widget.onAccepted(); },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _nudge,
          onHorizontalDragStart: (_) {
            _dragging = true;
            _settle.stop();
          },
          onHorizontalDragUpdate: (d) {
            if(_sent || busy) {
              return;
            }
            setState(() => _progress = (_progress + d.delta.dx / travel).clamp(0.0, 1.0));
          },
          onHorizontalDragEnd: (_) {
            _dragging = false;
            _release();
          },
          onHorizontalDragCancel: () {
            _dragging = false;
            _release();
          },
          child: SizedBox(
            height: _trackHeight,
            /// repainted on every frame of the hint: the knob leans forward and comes back, a light sweeps over the words, and the
            /// arrows run - so it is clear at a glance that this is to be slid to the right
            child: AnimatedBuilder(animation: _hint, builder: (context, _) {
              final double t = _hint.value;
              final bool idle = !_dragging && !_sent && !busy && _progress == 0 && !_settle.isAnimating;
              final double lean = idle && t < 0.45 ? Curves.easeInOut.transform(math.sin(math.pi * t / 0.45)) * 0.2 : 0;
              final double shown = (_progress + lean).clamp(0.0, 1.0);
              final double knobLeft = _gap + shown * travel;
              final double labelOpacity = (1 - shown * 1.6).clamp(0.0, 1.0);
              final double sweep = t * 1.6 - 0.3;

              return Stack(clipBehavior: Clip.none, children: [

                /// the bar
                Positioned.fill(child: Container(
                  decoration: BoxDecoration(
                    color: _pageBlue(c).withValues(alpha: c.dark ? 0.2 : 0.12), borderRadius: BorderRadius.circular(_trackHeight / 2),
                    border: Border.all(color: _pageBlue(c).withValues(alpha: 0.45), width: 1.2),
                  ),
                )),

                /// the part already slid over
                Positioned(left: 0, top: 0, bottom: 0, width: knobLeft + _knob + _gap, child: Opacity(
                  opacity: (shown * 10).clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(color: _pageBlue(c).withValues(alpha: c.dark ? 0.55 : 0.85), borderRadius: BorderRadius.circular(_trackHeight / 2)),
                  ),
                )),

                /// text (with a light sweeping over it) and the running arrows
                Positioned.fill(child: Padding(
                  padding: EdgeInsets.only(left: _knob + _gap * 2 + 6, right: 18),
                  child: Opacity(opacity: labelOpacity, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Flexible(child: ShaderMask(
                      blendMode: BlendMode.srcIn,
                      shaderCallback: (rect) => LinearGradient(
                        colors: [textColor, shine, textColor],
                        stops: [(sweep - 0.18).clamp(0.0, 1.0), sweep.clamp(0.0, 1.0), (sweep + 0.18).clamp(0.0, 1.0)],
                      ).createShader(rect),
                      child: Text(widget.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 16, color: Colors.white)),
                    )),
                    const SizedBox(width: 6),
                    for(int i = 0; i < 3; i++)
                      Icon(
                        Icons.chevron_right_rounded, size: 24,
                        color: textColor.withValues(alpha: 0.18 + 0.82 * (1 - (((t * 3 - i) % 3) / 1.1)).clamp(0.0, 1.0)),
                      ),
                  ])),
                )),

                /// the knob
                Positioned(left: knobLeft, top: _gap, child: Container(
                  width: _knob, height: _knob, alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white, shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 8, offset: const Offset(0, 2))],
                  ),
                  child: busy
                      ? SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3, color: _pageBlue(c)))
                      : Icon(shown >= 0.85 ? Icons.check_rounded : Icons.keyboard_double_arrow_right_rounded, size: 28, color: _pageBlue(c)),
                )),
              ]);
            }),
          ),
        ),
      );
    });
  }
}

/// Shown when the dishes could not be read: says so, with a "Try again" button.
class _ItemsRetry extends StatelessWidget {
  final OrderCardColors colors;
  final VoidCallback onRetry;
  const _ItemsRetry({required this.colors, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final OrderCardColors c = colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(children: [
        Icon(Icons.error_outline_rounded, size: 20, color: c.muted),
        const SizedBox(width: 10),
        Expanded(child: Text('could_not_load_items'.tr, style: robotoMedium.copyWith(fontSize: 14, color: c.muted))),
        TextButton.icon(
          key: const ValueKey('items_retry'), onPressed: onRetry,
          icon: Icon(Icons.refresh_rounded, size: 18, color: _pageBlue(c)),
          label: Text('try_again'.tr, style: robotoBold.copyWith(fontSize: 13, color: _pageBlue(c))),
        ),
      ]),
    );
  }
}

/// Placeholder rows while the order is read.
class _Bars extends StatelessWidget {
  const _Bars();

  @override
  Widget build(BuildContext context) {
    final Color bar = Theme.of(context).disabledColor.withValues(alpha: 0.15);
    Widget row(double widthFactor) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft, widthFactor: widthFactor,
        child: Container(height: 16, decoration: BoxDecoration(color: bar, borderRadius: BorderRadius.circular(6))),
      ),
    );
    return Column(children: [row(0.85), row(0.6)]);
  }
}

enum _AnswerKind { accept, reject }

/// The bottom buttons: Reject (outlined red) and "View order" (solid green).
class _AnswerButton extends StatelessWidget {
  final String label;
  final _AnswerKind kind;
  final OrderCardColors colors;
  final VoidCallback? onTap;
  const _AnswerButton({super.key, required this.label, required this.kind, required this.colors, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(14);
    final bool reject = kind == _AnswerKind.reject;
    final bool enabled = onTap != null;
    final Color foreground = reject ? colors.red : Colors.white;

    return Container(
      constraints: const BoxConstraints(minHeight: 54),
      decoration: BoxDecoration(
        color: reject ? (colors.dark ? Colors.transparent : const Color(0xFFFEF2F2)) : (enabled ? _pageBlue(colors) : _pageBlue(colors).withValues(alpha: 0.5)),
        borderRadius: radius,
        border: reject ? Border.all(color: colors.cancelBorder, width: 1.5) : null,
        boxShadow: reject || colors.dark || !enabled ? null : [BoxShadow(color: _pageBlue(colors).withValues(alpha: 0.28), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: radius,
          child: Container(
            constraints: const BoxConstraints(minHeight: 54),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, style: robotoBold.copyWith(fontSize: 17, color: foreground))),
          ),
        ),
      ),
    );
  }
}
