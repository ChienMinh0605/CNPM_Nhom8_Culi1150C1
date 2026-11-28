import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/api_client.dart';
import '../../core/formatters.dart';
import '../admin/settings_section.dart' show StatusBadge;
import 'payment_result_page.dart' show OrderDetails;
import 'portal_shell.dart';

const orderStatusLabels = {
  'PENDING': 'Chờ thanh toán',
  'PAID': 'Đã thanh toán',
  'USED': 'Đã sử dụng',
  'CANCELLED': 'Đã hủy',
};

/// Máy chủ trả giờ Việt Nam dạng `2026-11-21T09:05:00+07:00`; lấy thẳng
/// chữ số để không bị đổi theo múi giờ của máy người xem.
String _vnTime(String iso) =>
    '${iso.substring(11, 16)} ${formatDate(DateTime.parse(iso.substring(0, 10)))}';

/// US20 – Vé của tôi (FR42): các đơn của Thành viên, vé sắp dùng lên đầu.
class MyTicketsPage extends StatefulWidget {
  const MyTicketsPage({super.key, this.api});

  final ApiClient? api;

  @override
  State<MyTicketsPage> createState() => _MyTicketsPageState();
}

class _MyTicketsPageState extends State<MyTicketsPage> {
  late final ApiClient _api = widget.api ?? ApiClient();
  late Future<Map<String, dynamic>> _orders = _load();

  Future<Map<String, dynamic>> _load() => _api.getJson('/api/v1/orders/mine');

  @override
  Widget build(BuildContext context) {
    return PortalShell(
      body: Loaded(
        future: _orders,
        onRetry: () => setState(() {
          _orders = _load();
        }),
        builder: (json) => _content(context, json),
      ),
    );
  }

  Widget _content(BuildContext context, Map<String, dynamic> json) {
    final orders = (json['items'] as List).cast<Map<String, dynamic>>();
    final today = DateUtils.dateOnly(DateTime.now());
    bool upcoming(Map<String, dynamic> order) =>
        order['status'] == 'PAID' &&
        !DateTime.parse(order['visitDate'] as String).isBefore(today);
    // Máy chủ xếp ngày mới nhất trước; vé sắp tới thì ngày gần nhất lên đầu.
    final next = orders.where(upcoming).toList().reversed.toList();
    final others = orders.where((o) => !upcoming(o)).toList();

    Widget group(String title, List<Map<String, dynamic>> list) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        sectionTitle(context, title),
        CardGrid(
          minWidth: 320,
          children: [for (final order in list) _OrderCard(order: order)],
        ),
        const SizedBox(height: 24),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Vé của tôi',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 16),
        if (orders.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  const Text('Bạn chưa có vé nào'),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => context.go('/mua-ve'),
                    child: const Text('Mua vé'),
                  ),
                ],
              ),
            ),
          ),
        if (next.isNotEmpty) group('Sắp tới', next),
        if (others.isNotEmpty)
          group(next.isEmpty ? 'Tất cả đơn' : 'Các đơn khác', others),
      ],
    );
  }
}

/// Một đơn: mã, trạng thái, QR (đơn đã thanh toán) và chi tiết vé.
class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Map<String, dynamic> order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = TextStyle(color: theme.colorScheme.onSurfaceVariant);
    final code = order['code'] as String;
    final status = order['status'] as String;
    final checkedInAt = order['checkedInAt'] as String?;
    final expiresAt = order['expiresAt'] as String?;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Mã đơn $code',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                StatusBadge(
                  label: orderStatusLabels[status] ?? status,
                  active: status == 'PAID',
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (status == 'PAID' || status == 'USED')
              Center(
                // Vé đã dùng vẫn để QR nhưng mờ đi, để khỏi nhầm là còn dùng được.
                child: Opacity(
                  opacity: status == 'USED' ? 0.2 : 1,
                  child: QrImageView(
                    data: code,
                    size: 200,
                    semanticsLabel: 'Mã QR của đơn $code',
                  ),
                ),
              ),
            if (status == 'PAID') ...[
              Center(
                child: SelectableText(
                  code,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                  ),
                ),
              ),
              Text(
                'Xuất trình mã QR ở cổng vào, hoặc đọc mã trên cho nhân viên.',
                textAlign: TextAlign.center,
                style: muted,
              ),
            ],
            if (status == 'USED' && checkedInAt != null)
              Text(
                'Đã vào cổng lúc ${_vnTime(checkedInAt)}',
                textAlign: TextAlign.center,
                style: muted,
              ),
            if (status == 'PENDING' && expiresAt != null)
              Text('Đang giữ chỗ tới ${_vnTime(expiresAt)}', style: muted),
            const Divider(height: 24),
            OrderDetails(order: order),
          ],
        ),
      ),
    );
  }
}
