import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_021/app/core/constants/app_colors.dart';
import 'package:trade_021/app/core/theme/app_theme.dart';
import 'package:trade_021/app/core/utils/formatters.dart';
import 'package:trade_021/app/core/widgets/common.dart';
import 'package:trade_021/app/core/widgets/flash_box.dart';
import 'package:trade_021/app/data/models/order.dart';
import 'package:trade_021/app/data/models/stock.dart';
import 'package:trade_021/app/modules/trade/controllers/trade_controller.dart';

class TradeView extends GetView<TradeController> {
  const TradeView({super.key});

  @override
  Widget build(BuildContext context) {
    final stock = stockBySymbol(controller.symbol);
    return Scaffold(
      appBar: AppBar(title: Text(stock.symbol)),
      body: Obx(() {
        // Reading controller getters here subscribes this Obx to the live
        // price, side, quantity text, balance and holdings.
        final isBuy = controller.side.value == Side.buy;
        final value = controller.orderValue;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Panel(
              child: Row(
                children: [
                  Expanded(
                    child: Text(stock.name, style: const TextStyle(color: AppColors.muted)),
                  ),
                  FlashBox(
                    quote: controller.quote,
                    builder: (_, live) => Padding(
                      padding: const EdgeInsets.all(6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(formatPaise(live.ltp),
                              style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: tabularFigures)),
                          Text(
                            '${formatPaise(live.change, sign: true)}  ${formatPercent(percent(live.change, live.prevClose))}',
                            style: TextStyle(
                                color: AppColors.forDelta(live.change),
                                fontWeight: FontWeight.w600,
                                fontFeatures: tabularFigures),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SegmentedButton<Side>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: Side.buy, label: Text('Buy')),
                ButtonSegment(value: Side.sell, label: Text('Sell')),
              ],
              selected: {controller.side.value},
              onSelectionChanged: (s) => controller.setSide(s.first),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller.qtyField,
              keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
              decoration: InputDecoration(
                labelText: 'Quantity',
                errorText: controller.visibleError,
                errorMaxLines: 3,
              ),
            ),
            const SizedBox(height: 16),
            Panel(
              child: Column(
                children: [
                  _InfoRow('Order value', value == null ? '—' : formatPaise(value)),
                  _InfoRow('Available balance', formatPaise(controller.portfolio.balance.value)),
                  _InfoRow('You hold', '${controller.portfolio.heldQty(controller.symbol)} shares'),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: isBuy ? AppColors.gain : AppColors.loss,
                foregroundColor: AppColors.bg,
              ),
              onPressed: controller.canSubmit ? controller.submit : null,
              child: Text('${isBuy ? 'Buy' : 'Sell'} ${stock.symbol}'),
            ),
            const SizedBox(height: 8),
            const Text(
              'Market order. Executes at the live price at the moment you tap.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
        );
      }),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: AppColors.muted)),
            Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontFeatures: tabularFigures)),
          ],
        ),
      );
}
