import 'dart:async';

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/html_shield.dart';
import '../../core/portal_theme.dart';
import '../../core/speech.dart';
import '../../core/theme.dart';
import 'artifact_public_view.dart';
import 'public_image.dart';
import 'tour_bar.dart';

/// Một lượt hỏi đáp. [answer] và [error] cùng null là đang chờ trả lời.
class AssistantTurn {
  AssistantTurn(this.question);

  final String question;

  /// Mã câu đã lưu ở máy chủ để gửi đánh giá, null thì không có nút đánh giá.
  String? id;
  bool? helpful;
  String? answer;

  /// Chữ đã hiện hết chưa; chưa thì đang hiện dần.
  bool revealed = false;
  List<Map<String, dynamic>> sources = const [];
  List<String> followUps = const [];
  bool showAllSources = false;
  String? error;
}

/// Cuộc trò chuyện giữ lại khi khách đóng khung hoặc sang trang khác; tải lại
/// trang web thì bắt đầu lại.
final List<AssistantTurn> assistantTurns = [];

/// Tăng khi có câu trả lời, để khung ở trang mới cũng vẽ lại nếu khách đã sang
/// trang khác trong lúc chờ.
final ValueNotifier<int> _answered = ValueNotifier(0);

/// Khung trên màn rộng đang mở hay không, và đang phóng to hay không. Để ngoài
/// trang để khung vẫn mở khi khách bấm sang bài khác.
final ValueNotifier<bool> assistantOpen = ValueNotifier(false);
final ValueNotifier<bool> assistantLarge = ValueNotifier(false);

/// Câu hỏi gửi từ ô khác trên trang (trang chủ); đặt giá trị thì khung mở ra và hỏi.
final ValueNotifier<String?> assistantQuestion = ValueNotifier(null);

/// Câu gợi ý lúc mở khung, theo trang khách đang xem.
List<String> assistantSuggestions(String path) => switch (path.split('/')[1]) {
  'hien-vat' => const [
    'Hiện vật này có gì đặc biệt?',
    'Hiện vật này được tìm thấy ở đâu?',
    'Có hiện vật nào tương tự không?',
  ],
  'mua-ve' || 've-cua-toi' || 'tham-quan' => const [
    'Giá vé cho từng đối tượng?',
    'Ngày mai còn chỗ không?',
    'Cuối tuần có mở cửa không?',
  ],
  'trien-lam' => const [
    'Triển lãm nào đang diễn ra?',
    'Sắp tới có triển lãm gì?',
  ],
  _ => const [
    'Trống đồng Ngọc Lũ có gì đặc biệt?',
    'Bảo tàng có những hiện vật nào bằng vàng?',
    'Gợi ý vài hiện vật triều Nguyễn cho bé 8 tuổi',
  ],
};

/// Mã hiện vật của trang đang mở, null nếu không phải trang hiện vật.
String? _openArtifact(String path) => path.startsWith('/hien-vat/')
    ? Uri.decodeComponent(path.split('/')[2])
    : null;

/// Lớp trợ lý phủ lên trang: nút «Hỏi trợ lý» và khung chat. Màn rộng là khung
/// ở góc, không che trang để khách vừa đọc vừa hỏi; màn hẹp mở kín màn hình.
class AssistantDock extends StatefulWidget {
  const AssistantDock({super.key, required this.path, this.api});

  /// Đường dẫn trang đang mở, để biết khách đang xem gì.
  final String path;
  final ApiClient? api;

  @override
  State<AssistantDock> createState() => _AssistantDockState();
}

class _AssistantDockState extends State<AssistantDock> {
  /// Chỉ tự đặt con trỏ khi khách vừa bấm mở, không cướp con trỏ của trang mới.
  bool _justOpened = false;

  @override
  void initState() {
    super.initState();
    assistantQuestion.addListener(_onQuestion);
  }

  @override
  void dispose() {
    assistantQuestion.removeListener(_onQuestion);
    super.dispose();
  }

  /// Khung tự lấy câu hỏi khi mở; ở đây chỉ lo mở khung.
  void _onQuestion() {
    if (assistantQuestion.value == null) return;
    if (MediaQuery.sizeOf(context).width >= 700) {
      assistantOpen.value = true;
    } else {
      _openFullScreen();
    }
  }

  void _openFullScreen() {
    final router = GoRouter.of(context);
    showDialog<void>(
      context: context,
      builder: (context) => Dialog.fullscreen(
        backgroundColor: dcsvCardWhite,
        child: AssistantPanel(
          api: widget.api,
          path: widget.path,
          autofocus: false,
          onClose: () => Navigator.of(context).pop(),
          onOpen: (path) {
            Navigator.of(context).pop();
            router.go(path);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 700;
    return ListenableBuilder(
      listenable: Listenable.merge([assistantOpen, assistantLarge]),
      builder: (context, _) => Align(
        alignment: Alignment.bottomRight,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: HtmlShield(
            child: wide && assistantOpen.value
                ? SizedBox(
                    width: assistantLarge.value
                        ? (size.width - 32).clamp(400, 760)
                        : 400,
                    height: assistantLarge.value
                        ? double.infinity
                        : (size.height * 0.75).clamp(360, 640),
                    child: Material(
                      color: dcsvCardWhite,
                      elevation: 8,
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.zero,
                        side: const BorderSide(color: dcsvBorder),
                      ),
                      child: AssistantPanel(
                        api: widget.api,
                        path: widget.path,
                        autofocus: _justOpened,
                        onToggleSize: () =>
                            assistantLarge.value = !assistantLarge.value,
                        onClose: () => assistantOpen.value = false,
                        onOpen: (path) => context.go(path),
                      ),
                    ),
                  )
                // Màn hẹp chỉ hiện biểu tượng để không che bài đang đọc.
                : FloatingActionButton.extended(
                    tooltip: 'Hỏi trợ lý',
                    backgroundColor: cinnabar,
                    foregroundColor: Colors.white,
                    shape: const RoundedRectangleBorder(),
                    isExtended: wide,
                    icon: const Icon(Icons.chat_outlined),
                    label: const Text('Hỏi trợ lý'),
                    onPressed: () {
                      if (!wide) return _openFullScreen();
                      _justOpened = true;
                      assistantOpen.value = true;
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

/// US26 – Khung hỏi đáp với trợ lý AI (FR51).
class AssistantPanel extends StatefulWidget {
  const AssistantPanel({
    super.key,
    this.api,
    required this.path,
    required this.autofocus,
    required this.onClose,
    required this.onOpen,
    this.onToggleSize,
  });

  final ApiClient? api;
  final String path;
  final bool autofocus;
  final VoidCallback onClose;

  /// Mở đường dẫn trong trang web.
  final ValueChanged<String> onOpen;

  /// Null thì không có nút phóng to (khung đã kín màn hình).
  final VoidCallback? onToggleSize;

  @override
  State<AssistantPanel> createState() => _AssistantPanelState();
}

class _AssistantPanelState extends State<AssistantPanel> {
  late final ApiClient _api = widget.api ?? ApiClient();
  final _input = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();

  // Khóa riêng cho từng khung: lúc chuyển trang có hai khung cùng tồn tại.
  final _keys = Expando<GlobalKey>();

  GlobalKey _keyOf(AssistantTurn turn) => _keys[turn] ??= GlobalKey();

  bool _listening = false;
  AssistantTurn? _speaking;

  bool get _waiting =>
      assistantTurns.any((t) => t.answer == null && t.error == null);

  @override
  void initState() {
    super.initState();
    _answered.addListener(_refresh);
    for (final turn in assistantTurns) {
      turn.revealed = turn.answer != null;
    }
    assistantQuestion.addListener(_takeQuestion);
    WidgetsBinding.instance.addPostFrameCallback((_) => _takeQuestion());
    canSpeak; // Gọi sớm để trình duyệt tải danh sách giọng đọc.
    if (assistantTurns.isNotEmpty) _showFromStart(assistantTurns.last);
  }

  @override
  void dispose() {
    _answered.removeListener(_refresh);
    assistantQuestion.removeListener(_takeQuestion);
    stopSpeaking();
    _input.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  void _takeQuestion() {
    final question = assistantQuestion.value;
    if (!mounted || question == null) return;
    assistantQuestion.value = null;
    _ask(question);
  }

  /// Cuộn để câu hỏi của [turn] nằm trên cùng: câu trả lời dài được đọc từ đầu.
  void _showFromStart(AssistantTurn turn) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = _keyOf(turn).currentContext;
        if (target != null) Scrollable.ensureVisible(target);
      });

  Future<void> _ask(String text) async {
    final question = text.trim();
    if (question.isEmpty || _waiting) return;
    _input.clear();
    stopSpeaking();
    final turn = AssistantTurn(question);
    final history = [
      for (final t in assistantTurns)
        if (t.answer != null)
          {
            'question': t.question,
            'answer': t.answer,
            'codes': [for (final source in t.sources) source['code']],
          },
    ];
    setState(() => assistantTurns.add(turn));
    _showFromStart(turn);
    try {
      final json = await _api.send('POST', '/api/v1/public/questions', {
        'question': question,
        'history': history,
        'artifactCode': ?_openArtifact(widget.path),
      });
      turn.sources = (json['sources'] as List).cast<Map<String, dynamic>>();
      turn.followUps = (json['followUps'] as List).cast<String>();
      turn.id = json['id'] as String?;
      turn.answer = json['answer'] as String;
    } catch (error) {
      turn.error = errorText(error);
    }
    // Khung có thể đã đóng khi đang chờ; câu trả lời vẫn nằm trong danh sách.
    _answered.value++;
    if (mounted) _showFromStart(turn);
  }

  Future<void> _rate(AssistantTurn turn, bool helpful) async {
    setState(() => turn.helpful = helpful);
    try {
      await _api.send('POST', '/api/v1/public/questions/${turn.id}/feedback', {
        'helpful': helpful,
      });
    } catch (_) {
      // Chưa gửi được thì trả nút về như cũ để khách bấm lại.
      if (mounted) setState(() => turn.helpful = null);
    }
  }

  /// Chữ nghe được chỉ điền vào ô, khách xem lại rồi mới gửi.
  Future<void> _listen() async {
    setState(() => _listening = true);
    final heard = await listen();
    if (!mounted) return;
    setState(() => _listening = false);
    if (heard.text case final text?) {
      _input.text = text;
      _focus.requestFocus();
    } else if (heard.error case final error?) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  void _toggleSpeech(AssistantTurn turn) {
    if (_speaking == turn) {
      stopSpeaking();
      setState(() => _speaking = null);
      return;
    }
    setState(() => _speaking = turn);
    speak(turn.answer!.replaceAll('**', ''), () {
      if (mounted && _speaking == turn) setState(() => _speaking = null);
    });
  }

  void _startTour(AssistantTurn turn) {
    // Nhường chỗ cho bài; khách mở lại khung thì cuộc trò chuyện vẫn còn.
    assistantOpen.value = false;
    widget.onOpen(tourPath([for (final s in turn.sources) '${s['code']}'], 0));
  }

  void _retry(AssistantTurn turn) {
    assistantTurns.remove(turn);
    _ask(turn.question);
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: paperTheme,
    child: Material(
      color: dcsvCardWhite,
      child: Builder(builder: (context) => _panel(Theme.of(context))),
    ),
  );

  Widget _panel(ThemeData theme) {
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
                  style: galleryHeading(
                    theme.textTheme.titleLarge,
                    color: cinnabar,
                  ),
                ),
              ),
              if (assistantTurns.isNotEmpty && !_waiting)
                IconButton(
                  tooltip: 'Cuộc trò chuyện mới',
                  icon: const Icon(Icons.refresh),
                  onPressed: () => setState(assistantTurns.clear),
                ),
              if (widget.onToggleSize case final toggle?)
                IconButton(
                  tooltip: assistantLarge.value ? 'Thu nhỏ' : 'Phóng to',
                  icon: Icon(
                    assistantLarge.value
                        ? Icons.close_fullscreen
                        : Icons.open_in_full,
                    size: 20,
                  ),
                  onPressed: toggle,
                ),
              IconButton(
                tooltip: 'Đóng',
                icon: const Icon(Icons.close),
                onPressed: widget.onClose,
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: SingleChildScrollView(
            controller: _scroll,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: assistantTurns.isEmpty
                  ? _welcome(theme)
                  : [for (final turn in assistantTurns) _turn(theme, turn)],
            ),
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
                  autofocus: widget.autofocus,
                  textInputAction: TextInputAction.send,
                  inputFormatters: [LengthLimitingTextInputFormatter(500)],
                  decoration: InputDecoration(
                    hintText: _openArtifact(widget.path) == null
                        ? 'Hỏi về hiện vật, giờ mở cửa…'
                        : 'Hỏi về hiện vật đang xem…',
                    isDense: true,
                  ),
                  onSubmitted: (text) {
                    _ask(text);
                    _focus.requestFocus();
                  },
                ),
              ),
              if (canListen)
                IconButton(
                  tooltip: _listening ? 'Đang nghe…' : 'Hỏi bằng giọng nói',
                  color: _listening ? dcsvGold : cinnabar,
                  icon: Icon(_listening ? Icons.hearing : Icons.mic_none),
                  onPressed: _listening || _waiting ? null : _listen,
                ),
              IconButton(
                tooltip: 'Gửi',
                color: cinnabar,
                icon: const Icon(Icons.send),
                onPressed: _waiting ? null : () => _ask(_input.text),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Text(
            'Trợ lý AI có thể nhầm, bạn mở bài gốc để đối chiếu. Câu hỏi được lưu '
            'ẩn danh 90 ngày để cải thiện, đừng gửi thông tin cá nhân.',
            style: theme.textTheme.bodySmall?.copyWith(color: dcsvInkMuted),
          ),
        ),
      ],
    );
  }

  List<Widget> _welcome(ThemeData theme) => [
    Text(
      _openArtifact(widget.path) == null
          ? 'Chào bạn! Mình trả lời về hiện vật, triển lãm, giá vé và chỗ trống '
                'của bảo tàng. Bạn thử hỏi:'
          : 'Chào bạn! Mình biết bạn đang xem hiện vật nào, nên cứ hỏi «hiện vật '
                'này…». Bạn thử hỏi:',
      style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
    ),
    const SizedBox(height: 12),
    ..._questionButtons(assistantSuggestions(widget.path)),
  ];

  List<Widget> _questionButtons(List<String> questions) => [
    for (final text in questions)
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
          onPressed: _waiting ? null : () => _ask(text),
          child: Text(text),
        ),
      ),
  ];

  Widget _turn(ThemeData theme, AssistantTurn turn) => Padding(
    key: _keyOf(turn),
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
        if (turn.answer case final answer?) ...[
          SelectionArea(
            child: DefaultTextStyle.merge(
              style: const TextStyle(height: 1.5),
              child: turn.revealed || MediaQuery.disableAnimationsOf(context)
                  ? _markdown(answer)
                  : _Reveal(
                      text: answer,
                      builder: _markdown,
                      onDone: () => setState(() => turn.revealed = true),
                    ),
            ),
          ),
          _answerActions(turn),
        ] else if (turn.error case final error?) ...[
          Text(error, style: TextStyle(color: theme.colorScheme.error)),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: _waiting ? null : () => _retry(turn),
              child: const Text('Thử lại'),
            ),
          ),
        ] else
          const _Waiting(),
        if (turn.sources.isNotEmpty) ...[
          const SizedBox(height: 12),
          for (final source
              in turn.showAllSources ? turn.sources : turn.sources.take(3))
            _sourceCard(theme, source),
          if (turn.sources.length > 3)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () =>
                    setState(() => turn.showAllSources = !turn.showAllSources),
                child: Text(
                  turn.showAllSources
                      ? 'Thu gọn'
                      : 'Xem thêm ${turn.sources.length - 3} hiện vật',
                ),
              ),
            ),
        ],
        if (turn.sources.length >= 3) ...[
          const SizedBox(height: 4),
          FilledButton.icon(
            onPressed: () => _startTour(turn),
            icon: const Icon(Icons.route_outlined, size: 18),
            label: Text('Xem lần lượt ${turn.sources.length} hiện vật'),
          ),
        ],
        if (turn == assistantTurns.last && turn.followUps.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            'Hỏi tiếp',
            style: theme.textTheme.bodySmall?.copyWith(color: dcsvInkMuted),
          ),
          const SizedBox(height: 8),
          ..._questionButtons(turn.followUps),
        ],
      ],
    ),
  );

  Widget _markdown(String source) => MarkdownView(
    source: source,
    images: const {},
    imageBuilder: (_, _, _) => const SizedBox.shrink(),
  );

  Widget _answerActions(AssistantTurn turn) => Row(
    children: [
      if (canSpeak)
        IconButton(
          tooltip: _speaking == turn ? 'Dừng đọc' : 'Đọc thành tiếng',
          iconSize: 18,
          color: dcsvInkMuted,
          icon: Icon(
            _speaking == turn
                ? Icons.stop_circle_outlined
                : Icons.volume_up_outlined,
          ),
          onPressed: () => _toggleSpeech(turn),
        ),
      if (turn.id != null)
        for (final (value, label, icon, selectedIcon) in const [
          (true, 'Hữu ích', Icons.thumb_up_outlined, Icons.thumb_up),
          (false, 'Chưa đúng', Icons.thumb_down_outlined, Icons.thumb_down),
        ])
          IconButton(
            tooltip: label,
            iconSize: 18,
            isSelected: turn.helpful == value,
            color: dcsvInkMuted,
            icon: Icon(icon),
            selectedIcon: Icon(selectedIcon, color: cinnabar),
            onPressed: () => _rate(turn, value),
          ),
    ],
  );

  /// Thẻ hiện vật được nhắc trong câu trả lời: ảnh nhỏ, tên, niên đại.
  Widget _sourceCard(ThemeData theme, Map<String, dynamic> source) {
    final code = '${source['code']}';
    final cover = source['coverMediaId'];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: InkWell(
          onTap: () => widget.onOpen('/hien-vat/$code'),
          child: Row(
            children: [
              SizedBox(
                width: 84,
                height: 64,
                child: cover == null
                    ? const ImagePlaceholder()
                    : publicImage('/media/$cover/file'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${source['name']}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: galleryHeading(
                        theme.textTheme.titleSmall,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '${source['dating'] ?? ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: dcsvInkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: dcsvInkMuted),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hiện [text] dần từ đầu trong khoảng một giây. Chỗ cho cả câu được giữ sẵn để
/// phần bên dưới không nhảy.
class _Reveal extends StatelessWidget {
  const _Reveal({
    required this.text,
    required this.builder,
    required this.onDone,
  });

  final String text;
  final Widget Function(String source) builder;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      ExcludeSemantics(child: Opacity(opacity: 0, child: builder(text))),
      TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: (text.length * 4).clamp(300, 1500)),
        onEnd: onDone,
        builder: (context, value, _) =>
            builder(revealedPart(text, (text.length * value).round())),
      ),
    ],
  );
}

/// Khoảng [length] chữ đầu của [text], cắt ở cuối từ và đóng dấu đậm còn dở.
String revealedPart(String text, int length) {
  if (length >= text.length) return text;
  final cut = text.lastIndexOf(RegExp(r'\s'), length);
  if (cut <= 0) return '';
  final part = text.substring(0, cut);
  return '**'.allMatches(part).length.isOdd ? '$part**' : part;
}

/// Dòng chờ, đổi lời theo thời gian để khách biết trợ lý vẫn đang làm.
class _Waiting extends StatefulWidget {
  const _Waiting();

  @override
  State<_Waiting> createState() => _WaitingState();
}

class _WaitingState extends State<_Waiting> {
  int _seconds = 0;
  late final _timer = Timer.periodic(
    const Duration(seconds: 1),
    (_) => setState(() => _seconds++),
  );

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const SizedBox.square(
        dimension: 16,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      const SizedBox(width: 10),
      Flexible(
        child: Text(
          _seconds < 2
              ? 'Đang tìm trong bài giới thiệu hiện vật…'
              : _seconds < 7
              ? 'Đang soạn câu trả lời…'
              : 'Câu này cần đối chiếu nhiều hiện vật, bạn chờ thêm chút nhé…',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: dcsvInkMuted),
        ),
      ),
    ],
  );
}
