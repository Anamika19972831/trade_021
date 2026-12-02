import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_021/app/core/bindings/initial_binding.dart';
import 'package:trade_021/app/core/constants/app_strings.dart';
import 'package:trade_021/app/core/routes/app_pages.dart';
import 'package:trade_021/app/core/services/storage_service.dart';
import 'package:trade_021/app/core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Storage needs async init (Hive), so it is registered before the app starts.
  await Get.putAsync<StorageService>(() => StorageService().init(), permanent: true);
  runApp(const TradeApp());
}

class TradeApp extends StatelessWidget {
  const TradeApp({super.key});

  @override
  Widget build(BuildContext context) => GetMaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        initialBinding: InitialBinding(),
        initialRoute: AppPages.initial,
        getPages: AppPages.routes,
      );
}
