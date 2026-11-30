import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/reels/controllers/reels_controller.dart';
import 'package:sixam_mart_store/features/reels/domain/models/reel_model.dart';
import 'package:sixam_mart_store/features/reels/widgets/reel_status_pill_widget.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// One reel in the list: a white rounded card with the thumbnail on the left, the reel number and a status pill, the description,
/// and a soft panel with views / likes / store visits. The three dots open the actions (view, edit, switch on / off, delete).
class ReelCardWidget extends StatelessWidget {
  final Reel reel;
  final VoidCallback? onTap;

  const ReelCardWidget({super.key, required this.reel, this.onTap});

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final BorderRadius radius = BorderRadius.circular(18);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: t.card, borderRadius: radius, border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildThumbnail(context, t),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderRow(context, t),
                      const SizedBox(height: 6),
                      Text(
                        reel.description ?? '',
                        style: robotoRegular.copyWith(fontSize: 13, height: 1.35, color: t.textSecondary),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 10),
                      _buildStatsRow(context, t),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail(BuildContext context, ProfileTokens t) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: reel.thumbnailFullUrl != null && reel.thumbnailFullUrl!.isNotEmpty
          ? CustomImageWidget(image: reel.thumbnailFullUrl!, width: 88, height: 128, fit: BoxFit.cover)
          : Container(
              width: 88,
              height: 128,
              color: t.neutralTileBg,
              child: Icon(Icons.play_circle_outline_rounded, size: 34, color: t.neutralIcon.withValues(alpha: 0.5)),
            ),
    );
  }

  Widget _buildHeaderRow(BuildContext context, ProfileTokens t) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text.rich(
                TextSpan(children: [
                  TextSpan(text: 'reel_id'.tr, style: robotoMedium.copyWith(fontSize: 13, color: t.textMuted)),
                  TextSpan(text: ' #${reel.id ?? ''}', style: robotoBold.copyWith(fontSize: 14, color: t.text)),
                ]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              ReelStatusPillWidget(status: reel.reelStatusLabel),
            ],
          ),
        ),
        PopupMenuButton<String>(
          onSelected: (value) => _handleMenuAction(context, value),
          padding: EdgeInsets.zero,
          itemBuilder: (BuildContext context) {
            return _getMenuItems().map((item) {
              return PopupMenuItem<String>(
                value: item['value'],
                height: 42,
                child: Row(children: [
                  Expanded(child: Text(
                    (item['label'] as String).tr,
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: robotoMedium.copyWith(fontSize: 13.5),
                  )),
                  const SizedBox(width: 12),
                  item['icon']
                ]),
              );
            }).toList();
          },
          child: Container(
            height: 30, width: 30,
            margin: const EdgeInsets.only(left: 4),
            decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(10)),
            child: Icon(Icons.more_vert_rounded, size: 18, color: t.neutralIcon),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(BuildContext context, ProfileTokens t) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Expanded(child: _statItem(t, icon: Icons.remove_red_eye_outlined, label: 'views'.tr, value: _formatCount(reel.totalViews ?? 0))),
          Container(height: 26, width: 1, color: t.neutralTileBorder),
          Expanded(child: _statItem(t, icon: Icons.favorite_border_rounded, label: 'likes'.tr, value: _formatCount(reel.totalLikes ?? 0))),
          Container(height: 26, width: 1, color: t.neutralTileBorder),
          Expanded(child: _statItem(t, icon: Icons.store_mall_directory_outlined, label: 'visits'.tr, value: _formatCount(reel.totalStoreVisits ?? 0))),
        ],
      ),
    );
  }

  Widget _statItem(ProfileTokens t, {required IconData icon, required String label, required String value}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(fit: BoxFit.scaleDown, child: Text(value, maxLines: 1, style: robotoBold.copyWith(fontSize: 14, color: t.text))),
        const SizedBox(height: 1),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 11, color: t.textMuted),
            const SizedBox(width: 3),
            Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, style: robotoRegular.copyWith(fontSize: 10.5, color: t.textMuted)))),
          ],
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _getMenuItems() {
    switch (reel.reelStatusLabel) {
      case 'live':
        return [
          {'value': 'view', 'label': 'view_reel', 'icon': Image.asset(Images.view, color: Color(0xFF107980), height: 18, width: 18,)},
          {'value': 'deactivate', 'label': 'deactivate_reel', 'icon': SizedBox(
            width: 24,
            height: 18,
            child: Transform.scale(
              scale: 0.6,
              child: IgnorePointer(
                child: Switch(
                  value: true,
                  onChanged: (bool value) {},
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  thumbColor: WidgetStateProperty.all(Colors.white),
                  trackColor: WidgetStateProperty.resolveWith<Color>((states) {
                    return Color(0xFF107980);
                  }),
                ),
              ),
            ),
          )},
          {'value': 'edit', 'label': 'edit_reel', 'icon': Icon(Icons.edit, color: Colors.blue, size: 20,)},
          {'value': 'delete', 'label': 'delete_reel', 'icon': Image.asset(Images.delete, color: Colors.red, height: 18, width: 18,)},
        ];
      case 'upcoming':
        return [
          {'value': 'view', 'label': 'view_reel', 'icon': Image.asset(Images.view, color: Color(0xFF107980), height: 18, width: 18,)},
          {'value': 'edit', 'label': 'edit_reel', 'icon': Icon(Icons.edit, color: Colors.blue, size: 18,)},
          {'value': 'delete', 'label': 'delete_reel', 'icon': Image.asset(Images.delete, color: Colors.red, height: 18, width: 18,)},
        ];
      case 'expired':
        return [
          {'value': 'view', 'label': 'view_reel', 'icon': Image.asset(Images.view, color: Color(0xFF107980), height: 18, width: 18,)},
          {'value': 'delete', 'label': 'delete_reel', 'icon': Image.asset(Images.delete, color: Colors.red, height: 18, width: 18,)},
        ];
      case 'deactivated':
        return [
          {'value': 'view', 'label': 'view_reel', 'icon': Image.asset(Images.view, color: Color(0xFF107980), height: 18, width: 18,)},
          {'value': 'edit', 'label': 'edit_reel', 'icon': Icon(Icons.edit, color: Colors.blue, size: 18,)},
          {'value': 'activate', 'label': 'activate_reel', 'icon': SizedBox(
            width: 24,
            height: 18,
            child: Transform.scale(
              scale: 0.6,
              child: IgnorePointer(
                child: Switch(
                  value: false,
                  onChanged: (bool value) {},
                  trackOutlineColor:  WidgetStateProperty.resolveWith<Color>((states) {
                    return Color(0xFF107980);
                  }),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  thumbColor: WidgetStateProperty.all(Color(0xFF107980)),
                  trackColor: WidgetStateProperty.resolveWith<Color>((states) {
                    return Color(0xFF107980).withAlpha(25);
                  }),
                ),
              ),
            ),
          )},
          {'value': 'delete', 'label': 'delete_reel', 'icon': Image.asset(Images.delete, color: Colors.red, height: 18, width: 18,)},
        ];
      default:
        return [
          {'value': 'view', 'label': 'view_reel', 'icon': Image.asset(Images.view, color: Color(0xFF107980), height: 18, width: 18,)},
          {'value': 'delete', 'label': 'delete_reel', 'icon': Image.asset(Images.delete, color: Colors.red, height: 18, width: 18,)},
        ];
    }
  }

  void _handleMenuAction(BuildContext context, String value) {
    switch (value) {
      case 'view':
        Get.toNamed(RouteHelper.getReelDetailsRoute(reel));
        break;
      case 'edit':
        Get.toNamed(RouteHelper.getAddReelRoute(reel: reel));
        break;
      case 'deactivate':
        Get.find<ReelsController>().changeReelStatus(reel.id!, 0);
        break;
      case 'activate':
        Get.find<ReelsController>().changeReelStatus(reel.id!, 1);
        break;
      case 'delete':
        Get.dialog(ConfirmationDialogWidget(
          icon: Images.deleteDialogIcon,
          title: 'delete_reel'.tr,
          description: 'are_you_sure_you_want_to_delete_this_reel'.tr,
          onYesPressed: () {
            Get.back();
            Get.find<ReelsController>().deleteReel(reel.id!);
          },
        ));
        break;
    }
  }
}
