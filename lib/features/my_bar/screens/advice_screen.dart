import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/advice/advice_api.dart';
import '../../../core/feedback/device_id.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/utils/system_bar_insets.dart';
import '../../../shared/widgets/privacy_consent_section.dart';
import '../../recipes/models/recipe.dart';
import '../../recipes/providers/recipe_providers.dart';

class AdviceScreen extends ConsumerStatefulWidget {
  const AdviceScreen({super.key, this.api, this.recipes});

  final AdviceApi? api;

  /// 테스트에서 저장소 없이 목록을 넣기 위한 통로.
  final List<Recipe>? recipes;

  @override
  ConsumerState<AdviceScreen> createState() => _AdviceScreenState();
}

class _AdviceScreenState extends ConsumerState<AdviceScreen> {
  final _messageController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageFocusNode = FocusNode();
  late final AdviceApi _api = widget.api ?? AdviceApi();

  _AdviceTarget? _target;
  bool _sending = false;
  bool _collectionAccepted = false;
  bool _overseasTransferAccepted = false;

  @override
  void dispose() {
    _messageController.dispose();
    _emailController.dispose();
    _messageFocusNode.dispose();
    if (widget.api == null) _api.close();
    super.dispose();
  }

  String _platformName() {
    if (kIsWeb) return 'web';
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';
    if (Platform.isMacOS) return 'macos';
    return 'other';
  }

  Future<String?> _readAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform().timeout(
        const Duration(seconds: 2),
      );
      return info.version;
    } catch (_) {
      return null;
    }
  }

  Future<void> _pickTarget(List<Recipe> recipes) async {
    final target = await showModalBottomSheet<_AdviceTarget>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) =>
          _RecipePickerSheet(recipes: recipes, selected: _target),
    );
    if (target == null || !mounted) return;

    setState(() => _target = target);
    _messageFocusNode.requestFocus();
  }

  Future<void> _send() async {
    if (_sending) return;

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final target = _target;
    if (target == null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.adviceTargetRequired)));
      return;
    }

    final message = _messageController.text.trim();
    if (message.isEmpty) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.adviceEmptyMessage)));
      return;
    }

    if (!_collectionAccepted || !_overseasTransferAccepted) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.privacyConsentRequired)));
      return;
    }

    setState(() => _sending = true);
    final result = await _api.send(
      isRecipeRequest: target.isRecipeRequest,
      recipeId: target.recipeId,
      recipeName: target.name,
      message: message,
      email: _emailController.text.trim(),
      deviceId: await loadOrCreateDeviceId(),
      appVersion: await _readAppVersion(),
      platform: _platformName(),
    );

    if (!mounted) return;
    setState(() => _sending = false);

    if (result == AdviceSendResult.sent) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.adviceSent)));
      navigator.pop();
      return;
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(switch (result) {
            AdviceSendResult.rateLimited => l10n.adviceRateLimited,
            AdviceSendResult.invalidEmail => l10n.contactInvalidEmail,
            _ => l10n.adviceFailed,
          }),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final recipesValue = widget.recipes == null
        ? ref.watch(recipesProvider)
        : AsyncData(widget.recipes!);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.adviceTitle)),
      body: SafeArea(
        child: ListView(
          padding: bottomSafePadding(
            context,
            base: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          ),
          children: [
            Text(l10n.adviceRecipeLabel, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            recipesValue.when(
              loading: () => const _RecipePickerLoading(),
              error: (_, __) => _RecipePickerError(
                message: l10n.adviceRecipesFailed,
                onRetry: () => ref.invalidate(recipesProvider),
              ),
              data: (recipes) => _RecipePickerButton(
                label: _target?.name ?? l10n.adviceRecipeSelect,
                selected: _target != null,
                enabled: !_sending,
                onTap: () => _pickTarget(recipes),
              ),
            ),
            if (_target != null) ...[
              const SizedBox(height: 24),
              TextField(
                controller: _messageController,
                focusNode: _messageFocusNode,
                enabled: !_sending,
                maxLines: 8,
                maxLength: 2000,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.adviceMessageLabel,
                  hintText: _target!.isRecipeRequest
                      ? l10n.adviceRequestHint
                      : l10n.adviceProblemHint,
                  alignLabelWithHint: true,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                enabled: !_sending,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: l10n.contactEmailLabel,
                  hintText: l10n.contactEmailHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.contactEmailNote,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              PrivacyConsentSection(
                collectionAccepted: _collectionAccepted,
                overseasTransferAccepted: _overseasTransferAccepted,
                enabled: !_sending,
                onCollectionChanged: (value) =>
                    setState(() => _collectionAccepted = value),
                onOverseasTransferChanged: (value) =>
                    setState(() => _overseasTransferAccepted = value),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _sending ? null : _send,
                child: _sending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.adviceSend),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AdviceTarget {
  _AdviceTarget.recipe(Recipe recipe)
    : recipeId = recipe.id,
      name = recipe.name,
      isRecipeRequest = false;

  const _AdviceTarget.request(String label)
    : recipeId = null,
      name = label,
      isRecipeRequest = true;

  final String? recipeId;
  final String name;
  final bool isRecipeRequest;

  bool matches(_AdviceTarget? other) =>
      recipeId == other?.recipeId && isRecipeRequest == other?.isRecipeRequest;
}

class _RecipePickerButton extends StatelessWidget {
  const _RecipePickerButton({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: colors.outline),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                selected ? Icons.local_bar_outlined : Icons.list_alt_outlined,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(label)),
              Icon(Icons.expand_more, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecipePickerLoading extends StatelessWidget {
  const _RecipePickerLoading();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 56,
      child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
    );
  }
}

class _RecipePickerError extends StatelessWidget {
  const _RecipePickerError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(message)),
        IconButton(
          onPressed: onRetry,
          tooltip: MaterialLocalizations.of(
            context,
          ).refreshIndicatorSemanticLabel,
          icon: const Icon(Icons.refresh),
        ),
      ],
    );
  }
}

class _RecipePickerSheet extends StatefulWidget {
  const _RecipePickerSheet({required this.recipes, required this.selected});

  final List<Recipe> recipes;
  final _AdviceTarget? selected;

  @override
  State<_RecipePickerSheet> createState() => _RecipePickerSheetState();
}

class _RecipePickerSheetState extends State<_RecipePickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sorted = [...widget.recipes]
      ..sort((a, b) => a.name.compareTo(b.name));
    final query = _query.trim().toLowerCase();
    final visible = query.isEmpty
        ? sorted
        : sorted.where((recipe) => recipe.name.toLowerCase().contains(query));
    final request = _AdviceTarget.request(l10n.adviceRecipeRequest);

    return FractionallySizedBox(
      heightFactor: 0.82,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.adviceRecipeLabel,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  autofocus: false,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: l10n.adviceRecipeSearch,
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                ListTile(
                  leading: const Icon(Icons.add_circle_outline),
                  title: Text(
                    l10n.adviceRecipeRequest,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  trailing: request.matches(widget.selected)
                      ? const Icon(Icons.check)
                      : null,
                  onTap: () => Navigator.of(context).pop(request),
                ),
                const Divider(height: 1),
                for (final recipe in visible)
                  ListTile(
                    leading: const Icon(Icons.local_bar_outlined),
                    title: Text(recipe.name),
                    trailing: recipe.id == widget.selected?.recipeId
                        ? const Icon(Icons.check)
                        : null,
                    onTap: () =>
                        Navigator.of(context).pop(_AdviceTarget.recipe(recipe)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
