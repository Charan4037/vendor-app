import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/common/widgets/network_video_preview_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/reels/domain/models/reel_model.dart';
import 'package:sixam_mart_store/features/reels/widgets/reel_status_pill_widget.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/util/styles.dart';

class ReelDetailsScreen extends StatelessWidget {
  final Reel reel;
  const ReelDetailsScreen({super.key, required this.reel});

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return 'always_visible'.tr;
    try {
      return DateConverterHelper.convertDateToDate(raw);
    } catch (_) {
      return raw;
    }
  }

  /// A white rounded card with a thin border and a light shadow - the card of the finished pages.
  BoxDecoration _cardDecoration(ProfileTokens t) {
    return BoxDecoration(
      color: t.card,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: t.cardBorder),
      boxShadow: t.cardShadow,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final bool hasVideo = reel.videoFullUrl != null && reel.videoFullUrl!.isNotEmpty;

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(title: 'reels_details'.tr),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPreview(context, t, hasVideo),
            const SizedBox(height: 14),
            _buildDescriptionCard(context, t),
            const SizedBox(height: 14),
            _buildValidityCard(context, t),
            const SizedBox(height: 14),
            _buildStatsCard(context, t),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview(BuildContext context, ProfileTokens t, bool hasVideo) {
    final double height = MediaQuery.of(context).size.height * 0.45;

    if (hasVideo) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('video'.tr, style: robotoBold.copyWith(fontSize: 16, color: t.text)),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: NetworkVideoPreviewWidget(
            videoFile: reel.videoFullUrl!,
            height: height,
          ),
        ),
      ]);
    }

    return SizedBox(
      width: double.infinity,
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: reel.thumbnailFullUrl != null && reel.thumbnailFullUrl!.isNotEmpty
            ? CustomImageWidget(
                image: reel.thumbnailFullUrl!,
                width: double.infinity,
                height: height,
                fit: BoxFit.cover,
              )
            : Container(
                color: t.neutralTileBg,
                alignment: Alignment.center,
                child: Icon(
                  Icons.play_circle_outline_rounded,
                  size: 72,
                  color: t.neutralIcon.withValues(alpha: 0.45),
                ),
              ),
      ),
    );
  }

  Widget _buildDescriptionCard(BuildContext context, ProfileTokens t) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(t),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(text: 'reel_id'.tr, style: robotoMedium.copyWith(fontSize: 14, color: t.textMuted)),
                    TextSpan(text: ' #${reel.id ?? ''}', style: robotoBold.copyWith(fontSize: 15, color: t.text)),
                  ]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              ReelStatusPillWidget(status: reel.reelStatusLabel),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'short_description'.tr,
            style: robotoBold.copyWith(fontSize: 15, color: t.text),
          ),
          const SizedBox(height: 6),
          Text(
            reel.description ?? '',
            style: robotoRegular.copyWith(
              fontSize: 14,
              color: t.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValidityCard(BuildContext context, ProfileTokens t) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(t),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              height: 34, width: 34,
              decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(11), border: Border.all(color: t.tileBorder)),
              child: Icon(Icons.event_rounded, size: 18, color: t.brandDark),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(
              'reel_validity'.tr,
              maxLines: 2, overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: 15, color: t.text),
            )),
          ]),
          const SizedBox(height: 14),
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _buildLabelValue(
                    t,
                    label: 'upload_date'.tr,
                    value: _formatDate(reel.createdAt),
                  ),
                ),

                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                  width: 1, color: t.divider,
                ),

                Expanded(
                  child: _buildLabelValue(
                    t,
                    label: 'expired_date'.tr,
                    value: _formatDate(reel.endDate),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabelValue(ProfileTokens t, {required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: robotoRegular.copyWith(fontSize: 12.5, color: t.textMuted),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: robotoBold.copyWith(fontSize: 14, color: t.text),
        ),
      ],
    );
  }

  Widget _buildStatsCard(BuildContext context, ProfileTokens t) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      decoration: _cardDecoration(t),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _statItem(
                t,
                icon: Icons.remove_red_eye_outlined,
                label: 'views'.tr,
                value: _formatCount(reel.totalViews ?? 0),
              ),
            ),
            VerticalDivider(width: 1, thickness: 1, color: t.divider),
            Expanded(
              child: _statItem(
                t,
                icon: Icons.thumb_up_off_alt_rounded,
                label: 'likes'.tr,
                value: _formatCount(reel.totalLikes ?? 0),
              ),
            ),
            VerticalDivider(width: 1, thickness: 1, color: t.divider),
            Expanded(
              child: _statItem(
                t,
                icon: Icons.store_mall_directory_outlined,
                label: 'store_visits'.tr,
                value: _formatCount(reel.totalStoreVisits ?? 0),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statItem(ProfileTokens t, {required IconData icon, required String label, required String value}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          height: 32, width: 32,
          decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle),
          child: Icon(icon, size: 16, color: t.brandDark),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          maxLines: 1,
          style: robotoBold.copyWith(fontSize: 18, color: t.text),
        ),
        const SizedBox(height: 2),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            label,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: robotoRegular.copyWith(fontSize: 12, color: t.textMuted),
          ),
        ),
      ],
    );
  }
}
