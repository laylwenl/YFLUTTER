# 环境配置说明

## 📁 文件结构

```
env/
├── .env           # 公共配置（所有环境共享）
├── .env.dev       # 开发环境特有配置
├── .env.staging   # 测试环境特有配置
└── .env.prod      # 生产环境特有配置
```

## 🚀 快速开始

### 使用 Makefile（推荐）

```bash
# 开发环境
make dev

# 测试环境
make staging

# 生产环境
make prod
```

### 打包

```bash
# 打包开发版本
make build:dev

# 打包测试版本
make build:staging

# 打包生产版本
make build:prod
```

### 其他命令

```bash
make help      # 查看所有可用命令
make clean     # 清理构建缓存
make restart   # 清理并重启开发环境
make gen       # 生成代码
```

## 📝 配置说明

### 公共配置 (.env)

包含所有环境通用的配置项：

- `CONNECT_TIMEOUT` - 连接超时时间
- `RECEIVE_TIMEOUT` - 接收超时时间
- `TOKEN_PREFIX` - Token 前缀

### 环境特定配置

每个环境文件只包含该环境特有的配置：

- `BASE_URL` - API 基础地址
- `ENABLE_LOG` - 是否启用日志

## 🔧 工作原理

1. **配置合并**：`scripts/merge_env.dart` 脚本会将公共配置和环境特定配置合并
2. **临时文件**：合并后的配置写入 `.env.temp`（不提交到 Git）
3. **代码生成**：`envied_generator` 读取 `.env.temp` 生成 `env.g.dart`
4. **类型安全**：通过 `Env` 类访问配置，编译时检查

## ⚠️ 注意事项

1. **不要直接修改 `.env.temp`**：这是自动生成的临时文件
2. **修改配置后需要重新生成**：运行 `make gen` 或对应的环境命令
3. **配置文件提交到 Git**：所有 `env/` 目录下的文件都会提交
4. **敏感信息**：当前配置不包含敏感信息，如需添加请考虑使用 `obfuscate: true`

## 📚 添加新配置项

### 1. 在配置文件中添加

**如果是公共配置**（所有环境相同）：
```bash
# env/.env
NEW_CONFIG=value
```

**如果是环境特定配置**（不同环境不同值）：
```bash
# env/.env.dev
NEW_CONFIG=dev_value

# env/.env.staging
NEW_CONFIG=staging_value

# env/.env.prod
NEW_CONFIG=prod_value
```

### 2. 在 Env 类中添加字段

```dart
// lib/app/core/config/env.dart
@EnviedField(varName: 'NEW_CONFIG')
static const String newConfig = _Env.newConfig;
```

### 3. 重新生成代码

```bash
make gen
```

## 🐛 常见问题

### Q: 报错 "找不到 .env.temp"
A: 运行 `make dev` 或 `dart scripts/merge_env.dart dev` 生成临时文件

### Q: 修改配置后没有生效
A: 重新运行对应的环境命令，例如 `make dev`

### Q: 如何验证当前环境？
A: 在代码中打印：
```dart
debugPrint('Current Environment:');
debugPrint('BASE_URL: ${Env.baseUrl}');
debugPrint('ENABLE_LOG: ${Env.enableLog}');
```

### Q: Windows 上如何使用 Makefile？
A: 
1. 安装 Git Bash（推荐）
2. 或安装 Make for Windows
3. 或直接运行脚本：
   ```bash
   dart scripts/merge_env.dart dev
   dart run build_runner build --define=envied_generator:envied=path=.env.temp
   flutter run
   ```
