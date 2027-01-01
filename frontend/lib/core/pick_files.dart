/// Chọn ảnh hoặc file thuyết minh từ máy người dùng. Trên web mở hộp chọn file của trình duyệt;
/// nơi khác (test trên VM) không có, trang nhận hàm giả thay vào.
library;

import 'api_client.dart';

export 'pick_files_stub.dart'
    if (dart.library.js_interop) 'pick_files_web.dart';

typedef PickFiles = Future<List<PickedFile>> Function({bool multiple});
