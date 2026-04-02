import 'package:fconsole/fconsole.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:y_flutter/app/core/services/storage_service.dart';
import 'package:y_flutter/app/core/theme/app_theme.dart';
import 'package:y_flutter/app/core/router/router.dart';

void main() async {
  // 确保在同一个 Zone 中初始化
  WidgetsFlutterBinding.ensureInitialized();

  // 异步初始化
  await _init();

  // 使用 ProviderScope 包裹应用以支持 Riverpod
  runApp(const ProviderScope(child: MyApp()));
}

/// 初始化应用
Future<void> _init() async {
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
    ..indicatorType = EasyLoadingIndicatorType.circle
    ..loadingStyle = EasyLoadingStyle.custom
    ..indicatorSize = 45.0
    ..radius = 10.0
    ..progressColor = Colors.white
    ..backgroundColor = const Color(0xFF323232)
    ..indicatorColor = Colors.white
    ..textColor = Colors.white
    ..maskColor = Colors.black.withValues(alpha: 0.5)
    ..userInteractions = false
    ..dismissOnTap = false
    ..fontSize = 15.0
    ..contentPadding = const EdgeInsets.symmetric(vertical: 16.0, horizontal: 20.0)
    ..successWidget = const Icon(Icons.check_circle, color: Colors.white, size: 50.0)
    ..errorWidget = const Icon(Icons.cancel, color: Colors.white, size: 50.0)
    ..infoWidget = const Icon(Icons.info, color: Colors.white, size: 50.0);
}

/// 初始化全局依赖
Future<void> _initDependencies() async {
  // 初始化 StorageService（单例模式）
  await StorageService.getInstance();
  
  // 注意：原有的 Get.put() 注册已被移除。
  // Repository 和 Controller 将通过 Riverpod Provider 进行管理。
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 屏幕适配初始化
    final app = ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        // TODO: 从 Riverpod Provider 获取字体缩放配置（原 AppController）
        const textScaleFactor = 1.0;

        return MaterialApp.router(
          title: 'YFlutter',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.system,
          // 使用 go_router 配置
          routerConfig: AppRouter.router,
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
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(textScaleFactor),
              ),
              child: SafeArea(top: false, child: widget!),
            );
          },
        );
      },
    );

    // 只在 Debug/Profile 模式包裹 ConsoleWidget 和显示悬浮窗
    if (kDebugMode || kProfileMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showConsole();
      });
      return ConsoleWidget(options: ConsoleOptions(), child: app);
    }

    return app;
  }
}
