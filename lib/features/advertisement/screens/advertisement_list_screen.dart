import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_bottom_sheet_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_loader_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/features/advertisement/controllers/advertisement_controller.dart';
import 'package:sixam_mart_store/features/advertisement/models/ads_details_model.dart';
import 'package:sixam_mart_store/features/advertisement/models/advertisement_model.dart';
import 'package:sixam_mart_store/features/advertisement/models/popup_menu_model.dart';
import 'package:sixam_mart_store/features/advertisement/screens/create_advertisement_screen.dart';
import 'package:sixam_mart_store/features/advertisement/widgets/confirmation_bottom_sheet.dart';
import 'package:sixam_mart_store/features/advertisement/widgets/empty_ads_view.dart';
import 'package:sixam_mart_store/features/coupon/widgets/offer_ui_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/helper/string_extensions.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

import '../../../common/widgets/confirmation_dialog_widget.dart';

class AdvertisementListScreen extends StatefulWidget {
  const AdvertisementListScreen({super.key});
  @override
  State<AdvertisementListScreen> createState() => _AdvertisementListScreenState();
}

class _AdvertisementListScreenState extends State<AdvertisementListScreen>{

  // bool? isDataAvailable = false;
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    Get.find<AdvertisementController>().setStatusIndex(0, willUpdate: false);
    Get.find<AdvertisementController>().getAdvertisementList('1', 'all');
    scrollController.addListener(() {
      if (scrollController.position.pixels == scrollController.position.maxScrollExtent
          && Get.find<AdvertisementController>().advertisementList != null
          && !Get.find<AdvertisementController>().isLoading) {
        int pageSize = (Get.find<AdvertisementController>().pageSize! / 10).ceil();
        if (Get.find<AdvertisementController>().offset < pageSize) {
          Get.find<AdvertisementController>().setOffset(Get.find<AdvertisementController>().offset+1);
          Get.find<AdvertisementController>().showBottomLoader();
          Get.find<AdvertisementController>().getAdvertisementList(
            Get.find<AdvertisementController>().offset.toString(), Get.find<AdvertisementController>().type,
          );
        }
      }
    });
  }


  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<AdvertisementController>(
      builder: (advertisementController) {
        List<int> count = [];
        if(advertisementController.advertisementModel != null) {
          count.add(advertisementController.advertisementModel!.all!);
          count.add(advertisementController.advertisementModel!.pending!);
          count.add(advertisementController.advertisementModel!.running!);
          count.add(advertisementController.advertisementModel!.approved!);
          count.add(advertisementController.advertisementModel!.expired!);
          count.add(advertisementController.advertisementModel!.denied!);
          count.add(advertisementController.advertisementModel!.paused!);
        }

        bool isTabShow = false;

        for(int i=0; i<count.length; i++){
          if(count[i] > 0){
            isTabShow = true;
            break;
          }else{
            isTabShow = false;
          }
        }

        return Scaffold(
          backgroundColor: t.page,
          appBar: CustomAppBarWidget(title: 'advertisement_list'.tr),
          body: Column(children: [

            isTabShow ? Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 4),
              child: OfferChipTabs(
                labels: advertisementController.statusList.map((status) => status.tr).toList(),
                counts: List<int?>.generate(advertisementController.statusList.length, (index) => index < count.length ? count[index] : 0),
                selectedIndex: advertisementController.statusIndex,
                onChanged: (int index) {
                  advertisementController.setStatusIndex(index);
                  advertisementController.setType(advertisementController.statusList[index]);
                  advertisementController.setOffset(1);
                  advertisementController.getAdvertisementList(advertisementController.offset.toString(), advertisementController.type);
                },
              ),
            ) : const SizedBox(),

            Expanded(
              child: advertisementController.advertisementList != null ?
                advertisementController.advertisementList!.isNotEmpty ?
                  advertisementListWidget(advertisementController, advertisementController.advertisementList) :
                EmptyAdsView(counts: count) :
              const Center(child: CircularProgressIndicator()),
            ),
          ]),

          floatingActionButton: advertisementController.advertisementList != null && advertisementController.advertisementList!.isNotEmpty ? OfferAddButton(
            heroTag: 'advertisement_list_fab',
            onPressed: () {
              Get.find<AdvertisementController>().resetAllValues();
              Get.toNamed(RouteHelper.getCreateAdvertisementRoute());
            },
          ) : null,

        );
      }
    );
  }

  Widget advertisementListWidget(AdvertisementController adsController, List<Adds>? advertisementList) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<AdvertisementController>(
      builder: (adsController) {
        return Column(children: [

          Expanded(
            child: ListView.builder(
              itemCount: advertisementList!.length + 1,
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                itemBuilder: (context, index) {
                  if (index == advertisementList.length) {
                    return const SizedBox(height: 90);
                  }

                String status = advertisementList[index].status == 'approved' && advertisementList[index].active == 1 ? 'running'
                    : advertisementList[index].status == 'approved' && advertisementList[index].active == 0 ? 'expired'
                    : advertisementList[index].status!;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: OfferSurface(
                  padding: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  onTap: () {
                    Get.toNamed(RouteHelper.getAdvertisementDetailsScreen(advertisementId: advertisementList[index].id));
                  },
                  child: Column(children: [

                    Container(
                      width: double.infinity,
                      color: t.neutralTileBg,
                      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                                Text.rich(
                                  TextSpan(children: [
                                    TextSpan(text: 'ads_id'.tr, style: robotoMedium.copyWith(color: t.textMuted)),
                                    TextSpan(text: ' # ${advertisementList[index].id}', style: robotoBold.copyWith(color: t.text)),
                                  ]),
                                  style: const TextStyle(fontSize: 15),
                                ),

                                OfferPill(text: status.tr, kind: offerPillKindOf(status), dot: status == 'running', fontSize: 11.5),
                              ]),
                              const SizedBox(height: 4),

                              Text(
                                advertisementList[index].addType!.tr.replaceAll('_', ' ').toTitleCase(),
                                maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: robotoMedium.copyWith(fontSize: 13, color: t.textMuted),
                              ),
                            ]),
                          ),
                          const SizedBox(width: 8),

                          PopupMenuButton<PopupMenuModel>(
                            padding: EdgeInsets.zero,
                            offset: const Offset(0, 46),
                            itemBuilder: (BuildContext context) {
                              return adsController.getPopupMenuList(advertisementList[index].status!, advertisementList[index].active??0).map((PopupMenuModel option) {
                                return PopupMenuItem<PopupMenuModel>(
                                  onTap: () async {
                                    if(option.title == "edit_ads"){
                                      if (status == 'running'){
                                        Get.dialog(ConfirmationDialogWidget(
                                          icon: Images.cautionDialogIcon,
                                          title: 'do_you_want_to_edit'.tr,
                                          description: 'your_ad_is_running'.tr,
                                          onNoPressed: () => Get.back(),
                                          onNoButtonText: 'not_now'.tr,
                                          onYesButtonText: 'yes_edit'.tr,
                                          onYesPressed: () async {
                                            Get.back();
                                            Get.dialog(const CustomLoaderWidget());
                                            adsController.getAdvertisementDetails(id: advertisementList[index].id!).then((AdsDetailsModel? adsDetailsModel) {
                                              Get.back();
                                              if (adsDetailsModel != null) {
                                                Get.to(() => CreateAdvertisementScreen(adsDetailsModel: adsDetailsModel));
                                              }
                                            });
                                          },
                                        ));
                                      } else {Get.dialog(const CustomLoaderWidget());
                                        adsController.getAdvertisementDetails(id: advertisementList[index].id!).then((AdsDetailsModel? adsDetailsModel) {
                                          Get.back();
                                          if(adsDetailsModel != null) {
                                            Get.to(()=> CreateAdvertisementScreen(adsDetailsModel: adsDetailsModel));
                                          }
                                        });
                                      }
                                    }

                                    else if(option.title == "edit_and_resubmit_ads"){
                                      Get.dialog(const CustomLoaderWidget());
                                      adsController.getAdvertisementDetails(id: advertisementList[index].id!).then((AdsDetailsModel? adsDetailsModel) {
                                        Get.back();
                                        if(adsDetailsModel != null) {
                                          Get.to(()=> CreateAdvertisementScreen(adsDetailsModel: adsDetailsModel));
                                        }
                                      });
                                    }

                                    else if (option.title == 'view_ads'){
                                      Get.toNamed(RouteHelper.getAdvertisementDetailsScreen(advertisementId: advertisementList[index].id));
                                    }

                                    else if(option.title == "delete_ads"){
                                      status == 'running' ? showCustomBottomSheet(child: ConfirmationBottomSheet(
                                        image: Images.cautionDialogIcon, title: "can't_delete_dialog_title",
                                        description: "can't_delete_dialog_description", status: option.title,
                                        confirmButtonText: "okay",
                                        isShowNotNowButton: false,
                                        yesButtonPressed: () async{
                                          Get.back();
                                        },
                                      )) : showCustomBottomSheet(child: ConfirmationBottomSheet(
                                        image: Images.deleteDialogIcon, title: "confirm_delete_dialog_title",
                                        description: "confirm_delete_dialog_description", status: option.title,
                                        yesButtonPressed: () async {
                                          adsController.deleteAdvertisement(advertisementList[index].id!).then((success) {
                                            if(success) {
                                              Get.back();
                                              showCustomSnackBar('advertisement_deleted_successfully'.tr, isError: false);
                                            }
                                          });
                                        },
                                      ));
                                    }

                                    else if(option.title == 'pause_ads'){
                                      Get.bottomSheet(ConfirmationBottomSheet(
                                        image: Images.pauseDialogIcon, title: "pause_dialog_title",
                                        description: "pause_dialog_description", status: option.title,
                                        yesButtonPressed: () async{
                                          if(adsController.noteFormKey.currentState!.validate()){
                                            await Get.find<AdvertisementController>().changeAdvertisementStatus(id: advertisementList[index].id!, status: 'paused').then((success) {
                                              if(success) {
                                                Get.back();
                                                showCustomSnackBar('advertisement_paused_successfully'.tr, isError: false);
                                              }
                                            });
                                          }
                                        },
                                      ), isScrollControlled: true);
                                    }

                                    else if(option.title == 'resume_ads'){
                                      showCustomBottomSheet(child: ConfirmationBottomSheet(
                                        image: Images.resumeDialogIcon, title: "resume_dialog_title",
                                        description: "resume_dialog_description", status: option.title, yesTestColor: Theme.of(context).primaryColor,
                                        yesButtonPressed: () async{
                                          await adsController.changeAdvertisementStatus(id: advertisementList[index].id!, status: 'approved').then((success) {
                                            if(success) {
                                              Get.back();
                                              showCustomSnackBar('advertisement_resume_successfully'.tr, isError: false);
                                            }
                                          });
                                        },),
                                      );
                                    }

                                    else if(option.title == 'copy_ads'){
                                      Get.dialog(const CustomLoaderWidget());
                                      adsController.getAdvertisementDetails(id: advertisementList[index].id!).then((AdsDetailsModel? adsDetailsModel) {
                                        Get.back();
                                        if(adsDetailsModel != null) {
                                          Get.to(()=> CreateAdvertisementScreen(adsDetailsModel: adsDetailsModel, fromCopy: true));
                                        }
                                      });
                                      // Get.to(()=>CreateAdvertisementScreen(isEditScreen: true, advertisementData: advertisementData, isForResubmit: true));
                                    }
                                  },
                                  value: option,
                                  height: 44,
                                  child: OfferMenuRow(icon: option.icon, label: option.title.tr, danger: option.title == 'delete_ads'),
                                );
                              }).toList();
                            },
                            child: const OfferSquareIcon(icon: Icons.more_vert_rounded, size: 40),
                          ),

                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 12, 14),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [

                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                          Row(children: [
                            Icon(Icons.schedule_rounded, size: 15, color: t.textMuted),
                            const SizedBox(width: 6),
                            Expanded(child: Text(
                              '${'ads_placed'.tr}: ${DateConverterHelper.dateTimeStringForDisbursement(advertisementList[index].createdAt!)}',
                              maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: robotoRegular.copyWith(fontSize: 13, color: t.textMuted),
                            )),
                          ]),
                          const SizedBox(height: 8),

                          Row(children: [
                            Icon(Icons.calendar_today_outlined, size: 14, color: t.textMuted),
                            const SizedBox(width: 6),
                            Expanded(child: Text(
                              '${'duration'.tr} : ${DateConverterHelper.convertDateToDate(advertisementList[index].startDate!)} - ${DateConverterHelper.convertDateToDate(advertisementList[index].endDate!)}',
                              maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: robotoMedium.copyWith(fontSize: 13, color: t.textSecondary),
                            )),
                          ]),

                        ])),
                        const SizedBox(width: 10),

                        InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            Get.toNamed(RouteHelper.getAdvertisementDetailsScreen(advertisementId: advertisementList[index].id));
                          },
                          child: Container(
                            height: 40, width: 40, alignment: Alignment.center,
                            decoration: BoxDecoration(color: t.brand, borderRadius: BorderRadius.circular(14)),
                            child: const Icon(Icons.arrow_forward_rounded, size: 18, color: Colors.white),
                          ),
                        )

                      ]),
                    ),

                  ]),
                ),
              );
            }),
          ),


          adsController.isLoading ? Center(child: Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor)),
          )) : const SizedBox(),
        ]);
      }
    );
  }
}

