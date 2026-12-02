# Trade 021

A simulated stock-trading app built with Flutter: live mock market feed, watchlists,
buy/sell ticket, holdings with live P&L. No backend. All data persists locally.

## Run

```bash
flutter pub get
flutter run
```

If Gradle complains about missing wrapper files, run `flutter create . --platforms=android`
once. It only fills in what is missing and does not overwrite the code.

Run the tests: `flutter test`

## Features

| Tab | What it does |
|---|---|
| Market | Live prices for the 10 stocks with green/red flash. Speed icon (top right) sets the feed rate, up to 20 cycles/sec = up to 200 ticks/sec overall. |
| Watchlist | Multiple lists (create / rename / delete), add via picker, drag to reorder, swipe left to remove, empty states, persisted. |
| Ticket | Buy/Sell, live LTP and projected value, inline validation, executes at the LTP at the moment of tapping, then a confirmation screen. |
| Holdings | Live P&L, sort by P&L (default) / symbol / value, totals at the top, tap to open the ticket for that stock. |
| Orders | Persisted order history. |

## Architecture

GetX modular layout: every feature is a module with `bindings/`, `controllers/` and `views/`.

```
lib/
  main.dart                      Hive init, GetMaterialApp, routes
  app/
    core/
      constants/                 app_colors, app_strings, app_config
      routes/                    app_routes, app_pages (GetPage + binding per route)
      theme/                     app_theme
      utils/                     formatters (money), validators (quantity)
      bindings/                  initial_binding (app-wide services)
      services/                  storage_service (Hive), market_service (mock feed),
                                 portfolio_service (wallet, holdings, orders)
      widgets/                   flash_box, quote_row, common
    data/models/                 Stock, Quote, Order, Holding, Watchlist
    modules/
      home/        bindings, controllers, views   (tab shell, pauses feed in background)
      market/      bindings, controllers, views
      watchlist/   bindings, controllers, views
      holdings/    bindings, controllers, models, views
      orders/      bindings, controllers, views
      trade/       bindings, controllers, models, views   (Buy/Sell ticket + confirmation)
```

Bindings: `InitialBinding` registers the app-wide services. `HomeBinding` registers the
four tab controllers by calling each tab module's own binding. `TradeBinding` creates the
ticket controller when the route opens and GetX disposes it when the route closes.
Navigation uses named routes: `Get.toNamed(AppRoutes.trade, arguments: TradeArgs(...))`.

Key decisions:

- **Money is integer paise.** Prices, balance, cost basis and P&L never touch `double`.
  Holdings store total `invested` (not an average), so the average is derived and never drifts.
  Percentages are the only doubles and are used for display only.
- **GetX for state and DI.** Views extend `GetView<Controller>` and use `Obx`.
- **Hive for persistence.** One box (`trade021`) stores the wallet balance, holdings,
  orders and watchlists as plain Hive values (int / Map / List), so no code generation is needed.
- **One feed, one source of truth.** `MarketService` owns an `Rx<Quote>` per symbol.
  Rows bind by symbol (never by list index), so a tick only rebuilds the cell for that stock,
  and reordering can never show a stale price on the wrong row. Two watchlists with the same
  stock read the same `Rx`, so they always match.
- **Holdings snapshot.** The feed increments `cycle` once per tick cycle. Holdings
  computes rows, sort order and totals from that same snapshot, so the summary always equals
  the sum of the rows and rows re-sort as P&L changes.
- **Order price is read at submit time** from the feed, not from the last UI build.
- **Validation lives in the controller** (`validate`, `parseQty`) and is reused by the UI for
  inline errors and by `place()` as a final guard.
- **Robustness:** corrupt saved data falls back to defaults, the feed pauses when the app is
  backgrounded, and unknown symbols in saved data are dropped.

## Config

- App name: `AppStrings.appName` and `android:label` in `AndroidManifest.xml`
- Default tick rate and starting wallet: `lib/app/core/constants/app_config.dart`
- Starting wallet defaults to ₹10,00,000
