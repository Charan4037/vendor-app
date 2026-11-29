import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// Soft colour families of the small stat tiles (background, border, icon).
enum WalletTone { green, amber, blue, purple }

class _Tone {
  final Color bg;
  final Color border;
  final Color fg;
  const _Tone(this.bg, this.border, this.fg);

  static _Tone of(WalletTone tone, bool dark) {
    switch(tone) {
      case WalletTone.green:
        return dark ? _Tone(const Color(0xFF1F7A45).withValues(alpha: 0.18), const Color(0xFF1F7A45).withValues(alpha: 0.45), const Color(0xFF5FD08D))
            : const _Tone(Color(0xFFE9F5EE), Color(0xFFC3E0CE), Color(0xFF1F7A45));
      case WalletTone.amber:
        return dark ? _Tone(const Color(0xFFF5C451).withValues(alpha: 0.15), const Color(0xFFF5C451).withValues(alpha: 0.4), const Color(0xFFF5C451))
            : const _Tone(Color(0xFFFFF3DC), Color(0xFFF4DCA8), Color(0xFFB86A00));
      case WalletTone.blue:
        return dark ? _Tone(const Color(0xFF4C6EF5).withValues(alpha: 0.18), const Color(0xFF4C6EF5).withValues(alpha: 0.45), const Color(0xFF9DB1FF))
            : const _Tone(Color(0xFFEAF0FD), Color(0xFFC9D7F7), Color(0xFF3556C9));
      case WalletTone.purple:
        return dark ? _Tone(const Color(0xFF8B5CF6).withValues(alpha: 0.2), const Color(0xFF8B5CF6).withValues(alpha: 0.5), const Color(0xFFC4B0FF))
            : const _Tone(Color(0xFFEDE9FE), Color(0xFFD3C6FB), Color(0xFF5B21B6));
    }
  }
}

/// The big green card at the top: the payable balance, and the one or two things the seller can do about it.
class WalletHeroCard extends StatelessWidget {
  final String label;
  final double? amount;
  final List<Widget> actions;
  const WalletHeroCard({super.key, required this.label, required this.amount, this.actions = const []});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: t.dark ? [const Color(0xFF1B6B3E), const Color(0xFF0F4A2B)] : [const Color(0xFF26914F), const Color(0xFF145C34)],
        ),
        boxShadow: t.dark ? null : const [BoxShadow(color: Color(0x4D14603A), blurRadius: 22, offset: Offset(0, 10))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(children: [

        /// soft decoration
        Positioned(right: -40, top: -50, child: Container(height: 170, width: 170, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.07)))),
        Positioned(right: 50, bottom: -60, child: Container(height: 120, width: 120, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.05)))),

        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            Row(children: [
              Container(
                height: 36, width: 36,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.account_balance_wallet_rounded, size: 20, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 14, color: Colors.white.withValues(alpha: 0.88)))),
            ]),
            const SizedBox(height: 14),

            FittedBox(
              fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
              child: Text(PriceConverterHelper.convertPrice(amount), textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 36, height: 1.1, color: Colors.white)),
            ),

            if(actions.isNotEmpty) ...[
              const SizedBox(height: 18),
              Row(children: [
                for(int i = 0; i < actions.length; i++) ...[
                  if(i > 0) const SizedBox(width: 10),
                  Expanded(child: actions[i]),
                ],
              ]),
            ],

          ]),
        ),

      ]),
    );
  }
}

/// A button on the hero card. [primary] is white with green text; the others are see-through white.
/// [dimmed] is a button that is not available right now (it still answers a tap with an explanation).
class WalletHeroButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;
  final bool dimmed;
  const WalletHeroButton({super.key, required this.label, required this.icon, required this.onTap, this.primary = false, this.dimmed = false});

  @override
  Widget build(BuildContext context) {
    final Color fg = primary && !dimmed ? const Color(0xFF14603A) : Colors.white.withValues(alpha: dimmed ? 0.65 : 1);

    return Material(
      color: primary && !dimmed ? Colors.white : Colors.white.withValues(alpha: dimmed ? 0.1 : 0.2),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap, borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 46, padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: primary && !dimmed ? null : Border.all(color: Colors.white.withValues(alpha: 0.35))),
          child: Center(child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 18, color: fg),
              const SizedBox(width: 7),
              Text(label, maxLines: 1, style: robotoBold.copyWith(fontSize: 14, color: fg)),
            ]),
          )),
        ),
      ),
    );
  }
}

/// A small money tile: icon chip, the amount, and what it is.
class WalletStatTile extends StatelessWidget {
  final String label;
  final double? value;
  final IconData icon;
  final WalletTone tone;
  /// A wide tile lays icon, label and amount out in one row.
  final bool wide;
  const WalletStatTile({super.key, required this.label, required this.value, required this.icon, required this.tone, this.wide = false});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final _Tone c = _Tone.of(tone, t.dark);

    final Widget chip = Container(
      height: 36, width: 36,
      decoration: BoxDecoration(color: c.bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: c.border)),
      child: Icon(icon, size: 19, color: c.fg),
    );
    final Widget amount = FittedBox(
      fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
      child: Text(PriceConverterHelper.convertPrice(value), textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: wide ? 22 : 20, height: 1.15, color: t.text)),
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
      ),
      child: wide ? Row(children: [
        chip,
        const SizedBox(width: 12),
        Expanded(child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 14, color: t.textSecondary))),
        const SizedBox(width: 10),
        Flexible(child: amount),
      ]) : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        chip,
        const SizedBox(height: 12),
        amount,
        const SizedBox(height: 3),
        Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, height: 1.25, color: t.textMuted)),
      ]),
    );
  }
}

/// Switch between lists in a soft pill: the raised white chip slides to the chosen side.
class WalletSegmented extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;
  const WalletSegmented({super.key, required this.labels, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final int n = labels.length;

    return Container(
      height: 50, padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: t.neutralTileBorder)),
      child: Stack(children: [

        /// the chip that slides under the chosen label
        AnimatedAlign(
          duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic,
          alignment: Alignment(n < 2 ? 0 : -1 + 2 * selected / (n - 1), 0),
          child: FractionallySizedBox(
            widthFactor: 1 / n, heightFactor: 1,
            child: Container(
              decoration: BoxDecoration(
                color: t.card, borderRadius: BorderRadius.circular(12),
                boxShadow: t.dark ? null : const [BoxShadow(color: Color(0x1A14201A), blurRadius: 6, offset: Offset(0, 2))],
              ),
            ),
          ),
        ),

        Row(children: [
          for(int i = 0; i < n; i++)
            Expanded(child: Semantics(
              button: true, selected: i == selected, label: labels[i],
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: Center(child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 220),
                  style: (i == selected ? robotoBold : robotoMedium).copyWith(fontSize: 13.5, color: i == selected ? t.brand : t.textMuted),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(labels[i], maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                )),
              ),
            )),
        ]),

      ]),
    );
  }
}

/// The white card the transaction rows sit in.
class WalletListCard extends StatelessWidget {
  final List<Widget> children;
  const WalletListCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

/// One line of a money list: round icon, amount and what it was for on the left, date (and status) on the right.
class WalletTxnRow extends StatelessWidget {
  final bool moneyOut;
  final double? amount;
  final String subtitle;
  final String date;
  final String? status;
  final bool showDivider;
  const WalletTxnRow({super.key, required this.moneyOut, required this.amount, required this.subtitle, required this.date, this.status, this.showDivider = true});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final _Tone icon = _Tone.of(moneyOut ? WalletTone.blue : WalletTone.amber, t.dark);

    Color statusColor(String s) => s == 'Approved' ? t.statusOpenDot : s == 'Denied' ? t.danger : const Color(0xFFD97706);

    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [

          Container(
            height: 42, width: 42,
            decoration: BoxDecoration(color: icon.bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: icon.border)),
            child: Icon(moneyOut ? Icons.north_east_rounded : Icons.south_west_rounded, size: 20, color: icon.fg),
          ),
          const SizedBox(width: 12),

          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(PriceConverterHelper.convertPrice(amount), textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 16, color: t.text)),
            const SizedBox(height: 2),
            Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, height: 1.25, color: t.textMuted)),
          ])),
          const SizedBox(width: 10),

          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(date, textAlign: TextAlign.end, style: robotoMedium.copyWith(fontSize: 12, color: t.textMuted)),
            if(status != null) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(color: statusColor(status!).withValues(alpha: t.dark ? 0.2 : 0.1), borderRadius: BorderRadius.circular(999)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(height: 6, width: 6, decoration: BoxDecoration(color: statusColor(status!), shape: BoxShape.circle)),
                  const SizedBox(width: 5),
                  Text(status!.tr, style: robotoBold.copyWith(fontSize: 11.5, color: statusColor(status!))),
                ]),
              ),
            ],
          ]),

        ]),
      ),
      if(showDivider) Divider(height: 1, thickness: 1, indent: 14, endIndent: 14, color: t.divider),
    ]);
  }
}

/// "Nothing here yet": a calm empty state.
class WalletEmpty extends StatelessWidget {
  final String text;
  const WalletEmpty({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      child: Column(children: [
        Container(
          height: 56, width: 56,
          decoration: BoxDecoration(color: t.neutralTileBg, shape: BoxShape.circle, border: Border.all(color: t.neutralTileBorder)),
          child: Icon(Icons.receipt_long_rounded, size: 26, color: t.neutralIcon),
        ),
        const SizedBox(height: 12),
        Text(text, textAlign: TextAlign.center, style: robotoMedium.copyWith(fontSize: 14, color: t.textMuted)),
      ]),
    );
  }
}
