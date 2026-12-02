import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_021/app/core/constants/app_colors.dart';
import 'package:trade_021/app/core/constants/app_strings.dart';
import 'package:trade_021/app/core/theme/app_theme.dart';
import 'package:trade_021/app/core/utils/formatters.dart';
import 'package:trade_021/app/core/widgets/common.dart';
import 'package:trade_021/app/data/models/order.dart';
import 'package:trade_021/app/modules/orders/controllers/orders_controller.dart';

class OrdersView extends GetView<OrdersController> {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.orders)),
      body: Obx(() {
        final orders = controller.orders.toList();
        if (orders.isEmpty) {
          return const EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No orders yet',
            message: 'Orders you place will be listed here.',
          );
        }
        return ListView.builder(
          itemCount: orders.length,
          itemBuilder: (context, i) {
            final o = orders[i];
            final buy = o.side == Side.buy;
            final color = buy ? AppColors.gain : AppColors.loss;
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: color.withAlpha(40),
                child: Text(buy ? 'B' : 'S',
                    style: TextStyle(color: color, fontWeight: FontWeight.w800)),
              ),
              title: Text(o.symbol, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${o.qty} × ${formatPaise(o.price)} · ${formatDateTime(o.time)}'),
              trailing: Text(formatPaise(o.value),
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontFeatures: tabularFigures)),
            );
          },
        );
      }),
    );
  }
}
