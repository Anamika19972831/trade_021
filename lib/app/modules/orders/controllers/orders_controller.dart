import 'package:get/get.dart';
import 'package:trade_021/app/core/services/portfolio_service.dart';
import 'package:trade_021/app/data/models/order.dart';

class OrdersController extends GetxController {
  final _portfolio = Get.find<PortfolioService>();

  RxList<Order> get orders => _portfolio.orders;
}
