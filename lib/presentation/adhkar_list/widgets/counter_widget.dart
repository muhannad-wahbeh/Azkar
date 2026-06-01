import 'package:flutter/material.dart';

import '../../widgets/tasbih_counter.dart';

class CounterWidget extends StatelessWidget {
  const CounterWidget({
    super.key,
    required this.current,
    required this.total,
    required this.onTap,
    required this.onReset,
  });

  final int current;
  final int total;
  final VoidCallback onTap;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return TasbihCounter(
      current: current,
      total: total,
      onTap: onTap,
      onReset: onReset,
      size: 78,
    );
  }
}
