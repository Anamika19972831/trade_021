import 'package:get/get.dart';
import 'package:trade_021/app/core/routes/app_routes.dart';
import 'package:trade_021/app/modules/home/bindings/home_binding.dart';
import 'package:trade_021/app/modules/home/views/home_view.dart';
import 'package:trade_021/app/modules/trade/bindings/trade_binding.dart';
import 'package:trade_021/app/modules/trade/views/order_confirmation_view.dart';
import 'package:trade_021/app/modules/trade/views/trade_view.dart';

abstract class AppPages {
  static const initial = AppRoutes.home;

  static final routes = <GetPage<dynamic>>[
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.trade,
      page: () => const TradeView(),
      binding: TradeBinding(),
      transition: Transition.cupertino,
    ),
    GetPage(
      name: AppRoutes.confirmation,
      page: () => const OrderConfirmationView(),
      transition: Transition.fadeIn,
    ),
  ];
}
