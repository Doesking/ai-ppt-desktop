import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import '../../core/config/app_config.dart';
import '../../core/constants/app_constants.dart';
import '../../core/i18n/locale_provider.dart';
import '../../generated/app_localizations.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final TextEditingController _userNameController = TextEditingController();
  final TextEditingController _companyNameController = TextEditingController();

  String _selectedLanguage = 'zh';
  bool _isDarkMode = false;
  bool _enableNotifications = true;
  bool _autoSave = true;
  int _autoSaveInterval = 5; // minutes

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() {
    _userNameController.text = AppConfig.userName;
    _companyNameController.text = AppConfig.companyName;
    _selectedLanguage = AppConfig.language;
    _isDarkMode = AppConfig.isDarkMode;
  }

  @override
  void dispose() {
    _userNameController.dispose();
    _companyNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Title Bar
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
    final l10n = AppLocalizations.of(context);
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
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 16),
          Text(
            l10n.settingsTitle,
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
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.largePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User Profile Section
          _buildSectionHeader(l10n.settingsUserProfile),
          _buildUserProfileSection(),

          const SizedBox(height: 32),

          // Appearance Section
          _buildSectionHeader(l10n.settingsAppearance),
          _buildAppearanceSection(),

          const SizedBox(height: 32),

          // AI Settings Section
          _buildSectionHeader(l10n.settingsAiSettings),
          _buildAISettingsSection(),

          const SizedBox(height: 32),

          // Collaboration Section
          _buildSectionHeader(l10n.settingsCollaboration),
          _buildCollaborationSection(),

          const SizedBox(height: 32),

          // Advanced Section
          _buildSectionHeader(l10n.settingsAdvanced),
          _buildAdvancedSection(),

          const SizedBox(height: 32),

          // Save Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveSettings,
              child: Text(l10n.settingsSave),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildUserProfileSection() {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // User Avatar
            CircleAvatar(
              radius: 40,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Text(
                _userNameController.text.isNotEmpty
                    ? _userNameController.text[0].toUpperCase()
                    : 'U',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // User Name
            TextField(
              controller: _userNameController,
              decoration: InputDecoration(
                labelText: l10n.settingsUserName,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),

            // Company Name
            TextField(
              controller: _companyNameController,
              decoration: InputDecoration(
                labelText: l10n.settingsCompanyName,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.business),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppearanceSection() {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Theme Toggle
            SwitchListTile(
              title: Text(l10n.settingsDarkMode),
              subtitle: Text(l10n.settingsDarkModeDesc),
              value: _isDarkMode,
              onChanged: (value) {
                setState(() {
                  _isDarkMode = value;
                });
              },
              secondary: Icon(
                _isDarkMode ? Icons.dark_mode : Icons.light_mode,
              ),
            ),

            const Divider(),

            // Language Selection
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(l10n.settingsLanguage),
              subtitle: Text(_getLanguageName(_selectedLanguage)),
              trailing: DropdownButton<String>(
                value: _selectedLanguage,
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedLanguage = value;
                    });
                    // 立即切换全站语言并记住选择
                    ref.read(localeProvider.notifier).setLanguage(value);
                  }
                },
                items: [
                  DropdownMenuItem(value: 'zh', child: Text(l10n.langZh)),
                  DropdownMenuItem(value: 'en', child: Text(l10n.langEn)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAISettingsSection() {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // AI Model Selection
            ListTile(
              leading: const Icon(Icons.psychology),
              title: Text(l10n.settingsAiModel),
              subtitle: Text(l10n.settingsAiModelDesc),
              trailing: ElevatedButton(
                onPressed: () {
                  // TODO: Open model selection dialog
                },
                child: Text(l10n.settingsConfigure),
              ),
            ),

            const Divider(),

            // Auto-generate suggestions
            SwitchListTile(
              title: Text(l10n.settingsAutoSuggestions),
              subtitle: Text(l10n.settingsAutoSuggestionsDesc),
              value: true,
              onChanged: (value) {
                // TODO: Implement auto-suggestions toggle
              },
              secondary: const Icon(Icons.auto_awesome),
            ),

            const Divider(),

            // Content generation style
            ListTile(
              leading: const Icon(Icons.style),
              title: Text(l10n.settingsDefaultStyle),
              subtitle: Text(l10n.styleBusiness),
              trailing: DropdownButton<String>(
                value: 'business',
                onChanged: (value) {
                  // TODO: Implement style selection
                },
                items: [
                  DropdownMenuItem(
                      value: 'business', child: Text(l10n.styleBusiness)),
                  DropdownMenuItem(
                      value: 'academic', child: Text(l10n.styleAcademic)),
                  DropdownMenuItem(
                      value: 'creative', child: Text(l10n.styleCreative)),
                  DropdownMenuItem(
                      value: 'minimalist', child: Text(l10n.styleMinimalist)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCollaborationSection() {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Notifications
            SwitchListTile(
              title: Text(l10n.settingsEnableNotifications),
              subtitle: Text(l10n.settingsEnableNotificationsDesc),
              value: _enableNotifications,
              onChanged: (value) {
                setState(() {
                  _enableNotifications = value;
                });
              },
              secondary: const Icon(Icons.notifications),
            ),

            const Divider(),

            // Auto-save
            SwitchListTile(
              title: Text(l10n.settingsAutoSave),
              subtitle: Text(l10n.settingsAutoSaveDesc),
              value: _autoSave,
              onChanged: (value) {
                setState(() {
                  _autoSave = value;
                });
              },
              secondary: const Icon(Icons.save),
            ),

            if (_autoSave) ...[
              const Divider(),

              // Auto-save interval
              ListTile(
                leading: const Icon(Icons.timer),
                title: Text(l10n.settingsAutoSaveInterval),
                subtitle: Text(l10n.settingsMinutes(_autoSaveInterval)),
                trailing: DropdownButton<int>(
                  value: _autoSaveInterval,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _autoSaveInterval = value;
                      });
                    }
                  },
                  items: const [
                    DropdownMenuItem(value: 1, child: Text('1')),
                    DropdownMenuItem(value: 5, child: Text('5')),
                    DropdownMenuItem(value: 10, child: Text('10')),
                    DropdownMenuItem(value: 30, child: Text('30')),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAdvancedSection() {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Clear cache
            ListTile(
              leading: const Icon(Icons.cleaning_services),
              title: Text(l10n.settingsClearCache),
              subtitle: Text(l10n.settingsClearCacheDesc),
              trailing: ElevatedButton(
                onPressed: _clearCache,
                child: Text(l10n.settingsClear),
              ),
            ),

            const Divider(),

            // Export settings
            ListTile(
              leading: const Icon(Icons.upload),
              title: Text(l10n.settingsExportSettings),
              subtitle: Text(l10n.settingsExportSettingsDesc),
              trailing: ElevatedButton(
                onPressed: _exportSettings,
                child: Text(l10n.settingsExport),
              ),
            ),

            const Divider(),

            // Import settings
            ListTile(
              leading: const Icon(Icons.download),
              title: Text(l10n.settingsImportSettings),
              subtitle: Text(l10n.settingsImportSettingsDesc),
              trailing: ElevatedButton(
                onPressed: _importSettings,
                child: Text(l10n.settingsImport),
              ),
            ),

            const Divider(),

            // Reset to defaults
            ListTile(
              leading: const Icon(Icons.restore),
              title: Text(l10n.settingsResetDefaults),
              subtitle: Text(l10n.settingsResetDefaultsDesc),
              trailing: ElevatedButton(
                onPressed: _resetToDefaults,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                  foregroundColor: Theme.of(context).colorScheme.onError,
                ),
                child: Text(l10n.settingsReset),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getLanguageName(String code) {
    switch (code) {
      case 'zh':
        return AppLocalizations.of(context).langZh;
      case 'en':
      default:
        return AppLocalizations.of(context).langEn;
    }
  }

  void _saveSettings() {
    final l10n = AppLocalizations.of(context);
    // Save user profile
    AppConfig.userName = _userNameController.text;
    AppConfig.companyName = _companyNameController.text;

    // Save appearance settings
    AppConfig.isDarkMode = _isDarkMode;
    AppConfig.language = _selectedLanguage;

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.settingsSaveSuccess),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _clearCache() {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.settingsClearCache),
        content: Text(l10n.settingsClearCacheConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonCancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.settingsCacheCleared),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: Text(l10n.settingsClear),
          ),
        ],
      ),
    );
  }

  void _exportSettings() {
    // TODO: Implement settings export
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
            Text(AppLocalizations.of(context).settingsExportNotImplemented),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _importSettings() {
    // TODO: Implement settings import
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
            Text(AppLocalizations.of(context).settingsImportNotImplemented),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _resetToDefaults() {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.settingsResetDefaults),
        content: Text(l10n.settingsResetConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonCancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                _userNameController.text = '';
                _companyNameController.text = '';
                _selectedLanguage = 'zh';
                _isDarkMode = false;
                _enableNotifications = true;
                _autoSave = true;
                _autoSaveInterval = 5;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.settingsResetDone),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(l10n.settingsReset),
          ),
        ],
      ),
    );
  }
}
