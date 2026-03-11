# 模块目录结构说明

## 目录划分

### 1. supervision（监管侧）
存放监管侧相关的所有功能模块
- home: 监管侧首页
- 后续监管侧功能都放在此目录下

### 2. business（企业侧）
存放企业侧相关的所有功能模块
- home: 企业侧首页
- 后续企业侧功能都放在此目录下

### 3. shared（共有功能）
存放监管侧和企业侧共有的功能模块
- 如：食品档案、供应商管理等

### 4. 其他模块
- login: 登录
- register: 注册

## 路由规则

### 监管侧路由
- 首页: `/supervision/home`
- 其他功能: `/supervision/xxx`

### 企业侧路由
- 首页: `/business/home`
- 其他功能: `/business/xxx`

### 共有功能路由
- 格式: `/shared/xxx`
