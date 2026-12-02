/// Starting wallet: ₹10,00,000 stored in paise (1 rupee = 100 paise).
const startingBalancePaise = 1000000 * 100;

/// Default mock-feed rate: tick cycles per second. Change here or with the
/// speed icon on the Market screen (debug setting).
const defaultTicksPerSecond = 2.0;

/// Options in the debug tick-rate sheet. 10 stocks x 20 = up to 200 ticks/s.
const tickRateOptions = <double>[1, 2, 5, 10, 20];
