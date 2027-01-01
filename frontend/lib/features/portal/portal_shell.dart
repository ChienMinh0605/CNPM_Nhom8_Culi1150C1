import 'dart:math';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/heritage_ornaments.dart';
import '../../core/session.dart';
import '../../core/theme.dart';
import '../auth/auth_card.dart';
import 'assistant_panel.dart';
import 'public_image.dart';

const museumName = 'Bảo tàng Dòng chảy Sử Việt';

const _menu = [
  ('Trang chủ', '/', Icons.home_outlined),
  ('Khu trưng bày', '/khu-trung-bay', Icons.account_balance_outlined),
  ('Dòng thời gian', '/dong-thoi-gian', Icons.timeline),
  ('Triển lãm', '/trien-lam', Icons.collections_outlined),
  ('Tham quan', '/tham-quan', Icons.info_outline),
  ('Tìm kiếm', '/tim-kiem', Icons.search),
];

/// Khung chung của cổng công khai: thanh tiện ích, điều hướng di sản,
/// tùy chọn [fullWidthTop] cho banner toàn chiều ngang, nội dung căn giữa
/// tối đa 1200px (NFR09) và chân trang bảo tàng.
class PortalShell extends StatelessWidget {
  const PortalShell({super.key, required this.body, this.fullWidthTop});

  final Widget body;

  /// Khối toàn chiều ngang phía trên vùng nội dung 1200px (ví dụ Hero trang chủ).
  final Widget? fullWidthTop;

  String _currentPath(BuildContext context) {
    try {
      return GoRouterState.of(context).uri.path;
    } catch (_) {
      return '/';
    }
  }

  bool _isActive(String current, String target) {
    if (target == '/') return current == '/';
    return current == target || current.startsWith('$target/');
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 1200;
    final current = _currentPath(context);
    final navBar = AppBar(
      backgroundColor: dcsvCardWhite,
      foregroundColor: dcsvInk,
      titleSpacing: wide ? 24 : 0,
      title: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => context.go('/'),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const DongSonEmblem(size: 36),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      museumName,
                      overflow: TextOverflow.ellipsis,
                      style: serifHeading(
                        Theme.of(context).textTheme.titleMedium,
                        color: dcsvCrimson,
                        fontSize: wide ? 18 : 16,
                      ),
                    ),
                    if (wide)
                      const Text(
                        'Di sản Lịch sử & Văn hóa Dân tộc',
                        style: TextStyle(
                          fontSize: 11,
                          color: dcsvInkMuted,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: wide
          ? [
              // Thanh ngang hẹp: logo đã về trang chủ, tìm kiếm thu thành biểu tượng.
              for (final (label, path, icon) in _menu)
                if (path == '/tim-kiem')
                  IconButton(
                    tooltip: label,
                    color: _isActive(current, path) ? dcsvCrimson : dcsvInk,
                    icon: Icon(icon),
                    onPressed: () => context.go(path),
                  )
                else if (path != '/')
                  _NavLink(
                    label: label,
                    active: _isActive(current, path),
                    onTap: () => context.go(path),
                  ),
              const SizedBox(width: 10),
              FilledButton(
                onPressed: () => context.go('/mua-ve'),
                child: const Text('Mua vé'),
              ),
              const SizedBox(width: 8),
              ListenableBuilder(
                listenable: defaultSession,
                builder: (context, _) => const _AccountActions(),
              ),
              const SizedBox(width: 16),
            ]
          : [
              IconButton(
                tooltip: 'Mua vé',
                color: dcsvCrimson,
                icon: const Icon(Icons.confirmation_number_outlined),
                onPressed: () => context.go('/mua-ve'),
              ),
            ],
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(2),
        child: ColoredBox(
          color: dcsvCrimson,
          child: SizedBox(height: 2, width: double.infinity),
        ),
      ),
    );

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(
          kToolbarHeight + 2 + (wide ? 32 : 0),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (wide) const _UtilityBar(),
            SizedBox(height: kToolbarHeight + 2, child: navBar),
          ],
        ),
      ),
      drawer: wide ? null : const _MenuDrawer(),
      // Màn hẹp chỉ hiện biểu tượng để không che bài đang đọc.
      floatingActionButton: FloatingActionButton.extended(
        tooltip: 'Hỏi trợ lý',
        backgroundColor: dcsvCrimson,
        foregroundColor: Colors.white,
        isExtended: width >= 700,
        icon: const Icon(Icons.chat_outlined),
        label: const Text('Hỏi trợ lý'),
        onPressed: () => showAssistant(context),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?fullWidthTop,
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    width < 600 ? 16 : 24,
                    fullWidthTop == null ? (width < 600 ? 20 : 28) : 28,
                    width < 600 ? 16 : 24,
                    40,
                  ),
                  child: body,
                ),
              ),
            ),
            const _PortalFooter(),
          ],
        ),
      ),
    );
  }
}

class _UtilityBar extends StatelessWidget {
  const _UtilityBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      color: dcsvCrimsonDeep,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          const Icon(Icons.schedule, size: 14, color: dcsvGoldLight),
          const SizedBox(width: 6),
          const Text(
            'Mở cửa: 08:00 – 17:00 hằng ngày · Không gian lưu giữ lịch sử dân tộc Việt Nam',
            style: TextStyle(fontSize: 11.5, color: Color(0xFFF3E7D4)),
          ),
          const Spacer(),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: dcsvGoldLight,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 28),
              textStyle: const TextStyle(fontSize: 11.5),
            ),
            onPressed: () => context.go('/tham-quan'),
            child: const Text('Giờ mở cửa & Giá vé'),
          ),
        ],
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active ? dcsvGold : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            color: active ? dcsvCrimson : dcsvInk,
          ),
        ),
      ),
    );
  }
}

class _PortalFooter extends StatelessWidget {
  const _PortalFooter();

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 700;
    return Container(
      decoration: const BoxDecoration(
        color: dcsvTimber,
        border: Border(top: BorderSide(color: dcsvGold, width: 3)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: narrow ? 16 : 24,
              vertical: 28,
            ),
            child: Wrap(
              spacing: 32,
              runSpacing: 20,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const DongSonEmblem(
                      size: 40,
                      backgroundColor: dcsvCrimsonDeep,
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            museumName,
                            style: serifHeading(
                              const TextStyle(fontSize: 16),
                              color: const Color(0xFFF6EFE2),
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Lưu giữ và lan tỏa di sản lịch sử dân tộc Việt Nam',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFFCBBBA7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _footerLink(context, 'Khám phá hiện vật', '/tim-kiem'),
                    _footerLink(context, 'Chuyên đề triển lãm', '/trien-lam'),
                    _footerLink(context, 'Đặt vé trực tuyến', '/mua-ve'),
                    _footerLink(context, 'Hướng dẫn tham quan', '/tham-quan'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _footerLink(BuildContext context, String label, String path) =>
      InkWell(
        onTap: () => context.go(path),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: dcsvGoldLight),
          ),
        ),
      );
}

/// Khách thấy Đăng nhập, Đăng ký; người đã đăng nhập thấy lời chào, đường
/// vào trang làm việc (nhân viên) và Đăng xuất.
class _AccountActions extends StatelessWidget {
  const _AccountActions();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: defaultSession,
      builder: (context, _) {
        final account = defaultSession.account;
        if (account == null) {
          return Row(
            children: [
              TextButton(
                onPressed: () => context.go('/dang-nhap'),
                child: const Text('Đăng nhập'),
              ),
              const SizedBox(width: 4),
              OutlinedButton(
                onPressed: () => context.go('/dang-ky'),
                child: const Text('Đăng ký'),
              ),
            ],
          );
        }
        return PopupMenuButton<String>(
          tooltip: 'Tài khoản',
          icon: const Icon(Icons.account_circle_outlined, color: dcsvCrimson),
          onSelected: (value) async {
            if (value == 'logout') {
              await logout();
              if (context.mounted) context.go('/');
            } else if (value == 'tickets') {
              context.go('/ve-cua-toi');
            } else {
              context.go(homeFor(defaultSession.role));
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              enabled: false,
              child: Text('Xin chào, ${account['fullName']}'),
            ),
            if (defaultSession.role == 'MEMBER')
              const PopupMenuItem(value: 'tickets', child: Text('Vé của tôi')),
            if (defaultSession.isStaff)
              PopupMenuItem(value: 'work', child: Text(_workLabel())),
            const PopupMenuItem(value: 'logout', child: Text('Đăng xuất')),
          ],
        );
      },
    );
  }
}

String _workLabel() =>
    defaultSession.role == 'TICKET_STAFF' ? 'Soát vé' : 'Trang quản trị';

class _MenuDrawer extends StatelessWidget {
  const _MenuDrawer();

  @override
  Widget build(BuildContext context) {
    void open(String path) {
      Navigator.pop(context);
      context.go(path);
    }

    return Drawer(
      backgroundColor: dcsvCardWhite,
      child: ListenableBuilder(
        listenable: defaultSession,
        builder: (context, _) {
          final account = defaultSession.account;
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [dcsvCrimson, dcsvCrimsonDeep],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const DongSonEmblem(
                      size: 40,
                      backgroundColor: dcsvCrimsonDeep,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      museumName,
                      style: serifHeading(
                        const TextStyle(fontSize: 17),
                        color: Colors.white,
                      ),
                    ),
                    const Text(
                      'Di sản Lịch sử & Văn hóa Dân tộc',
                      style: TextStyle(fontSize: 11.5, color: dcsvGoldLight),
                    ),
                  ],
                ),
              ),
              for (final (label, path, icon) in _menu)
                ListTile(
                  leading: Icon(icon, color: dcsvCrimson),
                  title: Text(label),
                  onTap: () => open(path),
                ),
              ListTile(
                leading: const Icon(
                  Icons.confirmation_number_outlined,
                  color: dcsvGold,
                ),
                title: const Text(
                  'Mua vé',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: dcsvCrimson,
                  ),
                ),
                onTap: () => open('/mua-ve'),
              ),
              const Divider(),
              if (account == null) ...[
                ListTile(
                  leading: const Icon(Icons.login, color: dcsvInkMuted),
                  title: const Text('Đăng nhập'),
                  onTap: () => open('/dang-nhap'),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.person_add_outlined,
                    color: dcsvInkMuted,
                  ),
                  title: const Text('Đăng ký'),
                  onTap: () => open('/dang-ky'),
                ),
              ] else ...[
                ListTile(title: Text('Xin chào, ${account['fullName']}')),
                if (defaultSession.role == 'MEMBER')
                  ListTile(
                    leading: const Icon(Icons.qr_code_2, color: dcsvCrimson),
                    title: const Text('Vé của tôi'),
                    onTap: () => open('/ve-cua-toi'),
                  ),
                if (defaultSession.isStaff)
                  ListTile(
                    leading: const Icon(
                      Icons.dashboard_outlined,
                      color: dcsvCrimson,
                    ),
                    title: Text(_workLabel()),
                    onTap: () => open(homeFor(defaultSession.role)),
                  ),
                ListTile(
                  leading: const Icon(Icons.logout, color: dcsvInkMuted),
                  title: const Text('Đăng xuất'),
                  onTap: () async {
                    Navigator.pop(context);
                    await logout();
                    if (context.mounted) context.go('/');
                  },
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Chờ [future]: đang tải thì hiện vòng quay, lỗi thì báo kèm nút Thử lại.
/// [notFound] thay cho lời báo khi máy chủ trả 404.
class Loaded extends StatelessWidget {
  const Loaded({
    super.key,
    required this.future,
    required this.onRetry,
    required this.builder,
    this.notFound,
  });

  final Future<Map<String, dynamic>> future;
  final VoidCallback onRetry;
  final Widget Function(Map<String, dynamic> data) builder;
  final Widget? notFound;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(48),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final error = snapshot.error;
        if (error == null) return builder(snapshot.data!);
        if (notFound != null &&
            error is ApiException &&
            error.statusCode == 404) {
          return notFound!;
        }
        return Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Text(errorText(error), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: onRetry, child: const Text('Thử lại')),
            ],
          ),
        );
      },
    );
  }
}

/// Lời báo không tìm thấy kèm nút về trang chủ.
class NotFoundMessage extends StatelessWidget {
  const NotFoundMessage(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Column(
        children: [
          const DongSonEmblem(size: 48, backgroundColor: dcsvCrimsonDeep),
          const SizedBox(height: 16),
          Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => context.go('/'),
            child: const Text('Về trang chủ'),
          ),
        ],
      ),
    );
  }
}

/// Tiêu đề một mục mang phong cách di sản: chữ Serif kèm điểm nhấn vàng đồng.
Widget sectionTitle(
  BuildContext context,
  String title, {
  String? subtitle,
  Widget? action,
}) => Padding(
  padding: const EdgeInsets.only(top: 8, bottom: 16),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Transform.rotate(
            angle: pi / 4,
            child: Container(width: 7, height: 7, color: dcsvGold),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: serifHeading(
                Theme.of(context).textTheme.headlineSmall,
                color: dcsvInk,
                fontSize: 22,
              ),
            ),
          ),
          ?action,
        ],
      ),
      if (subtitle != null && subtitle.isNotEmpty) ...[
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 17),
          child: Text(
            subtitle,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: dcsvInkMuted),
          ),
        ),
      ],
    ],
  ),
);

/// Lưới thẻ tự chia cột theo bề rộng (mỗi thẻ rộng ít nhất [minWidth]).
class CardGrid extends StatelessWidget {
  const CardGrid({super.key, required this.children, this.minWidth = 240});

  final List<Widget> children;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    const gap = 16.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = max(
          1,
          (constraints.maxWidth + gap) ~/ (minWidth + gap),
        );
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

/// Thẻ di sản: ảnh hoặc hình vẽ thay thế [fallbackVisual], phù hiệu [badge],
/// tiêu đề chữ Serif và các dòng thông tin phụ.
class PortalCard extends StatelessWidget {
  const PortalCard({
    super.key,
    required this.imagePath,
    required this.title,
    this.lines = const [],
    this.eyebrow,
    this.eyebrowColor,
    this.badge,
    this.fallbackVisual,
    this.onTap,
  });

  final String? imagePath;
  final String title;
  final List<String> lines;
  final String? eyebrow;
  final Color? eyebrowColor;
  final Widget? badge;
  final Widget? fallbackVisual;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 3 / 2,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (imagePath != null)
                    publicImage(imagePath!)
                  else
                    fallbackVisual ?? const ImagePlaceholder(),
                  if (badge != null)
                    Positioned(top: 10, left: 10, child: badge!),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (eyebrow != null && eyebrow!.isNotEmpty) ...[
                    Text(
                      eyebrow!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: eyebrowColor ?? dcsvGold,
                      ),
                    ),
                    const SizedBox(height: 3),
                  ],
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: serifHeading(
                      theme.textTheme.titleSmall,
                      fontSize: 15.5,
                      height: 1.3,
                    ),
                  ),
                  if (lines.any((l) => l.isNotEmpty)) const SizedBox(height: 5),
                  for (final line in lines.where((l) => l.isNotEmpty))
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        line,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: dcsvInkMuted,
                          height: 1.35,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Thẻ hiện vật, bấm sang trang chi tiết.
Widget artifactCard(BuildContext context, Map<String, dynamic> artifact) {
  final zoneName = '${artifact['zoneName'] ?? ''}';
  final dating = '${artifact['dating'] ?? ''}';
  final code = '${artifact['code'] ?? ''}';
  final zoneCode = code.split('-').length >= 2 ? code.split('-')[1] : null;
  final meta = [zoneName, dating].where((v) => v.isNotEmpty).join(' · ');
  return PortalCard(
    imagePath: artifact['coverMediaId'] == null
        ? null
        : '/media/${artifact['coverMediaId']}/file',
    eyebrow: code.isEmpty ? null : code,
    eyebrowColor: eraColorFor(zoneCode),
    title: artifact['name'] as String? ?? '',
    lines: [if (meta.isNotEmpty) meta],
    onTap: () => context.go('/hien-vat/$code'),
  );
}

/// Nút trang trước, trang sau và "Trang x/y". Ẩn khi chỉ có một trang.
class Pager extends StatelessWidget {
  const Pager({
    super.key,
    required this.page,
    required this.pages,
    required this.onPage,
  });

  final int page;
  final int pages;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    if (pages <= 1) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            tooltip: 'Trang trước',
            color: dcsvCrimson,
            icon: const Icon(Icons.chevron_left),
            onPressed: page > 1 ? () => onPage(page - 1) : null,
          ),
          Text(
            'Trang $page/$pages',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          IconButton(
            tooltip: 'Trang sau',
            color: dcsvCrimson,
            icon: const Icon(Icons.chevron_right),
            onPressed: page < pages ? () => onPage(page + 1) : null,
          ),
        ],
      ),
    );
  }
}
