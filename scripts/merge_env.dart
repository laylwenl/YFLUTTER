#!/usr/bin/env dart

/// 环境配置合并脚本
/// 将公共配置 (.env) 和环境特定配置 (.env.dev/.env.staging/.env.prod) 合并
///
/// 使用方法：
///   dart scripts/merge_env.dart dev
///   dart scripts/merge_env.dart staging
///   dart scripts/merge_env.dart prod

import 'dart:io';

void main(List<String> args) {
  if (args.isEmpty) {
    print('❌ 错误: 请指定环境 (dev, staging, prod)');
    print('使用方法: dart scripts/merge_env.dart <env>');
    exit(1);
  }

  final env = args[0];
  final validEnvs = ['dev', 'staging', 'prod'];

  if (!validEnvs.contains(env)) {
    print('❌ 错误: 无效的环境 "$env"');
    print('有效的环境: ${validEnvs.join(", ")}');
    exit(1);
  }

  try {
    // 读取公共配置
    final commonFile = File('env/.env');
    if (!commonFile.existsSync()) {
      print('❌ 错误: 找不到公共配置文件 env/.env');
      exit(1);
    }
    final commonConfig = commonFile.readAsStringSync();

    // 读取环境特定配置
    final envFile = File('env/.env.$env');
    if (!envFile.existsSync()) {
      print('❌ 错误: 找不到环境配置文件 env/.env.$env');
      exit(1);
    }
    final envConfig = envFile.readAsStringSync();

    // 合并配置（环境特定配置优先）
    final mergedConfig = _mergeConfigs(commonConfig, envConfig);

    // 写入临时文件
    final tempFile = File('.env.temp');
    tempFile.writeAsStringSync(mergedConfig);

    print('✅ 环境配置合并成功: $env');
    print('📄 输出文件: .env.temp');
  } catch (e) {
    print('❌ 合并失败: $e');
    exit(1);
  }
}

/// 合并两个配置文件
/// [common] 公共配置内容
/// [specific] 环境特定配置内容
/// 返回合并后的配置内容
String _mergeConfigs(String common, String specific) {
  final commonLines = common.split('\n');
  final specificLines = specific.split('\n');

  // 解析环境特定配置的键值对
  final specificMap = <String, String>{};
  for (final line in specificLines) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) continue;

    final parts = trimmed.split('=');
    if (parts.length >= 2) {
      final key = parts[0].trim();
      final value = parts.sublist(1).join('=').trim();
      specificMap[key] = value;
    }
  }

  // 合并配置
  final result = StringBuffer();
  final processedKeys = <String>{};

  // 先添加环境特定配置（包括注释）
  result.writeln('# 环境配置文件（自动生成，请勿手动修改）');
  result.writeln('# 由 scripts/merge_env.dart 生成');
  result.writeln();
  for (final line in specificLines) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) {
      result.writeln(line);
      continue;
    }

    final parts = trimmed.split('=');
    if (parts.length >= 2) {
      final key = parts[0].trim();
      processedKeys.add(key);
      result.writeln(line);
    }
  }

  // 添加公共配置中未被覆盖的项
  result.writeln();
  result.writeln('# 以下配置继承自公共配置 (.env)');
  for (final line in commonLines) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) continue;

    final parts = trimmed.split('=');
    if (parts.length >= 2) {
      final key = parts[0].trim();
      if (!processedKeys.contains(key)) {
        result.writeln(line);
      }
    }
  }

  return result.toString();
}
