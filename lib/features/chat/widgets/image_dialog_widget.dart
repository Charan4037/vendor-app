import 'package:flutter/material.dart';
import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';

class ImageDialogWidget extends StatelessWidget {
  final String imageUrl;
  const ImageDialogWidget({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final AppDialogColors c = AppDialogColors.of(context);

    return AppDialogShell(
      maxWidth: 520,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                icon: Icon(Icons.close_rounded, color: c.muted),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),

            Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: c.surface, border: Border.all(color: c.line)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: CustomImageWidget(
                  image: imageUrl,
                  fit: BoxFit.contain, height: MediaQuery.of(context).size.width - 130, width: MediaQuery.of(context).size.width,
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}
