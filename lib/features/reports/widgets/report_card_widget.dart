import 'package:flutter/material.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// The colour family of a report card's icon tile.
enum ReportTone { green, amber, blue }

class _ToneColors {
  final Color bg;
  final Color border;
  final Color fg;
  const _ToneColors(this.bg, this.border, this.fg);

  static _ToneColors of(ReportTone tone, bool dark) {
    switch(tone) {
      case ReportTone.green:
        return dark ? _ToneColors(const Color(0xFF1F7A45).withValues(alpha: 0.18), const Color(0xFF1F7A45).withValues(alpha: 0.45), const Color(0xFF5FD08D))
            : const _ToneColors(Color(0xFFE9F5EE), Color(0xFFC3E0CE), Color(0xFF1F7A45));
      case ReportTone.amber:
        return dark ? _ToneColors(const Color(0xFFF5C451).withValues(alpha: 0.15), const Color(0xFFF5C451).withValues(alpha: 0.4), const Color(0xFFF5C451))
            : const _ToneColors(Color(0xFFFFF3DC), Color(0xFFF4DCA8), Color(0xFFB86A00));
      case ReportTone.blue:
        return dark ? _ToneColors(const Color(0xFF4C6EF5).withValues(alpha: 0.18), const Color(0xFF4C6EF5).withValues(alpha: 0.45), const Color(0xFF9DB1FF))
            : const _ToneColors(Color(0xFFEAF0FD), Color(0xFFC9D7F7), Color(0xFF3556C9));
    }
  }
}

/// One report on the Reports page: a coloured icon tile, the name, a two-line description and an arrow.
class ReportCardWidget extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final ReportTone tone;
  final VoidCallback onTap;
  const ReportCardWidget({super.key, required this.title, required this.subtitle, required this.icon, required this.onTap, this.tone = ReportTone.green});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final _ToneColors c = _ToneColors.of(tone, t.dark);

    return Semantics(
      button: true, label: title,
      child: Material(
        color: t.card, borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap, borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: t.card, borderRadius: BorderRadius.circular(20),
              border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
            ),
            child: Row(children: [

              Container(
                height: 56, width: 56,
                decoration: BoxDecoration(color: c.bg, borderRadius: BorderRadius.circular(17), border: Border.all(color: c.border, width: 1.5)),
                child: Icon(icon, size: 28, color: c.fg),
              ),
              const SizedBox(width: 14),

              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 16.5, height: 1.2, color: t.text)),
                const SizedBox(height: 4),
                Text(subtitle, maxLines: 3, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 13.5, height: 1.35, color: t.textMuted)),
              ])),
              const SizedBox(width: 10),

              Container(
                height: 36, width: 36,
                decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder)),
                child: Icon(Icons.arrow_forward_rounded, size: 19, color: t.brandDark),
              ),

            ]),
          ),
        ),
      ),
    );
  }
}
