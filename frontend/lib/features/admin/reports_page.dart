import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/formatters.dart';
import '../../core/theme.dart';
import 'admin_shell.dart';

String _ymd(DateTime date) => date.toIso8601String().substring(0, 10);

/// US22 – Báo cáo doanh thu và lượt khách (FR46) cho Quản lý bảo tàng.
class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key, this.api});

  final ApiClient? api;

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  late final ApiClient _api = widget.api ?? ApiClient();
  final _formKey = GlobalKey<FormState>();
  final _fromText = TextEditingController();
  final _toText = TextEditingController();
  final _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _from;
  late DateTime _to;
  late Future<Map<String, dynamic>> _report;

  @override
  void initState() {
    super.initState();
    _setRange(DateTime(_today.year, _today.month, 1), _today);
    _report = _load();
  }

  @override
  void dispose() {
    _fromText.dispose();
    _toText.dispose();
    super.dispose();
  }

  void _setRange(DateTime from, DateTime to) {
    _from = from;
    _to = to;
    _fromText.text = formatDate(from);
    _toText.text = formatDate(to);
  }

  Future<Map<String, dynamic>> _load() => _api.getJson(
    '/api/v1/reports/revenue?from=${_ymd(_from)}&to=${_ymd(_to)}',
  );

  /// Kiểm hai ngày (lỗi hiện cạnh trường, NFR10); đúng thì tải lại báo cáo.
  void _run() {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _report = _load();
    });
  }

  String? _checkFrom() =>
      _from.isAfter(_to) ? 'Từ ngày phải trước hoặc bằng Đến ngày' : null;

  String? _checkTo() =>
      !_from.isAfter(_to) && _to.isAfter(DateUtils.addDaysToDate(_from, 365))
      ? 'Tối đa 366 ngày'
      : null;

  Future<void> _pick(bool from) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: from ? _from : _to,
      firstDate: DateTime(2000),
      lastDate: _today,
      helpText: from ? 'Chọn từ ngày' : 'Chọn đến ngày',
    );
    if (picked == null) return;
    setState(() => from ? _setRange(picked, _to) : _setRange(_from, picked));
    _run();
  }

  void _quick(DateTime from, DateTime to) {
    setState(() => _setRange(from, to));
    _run();
  }

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 600;
    final month = DateTime(_today.year, _today.month, 1);
    return AdminShell(
      title: 'Báo cáo',
      path: '/quan-tri/bao-cao',
      body: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: ListView(
            padding: EdgeInsets.all(narrow ? 16 : 32),
            children: [
              Form(
                key: _formKey,
                child: Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    for (final (from, controller, label) in [
                      (true, _fromText, 'Từ ngày'),
                      (false, _toText, 'Đến ngày'),
                    ])
                      SizedBox(
                        width: narrow ? double.infinity : 200,
                        child: TextFormField(
                          controller: controller,
                          readOnly: true,
                          onTap: () => _pick(from),
                          decoration: InputDecoration(
                            labelText: label,
                            hintText: 'dd/mm/yyyy',
                            suffixIcon: const Icon(
                              Icons.calendar_today_outlined,
                            ),
                            errorMaxLines: 2,
                          ),
                          validator: (_) => from ? _checkFrom() : _checkTo(),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: () =>
                        _quick(DateUtils.addDaysToDate(_today, -6), _today),
                    child: const Text('7 ngày qua'),
                  ),
                  OutlinedButton(
                    onPressed: () => _quick(month, _today),
                    child: const Text('Tháng này'),
                  ),
                  OutlinedButton(
                    onPressed: () => _quick(
                      DateTime(_today.year, _today.month - 1, 1),
                      DateTime(_today.year, _today.month, 0),
                    ),
                    child: const Text('Tháng trước'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              FutureBuilder<Map<String, dynamic>>(
                future: _report,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (snapshot.hasError) {
                    return Column(
                      children: [
                        Text(errorText(snapshot.error!)),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: _run,
                          child: const Text('Thử lại'),
                        ),
                      ],
                    );
                  }
                  return _Report(report: snapshot.data!);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Report extends StatelessWidget {
  const _Report({required this.report});

  final Map<String, dynamic> report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = TextStyle(color: theme.colorScheme.onSurfaceVariant);
    final revenue = report['revenue'] as int;
    final sold = report['ticketsSold'] as int;
    final visitors = report['visitors'] as int;
    final types = (report['byTicketType'] as List).cast<Map<String, dynamic>>();
    final days = (report['byDay'] as List).cast<Map<String, dynamic>>();
    final activeDays = days
        .where(
          (d) =>
              d['revenue'] != 0 || d['ticketsSold'] != 0 || d['visitors'] != 0,
        )
        .toList();

    Widget title(String text) => Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(text, style: theme.textTheme.titleMedium),
    );

    // Màn hẹp thì bảng cuộn ngang thay vì bóp chữ.
    Widget table(List<String> headers, List<List<String>> rows) => Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: [
            for (final (i, header) in headers.indexed)
              DataColumn(label: Text(header), numeric: i > 0),
          ],
          rows: [
            for (final row in rows)
              DataRow(cells: [for (final cell in row) DataCell(Text(cell))]),
          ],
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, (value, label)) in [
                (formatVnd(revenue), 'Doanh thu'),
                ('$sold', 'Vé đã bán'),
                ('$visitors', 'Khách vào cổng'),
              ].indexed) ...[
                if (index > 0) const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              value,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            label,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (activeDays.isEmpty)
          Padding(
            padding: const EdgeInsets.all(40),
            child: Text(
              'Không có số liệu bán vé hay lượt khách trong khoảng ngày này.',
              textAlign: TextAlign.center,
              style: muted,
            ),
          )
        else ...[
          if (revenue > 0) ...[
            title('Doanh thu theo ngày'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _RevenueChart(days: days),
              ),
            ),
          ],
          title('Theo loại vé'),
          table(
            ['Loại vé', 'Vé bán', 'Doanh thu', 'Khách vào'],
            [
              for (final t in types)
                [
                  t['name'] as String,
                  '${t['ticketsSold']}',
                  formatVnd(t['revenue'] as int),
                  '${t['visitors']}',
                ],
            ],
          ),
          title('Theo ngày (chỉ ngày có số liệu)'),
          table(
            ['Ngày', 'Vé bán', 'Doanh thu', 'Khách vào'],
            [
              for (final d in activeDays)
                [
                  formatDate(DateTime.parse(d['date'] as String)),
                  '${d['ticketsSold']}',
                  formatVnd(d['revenue'] as int),
                  '${d['visitors']}',
                ],
            ],
          ),
        ],
      ],
    );
  }
}

/// Biểu đồ cột doanh thu mỗi ngày, rê chuột hoặc nhấn giữ một cột để xem số.
class _RevenueChart extends StatelessWidget {
  const _RevenueChart({required this.days});

  final List<Map<String, dynamic>> days;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    final top = days
        .map((d) => d['revenue'] as int)
        .reduce((a, b) => a > b ? a : b);
    String date(Map<String, dynamic> d) =>
        formatDate(DateTime.parse(d['date'] as String));
    // Nhiều ngày thì bỏ khe giữa các cột để cột không bị mất.
    final gap = days.length <= 62 ? 1.0 : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Cao nhất: ${formatVnd(top)}', style: muted),
        const SizedBox(height: 8),
        SizedBox(
          height: 160,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final d in days)
                Expanded(
                  child: Tooltip(
                    message: '${date(d)}: ${formatVnd(d['revenue'] as int)}',
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: gap),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          heightFactor: (d['revenue'] as int) / top,
                          widthFactor: 1,
                          child: const ColoredBox(color: dcsvNavy),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const Divider(height: 1),
        const SizedBox(height: 4),
        Row(
          children: [
            Text(date(days.first), style: muted),
            const Spacer(),
            Text(date(days.last), style: muted),
          ],
        ),
      ],
    );
  }
}
