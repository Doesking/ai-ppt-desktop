import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';

/// 应用语言状态（默认 zh-CN），持久化到 AppConfig（Hive）。
class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() => _fromCode(AppConfig.language);

  Locale _fromCode(String code) {
    switch (code) {
      case 'zh':
        return const Locale('zh');
      case 'en':
      default:
        return const Locale('en');
    }
  }

  /// 切换语言（'zh' 或 'en'），立即生效并记住选择。
  void setLanguage(String code) {
    AppConfig.language = code;
    state = _fromCode(code);
  }
}

final localeProvider =
    NotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);
