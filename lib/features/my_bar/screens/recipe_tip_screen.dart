import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/feedback/device_id.dart';
import '../../../core/feedback/feedback_api.dart';
import '../../../core/feedback/recipe_tip_api.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/utils/system_bar_insets.dart';
import '../../recipes/models/recipe.dart';
import '../../recipes/providers/recipe_providers.dart';

/// 레시피에 대한 훈수를 보내는 화면.
///
/// 맨 위에서 어떤 레시피 이야기인지 고르고, 고르지 않으면 새 레시피
/// 요청으로 본다. 반영될 때 남길 이름은 선택이다.
class RecipeTipScreen extends ConsumerStatefulWidget {
  const RecipeTipScreen({super.key, this.api, this.initialRecipeId});

  /// 테스트에서 가짜 API를 넣기 위한 통로.
  final RecipeTipApi? api;

  /// 레시피 상세에서 바로 들어온 경우 그 레시피를 미리 골라둔다.
  final String? initialRecipeId;

  @override
  ConsumerState<RecipeTipScreen> createState() => _RecipeTipScreenState();
}

class _RecipeTipScreenState extends ConsumerState<RecipeTipScreen> {
  final _messageController = TextEditingController();
  final _creditController = TextEditingController();
  late final RecipeTipApi _api = widget.api ?? RecipeTipApi();

  /// null 이면 새 레시피 추가 요청이다.
  String? _recipeId;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _recipeId = widget.initialRecipeId;
  }

  @override
  void dispose() {
    _messageController.dispose();
    _creditController.dispose();
    // 화면이 직접 만든 클라이언트만 닫는다.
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

  /// 앱 버전은 참고 정보일 뿐이다. 읽다가 막혀도 훈수는 나가야 한다.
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

  Future<void> _send(List<Recipe> recipes) async {
    if (_sending) return;

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final message = _messageController.text.trim();
    if (message.isEmpty) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.tipEmptyMessage)));
      return;
    }

    setState(() => _sending = true);

    // 고른 레시피의 이름도 함께 보낸다. 앱에만 있는 레시피는 서버가
    // id 만으로는 어떤 레시피인지 알 수 없다.
    final selectedId = _recipeId;
    String? recipeName;
    if (selectedId != null) {
      for (final recipe in recipes) {
        if (recipe.id == selectedId) {
          recipeName = recipe.name;
          break;
        }
      }
    }

    final result = await _api.send(
      message: message,
      deviceId: await loadOrCreateDeviceId(),
      recipeId: selectedId,
      recipeName: recipeName,
      creditName: _creditController.text.trim(),
      appVersion: await _readAppVersion(),
      platform: _platformName(),
    );

    if (!mounted) return;
    setState(() => _sending = false);

    if (result == FeedbackSendResult.sent) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.tipSent)));
      navigator.pop();
      return;
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(switch (result) {
            FeedbackSendResult.rateLimited => l10n.tipRateLimited,
            _ => l10n.tipFailed,
          }),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // 레시피를 아직 못 읽었어도 글은 쓸 수 있어야 하므로 빈 목록으로 둔다.
    final recipes = ref.watch(recipesProvider).value ?? const <Recipe>[];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tipTitle)),
      body: SafeArea(
        child: ListView(
          padding: bottomSafePadding(
            context,
            base: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          ),
          children: [
            Text(
              l10n.tipIntro,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String?>(
              value: _recipeId,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.tipRecipeLabel,
                border: const OutlineInputBorder(),
              ),
              items: [
                // 맨 처음은 새 레시피 요청이다.
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text(l10n.tipRecipeNewRequest),
                ),
                for (final recipe in recipes)
                  DropdownMenuItem<String?>(
                    value: recipe.id,
                    child: Text(recipe.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: _sending
                  ? null
                  : (value) => setState(() => _recipeId = value),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _messageController,
              enabled: !_sending,
              maxLines: 7,
              maxLength: 2000,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.tipMessageLabel,
                hintText: l10n.tipMessageHint,
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _creditController,
              enabled: !_sending,
              maxLength: 40,
              decoration: InputDecoration(
                labelText: l10n.tipCreditLabel,
                hintText: l10n.tipCreditHint,
                border: const OutlineInputBorder(),
              ),
            ),
            Text(
              l10n.tipCreditNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _sending ? null : () => _send(recipes),
              child: _sending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.tipSend),
            ),
          ],
        ),
      ),
    );
  }
}
