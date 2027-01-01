import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../checkin/check_in_page.dart' show CameraOff;
import 'portal_shell.dart';

/// Mã hiện vật nằm trong nội dung quét được (đường dẫn trên nhãn) hoặc chữ
/// khách gõ; null nếu không có. Chỉ lấy mã, không mở đường dẫn lạ.
String? artifactCodeIn(String text) =>
    RegExp(r'DCSV-[A-Z]+-\d{4,}').firstMatch(text.toUpperCase())?.group(0);

/// US23 – Quét mã QR trên nhãn cạnh hiện vật để mở bài giới thiệu (FR48).
class ScanPage extends StatefulWidget {
  const ScanPage({super.key, this.useCamera = true});

  /// Test tắt camera vì môi trường test không có camera.
  final bool useCamera;

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  late final MobileScannerController? _scanner = widget.useCamera
      ? MobileScannerController(formats: const [BarcodeFormat.qrCode])
      : null;
  final _codeField = TextEditingController();
  String? _error;
  bool _opened = false;

  @override
  void dispose() {
    _scanner?.dispose();
    _codeField.dispose();
    super.dispose();
  }

  void _open(String text) {
    if (_opened || text.trim().isEmpty) return;
    final code = artifactCodeIn(text);
    if (code == null) {
      setState(() => _error = 'Đây không phải mã hiện vật của bảo tàng');
      return;
    }
    // Camera báo liên tục cùng một mã, chỉ mở trang một lần.
    _opened = true;
    context.go('/hien-vat/$code');
  }

  @override
  Widget build(BuildContext context) {
    return PortalShell(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              sectionTitle(
                context,
                'Quét mã hiện vật',
                subtitle:
                    'Đưa mã QR trên nhãn cạnh hiện vật vào khung hình để đọc '
                    'câu chuyện của nó',
              ),
              AspectRatio(
                aspectRatio: 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: switch (_scanner) {
                    final scanner? => MobileScanner(
                      controller: scanner,
                      onDetect: (capture) =>
                          _open(capture.barcodes.firstOrNull?.rawValue ?? ''),
                      errorBuilder: (context, error) => const CameraOff(
                        text:
                            'Không mở được camera. Bạn cho phép trình duyệt '
                            'dùng camera, hoặc nhập mã hiện vật ở dưới.',
                      ),
                    ),
                    null => const CameraOff(text: 'Camera đang tắt.'),
                  },
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _codeField,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.go,
                onSubmitted: _open,
                decoration: InputDecoration(
                  labelText: 'Nhập tay mã hiện vật',
                  hintText: 'Ví dụ DCSV-KN-0002',
                  errorText: _error,
                  suffixIcon: IconButton(
                    tooltip: 'Mở hiện vật',
                    icon: const Icon(Icons.arrow_forward),
                    onPressed: () => _open(_codeField.text),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
