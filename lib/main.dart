import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:glucopatch/layout/main_layout.dart';
import 'package:glucopatch/core/theme/cyber_theme.dart';
import 'package:glucopatch/features/settings/presentation/providers/settings_provider.dart';

import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const ProviderScope(child: GlucoPatchApp()));
}

class GlucoPatchApp extends ConsumerWidget {
  const GlucoPatchApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'GlucoPatch V3',
      debugShowCheckedModeBanner: false,
      theme: CyberTheme.lightTheme,
      darkTheme: CyberTheme.darkTheme,
      themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const MainLayout(),
    );
  }
}
