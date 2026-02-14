import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsState {
  final String? aiApiKey;
  final bool isDarkMode;
  final String unitSystem; // 'mg/dL' or 'mmol/L'

  const SettingsState({
    this.aiApiKey,
    this.isDarkMode = false,
    this.unitSystem = 'mg/dL',
  });

  SettingsState copyWith({
    String? aiApiKey,
    bool? isDarkMode,
    String? unitSystem,
  }) {
    return SettingsState(
      aiApiKey: aiApiKey ?? this.aiApiKey,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      unitSystem: unitSystem ?? this.unitSystem,
    );
  }
}

class SettingsNotifier extends Notifier<SettingsState> {
  @override
  SettingsState build() {
    _loadSettings();
    return const SettingsState();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    state = state.copyWith(
      aiApiKey:
          prefs.getString('ai_api_key') ??
          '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',
      isDarkMode: prefs.getBool('is_dark_mode') ?? false,
      unitSystem: prefs.getString('unit_system') ?? 'mg/dL',
    );
  }

  Future<void> setApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    if (key.isEmpty) {
      await prefs.remove('ai_api_key');
      state = state.copyWith(aiApiKey: null);
    } else {
      await prefs.setString('ai_api_key', key);
      state = state.copyWith(aiApiKey: key);
    }
  }

  Future<void> toggleDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_dark_mode', value);
    state = state.copyWith(isDarkMode: value);
  }

  Future<void> setUnitSystem(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('unit_system', value);
    state = state.copyWith(unitSystem: value);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);
