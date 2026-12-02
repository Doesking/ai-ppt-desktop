import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ai_ppt_desktop/presentation/pages/main_app_page.dart';
import 'package:ai_ppt_desktop/generated/app_localizations.dart';

/// 回归测试：服务初始化失败时首页必须优雅降级，不能永久卡在加载屏。
///
/// 违反的方案红线：
/// - 「60 秒上手」：新用户打开要看到可操作的界面
/// - 「不许无限转圈」：加载 / 错误状态必须有文案与下一步
void main() {
  testWidgets('服务初始化失败时仍渲染主界面，不永久卡加载屏', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ProviderScope(child: MainAppPage()),),
    );
    // 给初始化流程（含必然失败的插件调用）足够时间走完
    // 覆盖 _initializeServices 里 1.5s 的插件初始化超时兜底
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 800));

    // 加载屏的专属文案不应再出现 —— 说明没有永久卡在 loading
    expect(
      find.text('Initializing services...'),
      findsNothing,
      reason: '服务初始化失败后不应永久停留在加载屏（违反「不许无限转圈」）',
    );

    // 主界面导航栏必须已渲染（首页里也有同名文案，故用 findsWidgets）
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Brands'), findsWidgets);
  });

  testWidgets('初始化失败后 dispose 不抛 LateInitializationError', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ProviderScope(child: MainAppPage()),),
    );
    // 覆盖 _initializeServices 里 1.5s 的插件初始化超时兜底
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 800));

    // 卸载组件树，触发 dispose()
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });
}
