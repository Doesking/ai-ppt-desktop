import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../generated/app_localizations.dart';
import 'ppt_editor_page.dart';
import 'settings_page.dart';
import 'brand_management_page.dart';
import 'collaboration_page.dart';
import 'help_page.dart';

/// 首屏：4 大入口（语音转 PPT / 视频转 PPT / 空白新建 / 打开示例）。
/// 顶部标题栏由 MainAppPage 统一提供（含语言切换）。
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key, this.onNavigate});

  /// 切换到 MainAppPage 的某个视图（'voice' / 'video'）。
  final ValueChanged<String>? onNavigate;

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.largePadding),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.slideshow,
                  size: 72,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.homeWelcome,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.homeSubtitle,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),

                // 4 大入口
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  alignment: WrapAlignment.center,
                  children: [
                    _buildEntryCard(
                      icon: Icons.mic,
                      title: l10n.homeVoiceToPpt,
                      description: l10n.homeVoiceToPptDesc,
                      onTap: () => widget.onNavigate?.call('voice'),
                    ),
                    _buildEntryCard(
                      icon: Icons.videocam,
                      title: l10n.homeVideoToPpt,
                      description: l10n.homeVideoToPptDesc,
                      onTap: () => widget.onNavigate?.call('video'),
                    ),
                    _buildEntryCard(
                      icon: Icons.add_circle_outline,
                      title: l10n.homeCreateNew,
                      description: l10n.homeCreateNewDesc,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const PPTEditorPage(),
                          ),
                        );
                      },
                    ),
                    _buildEntryCard(
                      icon: Icons.folder_open,
                      title: l10n.homeOpenSample,
                      description: l10n.homeOpenSampleDesc,
                      onTap: () {
                        // TODO: 打开内置示例
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const PPTEditorPage(),
                          ),
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 48),

                // 次要入口
                Wrap(
                  spacing: 24,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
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
                      label: Text(l10n.homeSettings),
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
                      label: Text(l10n.homeBrandManagement),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const CollaborationPage(
                              presentationId: 'demo',
                              presentationTitle: 'Demo',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.people),
                      label: Text(l10n.homeCollaborate),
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
                      label: Text(l10n.homeHelp),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEntryCard({
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Theme.of(context).dividerColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 220,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 44,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
