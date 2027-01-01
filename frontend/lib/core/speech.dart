/// Nghe và đọc tiếng Việt bằng trình duyệt (Web Speech API). Trình duyệt nào
/// không có thì [canListen], [canSpeak] là false và giao diện ẩn nút.
library;

export 'speech_stub.dart' if (dart.library.js_interop) 'speech_web.dart';
