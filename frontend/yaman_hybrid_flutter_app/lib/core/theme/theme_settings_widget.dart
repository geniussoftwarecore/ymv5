// ============================================================================
// Theme Settings Widget - Phase 19
// واجهات إعدادات المظهر
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_theme_provider.dart';

/// Theme Settings Widget
class ThemeSettingsWidget extends ConsumerWidget {
  final VoidCallback? onThemeChanged;

  const ThemeSettingsWidget({this.onThemeChanged, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preference = ref.watch(currentThemePreferenceProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Title
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            'اختر المظهر | Choose Theme',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),

        // Options
        _ThemeOptionButton(
          icon: Icons.smartphone,
          label: 'اتبع النظام | System',
          isSelected: preference == ThemePreference.system,
          onTap: () {
            ref
                .read(themeNotifierProvider.notifier)
                .setTheme(ThemePreference.system);
            onThemeChanged?.call();
          },
        ),
        const SizedBox(height: 8),
        _ThemeOptionButton(
          icon: Icons.light_mode,
          label: 'الوضع الفاتح | Light',
          isSelected: preference == ThemePreference.light,
          onTap: () {
            ref
                .read(themeNotifierProvider.notifier)
                .setTheme(ThemePreference.light);
            onThemeChanged?.call();
          },
        ),
        const SizedBox(height: 8),
        _ThemeOptionButton(
          icon: Icons.dark_mode,
          label: 'الوضع الداكن | Dark',
          isSelected: preference == ThemePreference.dark,
          onTap: () {
            ref
                .read(themeNotifierProvider.notifier)
                .setTheme(ThemePreference.dark);
            onThemeChanged?.call();
          },
        ),
      ],
    );
  }
}

/// Theme Option Button
class _ThemeOptionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeOptionButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey.shade300,
              width: isSelected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(8),
            color: isSelected
                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
                : Colors.transparent,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey.shade700,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_circle,
                  color: Theme.of(context).colorScheme.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Theme Toggle Button (for AppBar)
class ThemeToggleButton extends ConsumerWidget {
  final Color? color;

  const ThemeToggleButton({this.color, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(isDarkModeProvider);

    return IconButton(
      icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
      color: color,
      onPressed: () {
        ref.read(themeNotifierProvider.notifier).toggleTheme();
      },
      tooltip: isDarkMode ? 'الوضع الفاتح' : 'الوضع الداكن',
    );
  }
}

/// Theme Settings Screen
class ThemeSettingsScreen extends ConsumerWidget {
  const ThemeSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('إعدادات المظهر')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Settings
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ThemeSettingsWidget(
                  onThemeChanged: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم تغيير المظهر'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Color Palette Preview
            _ColorPalettePreview(),
          ],
        ),
      ),
    );
  }
}

/// Color Palette Preview
class _ColorPalettePreview extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'لوحة الألوان | Color Palette',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _ColorBox(color: colorScheme.primary, label: 'Primary'),
                _ColorBox(color: colorScheme.secondary, label: 'Secondary'),
                _ColorBox(color: colorScheme.tertiary, label: 'Tertiary'),
                _ColorBox(color: colorScheme.error, label: 'Error'),
                _ColorBox(color: colorScheme.surface, label: 'Surface'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Color Box
class _ColorBox extends StatelessWidget {
  final Color color;
  final String label;

  const _ColorBox({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: Colors.grey.shade400, width: 1),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}
