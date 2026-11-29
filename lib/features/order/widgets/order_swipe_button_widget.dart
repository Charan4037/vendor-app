import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sixam_mart_store/features/order/widgets/order_card_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// "Swipe to ..." button of the order details screen, in the colours of the order's status (the same tint, border and
/// text the buttons on the order cards use; the round handle carries the status gradient).
///
///  - the handle follows the finger and leaves a soft trail of the status colour behind it;
///  - let go early and it springs back; swipe past the middle (or flick it) and it glides home;
///  - once home, [onSwipe] runs. The handle shows a spinner meanwhile. If [onSwipe] answers false (the seller backed out
///    of a question, or the server refused) the handle springs back; if it answers true the status changed and the
///    screen replaces this button, so it simply stays put until then.
///  - a plain tap gives the handle a little nudge that shows what to do; screen readers can activate it directly.
class OrderSwipeButton extends StatefulWidget {
  final String label;
  final OrderStatusStyle style;
  final Future<bool> Function() onSwipe;
  final bool enabled;
  /// While nothing is happening the handle keeps nudging towards the right and the arrows light up one after another,
  /// so it is obvious the button wants a swipe. (Turn off only for tests that measure the handle's resting place.)
  final bool hint;
  const OrderSwipeButton({super.key, required this.label, required this.style, required this.onSwipe, this.enabled = true, this.hint = true});

  @override
  State<OrderSwipeButton> createState() => _OrderSwipeButtonState();
}

class _OrderSwipeButtonState extends State<OrderSwipeButton> with TickerProviderStateMixin {
  static const double _height = 58;
  static const double _inset = 5;
  static const double _handle = _height - _inset * 2;

  /// 0 = handle at the start, 1 = at the far end
  late final AnimationController _position = AnimationController(vsync: this, value: 0);
  /// The invitation to swipe, one loop every 2.2 s: a sweep of light over the label, a wave through the arrows at the end,
  /// and the handle nudging towards the right and back.
  late final AnimationController _shine = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..repeat();

  /// How far the handle leans into the nudge at time [t] of the loop (0..1 of the track): out and a little past, then back
  /// with a soft settle, then a pause.
  static double _teaser(double t) {
    const double reach = 0.18;
    if(t < 0.30) {
      return reach * Curves.easeOutCubic.transform(t / 0.30);
    }
    if(t < 0.58) {
      return reach * (1 - Curves.easeInOutCubic.transform((t - 0.30) / 0.28));
    }
    return 0;
  }

  double _trackWidth = 0;
  bool _dragging = false;
  bool _busy = false;
  Timer? _fallback;

  double get _travel => (_trackWidth - _handle - _inset * 2).clamp(1.0, double.infinity);

  @override
  void dispose() {
    _fallback?.cancel();
    _position.dispose();
    _shine.dispose();
    super.dispose();
  }

  bool get _active => widget.enabled && !_busy;

  void _onDragStart(DragStartDetails details) {
    if(!_active) {
      return;
    }
    _position.stop();
    setState(() => _dragging = true);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if(!_dragging) {
      return;
    }
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double delta = (rtl ? -details.delta.dx : details.delta.dx) / _travel;
    final double before = _position.value;
    _position.value = (before + delta).clamp(0.0, 1.0);
    /// a tiny tick the moment the handle passes the point of no return
    if(before < 0.7 && _position.value >= 0.7) {
      HapticFeedback.selectionClick();
    }
  }

  void _onDragEnd(DragEndDetails details) {
    if(!_dragging) {
      return;
    }
    setState(() => _dragging = false);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double velocity = (rtl ? -details.velocity.pixelsPerSecond.dx : details.velocity.pixelsPerSecond.dx);
    if(_position.value >= 0.7 || velocity > 900) {
      _complete();
    } else {
      _springBack();
    }
  }

  void _springBack() {
    _position.animateTo(0, duration: const Duration(milliseconds: 380), curve: Curves.easeOutBack);
  }

  Future<void> _complete() async {
    if(_busy) {
      return;
    }
    setState(() => _busy = true);
    HapticFeedback.mediumImpact();
    await _position.animateTo(1, duration: const Duration(milliseconds: 180), curve: Curves.easeOutCubic);
    bool done = false;
    try {
      done = await widget.onSwipe();
    } catch (e) {
      debugPrint('swipe action failed: $e');
    }
    if(!mounted) {
      return;
    }
    if(done) {
      /// The screen swaps this button for the next step as soon as the new status arrives. If that is slow, do not leave
      /// the handle stuck at the end for ever.
      _fallback = Timer(const Duration(seconds: 8), () {
        if(mounted) {
          setState(() => _busy = false);
          _springBack();
        }
      });
    } else {
      setState(() => _busy = false);
      _springBack();
    }
  }

  /// A tap shows what to do: the handle slides a little way and comes back.
  Future<void> _nudge() async {
    if(!_active || _dragging || _position.isAnimating) {
      return;
    }
    await _position.animateTo(0.16, duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
    if(mounted && !_dragging && !_busy) {
      await _position.animateTo(0, duration: const Duration(milliseconds: 420), curve: Curves.elasticOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final OrderStatusStyle style = widget.style;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final Color labelColor = style.buttonText;
    final BorderRadius radius = BorderRadius.circular(18);

    return Semantics(
      button: true, enabled: widget.enabled, label: widget.label,
      onTap: widget.enabled ? () { if(_active) { _complete(); } } : null,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _nudge,
          onHorizontalDragStart: _onDragStart,
          onHorizontalDragUpdate: _onDragUpdate,
          onHorizontalDragEnd: _onDragEnd,
          child: Opacity(
            opacity: widget.enabled ? 1 : 0.55,
            child: LayoutBuilder(builder: (context, box) {
              _trackWidth = box.maxWidth;

              return AnimatedBuilder(
                animation: Listenable.merge([_position, _shine]),
                builder: (context, _) {
                  /// While nothing is happening the handle leans into a nudge towards the right (and the trail follows it)
                  final double t = _shine.value;
                  final bool idle = widget.hint && _active && !_dragging && _position.value == 0 && !_position.isAnimating;
                  final double p = math.max(_position.value, idle ? _teaser(t) : 0.0);
                  final double handleStart = _inset + _travel * p;
                  final double glow = idle ? 0.5 + 0.5 * math.sin(t * 2 * math.pi) : 0;

                  return Container(
                    height: _height,
                    decoration: BoxDecoration(
                      color: style.buttonBackground, borderRadius: radius,
                      border: Border.all(color: style.buttonBorder, width: 1.5),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(children: [

                      /// the trail the handle leaves behind
                      PositionedDirectional(
                        start: 0, top: 0, bottom: 0, width: handleStart + _handle + _inset,
                        child: DecoratedBox(decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: rtl ? Alignment.centerRight : Alignment.centerLeft, end: rtl ? Alignment.centerLeft : Alignment.centerRight,
                            colors: [style.from.withValues(alpha: 0.10), style.from.withValues(alpha: 0.34)],
                          ),
                        )),
                      ),

                      /// the label: fades out as the handle covers it, with a slow sweep of light while it waits
                      Positioned.fill(
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(start: _inset * 2 + _handle + 4, end: 42),
                          child: Opacity(
                            opacity: (1 - _position.value * 1.6).clamp(0.0, 1.0),
                            child: Center(child: _ShineText(
                              text: _busy ? '' : widget.label, color: labelColor, phase: _shine.value, rtl: rtl,
                            )),
                          ),
                        ),
                      ),

                      /// three arrows at the far end light up one after another, running towards the right
                      PositionedDirectional(
                        end: 12, top: 0, bottom: 0,
                        child: Opacity(
                          opacity: (1 - _position.value * 2).clamp(0.0, 1.0),
                          child: Center(child: Row(mainAxisSize: MainAxisSize.min, children: [
                            for(int i = 0; i < 3; i++)
                              Opacity(
                                opacity: idle ? 0.22 + 0.78 * (1 - ((t / 0.7) * 3.6 - 0.6 - i).abs()).clamp(0.0, 1.0).toDouble() : 0.3,
                                child: Transform.scale(scaleX: rtl ? -1 : 1, child: Icon(Icons.chevron_right_rounded, size: 21, color: labelColor)),
                              ),
                          ])),
                        ),
                      ),

                      /// the handle
                      PositionedDirectional(
                        start: handleStart, top: _inset, bottom: _inset, width: _handle,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: style.gradient, borderRadius: BorderRadius.circular(14),
                            boxShadow: [BoxShadow(color: style.to.withValues(alpha: _dragging ? 0.45 : 0.28 + 0.2 * glow), blurRadius: _dragging ? 14 : 8 + 7 * glow, spreadRadius: idle ? 1.5 * glow : 0, offset: const Offset(0, 3))],
                          ),
                          child: Center(child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 160),
                            child: _busy
                                ? const SizedBox(key: ValueKey('busy'), height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
                                : Transform.scale(
                                    key: const ValueKey('arrow'), scaleX: rtl ? -1 : 1,
                                    child: const Icon(Icons.keyboard_double_arrow_right_rounded, size: 26, color: Colors.white),
                                  ),
                          )),
                        ),
                      ),

                    ]),
                  );
                },
              );
            }),
          ),
        ),
      ),
    );
  }
}

/// Bold label with a soft band of light travelling across it.
class _ShineText extends StatelessWidget {
  final String text;
  final Color color;
  final double phase;
  final bool rtl;
  const _ShineText({required this.text, required this.color, required this.phase, required this.rtl});

  @override
  Widget build(BuildContext context) {
    final double slide = (rtl ? 1 - phase : phase) * 2.4 - 0.7;
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (Rect bounds) => LinearGradient(
        colors: [color, Color.lerp(color, Colors.white, 0.55)!, color],
        stops: const [0.0, 0.5, 1.0],
        begin: Alignment(-1.0 + slide - 0.6, 0), end: Alignment(-1.0 + slide + 0.6, 0),
        tileMode: TileMode.clamp,
      ).createShader(bounds),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(text, maxLines: 1, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 15, color: color)),
      ),
    );
  }
}
