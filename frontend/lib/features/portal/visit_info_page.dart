import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/formatters.dart';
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
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.secondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        sectionTitle(
          context,
          'Thông tin tham quan',
          action: FilledButton(
            onPressed: () => context.go('/mua-ve'),
            child: const Text('Mua vé'),
          ),
        ),
        CardGrid(
          minWidth: 340,
          children: [
            block('Giờ mở cửa', Icons.schedule, [
              if (slots.isEmpty)
                Text('Chưa có khung giờ tham quan.', style: muted)
              else ...[
                Text(
                  '${slots.first['startTime']} – ${slots.last['endTime']} hằng ngày',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Text('Khung giờ vào cửa', style: muted),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final slot in slots)
                      Chip(
                        label: Text(
                          '${slot['startTime']} – ${slot['endTime']}',
                        ),
                      ),
                  ],
                ),
              ],
            ]),
            block('Giá vé', Icons.confirmation_number_outlined, [
              if (types.isEmpty) Text('Chưa có loại vé.', style: muted),
              for (final type in types)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${type['name']}'),
                            if ('${type['audience'] ?? ''}'.isNotEmpty)
                              Text('${type['audience']}', style: muted),
                          ],
                        ),
                      ),
                      Text(
                        formatVnd(type['price'] as int),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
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
              Text(address.isEmpty ? 'Đang cập nhật.' : address),
            ]),
          ],
        ),
      ],
    );
  }
}
