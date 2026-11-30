import 'package:flutter/material.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';

/// Increment / decrement button used in the order-edit screens: a green round "+", a soft grey round "-". When
/// [showRemoveIcon] is true the decrement button turns into a delete (trash) icon.
class QuantityButton extends StatelessWidget {
  final bool isIncrement;
  final VoidCallback? onTap;
  final bool showRemoveIcon;
  final Color? color;
  final double size;
  const QuantityButton({super.key, required this.isIncrement, required this.onTap, this.showRemoveIcon = false, this.color, this.size = 26});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color plus = color ?? t.brand;

    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        height: size, width: size,
        margin: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(width: 1, color: showRemoveIcon ? Colors.transparent : isIncrement ? plus : t.neutralTileBorder),
          color: showRemoveIcon ? Colors.transparent : isIncrement ? plus : t.neutralTileBg,
        ),
        alignment: Alignment.center,
        child: showRemoveIcon ? Image.asset(Images.deleteIcon, height: size * 0.7, width: size * 0.7) : Icon(
          isIncrement ? Icons.add_rounded : Icons.remove_rounded,
          size: size * 0.7,
          color: isIncrement ? Colors.white : t.neutralIcon,
        ),
      ),
    );
  }
}
