// 文档数据配置
const DOCS_DATA = {
    navigation: [
        {
            title: '开始',
            items: [
                { id: 'overview', label: '项目介绍' },
                { id: 'quickstart', label: '快速开始' },
                { id: 'structure', label: '目录结构' }
            ]
        },
        {
            title: '核心架构',
            items: [
                { id: 'network', label: '网络层' },
                { id: 'state', label: '状态管理' },
                { id: 'router', label: '路由系统' },
                { id: 'storage', label: '本地存储' },
                { id: 'theme', label: '主题系统' },
                { id: 'i18n', label: '国际化' }
            ]
        },
        {
            title: '核心服务',
            items: [
                { id: 'logger', label: '日志服务' },
                { id: 'permission', label: '权限管理' },
                { id: 'config', label: '配置管理' }
            ]
        },
        {
            title: '组件库',
            items: [
                { id: 'components-overview', label: '组件概览' },
                { id: 'design-tokens', label: '设计令牌' },
                { id: 'comp-basic', label: '基础组件' },
                { id: 'comp-layout', label: '布局组件' },
                { id: 'comp-nav', label: '导航组件' },
                { id: 'comp-form', label: '数据录入' },
                { id: 'comp-display', label: '数据展示' },
                { id: 'comp-feedback', label: '反馈组件' }
            ]
        },
        {
            title: '开发指南',
            items: [
                { id: 'dev-guide', label: '开发规范' },
                { id: 'best-practice', label: '最佳实践' },
                { id: 'testing', label: '测试指南' }
            ]
        },
        {
            title: '插件配置',
            items: [
                { id: 'plugins', label: '插件列表' },
                { id: 'build-runner', label: '代码生成' }
            ]
        }
    ],

    content: {
        overview: {
            title: '🚀 YFlutter 企业级基础架构',
            hero: {
                title: 'YFlutter 企业级基础架构',
                description: '一个轻量、规范、基于 Riverpod + GoRouter 的 Flutter 工程脚手架。提供完整的基础架构，包括网络层、状态管理、路由、主题、国际化等核心功能，以及 40+ 个开箱即用的 Y-Design UI 组件。',
                stats: [
                    { number: '40+', label: 'UI 组件' },
                    { number: '15+', label: '核心插件' },
                    { number: '100%', label: '类型安全' }
                ]
            },
            sections: [
                {
                    title: '🎯 核心特性',
                    type: 'list',
                    items: [
                        '<strong>Riverpod 3.0</strong> - 编译时安全、高性能的状态管理方案',
                        '<strong>GoRouter 声明式路由</strong> - 强大的路由系统，内置鉴权拦截器',
                        '<strong>Y-Design 组件库</strong> - 40+ 个开箱即用的 UI 组件，支持深色模式',
                        '<strong>双 Token 认证</strong> - 自动续签逻辑已集成至 Provider 与拦截器',
                        '<strong>Dio 高性能网络层</strong> - 专业级 Dio 封装，含重试及统一异常解析',
                        '<strong>Freezed 数据模型</strong> - 强类型安全，JSON 序列化全自动生成',
                        '<strong>完整的主题系统</strong> - 支持亮色/暗色主题切换',
                        '<strong>国际化支持</strong> - 内置中英文支持，易于扩展'
                    ]
                },
                {
                    title: '📦 技术栈',
                    type: 'table',
                    headers: ['分类', '库', '版本', '说明'],
                    rows: [
                        ['核心框架', 'Flutter SDK', '^3.3.0', '跨平台 UI 框架'],
                        ['状态管理', 'flutter_riverpod', '^2.5.1', '响应式状态管理'],
                        ['路由', 'go_router', '^13.2.0', '声明式路由'],
                        ['网络请求', 'dio', '^5.4.0', 'HTTP 客户端'],
                        ['本地存储', 'shared_preferences', '^2.2.2', '键值对存储'],
                        ['数据模型', 'freezed', '^2.5.0', '不可变数据类'],
                        ['JSON 序列化', 'json_serializable', '^6.8.0', 'JSON 转换'],
                        ['图片缓存', 'cached_network_image', '^3.3.1', '网络图片缓存'],
                        ['下拉刷新', 'easy_refresh', '^3.5.0', '刷新加载'],
                        ['日志', 'talker_flutter', '4.1.2', '日志系统'],
                        ['调试面板', 'fconsole', '^2.6.3', '开发调试工具'],
                        ['屏幕适配', 'flutter_screenutil', '^5.9.0', '响应式布局'],
                        ['权限管理', 'permission_handler', '^11.0.1', '系统权限'],
                        ['图表', 'fl_chart', '^0.66.0', '数据可视化']
                    ]
                }
            ]
        },

        quickstart: {
            title: '⚡ 快速开始',
            sections: [
                {
                    title: '环境要求',
                    type: 'list',
                    items: [
                        '<strong>Flutter SDK:</strong> >=3.3.0 <4.0.0',
                        '<strong>Dart SDK:</strong> >=3.3.0 <4.0.0',
                        '<strong>iOS:</strong> iOS 12.0+',
                        '<strong>Android:</strong> API 21+ (Android 5.0+)'
                    ]
                },
                {
                    title: '安装步骤',
                    type: 'steps',
                    items: [
                        {
                            title: '1. 安装依赖',
                            code: 'flutter pub get'
                        },
                        {
                            title: '2. 生成代码',
                            description: '项目使用 Freezed、json_serializable、Riverpod 等代码生成工具：',
                            code: 'dart run build_runner build --delete-conflicting-outputs'
                        },
                        {
                            title: '3. 运行项目',
                            description: '开发环境（包含 FConsole 调试面板）：',
                            code: 'flutter run -t lib/main_dev.dart',
                            extra: '正式环境：',
                            extraCode: 'flutter run -t lib/main.dart'
                        },
                        {
                            title: '4. 使用 Makefile（推荐）',
                            code: `make get       # 获取依赖
make dev       # 开发环境启动
make run       # 正式环境启动
make generate  # 代码生成
make analyze   # 代码分析
make format    # 格式化代码
make test      # 运行测试
make clean     # 清理项目`
                        }
                    ]
                },
                {
                    title: '首次运行',
                    type: 'ordered-list',
                    items: [
                        '克隆项目到本地',
                        '运行 <code>flutter pub get</code> 安装依赖',
                        '运行 <code>make generate</code> 生成代码',
                        '运行 <code>make dev</code> 启动开发环境',
                        '在登录页输入任意用户名密码即可登录（Mock 模式）',
                        '进入首页查看所有组件演示'
                    ]
                }
            ]
        },

        structure: {
            title: '📁 目录结构',
            sections: [
                {
                    title: '项目结构',
                    type: 'code',
                    code: `lib/
├── app/
│   ├── core/                    # 核心基座
│   │   ├── config/              # 应用配置
│   │   ├── constants/           # 全局常量
│   │   ├── di/                  # 依赖注入
│   │   ├── errors/              # 错误处理
│   │   ├── l10n/                # 国际化
│   │   ├── network/             # 网络层
│   │   ├── router/              # 路由
│   │   ├── services/            # 核心服务
│   │   ├── styles/              # 样式
│   │   ├── theme/               # 主题
│   │   └── utils/               # 工具类
│   ├── data/                    # 数据层
│   │   ├── models/              # 数据模型
│   │   ├── providers/           # 数据提供者
│   │   └── repositories/        # 仓库层
│   ├── modules/                 # 业务模块
│   │   ├── auth/                # 认证模块
│   │   └── home/                # 首页模块
│   ├── providers/               # 全局 Provider
│   ├── services/                # 业务服务
│   └── widgets/                 # Y-Design 组件库 (40+)
├── main.dart                    # 正式环境入口
└── main_dev.dart                # 开发环境入口`
                },
                {
                    title: '核心目录说明',
                    type: 'table',
                    headers: ['目录', '说明'],
                    rows: [
                        ['<code>core/</code>', '核心基础设施，包括网络、存储、路由、主题等'],
                        ['<code>data/</code>', '数据层，包括模型、Provider、Repository'],
                        ['<code>modules/</code>', '业务功能模块，按功能划分'],
                        ['<code>providers/</code>', '全局 Riverpod Provider 集中管理'],
                        ['<code>widgets/</code>', 'Y-Design 组件库，所有可复用 UI 组件'],
                        ['<code>services/</code>', '业务服务层']
                    ]
                }
            ]
        },

        network: {
            title: '🌐 网络层架构',
            sections: [
                {
                    title: '核心类',
                    type: 'list',
                    items: [
                        '<strong>DioClient</strong> - HTTP 客户端封装',
                        '<strong>Result&lt;T&gt;</strong> - 统一操作结果类型',
                        '<strong>Failure</strong> - 统一失败类型（Freezed 联合类型）'
                    ]
                },
                {
                    title: '拦截器',
                    type: 'list',
                    items: [
                        '<strong>AuthInterceptor</strong> - 自动添加 Token，处理 401 自动刷新',
                        '<strong>RetryInterceptor</strong> - 请求失败自动重试',
                        '<strong>TalkerDioLogger</strong> - 全链路日志记录',
                        '<strong>ErrorInterceptor</strong> - 统一错误处理'
                    ]
                },
                {
                    title: '使用示例',
                    type: 'code',
                    code: `// GET 请求
final result = await dioClient.get<UserModel>(
  '/user/info',
  parser: (data) => UserModel.fromJson(data),
);

// POST 请求
final result = await dioClient.post<AuthResponse>(
  '/auth/login',
  data: {'username': 'user', 'password': 'pass'},
  parser: (data) => AuthResponse.fromJson(data),
);

// 处理结果
result.when(
  success: (data) => print('成功: \$data'),
  failure: (failure) => print('失败: \${failure.message}'),
);`
                },
                {
                    title: 'Result 类型',
                    description: '避免使用异常进行流程控制，提供类型安全的成功/失败处理',
                    type: 'code',
                    code: `sealed class Result<T> {
  const factory Result.success(T data) = Success<T>;
  const factory Result.failure(Failure failure) = Failure_<T>;
  
  bool get isSuccess;
  bool get isFailure;
  T? get dataOrNull;
  Failure? get failureOrNull;
}`
                },
                {
                    title: '自动 Token 刷新',
                    type: 'ordered-list',
                    items: [
                        '检测到 401 响应',
                        '使用 refreshToken 请求新 Token',
                        '更新本地存储',
                        '重试原始请求',
                        '刷新失败则跳转登录页'
                    ]
                }
            ]
        },

        state: {
            title: '🔄 状态管理（Riverpod）',
            sections: [
                {
                    title: 'Provider 类型',
                    type: 'table',
                    headers: ['类型', '用途', '示例'],
                    rows: [
                        ['Provider', '只读数据', '配置、常量'],
                        ['FutureProvider', '异步数据', 'API 请求'],
                        ['StreamProvider', '流数据', '实时更新'],
                        ['StateNotifierProvider', '可变状态', '用户状态、主题']
                    ]
                },
                {
                    title: '定义 Provider',
                    type: 'code',
                    code: `import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_provider.g.dart';

@riverpod
class AuthNotifier extends _\$AuthNotifier {
  @override
  FutureOr<AuthState> build() async {
    return AuthState(isLoggedIn: false);
  }

  Future<bool> login({required String username, required String password}) async {
    state = const AsyncValue.loading();
    final result = await repository.login(username, password);
    state = AsyncValue.data(AuthState(isLoggedIn: true));
    return true;
  }
}`
                },
                {
                    title: '使用 Provider',
                    type: 'code',
                    code: `class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    
    return authState.when(
      data: (state) => state.isLoggedIn ? HomeView() : LoginView(),
      loading: () => CircularProgressIndicator(),
      error: (err, stack) => Text('错误: \$err'),
    );
  }
}`
                }
            ]
        },

        router: {
            title: '🧭 路由系统（GoRouter）',
            sections: [
                {
                    title: '路由配置',
                    type: 'code',
                    code: `static final router = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginView(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeView(),
    ),
    GoRoute(
      path: '/component-detail/:name',
      builder: (context, state) {
        final name = state.pathParameters['name'] ?? '';
        return ComponentDetailView(componentName: name);
      },
    ),
  ],
  redirect: (context, state) {
    final isLoggedIn = storage.getAccessToken() != null;
    final isLoggingIn = state.matchedLocation == '/login';
    
    if (!isLoggedIn && !isLoggingIn) return '/login';
    if (isLoggedIn && isLoggingIn) return '/home';
    
    return null;
  },
);`
                },
                {
                    title: '路由跳转',
                    type: 'code',
                    code: `// 跳转到指定路由
context.go('/home');

// 带参数跳转
context.go('/component-detail/YButton');

// 替换当前路由
context.replace('/login');

// 返回上一页
context.pop();

// 传递参数
context.push('/detail', extra: {'id': 123});`
                },
                {
                    title: '路由守卫',
                    description: '在 redirect 回调中实现路由拦截：',
                    type: 'list',
                    items: [
                        '未登录用户访问受保护页面 → 跳转登录页',
                        '已登录用户访问登录页 → 跳转首页',
                        '权限检查',
                        '角色验证'
                    ]
                }
            ]
        },

        storage: {
            title: '💾 本地存储服务',
            sections: [
                {
                    title: '获取实例',
                    type: 'code',
                    code: `// 使用依赖注入获取实例
final storage = getIt<StorageService>();

// 或者使用快捷访问单例
final storage = StorageService.instance;`
                },
                {
                    title: '基础方法',
                    type: 'code',
                    code: `// String
await storage.setString('key', 'value');
final value = storage.getString('key');

// int
await storage.setInt('count', 100);
final count = storage.getInt('count');

// bool
await storage.setBool('isDark', true);
final isDark = storage.getBool('isDark');

// JSON 对象
await storage.setJson('user', userModel.toJson());
final json = storage.getJson('user');

// 删除
await storage.remove('key');

// 清空所有
await storage.clear();`
                },
                {
                    title: '认证相关方法',
                    type: 'code',
                    code: `// Token 管理
await storage.setAccessToken('token');
final token = storage.getAccessToken();

// Token 过期检查
final isExpired = storage.isTokenExpired();

// 用户信息
await storage.setUserInfo(userJson);
final userInfo = storage.getUserInfo();

// 清除认证数据
await storage.clearAuthData();`
                }
            ]
        },

        theme: {
            title: '🎨 主题系统',
            sections: [
                {
                    title: '使用主题',
                    type: 'code',
                    code: `MaterialApp.router(
  theme: AppTheme.lightTheme,
  darkTheme: AppTheme.darkTheme,
  themeMode: ThemeMode.system,
  routerConfig: ref.watch(routerProvider),
);`
                },
                {
                    title: '获取主题颜色',
                    type: 'code',
                    code: `final theme = Theme.of(context);
final isDark = theme.brightness == Brightness.dark;

Container(
  color: isDark ? YDesignTokens.darkCard : YDesignTokens.card,
  child: Text(
    'Hello',
    style: TextStyle(
      color: isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody,
    ),
  ),
);`
                },
                {
                    title: '主题切换',
                    type: 'code',
                    code: `@riverpod
class ThemeNotifier extends _\$ThemeNotifier {
  @override
  ThemeMode build() {
    final isDark = storage.getBool(StorageKeys.isDarkMode) ?? false;
    return isDark ? ThemeMode.dark : ThemeMode.light;
  }

  void toggle() {
    final isDark = state == ThemeMode.dark;
    state = isDark ? ThemeMode.light : ThemeMode.dark;
    storage.setBool(StorageKeys.isDarkMode, !isDark);
  }
}`
                }
            ]
        },

        i18n: {
            title: '🌍 国际化（i18n）',
            sections: [
                {
                    title: '配置',
                    type: 'code',
                    code: `MaterialApp.router(
  localizationsDelegates: const [
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: const [
    Locale('zh', 'CN'), // 中文
    Locale('en', 'US'), // 英文
  ],
  locale: const Locale('zh', 'CN'),
);`
                },
                {
                    title: '使用翻译',
                    type: 'code',
                    code: `// 在 Widget 中
Text(AppLocalizations.of(context)!.login);

// 或使用扩展方法
Text(context.l10n.login);`
                },
                {
                    title: '添加新语言',
                    type: 'ordered-list',
                    items: [
                        '在 <code>lib/app/core/l10n/</code> 添加 <code>app_xx.arb</code>',
                        '运行 <code>flutter gen-l10n</code> 生成代码',
                        '在 <code>supportedLocales</code> 中添加新语言'
                    ]
                }
            ]
        },

        logger: {
            title: '📝 日志服务',
            sections: [
                {
                    title: '日志级别',
                    type: 'list',
                    items: [
                        '<strong>verbose</strong> - 详细信息',
                        '<strong>debug</strong> - 调试信息',
                        '<strong>info</strong> - 一般信息',
                        '<strong>warning</strong> - 警告',
                        '<strong>error</strong> - 错误',
                        '<strong>critical</strong> - 严重错误'
                    ]
                },
                {
                    title: '使用示例',
                    type: 'code',
                    code: `// 使用全局 AppLogger 工具类
import 'package:y_flutter/app/core/utils/app_logger.dart';

// 不同级别日志
AppLogger.d('调试信息');
AppLogger.i('用户登录成功');
AppLogger.w('Token 即将过期');
AppLogger.e('网络请求失败', error: e, stackTrace: s);
AppLogger.f('系统崩溃'); // Fatal / Critical`
                }
            ]
        },

        permission: {
            title: '🔐 权限管理',
            sections: [
                {
                    title: '使用示例',
                    type: 'code',
                    code: `final service = PermissionService();

// 请求权限
final granted = await service.request(Permission.camera);

// 批量请求
final results = await service.requestMultiple([
  Permission.camera,
  Permission.photos,
]);

// 请求权限或打开设置
final granted = await service.requestOrOpenSettings(Permission.camera);`
                },
                {
                    title: '常用权限',
                    type: 'list',
                    items: [
                        '<code>Permission.camera</code> - 相机',
                        '<code>Permission.photos</code> - 相册',
                        '<code>Permission.location</code> - 位置',
                        '<code>Permission.microphone</code> - 麦克风',
                        '<code>Permission.storage</code> - 存储',
                        '<code>Permission.notification</code> - 通知'
                    ]
                }
            ]
        },

        config: {
            title: '⚙️ 配置管理',
            sections: [
                {
                    title: '环境配置',
                    type: 'code',
                    code: `enum AppEnvironment { dev, staging, prod }

class AppConfig {
  final AppEnvironment environment;
  final FeatureFlags featureFlags;
  
  String get baseUrl => Env.apiBaseUrl;
  bool get isDev => environment == AppEnvironment.dev;
}`
                },
                {
                    title: '功能开关',
                    type: 'code',
                    code: `class FeatureFlags {
  final bool enableNewUI;          // 新版 UI
  final bool enableAnalytics;      // 数据分析
  final bool enableCrashReporting; // 崩溃上报
  final bool enableFConsole;       // 调试面板
}`
                }
            ]
        }
    }
};
