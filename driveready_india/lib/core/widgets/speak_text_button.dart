import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/localization/generated/app_localizations.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/design_tokens.dart';
import '../services/app_providers.dart';
import '../services/tts_service.dart';

class SpeakTextButton extends ConsumerWidget {
  const SpeakTextButton({
    super.key,
    required this.textToRead,
    this.compact = false,
  });

  final String textToRead;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppSettingsState settings = ref.watch(appSettingsProvider);
    final TtsService ttsService = ref.watch(ttsServiceProvider);

    return ValueListenableBuilder<bool>(
      valueListenable: ttsService.isSpeaking,
      builder: (BuildContext context, bool speaking, Widget? _) {
        final String label = speaking
            ? l10n.stopListeningAction
            : l10n.listenAloudAction;

        if (compact) {
          return Semantics(
            button: true,
            label: label,
            child: IconButton(
              tooltip: label,
              constraints: const BoxConstraints(
                minWidth: AppAccessibility.minTapTarget,
                minHeight: AppAccessibility.minTapTarget,
              ),
              onPressed: () {
                if (speaking) {
                  ttsService.stop();
                } else {
                  ttsService.speak(
                    text: textToRead,
                    languageCode: settings.languageCode,
                  );
                }
              },
              icon: Icon(
                speaking
                    ? Icons.stop_circle_outlined
                    : Icons.volume_up_rounded,
                color: speaking ? AppColors.danger : AppColors.accent,
              ),
            ),
          );
        }

        return Semantics(
          button: true,
          label: label,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(
                AppAccessibility.minTapTarget,
                AppAccessibility.minTapTarget,
              ),
            ),
            onPressed: () {
              if (speaking) {
                ttsService.stop();
              } else {
                ttsService.speak(
                  text: textToRead,
                  languageCode: settings.languageCode,
                );
              }
            },
            icon: Icon(
              speaking ? Icons.stop_circle_outlined : Icons.volume_up_rounded,
              size: 18,
              color: speaking ? AppColors.danger : AppColors.accent,
            ),
            label: Text(label),
          ),
        );
      },
    );
  }
}
