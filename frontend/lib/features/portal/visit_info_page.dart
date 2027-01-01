import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/formatters.dart';
import '../../core/portal_theme.dart';
import '../../core/theme.dart';
import 'portal_shell.dart';

/// Thông tin tham quan (FR29): giá vé, giờ mở cửa, khung giờ, ngày đóng cửa
/// sắp tới và địa chỉ.
class VisitInfoPage extends StatefulWidget {
  const VisitInfoPage({super.key, this.api});

  final ApiClient? api;

  @override
  State<VisitInfoPage> createState() => _VisitInfoPageState();
}

class _VisitInfoPageState extends State<VisitInfoPage> {
  late final ApiClient _api = widget.api ?? ApiClient();
  late Future<Map<String, dynamic>> _info = _load();

  Future<Map<String, dynamic>> _load() =>
      _api.getJson('/api/v1/public/visit-info');

  @override
  Widget build(BuildContext context) {
    return PortalShell(
      paper: true,
      body: Loaded(
        future: _info,
        onRetry: () => setState(() {
          _info = _load();
        }),
        builder: (info) =>
            Builder(builder: (context) => _content(context, info)),
      ),
    );
  }

  Widget _content(BuildContext context, Map<String, dynamic> info) {
    final theme = Theme.of(context);
    final muted = TextStyle(color: theme.colorScheme.onSurfaceVariant);
    List<Map<String, dynamic>> list(String key) =>
        (info[key] as List? ?? const []).cast();
    final types = list('ticketTypes').where((t) => t['active'] != false);
    final slots = list('timeSlots');
    final closed = list('closedDays');

    Widget block(String title, List<Widget> children) => Container(
      padding: const EdgeInsets.only(top: 16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: dcsvInk)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        sectionTitle(
          context,
          'Thông tin tham quan',
          subtitle:
              'Giờ mở cửa, bảng giá vé, lịch đóng cửa và hướng dẫn vào cổng',
          action: FilledButton.icon(
            onPressed: () => context.go('/mua-ve'),
            icon: const Icon(Icons.confirmation_number_outlined, size: 18),
            label: const Text('Mua vé'),
          ),
        ),
        CardGrid(
          minWidth: 440,
          children: [
            block('Giờ mở cửa', [
              if (slots.isEmpty)
                Text('Chưa có khung giờ tham quan.', style: muted)
              else ...[
                Text(
                  '${slots.first['startTime']} – ${slots.last['endTime']} hằng ngày',
                  style: galleryHeading(
                    theme.textTheme.titleLarge,
                    color: cinnabar,
                    fontSize: 21,
                  ),
                ),
                const SizedBox(height: 12),
                Text('Khung giờ vào cửa', style: muted),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final slot in slots)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: dcsvSurfaceWarm,
                          borderRadius: BorderRadius.zero,
                          border: Border.all(
                            color: dcsvGold.withValues(alpha: 0.65),
                          ),
                        ),
                        child: Text(
                          '${slot['startTime']} – ${slot['endTime']}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: dcsvInk,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ]),
            block('Giá vé', [
              if (types.isEmpty) Text('Chưa có loại vé.', style: muted),
              for (final (index, type) in types.indexed) ...[
                if (index > 0) const Divider(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${type['name']}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: dcsvInk,
                            ),
                          ),
                          if ('${type['audience'] ?? ''}'.isNotEmpty)
                            Text('${type['audience']}', style: muted),
                        ],
                      ),
                    ),
                    Text(
                      formatVnd(type['price'] as int),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: cinnabar,
                      ),
                    ),
                  ],
                ),
              ],
            ]),
            block('Ngày đóng cửa sắp tới', [
              if (closed.isEmpty)
                Text('Không có ngày đóng cửa nào sắp tới', style: muted),
              for (final day in closed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: formatDate(DateTime.parse('${day['date']}')),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        if ('${day['reason'] ?? ''}'.isNotEmpty)
                          TextSpan(text: ' – ${day['reason']}'),
                      ],
                    ),
                  ),
                ),
            ]),
            block('Hướng dẫn vào cổng', [
              const Text(
                'Đặt vé trực tuyến và xuất trình mã QR điện tử ngay tại cổng '
                'đón tiếp trong ngày tham quan.',
                style: TextStyle(fontWeight: FontWeight.w500, height: 1.5),
              ),
              const SizedBox(height: 10),
              Text(
                'Mỗi đơn vé có một mã QR duy nhất cho cả đoàn, chỉ soát một '
                'lần hợp lệ đúng ngày đã đặt.',
                style: muted.copyWith(fontSize: 13, height: 1.5),
              ),
            ]),
          ],
        ),
      ],
    );
  }
}
