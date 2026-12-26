import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/chat/widgets/voice_action_buttons.dart';
import 'package:nitido/app/transactions/voice_input/voice_record_overlay.dart';
import 'package:nitido/core/services/voice/voice_service_speech_to_text.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../../../support/app_pages.dart';

/// Does the same as the Android plugin: a permanent error and then 'done'.
class _FakeEngine implements stt.SpeechToText {
  late stt.SpeechErrorListener onErr;
  late stt.SpeechStatusListener onSt;
  late stt.SpeechResultListener onRes;
  bool listening = false;

  @override
  bool get isListening => listening;

  @override
  Future<List<stt.LocaleName>> locales() async => [
    stt.LocaleName('es_VE', 'es'),
  ];

  @override
  Future<void> stop() async => listening = false;

  @override
  Future<void> cancel() async => listening = false;

  void partial(String words) => onRes(
    SpeechRecognitionResult([SpeechRecognitionWords(words, null, 0.8)], false),
  );

  void error(String code) {
    onErr(SpeechRecognitionError(code, true));
    listening = false;
    onSt('done');
  }

  @override
  dynamic noSuchMethod(Invocation i) {
    if (i.memberName == #initialize) {
      onErr = i.namedArguments[#onError] as stt.SpeechErrorListener;
      onSt = i.namedArguments[#onStatus] as stt.SpeechStatusListener;
      return Future<bool>.value(true);
    }
    if (i.memberName == #listen) {
      onRes = i.namedArguments[#onResult] as stt.SpeechResultListener;
      listening = true;
      return Future<dynamic>.value();
    }
    return super.noSuchMethod(i);
  }
}

void main() {
  late _FakeEngine engine;
  String? result;
  var closed = false;

  Future<void> open(WidgetTester tester) async {
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    engine = _FakeEngine();
    result = null;
    closed = false;
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: Builder(
            builder: (c) => TextButton(
              onPressed: () async {
                result = await showVoiceRecordOverlay(
                  c,
                  service: SpeechToTextVoiceService(engine: engine),
                );
                closed = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(engine.listening, isTrue);
  }

  final listening = find.textContaining('LISTENING');

  for (final code in ['error_no_match', 'error_speech_timeout']) {
    testWidgets('without a voice ($code) it stops listening and lets the user '
        'retry', (tester) async {
      await open(tester);
      expect(listening, findsOneWidget);

      engine.error(code);
      await settle(tester);

      expect(listening, findsNothing);
      expect(find.text(t.nitido_ai.voice_empty_transcript), findsOneWidget);

      await tester.tap(find.text(t.nitido_ai.voice_retry));
      await settle(tester);

      expect(listening, findsOneWidget);
      expect(engine.listening, isTrue);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('other errors do not show their code', (tester) async {
    await open(tester);
    engine.error('error_audio');
    await settle(tester);

    expect(find.text(t.nitido_ai.voice_error_fallback), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an error after some words does not lose them', (tester) async {
    await open(tester);
    engine.partial('gaste 20 dolares');
    engine.error('error_network');
    await settle(tester);

    expect((closed, result), (true, 'gaste 20 dolares'));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('cancelling closes only the sheet, and drops the words', (
    tester,
  ) async {
    await open(tester);
    engine.partial('gaste 20 dolares');
    tester
        .widget<VoiceActionButtons>(find.byType(VoiceActionButtons))
        .onCancel();
    await settle(tester);

    expect((closed, result), (true, null));
    expect(find.text('open'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
