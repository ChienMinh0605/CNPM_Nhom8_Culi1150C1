import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

// package:web chưa có SpeechRecognition vì Chrome, Edge, Safari vẫn để tên có
// tiền tố webkit.
extension type _Recognition._(JSObject _) implements JSObject {
  external set lang(String value);
  external set onresult(JSFunction handler);
  external set onerror(JSFunction handler);
  external set onend(JSFunction handler);
  external void start();
}

const _className = 'webkitSpeechRecognition';

bool get canListen => globalContext.has(_className);

/// Nghe một câu rồi trả chữ nghe được, hoặc lời báo lỗi cho khách.
Future<({String? text, String? error})> listen() {
  final done = Completer<({String? text, String? error})>();
  void finish({String? text, String? error}) {
    if (!done.isCompleted) done.complete((text: text, error: error));
  }

  final recognition = globalContext
      .getProperty<JSFunction>(_className.toJS)
      .callAsConstructor<_Recognition>();
  recognition
    ..lang = 'vi-VN'
    ..onresult = (JSObject event) {
      final best = event
          .getProperty<JSObject>('results'.toJS)
          .getProperty<JSObject>('0'.toJS)
          .getProperty<JSObject>('0'.toJS);
      finish(text: best.getProperty<JSString>('transcript'.toJS).toDart);
    }.toJS
    ..onerror = (JSObject event) {
      finish(
        error: switch (event.getProperty<JSString>('error'.toJS).toDart) {
          'not-allowed' => 'Bạn cần cho phép trình duyệt dùng micro.',
          'audio-capture' => 'Không tìm thấy micro.',
          'no-speech' => 'Mình chưa nghe thấy gì, bạn nói lại nhé.',
          // Brave có sẵn API nhưng chặn dịch vụ nhận giọng nói của Google.
          _ =>
            'Trình duyệt này không nhận được giọng nói. Bạn gõ câu hỏi, hoặc '
                'thử Chrome, Edge, Safari.',
        },
      );
    }.toJS
    ..onend = (() => finish()).toJS
    ..start();
  return done.future;
}

web.SpeechSynthesisVoice? get _voice => web.window.speechSynthesis
    .getVoices()
    .toDart
    .where((voice) => voice.lang.toLowerCase().startsWith('vi'))
    .firstOrNull;

/// Máy có giọng đọc tiếng Việt. Danh sách giọng tải chậm nên lần gọi đầu có thể
/// là false rồi sau mới thành true.
bool get canSpeak => _voice != null;

void speak(String text, void Function() onDone) {
  stopSpeaking();
  final utterance = web.SpeechSynthesisUtterance(text)
    ..lang = 'vi-VN'
    ..voice = _voice
    ..onend = ((JSAny _) => onDone()).toJS
    ..onerror = ((JSAny _) => onDone()).toJS;
  web.window.speechSynthesis.speak(utterance);
}

void stopSpeaking() => web.window.speechSynthesis.cancel();
