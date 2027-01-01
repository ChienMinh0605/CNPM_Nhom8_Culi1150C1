import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/formatters.dart';
import '../portal/artifact_public_view.dart';
import 'admin_shell.dart';
import 'settings_section.dart';

/// US26 – Câu hỏi khách gửi trợ lý AI (FR54): xem câu nào bảo tàng chưa có thông
/// tin để viết thêm bài, câu nào khách báo trợ lý trả lời chưa đúng.
class AssistantQuestionsPage extends StatefulWidget {
  const AssistantQuestionsPage({super.key, this.api});

  final ApiClient? api;

  @override
  State<AssistantQuestionsPage> createState() => _AssistantQuestionsPageState();
}

class _AssistantQuestionsPageState extends State<AssistantQuestionsPage> {
  late final ApiClient _api = widget.api ?? ApiClient();
  String _filter = 'unanswered';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AdminShell(
      title: 'Câu hỏi của khách',
      path: '/quan-tri/cau-hoi',
      body: SettingsSection(
        key: ValueKey(_filter),
        api: _api,
        path: '/api/v1/assistant/questions?filter=$_filter',
        title: 'Khách đã hỏi trợ lý những gì',
        description:
            'Xem câu bảo tàng chưa có thông tin để viết thêm bài giới thiệu. '
            'Câu hỏi không kèm tên hay tài khoản khách, tự xóa sau 90 ngày.',
        header: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (value, label) in const [
              ('unanswered', 'Chưa có thông tin'),
              ('unhelpful', 'Khách báo chưa đúng'),
              ('', 'Tất cả'),
            ])
              ChoiceChip(
                label: Text(label),
                selected: _filter == value,
                onSelected: (_) => setState(() => _filter = value),
              ),
          ],
        ),
        emptyText: 'Không có câu hỏi nào.',
        rowBuilder: (context, item, reload) => ExpansionTile(
          shape: const Border(),
          title: Text('${item['question']}'),
          subtitle: Text(
            [
              formatDate(DateTime.parse('${item['askedAt']}').toLocal()),
              if (item['unanswered'] == true) 'Bảo tàng chưa có thông tin',
              if (item['helpful'] == true) 'Khách thấy hữu ích',
              if (item['helpful'] == false) 'Khách báo chưa đúng',
            ].join(' · '),
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MarkdownView(
              source: '${item['answer']}',
              images: const {},
              imageBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}
