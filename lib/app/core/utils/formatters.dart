/// All money is an integer number of paise. Doubles are only used for
/// displaying percentages, never for balances, prices or P&L.
String formatPaise(int paise, {bool sign = false}) {
  final abs = paise.abs();
  final body = '₹${_indianGroup(abs ~/ 100)}.${(abs % 100).toString().padLeft(2, '0')}';
  if (paise < 0) return '-$body';
  return sign && paise > 0 ? '+$body' : body;
}

String _indianGroup(int n) {
  final s = n.toString();
  if (s.length <= 3) return s;
  var rest = s.substring(0, s.length - 3);
  final parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '${parts.join(',')},${s.substring(s.length - 3)}';
}

double percent(int part, int whole) => whole == 0 ? 0 : part * 100 / whole;

String formatPercent(double v) {
  final text = v.abs().toStringAsFixed(2);
  if (text == '0.00') return '0.00%';
  return '${v < 0 ? '-' : '+'}$text%';
}

String formatDateTime(DateTime t) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(t.day)}/${two(t.month)} ${two(t.hour)}:${two(t.minute)}';
}
