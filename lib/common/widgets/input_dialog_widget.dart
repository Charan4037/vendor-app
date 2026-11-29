import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// Asks for a number of minutes (the preparation time of an order). Same look as the other dialogs: tinted badge, bold title,
/// a big soft-grey number box with "min" on its right, optional quick picks ([quickValues], e.g. 10 / 15 / 20 / 30) and two
/// 46 px buttons (Cancel quiet on the left, Submit green on the right).
class InputDialogWidget extends StatefulWidget {
  final String icon;
  final String? title;
  final String description;
  final Function(String? value) onPressed;
  /// Numbers shown as one-tap choices under the box. Empty = no quick picks.
  final List<int> quickValues;
  const InputDialogWidget({super.key, required this.icon, this.title, required this.description, required this.onPressed, this.quickValues = const []});

  @override
  State<InputDialogWidget> createState() => _InputDialogWidgetState();
}

class _InputDialogWidgetState extends State<InputDialogWidget> {
  final TextEditingController _textEditingController = TextEditingController();

  @override
  void dispose() {
    _textEditingController.dispose();
    super.dispose();
  }

  void _submit() {
    final String value = _textEditingController.text.trim();
    if(value.isEmpty) {
      showCustomSnackBar('please_provide_processing_time'.tr);
    }else {
      widget.onPressed(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppDialogColors c = AppDialogColors.of(context);
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: color, width: width));

    return AppDialogShell(
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          AppDialogIconBubble(image: widget.icon),
          const SizedBox(height: 18),

          AppDialogTexts(title: widget.title, description: widget.description),
          const SizedBox(height: 22),

          /// the number box
          TextField(
            controller: _textEditingController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
            onSubmitted: (_) => _submit(),
            textAlign: TextAlign.center,
            cursorColor: c.green,
            style: robotoBold.copyWith(fontSize: 24, color: c.text),
            decoration: InputDecoration(
              hintText: 'enter_processing_time'.tr,
              hintStyle: robotoRegular.copyWith(fontSize: 15, color: c.muted.withValues(alpha: 0.8)),
              suffixText: 'min_short'.tr,
              suffixStyle: robotoBold.copyWith(fontSize: 15, color: c.muted),
              filled: true,
              fillColor: c.surface,
              contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              border: border(Colors.transparent, 0),
              enabledBorder: border(c.line, 1),
              focusedBorder: border(c.green, 1.6),
            ),
          ),

          /// quick picks
          if(widget.quickValues.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.center, spacing: 8, runSpacing: 8,
              children: [
                for(final int value in widget.quickValues)
                  _QuickPick(label: '$value ${'min_short'.tr}', onTap: () {
                    _textEditingController.text = '$value';
                    _textEditingController.selection = TextSelection.collapsed(offset: _textEditingController.text.length);
                  }),
              ],
            ),
          ],
          const SizedBox(height: 24),

          GetBuilder<OrderController>(builder: (orderController) {
            if(orderController.isLoading) {
              return const AppDialogBusy();
            }
            return Row(children: [
              Expanded(child: AppDialogButton(label: 'cancel'.tr, kind: AppDialogButtonKind.quiet, onTap: () => Get.back())),
              const SizedBox(width: 12),
              Expanded(child: AppDialogButton(label: 'submit'.tr, onTap: _submit)),
            ]);
          }),

        ]),
      ),
    );
  }
}

/// A small round-cornered choice under the number box ("10 min").
class _QuickPick extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _QuickPick({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final AppDialogColors c = AppDialogColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: c.green.withValues(alpha: c.dark ? 0.16 : 0.09),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.green.withValues(alpha: 0.35)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Text(label, style: robotoBold.copyWith(fontSize: 13, color: c.dark ? c.text : c.green)),
          ),
        ),
      ),
    );
  }
}
