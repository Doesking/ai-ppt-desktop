// AI PPT Desktop 冒烟测试
//
// 验证根组件能正常构建并渲染，不抛异常。
// 覆盖验收项：main 分支可运行（首屏能渲染）。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ai_ppt_desktop/app.dart';

void main() {
  testWidgets('应用根组件渲染冒烟测试', (WidgetTester tester) async {
    // 桌面应用真实窗口尺寸。不显式设 devicePixelRatio 的话 flutter_test 默认 3.0，
    // 逻辑视口会被压缩到 267×200，任何页面都会 overflow，测不出真实情况。
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    // 构建根应用（包裹 ProviderScope，与 main.dart 一致）
    await tester.pumpWidget(
      const ProviderScope(
        child: AiPptDesktopApp(),
      ),
    );
    // 固定 pump 几帧，让首屏完成布局，避免 pumpAndSettle 因持续动画超时。
    // 总时长需超过 MainAppPage 里 1.5s 的服务初始化超时兜底，否则那个 Timer
    // 在测试结束时仍然 pending，flutter_test 会报 "A Timer is still pending"。
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 800));

    // 应用应正常构建：MaterialApp 存在
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
