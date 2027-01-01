import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/portal_theme.dart';

/// Đường dẫn tới điểm [index] của lộ trình gồm các hiện vật [codes]. Lộ trình nằm
/// ngay trong đường dẫn nên gửi cho người khác hay tải lại trang đều được.
String tourPath(List<String> codes, int index) =>
    '/hien-vat/${codes[index]}?lo-trinh=${codes.join(',')}';

/// Thanh đi lần lượt các hiện vật của một lộ trình (US26, FR53).
class TourBar extends StatelessWidget {
  const TourBar({super.key, required this.codes, required this.index});

  final List<String> codes;
  final int index;

  @override
  Widget build(BuildContext context) {
    final last = index == codes.length - 1;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(
            value: (index + 1) / codes.length,
            color: goldLeaf,
            backgroundColor: lacquerLine,
            semanticsLabel: 'Tiến độ lộ trình',
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Lộ trình của bạn: điểm ${index + 1}/${codes.length}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: index == 0
                        ? null
                        : () => context.go(tourPath(codes, index - 1)),
                    child: const Text('Trước'),
                  ),
                  FilledButton(
                    onPressed: () => context.go(
                      last
                          ? '/hien-vat/${codes[index]}'
                          : tourPath(codes, index + 1),
                    ),
                    child: Text(last ? 'Kết thúc' : 'Điểm tiếp theo'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
