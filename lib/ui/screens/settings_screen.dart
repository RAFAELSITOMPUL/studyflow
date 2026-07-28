import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../core/app_colors.dart';
import '../../core/settings_service.dart';
import '../../providers/settings_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/note_provider.dart';
import '../../data/sources/local_database.dart';

import 'privacy_policy_screen.dart';
import 'terms_conditions_screen.dart';
import 'rate_app_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _isLoading = false;
  String _cacheSize = '0.0 MB';

  @override
  void initState() {
    super.initState();
    _updateCacheSize();
  }

  Future<void> _updateCacheSize() async {
    final size = await SettingsService.instance.getCacheSize();
    setState(() {
      _cacheSize = '${size.toStringAsFixed(2)} MB';
    });
  }

  void _setLoading(bool value) {
    setState(() {
      _isLoading = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text('settings'.tr()),
        bottom: _isLoading ? const PreferredSize(
          preferredSize: Size.fromHeight(4),
          child: LinearProgressIndicator(),
        ) : null,
      ),
      body: Stack(
        children: [
          ListView(
            children: [
              _buildSectionHeader('appearance'.tr()),
              SwitchListTile(
                title: Text('dark_mode'.tr()),
                subtitle: Text('dark_mode_desc'.tr()),
                value: settings.themeMode == ThemeMode.dark,
                onChanged: (val) {
                  settingsNotifier.setThemeMode(val ? ThemeMode.dark : ThemeMode.light);
                },
                secondary: const Icon(Icons.dark_mode_outlined),
              ),
              ListTile(
                title: Text('language'.tr()),
                subtitle: Text(settings.locale.languageCode == 'id' ? 'Bahasa Indonesia' : 'English'),
                leading: const Icon(Icons.language),
                onTap: () => _showLanguageDialog(context, settingsNotifier),
              ),
              _buildFontSizeSlider(settings, settingsNotifier),
              
              _buildSectionHeader('data_sync'.tr()),
              SwitchListTile(
                title: Text('auto_sync'.tr()),
                subtitle: Text('auto_sync_desc'.tr()),
                value: settings.autoSync,
                onChanged: (val) => settingsNotifier.setAutoSync(val),
                secondary: const Icon(Icons.sync),
              ),
              _buildSettingsTile(
                title: 'backup'.tr(),
                icon: Icons.backup_outlined,
                onTap: () async {
                  _setLoading(true);
                  final success = await SettingsService.instance.backupDatabase();
                  _setLoading(false);
                  _showResultDialog(success ? 'Backup Berhasil' : 'Backup Gagal');
                },
              ),
              _buildSettingsTile(
                title: 'restore'.tr(),
                icon: Icons.restore_outlined,
                onTap: () async {
                  _setLoading(true);
                  final success = await SettingsService.instance.restoreDatabase();
                  _setLoading(false);
                  if (success) {
                    _showResultDialog('Restore Berhasil. Aplikasi akan memuat ulang data.');
                    ref.refresh(scheduleProvider);
                    ref.refresh(taskProvider);
                    ref.refresh(noteProvider);
                  } else {
                    _showResultDialog('Restore Gagal');
                  }
                },
              ),
              _buildSettingsTile(
                title: 'export_pdf'.tr(),
                icon: Icons.picture_as_pdf_outlined,
                onTap: () {
                  final schedules = ref.read(scheduleProvider);
                  final tasks = ref.read(taskProvider);
                  final notes = ref.read(noteProvider);
                  SettingsService.instance.exportToPdf(schedules: schedules, tasks: tasks, notes: notes);
                },
              ),
              _buildSettingsTile(
                title: 'export_excel'.tr(),
                icon: Icons.table_view_outlined,
                onTap: () async {
                  _setLoading(true);
                  final schedules = ref.read(scheduleProvider);
                  final tasks = ref.read(taskProvider);
                  final notes = ref.read(noteProvider);
                  final success = await SettingsService.instance.exportToExcel(schedules: schedules, tasks: tasks, notes: notes);
                  _setLoading(false);
                  _showResultDialog(success ? 'Export Berhasil' : 'Export Gagal');
                },
              ),
              _buildSettingsTile(
                title: 'import_excel'.tr(),
                icon: Icons.file_download_outlined,
                onTap: () async {
                  _setLoading(true);
                  final success = await SettingsService.instance.importFromExcel();
                  _setLoading(false);
                  if (success) {
                    _showResultDialog('Import Berhasil. Silakan cek data Anda.');
                    ref.refresh(scheduleProvider);
                    ref.refresh(taskProvider);
                    ref.refresh(noteProvider);
                  } else {
                    _showResultDialog('Import Gagal');
                  }
                },
              ),

              _buildSectionHeader('security'.tr()),
              SwitchListTile(
                title: Text('fingerprint'.tr()),
                value: settings.fingerprintEnabled,
                onChanged: (val) async {
                  if (val) {
                    final available = await SettingsService.instance.isBiometricAvailable();
                    if (available) {
                      final authenticated = await SettingsService.instance.authenticate();
                      if (authenticated) {
                        settingsNotifier.setNotificationSetting('fingerprintEnabled', true);
                      }
                    } else {
                      _showResultDialog('Perangkat tidak mendukung biometrik');
                    }
                  } else {
                    settingsNotifier.setNotificationSetting('fingerprintEnabled', false);
                  }
                },
                secondary: const Icon(Icons.fingerprint),
              ),

              _buildSectionHeader('notifications'.tr()),
              _buildNotificationSwitches(settings, settingsNotifier),

              _buildSectionHeader('help_others'.tr()),
              _buildSettingsTile(
                title: 'about'.tr(),
                icon: Icons.info_outline,
                onTap: () => _showAboutDialog(),
              ),
              _buildSettingsTile(
                title: 'contact_dev'.tr(),
                icon: Icons.contact_support_outlined,
                onTap: () => _showContactOptions(),
              ),
              _buildSettingsTile(
                title: 'privacy_policy'.tr(),
                icon: Icons.privacy_tip_outlined,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PrivacyPolicyScreen())),
              ),
              _buildSettingsTile(
                title: 'terms_conditions'.tr(),
                icon: Icons.gavel_outlined,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const TermsConditionsScreen())),
              ),
              _buildSettingsTile(
                title: 'rate_app'.tr(),
                icon: Icons.star_outline,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RateAppScreen())),
              ),
              _buildSettingsTile(
                title: 'share_app'.tr(),
                icon: Icons.share_outlined,
                onTap: () => SettingsService.instance.shareApp(),
              ),
              _buildSettingsTile(
                title: 'check_update'.tr(),
                icon: Icons.update,
                onTap: () async {
                  _setLoading(true);
                  final updateAvailable = await SettingsService.instance.checkForUpdates();
                  _setLoading(false);
                  if (updateAvailable) {
                    _showUpdateDialog();
                  } else {
                    _showResultDialog('Aplikasi sudah versi terbaru.');
                  }
                },
              ),
              _buildSettingsTile(
                title: '${'clear_cache'.tr()} ($_cacheSize)',
                icon: Icons.cleaning_services_outlined,
                onTap: () async {
                  _setLoading(true);
                  await SettingsService.instance.clearCache();
                  await _updateCacheSize();
                  _setLoading(false);
                  _showResultDialog('Cache berhasil dibersihkan');
                },
              ),
              _buildSettingsTile(
                title: 'reset_data'.tr(),
                icon: Icons.delete_forever,
                textColor: AppColors.danger,
                onTap: () => _showResetConfirmation(),
              ),
              const SizedBox(height: 40),
            ],
          ),
          if (_isLoading)
            Container(
              color: Colors.black26,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildSettingsTile({required String title, required IconData icon, required VoidCallback onTap, Color? textColor}) {
    return ListTile(
      leading: Icon(icon, color: textColor ?? Colors.grey[700]),
      title: Text(title, style: TextStyle(color: textColor)),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
    );
  }

  Widget _buildFontSizeSlider(SettingsState settings, SettingsNotifier notifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text('font_size'.tr(), style: const TextStyle(fontWeight: FontWeight.w500)),
        ),
        Slider(
          value: settings.fontSizeMultiplier,
          min: 0.8,
          max: 1.4,
          divisions: 3,
          label: _getFontSizeLabel(settings.fontSizeMultiplier),
          onChanged: (val) => notifier.setFontSize(val),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('small'.tr(), style: const TextStyle(fontSize: 10)),
              Text('medium'.tr(), style: const TextStyle(fontSize: 12)),
              Text('large'.tr(), style: const TextStyle(fontSize: 14)),
            ],
          ),
        ),
      ],
    );
  }

  String _getFontSizeLabel(double val) {
    if (val < 1.0) return 'small'.tr();
    if (val == 1.0) return 'medium'.tr();
    return 'large'.tr();
  }

  Widget _buildNotificationSwitches(SettingsState settings, SettingsNotifier notifier) {
    return Column(
      children: [
        SwitchListTile(
          title: Text('reminders'.tr()),
          value: settings.reminderEnabled,
          onChanged: (v) => notifier.setNotificationSetting('reminderEnabled', v),
        ),
        SwitchListTile(
          title: Text('deadlines'.tr()),
          value: settings.deadlineEnabled,
          onChanged: (v) => notifier.setNotificationSetting('deadlineEnabled', v),
        ),
        SwitchListTile(
          title: Text('tomorrow_schedule'.tr()),
          value: settings.scheduleEnabled,
          onChanged: (v) => notifier.setNotificationSetting('scheduleEnabled', v),
        ),
        SwitchListTile(
          title: Text('sound'.tr()),
          value: settings.soundEnabled,
          onChanged: (v) => notifier.setNotificationSetting('soundEnabled', v),
        ),
        SwitchListTile(
          title: Text('vibration'.tr()),
          value: settings.vibrateEnabled,
          onChanged: (v) => notifier.setNotificationSetting('vibrateEnabled', v),
        ),
      ],
    );
  }

  void _showLanguageDialog(BuildContext context, SettingsNotifier notifier) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('language'.tr()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Bahasa Indonesia'),
              leading: Radio<String>(
                value: 'id',
                groupValue: context.locale.languageCode,
                onChanged: (_) {
                  context.setLocale(const Locale('id', 'ID'));
                  notifier.setLocale(const Locale('id', 'ID'));
                  Navigator.pop(context);
                },
              ),
              onTap: () {
                context.setLocale(const Locale('id', 'ID'));
                notifier.setLocale(const Locale('id', 'ID'));
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('English'),
              leading: Radio<String>(
                value: 'en',
                groupValue: context.locale.languageCode,
                onChanged: (_) {
                  context.setLocale(const Locale('en', 'US'));
                  notifier.setLocale(const Locale('en', 'US'));
                  Navigator.pop(context);
                },
              ),
              onTap: () {
                context.setLocale(const Locale('en', 'US'));
                notifier.setLocale(const Locale('en', 'US'));
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showResultDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }

  void _showUpdateDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Tersedia'),
        content: const Text('Versi terbaru StudyFlow telah tersedia. Silakan update untuk mendapatkan fitur terbaru.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Nanti')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              SettingsService.instance.rateApp();
            },
            child: const Text('Update Sekarang'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() async {
    final packageInfo = await PackageInfo.fromPlatform();
    if (!mounted) return;
    showAboutDialog(
      context: context,
      applicationName: 'StudyFlow',
      applicationVersion: '${packageInfo.version} (${packageInfo.buildNumber})',
      applicationIcon: const Icon(Icons.auto_stories, size: 50, color: AppColors.primary),
      children: [
        const Text('Aplikasi Manajemen Belajar Mahasiswa'),
        const SizedBox(height: 10),
        const Text('Developer: StudyFlow Team'),
        const Text('© 2023 StudyFlow. All rights reserved.'),
      ],
    );
  }

  void _showContactOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.camera_alt_outlined),
            title: const Text('Instagram'),
            onTap: () => SettingsService.instance.launchURL('https://instagram.com/studyflow_app'),
          ),
          ListTile(
            leading: const Icon(Icons.chat_outlined),
            title: const Text('WhatsApp'),
            onTap: () => SettingsService.instance.launchURL('https://wa.me/6281234567890'),
          ),
          ListTile(
            leading: const Icon(Icons.code),
            title: const Text('GitHub'),
            onTap: () => SettingsService.instance.launchURL('https://github.com/studyflow/studyflow_flutter'),
          ),
        ],
      ),
    );
  }

  void _showResetConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('reset_data'.tr()),
        content: const Text('Seluruh data Anda akan dihapus permanen. Anda akan diarahkan ke halaman login.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              _setLoading(true);
              final db = await LocalDatabase.instance.database;
              await db.delete('users');
              await db.delete('schedules');
              await db.delete('tasks');
              await db.delete('notes');
              await db.delete('reminders');
              await ref.read(authProvider.notifier).logout();
              _setLoading(false);
              if (mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
              }
            },
            child: const Text('YA, HAPUS', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }
}
