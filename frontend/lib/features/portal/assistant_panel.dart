import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/theme.dart';
import 'artifact_public_view.dart';

/// Một lượt hỏi đáp. [answer] và [error] cùng null là đang chờ trả lời.
class AssistantTurn {
  AssistantTurn(this.question);

  final String question;
  String? answer;
  List<Map<String, dynamic>> sources = const [];
  String? error;
}

/// Cuộc trò chuyện giữ lại khi khách đóng khung hoặc sang trang khác; tải lại
/// trang web thì bắt đầu lại.
final List<AssistantTurn> assistantTurns = [];

const _suggestions = [
  'Trống đồng Ngọc Lũ có gì đặc biệt?',
  'Bảo tàng có những ấn vàng nào?',
  'Giá vé và giờ vào cửa thế nào?',
];

/// Mở khung trợ lý: góc dưới bên phải trên màn rộng, kín màn trên điện thoại.
Future<void> showAssistant(BuildContext context, {ApiClient? api}) {
  final router = GoRouter.of(context);
  return showDialog<void>(
    context: context,
    builder: (context) {
      final wide = MediaQuery.sizeOf(context).width >= 700;
      return Dialog(
        alignment: wide ? Alignment.bottomRight : null,
        insetPadding: wide ? const EdgeInsets.all(24) : EdgeInsets.zero,
        backgroundColor: dcsvCardWhite,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(wide ? 12 : 0),
          side: const BorderSide(color: dcsvBorder),
        ),
        child: ConstrainedBox(
          constraints: wide
              ? const BoxConstraints(maxWidth: 420, maxHeight: 640)
              : const BoxConstraints.expand(),
          child: AssistantPanel(
            api: api,
            onOpenArtifact: (code) {
              Navigator.of(context).pop();
              router.go('/hien-vat/$code');
            },
          ),
        ),
      );
    },
  );
}

/// US26 – Khung hỏi đáp với trợ lý AI (FR51).
class AssistantPanel extends StatefulWidget {
  const AssistantPanel({super.key, this.api, required this.onOpenArtifact});

  final ApiClient? api;
  final ValueChanged<String> onOpenArtifact;

  @override
  State<AssistantPanel> createState() => _AssistantPanelState();
}

class _AssistantPanelState extends State<AssistantPanel> {
  late final ApiClient _api = widget.api ?? ApiClient();
  final _input = TextEditingController();
  final _focus = FocusNode();

  bool get _waiting =>
      assistantTurns.any((t) => t.answer == null && t.error == null);

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _ask(String text) async {
    final question = text.trim();
    if (question.isEmpty || _waiting) return;
    _input.clear();
    final turn = AssistantTurn(question);
    final history = [
      for (final t in assistantTurns)
        if (t.answer != null) {'question': t.question, 'answer': t.answer},
    ];
    setState(() => assistantTurns.add(turn));
    try {
      final json = await _api.send('POST', '/api/v1/public/questions', {
        'question': question,
        'history': history,
      });
      turn.sources = (json['sources'] as List).cast<Map<String, dynamic>>();
      turn.answer = json['answer'] as String;
    } catch (error) {
      turn.error = errorText(error);
    }
    // Khung có thể đã đóng khi đang chờ; câu trả lời vẫn nằm trong danh sách.
    if (mounted) {
      setState(() {});
      _focus.requestFocus();
    }
  }

  void _retry(AssistantTurn turn) {
    assistantTurns.remove(turn);
    _ask(turn.question);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Trợ lý bảo tàng',
                  style: serifHeading(
                    theme.textTheme.titleMedium,
                    color: dcsvCrimson,
                  ),
                ),
              ),
              if (assistantTurns.isNotEmpty && !_waiting)
                IconButton(
                  tooltip: 'Cuộc trò chuyện mới',
                  icon: const Icon(Icons.refresh),
                  onPressed: () => setState(assistantTurns.clear),
                ),
              IconButton(
                tooltip: 'Đóng',
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          // Danh sách ngược: tin mới nhất luôn nằm sát ô nhập.
          child: assistantTurns.isEmpty
              ? _welcome(theme)
              : ListView(
                  reverse: true,
                  padding: const EdgeInsets.all(20),
                  children: [
                    for (final turn in assistantTurns.reversed)
                      _turn(theme, turn),
                  ],
                ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  focusNode: _focus,
                  autofocus: true,
                  textInputAction: TextInputAction.send,
                  inputFormatters: [LengthLimitingTextInputFormatter(500)],
                  decoration: const InputDecoration(
                    hintText: 'Hỏi về hiện vật, giờ mở cửa…',
                    isDense: true,
                  ),
                  onSubmitted: _ask,
                ),
              ),
              IconButton(
                tooltip: 'Gửi',
                color: dcsvCrimson,
                icon: const Icon(Icons.send),
                onPressed: _waiting ? null : () => _ask(_input.text),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Text(
            'Trợ lý AI có thể nhầm, bạn mở bài gốc để đối chiếu. Đừng gửi '
            'thông tin cá nhân.',
            style: theme.textTheme.bodySmall?.copyWith(color: dcsvInkMuted),
          ),
        ),
      ],
    );
  }

  Widget _welcome(ThemeData theme) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Text(
        'Chào bạn! Mình trả lời dựa trên bài giới thiệu hiện vật và thông tin '
        'tham quan của bảo tàng. Bạn thử hỏi:',
        style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
      ),
      const SizedBox(height: 12),
      for (final text in _suggestions)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
            onPressed: () => _ask(text),
            child: Text(text),
          ),
        ),
    ],
  );

  Widget _turn(ThemeData theme, AssistantTurn turn) => Padding(
    padding: const EdgeInsets.only(bottom: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Container(
            margin: const EdgeInsets.only(left: 48),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: dcsvSurfaceWarm,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(turn.question),
          ),
        ),
        const SizedBox(height: 14),
        if (turn.answer case final answer?)
          SelectionArea(
            child: DefaultTextStyle.merge(
              style: const TextStyle(height: 1.5),
              child: MarkdownView(
                source: answer,
                images: const {},
                imageBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          )
        else if (turn.error case final error?) ...[
          Text(error, style: TextStyle(color: theme.colorScheme.error)),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: _waiting ? null : () => _retry(turn),
              child: const Text('Thử lại'),
            ),
          ),
        ] else
          Row(
            children: [
              const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 10),
              Text(
                'Đang soạn câu trả lời…',
                style: theme.textTheme.bodySmall?.copyWith(color: dcsvInkMuted),
              ),
            ],
          ),
        if (turn.sources.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final source in turn.sources)
                ActionChip(
                  avatar: const Icon(Icons.menu_book_outlined, size: 16),
                  label: Text('${source['name']}'),
                  onPressed: () => widget.onOpenArtifact('${source['code']}'),
                ),
            ],
          ),
        ],
      ],
    ),
  );
}
