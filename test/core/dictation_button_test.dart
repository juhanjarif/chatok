import 'dart:convert';

import 'package:chatok/core/widgets/dictation_button.dart';
import 'package:chatok/features/fields/presentation/pages/field_editor_page.dart';
import 'package:chatok/features/soil/presentation/pages/soil_test_page.dart';
import 'package:chatok/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speech_to_text/speech_recognition_result.dart';

const _channel = MethodChannel('plugin.csdcorp.com/speech_to_text');

Future<void> _event(WidgetTester tester, String method, String value) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    _channel.name,
    const StandardMethodCodec().encodeMethodCall(MethodCall(method, value)),
    (_) {},
  );
}

Future<void> _result(WidgetTester tester, String text) async {
  final result = SpeechRecognitionResult.init([
    SpeechRecognitionWords(text, null, 1),
  ], ResultType.finalResult);
  await _event(tester, 'textRecognition', jsonEncode(result));
  await _event(tester, 'notifyStatus', 'done');
  await tester.pumpAndSettle();
}

Widget _app(Widget home, {Locale locale = const Locale('en')}) {
  return ProviderScope(
    child: MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: home,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <MethodCall>[];
  var available = true;
  setUp(() {
    calls.clear();
    available = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          calls.add(call);
          return switch (call.method) {
            'initialize' => available,
            'listen' => true,
            _ => null,
          };
        });
  });

  testWidgets('unavailable speech leaves the field name editable', (
    tester,
  ) async {
    available = false;
    await tester.pumpWidget(_app(const FieldEditorPage()));
    await tester.enterText(find.byType(TextFormField), 'Existing plot');
    await tester.tap(find.byType(DictationButton));
    await tester.pumpAndSettle();
    expect(find.textContaining('Voice input is unavailable'), findsOneWidget);
    await tester.tap(find.text('Close').last);
    await tester.pumpAndSettle();
    expect(find.text('Existing plot'), findsOneWidget);
  });

  testWidgets(
    'uses the app language and applies field name after confirmation',
    (tester) async {
      await tester.pumpWidget(
        _app(const FieldEditorPage(), locale: const Locale('bn')),
      );
      await tester.enterText(find.byType(TextFormField), 'Existing plot');
      await tester.tap(find.byType(DictationButton));
      await tester.pumpAndSettle();
      expect(
        calls
            .lastWhere((call) => call.method == 'listen')
            .arguments['localeId'],
        'bn-BD',
      );
      await _event(tester, 'notifyStatus', 'listening');
      await tester.pumpAndSettle();
      await tester.tap(find.text('শোনা বন্ধ করুন'));
      await tester.pump();
      expect(calls.any((call) => call.method == 'stop'), isTrue);
      await _result(tester, 'উত্তরের জমি');
      expect(find.text('Existing plot'), findsOneWidget);
      await tester.tap(find.text('লেখাটি ব্যবহার করুন'));
      await tester.pumpAndSettle();
      expect(find.text('উত্তরের জমি'), findsOneWidget);
    },
  );

  testWidgets(
    'manual soil dictation rejects out-of-range values and supports retry',
    (tester) async {
      await tester.pumpWidget(_app(const SoilTestPage(fieldId: 'field-north')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enter values yourself'));
      await tester.pumpAndSettle();

      final ph = find.byType(DictationButton).first;
      await tester.ensureVisible(ph);
      await tester.tap(ph);
      await tester.pumpAndSettle();
      expect(
        calls
            .lastWhere((call) => call.method == 'listen')
            .arguments['localeId'],
        'en-US',
      );
      await _result(tester, '27');
      await tester.tap(find.text('Use text'));
      await tester.pumpAndSettle();
      expect(find.text('6.8'), findsOneWidget);

      await tester.tap(ph);
      await tester.pumpAndSettle();
      await _result(tester, 'six point five');
      await tester.tap(find.text('Use text'));
      await tester.pumpAndSettle();
      expect(find.text('6.5'), findsOneWidget);
      expect(find.text('1.2'), findsOneWidget);

      await tester.tap(ph);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('6.5'), findsOneWidget);
    },
  );
}
