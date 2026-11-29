import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router.dart';
import '../../core/session.dart';
import '../../core/theme.dart';
import 'admin_shell.dart';

class _QuickAction {
  const _QuickAction({
    required this.icon,
    required this.title,
    required this.description,
    required this.path,
  });

  final IconData icon;
  final String title;
  final String description;
  final String path;
}

/// Trang Tổng quan của khu quản trị: chào theo tài khoản đăng nhập và hiển thị
/// các lối tắt chức năng tương ứng với vai trò theo Ma trận phân quyền v1.0.
class AdminHomePage extends StatelessWidget {
  const AdminHomePage({super.key});

  List<_QuickAction> _actionsFor(String? role) {
    final actions = <_QuickAction>[];
    bool allowed(String path) => pageRoles[path]?.contains(role) ?? false;

    if (allowed('/quan-tri/duyet')) {
      actions.add(
        const _QuickAction(
          icon: Icons.fact_check_outlined,
          title: 'Nội dung chờ duyệt',
          description:
              'Xem trước, duyệt xuất bản hoặc trả về bản nháp các bài hiện vật và triển lãm.',
          path: '/quan-tri/duyet',
        ),
      );
    }
    if (allowed('/quan-tri/noi-dung')) {
      actions.add(
        const _QuickAction(
          icon: Icons.edit_note_outlined,
          title: 'Nội dung của tôi',
          description:
              'Theo dõi trạng thái bản nháp, nội dung chờ duyệt, bị từ chối hoặc đã xuất bản.',
          path: '/quan-tri/noi-dung',
        ),
      );
    }
    if (allowed('/quan-tri/hien-vat')) {
      final desc = switch (role) {
        'CURATOR' =>
          'Tạo, cập nhật hồ sơ hiện vật và quản lý ảnh, video tài nguyên số.',
        'EDITOR' =>
          'Xem danh sách hiện vật để soạn và chỉnh sửa bài giới thiệu công khai.',
        _ => 'Tra cứu hồ sơ hiện vật và theo dõi trạng thái xuất bản.',
      };
      actions.add(
        _QuickAction(
          icon: Icons.museum_outlined,
          title: 'Hiện vật',
          description: desc,
          path: '/quan-tri/hien-vat',
        ),
      );
    }
    if (allowed('/quan-tri/khu-trung-bay')) {
      actions.add(
        const _QuickAction(
          icon: Icons.place_outlined,
          title: 'Khu trưng bày',
          description:
              'Quản lý thông tin giới thiệu, ảnh bìa và thứ tự 5 khu trưng bày theo dòng lịch sử.',
          path: '/quan-tri/khu-trung-bay',
        ),
      );
    }
    if (allowed('/quan-tri/trien-lam')) {
      final desc = role == 'EDITOR'
          ? 'Tạo chuyên đề triển lãm mới, sắp xếp hiện vật và gửi duyệt xuất bản.'
          : 'Theo dõi các chuyên đề triển lãm đang diễn ra, sắp mở và đã kết thúc.';
      actions.add(
        _QuickAction(
          icon: Icons.collections_outlined,
          title: 'Triển lãm',
          description: desc,
          path: '/quan-tri/trien-lam',
        ),
      );
    }
    if (allowed('/quan-tri/ve')) {
      actions.add(
        const _QuickAction(
          icon: Icons.confirmation_number_outlined,
          title: 'Thiết lập bán vé',
          description:
              'Cấu hình loại vé, giá vé, khung giờ tham quan và lịch ngày đóng cửa.',
          path: '/quan-tri/ve',
        ),
      );
    }
    if (allowed('/quan-tri/bao-cao')) {
      actions.add(
        const _QuickAction(
          icon: Icons.bar_chart_outlined,
          title: 'Báo cáo doanh thu',
          description:
              'Thống kê doanh thu, số vé đã bán và lượt khách vào cổng theo khoảng ngày.',
          path: '/quan-tri/bao-cao',
        ),
      );
    }
    actions.add(
      const _QuickAction(
        icon: Icons.public,
        title: 'Cổng công khai',
        description:
            'Mở trang khách tham quan để kiểm tra nội dung và hình ảnh đang hiển thị.',
        path: '/',
      ),
    );
    return actions;
  }

  @override
  Widget build(BuildContext context) {
    final account = defaultSession.account;
    final role = defaultSession.role;
    final fullName = (account?['fullName'] as String?)?.trim();
    final roleLabel = roleLabels[role] ?? 'Nhân viên';
    final actions = _actionsFor(role);
    final theme = Theme.of(context);

    return AdminShell(
      title: 'Tổng quan',
      path: '/quan-tri',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: dcsvNavy,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.account_balance,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                fullName == null || fullName.isEmpty
                                    ? 'Chào mừng trở lại'
                                    : 'Xin chào, $fullName',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: dcsvNavy,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$roleLabel · Hệ thống quản trị nội dung Bảo tàng Dòng chảy Sử Việt',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Truy cập nhanh',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: dcsvNavy,
                  ),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 820
                        ? 3
                        : constraints.maxWidth >= 520
                        ? 2
                        : 1;
                    const spacing = 16.0;
                    final cardWidth =
                        (constraints.maxWidth - spacing * (columns - 1)) /
                        columns;
                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: [
                        for (final action in actions)
                          SizedBox(
                            width: cardWidth,
                            child: _ActionCard(action: action),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.action});

  final _QuickAction action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: () => context.go(action.path),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: dcsvAmber.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(action.icon, color: dcsvAmber, size: 22),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.arrow_forward,
                    size: 18,
                    color: Colors.black38,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                action.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: dcsvNavy,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                action.description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.black54,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
