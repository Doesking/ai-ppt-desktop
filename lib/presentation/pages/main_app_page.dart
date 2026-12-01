import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import '../../core/constants/app_constants.dart';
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
            'Voice to PPT',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          Text(
            'Record audio or import audio files to generate presentations',
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: _startVoiceRecording,
                icon: const Icon(Icons.mic),
                label: const Text('Start Recording'),
              ),
              const SizedBox(width: 16),
              OutlinedButton.icon(
                onPressed: _importAudioFile,
                icon: const Icon(Icons.upload_file),
                label: const Text('Import Audio'),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildVideoToPPTView() {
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
            'Video to PPT',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          Text(
            'Import video files to extract content and generate presentations',
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: _importVideoFile,
            icon: const Icon(Icons.upload_file),
            label: const Text('Import Video'),
          ),
        ],
      ),
    );
  }
  
  void _startVoiceRecording() {
    // TODO: Implement voice recording
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Voice recording started'),
        backgroundColor: Colors.blue,
      ),
    );
  }
  
  void _importAudioFile() {
    // TODO: Implement audio file import
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Audio import not yet implemented'),
        backgroundColor: Colors.orange,
      ),
    );
  }
  
  void _importVideoFile() {
    // TODO: Implement video file import
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Video import not yet implemented'),
        backgroundColor: Colors.orange,
      ),
    );
  }
}