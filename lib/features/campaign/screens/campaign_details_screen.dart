import 'package:sixam_mart_store/features/campaign/controllers/campaign_controller.dart';
import 'package:sixam_mart_store/features/campaign/domain/models/campaign_model.dart';
import 'package:sixam_mart_store/features/coupon/widgets/offer_ui_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CampaignDetailsScreen extends StatefulWidget {
  final int id;
  final bool fromNotification;
  const CampaignDetailsScreen({super.key, required this.id, this.fromNotification = false});

  @override
  State<CampaignDetailsScreen> createState() => _CampaignDetailsScreenState();
}

class _CampaignDetailsScreenState extends State<CampaignDetailsScreen> {

  CampaignModel? campaignModel;

  @override
  void initState() {
    super.initState();
    if(Get.find<CampaignController>().campaignList == null) {
      Get.find<CampaignController>().getCampaignList();
    }
  }

  CampaignModel? _matchCampaign() {
    for(CampaignModel campaign in Get.find<CampaignController>().campaignList!) {
      if(campaign.id == widget.id) {
        return campaign;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      body: GetBuilder<CampaignController>(builder: (campaignController) {

        if(campaignController.campaignList != null) {
          campaignModel = _matchCampaign();
        }

        return campaignController.campaignList != null ? campaignController.campaignList!.isNotEmpty ? Column(children: [

          Expanded(child: CustomScrollView(slivers: [

            SliverAppBar(
              expandedHeight: 230, toolbarHeight: 56,
              pinned: true, floating: false,
              backgroundColor: t.card,
              surfaceTintColor: Colors.transparent,
              leading: Padding(
                padding: const EdgeInsets.all(8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Get.back(),
                  child: Container(
                    decoration: BoxDecoration(color: t.card.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(14), border: Border.all(color: t.cardBorder)),
                    child: Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: t.text),
                  ),
                ),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: CustomImageWidget(
                  fit: BoxFit.cover, placeholder: Images.restaurantCover,
                  image: campaignModel?.imageFullUrl ?? '',
                ),
              ),
            ),

            SliverToBoxAdapter(child: Center(child: Container(
              width: 1170,
              padding: const EdgeInsets.all(16),
              child: OfferSurface(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: CustomImageWidget(
                        image: '${campaignModel?.imageFullUrl}',
                        height: 56, width: 56, fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),

                    Expanded(child: Text(
                      campaignModel?.title ?? '', style: robotoBold.copyWith(fontSize: 18, height: 1.25, color: t.text),
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                    )),
                  ]),
                  const SizedBox(height: 16),

                  _InfoTile(
                    icon: Icons.calendar_month_outlined, label: 'date'.tr,
                    value: '${DateConverterHelper.convertDateToDate(campaignModel!.availableDateStarts!)}'
                        ' - ${DateConverterHelper.convertDateToDate(campaignModel!.availableDateEnds!)}',
                  ),
                  const SizedBox(height: 10),

                  _InfoTile(
                    icon: Icons.schedule_rounded, label: 'daily_time'.tr,
                    value: '${DateConverterHelper.convertStringTimeToTime(campaignModel!.startTime!)}'
                        ' - ${DateConverterHelper.convertStringTimeToTime(campaignModel!.endTime!)}',
                  ),
                  const SizedBox(height: 16),

                  Text(
                    campaignModel?.description ?? 'no_description_found'.tr,
                    style: robotoRegular.copyWith(fontSize: 14, height: 1.5, color: t.textMuted),
                  ),

                ]),
              ),
            ))),

          ])),

          Container(
            decoration: BoxDecoration(color: t.card, border: Border(top: BorderSide(color: t.cardBorder))),
            child: SafeArea(
              top: false,
              child: CustomButtonWidget(
                buttonText: campaignModel!.isJoined! ? 'leave_now'.tr : 'join_now'.tr,
                color: campaignModel!.isJoined! ? Theme.of(context).colorScheme.error : Theme.of(context).primaryColor,
                margin: const EdgeInsets.all(16),
                onPressed: () {
                  Get.dialog(ConfirmationDialogWidget(
                    icon: Images.warning, description: campaignModel!.isJoined! ? 'are_you_sure_to_leave'.tr : 'are_you_sure_to_join'.tr,
                    onYesPressed: () {
                      if(campaignModel!.isJoined!) {
                        Get.find<CampaignController>().leaveCampaign(campaignModel?.id, true);
                      }else {
                        Get.find<CampaignController>().joinCampaign(campaignModel?.id, true);
                      }
                    },
                  ));
                },
              ),
            ),
          ),

        ]) : OfferEmptyState(icon: Icons.campaign_outlined, text: 'no_campaign_available'.tr) : const Center(child: CircularProgressIndicator());
      }),
    );
  }
}

/// A soft tile with a small icon, a muted label and the bold value (the dates and the daily time of a campaign).
class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: t.tileBorder)),
      child: Row(children: [
        Icon(icon, size: 22, color: t.brandDark),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, color: t.textMuted)),
          const SizedBox(height: 2),
          Text(value, style: robotoBold.copyWith(fontSize: 14, height: 1.3, color: t.brandDark)),
        ])),
      ]),
    );
  }
}
