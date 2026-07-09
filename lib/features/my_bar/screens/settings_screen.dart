import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../app/locale_provider.dart';
import '../../../app/theme_provider.dart';
import '../../../l10n/generated/app_localizations.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _showComingSoon(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.settingsComingSoon)));
  }

  String _languageLabel(AppLocalizations l10n, AppLanguage language) {
    switch (language) {
      case AppLanguage.system:
        return l10n.languageSystem;
      case AppLanguage.korean:
        return l10n.languageKorean;
      case AppLanguage.english:
        return l10n.languageEnglish;
    }
  }

  Future<void> _pickLanguage(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final current = ref.read(appLanguageProvider);
    final selected = await showModalBottomSheet<AppLanguage>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final language in AppLanguage.values)
              RadioListTile<AppLanguage>(
                value: language,
                groupValue: current,
                title: Text(_languageLabel(l10n, language)),
                onChanged: (value) => Navigator.of(context).pop(value),
              ),
          ],
        ),
      ),
    );
    if (selected != null) {
      await ref.read(appLanguageProvider.notifier).set(selected);
    }
  }

  String _themeLabel(AppLocalizations l10n, AppThemeSetting setting) {
    switch (setting) {
      case AppThemeSetting.system:
        return l10n.themeSystem;
      case AppThemeSetting.light:
        return l10n.themeLight;
      case AppThemeSetting.dark:
        return l10n.themeDark;
    }
  }

  Future<void> _pickTheme(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final current = ref.read(appThemeProvider);
    final selected = await showModalBottomSheet<AppThemeSetting>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final setting in AppThemeSetting.values)
              RadioListTile<AppThemeSetting>(
                value: setting,
                groupValue: current,
                title: Text(_themeLabel(l10n, setting)),
                onChanged: (value) => Navigator.of(context).pop(value),
              ),
          ],
        ),
      ),
    );
    if (selected != null) {
      await ref.read(appThemeProvider.notifier).set(selected);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = ref.watch(appLanguageProvider);
    final themeSetting = ref.watch(appThemeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.settingsTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: _LoginCard(onTap: () => _showComingSoon(context)),
          ),
          _SectionLabel(text: l10n.settingsSectionData),
          _SettingRow(
            icon: Icons.cloud_outlined,
            title: l10n.settingsRemoteStorage,
            trailingText: l10n.settingsRemoteStorageValue,
            onTap: () => _showComingSoon(context),
          ),
          _SettingRow(
            icon: Icons.sync,
            title: l10n.settingsSyncStatus,
            trailingText: l10n.settingsSyncStatusValue,
          ),
          _SectionLabel(text: l10n.settingsSectionApp),
          _SettingRow(
            icon: Icons.language,
            title: l10n.settingsLanguage,
            trailingText: _languageLabel(l10n, language),
            showChevron: true,
            onTap: () => _pickLanguage(context, ref),
          ),
          _SettingRow(
            icon: Icons.dark_mode_outlined,
            title: l10n.settingsTheme,
            trailingText: _themeLabel(l10n, themeSetting),
            showChevron: true,
            onTap: () => _pickTheme(context, ref),
          ),
          _SectionLabel(text: l10n.settingsSectionInfo),
          _SettingRow(
            icon: Icons.chat_bubble_outline,
            title: l10n.settingsContact,
            showChevron: true,
            onTap: () => _showComingSoon(context),
          ),
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              final version = snapshot.data?.version;
              return _SettingRow(
                icon: Icons.info_outline,
                title: l10n.settingsVersion,
                trailingText: version,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: colorScheme.outlineVariant),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person_outline,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.settingsLoginTitle,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.settingsLoginSubtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.title,
    this.trailingText,
    this.showChevron = false,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? trailingText;
  final bool showChevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      leading: Icon(icon, color: colorScheme.onSurfaceVariant),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null)
            Text(
              trailingText!,
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          if (showChevron) ...[
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right,
              size: 18,
              color: colorScheme.onSurfaceVariant,
            ),
          ],
        ],
      ),
      onTap: onTap,
    );
  }
}
