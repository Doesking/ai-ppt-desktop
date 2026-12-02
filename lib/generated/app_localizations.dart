import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh')
  ];

  /// No description provided for @appTitle.
  ///
  /// In zh, this message translates to:
  /// **'AI PPT Desktop'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In zh, this message translates to:
  /// **'语音 / 视频一键转 PPT 的跨平台桌面应用'**
  String get appTagline;

  /// No description provided for @navHome.
  ///
  /// In zh, this message translates to:
  /// **'首页'**
  String get navHome;

  /// No description provided for @navEditor.
  ///
  /// In zh, this message translates to:
  /// **'编辑器'**
  String get navEditor;

  /// No description provided for @navVoice.
  ///
  /// In zh, this message translates to:
  /// **'语音'**
  String get navVoice;

  /// No description provided for @navVideo.
  ///
  /// In zh, this message translates to:
  /// **'视频'**
  String get navVideo;

  /// No description provided for @navCollaborate.
  ///
  /// In zh, this message translates to:
  /// **'协作'**
  String get navCollaborate;

  /// No description provided for @navBrands.
  ///
  /// In zh, this message translates to:
  /// **'品牌'**
  String get navBrands;

  /// No description provided for @navSettings.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get navSettings;

  /// No description provided for @commonCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get commonCancel;

  /// No description provided for @commonClose.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get commonClose;

  /// No description provided for @commonRetry.
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get commonRetry;

  /// No description provided for @commonConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确认'**
  String get commonConfirm;

  /// No description provided for @langEn.
  ///
  /// In zh, this message translates to:
  /// **'English'**
  String get langEn;

  /// No description provided for @langZh.
  ///
  /// In zh, this message translates to:
  /// **'中文'**
  String get langZh;

  /// No description provided for @langJa.
  ///
  /// In zh, this message translates to:
  /// **'日本語'**
  String get langJa;

  /// No description provided for @langKo.
  ///
  /// In zh, this message translates to:
  /// **'한국어'**
  String get langKo;

  /// No description provided for @loadingInitializing.
  ///
  /// In zh, this message translates to:
  /// **'正在初始化服务…'**
  String get loadingInitializing;

  /// No description provided for @errorInitFailed.
  ///
  /// In zh, this message translates to:
  /// **'应用初始化失败'**
  String get errorInitFailed;

  /// No description provided for @errorServiceInitFailed.
  ///
  /// In zh, this message translates to:
  /// **'服务初始化失败'**
  String get errorServiceInitFailed;

  /// No description provided for @voiceTitle.
  ///
  /// In zh, this message translates to:
  /// **'语音转 PPT'**
  String get voiceTitle;

  /// No description provided for @voiceSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'录制音频或导入音频文件来生成演示文稿'**
  String get voiceSubtitle;

  /// No description provided for @voiceStartRecording.
  ///
  /// In zh, this message translates to:
  /// **'开始录音'**
  String get voiceStartRecording;

  /// No description provided for @voiceImportAudio.
  ///
  /// In zh, this message translates to:
  /// **'导入音频'**
  String get voiceImportAudio;

  /// No description provided for @videoTitle.
  ///
  /// In zh, this message translates to:
  /// **'视频转 PPT'**
  String get videoTitle;

  /// No description provided for @videoSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'导入视频文件以提取内容并生成演示文稿'**
  String get videoSubtitle;

  /// No description provided for @videoImportVideo.
  ///
  /// In zh, this message translates to:
  /// **'导入视频'**
  String get videoImportVideo;

  /// No description provided for @msgVoiceStarted.
  ///
  /// In zh, this message translates to:
  /// **'录音已开始'**
  String get msgVoiceStarted;

  /// No description provided for @msgAudioNotImplemented.
  ///
  /// In zh, this message translates to:
  /// **'音频导入尚未实现'**
  String get msgAudioNotImplemented;

  /// No description provided for @msgVideoNotImplemented.
  ///
  /// In zh, this message translates to:
  /// **'视频导入尚未实现'**
  String get msgVideoNotImplemented;

  /// No description provided for @voiceStopRecording.
  ///
  /// In zh, this message translates to:
  /// **'停止录音'**
  String get voiceStopRecording;

  /// No description provided for @msgGenerating.
  ///
  /// In zh, this message translates to:
  /// **'正在生成演示文稿，请稍候…'**
  String get msgGenerating;

  /// No description provided for @errRecorderNotReady.
  ///
  /// In zh, this message translates to:
  /// **'录音服务未就绪，请重启应用后再试'**
  String get errRecorderNotReady;

  /// No description provided for @errNoAudioAfterStop.
  ///
  /// In zh, this message translates to:
  /// **'录音已停止，但没有拿到音频文件'**
  String get errNoAudioAfterStop;

  /// No description provided for @errNoMicPermission.
  ///
  /// In zh, this message translates to:
  /// **'没有麦克风权限，无法录音'**
  String get errNoMicPermission;

  /// No description provided for @errStartRecordingFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法开始录音：{e}'**
  String errStartRecordingFailed(String e);

  /// No description provided for @msgRecordingHint.
  ///
  /// In zh, this message translates to:
  /// **'正在录音，再次点击「停止录音」并生成 PPT'**
  String get msgRecordingHint;

  /// No description provided for @errVideoServiceNotReady.
  ///
  /// In zh, this message translates to:
  /// **'视频处理服务未就绪，请重启应用后再试'**
  String get errVideoServiceNotReady;

  /// No description provided for @errVideoToPptFailed.
  ///
  /// In zh, this message translates to:
  /// **'视频转 PPT 失败：{e}'**
  String errVideoToPptFailed(String e);

  /// No description provided for @errAudioServiceNotReady.
  ///
  /// In zh, this message translates to:
  /// **'语音处理服务未就绪，请重启应用后再试'**
  String get errAudioServiceNotReady;

  /// No description provided for @errAudioToPptFailed.
  ///
  /// In zh, this message translates to:
  /// **'音频转 PPT 失败：{e}'**
  String errAudioToPptFailed(String e);

  /// No description provided for @msgGenerated.
  ///
  /// In zh, this message translates to:
  /// **'已生成：{outputPath}（用时 {seconds} 秒）'**
  String msgGenerated(String outputPath, int seconds);

  /// No description provided for @errGenerationFailed.
  ///
  /// In zh, this message translates to:
  /// **'生成失败：处理器返回失败'**
  String get errGenerationFailed;

  /// No description provided for @errFilePickerFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法打开文件选择器：{e}'**
  String errFilePickerFailed(String e);

  /// No description provided for @homeWelcome.
  ///
  /// In zh, this message translates to:
  /// **'欢迎使用 AI PPT Desktop'**
  String get homeWelcome;

  /// No description provided for @homeSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'借助 AI 打造专业演示文稿'**
  String get homeSubtitle;

  /// No description provided for @homeCreateNew.
  ///
  /// In zh, this message translates to:
  /// **'新建演示文稿'**
  String get homeCreateNew;

  /// No description provided for @homeCreateNewDesc.
  ///
  /// In zh, this message translates to:
  /// **'从空白画布开始制作'**
  String get homeCreateNewDesc;

  /// No description provided for @homeOpenExisting.
  ///
  /// In zh, this message translates to:
  /// **'打开已有'**
  String get homeOpenExisting;

  /// No description provided for @homeOpenSample.
  ///
  /// In zh, this message translates to:
  /// **'打开示例'**
  String get homeOpenSample;

  /// No description provided for @homeOpenSampleDesc.
  ///
  /// In zh, this message translates to:
  /// **'打开内置示例快速体验'**
  String get homeOpenSampleDesc;

  /// No description provided for @homeVoiceToPpt.
  ///
  /// In zh, this message translates to:
  /// **'语音转 PPT'**
  String get homeVoiceToPpt;

  /// No description provided for @homeVoiceToPptDesc.
  ///
  /// In zh, this message translates to:
  /// **'从录音生成演示文稿'**
  String get homeVoiceToPptDesc;

  /// No description provided for @homeVideoToPpt.
  ///
  /// In zh, this message translates to:
  /// **'视频转 PPT'**
  String get homeVideoToPpt;

  /// No description provided for @homeVideoToPptDesc.
  ///
  /// In zh, this message translates to:
  /// **'从视频文件提取内容'**
  String get homeVideoToPptDesc;

  /// No description provided for @homeCollaborate.
  ///
  /// In zh, this message translates to:
  /// **'协作'**
  String get homeCollaborate;

  /// No description provided for @homeCollaborateDesc.
  ///
  /// In zh, this message translates to:
  /// **'实时协作'**
  String get homeCollaborateDesc;

  /// No description provided for @homeSettings.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get homeSettings;

  /// No description provided for @homeBrandManagement.
  ///
  /// In zh, this message translates to:
  /// **'品牌管理'**
  String get homeBrandManagement;

  /// No description provided for @homeHelp.
  ///
  /// In zh, this message translates to:
  /// **'帮助'**
  String get homeHelp;

  /// No description provided for @homeCloseConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定要关闭吗？'**
  String get homeCloseConfirm;

  /// No description provided for @homeCloseConfirmDesc.
  ///
  /// In zh, this message translates to:
  /// **'未保存的更改将丢失。'**
  String get homeCloseConfirmDesc;

  /// No description provided for @homeDemoTitle.
  ///
  /// In zh, this message translates to:
  /// **'示例演示文稿'**
  String get homeDemoTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get settingsTitle;

  /// No description provided for @settingsUserProfile.
  ///
  /// In zh, this message translates to:
  /// **'用户资料'**
  String get settingsUserProfile;

  /// No description provided for @settingsUserName.
  ///
  /// In zh, this message translates to:
  /// **'用户名'**
  String get settingsUserName;

  /// No description provided for @settingsCompanyName.
  ///
  /// In zh, this message translates to:
  /// **'公司名称'**
  String get settingsCompanyName;

  /// No description provided for @settingsAppearance.
  ///
  /// In zh, this message translates to:
  /// **'外观'**
  String get settingsAppearance;

  /// No description provided for @settingsDarkMode.
  ///
  /// In zh, this message translates to:
  /// **'深色模式'**
  String get settingsDarkMode;

  /// No description provided for @settingsDarkModeDesc.
  ///
  /// In zh, this message translates to:
  /// **'为应用使用深色主题'**
  String get settingsDarkModeDesc;

  /// No description provided for @settingsLanguage.
  ///
  /// In zh, this message translates to:
  /// **'语言'**
  String get settingsLanguage;

  /// No description provided for @settingsAiSettings.
  ///
  /// In zh, this message translates to:
  /// **'AI 设置'**
  String get settingsAiSettings;

  /// No description provided for @settingsAiModel.
  ///
  /// In zh, this message translates to:
  /// **'AI 模型'**
  String get settingsAiModel;

  /// No description provided for @settingsAiModelDesc.
  ///
  /// In zh, this message translates to:
  /// **'TensorFlow Lite（本地）'**
  String get settingsAiModelDesc;

  /// No description provided for @settingsConfigure.
  ///
  /// In zh, this message translates to:
  /// **'配置'**
  String get settingsConfigure;

  /// No description provided for @settingsAutoSuggestions.
  ///
  /// In zh, this message translates to:
  /// **'自动生成建议'**
  String get settingsAutoSuggestions;

  /// No description provided for @settingsAutoSuggestionsDesc.
  ///
  /// In zh, this message translates to:
  /// **'编辑时显示 AI 建议'**
  String get settingsAutoSuggestionsDesc;

  /// No description provided for @settingsDefaultStyle.
  ///
  /// In zh, this message translates to:
  /// **'默认风格'**
  String get settingsDefaultStyle;

  /// No description provided for @styleBusiness.
  ///
  /// In zh, this message translates to:
  /// **'商务'**
  String get styleBusiness;

  /// No description provided for @styleAcademic.
  ///
  /// In zh, this message translates to:
  /// **'学术'**
  String get styleAcademic;

  /// No description provided for @styleCreative.
  ///
  /// In zh, this message translates to:
  /// **'创意'**
  String get styleCreative;

  /// No description provided for @styleMinimalist.
  ///
  /// In zh, this message translates to:
  /// **'极简'**
  String get styleMinimalist;

  /// No description provided for @settingsCollaboration.
  ///
  /// In zh, this message translates to:
  /// **'协作'**
  String get settingsCollaboration;

  /// No description provided for @settingsEnableNotifications.
  ///
  /// In zh, this message translates to:
  /// **'启用通知'**
  String get settingsEnableNotifications;

  /// No description provided for @settingsEnableNotificationsDesc.
  ///
  /// In zh, this message translates to:
  /// **'接收协作通知'**
  String get settingsEnableNotificationsDesc;

  /// No description provided for @settingsAutoSave.
  ///
  /// In zh, this message translates to:
  /// **'自动保存'**
  String get settingsAutoSave;

  /// No description provided for @settingsAutoSaveDesc.
  ///
  /// In zh, this message translates to:
  /// **'自动保存更改'**
  String get settingsAutoSaveDesc;

  /// No description provided for @settingsAutoSaveInterval.
  ///
  /// In zh, this message translates to:
  /// **'自动保存间隔'**
  String get settingsAutoSaveInterval;

  /// No description provided for @settingsMinutes.
  ///
  /// In zh, this message translates to:
  /// **'{n} 分钟'**
  String settingsMinutes(int n);

  /// No description provided for @settingsAdvanced.
  ///
  /// In zh, this message translates to:
  /// **'高级'**
  String get settingsAdvanced;

  /// No description provided for @settingsClearCache.
  ///
  /// In zh, this message translates to:
  /// **'清除缓存'**
  String get settingsClearCache;

  /// No description provided for @settingsClearCacheDesc.
  ///
  /// In zh, this message translates to:
  /// **'清除临时文件和缓存'**
  String get settingsClearCacheDesc;

  /// No description provided for @settingsClear.
  ///
  /// In zh, this message translates to:
  /// **'清除'**
  String get settingsClear;

  /// No description provided for @settingsExportSettings.
  ///
  /// In zh, this message translates to:
  /// **'导出设置'**
  String get settingsExportSettings;

  /// No description provided for @settingsExportSettingsDesc.
  ///
  /// In zh, this message translates to:
  /// **'将当前设置导出到文件'**
  String get settingsExportSettingsDesc;

  /// No description provided for @settingsExport.
  ///
  /// In zh, this message translates to:
  /// **'导出'**
  String get settingsExport;

  /// No description provided for @settingsImportSettings.
  ///
  /// In zh, this message translates to:
  /// **'导入设置'**
  String get settingsImportSettings;

  /// No description provided for @settingsImportSettingsDesc.
  ///
  /// In zh, this message translates to:
  /// **'从文件导入设置'**
  String get settingsImportSettingsDesc;

  /// No description provided for @settingsImport.
  ///
  /// In zh, this message translates to:
  /// **'导入'**
  String get settingsImport;

  /// No description provided for @settingsResetDefaults.
  ///
  /// In zh, this message translates to:
  /// **'恢复默认设置'**
  String get settingsResetDefaults;

  /// No description provided for @settingsResetDefaultsDesc.
  ///
  /// In zh, this message translates to:
  /// **'将所有设置重置为默认值'**
  String get settingsResetDefaultsDesc;

  /// No description provided for @settingsReset.
  ///
  /// In zh, this message translates to:
  /// **'重置'**
  String get settingsReset;

  /// No description provided for @settingsSave.
  ///
  /// In zh, this message translates to:
  /// **'保存设置'**
  String get settingsSave;

  /// No description provided for @settingsSaveSuccess.
  ///
  /// In zh, this message translates to:
  /// **'设置保存成功'**
  String get settingsSaveSuccess;

  /// No description provided for @settingsClearCacheConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定要清除缓存吗？这将删除临时文件。'**
  String get settingsClearCacheConfirm;

  /// No description provided for @settingsCacheCleared.
  ///
  /// In zh, this message translates to:
  /// **'缓存清除成功'**
  String get settingsCacheCleared;

  /// No description provided for @settingsExportNotImplemented.
  ///
  /// In zh, this message translates to:
  /// **'设置导出尚未实现'**
  String get settingsExportNotImplemented;

  /// No description provided for @settingsImportNotImplemented.
  ///
  /// In zh, this message translates to:
  /// **'设置导入尚未实现'**
  String get settingsImportNotImplemented;

  /// No description provided for @settingsResetConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定要恢复默认设置吗？此操作无法撤销。'**
  String get settingsResetConfirm;

  /// No description provided for @settingsResetDone.
  ///
  /// In zh, this message translates to:
  /// **'设置已恢复默认'**
  String get settingsResetDone;

  /// No description provided for @editorTitle.
  ///
  /// In zh, this message translates to:
  /// **'AI PPT 编辑器'**
  String get editorTitle;

  /// No description provided for @editorTopic.
  ///
  /// In zh, this message translates to:
  /// **'主题'**
  String get editorTopic;

  /// No description provided for @editorTopicHint.
  ///
  /// In zh, this message translates to:
  /// **'输入演示主题'**
  String get editorTopicHint;

  /// No description provided for @editorStyle.
  ///
  /// In zh, this message translates to:
  /// **'风格'**
  String get editorStyle;

  /// No description provided for @editorSlideCount.
  ///
  /// In zh, this message translates to:
  /// **'幻灯片数量：{n}'**
  String editorSlideCount(int n);

  /// No description provided for @editorContent.
  ///
  /// In zh, this message translates to:
  /// **'内容'**
  String get editorContent;

  /// No description provided for @editorContentHint.
  ///
  /// In zh, this message translates to:
  /// **'输入额外内容或指令'**
  String get editorContentHint;

  /// No description provided for @editorGenerating.
  ///
  /// In zh, this message translates to:
  /// **'生成中…'**
  String get editorGenerating;

  /// No description provided for @editorGenerate.
  ///
  /// In zh, this message translates to:
  /// **'使用 AI 生成'**
  String get editorGenerate;

  /// No description provided for @editorRecommendedTemplates.
  ///
  /// In zh, this message translates to:
  /// **'推荐模板'**
  String get editorRecommendedTemplates;

  /// No description provided for @editorTemplate.
  ///
  /// In zh, this message translates to:
  /// **'模板'**
  String get editorTemplate;

  /// No description provided for @editorEnterTopic.
  ///
  /// In zh, this message translates to:
  /// **'输入主题并生成幻灯片'**
  String get editorEnterTopic;

  /// No description provided for @editorSlideNumber.
  ///
  /// In zh, this message translates to:
  /// **'第 {n} 页'**
  String editorSlideNumber(int n);

  /// No description provided for @editorUntitled.
  ///
  /// In zh, this message translates to:
  /// **'无标题'**
  String get editorUntitled;

  /// No description provided for @editorSlideProperties.
  ///
  /// In zh, this message translates to:
  /// **'幻灯片属性'**
  String get editorSlideProperties;

  /// No description provided for @editorSlides.
  ///
  /// In zh, this message translates to:
  /// **'幻灯片（{n}）'**
  String editorSlides(int n);

  /// No description provided for @editorExport.
  ///
  /// In zh, this message translates to:
  /// **'导出'**
  String get editorExport;

  /// No description provided for @editorSavePptx.
  ///
  /// In zh, this message translates to:
  /// **'另存为 PPTX'**
  String get editorSavePptx;

  /// No description provided for @editorExportMarkdown.
  ///
  /// In zh, this message translates to:
  /// **'导出为 Markdown'**
  String get editorExportMarkdown;

  /// No description provided for @editorPleaseEnterTopic.
  ///
  /// In zh, this message translates to:
  /// **'请输入主题'**
  String get editorPleaseEnterTopic;

  /// No description provided for @editorGeneratedSlides.
  ///
  /// In zh, this message translates to:
  /// **'已生成 {n} 页幻灯片'**
  String editorGeneratedSlides(int n);

  /// No description provided for @editorErrorGenerating.
  ///
  /// In zh, this message translates to:
  /// **'生成演示文稿出错：{e}'**
  String editorErrorGenerating(String e);

  /// No description provided for @editorAppliedTemplate.
  ///
  /// In zh, this message translates to:
  /// **'已应用模板：{name}'**
  String editorAppliedTemplate(String name);

  /// No description provided for @editorSavedTo.
  ///
  /// In zh, this message translates to:
  /// **'已保存到：{path}'**
  String editorSavedTo(String path);

  /// No description provided for @editorErrorSaving.
  ///
  /// In zh, this message translates to:
  /// **'保存出错：{e}'**
  String editorErrorSaving(String e);

  /// No description provided for @editorMarkdownExported.
  ///
  /// In zh, this message translates to:
  /// **'Markdown 已导出到剪贴板'**
  String get editorMarkdownExported;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
