part of '../screens/bundle_package_list_screen.dart';

/// One row of the package list: the name, a strip of the items it contains, the
/// discounted price against what those items cost separately, and the actions
/// menu.
class _BundlePackageCard extends StatelessWidget {
  final BundlePackage bundle;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  /// How many thumbnails the strip shows before the rest become a "+n".
  static const int _visibleThumbnails = 3;

  const _BundlePackageCard({required this.bundle, required this.onTap, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ProfileTokens t = ProfileTokens.of(context);
    final double basePrice = bundle.basePrice ?? 0;
    final double finalPrice = bundle.price;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: t.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: t.cardBorder),
            boxShadow: t.cardShadow,
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            Row(children: [
              Expanded(child: Text(
                bundle.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoBold.copyWith(fontSize: 16, color: t.text),
              )),
              const SizedBox(width: 8),

              CustomPopupMenuButton(
                items: [
                  MenuItem('edit'.tr, Icons.edit, 0, theme.primaryColor),
                  MenuItem('delete'.tr, Icons.delete, 1, theme.colorScheme.error),
                ],
                onSelected: (value) => value == 0 ? onEdit() : onDelete(),
                child: Container(
                  height: 34, width: 34,
                  decoration: BoxDecoration(
                    color: t.neutralTileBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: t.neutralTileBorder),
                  ),
                  child: Icon(Icons.more_vert_rounded, size: 19, color: t.neutralIcon),
                ),
              ),
            ]),
            const SizedBox(height: 12),

            Row(children: [

              _ThumbnailStrip(
                images: bundle.cardImages,
                totalCount: bundle.isShowingOwnThumbnail ? 1 : (bundle.itemCount ?? bundle.itemImages.length),
                maxVisible: _visibleThumbnails,
              ),
              const SizedBox(width: 12),

              Expanded(child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center, spacing: 6, runSpacing: 2,
                children: [
                  Text(
                    PriceConverterHelper.convertPrice(finalPrice),
                    style: robotoBold.copyWith(fontSize: 16, color: t.brandDark),
                  ),

                  /// Only worth showing when the bundle actually saves the customer
                  /// something — an undiscounted package would print the same figure twice.
                  if(basePrice > finalPrice)
                    Text(
                      PriceConverterHelper.convertPrice(basePrice),
                      style: robotoRegular.copyWith(
                        fontSize: 13, color: t.textMuted,
                        decoration: TextDecoration.lineThrough, decorationColor: t.textMuted,
                      ),
                    ),
                ],
              )),

              /// Status and window folded into one label by the server — rendered,
              /// not recomputed.
              if((bundle.visibilityStatus ?? '').isNotEmpty) ...[
                const SizedBox(width: 8),
                Flexible(child: _StatusPill(status: bundle.visibilityStatus!)),
              ],

            ]),

          ]),
        ),
      ),
    );
  }
}

/// The server's status label as a soft pill: green when running, blue when scheduled, grey when ended, red otherwise.
class _StatusPill extends StatelessWidget {
  final String status;
  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color color = switch(status) {
      'running' => t.dark ? const Color(0xFF5FD08D) : const Color(0xFF1F7A45),
      'scheduled' => t.dark ? const Color(0xFF9DB1FF) : const Color(0xFF3556C9),
      'ended' => t.textMuted,
      _ => t.danger,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(status.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 11.5, color: color)),
    );
  }
}

/// The overlapping circular thumbnails on a package card, with a "+n" chip
/// standing in for whatever does not fit.
class _ThumbnailStrip extends StatelessWidget {
  final List<String> images;
  final int totalCount;
  final int maxVisible;

  static const double _size = 34;

  /// How far each circle is tucked under the one before it.
  static const double _overlap = 10;

  const _ThumbnailStrip({required this.images, required this.totalCount, required this.maxVisible});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ProfileTokens t = ProfileTokens.of(context);

    /// A bundle with no thumbnail of its own still gets one circle, so the row
    /// reads as "no picture" rather than as the strip having failed to render.
    final List<String> shown = images.isEmpty ? const [''] : images;

    final int visibleCount = shown.length < maxVisible ? shown.length : maxVisible;
    final int hiddenCount = totalCount - visibleCount;
    final bool showCounter = hiddenCount > 0;
    final int circleCount = visibleCount + (showCounter ? 1 : 0);
    final double step = _size - _overlap;

    return SizedBox(
      height: _size,
      width: _size + step * (circleCount - 1),
      child: Stack(children: List.generate(circleCount, (index) {
        final bool isCounter = showCounter && index == visibleCount;

        return Positioned(
          left: step * index,
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(_size / 2),
            child: Container(
              height: _size, width: _size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCounter ? t.tileBg : theme.disabledColor.withAlpha(50),
                border: Border.all(color: isCounter ? t.tileBorder : t.card, width: 1.5),
              ),
              alignment: Alignment.center,
              clipBehavior: Clip.antiAlias,
              child: isCounter ? Text(
                '+$hiddenCount',
                style: robotoBold.copyWith(fontSize: 11, color: t.brandDark),
              ) : ClipOval(child: CustomImageWidget(image: shown[index], height: _size, width: _size, fit: BoxFit.fill)),
            ),
          ),
        );
      })),
    );
  }
}
