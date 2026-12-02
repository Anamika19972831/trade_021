import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_021/app/core/constants/app_colors.dart';
import 'package:trade_021/app/core/theme/app_theme.dart';
import 'package:trade_021/app/core/utils/formatters.dart';
import 'package:trade_021/app/core/widgets/common.dart';
import 'package:trade_021/app/data/models/order.dart';

/// Receives the executed [Order] through `Get.arguments`.
class OrderConfirmationView extends StatelessWidget {
  const OrderConfirmationView({super.key});

  @override
  Widget build(BuildContext context) {
    final order = Get.arguments as Order;
    final isBuy = order.side == Side.buy;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AppColors.gain.withAlpha(40),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded, size: 52, color: AppColors.gain),
              ),
              const SizedBox(height: 20),
              Text(isBuy ? 'Order bought' : 'Order sold',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text('${order.qty} × ${order.symbol} executed',
                  style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 28),
              Panel(
                child: Column(
                  children: [
                    _row('Price', formatPaise(order.price)),
                    _row('Quantity', '${order.qty}'),
                    _row(isBuy ? 'Total paid' : 'Total received', formatPaise(order.value)),
                  ],
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () => Get.until((r) => r.isFirst),
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String l, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(l, style: const TextStyle(color: AppColors.muted)),
            Text(v,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontFeatures: tabularFigures)),
          ],
        ),
      );
}
