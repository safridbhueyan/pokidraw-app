import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../application/settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final ctrl = ref.read(appSettingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Parent Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Studio Preferences',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  title: const Text('Autosave Drawings'),
                  subtitle: const Text('Save progress automatically offline'),
                  value: settings.autosaveEnabled,
                  onChanged: ctrl.setAutosaveEnabled,
                ),
                SwitchListTile(
                  title: const Text('Sound Effects'),
                  subtitle: const Text('Playful audio feedback'),
                  value: settings.soundEnabled,
                  onChanged: ctrl.setSoundEnabled,
                ),
                const Divider(),
                ListTile(
                  title: const Text('Bucket Fill Tolerance'),
                  subtitle: Text(
                    'Current sensitivity: ${settings.fillTolerance} (higher fills closer to black lines)',
                  ),
                ),
                Slider(
                  value: settings.fillTolerance.toDouble(),
                  min: 12,
                  max: 96,
                  divisions: 14,
                  label: '${settings.fillTolerance}',
                  onChanged: (v) => ctrl.setFillTolerance(v.round()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'App Theme Color',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  children: List.generate(
                    AppSettingsState.themeSeeds.length,
                    (i) {
                      final color = AppSettingsState.themeSeeds[i];
                      final selected = settings.themeIndex == i;
                      return GestureDetector(
                        onTap: () => ctrl.setThemeIndex(i),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected
                                  ? AppColors.textPrimary
                                  : Colors.white,
                              width: selected ? 4 : 2,
                            ),
                          ),
                          child: selected
                              ? const Icon(Icons.check_rounded, color: Colors.white)
                              : null,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceSoft,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.outline),
            ),
            child: const Row(
              children: [
                Icon(Icons.verified_user_rounded, color: AppColors.success, size: 32),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '100% Offline & Child-Safe: No ads, no accounts, no tracking, and all artwork stays securely on this device.',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
