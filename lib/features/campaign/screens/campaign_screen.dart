import 'package:sixam_mart_store/features/campaign/controllers/campaign_controller.dart';
import 'package:sixam_mart_store/features/coupon/widgets/offer_ui_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/features/campaign/widgets/campaign_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CampaignScreen extends StatelessWidget {
  const CampaignScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.find<CampaignController>().getCampaignList();
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,

      appBar: CustomAppBarWidget(title: 'campaign'.tr, menuWidget: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: PopupMenuButton(
          padding: EdgeInsets.zero,
          itemBuilder: (context) {
            return <PopupMenuEntry>[
              getMenuItem('all', context),
              const PopupMenuDivider(),
              getMenuItem('joined', context),
            ];
          },
          offset: const Offset(0, 46),
          child: const OfferSquareIcon(icon: Icons.tune_rounded, size: 40, iconSize: 20),
          onSelected: (dynamic value) {
            Get.find<CampaignController>().filterCampaign(value);
          },
        ),
      )),

      body: GetBuilder<CampaignController>(builder: (campaignController) {
        return campaignController.campaignList != null ? campaignController.campaignList!.isNotEmpty ? RefreshIndicator(
          onRefresh: () async {
            await Get.find<CampaignController>().getCampaignList();
          },
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            itemCount: campaignController.campaignList!.length,
            physics: const AlwaysScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              return CampaignWidget(campaignModel: campaignController.campaignList![index]);
            },
          ),
        ) : OfferEmptyState(icon: Icons.campaign_outlined, text: 'no_campaign_available'.tr) : const Center(child: CircularProgressIndicator());
      }),
    );
  }

  PopupMenuItem getMenuItem(String status, BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return PopupMenuItem(
      value: status,
      height: 44,
      child: Text(status.tr, style: robotoMedium.copyWith(fontSize: 14.5, color: status == 'joined' ? t.brandDark : t.text)),
    );
  }
}
