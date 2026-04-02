import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/index.dart';
import 'component_detail_view.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return YScaffold(
      appBar: const YAppBar(
        title: 'YFlutter 设计系统',
        centerTitle: false,
        showLeading: false,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _buildDashboard(),
          const SizedBox(height: 12),
          _buildCategory(context, '通用组件', [
            _ComponentItem('Button', '按钮', Icons.smart_button, 'YButton'),
            _ComponentItem('Icon', '图标', Icons.face, 'YIcon'),
            _ComponentItem('Link', '链接', Icons.link, 'YLink'),
            _ComponentItem('Text', '文本', Icons.text_fields, 'YText'),
            _ComponentItem('Space', '间距', Icons.space_bar, 'YSpace'),
          ]),
          _buildCategory(context, '布局组件', [
            _ComponentItem('Divider', '分割线', Icons.horizontal_rule, 'YDivider'),
            _ComponentItem('Cell', '单元格', Icons.list, 'YCell'),
            _ComponentItem('Card', '卡片', Icons.dashboard_customize, 'YCard'),
            _ComponentItem('Grid', '网格', Icons.grid_view, 'YGrid'),
            _ComponentItem('Affix', '固钉', Icons.pin_drop, 'YAffix'),
            _ComponentItem('Section', '标题', Icons.short_text, 'YSectionTitle'),
          ]),
          _buildCategory(context, '导航组件', [
            _ComponentItem('AppBar', '导航栏', Icons.view_headline, 'YAppBar'),
            _ComponentItem('TabBar', '标签栏', Icons.tab, 'YTabBar'),
            _ComponentItem('Tabs', '标签页', Icons.tab_unselected, 'YTabs'),
            _ComponentItem('Drawer', '抽屉', Icons.menu_open, 'YDrawer'),
            _ComponentItem('Steps', '步骤条', Icons.linear_scale, 'YSteps'),
            _ComponentItem('Breadcrumb', '面包屑', Icons.more_horiz, 'YBreadcrumb'),
            _ComponentItem('Pagination', '分页', Icons.pages, 'YPagination'),
            _ComponentItem('BackTop', '回到顶部', Icons.vertical_align_top, 'YBackTop'),
            _ComponentItem('Menu', '菜单', Icons.menu, 'YMenu'),
          ]),
          _buildCategory(context, '数据录入', [
            _ComponentItem('Input', '输入框', Icons.edit_note, 'YInput'),
            _ComponentItem('Textarea', '文本域', Icons.notes, 'YTextarea'),
            _ComponentItem('InputNumber', '数字输入', Icons.keyboard_alt_outlined, 'YInputNumber'),
            _ComponentItem('Stepper', '步进器', Icons.add_circle_outline, 'YStepper'),
            _ComponentItem('Search', '搜索', Icons.search, 'YSearchBar'),
            _ComponentItem('Switch', '开关', Icons.toggle_on, 'YSwitch'),
            _ComponentItem('Slider', '滑块', Icons.tune, 'YSlider'),
            _ComponentItem('Rate', '评分', Icons.star_border, 'YRate'),
            _ComponentItem('Checkbox', '复选框', Icons.check_box_outline_blank, 'YCheckbox'),
            _ComponentItem('Radio', '单选框', Icons.radio_button_unchecked, 'YRadio'),
            _ComponentItem('Select', '下拉选择', Icons.arrow_drop_down_circle, 'YSelect'),
            _ComponentItem('Picker', '选择器', Icons.unfold_more, 'YPicker'),
            _ComponentItem('DatePicker', '日期选择', Icons.calendar_today, 'YDatePicker'),
            _ComponentItem('Form', '表单', Icons.assignment, 'YForm'),
          ]),
          _buildCategory(context, '反馈组件', [
            _ComponentItem('Toast', '轻提示', Icons.info_outline, 'YToast'),
            _ComponentItem('Loading', '加载动画', Icons.hourglass_empty, 'YLoading'),
            _ComponentItem('Dialog', '对话框', Icons.chat_bubble_outline, 'YDialog'),
            _ComponentItem('Popup', '弹出层', Icons.open_in_browser, 'YPopup'),
            _ComponentItem('Alert', '警告横幅', Icons.warning_amber, 'YAlert'),
            _ComponentItem('Notification', '通知', Icons.notifications_none, 'YNotification'),
            _ComponentItem('Result', '结果页', Icons.check_circle_outline, 'YResult'),
            _ComponentItem('Skeleton', '骨架屏', Icons.view_quilt, 'YSkeleton'),
          ]),
          _buildCategory(context, '展示组件', [
            _ComponentItem('Tag', '标签', Icons.label_outline, 'YTag'),
            _ComponentItem('Badge', '徽标', Icons.mark_chat_unread, 'YBadge'),
            _ComponentItem('Avatar', '头像', Icons.account_circle, 'YAvatar'),
            _ComponentItem('Empty', '空状态', Icons.inbox, 'YEmptyState'),
            _ComponentItem('Image', '网络图片', Icons.image, 'YNetworkImage'),
            _ComponentItem('ImagePreview', '图片预览', Icons.zoom_in_rounded, 'YImagePreview'),
            _ComponentItem('Gallery', '相册预览', Icons.collections, 'YGalleryPreview'),
            _ComponentItem('ListView', '长列表', Icons.view_list, 'YListView'),
            _ComponentItem('Tree', '树形控件', Icons.account_tree_outlined, 'YTree'),
            _ComponentItem('SwipeCell', '侧滑操作', Icons.swipe, 'YSwipeCell'),
            _ComponentItem('Charts', '图表', Icons.analytics_outlined, 'YCharts'),
          ]),
          const SizedBox(height: 60),
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0052D9), Color(0xFF00A870)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0052D9).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'YFlutter Component Library',
            style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 1.2),
          ),
          const SizedBox(height: 12),
          Text(
            '极致的 Flutter UI 体验，内置 55+ 工业级组件。',
            style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _buildBadge('v1.0.0 Stable'),
              const SizedBox(width: 12),
              _buildBadge('Material 3'),
              const Spacer(),
              const Icon(Icons.auto_awesome, color: Colors.white70, size: 20),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildCategory(BuildContext context, String title, List<_ComponentItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
          child: Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF333333)),
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 0.85,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ComponentDetailView(componentName: item.route),
                  ),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFF0F0F0)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F7FA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(item.icon, color: const Color(0xFF0052D9), size: 24),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      item.label,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF333333)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.name,
                      style: const TextStyle(fontSize: 10, color: Color(0xFF999999)),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ComponentItem {
  final String name;
  final String label;
  final IconData icon;
  final String route;

  _ComponentItem(this.name, this.label, this.icon, this.route);
}
