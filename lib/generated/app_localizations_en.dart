// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'AI PPT Desktop';

  @override
  String get appTagline =>
      'Turn voice / video into PPT in one click — cross-platform desktop app';

  @override
  String get navHome => 'Home';

  @override
  String get navEditor => 'Editor';

  @override
  String get navVoice => 'Voice';

  @override
  String get navVideo => 'Video';

  @override
  String get navCollaborate => 'Collaborate';

  @override
  String get navBrands => 'Brands';

  @override
  String get navSettings => 'Settings';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get langEn => 'English';

  @override
  String get langZh => '中文';

  @override
  String get langJa => '日本語';

  @override
  String get langKo => '한국어';

  @override
  String get loadingInitializing => 'Initializing services…';

  @override
  String get errorInitFailed => 'Failed to initialize application';

  @override
  String get errorServiceInitFailed => 'Failed to initialize services';

  @override
  String get voiceTitle => 'Voice to PPT';

  @override
  String get voiceSubtitle =>
      'Record audio or import audio files to generate presentations';

  @override
  String get voiceStartRecording => 'Start Recording';

  @override
  String get voiceImportAudio => 'Import Audio';

  @override
  String get videoTitle => 'Video to PPT';

  @override
  String get videoSubtitle =>
      'Import video files to extract content and generate presentations';

  @override
  String get videoImportVideo => 'Import Video';

  @override
  String get msgVoiceStarted => 'Voice recording started';

  @override
  String get msgAudioNotImplemented => 'Audio import not yet implemented';

  @override
  String get msgVideoNotImplemented => 'Video import not yet implemented';

  @override
  String get voiceStopRecording => 'Stop Recording';

  @override
  String get msgGenerating => 'Generating presentation, please wait…';

  @override
  String get errRecorderNotReady =>
      'Recording service not ready, please restart the app';

  @override
  String get errNoAudioAfterStop =>
      'Recording stopped but no audio file was captured';

  @override
  String get errNoMicPermission => 'No microphone permission, cannot record';

  @override
  String errStartRecordingFailed(String e) {
    return 'Failed to start recording: $e';
  }

  @override
  String get msgRecordingHint =>
      'Recording… click \'Stop Recording\' again to generate PPT';

  @override
  String get errVideoServiceNotReady =>
      'Video processing service not ready, please restart the app';

  @override
  String errVideoToPptFailed(String e) {
    return 'Video to PPT failed: $e';
  }

  @override
  String get errAudioServiceNotReady =>
      'Voice processing service not ready, please restart the app';

  @override
  String errAudioToPptFailed(String e) {
    return 'Audio to PPT failed: $e';
  }

  @override
  String msgGenerated(String outputPath, int seconds) {
    return 'Generated: $outputPath (${seconds}s)';
  }

  @override
  String get errGenerationFailed =>
      'Generation failed: processor returned failure';

  @override
  String errFilePickerFailed(String e) {
    return 'Failed to open file picker: $e';
  }

  @override
  String get homeWelcome => 'Welcome to AI PPT Desktop';

  @override
  String get homeSubtitle =>
      'Create professional presentations with AI assistance';

  @override
  String get homeCreateNew => 'Create New Presentation';

  @override
  String get homeCreateNewDesc => 'Start from a blank canvas';

  @override
  String get homeOpenExisting => 'Open Existing';

  @override
  String get homeOpenSample => 'Open Sample';

  @override
  String get homeOpenSampleDesc => 'Open a built-in sample to explore';

  @override
  String get homeVoiceToPpt => 'Voice to PPT';

  @override
  String get homeVoiceToPptDesc => 'Create presentations from audio recordings';

  @override
  String get homeVideoToPpt => 'Video to PPT';

  @override
  String get homeVideoToPptDesc => 'Extract content from video files';

  @override
  String get homeCollaborate => 'Collaborate';

  @override
  String get homeCollaborateDesc => 'Work together in real-time';

  @override
  String get homeSettings => 'Settings';

  @override
  String get homeBrandManagement => 'Brand Management';

  @override
  String get homeHelp => 'Help';

  @override
  String get homeCloseConfirm => 'Are you sure you want to close?';

  @override
  String get homeCloseConfirmDesc => 'Unsaved changes will be lost.';

  @override
  String get homeDemoTitle => 'Demo Presentation';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsUserProfile => 'User Profile';

  @override
  String get settingsUserName => 'User Name';

  @override
  String get settingsCompanyName => 'Company Name';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsDarkMode => 'Dark Mode';

  @override
  String get settingsDarkModeDesc => 'Use dark theme for the application';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsAiSettings => 'AI Settings';

  @override
  String get settingsAiModel => 'AI Model';

  @override
  String get settingsAiModelDesc => 'TensorFlow Lite (Local)';

  @override
  String get settingsConfigure => 'Configure';

  @override
  String get settingsAutoSuggestions => 'Auto-generate Suggestions';

  @override
  String get settingsAutoSuggestionsDesc => 'Show AI suggestions while editing';

  @override
  String get settingsDefaultStyle => 'Default Style';

  @override
  String get styleBusiness => 'Business';

  @override
  String get styleAcademic => 'Academic';

  @override
  String get styleCreative => 'Creative';

  @override
  String get styleMinimalist => 'Minimalist';

  @override
  String get settingsCollaboration => 'Collaboration';

  @override
  String get settingsEnableNotifications => 'Enable Notifications';

  @override
  String get settingsEnableNotificationsDesc =>
      'Receive collaboration notifications';

  @override
  String get settingsAutoSave => 'Auto-save';

  @override
  String get settingsAutoSaveDesc => 'Automatically save changes';

  @override
  String get settingsAutoSaveInterval => 'Auto-save Interval';

  @override
  String settingsMinutes(int n) {
    return '$n minutes';
  }

  @override
  String get settingsAdvanced => 'Advanced';

  @override
  String get settingsClearCache => 'Clear Cache';

  @override
  String get settingsClearCacheDesc => 'Clear temporary files and cache';

  @override
  String get settingsClear => 'Clear';

  @override
  String get settingsExportSettings => 'Export Settings';

  @override
  String get settingsExportSettingsDesc => 'Export current settings to file';

  @override
  String get settingsExport => 'Export';

  @override
  String get settingsImportSettings => 'Import Settings';

  @override
  String get settingsImportSettingsDesc => 'Import settings from file';

  @override
  String get settingsImport => 'Import';

  @override
  String get settingsResetDefaults => 'Reset to Defaults';

  @override
  String get settingsResetDefaultsDesc =>
      'Reset all settings to default values';

  @override
  String get settingsReset => 'Reset';

  @override
  String get settingsSave => 'Save Settings';

  @override
  String get settingsSaveSuccess => 'Settings saved successfully';

  @override
  String get settingsClearCacheConfirm =>
      'Are you sure you want to clear the cache? This will remove temporary files.';

  @override
  String get settingsCacheCleared => 'Cache cleared successfully';

  @override
  String get settingsExportNotImplemented =>
      'Settings export not yet implemented';

  @override
  String get settingsImportNotImplemented =>
      'Settings import not yet implemented';

  @override
  String get settingsResetConfirm =>
      'Are you sure you want to reset all settings to default values? This cannot be undone.';

  @override
  String get settingsResetDone => 'Settings reset to defaults';

  @override
  String get editorTitle => 'AI PPT Editor';

  @override
  String get editorTopic => 'Topic';

  @override
  String get editorTopicHint => 'Enter presentation topic';

  @override
  String get editorStyle => 'Style';

  @override
  String editorSlideCount(int n) {
    return 'Slide Count: $n';
  }

  @override
  String get editorContent => 'Content';

  @override
  String get editorContentHint => 'Enter additional content or instructions';

  @override
  String get editorGenerating => 'Generating…';

  @override
  String get editorGenerate => 'Generate with AI';

  @override
  String get editorRecommendedTemplates => 'Recommended Templates';

  @override
  String get editorTemplate => 'Template';

  @override
  String get editorEnterTopic => 'Enter a topic and generate slides';

  @override
  String editorSlideNumber(int n) {
    return 'Slide $n';
  }

  @override
  String get editorUntitled => 'Untitled';

  @override
  String get editorSlideProperties => 'Slide Properties';

  @override
  String editorSlides(int n) {
    return 'Slides ($n)';
  }

  @override
  String get editorExport => 'Export';

  @override
  String get editorSavePptx => 'Save as PPTX';

  @override
  String get editorExportMarkdown => 'Export as Markdown';

  @override
  String get editorPleaseEnterTopic => 'Please enter a topic';

  @override
  String editorGeneratedSlides(int n) {
    return 'Generated $n slides';
  }

  @override
  String editorErrorGenerating(String e) {
    return 'Error generating presentation: $e';
  }

  @override
  String editorAppliedTemplate(String name) {
    return 'Applied template: $name';
  }

  @override
  String editorSavedTo(String path) {
    return 'Saved to: $path';
  }

  @override
  String editorErrorSaving(String e) {
    return 'Error saving: $e';
  }

  @override
  String get editorMarkdownExported => 'Markdown exported to clipboard';
}
