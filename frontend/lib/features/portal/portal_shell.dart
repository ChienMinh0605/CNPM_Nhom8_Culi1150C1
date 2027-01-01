import 'dart:math';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/heritage_ornaments.dart';
import '../../core/html_shield.dart';
import '../../core/portal_theme.dart';
import '../../core/session.dart';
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

/// Lề hai bên của cổng công khai.
double portalGutter(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 700 ? 20 : 48;

/// Nội dung căn giữa, rộng tối đa 1360px (NFR09), chừa lề hai bên.
class PortalWidth extends StatelessWidget {
  const PortalWidth({
    super.key,
    required this.child,
    this.top = 0,
    this.bottom = 0,
  });

  final Widget child;
  final double top;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final gutter = portalGutter(context);
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(maxWidth: 1360 + gutter * 2),
        child: Padding(
          padding: EdgeInsets.fromLTRB(gutter, top, gutter, bottom),
          child: child,
        ),
      ),
    );
  }
}

/// Dải nền giấy trên trang nền then, cho phần cần đọc lâu.
class PaperSheet extends StatelessWidget {
  const PaperSheet({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Theme(
    data: paperTheme,
    child: Material(color: eggshell, child: child),
  );
}

/// Khung chung của cổng công khai: thanh điều hướng, nội dung, chân trang và lớp
/// trợ lý. [paper] là trang nền giấy (vé, tham quan); [bleed] là trang tự lo lề để
/// có phần trải hết chiều ngang.
class PortalShell extends StatelessWidget {
  const PortalShell({
    super.key,
    required this.body,
    this.paper = false,
    this.bleed = false,
  });

  final Widget body;
  final bool paper;
  final bool bleed;

  String _currentPath(BuildContext context) {
    try {
      return GoRouterState.of(context).uri.path;
    } catch (_) {
      return '/';
    }
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: lacquerTheme,
    child: Builder(builder: _scaffold),
  );

  Widget _scaffold(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 1200;
    final current = _currentPath(context);
    final content = bleed
        ? body
        : PortalWidth(
            top: size.width < 700 ? 28 : 56,
            bottom: size.width < 700 ? 56 : 96,
            child: body,
          );
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: wide ? 80 : 64,
        backgroundColor: lacquer,
        foregroundColor: eggshell,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: !wide,
        titleSpacing: wide ? portalGutter(context) : 0,
        title: InkWell(
          onTap: () => context.go('/'),
          // Màn hẹp thì thu nhỏ cả cụm, không cắt cụt tên bảo tàng.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [
                const DongSonEmblem(size: 34),
                const SizedBox(width: 12),
                Text(
                  museumName,
                  style: galleryHeading(
                    null,
                    color: eggshell,
                    fontSize: wide ? 21 : 18,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: wide
            ? [
                // Thanh ngang hẹp: logo đã về trang chủ, tìm kiếm thu thành biểu
                // tượng.
                for (final (label, path, icon) in _menu)
                  if (path == '/tim-kiem')
                    IconButton(
                      tooltip: label,
                      color: current == path ? goldLeaf : eggshell,
                      icon: Icon(icon),
                      onPressed: () => context.go(path),
                    )
                  else if (path != '/')
                    _NavLink(
                      label: label,
                      active: current == path || current.startsWith('$path/'),
                      onTap: () => context.go(path),
                    ),
                const SizedBox(width: 8),
                const _AccountActions(),
                const SizedBox(width: 12),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: cinnabar,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => context.go('/mua-ve'),
                  child: const Text('Mua vé'),
                ),
                SizedBox(width: portalGutter(context)),
              ]
            : [
                IconButton(
                  tooltip: 'Mua vé',
                  color: goldLeaf,
                  icon: const Icon(Icons.confirmation_number_outlined),
                  onPressed: () => context.go('/mua-ve'),
                ),
                const SizedBox(width: 8),
              ],
      ),
      drawer: wide ? null : const HtmlShield(child: _MenuDrawer()),
      body: Stack(
        fit: StackFit.expand,
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Trang ngắn vẫn đẩy chân trang xuống đáy màn hình.
                ConstrainedBox(
                  constraints: BoxConstraints(minHeight: size.height * 0.7),
                  child: paper ? PaperSheet(child: content) : content,
                ),
                const _PortalFooter(),
              ],
            ),
          ),
          Positioned.fill(child: AssistantDock(path: current)),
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
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active ? cinnabar : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: active ? eggshell : eggshellMuted,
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
    Widget link(String label, String path) => InkWell(
      onTap: () => context.go(path),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(label, style: const TextStyle(color: eggshell)),
      ),
    );
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: lacquer,
        border: Border(top: BorderSide(color: lacquerLine)),
      ),
      child: PortalWidth(
        top: 48,
        bottom: 96,
        child: Wrap(
          spacing: 72,
          runSpacing: 32,
          alignment: WrapAlignment.spaceBetween,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    museumName,
                    style: galleryHeading(null, color: eggshell, fontSize: 24),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Mở cửa hằng ngày, 08:00 – 17:00. Xem trực tuyến lúc nào cũng '
                    'được.',
                    style: TextStyle(color: eggshellMuted, height: 1.6),
                  ),
                ],
              ),
            ),
            Wrap(
              spacing: 48,
              children: [
                link('Khám phá hiện vật', '/tim-kiem'),
                link('Triển lãm', '/trien-lam'),
                link('Giá vé và giờ vào cửa', '/tham-quan'),
                link('Mua vé', '/mua-ve'),
              ],
            ),
          ],
        ),
      ),
    );
  }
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
          // Trang đăng nhập có sẵn lối sang đăng ký.
          return TextButton(
            onPressed: () => context.go('/dang-nhap'),
            child: const Text('Đăng nhập'),
          );
        }
        return PopupMenuButton<String>(
          tooltip: 'Tài khoản',
          icon: const Icon(Icons.account_circle_outlined, color: eggshell),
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
      backgroundColor: lacquerRaised,
      shape: const RoundedRectangleBorder(),
      child: ListenableBuilder(
        listenable: defaultSession,
        builder: (context, _) {
          final account = defaultSession.account;
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
                child: Text(
                  museumName,
                  style: galleryHeading(null, color: eggshell, fontSize: 24),
                ),
              ),
              for (final (label, path, icon) in _menu)
                ListTile(
                  leading: Icon(icon, color: goldLeaf),
                  title: Text(label),
                  onTap: () => open(path),
                ),
              ListTile(
                leading: const Icon(
                  Icons.confirmation_number_outlined,
                  color: goldLeaf,
                ),
                title: const Text(
                  'Mua vé',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: goldLeaf,
                  ),
                ),
                onTap: () => open('/mua-ve'),
              ),
              const Divider(),
              if (account == null) ...[
                ListTile(
                  leading: const Icon(Icons.login, color: eggshellMuted),
                  title: const Text('Đăng nhập'),
                  onTap: () => open('/dang-nhap'),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.person_add_outlined,
                    color: eggshellMuted,
                  ),
                  title: const Text('Đăng ký'),
                  onTap: () => open('/dang-ky'),
                ),
              ] else ...[
                ListTile(title: Text('Xin chào, ${account['fullName']}')),
                if (defaultSession.role == 'MEMBER')
                  ListTile(
                    leading: const Icon(Icons.qr_code_2, color: goldLeaf),
                    title: const Text('Vé của tôi'),
                    onTap: () => open('/ve-cua-toi'),
                  ),
                if (defaultSession.isStaff)
                  ListTile(
                    leading: const Icon(
                      Icons.dashboard_outlined,
                      color: goldLeaf,
                    ),
                    title: Text(_workLabel()),
                    onTap: () => open(homeFor(defaultSession.role)),
                  ),
                ListTile(
                  leading: const Icon(Icons.logout, color: eggshellMuted),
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
          const DongSonEmblem(size: 48),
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

/// Tiêu đề một mục, kèm lời dẫn và nút ở bên phải. Lấy theme ngay tại chỗ đặt vì
/// [context] của trang nằm ngoài theme do [PortalShell] đặt.
Widget sectionTitle(
  BuildContext context,
  String title, {
  String? subtitle,
  Widget? action,
}) {
  return Builder(
    builder: (context) {
      final theme = Theme.of(context);
      return Padding(
        padding: const EdgeInsets.only(bottom: 32),
        child: Wrap(
          spacing: 24,
          runSpacing: 12,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: galleryHeading(
                        theme.textTheme.headlineMedium,
                        color: theme.colorScheme.onSurface,
                        fontSize: MediaQuery.sizeOf(context).width < 700
                            ? 32
                            : 46,
                      ),
                    ),
                  ),
                  if (subtitle != null && subtitle.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            ?action,
          ],
        ),
      );
    },
  );
}

/// Lưới thẻ tự chia cột theo bề rộng (mỗi thẻ rộng ít nhất [minWidth]).
class CardGrid extends StatelessWidget {
  const CardGrid({super.key, required this.children, this.minWidth = 270});

  final List<Widget> children;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    const gap = 32.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = max(
          1,
          (constraints.maxWidth + gap) ~/ (minWidth + gap),
        );
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: 48,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

/// Một ảnh treo tường: ảnh, tên và vài dòng thông tin, không khung thẻ. [artifact] là
/// ảnh hiện vật: khung đứng cùng khổ, cùng tông; trang hiện vật mới hiện trọn ảnh.
class PortalCard extends StatelessWidget {
  const PortalCard({
    super.key,
    required this.imagePath,
    required this.title,
    this.lines = const [],
    this.artifact = false,
    this.onTap,
  });

  final String? imagePath;
  final String title;
  final List<String> lines;
  final bool artifact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: artifact ? 4 / 5 : 3 / 2,
            child: imagePath != null
                ? publicImage(
                    imagePath!,
                    toned: artifact,
                    // Tượng, bia thường có phần đầu sát mép trên nên cắt bớt ở dưới.
                    alignment: artifact
                        ? const Alignment(0, -0.4)
                        : Alignment.center,
                  )
                : const ImagePlaceholder(),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: galleryHeading(
              theme.textTheme.titleMedium,
              color: theme.colorScheme.onSurface,
              fontSize: 20,
            ),
          ),
          for (final line in lines.where((l) => l.isNotEmpty))
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                line,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Hiện vật treo tường, bấm sang trang chi tiết.
Widget artifactCard(BuildContext context, Map<String, dynamic> artifact) {
  final code = '${artifact['code'] ?? ''}';
  return PortalCard(
    imagePath: artifact['coverMediaId'] == null
        ? null
        : '/media/${artifact['coverMediaId']}/file',
    artifact: true,
    title: artifact['name'] as String? ?? '',
    lines: ['${artifact['dating'] ?? ''}'],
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
            icon: const Icon(Icons.chevron_left),
            onPressed: page > 1 ? () => onPage(page - 1) : null,
          ),
          Text(
            'Trang $page/$pages',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          IconButton(
            tooltip: 'Trang sau',
            icon: const Icon(Icons.chevron_right),
            onPressed: page < pages ? () => onPage(page + 1) : null,
          ),
        ],
      ),
    );
  }
}
