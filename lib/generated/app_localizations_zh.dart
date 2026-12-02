// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'AI PPT Desktop';

  @override
  String get appTagline => '语音 / 视频一键转 PPT 的跨平台桌面应用';

  @override
  String get navHome => '首页';

  @override
  String get navEditor => '编辑器';

  @override
  String get navVoice => '语音';

  @override
  String get navVideo => '视频';

  @override
  String get navCollaborate => '协作';

  @override
  String get navBrands => '品牌';

  @override
  String get navSettings => '设置';

  @override
  String get commonCancel => '取消';

  @override
  String get commonClose => '关闭';

  @override
  String get commonRetry => '重试';

  @override
  String get commonConfirm => '确认';

  @override
  String get langEn => 'English';

  @override
  String get langZh => '中文';

  @override
  String get langJa => '日本語';

  @override
  String get langKo => '한국어';

  @override
  String get loadingInitializing => '正在初始化服务…';

  @override
  String get errorInitFailed => '应用初始化失败';

  @override
  String get errorServiceInitFailed => '服务初始化失败';

  @override
  String get voiceTitle => '语音转 PPT';

  @override
  String get voiceSubtitle => '录制音频或导入音频文件来生成演示文稿';

  @override
  String get voiceStartRecording => '开始录音';

  @override
  String get voiceImportAudio => '导入音频';

  @override
  String get videoTitle => '视频转 PPT';

  @override
  String get videoSubtitle => '导入视频文件以提取内容并生成演示文稿';

  @override
  String get videoImportVideo => '导入视频';

  @override
  String get msgVoiceStarted => '录音已开始';

  @override
  String get msgAudioNotImplemented => '音频导入尚未实现';

  @override
  String get msgVideoNotImplemented => '视频导入尚未实现';

  @override
  String get voiceStopRecording => '停止录音';

  @override
  String get msgGenerating => '正在生成演示文稿，请稍候…';

  @override
  String get errRecorderNotReady => '录音服务未就绪，请重启应用后再试';

  @override
  String get errNoAudioAfterStop => '录音已停止，但没有拿到音频文件';

  @override
  String get errNoMicPermission => '没有麦克风权限，无法录音';

  @override
  String errStartRecordingFailed(String e) {
    return '无法开始录音：$e';
  }

  @override
  String get msgRecordingHint => '正在录音，再次点击「停止录音」并生成 PPT';

  @override
  String get errVideoServiceNotReady => '视频处理服务未就绪，请重启应用后再试';

  @override
  String errVideoToPptFailed(String e) {
    return '视频转 PPT 失败：$e';
  }

  @override
  String get errAudioServiceNotReady => '语音处理服务未就绪，请重启应用后再试';

  @override
  String errAudioToPptFailed(String e) {
    return '音频转 PPT 失败：$e';
  }

  @override
  String msgGenerated(String outputPath, int seconds) {
    return '已生成：$outputPath（用时 $seconds 秒）';
  }

  @override
  String get errGenerationFailed => '生成失败：处理器返回失败';

  @override
  String errFilePickerFailed(String e) {
    return '无法打开文件选择器：$e';
  }

  @override
  String get homeWelcome => '欢迎使用 AI PPT Desktop';

  @override
  String get homeSubtitle => '借助 AI 打造专业演示文稿';

  @override
  String get homeCreateNew => '新建演示文稿';

  @override
  String get homeCreateNewDesc => '从空白画布开始制作';

  @override
  String get homeOpenExisting => '打开已有';

  @override
  String get homeOpenSample => '打开示例';

  @override
  String get homeOpenSampleDesc => '打开内置示例快速体验';

  @override
  String get homeVoiceToPpt => '语音转 PPT';

  @override
  String get homeVoiceToPptDesc => '从录音生成演示文稿';

  @override
  String get homeVideoToPpt => '视频转 PPT';

  @override
  String get homeVideoToPptDesc => '从视频文件提取内容';

  @override
  String get homeCollaborate => '协作';

  @override
  String get homeCollaborateDesc => '实时协作';

  @override
  String get homeSettings => '设置';

  @override
  String get homeBrandManagement => '品牌管理';

  @override
  String get homeHelp => '帮助';

  @override
  String get homeCloseConfirm => '确定要关闭吗？';

  @override
  String get homeCloseConfirmDesc => '未保存的更改将丢失。';

  @override
  String get homeDemoTitle => '示例演示文稿';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsUserProfile => '用户资料';

  @override
  String get settingsUserName => '用户名';

  @override
  String get settingsCompanyName => '公司名称';

  @override
  String get settingsAppearance => '外观';

  @override
  String get settingsDarkMode => '深色模式';

  @override
  String get settingsDarkModeDesc => '为应用使用深色主题';

  @override
  String get settingsLanguage => '语言';

  @override
  String get settingsAiSettings => 'AI 设置';

  @override
  String get settingsAiModel => 'AI 模型';

  @override
  String get settingsAiModelDesc => 'TensorFlow Lite（本地）';

  @override
  String get settingsConfigure => '配置';

  @override
  String get settingsAutoSuggestions => '自动生成建议';

  @override
  String get settingsAutoSuggestionsDesc => '编辑时显示 AI 建议';

  @override
  String get settingsDefaultStyle => '默认风格';

  @override
  String get styleBusiness => '商务';

  @override
  String get styleAcademic => '学术';

  @override
  String get styleCreative => '创意';

  @override
  String get styleMinimalist => '极简';

  @override
  String get settingsCollaboration => '协作';

  @override
  String get settingsEnableNotifications => '启用通知';

  @override
  String get settingsEnableNotificationsDesc => '接收协作通知';

  @override
  String get settingsAutoSave => '自动保存';

  @override
  String get settingsAutoSaveDesc => '自动保存更改';

  @override
  String get settingsAutoSaveInterval => '自动保存间隔';

  @override
  String settingsMinutes(int n) {
    return '$n 分钟';
  }

  @override
  String get settingsAdvanced => '高级';

  @override
  String get settingsClearCache => '清除缓存';

  @override
  String get settingsClearCacheDesc => '清除临时文件和缓存';

  @override
  String get settingsClear => '清除';

  @override
  String get settingsExportSettings => '导出设置';

  @override
  String get settingsExportSettingsDesc => '将当前设置导出到文件';

  @override
  String get settingsExport => '导出';

  @override
  String get settingsImportSettings => '导入设置';

  @override
  String get settingsImportSettingsDesc => '从文件导入设置';

  @override
  String get settingsImport => '导入';

  @override
  String get settingsResetDefaults => '恢复默认设置';

  @override
  String get settingsResetDefaultsDesc => '将所有设置重置为默认值';

  @override
  String get settingsReset => '重置';

  @override
  String get settingsSave => '保存设置';

  @override
  String get settingsSaveSuccess => '设置保存成功';

  @override
  String get settingsClearCacheConfirm => '确定要清除缓存吗？这将删除临时文件。';

  @override
  String get settingsCacheCleared => '缓存清除成功';

  @override
  String get settingsExportNotImplemented => '设置导出尚未实现';

  @override
  String get settingsImportNotImplemented => '设置导入尚未实现';

  @override
  String get settingsResetConfirm => '确定要恢复默认设置吗？此操作无法撤销。';

  @override
  String get settingsResetDone => '设置已恢复默认';

  @override
  String get editorTitle => 'AI PPT 编辑器';

  @override
  String get editorTopic => '主题';

  @override
  String get editorTopicHint => '输入演示主题';

  @override
  String get editorStyle => '风格';

  @override
  String editorSlideCount(int n) {
    return '幻灯片数量：$n';
  }

  @override
  String get editorContent => '内容';

  @override
  String get editorContentHint => '输入额外内容或指令';

  @override
  String get editorGenerating => '生成中…';

  @override
  String get editorGenerate => '使用 AI 生成';

  @override
  String get editorRecommendedTemplates => '推荐模板';

  @override
  String get editorTemplate => '模板';

  @override
  String get editorEnterTopic => '输入主题并生成幻灯片';

  @override
  String editorSlideNumber(int n) {
    return '第 $n 页';
  }

  @override
  String get editorUntitled => '无标题';

  @override
  String get editorSlideProperties => '幻灯片属性';

  @override
  String editorSlides(int n) {
    return '幻灯片（$n）';
  }

  @override
  String get editorExport => '导出';

  @override
  String get editorSavePptx => '另存为 PPTX';

  @override
  String get editorExportMarkdown => '导出为 Markdown';

  @override
  String get editorPleaseEnterTopic => '请输入主题';

  @override
  String editorGeneratedSlides(int n) {
    return '已生成 $n 页幻灯片';
  }

  @override
  String editorErrorGenerating(String e) {
    return '生成演示文稿出错：$e';
  }

  @override
  String editorAppliedTemplate(String name) {
    return '已应用模板：$name';
  }

  @override
  String editorSavedTo(String path) {
    return '已保存到：$path';
  }

  @override
  String editorErrorSaving(String e) {
    return '保存出错：$e';
  }

  @override
  String get editorMarkdownExported => 'Markdown 已导出到剪贴板';
}
