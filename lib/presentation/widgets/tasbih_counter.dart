import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

import '../../core/extensions/string_extensions.dart';

class TasbihCounter extends StatefulWidget {
  const TasbihCounter({
    super.key,
    required this.current,
    required this.total,
    required this.onTap,
    this.onReset,
    this.size = 86,
  });

  final int current;
  final int total;
  final VoidCallback onTap;
  final VoidCallback? onReset;
  final double size;

  @override
  State<TasbihCounter> createState() => _TasbihCounterState();
}

class _TasbihCounterState extends State<TasbihCounter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
      lowerBound: 0.85,
      upperBound: 1,
      value: 1,
    );
    _scale = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final percent = widget.total == 0
        ? 0.0
        : (widget.current / widget.total).clamp(0.0, 1.0);
    final complete = widget.current >= widget.total && widget.total > 0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ScaleTransition(
          scale: _scale,
          child: CircularPercentIndicator(
            radius: widget.size / 2,
            lineWidth: 5,
            percent: percent,
            animation: true,
            animateFromLastPercent: true,
            progressColor: Theme.of(context).colorScheme.secondary,
            backgroundColor: Theme.of(context).dividerColor,
            circularStrokeCap: CircularStrokeCap.round,
            center: Material(
              color: complete
                  ? Theme.of(context).colorScheme.secondary
                  : Theme.of(context).colorScheme.primary,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () async {
                  await _controller.reverse();
                  await _controller.forward();
                  widget.onTap();
                },
                onLongPress: widget.onReset,
                child: SizedBox.square(
                  dimension: widget.size - 14,
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      transitionBuilder: (child, animation) {
                        return SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.35),
                            end: Offset.zero,
                          ).animate(animation),
                          child: FadeTransition(
                            opacity: animation,
                            child: child,
                          ),
                        );
                      },
                      child: Text(
                        '${widget.current.toArabicString()} / ${widget.total.toArabicString()}',
                        key: ValueKey(widget.current),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        AnimatedOpacity(
          opacity: widget.current == 0 ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: Text(
            'اضغط للعد',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
