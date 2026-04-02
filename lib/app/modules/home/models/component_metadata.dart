class ComponentMetadata {
  final String title;
  final String description;
  final List<String> tips;

  const ComponentMetadata({
    required this.title,
    required this.description,
    this.tips = const [],
  });

  static const Map<String, ComponentMetadata> _data = {
    'YButton': ComponentMetadata(
      title: '🔘 YButton 按钮',
      description: '按钮用于触发特定操作。支持多种类型（主要、成功、警告、危险）、尺寸（大、中、小）以及禁用、加载等交互状态。',
      tips: ['主要操作建议使用 Primary 类型', '加载中状态会自动禁用点击'],
    ),
    'YIcon': ComponentMetadata(
      title: '🎨 YIcon 图标',
      description: '设计系统内置的一套矢量图标。支持自定义颜色、大小，并针对多端显示进行了清晰度优化。',
      tips: ['支持 ColorFilter 染色', '建议使用标准的 24px/20px/16px 尺寸'],
    ),
    'YCard': ComponentMetadata(
      title: '📦 YCard 卡片',
      description: '通用的内容容器。支持设置标题、页脚、圆角、阴影以及边框。是构建仪表盘及列表项的首选组件。',
      tips: ['可通过 shadowSize 调整投影深度', '支持点击波纹效果'],
    ),
    'YInput': ComponentMetadata(
      title: '⌨️ YInput 输入框',
      description: '基础表单输入组件。支持前置/后置图标、清空按钮、字数统计以及多种验证反馈状态。',
      tips: ['长文本建议改用 YTextarea', '支持键盘类型自动匹配'],
    ),
    'YSwitch': ComponentMetadata(
      title: '🔘 YSwitch 开关',
      description: '在两种相反状态之间进行切换。支持自定义尺寸及开启/关闭时的颜色，触感反馈灵敏。',
      tips: ['状态改变会触发生物背光反馈(震动)', '支持 Loading 异步切换模式'],
    ),
    'YAppBar': ComponentMetadata(
      title: '🔝 YAppBar 导航栏',
      description: '页面顶部的通用导航组件。支持沉浸式背景、大标题模式、自动计算状态栏高度以及灵活的操作区配置。',
      tips: ['首页通常需要设置 showLeading: false', '支持 GlassEffect 毛玻璃效果'],
    ),
    'YToast': ComponentMetadata(
      title: '💬 YToast 轻提示',
      description: '浮于页面之上的简短提示信息。支持成功、失败、加载等多种语义化模式，非阻塞式交互。',
      tips: ['建议提示文字控制在 10 字以内', '可以通过 context 控制全局或局部显示'],
    ),
    'YDialog': ComponentMetadata(
      title: '🖼️ YDialog 对话框',
      description: '模态确认窗口。用于承载需要用户确认的重要操作，支持标题图片、内容模板以及横向/纵向按钮排列。',
      tips: ['支持 barrierDismissible 配置点击空白关闭', '建议核心操作使用 Primary 按钮'],
    ),
  };

  static ComponentMetadata get(String name) {
    return _data[name] ??
        const ComponentMetadata(
          title: '🧩 核心组件',
          description: '这是 YFlutter 基础库中的核心组件之一。通过下面的多个示例，您可以了解该组件的不同配置方式及视觉表现。',
        );
  }
}
