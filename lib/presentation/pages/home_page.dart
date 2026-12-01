import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import '../../core/constants/app_constants.dart';
import 'ppt_editor_page.dart';
import 'settings_page.dart';
import 'brand_management_page.dart';
import 'collaboration_page.dart';
import 'help_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> with WindowListener {
  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Custom Title Bar for Desktop
          _buildTitleBar(),
          
          // Main Content
          Expanded(
            child: _buildMainContent(),
          ),
        ],
      ),
    );
  }
  
  Widget _buildTitleBar() {
    return Container(
      height: 40,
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
          const SizedBox(width: 16),
          Text(
            AppConstants.appName,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const Spacer(),
          // Window controls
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
    );
  }
  
  Widget _buildMainContent() {
    // 桌面窗口可能被拖得又矮又窄：内容超高时改为滚动，而不是 RenderFlex 溢出报错。
    // 内容不超高时 SingleChildScrollView 会收缩到子树大小，由外层 Center 居中，
    // 所以「竖排居中」的观感保持不变。
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.slideshow,
            size: 64,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 24),
          Text(
            'Welcome to AI PPT Desktop',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          Text(
            'Create professional presentations with AI assistance',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 32),
          // Main Action Buttons —— 窄窗口下两个按钮会横向溢出，用 Wrap 换行
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const PPTEditorPage(),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Create New Presentation'),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  // TODO: Open existing presentation
                },
                icon: const Icon(Icons.folder_open),
                label: const Text('Open Existing'),
              ),
            ],
          ),
          
          const SizedBox(height: 32),
          
          // Feature Cards
          // 3 张卡片在窄窗口下会横向溢出（3×200 + 间距），用 Wrap 自动换行
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 16,
            children: [
              _buildFeatureCard(
                icon: Icons.mic,
                title: 'Voice to PPT',
                description: 'Create presentations from audio recordings',
                onTap: () {
                  // TODO: Navigate to voice to PPT
                },
              ),
              _buildFeatureCard(
                icon: Icons.videocam,
                title: 'Video to PPT',
                description: 'Extract content from video files',
                onTap: () {
                  // TODO: Navigate to video to PPT
                },
              ),
              _buildFeatureCard(
                icon: Icons.people,
                title: 'Collaborate',
                description: 'Work together in real-time',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const CollaborationPage(
                        presentationId: 'demo',
                        presentationTitle: 'Demo Presentation',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          
          const SizedBox(height: 32),
          
          // Settings, Brand Management, and Help
          // 3 个设置按钮在窄窗口下也会横向溢出，用 Wrap 换行
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              TextButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const SettingsPage(),
                    ),
                  );
                },
                icon: const Icon(Icons.settings),
                label: const Text('Settings'),
              ),
              TextButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const BrandManagementPage(),
                    ),
                  );
                },
                icon: const Icon(Icons.branding_watermark),
                label: const Text('Brand Management'),
              ),
              TextButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const HelpPage(),
                    ),
                  );
                },
                icon: const Icon(Icons.help_outline),
                label: const Text('Help'),
              ),
            ],
          ),
        ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          // 固定 200px 会让 3 张卡片在窄窗口溢出；改为弹性宽度
          constraints: const BoxConstraints(minWidth: 180, maxWidth: 300),
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(
                icon,
                size: 48,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  @override
  void onWindowClose() async {
    bool isPreventClose = await windowManager.isPreventClose();
    if (isPreventClose && mounted) {
      showDialog(
        context: context,
        builder: (_) {
          return AlertDialog(
            title: const Text('Are you sure you want to close?'),
            content: const Text('Unsaved changes will be lost.'),
            actions: [
              TextButton(
                child: const Text('Cancel'),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
              TextButton(
                child: const Text('Close'),
                onPressed: () {
                  Navigator.of(context).pop();
                  windowManager.destroy();
                },
              ),
            ],
          );
        },
      );
    }
  }
}