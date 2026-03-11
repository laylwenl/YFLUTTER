/// 头像工具类
class AvatarUtil {
  /// 解析头像URL
  ///
  /// 处理逻辑：
  /// - 如果 avatar 为空，返回 null（使用默认头像）
  /// - 如果是远程URL（http/https），直接返回
  /// - 如果是 data URL 或 blob URL，直接返回
  /// - 如果是 /static/ 开头的路径（旧路径），返回 null
  /// - 否则直接返回 avatar
  static String? resolveAvatar(String? avatar) {
    if (avatar == null || avatar.isEmpty) {
      return null;
    }

    final isRemote =
        avatar.startsWith('http://') || avatar.startsWith('https://');
    final isDataUrl = avatar.startsWith('data:');
    final isBlobUrl = avatar.startsWith('blob:');
    final isBadStatic = avatar.startsWith('/static/');

    if (isRemote || isDataUrl || isBlobUrl) {
      return avatar;
    }

    if (isBadStatic) {
      return null;
    }

    return avatar;
  }
}
