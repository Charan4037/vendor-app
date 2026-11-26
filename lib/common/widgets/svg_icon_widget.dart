import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Square SVG asset with an optional single-colour tint.
///
/// Use this (not CustomAssetImageWidget) for the Vendorly icon pack: it keeps the
/// icon square, never asks for an unbounded size and behaves the same on mobile and web.
class SvgIconWidget extends StatelessWidget {
  final String asset;
  final double size;
  final Color? color;
  const SvgIconWidget(this.asset, {super.key, required this.size, this.color});

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      asset,
      width: size, height: size,
      fit: BoxFit.contain,
      colorFilter: color != null ? ColorFilter.mode(color!, BlendMode.srcIn) : null,
    );
  }
}
