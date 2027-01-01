import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api_client.dart';
import '../../core/config.dart';
import '../../core/formatters.dart';
import '../../core/session.dart';
import 'admin_shell.dart';
import 'artifact_media.dart';
import 'settings_section.dart';

const artifactStatusLabels = {
  'DRAFT': 'Nháp',
  'PENDING': 'Chờ duyệt',
  'PUBLISHED': 'Đã xuất bản',
  'UNPUBLISHED': 'Đã gỡ',
};

Widget artifactStatusBadge(Object? status) => StatusBadge(
  label: artifactStatusLabels[status] ?? '$status',
  active: status == 'PUBLISHED',
);

Future<List<Item>> loadZones(ApiClient api) async =>
    ((await api.getJson('/api/v1/zones'))['items'] as List).cast<Item>();

/// Trang in nhãn QR của một khu, hoặc mọi khu khi [zoneId] null (US23).
Uri qrLabelsUri(int? zoneId) => Uri.parse(
  '${AppConfig.apiBaseUrl}/api/v1/public/qr-labels'
  '${zoneId == null ? '' : '?zoneId=$zoneId'}',
);

/// US05 – Danh sách hồ sơ hiện vật: tìm theo mã hoặc tên, lọc theo khu và
/// trạng thái, phân trang (FR09). Quản lý, Chuyên viên, Biên tập viên xem;
/// chỉ Chuyên viên thêm được.
class ArtifactsPage extends StatefulWidget {
  const ArtifactsPage({super.key, this.api, this.session});

  final ApiClient? api;
  final Session? session;

  @override
  State<ArtifactsPage> createState() => _ArtifactsPageState();
}

class _ArtifactsPageState extends State<ArtifactsPage> {
  static const _pageSize = 20;

  late final ApiClient _api = widget.api ?? ApiClient();
  late final bool _canAdd =
      (widget.session ?? defaultSession).role == 'CURATOR';
  late final Future<List<Item>> _zones = loadZones(_api);
  final _query = TextEditingController();
  int? _zoneId;
  String? _status;
  int _page = 1;
  late Future<Item> _result = _load();

  Future<Item> _load() => _api.getJson(
    Uri(
      path: '/api/v1/artifacts',
      queryParameters: {
        if (_query.text.trim().isNotEmpty) 'q': _query.text.trim(),
        if (_zoneId != null) 'zoneId': '$_zoneId',
        if (_status != null) 'status': _status,
        'page': '$_page',
        'pageSize': '$_pageSize',
      },
    ).toString(),
  );

  void _search([int page = 1]) => setState(() {
    _page = page;
    _result = _load();
  });

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _open(String path) => GoRouter.maybeOf(context)?.go(path);

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 600;
    final fieldWidth = narrow ? double.infinity : 220.0;
    return AdminShell(
      title: 'Hồ sơ hiện vật',
      path: '/quan-tri/hien-vat',
      body: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: ListView(
            padding: EdgeInsets.all(narrow ? 16 : 32),
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: narrow ? double.infinity : 280,
                    child: TextField(
                      controller: _query,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        labelText: 'Tìm theo mã hoặc tên',
                        isDense: true,
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.search),
                          tooltip: 'Tìm',
                          onPressed: _search,
                        ),
                      ),
                      onSubmitted: (_) => _search(),
                    ),
                  ),
                  SizedBox(
                    width: fieldWidth,
                    child: FutureBuilder<List<Item>>(
                      future: _zones,
                      builder: (context, snapshot) =>
                          DropdownButtonFormField<int?>(
                            initialValue: _zoneId,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Khu trưng bày',
                              isDense: true,
                            ),
                            items: [
                              const DropdownMenuItem(
                                value: null,
                                child: Text('Tất cả khu'),
                              ),
                              for (final zone in snapshot.data ?? <Item>[])
                                DropdownMenuItem(
                                  value: zone['id'] as int,
                                  child: Text(zone['name'] as String),
                                ),
                            ],
                            onChanged: (value) {
                              _zoneId = value;
                              _search();
                            },
                          ),
                    ),
                  ),
                  SizedBox(
                    width: fieldWidth,
                    child: DropdownButtonFormField<String?>(
                      initialValue: _status,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Trạng thái',
                        isDense: true,
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Tất cả trạng thái'),
                        ),
                        for (final MapEntry(:key, :value)
                            in artifactStatusLabels.entries)
                          DropdownMenuItem(value: key, child: Text(value)),
                      ],
                      onChanged: (value) {
                        _status = value;
                        _search();
                      },
                    ),
                  ),
                  // Trang in riêng của máy chủ, theo khu đang lọc (US23).
                  OutlinedButton.icon(
                    onPressed: () => launchUrl(
                      qrLabelsUri(_zoneId),
                    ),
                    icon: const Icon(Icons.qr_code_2, size: 18),
                    label: const Text('In nhãn QR'),
                  ),
                  if (_canAdd)
                    FilledButton.icon(
                      onPressed: () => _open('/quan-tri/hien-vat/moi'),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Thêm hiện vật'),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              FutureBuilder<Item>(
                future: _result,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(40),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    );
                  }
                  if (snapshot.hasError) {
                    return _Message(
                      text: errorText(snapshot.error!),
                      action: OutlinedButton(
                        onPressed: () => _search(_page),
                        child: const Text('Thử lại'),
                      ),
                    );
                  }
                  final items = (snapshot.data!['items'] as List).cast<Item>();
                  final total = snapshot.data!['total'] as int;
                  if (items.isEmpty) {
                    return const _Message(
                      text: 'Không có hồ sơ hiện vật nào khớp.',
                    );
                  }
                  final pages = (total + _pageSize - 1) ~/ _pageSize;
                  final first = (_page - 1) * _pageSize + 1;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        child: LayoutBuilder(
                          builder: (context, constraints) =>
                              constraints.maxWidth < 760
                              ? Column(
                                  children: [
                                    for (final (i, item) in items.indexed) ...[
                                      if (i > 0) const Divider(height: 1),
                                      _tile(item),
                                    ],
                                  ],
                                )
                              : _table(items, constraints.maxWidth),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '$first–${first + items.length - 1} trong '
                              '$total hồ sơ',
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.chevron_left),
                            tooltip: 'Trang trước',
                            onPressed: _page > 1
                                ? () => _search(_page - 1)
                                : null,
                          ),
                          Text('Trang $_page/$pages'),
                          IconButton(
                            icon: const Icon(Icons.chevron_right),
                            tooltip: 'Trang sau',
                            onPressed: _page < pages
                                ? () => _search(_page + 1)
                                : null,
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _thumb(Item item, double size) {
    final cover = item['coverMediaId'];
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: cover == null
          ? SizedBox(
              width: size,
              height: size,
              child: ColoredBox(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: const Icon(Icons.museum_outlined, size: 20),
              ),
            )
          : AuthImage(
              key: ValueKey(cover),
              api: _api,
              path: '/api/v1/media/$cover/file',
              width: size,
              height: size,
            ),
    );
  }

  String _updated(Item item) =>
      formatDate(DateTime.parse(item['updatedAt'] as String).toLocal());

  Widget _table(List<Item> items, double width) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: width),
        child: DataTable(
          showCheckboxColumn: false,
          columns: const [
            DataColumn(label: Text('Ảnh')),
            DataColumn(label: Text('Mã')),
            DataColumn(label: Text('Tên hiện vật')),
            DataColumn(label: Text('Khu')),
            DataColumn(label: Text('Niên đại')),
            DataColumn(label: Text('Trạng thái')),
            DataColumn(label: Text('Cập nhật')),
          ],
          rows: [
            for (final item in items)
              DataRow(
                onSelectChanged: (_) =>
                    _open('/quan-tri/hien-vat/${item['id']}'),
                cells: [
                  DataCell(_thumb(item, 40)),
                  DataCell(Text(item['code'] as String)),
                  DataCell(
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 260),
                      child: Text(
                        item['name'] as String,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  DataCell(Text(item['zoneName'] as String)),
                  DataCell(Text(item['dating'] as String)),
                  DataCell(artifactStatusBadge(item['status'])),
                  DataCell(Text(_updated(item))),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _tile(Item item) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () => _open('/quan-tri/hien-vat/${item['id']}'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _thumb(item, 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['name'] as String,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    '${item['code']} · ${item['zoneName']}',
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  Text(
                    '${item['dating']} · Cập nhật ${_updated(item)}',
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 4),
                  artifactStatusBadge(item['status']),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(color: color),
            ),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}
