// 导航配置
const NAV_CONFIG = [
    {
        group: '开始',
        items: [
            { id: 'overview', label: '项目介绍', file: 'pages/overview.html' },
            { id: 'quickstart', label: '快速开始', file: 'pages/quickstart.html' },
            { id: 'structure', label: '目录结构', file: 'pages/structure.html' },
            { id: 'preview', label: '项目实时预览', file: 'pages/preview.html' }
        ]
    },
    {
        group: '核心架构',
        items: [
            { id: 'network', label: '网络层', file: 'pages/network.html' },
            { id: 'state', label: '状态管理', file: 'pages/state.html' },
            { id: 'router', label: '路由系统', file: 'pages/router.html' },
            { id: 'storage', label: '本地存储', file: 'pages/storage.html' },
            { id: 'theme', label: '主题系统', file: 'pages/theme.html' },
            { id: 'i18n', label: '国际化', file: 'pages/i18n.html' }
        ]
    },
    {
        group: '核心服务',
        items: [
            { id: 'logger', label: '日志服务', file: 'pages/logger.html' },
            { id: 'permission', label: '权限管理', file: 'pages/permission.html' },
            { id: 'config', label: '配置管理', file: 'pages/config.html' }
        ]
    },
    {
        group: '基础与布局',
        items: [
            { id: 'comp-overview', label: '组件概览', file: 'pages/components/overview.html' },
            { id: 'design-tokens', label: '设计令牌', file: 'pages/components/tokens.html' },
            { id: 'comp-button', label: 'YButton 按钮', file: 'pages/components/button.html' },
            { id: 'comp-icon', label: 'YIcon 图标', file: 'pages/components/icon.html' },
            { id: 'comp-text', label: 'YText 文本', file: 'pages/components/text.html' },
            { id: 'comp-space', label: 'YSpace 间距', file: 'pages/components/space.html' },
            { id: 'comp-divider', label: 'YDivider 分割线', file: 'pages/components/divider.html' },
            { id: 'comp-cell', label: 'YCell 单元格', file: 'pages/components/cell.html' },
            { id: 'comp-card', label: 'YCard 卡片', file: 'pages/components/card.html' },
            { id: 'comp-grid', label: 'YGrid 宫格', file: 'pages/components/grid.html' },
            { id: 'comp-collapse', label: 'YCollapse 折叠面板', file: 'pages/components/collapse.html' },
            { id: 'comp-link', label: 'YLink 链接', file: 'pages/components/link.html' },
            { id: 'comp-form', label: 'YForm 表单', file: 'pages/components/form.html' },
            { id: 'comp-swipe-cell', label: 'YSwipeCell 滑动单元格', file: 'pages/components/swipe_cell.html' },
            { id: 'comp-affix', label: 'YAffix 固钉', file: 'pages/components/affix.html' }
        ]
    },
    {
        group: '导航组件',
        items: [
            { id: 'comp-app-bar', label: 'YAppBar 导航栏', file: 'pages/components/app_bar.html' },
            { id: 'comp-tabbar', label: 'YTabbar 标签栏', file: 'pages/components/tabbar.html' },
            { id: 'comp-tabs', label: 'YTabs 标签页', file: 'pages/components/tabs.html' },
            { id: 'comp-drawer', label: 'YDrawer 抽屉', file: 'pages/components/drawer.html' },
            { id: 'comp-menu', label: 'YMenu 菜单导航', file: 'pages/components/menu.html' },
            { id: 'comp-steps', label: 'YSteps 步骤条', file: 'pages/components/steps.html' },
            { id: 'comp-breadcrumb', label: 'YBreadcrumb 面包屑', file: 'pages/components/breadcrumb.html' },
            { id: 'comp-pagination', label: 'YPagination 分页', file: 'pages/components/pagination.html' },
            { id: 'comp-backtop', label: 'YBacktop 回到顶部', file: 'pages/components/backtop.html' }
        ]
    },
    {
        group: '数据录入',
        items: [
            { id: 'comp-input', label: 'YInput 输入框', file: 'pages/components/input.html' },
            { id: 'comp-textarea', label: 'YTextarea 文本域', file: 'pages/components/textarea.html' },
            { id: 'comp-input-number', label: 'YInputNumber 数字输入', file: 'pages/components/input_number.html' },
            { id: 'comp-search-bar', label: 'YSearchBar 搜索框', file: 'pages/components/search_bar.html' },
            { id: 'comp-checkbox', label: 'YCheckbox 复选框', file: 'pages/components/checkbox.html' },
            { id: 'comp-radio', label: 'YRadio 单选框', file: 'pages/components/radio.html' },
            { id: 'comp-switch', label: 'YSwitch 开关', file: 'pages/components/switch.html' },
            { id: 'comp-select', label: 'YSelect 下拉选择', file: 'pages/components/select.html' },
            { id: 'comp-picker', label: 'YPicker 滚动选择', file: 'pages/components/picker.html' },
            { id: 'comp-date-picker', label: 'YDatePicker 日期选择', file: 'pages/components/date_picker.html' },
            { id: 'comp-calendar', label: 'YCalendarPicker 日历', file: 'pages/components/calendar.html' },
            { id: 'comp-stepper', label: 'YStepper 步进器', file: 'pages/components/stepper.html' },
            { id: 'comp-slider', label: 'YSlider 滑块', file: 'pages/components/slider.html' },
            { id: 'comp-rate', label: 'YRate 评分', file: 'pages/components/rate.html' },
            { id: 'comp-cascader', label: 'YCascader 级联选择', file: 'pages/components/cascader.html' }
        ]
    },
    {
        group: '数据展示',
        items: [
            { id: 'comp-avatar', label: 'YAvatar 头像', file: 'pages/components/avatar.html' },
            { id: 'comp-tag', label: 'YTag 标签', file: 'pages/components/tag.html' },
            { id: 'comp-badge', label: 'YBadge 徽标', file: 'pages/components/badge.html' },
            { id: 'comp-list', label: 'YListView 列表', file: 'pages/components/list.html' },
            { id: 'comp-image', label: 'YNetworkImage 网络图片', file: 'pages/components/network_image.html' },
            { id: 'comp-preview', label: 'YImagePreview 图片预览', file: 'pages/components/image_preview.html' },
            { id: 'comp-empty', label: 'YEmptyState 空状态', file: 'pages/components/empty_state.html' },
            { id: 'comp-skeleton', label: 'YSkeleton 骨架屏', file: 'pages/components/skeleton.html' },
            { id: 'comp-section-title', label: 'YSectionTitle 区块标题', file: 'pages/components/section_title.html' },
            { id: 'comp-charts', label: 'YCharts 图表', file: 'pages/components/charts.html' },
            { id: 'comp-tree', label: 'YTree 树形控件', file: 'pages/components/tree.html' },
            { id: 'comp-code', label: 'YCodeBlock 代码块', file: 'pages/components/code_block.html' }
        ]
    },
    {
        group: '反馈组件',
        items: [
            { id: 'comp-alert', label: 'YAlert 警告提示', file: 'pages/components/alert.html' },
            { id: 'comp-dialog', label: 'YDialog 对话框', file: 'pages/components/dialog.html' },
            { id: 'comp-result', label: 'YResult 结果页', file: 'pages/components/result.html' },
            { id: 'comp-action-sheet', label: 'YActionSheet 动作面板', file: 'pages/components/action_sheet.html' },
            { id: 'comp-toast', label: 'YToast 轻提示', file: 'pages/components/toast.html' },
            { id: 'comp-loading', label: 'YLoading 加载', file: 'pages/components/loading.html' },
            { id: 'comp-circular-loading', label: 'YCircularLoading 圆形加载', file: 'pages/components/circular_loading.html' },
            { id: 'comp-notification', label: 'YNotification 通知', file: 'pages/components/notification.html' },
            { id: 'comp-fab', label: 'YFab 悬浮按钮', file: 'pages/components/fab.html' }
        ]
    },
    {
        group: '开发指南',
        items: [
            { id: 'dev-guide', label: '开发规范', file: 'pages/dev-guide.html' },
            { id: 'best-practice', label: '最佳实践', file: 'pages/best-practice.html' }
        ]
    },
    {
        group: '插件配置',
        items: [
            { id: 'plugins', label: '插件列表', file: 'pages/plugins.html' },
            { id: 'build-runner', label: '代码生成', file: 'pages/build-runner.html' }
        ]
    }
];
