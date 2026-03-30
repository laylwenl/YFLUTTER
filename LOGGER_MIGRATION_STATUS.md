# 日志迁移状态

## 已完成 ✅
1. lib/app/core/utils/app_logger.dart - 创建AppLogger工具类
2. lib/app/services/audio_recorder_service.dart - 只保留错误日志
3. lib/app/services/enforcement_session_service.dart - 只保留错误日志  
4. lib/app/services/audio_player_service.dart - 只保留错误日志

## 待处理 (按优先级)
- lib/app/services/ 下的其他服务文件
- lib/app/modules/ 下的控制器文件
- lib/app/widgets/ 下的组件文件

## 修改原则
- 删除所有调试日志(print语句中的成功提示、步骤日志、分隔线等)
- 只保留错误日志,使用 AppLogger.e('错误信息', error: e, stackTrace: stackTrace)
- 必要时保留警告日志,使用 AppLogger.w('警告信息')
