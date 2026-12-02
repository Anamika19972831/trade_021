/// One price snapshot. [dir] is the direction of the last tick (-1, 0, 1).
class Quote {
  const Quote({
    required this.symbol,
    required this.ltp,
    required this.prevClose,
    this.dir = 0,
  });
  final String symbol;
  final int ltp; // paise
  final int prevClose; // paise
  final int dir;

  int get change => ltp - prevClose;
}
