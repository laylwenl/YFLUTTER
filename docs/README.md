# YFlutter 项目文档

这是 YFlutter 企业级 Flutter 基础架构的完整使用文档。

## 📖 文档内容

- **项目介绍** - 核心特性、技术栈
- **快速开始** - 环境要求、安装步骤
- **目录结构** - 项目组织方式
- **核心架构** - 网络层、状态管理、路由、存储、主题、国际化
- **核心服务** - 日志、权限、配置管理
- **组件库** - 40+ Y-Design 组件的完整 API 文档
- **开发指南** - 开发规范、最佳实践
- **插件配置** - 所有插件的配置说明

## 🚀 快速预览

### 方式一：使用启动脚本（推荐）

```bash
# 在项目根目录执行
./docs/serve.sh

# 然后在浏览器访问
# http://localhost:8000/documentation.html
```

### 方式二：直接打开 HTML 文件

```bash
# macOS
open docs/documentation.html

# Linux
xdg-open docs/documentation.html

# Windows
start docs/documentation.html
```

### 方式三：手动启动服务器

```bash
# 使用 Python
cd docs
python3 -m http.server 8000

# 使用 Node.js
npx http-server docs -p 8000

# 然后访问 http://localhost:8000/documentation.html
```

## 📁 文档结构

```
docs/
├── documentation.html      # 完整文档（单页面）
├── serve.sh                # 启动脚本
├── assets/
│   ├── css/
│   │   └── style.css       # 样式文件
│   └── js/
│       ├── app.js          # 主逻辑
│       ├── docs-data.js    # 文档数据
│       └── main.js         # 导航逻辑
└── README.md               # 本文件
```

## ✨ 特性

- 📱 响应式设计，支持移动端
- 🔍 实时搜索功能
- 📋 代码一键复制
- 🎨 美观的 UI 设计
- ⚡ 快速导航
- 🌙 单页面应用，无需构建

## 📝 文档包含内容

### 核心架构
- 网络层（DioClient、Result、Failure）
- 状态管理（Riverpod Provider）
- 路由系统（GoRouter）
- 本地存储（StorageService）
- 主题系统（亮色/暗色模式）
- 国际化（i18n）

### 核心服务
- 日志服务（LoggerService）
- 权限管理（PermissionService）
- 配置管理（AppConfig、FeatureFlags）

### 组件库（40+ 组件）
- 基础组件：YButton, YIcon, YText, YLink, YSpace, YDivider
- 布局组件：YRow/YCol, YCard, YCell, YCollapse
- 导航组件：YAppBar, YTabbar, YTabs, YDrawer, YMenu
- 数据录入：YInput, YTextarea, YCheckbox, YRadio, YSwitch, YSelect, YDatePicker
- 数据展示：YListView, YTag, YBadge, YAvatar, YEmptyState, YSkeleton
- 反馈组件：YDialog, YToast, YLoading, YAlert, YNotification

### 开发指南
- 开发规范（命名、代码风格、文件组织）
- 最佳实践（状态管理、网络请求、性能优化）
- 插件列表（15+ 核心插件）
- 代码生成（build_runner 使用）

## 🎯 特色

1. **完整性** - 涵盖项目所有核心功能和组件
2. **实用性** - 每个功能都有代码示例
3. **易用性** - 单页面设计，快速导航
4. **美观性** - 现代化 UI 设计，间距统一（12px）
5. **可维护性** - 结构清晰，易于扩展

## 💡 使用建议

1. 新手入门：从"项目介绍"和"快速开始"开始
2. 开发参考：查看"核心架构"和"组件库"
3. 规范学习：阅读"开发指南"和"最佳实践"
4. 问题排查：参考"插件配置"和"代码生成"

## 📧 反馈

如有问题或建议，欢迎提 Issue 或 PR。
