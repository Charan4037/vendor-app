import 'package:flutter/material.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// A thin rounded outline (same look as the text fields) with a small title sitting on its top edge.
class LabelWidget extends StatelessWidget {
  final String labelText;
  final Widget child;
  final EdgeInsetsGeometry? padding;
  const LabelWidget({super.key, required this.labelText, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color line = dark ? Colors.white.withValues(alpha: 0.18) : const Color(0xFFCBD3CE);
    final Color muted = dark ? Colors.white.withValues(alpha: 0.6) : const Color(0xFF5B6B62);

    return Stack(clipBehavior: Clip.none, children: [

      Container(
        padding: padding,
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          border: Border.all(color: line),
          borderRadius: BorderRadius.circular(14),
        ),
        child: child,
      ),

      Positioned(
        left: 12, top: -11,
        child: Container(
          decoration: BoxDecoration(color: Theme.of(context).cardColor),
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Text(labelText, style: robotoMedium.copyWith(color: muted, fontSize: 12)),
        ),
      ),

    ]);
  }
}
