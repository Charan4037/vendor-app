import 'package:sixam_mart_store/features/campaign/controllers/campaign_controller.dart';
import 'package:sixam_mart_store/features/campaign/domain/models/campaign_model.dart';
import 'package:sixam_mart_store/features/coupon/widgets/offer_ui_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CampaignWidget extends StatelessWidget {
  final CampaignModel campaignModel;
  const CampaignWidget({super.key, required this.campaignModel});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: OfferSurface(
        padding: const EdgeInsets.all(12),
        onTap: () => Get.toNamed(RouteHelper.getCampaignDetailsRoute(id: campaignModel.id)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: CustomImageWidget(
              image: '${campaignModel.imageFullUrl}',
              height: 92, width: 92, fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),

          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            Text(campaignModel.title!, style: robotoBold.copyWith(fontSize: 15.5, height: 1.25, color: t.text), maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),

            Text(
              campaignModel.description ?? 'no_description_found'.tr, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: robotoRegular.copyWith(fontSize: 13, height: 1.35, color: t.textMuted),
            ),
            const SizedBox(height: 10),

            Row(children: [

              _action(context),
              const SizedBox(width: 8),

              Expanded(child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                Icon(Icons.calendar_today_outlined, size: 13, color: t.textMuted),
                const SizedBox(width: 4),
                Flexible(child: Text(
                  DateConverterHelper.convertDateToDate(campaignModel.availableDateStarts!), maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: robotoMedium.copyWith(fontSize: 12, color: t.textMuted),
                )),
              ])),

            ]),

          ])),

        ]),
      ),
    );
  }

  /// "Join now" (green), "Leave now" (red outline) or the current state of the request (pending / rejected) as a pill.
  Widget _action(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final bool canJoin = campaignModel.vendorStatus == null;
    final bool canLeave = campaignModel.vendorStatus == 'confirmed';

    if(!canJoin && !canLeave) {
      return OfferPill(text: campaignModel.vendorStatus!.tr, kind: offerPillKindOf(campaignModel.vendorStatus), fontSize: 12);
    }

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        if(campaignModel.vendorStatus == null){
          Get.dialog(ConfirmationDialogWidget(
            icon: Images.warning, description: campaignModel.isJoined! ? 'are_you_sure_to_leave'.tr : 'are_you_sure_to_join'.tr,
            adminText: '' ,
            onYesPressed: () {
              Get.find<CampaignController>().joinCampaign(campaignModel.id, false);
            },
          ));
        }else if(campaignModel.vendorStatus == 'confirmed'){
          Get.dialog(ConfirmationDialogWidget(
            icon: Images.warning, description: campaignModel.isJoined! ? 'are_you_sure_to_leave'.tr : 'are_you_sure_to_join'.tr,
            adminText: '' ,
            onYesPressed: () {
              Get.find<CampaignController>().leaveCampaign(campaignModel.id, false);
            },
          ));
        }
      },
      child: Container(
        height: 34, constraints: const BoxConstraints(minWidth: 84), alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: canJoin ? t.brand : (t.dark ? t.danger.withValues(alpha: 0.16) : const Color(0xFFFEF2F2)),
          borderRadius: BorderRadius.circular(12),
          border: canJoin ? null : Border.all(color: t.dangerBorder),
        ),
        child: Text(
          canJoin ? 'join_now'.tr : 'leave_now'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
          style: robotoBold.copyWith(fontSize: 13, color: canJoin ? Colors.white : t.danger),
        ),
      ),
    );
  }
}
