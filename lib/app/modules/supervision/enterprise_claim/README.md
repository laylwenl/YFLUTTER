<!--
 * @Author: 刘文龙
 * @Description: 注释
 * @Date: 2026-03-27 08:40:44
 * @LastEditors: 刘文龙
 * @LastEditTime: 2026-03-30 14:53:36
 * @FilePath: /food-app-flutter/lib/app/modules/supervision/enterprise_claim/README.md
-->
# 企业认领模块

## 模块说明
企业认领模块用于监管人员将企业认领到指定的组织机构，属于监管侧功能。

## 目录结构
```
enterprise_claim/
├── bindings/
│   └── enterprise_claim_binding.dart    # 依赖注入绑定
├── controllers/
│   └── enterprise_claim_controller.dart # 业务逻辑控制器
├── views/
│   └── enterprise_claim_view.dart       # 页面视图
└── README.md                            # 模块说明文档
```

## 功能特性
1. 选择组织机构（多级选择）
   - 使用通用选择器实现
   - 支持搜索功能
   - 显示完整的组织机构路径

2. 选择企业（多选）
   - 使用分页选择器实现
   - 支持搜索功能
   - 显示已选企业列表
   - 可移除已选企业

3. 提交认领
   - 验证必填项
   - 提交认领信息

## 数据模型
- `OrganizationModel`: 组织机构模型
  - 支持树形结构
  - 包含id、name、code、path等字段

## API接口
- `/system/organization/tree`: 获取组织机构树
- 企业列表接口: 复用企业档案的列表接口（不传enterpriseType参数）

## 路由配置
- 路由路径: `/supervision/enterprise-claim`
- 路由名称: `Routes.ENTERPRISE_CLAIM`

## 使用方式
在监管侧首页的"企业管理"模块中，点击"企业认领"即可进入。

## 待完善功能
- [ ] 对接企业认领提交接口
- [ ] 优化组织机构选择体验（考虑使用级联选择器）
