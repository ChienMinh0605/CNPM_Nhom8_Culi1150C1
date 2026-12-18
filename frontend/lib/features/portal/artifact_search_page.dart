import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/heritage_ornaments.dart';
import '../../core/theme.dart';
import 'portal_shell.dart';

const _pageSize = 12;

/// Tìm hiện vật theo từ khóa và khu (FR31). Từ khóa, khu nằm trên đường dẫn
/// (`/tim-kiem?q=&khu=`) để chia sẻ được; đổi thì chuyển sang đường dẫn mới.
class ArtifactSearchPage extends StatefulWidget {
  const ArtifactSearchPage({super.key, this.api, this.q = '', this.zoneId});

  final ApiClient? api;
  final String q;
  final int? zoneId;

  @override
  State<ArtifactSearchPage> createState() => _ArtifactSearchPageState();
}

class _ArtifactSearchPageState extends State<ArtifactSearchPage> {
  late final ApiClient _api = widget.api ?? ApiClient();
  late final _query = TextEditingController(text: widget.q);
  List<Map<String, dynamic>> _zones = const [];

  @override
  void initState() {
    super.initState();
    _loadZones();
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  // Lỗi tải khu thì bộ lọc chỉ còn "Mọi khu", tìm kiếm vẫn dùng được.
  Future<void> _loadZones() async {
    try {
      final json = await _api.getJson('/api/v1/public/zones');
      if (mounted) setState(() => _zones = (json['items'] as List).cast());
    } catch (_) {}
  }

  void _search({String? q, int? zoneId}) {
    final params = {
      if ((q ?? '').isNotEmpty) 'q': q!,
      if (zoneId != null) 'khu': '$zoneId',
    };
    context.go(
      Uri(
        path: '/tim-kiem',
        queryParameters: params.isEmpty ? null : params,
      ).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 700;
    final field = TextField(
      controller: _query,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        labelText: 'Tên hoặc mô tả hiện vật',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: IconButton(
          tooltip: 'Tìm',
          icon: const Icon(Icons.arrow_forward),
          onPressed: () =>
              _search(q: _query.text.trim(), zoneId: widget.zoneId),
        ),
      ),
      onSubmitted: (text) => _search(q: text.trim(), zoneId: widget.zoneId),
    );
    final zoneIds = _zones.map((z) => z['id']).toSet();
    final filter = DropdownButtonFormField<int?>(
      // Dựng lại khi danh sách khu về để giá trị ban đầu có hiệu lực; khu
      // trên đường dẫn chưa có trong danh sách thì tạm để trống.
      key: ValueKey(_zones.length),
      initialValue: zoneIds.contains(widget.zoneId) ? widget.zoneId : null,
      decoration: const InputDecoration(labelText: 'Khu trưng bày'),
      items: [
        const DropdownMenuItem(value: null, child: Text('Mọi khu')),
        for (final zone in _zones)
          DropdownMenuItem(
            value: zone['id'] as int,
            child: Text(zone['name'] as String? ?? ''),
          ),
      ],
      onChanged: (zoneId) => _search(q: _query.text.trim(), zoneId: zoneId),
    );
    return PortalShell(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          sectionTitle(
            context,
            'Tìm kiếm hiện vật',
            subtitle:
                'Tra cứu cổ vật theo tên, mô tả hoặc lọc theo từng khu trưng bày lịch sử',
          ),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: dcsvSurfaceWarm,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: dcsvBorder),
            ),
            child: narrow
                ? Column(
                    children: [
                      field,
                      const SizedBox(height: 12),
                      filter,
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: field),
                      const SizedBox(width: 12),
                      SizedBox(width: 280, child: filter),
                    ],
                  ),
          ),
          const SizedBox(height: 20),
          const HeritageDivider(),
          const SizedBox(height: 16),
          ArtifactResults(
            api: _api,
            q: widget.q,
            zoneId: widget.zoneId,
            showCount: true,
            emptyText:
                'Không tìm thấy hiện vật nào phù hợp. Hãy thử từ khóa khác '
                'hoặc chọn Mọi khu.',
          ),
        ],
      ),
    );
  }
}

/// Lưới hiện vật đã xuất bản theo từ khóa và khu, 12 hiện vật một trang.
class ArtifactResults extends StatefulWidget {
  const ArtifactResults({
    super.key,
    required this.api,
    this.q = '',
    this.zoneId,
    this.showCount = false,
    required this.emptyText,
  });

  final ApiClient api;
  final String q;
  final int? zoneId;
  final bool showCount;
  final String emptyText;

  @override
  State<ArtifactResults> createState() => _ArtifactResultsState();
}

class _ArtifactResultsState extends State<ArtifactResults> {
  int _page = 1;
  late Future<Map<String, dynamic>> _result = _load();

  Future<Map<String, dynamic>> _load() => widget.api.getJson(
    Uri(
      path: '/api/v1/public/artifacts',
      queryParameters: {
        if (widget.q.isNotEmpty) 'q': widget.q,
        if (widget.zoneId != null) 'zoneId': '${widget.zoneId}',
        'page': '$_page',
        'pageSize': '$_pageSize',
      },
    ).toString(),
  );

  void _goTo(int page) => setState(() {
    _page = page;
    _result = _load();
  });

  @override
  Widget build(BuildContext context) {
    return Loaded(
      future: _result,
      onRetry: () => _goTo(_page),
      builder: (json) {
        final items = (json['items'] as List).cast<Map<String, dynamic>>();
        final total = json['total'] as int? ?? items.length;
        final muted = Theme.of(context).colorScheme.onSurfaceVariant;
        if (total == 0) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              widget.emptyText,
              textAlign: TextAlign.center,
              style: TextStyle(color: muted),
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.showCount) ...[
              Text('Tìm thấy $total hiện vật', style: TextStyle(color: muted)),
              const SizedBox(height: 12),
            ],
            CardGrid(
              children: [for (final a in items) artifactCard(context, a)],
            ),
            Pager(
              page: _page,
              pages: (total + _pageSize - 1) ~/ _pageSize,
              onPage: _goTo,
            ),
          ],
        );
      },
    );
  }
}
