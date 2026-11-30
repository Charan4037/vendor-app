import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/review/widgets/customer_review_screen_shimmer.dart';
import 'package:sixam_mart_store/features/review/widgets/review_card_widget.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/features/store/domain/models/review_model.dart';
import 'package:sixam_mart_store/features/review/widgets/review_summary_widget.dart';
import 'package:sixam_mart_store/util/styles.dart';

class CustomerReviewScreen extends StatefulWidget {
  const CustomerReviewScreen({super.key});

  @override
  State<CustomerReviewScreen> createState() => _CustomerReviewScreenState();
}

class _CustomerReviewScreenState extends State<CustomerReviewScreen> {

  @override
  void initState() {
    super.initState();

    Get.find<StoreController>().getStoreReviewList(Get.find<ProfileController>().profileModel!.stores!.id, '', willUpdate: false);
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(title: 'customer_reviews'.tr),
      body: GetBuilder<StoreController>(builder: (storeController) {
        List<ReviewModel>? searchReviewList;
        if (storeController.isSearching) {
          searchReviewList = storeController.searchReviewList;
        } else {
          searchReviewList = storeController.storeReviewList;
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(children: [
            if (searchReviewList != null && !storeController.isSearching) ...[
              ReviewSummaryWidget(
                avgRating: Get.find<ProfileController>().profileModel!.stores!.avgRating ?? 0,
                totalReviews: Get.find<ProfileController>().profileModel!.stores!.ratingCount ?? 0,
                ratingBreakdown: _calculateRatingBreakdown(storeController.storeReviewList ?? []),
              ),
              const SizedBox(height: 16),
            ],

            searchReviewList != null ? searchReviewList.isNotEmpty ? ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: searchReviewList.length,
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ReviewCardWidget(review: searchReviewList![index]),
                );
              },
            ) : Padding(
              padding: EdgeInsets.only(top: context.height * 0.18),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  height: 84, width: 84,
                  decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
                  child: Icon(Icons.star_border_rounded, size: 42, color: t.brandDark),
                ),
                const SizedBox(height: 18),
                Text('no_review_found'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 17, color: t.text)),
              ]),
            ) : const CustomerReviewScreenShimmer(),
          ]),
        );
      }),
    );
  }

  List<int> _calculateRatingBreakdown(List<ReviewModel> reviews) {
    List<int> breakdown = [0, 0, 0, 0, 0];
    for (var review in reviews) {
      if (review.rating == 5) breakdown[0]++;
      else if (review.rating == 4) breakdown[1]++;
      else if (review.rating == 3) breakdown[2]++;
      else if (review.rating == 2) breakdown[3]++;
      else if (review.rating == 1) breakdown[4]++;
    }
    return breakdown;
  }
}
