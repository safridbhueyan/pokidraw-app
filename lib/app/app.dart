import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/settings/application/settings_controller.dart';
import 'theme/app_theme.dart';

class LittleArtistApp extends ConsumerWidget {
  const LittleArtistApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seedColor =
        ref.watch(appSettingsProvider.select((s) => s.themeSeedColor));

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(seedColor: seedColor),
      home: const HomeScreen(),
    );
  }
}
