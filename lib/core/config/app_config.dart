import 'package:hive/hive.dart';

/// 应用本地配置（Hive）。
///
/// 韧性约定：`initialize()` 在 `main()` 里于 `runApp` 前调用（生产环境永远就绪）。
/// 但在 headless / 测试环境没有插件，`_configBox` 可能未初始化。
/// 任何 getter 在未初始化时返回默认值、setter 静默忽略，绝不抛
/// `LateInitializationError`（否则 `AiPptDesktopApp` 一 build 就崩，60 秒上手直接落空）。
class AppConfig {
  static const String _configBoxName = 'app_config';
  static Box? _configBox;

  static Future<void> initialize() async {
    _configBox = await Hive.openBox(_configBoxName);
  }

  static bool get isReady => _configBox != null;

  // AI Model Configuration
  static String get aiModelPath =>
      _get<String>('ai_model_path', 'assets/models/');
  static set aiModelPath(String value) => _put('ai_model_path', value);

  // Template Configuration
  static String get templatePath =>
      _get<String>('template_path', 'assets/templates/');
  static set templatePath(String value) => _put('template_path', value);

  // User Preferences
  static String get userName => _get<String>('user_name', '');
  static set userName(String value) => _put('user_name', value);

  static String get companyName => _get<String>('company_name', '');
  static set companyName(String value) => _put('company_name', value);

  // Theme Configuration
  static bool get isDarkMode => _get<bool>('is_dark_mode', false);
  static set isDarkMode(bool value) => _put('is_dark_mode', value);

  // Language Configuration
  static String get language => _get<String>('language', 'zh');
  static set language(String value) => _put('language', value);

  static T _get<T>(String key, T defaultValue) {
    final box = _configBox;
    if (box == null) return defaultValue;
    return box.get(key, defaultValue: defaultValue);
  }

  static void _put(String key, Object? value) {
    final box = _configBox;
    if (box == null) return; // 未初始化：静默忽略，不崩溃
    box.put(key, value);
  }
}
