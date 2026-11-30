import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/reels/controllers/reels_controller.dart';
import 'package:sixam_mart_store/features/reels/domain/models/reel_model.dart';
import 'package:sixam_mart_store/features/reels/widgets/reel_card_widget.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/styles.dart';

class ReelsScreen extends StatefulWidget {
  const ReelsScreen({super.key});

  @override
  State<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Get.find<ReelsController>().setStatusIndex(0, willUpdate: false);
    Get.find<ReelsController>().getReelsList('1', 'all');

    _scrollController.addListener(() {
      if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent
          && Get.find<ReelsController>().reelsList != null
          && !Get.find<ReelsController>().isLoading) {
        final int pageSize = (Get.find<ReelsController>().pageSize! / 10).ceil();
        if (Get.find<ReelsController>().offset < pageSize) {
          Get.find<ReelsController>().setOffset(Get.find<ReelsController>().offset + 1);
          Get.find<ReelsController>().showBottomLoader();
          Get.find<ReelsController>().getReelsList(
            Get.find<ReelsController>().offset.toString(),
            Get.find<ReelsController>().type,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<ReelsController>(
      builder: (reelsController) {

        return Scaffold(
          backgroundColor: t.page,
          appBar: CustomAppBarWidget(title: 'reels'.tr),
          body: Column(
            children: [
              if (reelsController.isSearchActive) _buildSearchField(reelsController, t),
              Expanded(
                child: Column(
                  children: [
                    const SizedBox(height: 14),
                    _buildStatusTabs(reelsController, t),
                    const SizedBox(height: 12),
                    _buildListHeader(context, reelsController, t),
                    const SizedBox(height: 10),
                    Expanded(
                      child: _buildBody(reelsController, t),
                    ),
                  ],
                ),
              ),
            ],
          ),
          floatingActionButton: reelsController.reelsList != null
              ? FloatingActionButton(
                  heroTag: 'reels_fab',
                  elevation: 2,
                  backgroundColor: t.brand,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  onPressed: () => Get.toNamed(RouteHelper.getAddReelRoute()),
                  child: const Icon(Icons.add_rounded, size: 28),
                )
              : null,
        );
      },
    );
  }

  Widget _buildSearchField(ReelsController reelsController, ProfileTokens t) {
    final Color line = t.dark ? Colors.white.withValues(alpha: 0.18) : const Color(0xFFCBD3CE);
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );

    return Container(
      color: t.page,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: TextField(
        controller: _searchController,
        autofocus: true,
        style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.text),
        decoration: InputDecoration(
          hintText: 'search_reels'.tr,
          hintStyle: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.textMuted),
          prefixIcon: Icon(Icons.search_rounded, color: t.textMuted),
          suffixIcon: IconButton(
            icon: Icon(Icons.close_rounded, color: t.textMuted),
            onPressed: () {
              _searchController.clear();
              reelsController.toggleSearch();
            },
          ),
          border: border(line, 1),
          enabledBorder: border(line, 1),
          focusedBorder: border(t.brand, 1.6),
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          filled: true,
          fillColor: t.card,
        ),
        onChanged: reelsController.searchReels,
      ),
    );
  }

  Widget _buildStatusTabs(ReelsController reelsController, ProfileTokens t) {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: reelsController.statusList.length,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemBuilder: (context, index) {
          return _statusTabWidget(
            reelsController: reelsController,
            title: reelsController.statusList[index].tr,
            index: index,
            t: t,
          );
        },
      ),
    );
  }

  Widget _statusTabWidget({
    required ReelsController reelsController,
    required String title,
    required int index,
    required ProfileTokens t,
  }) {
    final bool isSelected = reelsController.statusIndex == index;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () {
          reelsController.setStatusIndex(index);
          reelsController.setType(reelsController.statusList[index]);
          reelsController.setOffset(1);
          reelsController.getReelsList('1', reelsController.statusList[index]);
          if (reelsController.isSearchActive) {
            _searchController.clear();
            reelsController.toggleSearch();
          }
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: isSelected ? t.brand : t.card,
            border: Border.all(color: isSelected ? t.brand : t.cardBorder),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (isSelected ? robotoBold : robotoMedium).copyWith(
              fontSize: 13.5,
              color: isSelected ? Colors.white : t.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildListHeader(BuildContext context, ReelsController reelsController, ProfileTokens t) {
    final int totalCount = reelsController.isSearchActive && reelsController.searchedReelsList != null
        ? reelsController.searchedReelsList!.length : (reelsController.reelsModel?.totalSize ?? 0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${'reels'.tr} ($totalCount)',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: 17, color: t.text),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () => reelsController.toggleSearch(),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 40, width: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: reelsController.isSearchActive ? t.tileBg : t.neutralTileBg,
                border: Border.all(color: reelsController.isSearchActive ? t.tileBorder : t.neutralTileBorder),
              ),
              child: Icon(
                Icons.search_rounded,
                size: 21,
                color: reelsController.isSearchActive ? t.brandDark : t.neutralIcon,
              ),
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<int>(
            offset: const Offset(0, 44),
            padding: EdgeInsets.zero,
            onSelected: (int index) {
              reelsController.setFilterIndex(index);
            },
            itemBuilder: (context) {
              return List.generate(reelsController.filterList.length, (index) {
                final bool isSelected = reelsController.filterIndex == index;
                return PopupMenuItem<int>(
                  value: index,
                  child: Text(
                    reelsController.filterList[index].tr,
                    style: (isSelected ? robotoBold : robotoMedium).copyWith(
                      fontSize: Dimensions.fontSizeDefault,
                      color: isSelected ? t.brandDark : t.text,
                    ),
                  ),
                );
              });
            },
            child: Container(
              height: 40, width: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: t.neutralTileBg,
                border: Border.all(color: t.neutralTileBorder),
              ),
              child: Icon(Icons.filter_list_rounded, size: 21, color: t.neutralIcon),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(ReelsController reelsController, ProfileTokens t) {
    if (reelsController.reelsList == null) {
      return Center(child: CircularProgressIndicator(strokeWidth: 3, color: t.brand));
    }

    final List<Reel> displayList = reelsController.isSearchActive &&
            reelsController.searchedReelsList != null
        ? reelsController.searchedReelsList!
        : reelsController.reelsList!;

    if (displayList.isEmpty) {
      return _buildEmptyView(reelsController, t);
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            itemCount: displayList.length + 1,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            itemBuilder: (context, index) {
              if (index == displayList.length) {
                return const SizedBox(height: 80);
              }
              return ReelCardWidget(
                reel: displayList[index],
                onTap: () => Get.toNamed(RouteHelper.getReelDetailsRoute(displayList[index])),
              );
            },
          ),
        ),
        if (reelsController.isLoading)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: CircularProgressIndicator(strokeWidth: 3, color: t.brand),
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyView(ReelsController reelsController, ProfileTokens t) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 84, width: 84,
              decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder)),
              child: Icon(Icons.video_library_outlined, size: 36, color: t.brandDark),
            ),
            const SizedBox(height: 16),
            Text(
              reelsController.isSearchActive
                  ? 'no_reels_found'.tr
                  : 'no_reels_available'.tr,
              textAlign: TextAlign.center,
              style: robotoBold.copyWith(fontSize: 16, color: t.text),
            ),
            const SizedBox(height: 6),
            Text(
              reelsController.isSearchActive
                  ? 'try_different_search'.tr
                  : 'create_your_first_reel'.tr,
              textAlign: TextAlign.center,
              style: robotoRegular.copyWith(fontSize: 13.5, height: 1.4, color: t.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
