import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/features/store/domain/models/item_model.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/util/styles.dart';

class ImageViewerScreen extends StatelessWidget {
  final Item item;
  const ImageViewerScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {

    Get.find<StoreController>().setImageIndex(0, false);
    List<String?> imageList = [];
    imageList.add(item.imageFullUrl);
    imageList.addAll(item.imagesFullUrl ?? <String?>[]);
    final PageController pageController = PageController();
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,

      appBar: CustomAppBarWidget(title: 'item_images'.tr),

      body: GetBuilder<StoreController>(builder: (storeController) {
        return Column(children: [

          Expanded(child: Stack(children: [

            PhotoViewGallery.builder(
              scrollPhysics: const BouncingScrollPhysics(),
              backgroundDecoration: BoxDecoration(color: t.page),
              itemCount: imageList.length,
              pageController: pageController,
              builder: (BuildContext context, int index) {
                return PhotoViewGalleryPageOptions(
                  imageProvider: NetworkImage('${imageList[index]}'),
                  initialScale: PhotoViewComputedScale.contained,
                  heroAttributes: PhotoViewHeroAttributes(tag: index.toString()),
                );
              },
              loadingBuilder: (context, event) => Center(child: SizedBox(width: 20.0, height: 20.0, child: CircularProgressIndicator(
                value: event == null ? 0 : event.cumulativeBytesLoaded / event.expectedTotalBytes!,
                color: t.brand,
              ))),
              onPageChanged: (int index) => storeController.setImageIndex(index, true),
            ),

            storeController.imageIndex != 0 ? Positioned(
              left: 12, top: 0, bottom: 0,
              child: Align(
                alignment: Alignment.center,
                child: Container(
                decoration: BoxDecoration(
                  color: t.card.withValues(alpha: 0.92),
                  shape: BoxShape.circle,
                  border: Border.all(color: t.cardBorder),
                  boxShadow: t.cardShadow,
                ),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () {
                    if(storeController.imageIndex > 0) {
                      pageController.animateToPage(
                        storeController.imageIndex-1,
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  child: Padding(padding: const EdgeInsets.all(6), child: Icon(Icons.chevron_left_rounded, size: 30, color: t.text)),
                ),
              )),
            ) : const SizedBox(),

            storeController.imageIndex != imageList.length-1 ? Positioned(
              right: 12, top: 0, bottom: 0,
              child: Align(
                alignment: Alignment.center,
                child: Container(
                decoration: BoxDecoration(
                  color: t.card.withValues(alpha: 0.92),
                  shape: BoxShape.circle,
                  border: Border.all(color: t.cardBorder),
                  boxShadow: t.cardShadow,
                ),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () {
                    if(storeController.imageIndex < imageList.length) {
                      pageController.animateToPage(
                        storeController.imageIndex+1,
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  child: Padding(padding: const EdgeInsets.all(6), child: Icon(Icons.chevron_right_rounded, size: 30, color: t.text)),
                ),
              )),
            ) : const SizedBox(),

            if(imageList.length > 1)
              Positioned(
                bottom: 20, left: 0, right: 0,
                child: Center(child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(color: t.card.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(20), border: Border.all(color: t.cardBorder)),
                  child: Text('${storeController.imageIndex + 1} / ${imageList.length}', style: robotoBold.copyWith(fontSize: 13, color: t.text)),
                )),
              ),

          ])),

        ]);
      }),
    );
  }
}
