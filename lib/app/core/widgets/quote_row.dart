import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_021/app/core/constants/app_colors.dart';
import 'package:trade_021/app/core/services/market_service.dart';
import 'package:trade_021/app/core/theme/app_theme.dart';
import 'package:trade_021/app/core/utils/formatters.dart';
import 'package:trade_021/app/core/widgets/flash_box.dart';
import 'package:trade_021/app/data/models/stock.dart';

/// Symbol on the left; LTP, change and change % on the right.
/// Bound to the feed by symbol (not list index), so reordering can never show
/// another stock's ticks.
class QuoteRow extends StatelessWidget {
  const QuoteRow({super.key, required this.symbol, this.onTap});
  final String symbol;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final stock = stockBySymbol(symbol);
    final market = Get.find<MarketService>();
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
                  Text(stock.symbol,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(stock.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                ],
              ),
            ),
            FlashBox(
              quote: market.quote(symbol),
              builder: (_, q) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(formatPaise(q.ltp),
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            fontFeatures: tabularFigures)),
                    const SizedBox(height: 2),
                    Text(
                      '${formatPaise(q.change, sign: true)}  ${formatPercent(percent(q.change, q.prevClose))}',
                      style: TextStyle(
                          fontSize: 12,
                          color: AppColors.forDelta(q.change),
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
    );
  }
}
