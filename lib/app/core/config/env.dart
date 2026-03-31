/*
 * @Author: 刘文龙
 * @Description: 环境配置
 * @Date: 2026-03-31 09:13:52
 * @LastEditors: 刘文龙
 * @LastEditTime: 2026-03-31 09:16:37
 * @FilePath: /food-app-flutter/lib/app/core/config/env.dart
 */
import 'package:envied/envied.dart';

part 'env.g.dart';

/// 环境配置
///
/// 使用方法：
/// 1. 使用 Makefile 命令自动切换环境：
///    - make dev      (开发环境)
///    - make staging  (测试环境)
///    - make prod     (生产环境)
///
/// 2. 或手动生成：
///    - dart scripts/merge_env.dart dev
///    - dart run build_runner build --define=envied_generator:envied=path=.env.temp
///
/// 配置文件位置：
/// - env/.env        (公共配置)
/// - env/.env.dev    (开发环境)
/// - env/.env.staging (测试环境)
/// - env/.env.prod   (生产环境)
@Envied(path: '.env.temp')
abstract class Env {
  /// API 基础地址
  @EnviedField(varName: 'BASE_URL')
  static const String baseUrl = _Env.baseUrl;

  /// 是否启用日志
  @EnviedField(varName: 'ENABLE_LOG')
  static const bool enableLog = _Env.enableLog;

  /// 连接超时时间（毫秒）
  @EnviedField(varName: 'CONNECT_TIMEOUT')
  static const int connectTimeout = _Env.connectTimeout;

  /// 接收超时时间（毫秒）
  @EnviedField(varName: 'RECEIVE_TIMEOUT')
  static const int receiveTimeout = _Env.receiveTimeout;

  /// Token 前缀
  @EnviedField(varName: 'TOKEN_PREFIX')
  static const String tokenPrefix = _Env.tokenPrefix;

  // 以下配置不从 .env 读取，直接硬编码

  /// Authorization 请求头 Key
  static const String authHeaderKey = 'Authorization';

  /// 是否启用双 Token 模式
  static const bool enableDoubleToken = false;
}
