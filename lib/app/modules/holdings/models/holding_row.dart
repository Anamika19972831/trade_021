import 'package:trade_021/app/core/utils/formatters.dart';
import 'package:trade_021/app/data/models/holding.dart';

enum HoldingSort { pnl, symbol, value }

/// A holding priced at one instant.
class HoldingRow {
  const HoldingRow(this.holding, this.ltp);
  final Holding holding;
  final int ltp; // paise

  int get value => holding.qty * ltp;
  int get pnl => value - holding.invested;
  double get pnlPct => percent(pnl, holding.invested);
}

/// Rows + totals computed from the same prices, so the summary always equals
/// the sum of the rows.
class HoldingsSnapshot {
  const HoldingsSnapshot(this.rows, this.invested, this.value);
  final List<HoldingRow> rows;
  final int invested;
  final int value;

  int get pnl => value - invested;
}
