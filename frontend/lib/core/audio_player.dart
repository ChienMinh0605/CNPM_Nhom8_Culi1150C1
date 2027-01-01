/// Trình phát âm thanh. Trên web dùng thẻ audio của trình duyệt (tua, chỉnh
/// tốc độ, dùng được bàn phím và trình đọc màn hình); nơi khác (test trên VM)
/// không có.
library;

export 'audio_player_stub.dart'
    if (dart.library.js_interop) 'audio_player_web.dart';
