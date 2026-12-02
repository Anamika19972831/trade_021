import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_021/app/core/constants/app_colors.dart';
import 'package:trade_021/app/data/models/quote.dart';

/// Rebuilds only when its own symbol ticks, and flashes green (up) or red
/// (down) behind the content for a moment.
class FlashBox extends StatefulWidget {
  const FlashBox({super.key, required this.quote, required this.builder});

  final Rx<Quote> quote;
  final Widget Function(BuildContext context, Quote quote) builder;

  @override
  State<FlashBox> createState() => _FlashBoxState();
}

class _FlashBoxState extends State<FlashBox> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
    value: 1, // 1 = flash finished
  );
  late Quote _q = widget.quote.value;
  late StreamSubscription<Quote> _sub;
  Color _color = AppColors.gain;

  @override
  void initState() {
    super.initState();
    _sub = widget.quote.listen(_onTick);
  }

  @override
  void didUpdateWidget(FlashBox old) {
    super.didUpdateWidget(old);
    if (old.quote != widget.quote) {
      _sub.cancel();
      _q = widget.quote.value;
      _sub = widget.quote.listen(_onTick);
    }
  }

  void _onTick(Quote next) {
    if (next.ltp != _q.ltp) {
      _color = next.ltp > _q.ltp ? AppColors.gain : AppColors.loss;
      _c.forward(from: 0);
    }
    if (mounted) setState(() => _q = next);
  }

  @override
  void dispose() {
    _sub.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        child: widget.builder(context, _q),
        builder: (context, child) => DecoratedBox(
          decoration: BoxDecoration(
            color: _color.withAlpha(((1 - _c.value) * 70).round()),
            borderRadius: BorderRadius.circular(10),
          ),
          child: child,
        ),
      ),
    );
  }
}
