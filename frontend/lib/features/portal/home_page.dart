import 'dart:math';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/portal_theme.dart';
import 'assistant_panel.dart';
import 'exhibition_public_view.dart';
import 'exhibitions_page.dart';
import 'portal_shell.dart';
import 'public_image.dart';
import 'zones_page.dart';

/// Trang chủ cổng công khai (US12, FR28): một hiện vật hiện ra từ nền then, lối
/// vào 5 khu, triển lãm đang mở, hiện vật hôm nay và ô hỏi trợ lý.
class HomePage extends StatefulWidget {
  const HomePage({super.key, this.api});

  final ApiClient? api;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final ApiClient _api = widget.api ?? ApiClient();
  late Future<Map<String, dynamic>> _home = _load();

  Future<Map<String, dynamic>> _load() => _api.getJson('/api/v1/public/home');

  @override
  Widget build(BuildContext context) {
    final gap = MediaQuery.sizeOf(context).width < 700 ? 72.0 : 128.0;
    return PortalShell(
      bleed: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Ảnh mở đầu nằm sẵn trong ứng dụng nên hiện ngay, không chờ máy chủ.
          const _Opening(),
          Loaded(
            future: _home,
            onRetry: () => setState(() {
              _home = _load();
            }),
            builder: (home) {
              List<Map<String, dynamic>> list(String key) =>
                  (home[key] as List? ?? const []).cast();
              final exhibitions = list('currentExhibitions');
              final featured = list('featuredArtifacts');
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PortalWidth(child: _ZoneRail(zones: list('zones'))),
                  SizedBox(height: gap),
                  PortalWidth(
                    child: exhibitions.isEmpty
                        ? sectionTitle(
                            context,
                            'Triển lãm',
                            subtitle: 'Hiện chưa có triển lãm đang diễn ra',
                          )
                        : _Exhibitions(exhibitions: exhibitions),
                  ),
                  if (featured.isNotEmpty) ...[
                    SizedBox(height: gap),
                    PaperSheet(
                      child: PortalWidth(
                        top: gap * 0.75,
                        bottom: gap * 0.75,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            sectionTitle(
                              context,
                              'Hôm nay mời bạn xem',
                              subtitle: 'Mỗi ngày một nhóm hiện vật khác nhau, đủ năm khu.',
                              action: OutlinedButton(
                                onPressed: () => context.go('/tim-kiem'),
                                child: const Text('Tìm hiện vật'),
                              ),
                            ),
                            CardGrid(
                              children: [
                                for (final a in featured)
                                  artifactCard(context, a),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else
                    SizedBox(height: gap),
                  const _AskBand(),
                  SizedBox(height: gap),
                  const PortalWidth(child: _Visit()),
                  SizedBox(height: gap),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Màn mở đầu: thống gốm thời Trần sáng dần lên từ nền then.
class _Opening extends StatelessWidget {
  const _Opening();

  static const _code = 'DCSV-RB-0010';

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final narrow = size.width < 900;
    final image = TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.25, end: 1),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 1600),
      curve: Curves.easeOutExpo,
      builder: (context, light, child) => Opacity(opacity: light, child: child),
      // Nền ảnh đen tuyền, nâng lên đúng màu nền then để không lộ mép ảnh.
      child: ColorFiltered(
        colorFilter: lacquerTone,
        child: Image.asset(
          'assets/images/thong_gom_tran.jpg',
          fit: BoxFit.contain,
          semanticLabel: 'Thống gốm hoa nâu thời Trần',
        ),
      ),
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Nghìn năm lịch\u00A0sử qua các cổ\u00A0vật',
            style: galleryHeading(
              null,
              color: eggshell,
              fontSize: narrow ? 42 : (size.width * 0.058).clamp(52, 88),
              height: 1.08,
            ),
          ),
        ),
        const SizedBox(height: 28),
        // Nhãn hiện vật như trong phòng trưng bày, kèm tác giả ảnh (NFR13).
        Container(
          width: min(size.width, 400),
          padding: const EdgeInsets.only(top: 16),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: lacquerLine)),
          ),
          child: const Text.rich(
            TextSpan(
              style: TextStyle(color: eggshellMuted, height: 1.6),
              children: [
                TextSpan(
                  text: 'Thống gốm hoa nâu thời Trần\n',
                  style: TextStyle(
                    color: goldLeaf,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                TextSpan(text: 'Thế kỷ 13–14, khu Rồng bay\n'),
                TextSpan(
                  text: 'Ảnh: Gryffindor, Wikimedia Commons, CC BY-SA 3.0',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 16,
          runSpacing: 12,
          children: [
            FilledButton(
              onPressed: () => context.go('/hien-vat/$_code'),
              child: const Text('Nghe câu chuyện'),
            ),
            OutlinedButton(
              onPressed: () => context.go('/khu-trung-bay'),
              child: const Text('Vào phòng trưng bày'),
            ),
          ],
        ),
      ],
    );
    if (narrow) {
      return PortalWidth(
        bottom: 48,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: SizedBox(height: min(size.width, 460), child: image),
            ),
            const SizedBox(height: 8),
            text,
          ],
        ),
      );
    }
    // Chừa thanh menu và thước năm khu để cả ba nằm gọn trong màn hình đầu.
    final height = (size.height - 190).clamp(520.0, 860.0);
    return PortalWidth(
      child: Row(
        children: [
          Expanded(flex: 5, child: text),
          Expanded(
            flex: 6,
            child: SizedBox(height: height, child: image),
          ),
        ],
      ),
    );
  }
}

/// Năm lối vào năm khu, xếp theo thời gian như một thước niên đại.
class _ZoneRail extends StatelessWidget {
  const _ZoneRail({required this.zones});

  final List<Map<String, dynamic>> zones;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    Widget entry(Map<String, dynamic> zone) => InkWell(
      onTap: () => context.go('/khu-trung-bay/${zone['id']}'),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: eraTone('${zone['code']}'), width: 2),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${zone['name'] ?? ''}',
                    style: galleryHeading(null, color: eggshell, fontSize: 24),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    zoneYears(zone),
                    style: const TextStyle(color: eggshellMuted),
                  ),
                ],
              ),
            ),
            if (!wide) const Icon(Icons.arrow_forward, color: eggshellMuted),
          ],
        ),
      ),
    );
    return wide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final z in zones) Expanded(child: entry(z))],
          )
        : Column(children: [for (final z in zones) entry(z)]);
  }
}

/// Các triển lãm đang mở, mỗi cái một bức lớn, chữ đổi bên xen kẽ.
class _Exhibitions extends StatelessWidget {
  const _Exhibitions({required this.exhibitions});

  final List<Map<String, dynamic>> exhibitions;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, e) in exhibitions.indexed) ...[
        if (index > 0) const SizedBox(height: 72),
        _wall(context, e, flip: index.isOdd),
      ],
    ],
  );

  Widget _wall(
    BuildContext context,
    Map<String, dynamic> exhibition, {
    required bool flip,
  }) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final cover = exhibitionCover(exhibition);
    void open() => context.go('/trien-lam/${exhibition['id']}');
    final image = InkWell(
      onTap: open,
      child: AspectRatio(
        aspectRatio: flip ? 16 / 9 : 3 / 2,
        child: cover == null ? const ImagePlaceholder() : publicImage(cover),
      ),
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${exhibition['title'] ?? ''}',
          style: galleryHeading(
            null,
            color: eggshell,
            fontSize: wide ? (flip ? 40 : 50) : 34,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Triển lãm đang diễn ra, ${exhibitionDates(exhibition)}',
          style: const TextStyle(color: goldLeaf),
        ),
        if ('${exhibition['summary'] ?? ''}'.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            '${exhibition['summary']}',
            style: const TextStyle(
              color: eggshellMuted,
              fontSize: 16,
              height: 1.6,
            ),
          ),
        ],
        const SizedBox(height: 28),
        OutlinedButton(onPressed: open, child: const Text('Xem triển lãm')),
      ],
    );
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [image, const SizedBox(height: 24), text],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: flip
          ? [
              Expanded(flex: 6, child: text),
              const SizedBox(width: 56),
              Expanded(flex: 7, child: image),
            ]
          : [
              Expanded(flex: 8, child: image),
              const SizedBox(width: 56),
              Expanded(flex: 5, child: text),
            ],
    );
  }
}

/// Dải đỏ son mời hỏi trợ lý; gửi câu hỏi thì khung trợ lý mở ra và trả lời.
class _AskBand extends StatefulWidget {
  const _AskBand();

  @override
  State<_AskBand> createState() => _AskBandState();
}

class _AskBandState extends State<_AskBand> {
  final _question = TextEditingController();

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  void _ask() {
    final text = _question.text.trim();
    if (text.isEmpty) return;
    _question.clear();
    FocusScope.of(context).unfocus();
    assistantQuestion.value = text;
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final title = Text(
      'Hỏi bảo tàng bất cứ điều gì',
      style: galleryHeading(
        null,
        color: Colors.white,
        fontSize: wide ? 46 : 32,
      ),
    );
    final field = Theme(
      data: paperTheme,
      child: TextField(
        controller: _question,
        textInputAction: TextInputAction.send,
        style: const TextStyle(fontSize: 16),
        decoration: InputDecoration(
          hintText: 'Ấn vàng nào nặng nhất?',
          fillColor: eggshell,
          contentPadding: const EdgeInsets.all(22),
          suffixIcon: IconButton(
            tooltip: 'Gửi câu hỏi',
            color: cinnabar,
            icon: const Icon(Icons.arrow_forward),
            onPressed: _ask,
          ),
        ),
        onSubmitted: (_) => _ask(),
      ),
    );
    return ColoredBox(
      color: cinnabar,
      child: PortalWidth(
        top: wide ? 72 : 48,
        bottom: wide ? 72 : 48,
        child: wide
            ? Row(
                children: [
                  Expanded(child: title),
                  const SizedBox(width: 56),
                  Expanded(child: field),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [title, const SizedBox(height: 24), field],
              ),
      ),
    );
  }
}

class _Visit extends StatelessWidget {
  const _Visit();

  @override
  Widget build(BuildContext context) => sectionTitle(
    context,
    'Ghé thăm bảo tàng',
    subtitle: 'Chọn khung giờ vào cửa, thanh toán qua VNPay và nhận vé mã QR qua email.',
    action: Wrap(
      spacing: 16,
      runSpacing: 12,
      children: [
        FilledButton(
          onPressed: () => context.go('/mua-ve'),
          child: const Text('Đặt vé'),
        ),
        OutlinedButton(
          onPressed: () => context.go('/tham-quan'),
          child: const Text('Giá vé và giờ vào cửa'),
        ),
      ],
    ),
  );
}
