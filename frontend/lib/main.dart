import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/api_client.dart';
import 'core/session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await defaultSession.restore();
  runApp(const DcsvApp());
  // Hỏi lại máy chủ xem phiên đã lưu còn dùng được không và vai trò có đổi
  // không. Token hết hạn thì ApiClient nhận 401 và tự bỏ phiên.
  if (defaultSession.token != null) {
    ApiClient()
        .getJson('/api/v1/auth/me')
        .then(defaultSession.update, onError: (_) {});
  }
}
