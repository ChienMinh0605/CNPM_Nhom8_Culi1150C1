import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'api_client.dart';

Future<List<PickedFile>> pickImages({bool multiple = false}) =>
    _pick('.jpg,.jpeg,.png,.webp', multiple);

Future<List<PickedFile>> pickAudio({bool multiple = false}) =>
    _pick('.mp3', multiple);

/// Dùng thẻ input file ẩn thay cho gói file_picker: chỉ cần chọn file trên web.
Future<List<PickedFile>> _pick(String accept, bool multiple) {
  final done = Completer<List<PickedFile>>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = accept
    ..multiple = multiple;
  input.onchange = (web.Event _) {
    final list = input.files;
    final files = [
      for (var i = 0; i < (list?.length ?? 0); i++) list!.item(i)!,
    ];
    Future.wait([
      for (final file in files)
        file.arrayBuffer().toDart.then(
          (buffer) => (name: file.name, bytes: buffer.toDart.asUint8List()),
        ),
    ]).then(done.complete, onError: done.completeError);
  }.toJS;
  input.oncancel = (web.Event _) {
    if (!done.isCompleted) done.complete(const []);
  }.toJS;
  input.click();
  return done.future;
}
