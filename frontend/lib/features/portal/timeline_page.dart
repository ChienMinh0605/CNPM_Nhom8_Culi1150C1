import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/formatters.dart';
import '../../core/heritage_ornaments.dart';
import '../../core/theme.dart';
import 'portal_shell.dart';
import 'public_image.dart';

/// Dòng thời gian (US23, FR47): kéo trục, hiện vật của mốc đó hiện ra. Các
/// hiện vật cách đều nhau vì niên đại trải từ 400.000 năm trước đến thế kỷ 20.
class TimelinePage extends StatefulWidget {
  const TimelinePage({super.key, this.code, this.api});

  /// Mã hiện vật mở sẵn (?ma=), để bấm Quay lại thì về đúng mốc đang xem.
  final String? code;
  final ApiClient? api;

  @override
  State<TimelinePage> createState() => _TimelinePageState();
}

class _TimelinePageState extends State<TimelinePage> {
  late final ApiClient _api = widget.api ?? ApiClient();
  late Future<Map<String, dynamic>> _timeline = _load();

  Future<Map<String, dynamic>> _load() =>
      _api.getJson('/api/v1/public/timeline');

  @override
  Widget build(BuildContext context) {
    return PortalShell(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          sectionTitle(
            context,
            'Dòng thời gian',
            subtitle:
                'Kéo trục thời gian hoặc chọn một thời kỳ để xem hiện vật',
          ),
          Loaded(
            future: _timeline,
            onRetry: () => setState(() {
              _timeline = _load();
            }),
            builder: (json) {
              final items = (json['items'] as List)
                  .cast<Map<String, dynamic>>();
              return items.isEmpty
                  ? const NotFoundMessage(
                      'Chưa có hiện vật trên dòng thời gian',
                    )
                  : _Timeline(items: items, code: widget.code);
            },
          ),
        ],
      ),
    );
  }
}

/// Mã khu trong mã hiện vật: DCSV-KN-0001 -> KN.
String _zoneCode(Map<String, dynamic> item) =>
    '${item['code']}'.split('-').elementAtOrNull(1) ?? '';

class _Timeline extends StatefulWidget {
  const _Timeline({required this.items, this.code});

  final List<Map<String, dynamic>> items;
  final String? code;

  @override
  State<_Timeline> createState() => _TimelineState();
}

class _TimelineState extends State<_Timeline> {
  late int _index = _indexOf(widget.code);
  bool _dragging = false;

  List<Map<String, dynamic>> get _items => widget.items;

  int _indexOf(String? code) {
    final found = _items.indexWhere((item) => item['code'] == code);
    return found < 0 ? 0 : found;
  }

  void _show(int index) {
    setState(() => _index = index);
    if (!_dragging) _rememberInUrl();
  }

  /// Chỉ đổi địa chỉ trên trình duyệt, không dựng lại trang.
  void _rememberInUrl() => SystemNavigator.routeInformationUpdated(
    uri: Uri(
      path: '/dong-thoi-gian',
      queryParameters: {'ma': '${_items[_index]['code']}'},
    ),
    replace: true,
  );

  @override
  Widget build(BuildContext context) {
    final item = _items[_index];
    final last = _items.length - 1;
    final zone = _zoneCode(item);
    final eras = <String, Map<String, dynamic>>{
      for (final it in _items.reversed) _zoneCode(it): it,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final MapEntry(key: code, value: first)
                in eras.entries.toList().reversed)
              ChoiceChip(
                avatar: CircleAvatar(backgroundColor: eraColorFor(code)),
                label: Text('${first['zoneName']}'),
                selected: code == zone,
                showCheckmark: false,
                onSelected: (_) => _show(_items.indexOf(first)),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (last > 0)
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 10,
              trackShape: _EraTrack([
                for (final it in _items) eraColorFor(_zoneCode(it)),
              ]),
              thumbColor: eraColorFor(zone),
              overlayColor: eraColorFor(zone).withValues(alpha: 0.14),
              tickMarkShape: SliderTickMarkShape.noTickMark,
              showValueIndicator: ShowValueIndicator.never,
            ),
            child: Slider(
              max: last.toDouble(),
              divisions: last,
              value: _index.toDouble(),
              semanticFormatterCallback: (value) {
                final it = _items[value.round()];
                return '${_years(it)}, ${it['name']}';
              },
              onChangeStart: (_) => _dragging = true,
              onChanged: (value) => _show(value.round()),
              onChangeEnd: (_) {
                setState(() => _dragging = false);
                _rememberInUrl();
              },
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final it in [_items.first, _items.last])
              Text(
                _years(it),
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: dcsvInkMuted),
              ),
          ],
        ),
        const SizedBox(height: 20),
        _Milestone(
          item: item,
          position: '${_index + 1}/${_items.length}',
          // Đang kéo thì chưa tải ảnh, để lướt qua 60 mốc không tải 60 ảnh.
          showImage: !_dragging,
          onPrevious: _index > 0 ? () => _show(_index - 1) : null,
          onNext: _index < last ? () => _show(_index + 1) : null,
        ),
      ],
    );
  }
}

String _years(Map<String, dynamic> item) =>
    formatYears(item['yearFrom'] as int, item['yearTo'] as int);

/// Trục thời gian: mỗi đoạn một màu thời kỳ, mỗi hiện vật một chấm.
class _EraTrack extends SliderTrackShape with BaseSliderTrackShape {
  const _EraTrack(this.colors);

  final List<Color> colors;

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
    );
    final step = rect.width / (colors.length - 1);
    final canvas = context.canvas;
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(rect.inflate(3), const Radius.circular(8)),
    );
    for (final (i, color) in colors.indexed) {
      final x = rect.left + i * step;
      canvas.drawRect(
        Rect.fromLTRB(x - step / 2 - 0.5, rect.top, x + step / 2, rect.bottom),
        Paint()..color = color,
      );
    }
    final dot = Paint()..color = Colors.white.withValues(alpha: 0.75);
    for (var i = 0; i < colors.length; i++) {
      canvas.drawCircle(Offset(rect.left + i * step, rect.center.dy), 1.5, dot);
    }
    canvas.restore();
  }
}

/// Hiện vật của mốc đang chọn: ảnh, mốc năm, tên, niên đại ghi theo nguồn.
class _Milestone extends StatelessWidget {
  const _Milestone({
    required this.item,
    required this.position,
    required this.showImage,
    required this.onPrevious,
    required this.onNext,
  });

  final Map<String, dynamic> item;
  final String position;
  final bool showImage;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final zone = _zoneCode(item);
    final cover = item['coverMediaId'];
    final image = AspectRatio(
      aspectRatio: 3 / 2,
      child: showImage && cover != null
          ? publicImage('/media/$cover/file')
          : ZoneFallbackArtwork(code: zone),
    );
    final text = Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _years(item),
            style: serifHeading(
              theme.textTheme.headlineLarge,
              color: eraColorFor(zone),
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Text('${item['name']}', style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            '${item['zoneName']} · ${item['dating']}',
            style: theme.textTheme.bodySmall?.copyWith(color: dcsvInkMuted),
          ),
          const SizedBox(height: 12),
          Text(
            '${item['summary'] ?? ''}',
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton(
                onPressed: () => context.go('/hien-vat/${item['code']}'),
                child: const Text('Đọc và nghe câu chuyện'),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Mốc trước',
                    color: dcsvCrimson,
                    icon: const Icon(Icons.chevron_left),
                    onPressed: onPrevious,
                  ),
                  Text(position),
                  IconButton(
                    tooltip: 'Mốc sau',
                    color: dcsvCrimson,
                    icon: const Icon(Icons.chevron_right),
                    onPressed: onNext,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    return Card(
      child: LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth < 760
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [image, text],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: image),
                  Expanded(child: text),
                ],
              ),
      ),
    );
  }
}
