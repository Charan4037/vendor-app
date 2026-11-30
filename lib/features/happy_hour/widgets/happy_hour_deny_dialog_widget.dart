import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_store/common/widgets/custom_text_field_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


class HappyHourDenyDialogWidget extends StatefulWidget {
  final Function(String? reason) onSubmit;
  const HappyHourDenyDialogWidget({super.key, required this.onSubmit});

  static Future<T?> show<T>({required Function(String? reason) onSubmit}) {
    return Get.dialog<T>(HappyHourDenyDialogWidget(onSubmit: onSubmit));
  }

  @override
  State<HappyHourDenyDialogWidget> createState() => _HappyHourDenyDialogWidgetState();
}

class _HappyHourDenyDialogWidgetState extends State<HappyHourDenyDialogWidget> {

  final TextEditingController _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return AppDialogShell(
      maxWidth: 500,
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [

          Text(
            'deny'.tr,
            style: robotoBold.copyWith(fontSize: 19, height: 1.25, color: t.danger),
          ),
          const SizedBox(height: 6),

          Text(
            'rejection_reason'.tr,
            style: robotoRegular.copyWith(fontSize: 14, color: t.textMuted),
          ),
          const SizedBox(height: 14),

          CustomTextFieldWidget(
            controller: _reasonController,
            hintText: 'rejection_reason'.tr,
            maxLines: 3,
            maxLength: 255,
            inputAction: TextInputAction.done,
            showLabelText: false,
            capitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 18),

          Row(children: [

            Expanded(child: AppDialogButton(
              label: 'cancel'.tr,
              kind: AppDialogButtonKind.quiet,
              onTap: () => Get.back(),
            )),
            const SizedBox(width: 12),

            Expanded(child: AppDialogButton(
              label: 'deny'.tr,
              kind: AppDialogButtonKind.danger,
              onTap: () {
                Get.back();
                final String reason = _reasonController.text.trim();
                widget.onSubmit(reason.isEmpty ? null : reason);
              },
            )),

          ]),

        ]),
      ),
    );
  }
}
