import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// The big button of the AI sheets: an icon and a label that shrinks instead of spilling out on narrow screens.
/// Filled green by default, or just a green outline when [outlined].
class AiActionButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final VoidCallback onPressed;
  final bool outlined;
  final bool isLoading;
  const AiActionButton({super.key, required this.text, required this.icon, required this.onPressed, this.outlined = false, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color foreground = outlined ? t.brandDark : Colors.white;
    final BorderRadius radius = BorderRadius.circular(14);

    return Material(
      color: outlined ? Colors.transparent : (isLoading ? t.brand.withValues(alpha: 0.7) : t.brand),
      shape: RoundedRectangleBorder(borderRadius: radius, side: outlined ? BorderSide(color: t.brand) : BorderSide.none),
      child: InkWell(
        onTap: isLoading ? null : onPressed,
        borderRadius: radius,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: isLoading ? Row(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(foreground))),
              const SizedBox(width: 10),
              Text('loading'.tr, maxLines: 1, style: robotoBold.copyWith(fontSize: 15, color: foreground)),
            ]) : Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 20, color: outlined ? t.brand : foreground),
              const SizedBox(width: 10),
              Text(text, maxLines: 1, style: robotoBold.copyWith(fontSize: 15, color: foreground)),
            ]),
          ),
        ),
      ),
    );
  }
}
