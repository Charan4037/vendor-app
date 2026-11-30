import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:photo_view/photo_view.dart';
import 'package:sixam_mart_store/features/advertisement/controllers/advertisement_controller.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_bottom_sheet_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/features/advertisement/enums/ads_type.dart';
import 'package:sixam_mart_store/features/advertisement/screens/create_advertisement_screen.dart';
import 'package:sixam_mart_store/features/advertisement/widgets/ads_item.dart';
import 'package:sixam_mart_store/features/advertisement/widgets/confirmation_bottom_sheet.dart';
import 'package:sixam_mart_store/common/widgets/network_video_preview_widget.dart';
import 'package:sixam_mart_store/features/coupon/widgets/offer_ui_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/helper/string_extensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

class AdvertisementDetailsScreen extends StatefulWidget {
  final int id;
  final bool? fromNotification;
  const AdvertisementDetailsScreen({super.key, required this.id, this.fromNotification = false});

  @override
  State<AdvertisementDetailsScreen> createState() => _AdvertisementDetailsScreenState();
}

class _AdvertisementDetailsScreenState extends State<AdvertisementDetailsScreen> {


  @override
  void initState() {
    super.initState();
    Get.find<AdvertisementController>().getAdvertisementDetails(id: widget.id);
  }


  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<AdvertisementController>(builder: (advertisementController) {
      return PopScope(
        canPop: Navigator.canPop(context),
        onPopInvokedWithResult: (didPop, result) async {
          if(widget.fromNotification!) {
            Get.offAllNamed(RouteHelper.getInitialRoute());
          }else {
            return;
          }
        },
        child: Scaffold(
          backgroundColor: t.page,
          appBar: CustomAppBarWidget(
            title: "ads_details".tr,
            onTap: (){
              if(widget.fromNotification!){
                Get.offAllNamed(RouteHelper.getInitialRoute());
              }else{
                if(Navigator.canPop(context)){
                  Get.back();
                }
              }
            },
          ),
          body: Column(children: [
            Expanded(
              child: advertisementController.advertisementDetailsModel == null ? const Center(child: CircularProgressIndicator()) :

              GetBuilder<AdvertisementController>(
                builder: (advertisementController) {

                  String? status = advertisementController.advertisementDetailsModel!.status == 'approved' && advertisementController.advertisementDetailsModel!.active == 1 ? 'running'
                      : advertisementController.advertisementDetailsModel!.status == 'approved' && advertisementController.advertisementDetailsModel!.active == 0 ? 'expired'
                      : advertisementController.advertisementDetailsModel!.status;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(children: [

                    OfferSurface(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            Expanded(
                              child: Text('${'ads_id'.tr} #${advertisementController.advertisementDetailsModel?.id}',
                                overflow: TextOverflow.ellipsis,
                                style: robotoBold.copyWith(fontSize: 18, color: t.text, decoration: TextDecoration.none),
                              ),
                            ),
                            const SizedBox(width: 8),

                            OfferPill(text: status!.tr, kind: offerPillKindOf(status), dot: status == 'running'),
                          ]),

                          const SizedBox(height: 14),
                          Divider(height: 1, thickness: 1, color: t.divider),
                          const SizedBox(height: 14),

                          AdsCard(
                            img: Images.calender,
                            title: 'ads_created'.tr,
                            subTitle: DateConverterHelper.dateMonthYearTime(DateConverterHelper
                              .isoUtcStringToLocalDate(advertisementController.advertisementDetailsModel?.createdAt ?? "")),
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          ),
                          const SizedBox(height: 12),

                          AdsCard(
                            img: Images.calender,
                            title: 'duration'.tr,
                            subTitle: '${DateConverterHelper.stringToLocalDateOnly(advertisementController.advertisementDetailsModel?.startDate ??"")} - ${DateConverterHelper.stringToLocalDateOnly(advertisementController.advertisementDetailsModel?.endDate ??"")}',
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          ),
                          const SizedBox(height: 12),

                          AdsCard(
                            img: Images.adsType,
                            title: 'ads_type'.tr,
                            subTitle: "${advertisementController.advertisementDetailsModel?.addType?.tr}".toTitleCase().replaceAll('_', ' '),
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          ),
                          const SizedBox(height: 12),

                          AdsCard(
                            img: Images.paymentStatus,
                            title: 'payment_status'.tr,
                            subTitle: advertisementController.advertisementDetailsModel?.isPaid == 1 ? "paid".tr : "unpaid".tr,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            subtitleTextStyle : robotoBold.copyWith(
                              color: advertisementController.advertisementDetailsModel?.isPaid == 1 ? t.brandDark : t.danger,
                              fontSize: 13.5,
                            ),
                          ),

                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    OfferSurface(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                        Text("ads_title".tr, style: robotoBold.copyWith(fontSize: 16, color: t.text)),
                        const SizedBox(height: 4),

                        Text("${advertisementController.advertisementDetailsModel?.title}",
                          style: robotoRegular.copyWith(fontSize: 14, height: 1.45, color: t.textMuted),
                          maxLines: 10,
                        ),
                        const SizedBox(height: 16),


                        Text("description".tr, style: robotoBold.copyWith(fontSize: 16, color: t.text)),
                        const SizedBox(height: 4),

                        Text("${advertisementController.advertisementDetailsModel?.description}",
                          style: robotoRegular.copyWith(fontSize: 14, height: 1.45, color: t.textMuted),
                          maxLines: 100,
                        ),
                        const SizedBox(height: 16),

                        advertisementController.advertisementDetailsModel?.cancellationNote != null ? Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: t.dark ? t.danger.withValues(alpha: 0.16) : const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(16), border: Border.all(color: t.dangerBorder),
                            ),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text("denied_note".tr, style: robotoBold.copyWith(fontSize: 14.5, color: t.danger)),
                              const SizedBox(height: 4),

                              Text("${advertisementController.advertisementDetailsModel?.cancellationNote}",
                                style: robotoRegular.copyWith(fontSize: 14, height: 1.4, color: t.danger),
                                maxLines: 100,
                              ),
                            ]),
                          ),
                        ) : const SizedBox(),

                        advertisementController.advertisementDetailsModel?.pauseNote != null ? Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: t.badgeWarnBg.withValues(alpha: t.dark ? 1 : 0.6),
                              borderRadius: BorderRadius.circular(16), border: Border.all(color: t.planAccent.withValues(alpha: t.dark ? 0.4 : 0.55)),
                            ),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text("pause_note_title".tr, style: robotoBold.copyWith(fontSize: 14.5, color: t.badgeWarnText)),
                              const SizedBox(height: 4),

                              Text("${advertisementController.advertisementDetailsModel?.pauseNote}",
                                style: robotoRegular.copyWith(fontSize: 14, height: 1.4, color: t.badgeWarnText),
                                maxLines: 100,
                              ),
                            ]),
                          ),
                        ) : const SizedBox(),

                        advertisementController.advertisementDetailsModel?.addType == AdsType.video_promotion.name ?
                        Text("video".tr, style: robotoBold.copyWith(fontSize: 16, color: t.text)): const SizedBox(),
                        const SizedBox(height: 8),

                        advertisementController.advertisementDetailsModel?.addType == AdsType.video_promotion.name ? ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: NetworkVideoPreviewWidget(
                            videoFile: advertisementController.advertisementDetailsModel?.videoAttachmentFullUrl ?? "",
                          ),
                        ) : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

                          Expanded(flex: 2,
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                              Text("profile_image".tr, style: robotoBold.copyWith(fontSize: 14, color: t.text), maxLines: 1, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 8),

                              AspectRatio(
                                aspectRatio: 5/4.5,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: InkWell(
                                    onTap: (){
                                      openImageDialog(context, advertisementController.advertisementDetailsModel?.profileImageFullUrl ?? '');
                                    },
                                    child: CustomImageWidget(image: "${advertisementController.advertisementDetailsModel?.profileImageFullUrl}", fit: BoxFit.cover),
                                  ),
                                ),
                              ),

                            ],),
                          ),
                          const SizedBox(width: 12),


                          Expanded(flex: 3, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                            Text("cover_image".tr, style: robotoBold.copyWith(fontSize: 14, color: t.text), maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 8),

                            AspectRatio(
                              aspectRatio: 20/12,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: InkWell(
                                  onTap: (){
                                    openImageDialog(context, advertisementController.advertisementDetailsModel?.coverImageFullUrl ?? '');
                                  },
                                  child: CustomImageWidget(image: "${advertisementController.advertisementDetailsModel?.coverImageFullUrl}",
                                    fit: BoxFit.cover,
                                  ),
                                )),
                            ),

                          ]))
                        ]),


                      ]),
                    ),
                  ]),
                              );
                }
              ),
            ),

            advertisementController.advertisementDetailsModel != null ? Container(
              decoration: BoxDecoration(color: t.card, border: Border(top: BorderSide(color: t.cardBorder))),
              padding: const EdgeInsets.all(16),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: CustomButtonWidget(
                        buttonText: "edit_ads".tr,
                        fontSize: 15,
                        icon: Icons.edit_outlined,
                        onPressed: (){
                          Get.to(()=> CreateAdvertisementScreen(adsDetailsModel: advertisementController.advertisementDetailsModel));
                        },
                      ),
                    ),


                    advertisementController.advertisementDetailsModel?.status == 'pending' ?
                    const SizedBox(width: 12): const SizedBox(),


                    advertisementController.advertisementDetailsModel?.status == 'pending' ? Expanded(
                      child: CustomButtonWidget(
                        buttonText: "delete_ads".tr,
                        color: t.dark ? t.danger.withValues(alpha: 0.16) : const Color(0xFFFEF2F2),
                        fontSize: 15,
                        isBorder: true,
                        borderColor: t.dangerBorder,
                        onPressed: (){
                          showCustomBottomSheet(child: ConfirmationBottomSheet(
                            image: Images.deleteDialogIcon, title: "confirm_delete_dialog_title",
                            description: "confirm_delete_dialog_description", status: advertisementController.advertisementDetailsModel!.status!,
                            yesButtonPressed: () async{
                              advertisementController.deleteAdvertisement(advertisementController.advertisementDetailsModel!.id!).then((success) {
                                if(success) {
                                  Get.back();
                                  Get.back();
                                }
                              });
                            },
                          ));
                        },
                        icon: Icons.delete_outline_rounded,
                        iconColor: t.danger,
                        textColor: t.danger,
                      ),
                    ): const SizedBox(),
                  ],
                ),
              ),
            ): const SizedBox(),
          ]),
        ),
      );
    });
  }

  void openImageDialog(BuildContext context, String imageUrl) => showDialog(
    context: context,
    builder: (BuildContext context) {
      final ProfileTokens t = ProfileTokens.of(context);

      return Dialog(
        backgroundColor: t.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: t.cardBorder)),
        clipBehavior: Clip.antiAlias,
        child: Stack(children: [

          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: PhotoView(
              tightMode: true,
              imageProvider: NetworkImage(imageUrl),
              heroAttributes: PhotoViewHeroAttributes(tag: imageUrl),
            ),
          ),

          Positioned(top: 8, right: 8, child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => Get.back(),
            child: Container(
              height: 34, width: 34, alignment: Alignment.center,
              decoration: BoxDecoration(color: t.card.withValues(alpha: 0.94), shape: BoxShape.circle, border: Border.all(color: t.cardBorder)),
              child: Icon(Icons.close_rounded, color: t.text, size: 20),
            ),
          )),

        ]),
      );
    },
  );
}
