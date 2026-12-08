import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/order/widgets/live_countdown_widget.dart';
import 'package:sixam_mart_store/features/order/widgets/order_card_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// Page colour of the order details screen: a very light green-grey in light mode, so the white cards stand out.
Color orderDetailsPageColor(BuildContext context) {
  final ThemeData theme = Theme.of(context);
  return theme.brightness == Brightness.dark ? theme.scaffoldBackgroundColor : const Color(0xFFF3F6F4);
}

/// A white rounded card of the order details screen: a small tinted icon, a bold title (and an optional widget on the right),
/// then the content. Same card look as the order cards on Home.
class OrderSectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry padding;
  /// The order's status colours: the small icon tile follows them, so the whole page shares the header's hue.
  final OrderStatusStyle? tone;
  /// A small line under the title (e.g. "3 items").
  final String? subtitle;
  const OrderSectionCard({super.key, required this.icon, required this.title, required this.child, this.trailing, this.tone, this.subtitle, this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 16)});

  @override
  Widget build(BuildContext context) {
    final OrderCardColors c = OrderCardColors.of(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: c.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: c.border),
        boxShadow: c.dark ? null : const [BoxShadow(color: Color(0x0D101814), blurRadius: 14, offset: Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 0),
          child: Row(children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 34, width: 34,
              decoration: BoxDecoration(
                color: tone?.buttonBackground ?? c.green.withValues(alpha: c.dark ? 0.2 : 0.1), borderRadius: BorderRadius.circular(11),
                border: tone != null ? Border.all(color: tone!.buttonBorder) : null,
              ),
              child: Icon(icon, size: 19, color: tone?.buttonText ?? c.green),
            ),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 16, color: c.text)),
              if(subtitle != null) Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, color: c.muted)),
            ])),
            ?trailing,
          ]),
        ),

        Padding(padding: padding, child: child),

      ]),
    );
  }
}

/// "Label ............ value": one line of an info card, with a small tinted icon chip on the left.
class OrderInfoLine extends StatelessWidget {
  final String label;
  final String? value;
  final Widget? valueWidget;
  final Color? valueColor;
  final IconData? icon;
  final OrderStatusStyle? tone;
  /// True for a warning (e.g. an overdue delivery): the icon chip and the label turn red too, so the whole row reads as a warning.
  final bool alert;
  const OrderInfoLine({super.key, required this.label, this.value, this.valueWidget, this.valueColor, this.icon, this.tone, this.alert = false});

  @override
  Widget build(BuildContext context) {
    final OrderCardColors c = OrderCardColors.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        if(icon != null) ...[
          Container(
            height: 30, width: 30,
            decoration: BoxDecoration(color: alert ? c.red.withValues(alpha: c.dark ? 0.2 : 0.12) : tone?.buttonBackground ?? c.text.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(9)),
            child: Icon(icon, size: 16, color: alert ? c.red : tone?.buttonText ?? c.muted),
          ),
          const SizedBox(width: 10),
        ],
        Flexible(flex: 0, child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 13.5, color: alert ? c.red : c.muted))),
        const SizedBox(width: 12),
        Expanded(child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: valueWidget ?? Text(
            value ?? '', textAlign: TextAlign.end,
            style: robotoBold.copyWith(fontSize: 13.5, height: 1.25, color: valueColor ?? c.text),
          ),
        )),
      ]),
    );
  }
}

/// A small rounded box with a coloured word in it - the same look as the "Home delivery" box (soft tint, thin edge, bold word).
/// Green for a yes, red for a no.
class OrderValuePill extends StatelessWidget {
  final String text;
  final Color color;
  const OrderValuePill({super.key, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    final bool dark = OrderCardColors.of(context).dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: dark ? 0.18 : 0.1), borderRadius: BorderRadius.circular(999), border: Border.all(color: color.withValues(alpha: 0.5))),
      child: Text(text, maxLines: 1, softWrap: false, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 12.5, color: color)),
    );
  }
}

/// A thin line between rows.
class OrderHairline extends StatelessWidget {
  const OrderHairline({super.key});

  @override
  Widget build(BuildContext context) => Divider(height: 1, thickness: 1, color: OrderCardColors.of(context).headerLine);
}

/// A soft note box (customer note, unavailable-item note, delivery instruction).
class OrderNoteBox extends StatelessWidget {
  final String title;
  final String text;
  final IconData icon;
  final Color? accent;
  const OrderNoteBox({super.key, required this.title, required this.text, required this.icon, this.accent});

  @override
  Widget build(BuildContext context) {
    final OrderCardColors c = OrderCardColors.of(context);
    final Color color = accent ?? c.muted;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accent != null ? accent!.withValues(alpha: c.dark ? 0.14 : 0.08) : c.text.withValues(alpha: c.dark ? 0.08 : 0.04),
        borderRadius: BorderRadius.circular(14),
        border: accent != null ? Border.all(color: accent!.withValues(alpha: 0.3)) : null,
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.only(top: 1), child: Icon(icon, size: 17, color: color)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: robotoBold.copyWith(fontSize: 12.5, color: color)),
          const SizedBox(height: 3),
          Text(text, style: robotoRegular.copyWith(fontSize: 13.5, height: 1.35, color: c.text)),
        ])),
      ]),
    );
  }
}

/// One money line of the bill: label on the left, amount on the right.
class OrderBillLine extends StatelessWidget {
  final String label;
  final String amount;
  final bool strong;
  final Color? amountColor;
  final Widget? amountPrefix;
  const OrderBillLine({super.key, required this.label, required this.amount, this.strong = false, this.amountColor, this.amountPrefix});

  @override
  Widget build(BuildContext context) {
    final OrderCardColors c = OrderCardColors.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Expanded(child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: (strong ? robotoBold : robotoRegular).copyWith(fontSize: 14, color: strong ? c.text : c.muted))),
        const SizedBox(width: 10),
        ?amountPrefix,
        Text(amount, textDirection: TextDirection.ltr, style: (strong ? robotoBold : robotoMedium).copyWith(fontSize: 14, color: amountColor ?? c.text)),
      ]),
    );
  }
}

/// A round-cornered square button with an icon (chat, call, directions, edit ...).
class OrderIconAction extends StatelessWidget {
  final Widget icon;
  final VoidCallback onTap;
  final String? tooltip;
  const OrderIconAction({super.key, required this.icon, required this.onTap, this.tooltip});

  @override
  Widget build(BuildContext context) {
    final OrderCardColors c = OrderCardColors.of(context);

    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: c.green.withValues(alpha: c.dark ? 0.2 : 0.09), borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap, borderRadius: BorderRadius.circular(12),
          child: SizedBox(height: 40, width: 40, child: Center(child: icon)),
        ),
      ),
    );
  }
}

/// Status as a white pill with a coloured dot, the same as on the order cards.
class OrderStatusPill extends StatelessWidget {
  final String? status;
  final OrderStatusStyle style;
  const OrderStatusPill({super.key, required this.status, required this.style});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 170),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          AnimatedContainer(duration: const Duration(milliseconds: 300), height: 7, width: 7, decoration: BoxDecoration(color: style.badgeText, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Flexible(child: Text(
            status == 'picked_up' ? '${'item'.tr} ${'on_the_way'.tr}' : (status ?? '').tr,
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: 12.5, color: style.badgeText),
          )),
        ]),
      ),
    );
  }
}

/// The coloured top of the order details screen: order number, the live status, when it was placed, and when it is due.
class OrderStatusHeader extends StatelessWidget {
  final String orderNumber;
  final String? status;
  final String placedLine;
  final String? timeLine;
  final bool late;
  /// While the order is cooking: the moment the food is due. The header then shows a live "Ready in 12:34" instead of [timeLine].
  final DateTime? readyAt;
  final VoidCallback? onEditHistory;
  /// How many steps the order goes through, and which one it is at (-1 hides the bar, e.g. for a cancelled order).
  final int steps;
  final int step;
  const OrderStatusHeader({super.key, required this.orderNumber, required this.status, required this.placedLine, this.timeLine, this.late = false, this.readyAt, this.onEditHistory, this.steps = 0, this.step = -1});

  @override
  Widget build(BuildContext context) {
    final OrderCardColors c = OrderCardColors.of(context);
    final OrderStatusStyle style = OrderStatusStyle.of(status, dark: c.dark);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400), curve: Curves.easeOut,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        gradient: style.gradient, borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: style.to.withValues(alpha: c.dark ? 0.0 : 0.28), blurRadius: 18, offset: const Offset(0, 8))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        /// number and status side by side; on a very narrow screen the status drops to its own line instead of squeezing the number
        SizedBox(width: double.infinity, child: Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 10, runSpacing: 8, children: [
          Text(orderNumber, style: robotoBold.copyWith(fontSize: 20, color: Colors.white)),
          OrderStatusPill(status: status, style: style),
        ])),
        const SizedBox(height: 6),

        Text(placedLine, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 13, height: 1.3, color: style.subtle)),

        /// where the order is on its way: one segment per step, filled up to the current one
        if(steps > 1 && step >= 0) ...[
          const SizedBox(height: 14),
          Row(children: [
            for(int i = 0; i < steps; i++) ...[
              if(i > 0) const SizedBox(width: 5),
              Expanded(child: AnimatedContainer(
                duration: const Duration(milliseconds: 450), curve: Curves.easeOut,
                height: 5,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: i <= step ? 0.95 : 0.3), borderRadius: BorderRadius.circular(3)),
              )),
            ],
          ]),
        ],

        if(readyAt != null) ...[
          const SizedBox(height: 12),
          ReadyCountdownLine(key: const ValueKey('ready_countdown'), deadline: readyAt!, boxed: true),
        ] else if(timeLine != null && late) ...[
          /// overdue: the whole row in red (icon and words), so it cannot be missed
          const SizedBox(height: 12),
          OverdueBanner(key: const ValueKey('overdue_banner'), text: timeLine!),
        ] else if(timeLine != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              const Icon(Icons.schedule_rounded, size: 18, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(child: Text(timeLine!, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 13.5, height: 1.25, color: Colors.white))),
            ]),
          ),
        ],

        if(onEditHistory != null) ...[
          const SizedBox(height: 10),
          InkWell(
            onTap: onEditHistory, borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.history_rounded, size: 16, color: Colors.white),
                const SizedBox(width: 6),
                Text('edit_history_log'.tr, style: robotoMedium.copyWith(fontSize: 13, color: Colors.white, decoration: TextDecoration.underline, decorationColor: Colors.white)),
              ]),
            ),
          ),
        ],

      ]),
    );
  }
}

/// "Cancel this order": its own quiet card at the end of the page, well away from the swipe button.
class OrderCancelCard extends StatelessWidget {
  final VoidCallback onCancel;
  const OrderCancelCard({super.key, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final OrderCardColors c = OrderCardColors.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.dark ? c.red.withValues(alpha: 0.08) : const Color(0xFFFEF6F5), borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.cancelBorder),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            height: 34, width: 34,
            decoration: BoxDecoration(color: c.red.withValues(alpha: c.dark ? 0.2 : 0.1), borderRadius: BorderRadius.circular(11)),
            child: Icon(Icons.report_gmailerrorred_rounded, size: 20, color: c.red),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('cancel_order'.tr, style: robotoBold.copyWith(fontSize: 15.5, color: c.text)),
            const SizedBox(height: 3),
            Text('cancel_order_hint'.tr, style: robotoRegular.copyWith(fontSize: 13, height: 1.35, color: c.muted)),
          ])),
        ]),
        const SizedBox(height: 14),
        Material(
          color: c.dark ? c.card : Colors.white, borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onCancel, borderRadius: BorderRadius.circular(14),
            child: Container(
              height: 46, alignment: Alignment.center,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: c.cancelBorder, width: 1.5)),
              child: Text('cancel_order'.tr, style: robotoBold.copyWith(fontSize: 15, color: c.red)),
            ),
          ),
        ),
      ]),
    );
  }
}

/// What the customer wrote when ordering (note, unavailable-item choice, delivery instructions), in an amber card that
/// stands out from everything else on the page so the seller reads it before accepting the order.
class OrderInstructionsCard extends StatelessWidget {
  final List<({String title, String text, IconData icon})> notes;
  const OrderInstructionsCard({super.key, required this.notes});

  @override
  Widget build(BuildContext context) {
    final OrderCardColors c = OrderCardColors.of(context);
    final Color bg = c.dark ? const Color(0xFF3A2B10) : const Color(0xFFFFF6E0);
    final Color border = c.dark ? const Color(0xFFF5C451).withValues(alpha: 0.55) : const Color(0xFFF2C25B);
    final Color accent = c.dark ? const Color(0xFFF5C451) : const Color(0xFFB45309);
    final Color noteBg = c.dark ? Colors.black.withValues(alpha: 0.28) : Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: bg, borderRadius: BorderRadius.circular(18), border: Border.all(color: border, width: 1.5),
        boxShadow: c.dark ? null : const [BoxShadow(color: Color(0x26F59E0B), blurRadius: 16, offset: Offset(0, 5))],
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

        Row(children: [
          Container(
            height: 36, width: 36,
            decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.priority_high_rounded, size: 22, color: c.dark ? const Color(0xFF3A2B10) : Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('special_instructions'.tr, style: robotoBold.copyWith(fontSize: 16.5, color: c.text)),
            Text('read_before_accepting'.tr, style: robotoMedium.copyWith(fontSize: 12.5, color: accent)),
          ])),
        ]),
        const SizedBox(height: 12),

        for(int i = 0; i < notes.length; i++) ...[
          if(i > 0) const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: noteBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border.withValues(alpha: 0.6))),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(padding: const EdgeInsets.only(top: 1), child: Icon(notes[i].icon, size: 18, color: accent)),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(notes[i].title, style: robotoBold.copyWith(fontSize: 12.5, color: accent)),
                const SizedBox(height: 3),
                Text(notes[i].text, style: robotoMedium.copyWith(fontSize: 15, height: 1.35, color: c.text)),
              ])),
            ]),
          ),
        ],

      ]),
    );
  }
}

/// A labelled action button (Call, Chat, Directions): an icon and a word, so nobody has to guess what a symbol means.
/// [filled] is the main one (solid green); the others are soft tinted.
class OrderActionPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;
  const OrderActionPill({super.key, required this.icon, required this.label, required this.onTap, this.filled = false});

  @override
  Widget build(BuildContext context) {
    final OrderCardColors c = OrderCardColors.of(context);
    final Color fg = filled ? Colors.white : c.green;

    return Material(
      color: filled ? c.green : c.green.withValues(alpha: c.dark ? 0.16 : 0.08),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap, borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 46, padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: filled ? null : Border.all(color: c.green.withValues(alpha: 0.3))),
          child: Center(child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 19, color: fg),
              const SizedBox(width: 7),
              Text(label, maxLines: 1, style: robotoBold.copyWith(fontSize: 14, color: fg)),
            ]),
          )),
        ),
      ),
    );
  }
}
