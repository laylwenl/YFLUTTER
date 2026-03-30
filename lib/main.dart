import 'package:fconsole/fconsole.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fvp/fvp.dart' as fvp;
import 'package:get/get.dart';

import 'app/controllers/app_controller.dart';
import 'app/controllers/auth_controller.dart';
import 'app/core/services/storage_service.dart';
import 'app/core/theme/app_theme.dart';
import 'app/data/repositories/auth_repository.dart';
import 'app/data/repositories/enterprise_repository.dart';
import 'app/data/repositories/exam_repository.dart';
import 'app/data/repositories/food_repository.dart';
import 'app/data/repositories/purchase_repository.dart';
import 'app/data/repositories/supplier_repository.dart';
import 'app/modules/dictionary/index.dart';
import 'app/routes/app_pages.dart';

// 全局 NavigatorKey
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  await _init();

  // 只在Debug/Profile模式启用FConsole
  if (kDebugMode || kProfileMode) {
    runAppWithFConsole(const MyApp(), delegate: MyFConsoleDelegate());
  } else {
    runApp(const MyApp());
  }
}

/// 初始化应用
Future<void> _init() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化 fvp - 启用硬件加速，失败时自动降级到软件解码
  fvp.registerWith(
    options: {
      'platforms': ['android', 'ios'],
      'video.decoders': ['AMediaCodec', 'FFmpeg'],
    },
  );

  // 设置状态栏样式
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  // 设置全局竖屏模式
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // 初始化全局依赖
  await _initDependencies();

  // 配置 EasyLoading
  _configEasyLoading();
}

/// 配置 EasyLoading 样式
void _configEasyLoading() {
  EasyLoading.instance
    ..displayDuration = const Duration(milliseconds: 2000)
    ..indicatorType = EasyLoadingIndicatorType
        .circle // 圆形旋转动画
    ..loadingStyle = EasyLoadingStyle.custom
    ..indicatorSize = 45.0
    ..radius = 10.0
    ..progressColor = Colors.white
    ..backgroundColor =
        const Color(0xFF323232) // 深灰色，更柔和
    ..indicatorColor = Colors.white
    ..textColor = Colors.white
    ..maskColor = Colors.black.withValues(alpha: 0.5)
    ..userInteractions = false
    ..dismissOnTap = false
    ..fontSize = 15.0
    ..contentPadding = const EdgeInsets.symmetric(vertical: 16.0, horizontal: 20.0)
    // 自定义图标
    ..successWidget = const Icon(Icons.check_circle, color: Colors.white, size: 50.0)
    ..errorWidget = const Icon(Icons.cancel, color: Colors.white, size: 50.0)
    ..infoWidget = const Icon(Icons.info, color: Colors.white, size: 50.0);
}

/// FConsole 自定义卡片代理
class MyFConsoleDelegate extends FConsoleCardDelegate {
  @override
  List<FConsoleCard> cardsBuilder(DefaultCards defaultCards) {
    return [defaultCards.logCard, defaultCards.flowCard, defaultCards.sysInfoCard];
  }
}

/// 初始化全局依赖
Future<void> _initDependencies() async {
  // 初始化 StorageService
  final storageService = await StorageService.getInstance();
  Get.put(storageService, permanent: true);

  // 注册 Repository
  Get.put(AuthRepository(), permanent: true);
  Get.put(FoodRepository(), permanent: true);
  Get.put(SupplierRepository(), permanent: true);
  Get.put(PurchaseRepository(), permanent: true);
  Get.put(ExamRepository(), permanent: true);
  Get.put(EnterpriseRepository(), permanent: true);

  // 注册全局 Controller
  Get.put(AuthController(), permanent: true);
  Get.put(AppController(), permanent: true);
  Get.put(DictionaryController(), permanent: true);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 只在Debug/Profile模式显示 FConsole 悬浮窗
    if (kDebugMode || kProfileMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showConsole();
      });
    }

    final app = ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        final appController = Get.find<AppController>();

        return Obx(() {
          final textScaleFactor = appController.careMode.value ? appController.fontSizeScale : 1.0;

          return GetMaterialApp(
            title: '智慧食安',
            debugShowCheckedModeBanner: false,
            navigatorKey: navigatorKey,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.system,
            initialRoute: AppPages.INITIAL,
            getPages: AppPages.routes,
            defaultTransition: Transition.fadeIn,
            transitionDuration: const Duration(milliseconds: 300),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('zh', 'CN'), Locale('en', 'US')],
            locale: const Locale('zh', 'CN'),
            builder: (context, widget) {
              // 集成 EasyLoading
              widget = EasyLoading.init()(context, widget);

              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(textScaleFactor)),
                child: SafeArea(top: false, child: widget),
              );
            },
          );
        });
      },
    );

    // 只在Debug/Profile模式包裹 ConsoleWidget
    if (kDebugMode || kProfileMode) {
      return ConsoleWidget(options: ConsoleOptions(), child: app);
    }
    return app;
  }
}
