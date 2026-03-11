# 证件上传组件更新说明

## 更新内容

已将证件上传组件的样式和交互逻辑与 uni 项目保持一致。

## 主要改进

### 1. 图片来源选择
- **点击虚线边框**：弹出底部选择器
- **选择器选项**：
  - 从相册选择（相册图标）
  - 拍照（相机图标）
  - 取消（关闭图标）
- **交互流程**：
  1. 点击虚线边框
  2. 弹出选择器
  3. 选择图片来源
  4. 选择/拍摄图片
  5. 上传并 OCR 识别

### 2. 虚线边框
- **实现方式**：使用 CustomPainter 绘制虚线边框
- **样式参数**：
  - 颜色：#D9D9D9
  - 线宽：1px
  - 虚线长度：5px
  - 虚线间距：3px
- **状态变化**：
  - 未上传：虚线边框
  - 上传中：蓝色实线边框
  - 已上传：灰色实线边框

### 3. 布局调整
### 3. 布局调整
- **之前**：使用 Wrap 布局，证件卡片横向排列，每行 2 个
- **现在**：使用 Column 布局，证件卡片纵向排列，每个占满宽度
- **原因**：与 uni 项目保持一致，提供更好的视觉体验

### 4. 图片预览和删除
- **半透明遮罩**：图片上传后显示半透明黑色遮罩（透明度 0.5）
- **操作按钮**：
  - 预览按钮（眼睛图标）：点击预览图片
  - 删除按钮（垃圾桶图标）：点击删除证件
- **按钮样式**：白色图标，24px 大小，带内边距
- **布局**：两个按钮水平居中排列，间距 16px

### 5. 上传占位符
- **边框样式**：
  - 未上传：虚线边框，颜色 #D9D9D9
  - 上传中：实线边框，颜色 #3C9CFF（蓝色）
  - 已上传：实线边框，颜色 #E8E8E8
- **提示文字**：
  - 主文字："点击上传[证件名称]"，14px，颜色 #666666
  - 副文字："支持 jpg、png 格式"，12px，颜色 #999999
- **图标**：加号图标，48px，颜色 #D9D9D9

### 6. 证件标题
- **位置**：在上传区域上方
- **样式**：14px，字重 500，颜色 #262626
- **间距**：标题与上传区域间距 8px

### 7. 删除逻辑
```dart
void _removeImage(String certType) {
  uploadedImages.remove(certType);
  certificateData.remove(certType);
  _emitUpdate();
  BrnToast.show('已删除', Get.context!);
}
```

## 样式规范

### 颜色
- 主文字：#262626
- 次要文字：#666666
- 提示文字：#999999
- 边框（默认）：#D9D9D9
- 边框（已上传）：#E8E8E8
- 边框（上传中）：#3C9CFF
- 遮罩背景：rgba(0, 0, 0, 0.5)
- 按钮图标：#FFFFFF

### 尺寸
- 上传区域高度：150px
- 圆角：8px（AppConstants.radiusSmall）
- 图标大小：
  - 加号：48px
  - 操作按钮：24px
- 字体大小：
  - 标题：14px
  - 主文字：14px
  - 副文字：12px

### 间距
- 证件卡片间距：12px（AppConstants.spacingMedium）
- 标题与上传区域：8px（AppConstants.spacingSmall）
- 操作按钮间距：16px（AppConstants.spacingLarge）
- 内边距：16px（AppConstants.spacingLarge）

## 使用示例

```dart
SupplierCertificateUpload(
  key: controller.certificateUploadKey,
  certificates: controller.certificates.toList(),
  onChanged: controller.onCertificatesChanged,
  onOcrResult: controller.handleOcrResult,
)
```

## 支持的证件类型

1. 营业执照（business-license）
2. 食品经营许可证（food-business-license）
3. 食品生产许可证（food-production-license）
4. 食品生产经营登记证（food-registration-certificate）
5. 食品小摊点备案卡（food-stall-registration-card）
6. 清真食品准营证（halal-food-license）

## 交互流程

1. **选择图片来源**：
   - 点击虚线边框
   - 弹出底部选择器
   - 选择"从相册选择"或"拍照"

2. **上传**：选择图片 → 上传并 OCR 识别 → 显示图片和遮罩

3. **预览**：点击预览按钮 → 全屏查看图片

4. **删除**：点击删除按钮 → 显示"已删除"提示 → 显示占位符

5. **OCR 回填**：上传成功后自动回填表单字段（供应商名称、信用代码等）
