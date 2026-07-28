import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsState {
  final ThemeMode themeMode;
  final Locale locale;
  final double fontSizeMultiplier;
  final bool autoSync;
  final bool reminderEnabled;
  final bool deadlineEnabled;
  final bool scheduleEnabled;
  final bool soundEnabled;
  final bool vibrateEnabled;
  final bool fingerprintEnabled;

  SettingsState({
    this.themeMode = ThemeMode.system,
    this.locale = const Locale('id', 'ID'),
    this.fontSizeMultiplier = 1.0,
    this.autoSync = true,
    this.reminderEnabled = true,
    this.deadlineEnabled = true,
    this.scheduleEnabled = true,
    this.soundEnabled = true,
    this.vibrateEnabled = true,
    this.fingerprintEnabled = false,
  });

  SettingsState copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    double? fontSizeMultiplier,
    bool? autoSync,
    bool? reminderEnabled,
    bool? deadlineEnabled,
    bool? scheduleEnabled,
    bool? soundEnabled,
    bool? vibrateEnabled,
    bool? fingerprintEnabled,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      fontSizeMultiplier: fontSizeMultiplier ?? this.fontSizeMultiplier,
      autoSync: autoSync ?? this.autoSync,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      deadlineEnabled: deadlineEnabled ?? this.deadlineEnabled,
      scheduleEnabled: scheduleEnabled ?? this.scheduleEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrateEnabled: vibrateEnabled ?? this.vibrateEnabled,
      fingerprintEnabled: fingerprintEnabled ?? this.fingerprintEnabled,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(SettingsState()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    
    final isDarkMode = prefs.getBool('isDarkMode');
    final langCode = prefs.getString('languageCode') ?? 'id';
    final countryCode = prefs.getString('countryCode') ?? 'ID';
    final fontSize = prefs.getDouble('fontSizeMultiplier') ?? 1.0;
    final autoSync = prefs.getBool('autoSync') ?? true;
    final reminder = prefs.getBool('reminderEnabled') ?? true;
    final deadline = prefs.getBool('deadlineEnabled') ?? true;
    final schedule = prefs.getBool('scheduleEnabled') ?? true;
    final sound = prefs.getBool('soundEnabled') ?? true;
    final vibrate = prefs.getBool('vibrateEnabled') ?? true;
    final fingerprint = prefs.getBool('fingerprintEnabled') ?? false;

    state = SettingsState(
      themeMode: isDarkMode == null ? ThemeMode.system : (isDarkMode ? ThemeMode.dark : ThemeMode.light),
      locale: Locale(langCode, countryCode),
      fontSizeMultiplier: fontSize,
      autoSync: autoSync,
      reminderEnabled: reminder,
      deadlineEnabled: deadline,
      scheduleEnabled: schedule,
      soundEnabled: sound,
      vibrateEnabled: vibrate,
      fingerprintEnabled: fingerprint,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    if (mode == ThemeMode.system) {
      await prefs.remove('isDarkMode');
    } else {
      await prefs.setBool('isDarkMode', mode == ThemeMode.dark);
    }
  }

  Future<void> setLocale(Locale locale) async {
    state = state.copyWith(locale: locale);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('languageCode', locale.languageCode);
    if (locale.countryCode != null) {
      await prefs.setString('countryCode', locale.countryCode!);
    }
  }

  Future<void> setFontSize(double multiplier) async {
    state = state.copyWith(fontSizeMultiplier: multiplier);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('fontSizeMultiplier', multiplier);
  }

  Future<void> setAutoSync(bool value) async {
    state = state.copyWith(autoSync: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('autoSync', value);
  }

  Future<void> setNotificationSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
    
    switch (key) {
      case 'reminderEnabled':
        state = state.copyWith(reminderEnabled: value);
        break;
      case 'deadlineEnabled':
        state = state.copyWith(deadlineEnabled: value);
        break;
      case 'scheduleEnabled':
        state = state.copyWith(scheduleEnabled: value);
        break;
      case 'soundEnabled':
        state = state.copyWith(soundEnabled: value);
        break;
      case 'vibrateEnabled':
        state = state.copyWith(vibrateEnabled: value);
        break;
      case 'fingerprintEnabled':
        state = state.copyWith(fingerprintEnabled: value);
        break;
    }
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
});
