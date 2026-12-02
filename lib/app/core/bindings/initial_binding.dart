import 'package:get/get.dart';
import 'package:trade_021/app/core/constants/app_config.dart';
import 'package:trade_021/app/core/services/market_service.dart';
import 'package:trade_021/app/core/services/portfolio_service.dart';

/// App-wide singletons, alive for the whole session.
/// (StorageService is registered earlier in main() because it needs async init.)
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<MarketService>(MarketService(rate: defaultTicksPerSecond)..start(), permanent: true);
    Get.put<PortfolioService>(PortfolioService(), permanent: true);
  }
}
