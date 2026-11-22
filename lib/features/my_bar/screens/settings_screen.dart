import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/locale_provider.dart';
import '../../../app/theme_provider.dart';
import '../../../core/sync/catalog_sync_service.dart';
import '../../../core/sync/api_config.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/utils/system_bar_insets.dart';
import '../../recipes/providers/recipe_providers.dart';
import 'advice_screen.dart';
import 'contact_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _syncing = false;

  /// Pulls the remote catalog on demand. The app already runs on its bundled
  /// catalog, so this only ever adds server-side recipes on top.
  Future<void> _syncNow() async {
    if (_syncing) return;
    setState(() => _syncing = true);

    final l10n = AppLocalizations.of(context);
    final status = await ref.read(catalogSyncServiceProvider).sync();

    if (status == CatalogSyncStatus.updated) {
      ref.invalidate(recipesProvider);
      ref.invalidate(ingredientCatalogProvider);
    }

    if (!mounted) return;
    setState(() => _syncing = false);

    final message = switch (status) {
      CatalogSyncStatus.updated => l10n.syncUpdated,
      CatalogSyncStatus.upToDate => l10n.syncUpToDate,
      CatalogSyncStatus.failed => l10n.syncFailed,
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _showComingSoon(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.settingsComingSoon)));
  }

  Future<void> _openPrivacyPolicy() async {
    var opened = false;
    try {
      opened = await launchUrl(
        ApiConfig.privacyPolicyUri,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }

    if (!mounted || opened) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.settingsPrivacyFailed)));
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

  Future<void> _pickLanguage(BuildContext context) async {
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

  Future<void> _pickTheme(BuildContext context) async {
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
  Widget build(BuildContext context) {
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
        padding: bottomSafePadding(
          context,
          base: const EdgeInsets.symmetric(vertical: 8),
        ),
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
            title: l10n.settingsSyncNow,
            subtitle: l10n.settingsSyncNowSubtitle,
            trailingText: _syncing ? l10n.syncRunning : null,
            trailing: _syncing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : null,
            onTap: _syncing ? null : _syncNow,
          ),
          _SettingRow(
            icon: Icons.storage_outlined,
            title: l10n.settingsSyncStatus,
            trailingText: l10n.settingsSyncStatusValue,
          ),
          _SectionLabel(text: l10n.settingsSectionApp),
          _SettingRow(
            icon: Icons.language,
            title: l10n.settingsLanguage,
            trailingText: _languageLabel(l10n, language),
            showChevron: true,
            onTap: () => _pickLanguage(context),
          ),
          _SettingRow(
            icon: Icons.dark_mode_outlined,
            title: l10n.settingsTheme,
            trailingText: _themeLabel(l10n, themeSetting),
            showChevron: true,
            onTap: () => _pickTheme(context),
          ),
          _SectionLabel(text: l10n.settingsSectionInfo),
          _SettingRow(
            icon: Icons.chat_bubble_outline,
            title: l10n.settingsContact,
            showChevron: true,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ContactScreen()),
            ),
          ),
          _SettingRow(
            icon: Icons.rate_review_outlined,
            title: l10n.settingsAdvice,
            showChevron: true,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AdviceScreen()),
            ),
          ),
          _SettingRow(
            icon: Icons.privacy_tip_outlined,
            title: l10n.settingsPrivacyPolicy,
            showChevron: true,
            onTap: _openPrivacyPolicy,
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
    this.subtitle,
    this.trailingText,
    this.trailing,
    this.showChevron = false,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailingText;

  /// Replaces the chevron/!text area, e.g. with a progress spinner.
  final Widget? trailing;
  final bool showChevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      leading: Icon(icon, color: colorScheme.onSurfaceVariant),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle!,
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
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
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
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
