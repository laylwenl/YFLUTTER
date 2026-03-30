import 'package:flutter/material.dart';

/// 安全区域 Scaffold
/// 
/// 自动处理顶部刘海和底部导航栏的安全区域
/// 解决内容被遮挡的问题
class SafeScaffold extends StatelessWidget {

  const SafeScaffold({
    super.key,
    this.appBar,
    this.body,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.bottomNavigationBar,
    this.drawer,
    this.endDrawer,
    this.backgroundColor,
    this.resizeToAvoidBottomInset = true,
    this.extendBody = false,
    this.extendBodyBehindAppBar = false,
    this.useSafeArea = true,
    this.safeAreaTop = true,
    this.safeAreaBottom = true,
  });
  final PreferredSizeWidget? appBar;
  final Widget? body;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final Widget? bottomNavigationBar;
  final Widget? drawer;
  final Widget? endDrawer;
  final Color? backgroundColor;
  final bool resizeToAvoidBottomInset;
  final bool extendBody;
  final bool extendBodyBehindAppBar;
  
  /// 是否使用 SafeArea（默认 true）
  final bool useSafeArea;
  
  /// 顶部是否使用安全区域（默认 true）
  final bool safeAreaTop;
  
  /// 底部是否使用安全区域（默认 true）
  final bool safeAreaBottom;

  @override
  Widget build(BuildContext context) {
    Widget? bodyWidget = body;
    
    // 如果需要使用安全区域，包装 body
    if (useSafeArea && bodyWidget != null) {
      bodyWidget = SafeArea(
        top: safeAreaTop,
        bottom: safeAreaBottom,
        child: bodyWidget,
      );
    }
    
    return Scaffold(
      appBar: appBar,
      body: bodyWidget,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      bottomNavigationBar: bottomNavigationBar,
      drawer: drawer,
      endDrawer: endDrawer,
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      extendBody: extendBody,
      extendBodyBehindAppBar: extendBodyBehindAppBar,
    );
  }
}
