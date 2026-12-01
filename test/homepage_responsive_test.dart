import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ai_ppt_desktop/presentation/pages/home_page.dart';
import 'package:ai_ppt_desktop/generated/app_localizations.dart';

/// 响应式回归：桌面窗口被拖窄 / 拖短时，首页不许布局溢出。
///
/// 违反的方案红线（§3.3）：
/// - 「响应式：桌面 ≥1024px 多栏，窄窗口必须容错」
/// - 「不许 RenderFlex overflowed」（黄色溢出条纹对使用者是明显的 bug）
///
/// 注意：不显式设 devicePixelRatio 时 flutter_test 默认 3.0，
/// physicalSize 会被压成 1/3 的逻辑尺寸，溢出结果不可信。
void main() {
  /// 桌面窗口可能落到的尺寸：从常见默认到被拖得相当窄 / 矮。
  const sizes = [
    Size(1200, 800), // 默认
    Size(1024, 768), // 方案里的最小桌面宽
    Size(900, 640),
    Size(768, 700), // 768px 断点
    Size(700, 600),
    Size(640, 520),
  ];

  for (final size in sizes) {
    testWidgets('首页在 ${size.width}x${size.height} 窗口下不溢出', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ProviderScope(child: HomePage()),),
      );
      // 溢出异常会在布局阶段抛出，直接让测试失败 —— 这里不需要额外 expect。
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull,
          reason: '${size.width}x${size.height} 窗口下首页出现布局溢出异常');
    });
  }
}
