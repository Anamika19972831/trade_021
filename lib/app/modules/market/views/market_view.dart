import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_021/app/core/constants/app_colors.dart';
import 'package:trade_021/app/core/constants/app_config.dart';
import 'package:trade_021/app/core/constants/app_strings.dart';
import 'package:trade_021/app/core/widgets/quote_row.dart';
import 'package:trade_021/app/data/models/stock.dart';
import 'package:trade_021/app/modules/market/controllers/market_controller.dart';

class MarketView extends GetView<MarketController> {
  const MarketView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.market),
        actions: [
          IconButton(
            tooltip: 'Tick rate (debug)',
            icon: const Icon(Icons.speed_rounded),
            onPressed: _openRateSheet,
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: stocks.length,
        itemExtent: 68,
        itemBuilder: (context, i) {
          final symbol = stocks[i].symbol;
          return QuoteRow(
            key: ValueKey(symbol),
            symbol: symbol,
            onTap: () => controller.openTicket(symbol),
          );
        },
      ),
    );
  }

  void _openRateSheet() {
    Get.bottomSheet(
      Obx(
        () => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Mock feed speed',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(
                '${controller.ticksPerSecond.value.toStringAsFixed(0)} cycles/sec · up to '
                '${(controller.ticksPerSecond.value * stocks.length).toStringAsFixed(0)} ticks/sec overall',
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: [
                  for (final r in tickRateOptions)
                    ChoiceChip(
                      label: Text('${r.toStringAsFixed(0)}/s'),
                      selected: controller.ticksPerSecond.value == r,
                      onSelected: (_) => controller.setRate(r),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      backgroundColor: AppColors.surface,
    );
  }
}
