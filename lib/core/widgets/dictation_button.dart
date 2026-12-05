import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../l10n/l10n_extension.dart';

class DictationButton extends StatelessWidget {
  const DictationButton({
    super.key,
    required this.fieldLabel,
    required this.onResult,
  });

  final String fieldLabel;
  final ValueChanged<String>? onResult;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.mic_none_rounded),
      tooltip: '${context.l10n.dictate}: $fieldLabel',
      onPressed: onResult == null
          ? null
          : () async {
              final locale = context.isBangla ? 'bn-BD' : 'en-US';
              final result = await showDialog<String>(
                context: context,
                builder: (_) =>
                    _DictationDialog(fieldLabel: fieldLabel, locale: locale),
              );
              if (context.mounted && result != null) onResult!(result);
            },
    );
  }
}

enum _Phase { starting, listening, finishing, ready, noSpeech, unavailable }

class _DictationDialog extends StatefulWidget {
  const _DictationDialog({required this.fieldLabel, required this.locale});

  final String fieldLabel;
  final String locale;

  @override
  State<_DictationDialog> createState() => _DictationDialogState();
}

class _DictationDialogState extends State<_DictationDialog> {
  // The plugin has a single platform recognizer and one set of callbacks.
  static bool _sessionInUse = false;
  final _speech = SpeechToText();
  final _finished = Completer<_Phase>();
  _Phase _phase = _Phase.starting;
  String _transcript = '';

  @override
  void initState() {
    super.initState();
    unawaited(_listen());
  }

  void _finish(_Phase phase) {
    if (!_finished.isCompleted) _finished.complete(phase);
  }

  Future<void> _listen() async {
    if (_sessionInUse) {
      _phase = _Phase.unavailable;
      return;
    }
    _sessionInUse = true;
    var initialized = false;
    var outcome = _Phase.unavailable;
    try {
      initialized = await _speech.initialize(
        options: [SpeechToText.androidNoBluetooth],
      );
      if (initialized && mounted && !_finished.isCompleted) {
        _speech.errorListener = (error) {
          _finish(switch (error.errorMsg) {
            'error_no_match' ||
            'error_speech_timeout' ||
            'no-speech' => _Phase.noSpeech,
            _ => _Phase.unavailable,
          });
        };
        _speech.statusListener = (status) {
          if (status == SpeechToText.listeningStatus && mounted) {
            setState(() => _phase = _Phase.listening);
          }
          // The web plugin reports transcripts as interim, even at browser end.
          if (status == SpeechToText.doneStatus ||
              (kIsWeb && status == SpeechToText.notListeningStatus)) {
            _finish(_transcript.isEmpty ? _Phase.noSpeech : _Phase.ready);
          }
        };
        await _speech.listen(
          listenOptions: SpeechListenOptions(
            localeId: widget.locale,
            listenMode: ListenMode.dictation,
            listenFor: const Duration(seconds: 15),
            pauseFor: const Duration(seconds: 4),
            partialResults: kIsWeb,
          ),
          onResult: (result) {
            if ((kIsWeb || result.finalResult) && !_finished.isCompleted) {
              _transcript = result.recognizedWords.trim();
            }
          },
        );
        outcome = await _finished.future.timeout(
          const Duration(seconds: 20),
          onTimeout: () => _Phase.noSpeech,
        );
      }
    } catch (_) {
      outcome = _Phase.unavailable;
    } finally {
      _finish(outcome);
      _speech.errorListener = null;
      _speech.statusListener = null;
      try {
        if (initialized) await _speech.cancel();
      } catch (_) {
        // A disconnected recognizer may reject cleanup.
      } finally {
        _sessionInUse = false;
      }
    }
    if (mounted) setState(() => _phase = outcome);
  }

  Future<void> _stop() async {
    setState(() => _phase = _Phase.finishing);
    try {
      await _speech.stop();
    } catch (_) {
      _finish(_Phase.unavailable);
    }
  }

  @override
  void dispose() {
    _finish(_Phase.unavailable);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final message = switch (_phase) {
      _Phase.starting => l10n.voiceStarting,
      _Phase.listening => l10n.voiceListening,
      _Phase.finishing => l10n.voiceFinishing,
      _Phase.ready => _transcript,
      _Phase.noSpeech => l10n.voiceNoSpeech,
      _Phase.unavailable => l10n.voiceUnavailable,
    };
    return AlertDialog(
      title: Text(widget.fieldLabel),
      content: Semantics(liveRegion: true, child: Text(message)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(switch (_phase) {
            _Phase.noSpeech || _Phase.unavailable => l10n.close,
            _ => l10n.cancel,
          }),
        ),
        if (_phase == _Phase.listening)
          TextButton(onPressed: _stop, child: Text(l10n.voiceStop)),
        if (_phase == _Phase.ready)
          FilledButton(
            onPressed: () => Navigator.of(context).pop(_transcript),
            child: Text(l10n.voiceUse),
          ),
      ],
    );
  }
}
