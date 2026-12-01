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
    // 构建根应用（包裹 ProviderScope，与 main.dart 一致）
    await tester.pumpWidget(
      const ProviderScope(
        child: AiPptDesktopApp(),
      ),
    );
    // 固定 pump 几帧，让首屏完成布局，避免 pumpAndSettle 因持续动画超时。
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    // 应用应正常构建：MaterialApp 存在
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
