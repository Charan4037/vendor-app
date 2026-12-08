import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/order/helper/order_countdown.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// The red the "overdue / late" rows use: a strong red for the icon and words, on a soft red pill, so it reads clearly on the orange
/// and blue order headers (white-on-orange would not stand out).
const Color overdueRed = Color(0xFFC81E1E);
const Color overdueRedSoft = Color(0xFFFFECE9);

/// One row for anything that is late: a warning icon and bold red words in a soft red pill with a red edge. Used wherever an order is
/// overdue (order card, order details header, cooking clock) so a late order cannot be missed.
class OverdueBanner extends StatelessWidget {
  final String text;
  final double fontSize;
  final double iconSize;
  final int maxLines;
  /// True: the pill stretches over the whole width (details header). False: it is only as wide as its words (order card).
  final bool fill;
  const OverdueBanner({super.key, required this.text, this.fontSize = 15, this.iconSize = 22, this.maxLines = 2, this.fill = true});

  @override
  Widget build(BuildContext context) {
    final Widget pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: overdueRedSoft, borderRadius: BorderRadius.circular(12), border: Border.all(color: overdueRed, width: 1.6),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Row(mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min, children: [
        Icon(Icons.warning_amber_rounded, size: iconSize, color: overdueRed),
        SizedBox(width: iconSize / 2.2),
        Flexible(child: Text(
          text, maxLines: maxLines, overflow: TextOverflow.ellipsis,
          style: robotoBold.copyWith(fontSize: fontSize, height: 1.25, color: overdueRed, fontFeatures: const [FontFeature.tabularFigures()]),
        )),
      ]),
    );
    return fill ? SizedBox(width: double.infinity, child: pill) : Align(alignment: AlignmentDirectional.centerStart, child: pill);
  }
}

/// The cooking clock on the white-on-colour order header (card and details page): a clock and "Ready in 12:34" counting down every
/// second; once the time is over it becomes the red [OverdueBanner] "Food is late by 02:10", counting up. Used where the order is Cooking.
/// [boxed] puts the running clock in a soft white box (details page); the late banner always has its own red box.
class ReadyCountdownLine extends StatelessWidget {
  final DateTime deadline;
  final double fontSize;
  final double iconSize;
  final int maxLines;
  final bool boxed;
  final DateTime Function()? now;
  const ReadyCountdownLine({super.key, required this.deadline, this.fontSize = 17, this.iconSize = 22, this.maxLines = 2, this.boxed = false, this.now});

  @override
  Widget build(BuildContext context) {
    return LiveCountdown(deadline: deadline, now: now, builder: (context, left) {
      final bool late = left.inSeconds <= 0;
      if(late) {
        return OverdueBanner(text: 'ready_late_by'.trParams({'time': OrderCountdown.lateBy(left)}), fontSize: fontSize, iconSize: iconSize, maxLines: maxLines, fill: boxed);
      }
      final Widget row = Row(children: [
        Icon(Icons.schedule_rounded, size: iconSize, color: Colors.white),
        SizedBox(width: iconSize / 2.2),
        Flexible(child: Text(
          'ready_in_time'.trParams({'time': OrderCountdown.clock(left)}), maxLines: maxLines, overflow: TextOverflow.ellipsis,
          style: robotoBold.copyWith(fontSize: fontSize, height: 1.25, color: Colors.white, fontFeatures: const [FontFeature.tabularFigures()]),
        )),
      ]);
      return boxed
          ? Container(
              width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.55), width: 1.2),
              ),
              child: row,
            )
          : row;
    });
  }
}

/// Rebuilds [builder] every second with the time left until [deadline] (negative once it has passed). One timer per widget, stopped
/// when the widget goes away or when [deadline] is null. [now] is for tests (a fixed clock).
class LiveCountdown extends StatefulWidget {
  final DateTime? deadline;
  final Widget Function(BuildContext context, Duration left) builder;
  final DateTime Function()? now;
  const LiveCountdown({super.key, required this.deadline, required this.builder, this.now});

  @override
  State<LiveCountdown> createState() => _LiveCountdownState();
}

class _LiveCountdownState extends State<LiveCountdown> {
  Timer? _ticker;

  DateTime _now() => (widget.now ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _startTicker();
  }

  @override
  void didUpdateWidget(covariant LiveCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if(oldWidget.deadline != widget.deadline) {
      _startTicker();
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = null;
    if(widget.deadline != null) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if(mounted) {
          setState(() {});
        }
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DateTime? deadline = widget.deadline;
    return widget.builder(context, deadline == null ? Duration.zero : deadline.difference(_now()));
  }
}
