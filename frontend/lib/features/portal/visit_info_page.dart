import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/formatters.dart';
import '../../core/heritage_ornaments.dart';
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
      body: Loaded(
        future: _info,
        onRetry: () => setState(() { _info = _load(); }),
        builder: (info) => _content(context, info),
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
    final address = info['address'] as String? ?? '';

    Widget block(String title, IconData icon, List<Widget> children) => Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: const BoxDecoration(
              color: dcsvSurfaceWarm,
              border: Border(bottom: BorderSide(color: dcsvBorder)),
            ),
            child: Row(
              children: [
                Icon(icon, size: 20, color: dcsvCrimson),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: serifHeading(
                      theme.textTheme.titleMedium,
                      fontSize: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        sectionTitle(
          context,
          'Thông tin tham quan',
          subtitle: 'Giờ mở cửa, bảng giá vé, lịch đóng cửa và địa chỉ bảo tàng',
          action: FilledButton.icon(
            onPressed: () => context.go('/mua-ve'),
            icon: const Icon(Icons.confirmation_number_outlined, size: 18),
            label: const Text('Mua vé'),
          ),
        ),
        const HeritageDivider(),
        const SizedBox(height: 20),
        CardGrid(
          minWidth: 340,
          children: [
            block('Giờ mở cửa', Icons.schedule, [
              if (slots.isEmpty)
                Text('Chưa có khung giờ tham quan.', style: muted)
              else ...[
                Text(
                  '${slots.first['startTime']} – ${slots.last['endTime']} hằng ngày',
                  style: serifHeading(
                    theme.textTheme.titleLarge,
                    color: dcsvCrimson,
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
                          borderRadius: BorderRadius.circular(8),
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
            block('Giá vé', Icons.confirmation_number_outlined, [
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
                        color: dcsvCrimson,
                      ),
                    ),
                  ],
                ),
              ],
            ]),
            block('Ngày đóng cửa sắp tới', Icons.event_busy_outlined, [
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
            block('Địa chỉ', Icons.place_outlined, [
              Text(
                address.isEmpty ? 'Đang cập nhật.' : address,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Quý khách đặt vé trực tuyến để chọn trước khung giờ và xuất '
                'trình mã QR điện tử ngay tại cổng đón tiếp.',
                style: muted.copyWith(fontSize: 13, height: 1.5),
              ),
            ]),
          ],
        ),
      ],
    );
  }
}
