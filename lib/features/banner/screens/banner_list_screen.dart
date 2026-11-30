import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';
import 'package:sixam_mart_store/features/banner/controllers/banner_controller.dart';
import 'package:sixam_mart_store/features/coupon/widgets/offer_ui_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:url_launcher/url_launcher_string.dart';

class BannerListScreen extends StatefulWidget {
  const BannerListScreen({super.key});

  @override
  State<BannerListScreen> createState() => _BannerListScreenState();
}

class _BannerListScreenState extends State<BannerListScreen> {
  final tooltipController = JustTheController();
  @override
  void initState() {
    Get.find<BannerController>().getBannerList();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(
        title: 'banner_list'.tr,
        menuWidget: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: JustTheTooltip(
            backgroundColor: Colors.black87,
            controller: tooltipController,
            preferredDirection: AxisDirection.down,
            borderRadius: BorderRadius.circular(14),
            tailLength: 14,
            tailBaseWidth: 20,
            content: Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Row(children: [
                  Image.asset(Images.noteIcon, height: 21, width: 21),
                  const SizedBox(width: Dimensions.paddingSizeSmall),
                  Text('note'.tr, style: robotoBold.copyWith(color: Colors.white)),
                ]),
                const SizedBox(height: Dimensions.paddingSizeDefault),
                Text('customer_will_see_these_banners_in_your_store_details_page_in_website_and_user_apps'.tr,
                  style: robotoMedium.copyWith(color: Colors.white, fontSize: Dimensions.fontSizeSmall),
                ),
              ]),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => tooltipController.showTooltip(),
              child: const OfferIconTile(icon: Icons.info_outline_rounded, size: 38),
            ),
          ),
        ),
      ),

      body: Column(
        children: [
          Expanded(
            child: GetBuilder<BannerController>(builder: (bannerController) {

              if(bannerController.storeBannerList == null) {
                return const Center(child: CircularProgressIndicator());
              }
              if(bannerController.storeBannerList!.isEmpty) {
                return ListView(children: [OfferEmptyState(icon: Icons.image_outlined, text: 'no_banner_found'.tr)]);
              }

              return ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                itemCount: bannerController.storeBannerList!.length,
                itemBuilder: (context, index) {
                  final banner = bannerController.storeBannerList![index];
                  final bool hasLink = banner.defaultLink != null;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: OfferSurface(
                      padding: const EdgeInsets.all(12),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: AspectRatio(
                            aspectRatio: 3 / 1.2,
                            child: CustomImageWidget(image: '${banner.imageFullUrl}', fit: BoxFit.cover, width: double.infinity),
                          ),
                        ),
                        const SizedBox(height: 12),

                        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                            Text(
                              banner.title.toString(), maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: robotoBold.copyWith(fontSize: 15.5, height: 1.25, color: t.text),
                            ),
                            const SizedBox(height: 6),

                            Row(children: [
                              Icon(Icons.link_rounded, size: 16, color: hasLink ? t.brandDark : t.textMuted),
                              const SizedBox(width: 5),
                              Expanded(child: InkWell(
                                onTap: () {
                                  if(banner.defaultLink != null) {
                                    _launchURL(banner.defaultLink.toString());
                                  }
                                },
                                child: Text(
                                  hasLink ? banner.defaultLink.toString() : '${'redirection_url'.tr}: N/A',
                                  maxLines: 1, overflow: TextOverflow.ellipsis,
                                  style: robotoMedium.copyWith(fontSize: 13, color: hasLink ? t.brandDark : t.textMuted, decoration: hasLink ? TextDecoration.underline : null, decorationColor: t.brandDark),
                                ),
                              )),
                            ]),

                          ])),
                          const SizedBox(width: 10),

                          InkWell(
                            borderRadius: BorderRadius.circular(13),
                            onTap: (){
                              bannerController.getBannerDetails(banner.id!).then((bannerDetails) {
                                if(bannerDetails != null) {
                                  Get.toNamed(RouteHelper.getAddBannerRoute(storeBannerListModel: bannerDetails));
                                }
                              });
                            },
                            child: const OfferSquareIcon(icon: Icons.edit_outlined, size: 42, iconSize: 20),
                          ),
                          const SizedBox(width: 8),

                          InkWell(
                            borderRadius: BorderRadius.circular(13),
                            onTap: (){
                              Get.dialog(ConfirmationDialogWidget(icon: Images.support, description: 'are_you_sure_to_delete_this_banner'.tr,
                                onYesPressed: () {
                                if(banner.id != null) {
                                  bannerController.deleteBanner(banner.id);
                                }
                              }), useSafeArea: false);
                            },
                            child: OfferSquareIcon(
                              icon: Icons.delete_outline_rounded, size: 42, iconSize: 20, color: t.danger,
                              background: t.dark ? t.danger.withValues(alpha: 0.16) : const Color(0xFFFEF2F2), border: t.dangerBorder,
                            ),
                          ),

                        ]),
                      ]),
                    ),
                  );
                },
              );
            }),
          ),

          Container(
            decoration: BoxDecoration(color: t.card, border: Border(top: BorderSide(color: t.cardBorder))),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: GetBuilder<BannerController>(builder: (bannerController) {
                  return CustomButtonWidget(
                    onPressed: () => Get.toNamed(RouteHelper.getAddBannerRoute(storeBannerListModel: null)),
                    buttonText: 'add_new_banner'.tr,
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launchURL(String url) async {
    if (await canLaunchUrlString(url)) {
      await launchUrlString(url, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $url';
    }
  }

}
