import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

class DottedVideoBorder extends StatelessWidget {
  final Function() onTap;
  final String? text;
  final bool showErrorBorder;
  const DottedVideoBorder({super.key, required this.onTap, this.showErrorBorder = false, this.text});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color accent = showErrorBorder ? t.danger : t.brand;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: DottedBorder(
        options: RoundedRectDottedBorderOptions(
          dashPattern: const [8, 4],
          strokeWidth: 1.2,
          color: showErrorBorder ? t.danger : (t.dark ? t.tileBorder : t.brand.withValues(alpha: 0.55)),
          radius: const Radius.circular(16),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: showErrorBorder ? t.danger.withValues(alpha: t.dark ? 0.1 : 0.05) : t.tileBg.withValues(alpha: t.dark ? 0.5 : 0.45),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    height: 40, width: 40, alignment: Alignment.center,
                    decoration: BoxDecoration(color: t.card, shape: BoxShape.circle, border: Border.all(color: showErrorBorder ? t.dangerBorder : t.tileBorder)),
                    child: Icon(Icons.cloud_upload_outlined, color: accent, size: 22),
                  ),
                  const SizedBox(height: 6),
                  Flexible(child: Text(text ?? "upload_file".tr, textAlign: TextAlign.center, maxLines: 3, overflow: TextOverflow.ellipsis,
                    style: robotoMedium.copyWith(fontSize: 12,
                      color: showErrorBorder ? t.danger : t.textSecondary,
                    ),
                  )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
