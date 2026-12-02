import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_021/app/core/constants/app_colors.dart';
import 'package:trade_021/app/core/constants/app_strings.dart';
import 'package:trade_021/app/core/services/market_service.dart';
import 'package:trade_021/app/core/theme/app_theme.dart';
import 'package:trade_021/app/core/utils/formatters.dart';
import 'package:trade_021/app/core/widgets/common.dart';
import 'package:trade_021/app/core/widgets/flash_box.dart';
import 'package:trade_021/app/modules/holdings/controllers/holdings_controller.dart';
import 'package:trade_021/app/modules/holdings/models/holding_row.dart';

class HoldingsView extends GetView<HoldingsController> {
  const HoldingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.holdings)),
      body: Obx(() {
        final s = controller.snapshot;
        final sort = controller.sort.value;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: _Summary(snapshot: s, balance: controller.balance),
            ),
            if (s.rows.isEmpty)
              const Expanded(
                child: EmptyState(
                  icon: Icons.pie_chart_outline_rounded,
                  title: 'No holdings yet',
                  message: 'Buy a stock from Market or a watchlist and it will show up here.',
                ),
              )
            else ...[
              _SortBar(sort: sort, onChanged: controller.setSort),
              Expanded(
                child: ListView.builder(
                  itemCount: s.rows.length,
                  itemBuilder: (context, i) => _HoldingTile(
                    key: ValueKey(s.rows[i].holding.symbol),
                    row: s.rows[i],
                    onTap: () => controller.openTicket(s.rows[i].holding.symbol),
                  ),
                ),
              ),
            ],
          ],
        );
      }),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.snapshot, required this.balance});
  final HoldingsSnapshot snapshot;
  final int balance;

  @override
  Widget build(BuildContext context) {
    final pnl = snapshot.pnl;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Total P&L', style: TextStyle(color: AppColors.muted)),
          const SizedBox(height: 4),
          Text(
            '${formatPaise(pnl, sign: true)}  ${formatPercent(percent(pnl, snapshot.invested))}',
            style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.forDelta(pnl),
                fontFeatures: tabularFigures),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _stat('Invested', formatPaise(snapshot.invested)),
              _stat('Current value', formatPaise(snapshot.value)),
              _stat('Balance', formatPaise(balance)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String v) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(v,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontFeatures: tabularFigures)),
            ),
          ],
        ),
      );
}

class _SortBar extends StatelessWidget {
  const _SortBar({required this.sort, required this.onChanged});
  final HoldingSort sort;
  final ValueChanged<HoldingSort> onChanged;

  @override
  Widget build(BuildContext context) {
    const labels = {
      HoldingSort.pnl: 'P&L',
      HoldingSort.symbol: 'Symbol',
      HoldingSort.value: 'Value',
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Text('Sort', style: TextStyle(color: AppColors.muted)),
          const SizedBox(width: 12),
          for (final s in HoldingSort.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(labels[s]!),
                selected: sort == s,
                onSelected: (_) => onChanged(s),
              ),
            ),
        ],
      ),
    );
  }
}

class _HoldingTile extends StatelessWidget {
  const _HoldingTile({super.key, required this.row, required this.onTap});
  final HoldingRow row;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final h = row.holding;
    final color = AppColors.forDelta(row.pnl);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(h.symbol,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text('${h.qty} shares · Avg ${formatPaise(h.avgPrice)}',
                      style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  Text('LTP ${formatPaise(row.ltp)}',
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                          fontFeatures: tabularFigures)),
                ],
              ),
            ),
            FlashBox(
              quote: Get.find<MarketService>().quote(h.symbol),
              builder: (_, __) => Padding(
                padding: const EdgeInsets.all(6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(formatPaise(row.value),
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            fontFeatures: tabularFigures)),
                    Text(
                      '${formatPaise(row.pnl, sign: true)}  ${formatPercent(row.pnlPct)}',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: color,
                          fontFeatures: tabularFigures),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
