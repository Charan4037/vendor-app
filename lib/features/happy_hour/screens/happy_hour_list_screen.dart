import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/paginated_list_widget.dart';
import 'package:sixam_mart_store/features/happy_hour/controllers/happy_hour_controller.dart';
import 'package:sixam_mart_store/features/happy_hour/domain/models/happy_hour_model.dart';
import 'package:sixam_mart_store/features/happy_hour/widgets/happy_hour_card_widget.dart';
import 'package:sixam_mart_store/helper/happy_hour_action_helper.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/features/coupon/widgets/offer_ui_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HappyHourListScreen extends StatefulWidget {
  const HappyHourListScreen({super.key});

  @override
  State<HappyHourListScreen> createState() => _HappyHourListScreenState();
}

class _HappyHourListScreenState extends State<HappyHourListScreen> with SingleTickerProviderStateMixin {

  final ScrollController _scrollController = ScrollController();
  late final TabController _tabController = TabController(length: HappyHourController.typeList.length, vsync: this);

  @override
  void initState() {
    super.initState();

    final HappyHourController happyHourController = Get.find<HappyHourController>();

    /// The tab bar starts on `all`, so the filter behind it has to be put back
    /// to `all` too — otherwise a visit that ended on another tab reopens
    /// showing that tab's rows under the `all` indicator.
    happyHourController.resetType();
    happyHourController.getHappyHourList(offset: 1, reload: true);

    /// Raised here as well as on the home screen, in case the store came
    /// straight to this list. It announces itself only once either way.
    HappyHourActionHelper.showAdminRequest();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _openDetails(HappyHourModel happyHour) {
    Get.toNamed(RouteHelper.getHappyHourDetailsRoute(id: happyHour.id!));
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,

      appBar: CustomAppBarWidget(title: 'happy_hour_list'.tr),

      body: GetBuilder<HappyHourController>(builder: (happyHourController) {
        return Column(children: [

          _buildTabBar(context, happyHourController),


          /// Only the first load takes over the screen; a pull to refresh keeps
          /// the list in place so the RefreshIndicator can run its own spinner.
          Expanded(child: happyHourController.happyHourList == null ? const Center(child: CircularProgressIndicator())
              : happyHourController.happyHourList!.isEmpty ? ListView(children: [
                OfferEmptyState(icon: Icons.local_fire_department_outlined, text: 'no_happy_hour_found'.tr),
              ]) : RefreshIndicator(
            onRefresh: () async {
              await happyHourController.getHappyHourList(offset: 1);
            },
            child: SizedBox(
              width: Dimensions.webMaxWidth,
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                child: PaginatedListWidget(
                  scrollController: _scrollController,
                  onPaginate: (int? offset) async => await happyHourController.getHappyHourList(offset: offset!),
                  totalSize: happyHourController.happyHourBody?.totalSize,
                  offset: happyHourController.offset,
                  productView: ListView.builder(
                    itemCount: happyHourController.happyHourList!.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemBuilder: (context, index) {
                      final HappyHourModel happyHour = happyHourController.happyHourList![index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: HappyHourCardWidget(
                          happyHourModel: happyHour,
                          onTap: () => _openDetails(happyHour),
                          isActionLoading: happyHourController.isActionLoadingFor(happyHour.id),
                          onActionPressed: happyHourController.isActionLoading ? null : () {
                            if(!HappyHourActionHelper.run(happyHour)) {
                              _openDetails(happyHour);
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          )),

        ]);
      }),
    );
  }

  /// One chip per `type` the list endpoint accepts, each carrying the count the
  /// envelope reports for it.
  Widget _buildTabBar(BuildContext context, HappyHourController happyHourController) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      color: t.page,
      child: OfferChipTabs(
        labels: HappyHourController.typeList.map((type) => type.tr).toList(),
        counts: HappyHourController.typeList.map((type) => happyHourController.countOf(type)).toList(),
        selectedIndex: _tabController.index,
        onChanged: (int index) {
          _tabController.index = index;
          happyHourController.setType(HappyHourController.typeList[index]);
        },
      ),
    );
  }
}
