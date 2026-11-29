import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/order/widgets/orders_page_widgets.dart';
import 'package:sixam_mart_store/features/order/widgets/running_order_body_widget.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../widgets/order_history_body_widget.dart';

/// "My Orders": Running orders and Order history in ONE scrolling page. The tab switch, the filters and the orders all
/// scroll together (nothing is pinned), the tabs change only by tapping them (no swiping between them), and pulling the
/// page down refreshes whichever tab is open.
class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> with WidgetsBindingObserver {
  final ScrollController _scroll = ScrollController();
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scroll.addListener(_loadMoreWhenNearTheEnd);
    _refreshData();
  }

  void _refreshData() {
    Get.find<OrderController>().getCurrentOrders();
    Get.find<OrderController>().getPaginatedOrders(1, true);
  }

  /// Pull down: reload what the open tab shows (and the profile, which carries the Today / Week / Month counts).
  /// The old list stays on screen while the new one comes, so the page does not blink.
  Future<void> _onRefresh() async {
    final OrderController orderController = Get.find<OrderController>();
    await Future.wait([
      _tab == 0 ? orderController.getCurrentOrders() : orderController.getPaginatedOrders(1, false),
      Get.find<ProfileController>().getProfile(),
    ]);
  }

  /// Order history shows ten orders at a time; the next ten come when the end is close.
  void _loadMoreWhenNearTheEnd() {
    if(_tab != 1 || !_scroll.hasClients) {
      return;
    }
    final OrderController orderController = Get.find<OrderController>();
    if(_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200
        && orderController.historyOrderList != null && !orderController.paginate && orderController.pageSize != null) {
      final int pageSize = (orderController.pageSize! / 10).ceil();
      if(orderController.offset < pageSize) {
        orderController.setOffset(orderController.offset + 1);
        orderController.showBottomLoader();
        orderController.getPaginatedOrders(orderController.offset, false);
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshData();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(title: 'my_orders'.tr, isBackButtonExist: false),
      body: RefreshIndicator(
        color: t.brand,
        onRefresh: _onRefresh,
        child: CustomScrollView(
          controller: _scroll,
          /// always scrollable, so pulling down works even when there are only a few orders (or none)
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [

            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: OrdersTabSwitch(
                labels: ['running_order'.tr, 'order_history'.tr],
                selected: _tab,
                onChanged: (int index) => setState(() => _tab = index),
              ),
            )),

            if(_tab == 0) const RunningOrderBodyWidget() else const OrderHistoryBodyWidget(),

          ],
        ),
      ),
    );
  }
}
