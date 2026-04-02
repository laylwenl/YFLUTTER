import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:y_flutter/app/widgets/index.dart';

import 'showcases/y_action_sheet_showcase.dart';
import 'showcases/y_affix_showcase.dart';
import 'showcases/y_alert_showcase.dart';
import 'showcases/y_app_bar_showcase.dart';
import 'showcases/y_avatar_showcase.dart';
import 'showcases/y_backtop_showcase.dart';
import 'showcases/y_badge_showcase.dart';
import 'showcases/y_breadcrumb_showcase.dart';
import 'showcases/y_button_showcase.dart';
import 'showcases/y_calendar_showcase.dart';
import 'showcases/y_card_showcase.dart';
import 'showcases/y_cascader_showcase.dart';
import 'showcases/y_cell_showcase.dart';
import 'showcases/y_chart_showcase.dart';
import 'showcases/y_checkbox_showcase.dart';
import 'showcases/y_circular_loading_showcase.dart';
import 'showcases/y_collapse_showcase.dart';
import 'showcases/y_date_picker_showcase.dart';
import 'showcases/y_dialog_showcase.dart';
import 'showcases/y_divider_showcase.dart';
import 'showcases/y_drawer_showcase.dart';
import 'showcases/y_empty_state_showcase.dart';
import 'showcases/y_fab_showcase.dart';
import 'showcases/y_form_showcase.dart';
import 'showcases/y_gallery_showcase.dart';
import 'showcases/y_grid_showcase.dart';
import 'showcases/y_icon_showcase.dart';
import 'showcases/y_image_preview_showcase.dart';
import 'showcases/y_input_number_showcase.dart';
import 'showcases/y_input_showcase.dart';
import 'showcases/y_link_showcase.dart';
import 'showcases/y_list_view_showcase.dart';
import 'showcases/y_loading_showcase.dart';
import 'showcases/y_menu_showcase.dart';
import 'showcases/y_network_image_showcase.dart';
import 'showcases/y_notification_showcase.dart';
import 'showcases/y_pagination_showcase.dart';
import 'showcases/y_picker_showcase.dart';
import 'showcases/y_popup_menu_showcase.dart';
import 'showcases/y_popup_showcase.dart';
import 'showcases/y_radio_showcase.dart';
import 'showcases/y_rate_showcase.dart';
import 'showcases/y_result_showcase.dart';
import 'showcases/y_search_bar_showcase.dart';
import 'showcases/y_section_title_showcase.dart';
import 'showcases/y_select_showcase.dart';
import 'showcases/y_skeleton_showcase.dart';
import 'showcases/y_slider_showcase.dart';
import 'showcases/y_space_showcase.dart';
import 'showcases/y_stepper_showcase.dart';
import 'showcases/y_steps_showcase.dart';
import 'showcases/y_swipe_cell_showcase.dart';
import 'showcases/y_switch_showcase.dart';
import 'showcases/y_tabbar_showcase.dart';
import 'showcases/y_tabs_showcase.dart';
import 'showcases/y_tag_showcase.dart';
import 'showcases/y_text_showcase.dart';
import 'showcases/y_textarea_showcase.dart';
import 'showcases/y_toast_showcase.dart';
import 'showcases/y_tree_showcase.dart';
import '../models/component_metadata.dart';

/// 组件详情容器页面
/// 根据组件名称分发到对应的独立 Showcase 文件
class ComponentDetailView extends StatefulWidget {
  const ComponentDetailView({required this.componentName, super.key});

  final String componentName;

  @override
  State<ComponentDetailView> createState() => _ComponentDetailViewState();
}

class _ComponentDetailViewState extends State<ComponentDetailView> {
  String _componentDescription = '';

  @override
  void initState() {
    super.initState();
    _loadComponentDescription();
  }

  Future<void> _loadComponentDescription() async {
    // 该方法已保留用于后向兼容，主要逻辑已迁移至 ComponentMetadata
  }

  @override
  Widget build(BuildContext context) {
    return YScaffold(
      appBar: YAppBar(
        title: widget.componentName,
        showLeading: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildIntro(),
            const SizedBox(height: 12),
            _buildDemos(context),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _buildIntro() {
    final metadata = ComponentMetadata.get(widget.componentName);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          metadata.title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Text(
          metadata.description,
          style: TextStyle(fontSize: 14, color: Colors.black.withValues(alpha: 0.6), height: 1.6),
        ),
      ],
    );
  }

  Widget _buildDemos(BuildContext context) {
    switch (widget.componentName) {
      // ─── 通用基础 ─────────────────────────────────────────────────────────
      case 'YButton':
        return const YButtonShowcase();
      case 'YIcon':
        return const YIconShowcase();
      case 'YLink':
        return const YLinkShowcase();
      case 'YText':
        return const YTextShowcase();
      case 'YSpace':
        return const YSpaceShowcase();

      // ─── 布局组件 ─────────────────────────────────────────────────────────
      case 'YDivider':
        return const YDividerShowcase();
      case 'YCell':
        return const YCellShowcase();
      case 'YCard':
        return const YCardShowcase();
      case 'YSectionTitle':
        return const YSectionTitleShowcase();
      case 'YGrid':
        return const YGridShowcase();
      case 'YAffix':
        return const YAffixShowcase();
      case 'YCollapse':
        return const YCollapseShowcase();

      // ─── 导航组件 ─────────────────────────────────────────────────────────
      case 'YAppBar':
        return const YAppBarShowcase();
      case 'YTabBar':
        return const YTabbarShowcase();
      case 'YTabs':
        return const YTabsShowcase();
      case 'YSteps':
        return const YStepsShowcase();
      case 'YBreadcrumb':
        return const YBreadcrumbShowcase();
      case 'YPagination':
        return const YPaginationShowcase();
      case 'YBackTop':
      case 'YBacktop':
        return const YBackTopShowcase();
      case 'YDrawer':
        return const YDrawerShowcase();
      case 'YMenu':
        return const YMenuShowcase();
      case 'YPopupMenu':
        return const YPopupMenuShowcase();

      // ─── 数据录入 ─────────────────────────────────────────────────────────
      case 'YInput':
        return const YInputShowcase();
      case 'YTextarea':
        return const YTextareaShowcase();
      case 'YForm':
        return const YFormShowcase();
      case 'YInputNumber':
        return const YInputNumberShowcase();
      case 'YStepper':
        return const YStepperShowcase();
      case 'YSwitch':
        return const YSwitchShowcase();
      case 'YCheckbox':
        return const YCheckboxShowcase();
      case 'YRadio':
        return const YRadioShowcase();
      case 'YRate':
        return const YRateShowcase();
      case 'YSearchBar':
        return const YSearchBarShowcase();
      case 'YSlider':
        return const YSliderShowcase();
      case 'YSelect':
        return const YSelectShowcase();
      case 'YPicker':
        return const YPickerShowcase();
      case 'YDatePicker':
        return const YDatePickerShowcase();
      case 'YCalendarPicker':
        return const YCalendarShowcase();
      case 'YCascader':
        return const YCascaderShowcase();

      // ─── 反馈组件 ─────────────────────────────────────────────────────────
      case 'YToast':
        return const YToastShowcase();
      case 'YLoading':
        return const YLoadingShowcase();
      case 'YDialog':
        return const YDialogShowcase();
      case 'YActionSheet':
        return const YActionSheetShowcase();
      case 'YPopup':
        return const YPopupShowcase();
      case 'YAlert':
        return const YAlertShowcase();
      case 'YNotification':
        return const YNotificationShowcase();
      case 'YFab':
        return const YFabShowcase();
      case 'YResult':
        return const YResultShowcase();
      case 'YSkeleton':
        return const YSkeletonShowcase();

      // ─── 展示组件 ─────────────────────────────────────────────────────────
      case 'YTag':
        return const YTagShowcase();
      case 'YBadge':
        return const YBadgeShowcase();
      case 'YAvatar':
        return const YAvatarShowcase();
      case 'YEmptyState':
        return const YEmptyStateShowcase();
      case 'YNetworkImage':
        return const YNetworkImageShowcase();
      case 'YImagePreview':
        return const YImagePreviewShowcase();
      case 'YGalleryPreview':
        return const YGalleryPreviewShowcase();
      case 'YListView':
        return const YListViewShowcase();
      case 'YSwipeCell':
        return const YSwipeCellShowcase();
      case 'YCircularLoading':
        return const YCircularLoadingShowcase();
      case 'YTree':
        return const YTreeShowcase();

      // ─── 互动/图表 ────────────────────────────────────────────────────────
      case 'YCharts':
      case 'YLineChart':
      case 'YBarChart':
      case 'YPieChart':
        return const YChartsShowcase();

      // ─── 默认 ─────────────────────────────────────────────────────────────
      default:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              Icon(Icons.construction_rounded, size: 48, color: Colors.grey.withValues(alpha: 0.5)),
              const SizedBox(height: 16),
              Text(
                '${widget.componentName} 演示正在完善中...',
                style: TextStyle(color: Colors.grey.withValues(alpha: 0.8), fontSize: 14),
              ),
              const SizedBox(height: 40),
            ],
          ),
        );
    }
  }
}
