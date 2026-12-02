import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:window_manager/window_manager.dart';

import '../../core/constants/app_constants.dart';
import '../../generated/app_localizations.dart';
import '../../data/services/ppt_service.dart';
import '../../data/services/audio_service.dart';
import '../../data/services/video_service.dart';
import '../../data/services/speech_recognition_service.dart';
import '../../data/services/collaboration_service.dart';
import '../../data/services/brand_service.dart';
import '../../ai/models/model_manager.dart';
import '../../ai/processors/content_generator.dart';
import '../../ai/processors/template_recommender.dart';
import '../../ai/processors/speech_to_ppt_processor.dart';
import '../../ai/processors/video_to_ppt_processor.dart';

import 'home_page.dart';
import 'ppt_editor_page.dart';
import 'settings_page.dart';
import 'brand_management_page.dart';
import 'collaboration_page.dart';

class MainAppPage extends ConsumerStatefulWidget {
  const MainAppPage({super.key});

  @override
  ConsumerState<MainAppPage> createState() => _MainAppPageState();
}

class _MainAppPageState extends ConsumerState<MainAppPage> {
  // Services —— 全部可空：任一服务的构造函数或 initialize() 抛错都不能阻塞首页。
  // 否则「60 秒上手」直接落空，界面会永久停在加载屏。
  PPTService? _pptService;
  AudioService? _audioService;
  VideoService? _videoService;
  SpeechRecognitionService? _speechService;
  CollaborationService? _collaborationService;
  BrandService? _brandService;

  // AI Components
  ModelManager? _modelManager;
  ContentGenerator? _contentGenerator;
  TemplateRecommender? _templateRecommender;
  SpeechToPPTProcessor? _speechToPPTProcessor;
  VideoToPPTProcessor? _videoToPPTProcessor;

  // State
  bool _isInitialized = false;
  String _currentView = 'home';
  final List<String> _initErrors = [];

  // 语音 / 视频转 PPT 的运行态：录音中、生成中，UI 要据此显示不同文案，
  // 不能让按钮点了没反应（违反「不许无限转圈」）。
  bool _isRecording = false;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  /// 构造一个服务；抛错时记录并返回 null，不向外冒泡。
  T? _tryCreate<T>(T Function() create) {
    try {
      return create();
    } catch (e) {
      _recordInitError(e);
      return null;
    }
  }

  void _recordInitError(Object e) {
    final message = '$e';
    _initErrors.add(message);
    debugPrint('Service init failed: $message');
  }

  /// 安全地跑一个异步初始化：失败只记录，不让 Future.wait 整体炸掉。
  Future<void> _safeInit(Future<void> Function() init) {
    try {
      return Future.sync(init).catchError((Object e) {
        _recordInitError(e);
      });
    } catch (e) {
      _recordInitError(e);
      return Future.value();
    }
  }

  Future<void> _initializeServices() async {
    // 1) 构造服务（AudioService 等依赖平台插件，可能在测试 / 无插件环境下失败）
    _pptService = _tryCreate(PPTService.new);
    _videoService = _tryCreate(VideoService.new);
    _collaborationService = _tryCreate(CollaborationService.new);
    _brandService = _tryCreate(BrandService.new);
    _speechService = _tryCreate(SpeechRecognitionService.new);
    _audioService = _tryCreate(AudioService.new);

    // 2) 构造 AI 组件
    _modelManager = _tryCreate(ModelManager.new);
    final manager = _modelManager;
    if (manager != null) {
      _contentGenerator = _tryCreate(() => ContentGenerator(manager));
    }
    _templateRecommender = _tryCreate(TemplateRecommender.new);

    final speech = _speechService;
    final ppt = _pptService;
    if (manager != null && speech != null && ppt != null) {
      _speechToPPTProcessor = _tryCreate(() => SpeechToPPTProcessor(
            modelManager: manager,
            speechService: speech,
            pptService: ppt,
          ));
    }
    final video = _videoService;
    final audio = _audioService;
    if (manager != null &&
        video != null &&
        audio != null &&
        speech != null &&
        ppt != null) {
      _videoToPPTProcessor = _tryCreate(() => VideoToPPTProcessor(
            modelManager: manager,
            videoService: video,
            audioService: audio,
            speechService: speech,
            pptService: ppt,
          ));
    }

    // 3) 异步初始化插件相关服务：失败或卡住都只记录，不阻塞首页。
    //    插件通道在无 handler 时可能永不返回（headless / 测试环境），
    //    因此必须给超时兜底，否则首页会永久停在加载屏。
    await Future.wait([
      _safeInit(() => _audioService?.initialize() ?? Future.value()),
      _safeInit(() => _videoService?.initialize() ?? Future.value()),
      _safeInit(() => _speechService?.initialize() ?? Future.value()),
      _safeInit(() => _collaborationService?.initialize() ?? Future.value()),
      _safeInit(() => _brandService?.initialize() ?? Future.value()),
    ]).timeout(const Duration(milliseconds: 1500), onTimeout: () {
      _recordInitError('service initialization timed out');
      return [];
    });

    // 无论部分服务是否失败，首页都先亮起来；不可用的功能在点到时给出文案。
    if (mounted) {
      setState(() => _isInitialized = true);
    }
  }

  @override
  void dispose() {
    // 服务可空，用 ? 避免未成功构造时抛 LateInitializationError
    _audioService?.dispose();
    _modelManager?.dispose();
    _collaborationService?.dispose();
    _brandService?.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return _buildLoadingScreen();
    }
    
    return _buildMainApp();
  }
  
  Widget _buildLoadingScreen() {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.slideshow,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              'AI PPT Desktop',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Initializing services...',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildMainApp() {
    return Scaffold(
      body: Column(
        children: [
          // Main Title Bar with Navigation
          _buildMainTitleBar(),
          
          // Main Content Area
          Expanded(
            child: _buildCurrentView(),
          ),
        ],
      ),
    );
  }
  
  Widget _buildMainTitleBar() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // App Logo and Name
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(
                  Icons.slideshow,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  AppConstants.appName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          
          // Navigation Tabs
          // 7 个导航标签在窄窗口下会 RenderFlex overflowed，
          // 用 FittedBox.scaleDown 让整条导航栏等比缩小而不是溢出报错。
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildNavTab('home', 'Home', Icons.home),
                  _buildNavTab('editor', 'Editor', Icons.edit),
                  _buildNavTab('voice', 'Voice', Icons.mic),
                  _buildNavTab('video', 'Video', Icons.videocam),
                  _buildNavTab('collaborate', 'Collaborate', Icons.people),
                  _buildNavTab('brands', 'Brands', Icons.branding_watermark),
                  _buildNavTab('settings', 'Settings', Icons.settings),
                ],
              ),
            ),
          ),
          
          // Window Controls
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.minimize, size: 16),
                onPressed: () => windowManager.minimize(),
              ),
              IconButton(
                icon: const Icon(Icons.crop_square, size: 16),
                onPressed: () => windowManager.maximize(),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 16),
                onPressed: () => windowManager.close(),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildNavTab(String view, String label, IconData icon) {
    final isSelected = _currentView == view;
    
    return InkWell(
      onTap: () {
        setState(() {
          _currentView = view;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurface,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildCurrentView() {
    switch (_currentView) {
      case 'home':
        return const HomePage();
      case 'editor':
        return const PPTEditorPage();
      case 'voice':
        return _buildVoiceToPPTView();
      case 'video':
        return _buildVideoToPPTView();
      case 'collaborate':
        return const CollaborationPage(
          presentationId: 'current',
          presentationTitle: 'Current Presentation',
        );
      case 'brands':
        return const BrandManagementPage();
      case 'settings':
        return const SettingsPage();
      default:
        return const HomePage();
    }
  }
  
  Widget _buildVoiceToPPTView() {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.mic,
            size: 64,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 24),
          Text(
            l10n.voiceTitle,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          Text(
            l10n.voiceSubtitle,
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          // 生成中显示带文案的进度条：转圈必须有说明，不许无限转圈
          if (_isProcessing) _buildProcessingIndicator(),
          // 窄窗口下两个按钮会横向溢出，用 Wrap 换行
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: [
              ElevatedButton.icon(
                onPressed: _isProcessing ? null : _startVoiceRecording,
                icon: Icon(_isRecording ? Icons.stop : Icons.mic),
                label: Text(_isRecording ? l10n.voiceStopRecording : l10n.voiceStartRecording),
              ),
              OutlinedButton.icon(
                onPressed: _isProcessing ? null : _importAudioFile,
                icon: const Icon(Icons.upload_file),
                label: Text(l10n.voiceImportAudio),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildVideoToPPTView() {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.videocam,
            size: 64,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 24),
          Text(
            l10n.videoTitle,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          Text(
            l10n.videoSubtitle,
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          if (_isProcessing) _buildProcessingIndicator(),
          OutlinedButton.icon(
            onPressed: _isProcessing ? null : _importVideoFile,
            icon: const Icon(Icons.upload_file),
            label: Text(l10n.videoImportVideo),
          ),
        ],
      ),
    );
  }

  /// 生成中的进度条。转圈必须配文案（「不许无限转圈」红线）。
  Widget _buildProcessingIndicator() {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: 12),
        Text(l10n.msgGenerating),
      ],
    );
  }

  /// 点一次开始录音，再点一次停止并生成 PPT。
  Future<void> _startVoiceRecording() async {
    final l10n = AppLocalizations.of(context);
    final audio = _audioService;
    if (audio == null) {
      _notifyError(l10n.errRecorderNotReady);
      return;
    }

    if (_isRecording) {
      final path = await audio.stopRecording();
      _isRecording = false;
      if (mounted) setState(() {});
      if (path == null) {
        _notifyError(l10n.errNoAudioAfterStop);
        return;
      }
      await _generatePPTFromAudio(path);
      return;
    }

    final granted = await audio.requestMicrophonePermission();
    if (!granted) {
      _notifyError(l10n.errNoMicPermission);
      return;
    }
    try {
      await audio.startRecording();
    } catch (e) {
      _notifyError(l10n.errStartRecordingFailed('$e'));
      return;
    }
    _isRecording = true;
    if (mounted) setState(() {});
    _notifyInfo(l10n.msgRecordingHint);
  }

  Future<void> _importAudioFile() async {
    final path = await _pickFile(['mp3', 'wav', 'm4a', 'aac', 'flac']);
    if (path == null) return;
    await _generatePPTFromAudio(path);
  }

  Future<void> _importVideoFile() async {
    final l10n = AppLocalizations.of(context);
    final processor = _videoToPPTProcessor;
    if (processor == null) {
      _notifyError(l10n.errVideoServiceNotReady);
      return;
    }
    final path = await _pickFile(['mp4', 'mov', 'avi', 'mkv', 'webm']);
    if (path == null) return;

    _setProcessing(true);
    try {
      final outputPath = await _defaultOutputPath('video_presentation');
      final result = await processor.processVideoToPPT(
        videoPath: path,
        outputPath: outputPath,
      );
      _reportResult(
          result.success, result.outputPath, result.error, result.processingTime);
    } catch (e) {
      _notifyError(l10n.errVideoToPptFailed('$e'));
    } finally {
      _setProcessing(false);
    }
  }

  /// 用一个音频文件跑出 PPT（录音产出或导入的文件都走这里）。
  Future<void> _generatePPTFromAudio(String audioPath) async {
    final l10n = AppLocalizations.of(context);
    final processor = _speechToPPTProcessor;
    if (processor == null) {
      _notifyError(l10n.errAudioServiceNotReady);
      return;
    }
    _setProcessing(true);
    try {
      final outputPath = await _defaultOutputPath('voice_presentation');
      final result = await processor.processAudioToPPT(
        audioPath: audioPath,
        outputPath: outputPath,
      );
      _reportResult(
          result.success, result.outputPath, result.error, result.processingTime);
    } catch (e) {
      _notifyError(l10n.errAudioToPptFailed('$e'));
    } finally {
      _setProcessing(false);
    }
  }

  void _setProcessing(bool value) {
    if (!mounted) return;
    if (_isProcessing == value) return;
    setState(() => _isProcessing = value);
  }

  /// 生成结果统一反馈：成功给路径，失败给原因，两种都不是空转圈。
  void _reportResult(
      bool success, String? outputPath, String? error, Duration took) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    if (success && outputPath != null) {
      _notifyInfo(l10n.msgGenerated(outputPath, took.inSeconds));
    } else {
      _notifyError(error ?? l10n.errGenerationFailed);
    }
  }

  Future<String> _defaultOutputPath(String prefix) async {
    final name = '${prefix}_${DateTime.now().millisecondsSinceEpoch ~/ 1000}.pptx';
    try {
      final dir = await getApplicationDocumentsDirectory();
      return p.join(dir.path, name);
    } catch (_) {
      return name;
    }
  }

  /// 弹系统文件选择器，取消或失败返回 null。
  Future<String?> _pickFile(List<String> extensions) async {
    final l10n = AppLocalizations.of(context);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: extensions,
      );
      return result?.files.single.path;
    } catch (e) {
      _notifyError(l10n.errFilePickerFailed('$e'));
      return null;
    }
  }

  void _notifyInfo(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _notifyError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }
}