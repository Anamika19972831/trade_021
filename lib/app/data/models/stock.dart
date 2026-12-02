class Stock {
  const Stock(this.symbol, this.name, this.startPaise);
  final String symbol;
  final String name;
  final int startPaise;
}

const stocks = <Stock>[
  Stock('RELIANCE', 'Reliance Industries', 245000),
  Stock('TCS', 'Tata Consultancy Services', 385000),
  Stock('INFY', 'Infosys', 152000),
  Stock('HDFCBANK', 'HDFC Bank', 164000),
  Stock('ICICIBANK', 'ICICI Bank', 118000),
  Stock('SBIN', 'State Bank of India', 79000),
  Stock('ITC', 'ITC Limited', 46500),
  Stock('LT', 'Larsen & Toubro', 362000),
  Stock('BHARTIARTL', 'Bharti Airtel', 156000),
  Stock('AXISBANK', 'Axis Bank', 115000),
];

final _bySymbol = {for (final s in stocks) s.symbol: s};
bool isKnownSymbol(String symbol) => _bySymbol.containsKey(symbol);
Stock stockBySymbol(String symbol) => _bySymbol[symbol]!;
