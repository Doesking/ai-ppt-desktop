import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ai_ppt_desktop/presentation/pages/main_app_page.dart';
import 'package:ai_ppt_desktop/generated/app_localizations.dart';

/// 语音 / 视频转 PPT 接线回归测试。
///
/// 验证「60 秒上手」的入口真实存在：导航切到语音 / 视频页后，
/// 出现的是能点、有明确文案的真实按钮，而不是 TODO 空壳。
///
/// 说明：不点击「开始录音 / 导入音频 / 导入视频」——它们的下一步会调
/// 系统权限弹窗或文件选择器，这两个通道**必须**等用户操作，
/// 不能为了测试加超时（否则真实流程会被打断）。
void main() {
  Future<void> openMainPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('zh'),
        home: ProviderScope(child: MainAppPage())),
    );
    // 覆盖 _initializeServices 里 1.5s 的插件初始化超时兜底
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 800));
  }

  testWidgets('语音页有真实的录音 / 导入入口，且默认都是可点的', (tester) async {
    await openMainPage(tester);
    await tester.tap(find.text('Voice'));
    await tester.pump();

    expect(find.text('开始录音'), findsOneWidget);
    expect(find.text('导入音频'), findsOneWidget);

    final startButton = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(startButton.onPressed, isNotNull,
        reason: '录音按钮必须可点，不能是占位空壳');
  });

  testWidgets('视频页有真实的导入入口，且可点', (tester) async {
    await openMainPage(tester);
    await tester.tap(find.text('Video'));
    await tester.pump();

    expect(find.text('导入视频'), findsOneWidget);
    final importButton = tester.widget<OutlinedButton>(find.byType(OutlinedButton));
    expect(importButton.onPressed, isNotNull,
        reason: '导入视频按钮必须可点，不能是占位空壳');
  });
}
