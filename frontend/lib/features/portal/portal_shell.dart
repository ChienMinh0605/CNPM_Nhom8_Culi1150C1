import 'dart:math';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/session.dart';
import '../auth/auth_card.dart';
import 'public_image.dart';

const museumName = 'Bảo tàng Dòng chảy Sử Việt';

const _menu = [
  ('Trang chủ', '/', Icons.home_outlined),
  ('Khu trưng bày', '/khu-trung-bay', Icons.account_balance_outlined),
  ('Triển lãm', '/trien-lam', Icons.collections_outlined),
  ('Tìm kiếm', '/tim-kiem', Icons.search),
  ('Tham quan', '/tham-quan', Icons.info_outline),
];

/// Khung chung của cổng công khai: thanh trên có menu, nội dung giới hạn bề
/// rộng và căn giữa (NFR09). Màn hẹp gom menu vào ngăn kéo.
class PortalShell extends StatelessWidget {
  const PortalShell({super.key, required this.body});

  final Widget body;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    // Đủ chỗ cho tên bảo tàng, 5 mục menu, nút Mua vé và tài khoản trên một hàng.
    final wide = width >= 1200;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: wide ? 24 : 0,
        title: InkWell(
          onTap: () => context.go('/'),
          child: Text(
            museumName,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        actions: wide
            ? [
                for (final (label, path, _) in _menu)
                  TextButton(
                    onPressed: () => context.go(path),
                    child: Text(label),
                  ),
                const SizedBox(width: 8),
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
                  icon: const Icon(Icons.confirmation_number_outlined),
                  onPressed: () => context.go('/mua-ve'),
                ),
              ],
      ),
      drawer: wide ? null : const _MenuDrawer(),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Padding(
              padding: EdgeInsets.all(width < 600 ? 16 : 24),
              child: body,
            ),
          ),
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
    final account = defaultSession.account;
    if (account == null) {
      return Row(
        children: [
          TextButton(
            onPressed: () => context.go('/dang-nhap'),
            child: const Text('Đăng nhập'),
          ),
          OutlinedButton(
            onPressed: () => context.go('/dang-ky'),
            child: const Text('Đăng ký'),
          ),
        ],
      );
    }
    return PopupMenuButton<String>(
      tooltip: 'Tài khoản',
      icon: const Icon(Icons.account_circle_outlined),
      onSelected: (value) {
        if (value == 'logout') {
          logout();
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
      child: ListenableBuilder(
        listenable: defaultSession,
        builder: (context, _) {
          final account = defaultSession.account;
          return ListView(
            children: [
              const DrawerHeader(
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    museumName,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              for (final (label, path, icon) in _menu)
                ListTile(
                  leading: Icon(icon),
                  title: Text(label),
                  onTap: () => open(path),
                ),
              ListTile(
                leading: const Icon(Icons.confirmation_number_outlined),
                title: const Text('Mua vé'),
                onTap: () => open('/mua-ve'),
              ),
              const Divider(),
              if (account == null) ...[
                ListTile(
                  leading: const Icon(Icons.login),
                  title: const Text('Đăng nhập'),
                  onTap: () => open('/dang-nhap'),
                ),
                ListTile(
                  leading: const Icon(Icons.person_add_outlined),
                  title: const Text('Đăng ký'),
                  onTap: () => open('/dang-ky'),
                ),
              ] else ...[
                ListTile(title: Text('Xin chào, ${account['fullName']}')),
                if (defaultSession.role == 'MEMBER')
                  ListTile(
                    leading: const Icon(Icons.qr_code_2),
                    title: const Text('Vé của tôi'),
                    onTap: () => open('/ve-cua-toi'),
                  ),
                if (defaultSession.isStaff)
                  ListTile(
                    leading: const Icon(Icons.dashboard_outlined),
                    title: Text(_workLabel()),
                    onTap: () => open(homeFor(defaultSession.role)),
                  ),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Đăng xuất'),
                  onTap: () {
                    Navigator.pop(context);
                    logout();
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

/// Tiêu đề một mục, có thể kèm nút bên phải (ví dụ "Xem tất cả").
Widget sectionTitle(BuildContext context, String title, {Widget? action}) =>
    Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          ?action,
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

/// Thẻ có ảnh (đường dẫn công khai, null thì ô trống), tiêu đề và vài dòng phụ.
class PortalCard extends StatelessWidget {
  const PortalCard({
    super.key,
    required this.imagePath,
    required this.title,
    this.lines = const [],
    this.onTap,
  });

  final String? imagePath;
  final String title;
  final List<String> lines;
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
              child: imagePath == null
                  ? const ImagePlaceholder()
                  : publicImage(imagePath!),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  for (final line in lines.where((l) => l.isNotEmpty))
                    Text(
                      line,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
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
Widget artifactCard(BuildContext context, Map<String, dynamic> artifact) =>
    PortalCard(
      imagePath: artifact['coverMediaId'] == null
          ? null
          : '/media/${artifact['coverMediaId']}/file',
      title: artifact['name'] as String? ?? '',
      lines: [
        [
          artifact['zoneName'],
          artifact['dating'],
        ].where((v) => '${v ?? ''}'.isNotEmpty).join(' · '),
      ],
      onTap: () => context.go('/hien-vat/${artifact['code']}'),
    );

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
          Text('Trang $page/$pages'),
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
