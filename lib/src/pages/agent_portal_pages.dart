import 'package:flutter/material.dart';

import '../api_client.dart';

const _navy = Color(0xFF10223D);
const _gold = Color(0xFFD9A441);
const _muted = Color(0xFF667085);
const _line = Color(0xFFE4E7EC);

String _money(Object? value) {
  final number = num.tryParse('$value') ?? 0;
  return '₹${number.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',')}';
}

String _date(Object? value) {
  final text = value?.toString() ?? '';
  if (text.isEmpty) return '—';
  final parsed = DateTime.tryParse(text);
  if (parsed == null) return text;
  return '${parsed.day.toString().padLeft(2, '0')}/${parsed.month.toString().padLeft(2, '0')}/${parsed.year}';
}

Map<String, dynamic> _data(Map<String, dynamic>? response) =>
    Map<String, dynamic>.from(response?['data'] as Map? ?? const {});

String _plainNumber(Object? value) {
  final parsed = num.tryParse('$value');
  if (parsed == null) return '${value ?? '—'}';
  return parsed.toStringAsFixed(parsed == parsed.roundToDouble() ? 0 : 2);
}

class _LegacyPageHeader extends StatelessWidget {
  const _LegacyPageHeader({required this.title, required this.section});

  final String title;
  final String section;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Color(0xFF212529),
              fontSize: 32,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        if (MediaQuery.sizeOf(context).width >= 760)
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(
                  text: 'Home',
                  style: TextStyle(color: Color(0xFF007BFF)),
                ),
                if (section.isNotEmpty) ...[
                  const TextSpan(text: '  /  '),
                  TextSpan(
                    text: section,
                    style: const TextStyle(color: Color(0xFF007BFF)),
                  ),
                ],
                TextSpan(text: '  /  $title'),
              ],
            ),
            style: const TextStyle(color: Color(0xFF6C757D), fontSize: 14),
          ),
      ],
    ),
  );
}

class AgentPortalDashboardPage extends StatefulWidget {
  const AgentPortalDashboardPage({
    super.key,
    required this.api,
    required this.user,
  });

  final ApiClient api;
  final Map<String, dynamic> user;

  @override
  State<AgentPortalDashboardPage> createState() =>
      _AgentPortalDashboardPageState();
}

class _AgentPortalDashboardPageState extends State<AgentPortalDashboardPage> {
  late Future<Map<String, dynamic>> _request = widget.api.get(
    'agent/portal?view=dashboard',
  );

  void _refresh() => setState(() {
    _request = widget.api.get(
      'agent/portal?view=dashboard',
      forceRefresh: true,
    );
  });

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
    future: _request,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const _PortalLoading();
      }
      if (snapshot.hasError) {
        return _PortalError(error: snapshot.error, retry: _refresh);
      }
      final portal = _data(snapshot.data);
      final summary = Map<String, dynamic>.from(
        portal['summary'] as Map? ?? const {},
      );
      return RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          children: [
            const _LegacyPageHeader(title: 'Dashboard', section: ''),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 1180
                    ? 4
                    : constraints.maxWidth >= 650
                    ? 2
                    : 1;
                final width =
                    (constraints.maxWidth - (columns - 1) * 12) / columns;
                final tiles = <Widget>[
                  _LegacyDashboardTile(
                    title: '${summary['code'] ?? '—'}',
                    value: '${summary['name'] ?? 'Agent'}',
                    detail: 'Join Date ${_date(summary['joinedAt'])}',
                    icon: Icons.account_circle_rounded,
                    color: const Color(0xFF17A2B8),
                    footer: 'ID Card',
                  ),
                  _LegacyDashboardTile(
                    title: '${summary['rank'] ?? 'Agent'}',
                    value: 'Rank',
                    icon: Icons.camera_rounded,
                    color: const Color(0xFFE600B8),
                  ),
                  _LegacyDashboardTile(
                    title: _plainNumber(summary['directs']),
                    value: 'Directs',
                    icon: Icons.person_rounded,
                    color: const Color(0xFF28A745),
                  ),
                  _LegacyDashboardTile(
                    title: _plainNumber(summary['team']),
                    value: 'Team',
                    icon: Icons.person_add_rounded,
                    color: const Color(0xFFFF851B),
                    darkText: true,
                  ),
                  _LegacyDashboardTile(
                    title: _money(summary['selfBusiness']),
                    value: 'Self Business',
                    icon: Icons.shopping_bag_rounded,
                    color: const Color(0xFFFFC107),
                    darkText: true,
                  ),
                  _LegacyDashboardTile(
                    title: _money(summary['teamBusiness']),
                    value: 'Team Business',
                    icon: Icons.pie_chart_rounded,
                    color: const Color(0xFFDC3545),
                  ),
                  _LegacyDashboardTile(
                    title: _money(summary['netCommission']),
                    value: 'Net Commission',
                    icon: Icons.business_center_rounded,
                    color: const Color(0xFF007BFF),
                  ),
                  _LegacyDashboardTile(
                    title: _money(summary['balance']),
                    value: 'Balance',
                    icon: Icons.payments_rounded,
                    color: const Color(0xFF6C757D),
                  ),
                  _LegacyDashboardTile(
                    title: _plainNumber(summary['levelCleared']),
                    value: 'Level Cleared',
                    icon: Icons.explore_rounded,
                    color: const Color(0xFF17A2B8),
                  ),
                  _LegacyDashboardTile(
                    title: '${summary['currentReward'] ?? 'None'}',
                    value: 'Current Reward',
                    icon: Icons.sentiment_satisfied_alt_rounded,
                    color: const Color(0xFF00E676),
                    darkText: true,
                  ),
                  _LegacyDashboardTile(
                    title: _plainNumber(summary['nextLevel']),
                    value: 'Next Level',
                    icon: Icons.warning_rounded,
                    color: const Color(0xFFD81B60),
                  ),
                  _LegacyDashboardTile(
                    title: _money(summary['nextTarget']),
                    value: 'Next Target',
                    icon: Icons.speed_rounded,
                    color: const Color(0xFF3D9970),
                  ),
                ];
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final tile in tiles)
                      SizedBox(width: width, child: tile),
                  ],
                );
              },
            ),
          ],
        ),
      );
    },
  );
}

class _LegacyDashboardTile extends StatelessWidget {
  const _LegacyDashboardTile({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.detail,
    this.footer = 'More info',
    this.darkText = false,
  });

  final String title;
  final String value;
  final String? detail;
  final String footer;
  final IconData icon;
  final Color color;
  final bool darkText;

  @override
  Widget build(BuildContext context) {
    final foreground = darkText ? const Color(0xFF212529) : Colors.white;
    return Container(
      height: 154,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 3,
            offset: Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned(
                  right: 16,
                  top: 22,
                  child: Icon(
                    icon,
                    size: 68,
                    color: Colors.black.withValues(alpha: .14),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 82, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: foreground,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        value,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: foreground,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (detail != null) ...[
                        const SizedBox(height: 5),
                        Text(
                          detail!,
                          style: TextStyle(color: foreground, fontSize: 14),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 32,
            width: double.infinity,
            color: Colors.black.withValues(alpha: .1),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  footer,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 5),
                Icon(
                  Icons.arrow_circle_right_rounded,
                  color: foreground,
                  size: 17,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AgentPlotBookingPage extends StatefulWidget {
  const AgentPlotBookingPage({
    super.key,
    required this.api,
    required this.agentId,
  });

  final ApiClient api;
  final String agentId;

  @override
  State<AgentPlotBookingPage> createState() => _AgentPlotBookingPageState();
}

class _AgentPlotBookingPageState extends State<AgentPlotBookingPage> {
  static const _pageSize = 200;
  List<Map<String, dynamic>> _projects = [];
  List<Map<String, dynamic>> _customers = [];
  List<Map<String, dynamic>> _paymentOptions = [];
  ApiPage? _plots;
  String? _projectId;
  String? _size;
  Map<String, dynamic>? _selectedPlot;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        widget.api.list('projects', limit: 200),
        widget.api.list('customers', limit: 200),
        widget.api.list('paymentOptions', limit: 200),
      ]);
      _projects = results[0];
      _customers = results[1];
      _paymentOptions = results[2];
      _projectId = _projects.isEmpty ? null : '${_projects.first['id']}';
      await _loadPlots();
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadPlots({int page = 1, bool forceRefresh = false}) async {
    final projectId = _projectId;
    if (projectId == null) {
      if (mounted) setState(() => _plots = null);
      return;
    }
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final result = await widget.api.listPage(
        'plots',
        page: page,
        limit: _pageSize,
        filters: {
          'projectId': projectId,
          if (_size?.isNotEmpty == true) 'size': _size!,
        },
        forceRefresh: forceRefresh,
      );
      if (!mounted) return;
      setState(() {
        _plots = result;
        _selectedPlot = null;
      });
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openBooking() async {
    final plot = _selectedPlot;
    if (plot == null) return;
    final values = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _AgentBookingDialog(
        plot: plot,
        customers: _customers,
        paymentOptions: _paymentOptions,
        agentId: widget.agentId,
      ),
    );
    if (values == null || !mounted) return;
    if (widget.api.readOnly) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Booking form validated. The live database is read only, so no record was changed.',
          ),
        ),
      );
      return;
    }
    try {
      await widget.api.create('bookings', values);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Plot booking saved successfully.')),
      );
      await _loadPlots(forceRefresh: true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString()),
            backgroundColor: const Color(0xFFB42318),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = _plots?.rows ?? const <Map<String, dynamic>>[];
    final facets = _plots?.metadata['facets'];
    final sizes = facets is Map && facets['sizes'] is List
        ? (facets['sizes'] as List).map((value) => '$value').toList()
        : <String>[];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      children: [
        const _LegacyPageHeader(
          title: 'Check Availability',
          section: 'Plot Check Availability',
        ),
        Card(
          margin: EdgeInsets.zero,
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _LegacyFilterRow(
                  label: 'Select Project',
                  child: DropdownButtonFormField<String>(
                    initialValue: _projectId,
                    decoration: _legacyInputDecoration(),
                    items: _projects
                        .map(
                          (project) => DropdownMenuItem(
                            value: '${project['id']}',
                            child: Text('${project['name'] ?? ''}'),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _projectId = value;
                        _size = null;
                      });
                      _loadPlots();
                    },
                  ),
                ),
                const SizedBox(height: 14),
                _LegacyFilterRow(
                  label: 'Select Size:',
                  child: Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String?>(
                          initialValue: _size,
                          decoration: _legacyInputDecoration(),
                          items: [
                            DropdownMenuItem<String?>(
                              value: null,
                              child: Text(
                                '--Select All-- (${_plots?.total ?? 0})',
                              ),
                            ),
                            ...sizes.map(
                              (size) => DropdownMenuItem<String?>(
                                value: size,
                                child: Text(size),
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() => _size = value);
                            _loadPlots();
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        height: 38,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF007BFF),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          onPressed: _selectedPlot == null
                              ? null
                              : _openBooking,
                          icon: const Icon(Icons.assignment_add, size: 17),
                          label: const Text('Book Selected Plot'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Refresh availability',
                        onPressed: _loading
                            ? null
                            : () => _loadPlots(
                                page: _plots?.page ?? 1,
                                forceRefresh: true,
                              ),
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                    ],
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: const TextStyle(color: Color(0xFFB42318)),
                  ),
                ],
                const SizedBox(height: 22),
                if (_loading)
                  const LinearProgressIndicator(color: Color(0xFF007BFF))
                else if (rows.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 36),
                    child: Center(
                      child: Text('No plots match the selected filters.'),
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) => Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: rows.map((plot) {
                        final status = '${plot['status'] ?? ''}'.toLowerCase();
                        final available =
                            status == 'available' ||
                            status == 'vacant' ||
                            status == 'open';
                        final selected =
                            '${_selectedPlot?['id']}' == '${plot['id']}';
                        final color = selected
                            ? const Color(0xFF6C757D)
                            : available
                            ? const Color(0xFF28A745)
                            : status.contains('sold')
                            ? const Color(0xFF6C757D)
                            : const Color(0xFF007BFF);
                        return Tooltip(
                          message:
                              'Plot ${plot['number'] ?? '—'} · ${status.isEmpty ? 'unknown' : status}',
                          child: SizedBox(
                            width: 66,
                            height: 46,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                padding: EdgeInsets.zero,
                                backgroundColor: color,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: color,
                                disabledForegroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(2),
                                ),
                                elevation: 1,
                              ),
                              onPressed: available
                                  ? () => setState(
                                      () => _selectedPlot = selected
                                          ? null
                                          : plot,
                                    )
                                  : null,
                              child: Text(
                                '${plot['number'] ?? '—'}',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                if (_plots != null && _plots!.pages > 1) ...[
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Text(
                        '${_plots!.total} plots · Page ${_plots!.page} of ${_plots!.pages}',
                        style: const TextStyle(color: Color(0xFF6C757D)),
                      ),
                      const Spacer(),
                      IconButton.outlined(
                        onPressed: _plots!.page > 1
                            ? () => _loadPlots(page: _plots!.page - 1)
                            : null,
                        icon: const Icon(Icons.chevron_left_rounded),
                      ),
                      const SizedBox(width: 8),
                      IconButton.outlined(
                        onPressed: _plots!.page < _plots!.pages
                            ? () => _loadPlots(page: _plots!.page + 1)
                            : null,
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

InputDecoration _legacyInputDecoration() => const InputDecoration(
  isDense: true,
  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 11),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(2)),
    borderSide: BorderSide(color: Color(0xFFCED4DA)),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(2)),
    borderSide: BorderSide(color: Color(0xFFCED4DA)),
  ),
);

class _LegacyFilterRow extends StatelessWidget {
  const _LegacyFilterRow({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final narrow = constraints.maxWidth < 700;
      if (narrow) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 7),
            child,
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 180,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: child),
        ],
      );
    },
  );
}

class _AgentBookingDialog extends StatefulWidget {
  const _AgentBookingDialog({
    required this.plot,
    required this.customers,
    required this.paymentOptions,
    required this.agentId,
  });

  final Map<String, dynamic> plot;
  final List<Map<String, dynamic>> customers;
  final List<Map<String, dynamic>> paymentOptions;
  final String agentId;

  @override
  State<_AgentBookingDialog> createState() => _AgentBookingDialogState();
}

class _AgentBookingDialogState extends State<_AgentBookingDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _bookingAmount;
  late final TextEditingController _paidAmount;
  late final TextEditingController _installmentCount;
  late final TextEditingController _installmentAmount;
  late final TextEditingController _bookingDate;
  String? _customerId;
  String? _paymentPlan;
  String _paymentMode = 'CASH';

  @override
  void initState() {
    super.initState();
    _customerId = widget.customers.isEmpty
        ? null
        : '${widget.customers.first['id']}';
    _paymentPlan = widget.paymentOptions.isEmpty
        ? null
        : '${widget.paymentOptions.first['name']}';
    _bookingAmount = TextEditingController(
      text: '${widget.plot['bookingAmount'] ?? ''}',
    );
    _paidAmount = TextEditingController();
    _installmentCount = TextEditingController(text: '1');
    _installmentAmount = TextEditingController();
    _bookingDate = TextEditingController(
      text: DateTime.now().toIso8601String().substring(0, 10),
    );
  }

  @override
  void dispose() {
    _bookingAmount.dispose();
    _paidAmount.dispose();
    _installmentCount.dispose();
    _installmentAmount.dispose();
    _bookingDate.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Required' : null;

  String? _positive(String? value) {
    final number = num.tryParse(value ?? '');
    return number == null || number < 0 ? 'Enter a valid amount' : null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate() || _customerId == null) return;
    Navigator.pop(context, {
      'customerId': _customerId,
      'agentId': widget.agentId,
      'projectId': widget.plot['projectId'],
      'plotId': widget.plot['id'],
      'plotValue': num.tryParse('${widget.plot['value'] ?? 0}') ?? 0,
      'bookingAmount': num.tryParse(_bookingAmount.text) ?? 0,
      'paidAmount': num.tryParse(_paidAmount.text) ?? 0,
      'paymentPlan': _paymentPlan ?? '',
      'paymentMode': _paymentMode,
      'installmentCount': int.tryParse(_installmentCount.text) ?? 0,
      'installmentAmount': num.tryParse(_installmentAmount.text) ?? 0,
      'bookedAt': _bookingDate.text,
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Plot Booking'),
    content: SizedBox(
      width: 720,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  border: Border.all(color: _line),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${widget.plot['project'] ?? ''} · Plot ${widget.plot['number'] ?? ''} · ${widget.plot['size'] ?? ''} · ${_money(widget.plot['value'])}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _customerId,
                decoration: const InputDecoration(labelText: 'Select Customer'),
                validator: (value) => value == null ? 'Required' : null,
                items: widget.customers
                    .map(
                      (customer) => DropdownMenuItem(
                        value: '${customer['id']}',
                        child: Text(
                          '${customer['code'] ?? customer['id']} · ${customer['name'] ?? ''}',
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _customerId = value),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: 330,
                    child: TextFormField(
                      controller: _bookingAmount,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Booking Amount',
                      ),
                      validator: _positive,
                    ),
                  ),
                  SizedBox(
                    width: 330,
                    child: TextFormField(
                      controller: _paidAmount,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Amount Paid',
                      ),
                      validator: _positive,
                    ),
                  ),
                  SizedBox(
                    width: 330,
                    child: DropdownButtonFormField<String>(
                      initialValue: _paymentPlan,
                      decoration: const InputDecoration(
                        labelText: 'Payment Option',
                      ),
                      items: widget.paymentOptions
                          .map(
                            (option) => DropdownMenuItem(
                              value: '${option['name']}',
                              child: Text('${option['name'] ?? ''}'),
                            ),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setState(() => _paymentPlan = value),
                    ),
                  ),
                  SizedBox(
                    width: 330,
                    child: DropdownButtonFormField<String>(
                      initialValue: _paymentMode,
                      decoration: const InputDecoration(
                        labelText: 'Payment Mode',
                      ),
                      items: const [
                        DropdownMenuItem(value: 'CASH', child: Text('Cash')),
                        DropdownMenuItem(
                          value: 'BANK TRANSFER',
                          child: Text('Bank Transfer'),
                        ),
                        DropdownMenuItem(
                          value: 'CHEQUE',
                          child: Text('Cheque'),
                        ),
                        DropdownMenuItem(value: 'UPI', child: Text('UPI')),
                      ],
                      onChanged: (value) =>
                          setState(() => _paymentMode = value ?? 'CASH'),
                    ),
                  ),
                  SizedBox(
                    width: 215,
                    child: TextFormField(
                      controller: _installmentCount,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'No. of Instalments',
                      ),
                      validator: _required,
                    ),
                  ),
                  SizedBox(
                    width: 215,
                    child: TextFormField(
                      controller: _installmentAmount,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Instalment Amount',
                      ),
                      validator: _positive,
                    ),
                  ),
                  SizedBox(
                    width: 215,
                    child: TextFormField(
                      controller: _bookingDate,
                      decoration: const InputDecoration(
                        labelText: 'Booking Date',
                      ),
                      validator: _required,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton.icon(
        onPressed: _submit,
        icon: const Icon(Icons.check_circle_outline_rounded),
        label: const Text('Confirm Booking'),
      ),
    ],
  );
}

enum AgentPortalSection { dues, business, commissions, fundRequests, rewards }

class AgentPortalDetailPage extends StatefulWidget {
  const AgentPortalDetailPage({
    super.key,
    required this.api,
    required this.section,
  });
  final ApiClient api;
  final AgentPortalSection section;

  @override
  State<AgentPortalDetailPage> createState() => _AgentPortalDetailPageState();
}

class _AgentPortalDetailPageState extends State<AgentPortalDetailPage> {
  static const _pageSize = 25;
  int _page = 1;
  bool _team = false;
  late Future<Map<String, dynamic>> _request = _loadPortal();

  Future<Map<String, dynamic>> _loadPortal({
    bool forceRefresh = false,
  }) => widget.api.get(
    'agent/portal?section=$_key&page=$_page&limit=$_pageSize&scope=${_team ? 'team' : 'self'}',
    forceRefresh: forceRefresh,
  );

  void _reload({int page = 1, bool forceRefresh = false}) {
    setState(() {
      _page = page;
      _request = _loadPortal(forceRefresh: forceRefresh);
    });
  }

  bool get _hasScopeToggle => const {
    AgentPortalSection.dues,
    AgentPortalSection.business,
    AgentPortalSection.commissions,
  }.contains(widget.section);

  String get _title => switch (widget.section) {
    AgentPortalSection.dues => 'Due Instalments',
    AgentPortalSection.business => 'Business Details',
    AgentPortalSection.commissions => 'Commission View',
    AgentPortalSection.fundRequests => 'Fund Request Details',
    AgentPortalSection.rewards => 'Circular Reward',
  };

  String get _key => switch (widget.section) {
    AgentPortalSection.dues => 'dueInstalments',
    AgentPortalSection.business => 'business',
    AgentPortalSection.commissions => 'commissions',
    AgentPortalSection.fundRequests => 'withdrawals',
    AgentPortalSection.rewards => 'rewards',
  };

  List<(String, String, bool)> get _columns => switch (widget.section) {
    AgentPortalSection.dues => [
      ('commencementDate', 'DATE OF COMMENCEMENT', false),
      ('customerCode', 'CO-VENTURE CODE', false),
      ('customer', 'CO-VENTURE NAME', false),
      ('totalAmount', 'TOTAL AMOUNT', true),
      ('tillInstallmentAmount', 'TILL INST. AMT.', true),
      ('tillPaidAmount', 'TILL PAID AMT.', true),
      ('dueInstallmentAmount', 'DUE INST. AMT.', true),
      ('lastPaidAt', 'LAST PAID', false),
    ],
    AgentPortalSection.business => [
      ('booking', 'BOOKING', false),
      ('customer', 'CUSTOMER', false),
      ('project', 'PROJECT', false),
      ('plot', 'PLOT', false),
      ('plotValue', 'VALUE', true),
      ('bookedAt', 'DATE', false),
    ],
    AgentPortalSection.commissions => [
      ('transactionNo', 'TRANSACTION', false),
      ('calculatedAt', 'DATE', false),
      ('rank', 'RANK', false),
      ('baseAmount', 'BASE', true),
      ('percentage', 'RATE %', false),
      ('amount', 'NET', true),
    ],
    AgentPortalSection.fundRequests => [
      ('id', 'REQUEST', false),
      ('requestDate', 'DATE', false),
      ('requestedAmount', 'REQUESTED', true),
      ('approvedAmount', 'APPROVED', true),
      ('requestMode', 'MODE', false),
      ('status', 'STATUS', false),
    ],
    AgentPortalSection.rewards => [
      ('level', 'LEVEL', false),
      ('rank', 'RANK', false),
      ('threshold', 'TARGET', true),
      ('reward', 'REWARD', false),
      ('allowedPercentage', 'ALLOWED %', false),
    ],
  };

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
    future: _request,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const _PortalLoading();
      }
      if (snapshot.hasError) {
        return _PortalError(
          error: snapshot.error,
          retry: () => _reload(page: _page, forceRefresh: true),
        );
      }
      final portal = _data(snapshot.data);
      final profile = Map<String, dynamic>.from(
        portal['profile'] as Map? ?? const {},
      );
      final allRows = (portal[_key] as List? ?? const [])
          .whereType<Map>()
          .map(Map<String, dynamic>.from)
          .toList();
      final agentId = '${profile['id'] ?? ''}';
      final rows = !_hasScopeToggle || _team
          ? allRows
          : allRows
                .where((row) => '${row['agentId'] ?? ''}' == agentId)
                .toList();
      final pagination = Map<String, dynamic>.from(
        portal['pagination'] as Map? ?? const {},
      );
      final currentPage =
          int.tryParse('${pagination['page'] ?? _page}') ?? _page;
      final pages = int.tryParse('${pagination['pages'] ?? 1}') ?? 1;
      final total =
          int.tryParse('${pagination['total'] ?? rows.length}') ?? rows.length;
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          _LegacyPageHeader(title: _title, section: 'Associate Details'),
          Card(
            margin: EdgeInsets.zero,
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(2),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_hasScopeToggle) ...[
                    RadioGroup<bool>(
                      groupValue: _team,
                      onChanged: (value) {
                        _team = value!;
                        _reload();
                      },
                      child: const Row(
                        children: [
                          Radio<bool>(
                            value: false,
                            activeColor: Color(0xFF007BFF),
                          ),
                          Text('Self'),
                          SizedBox(width: 18),
                          Radio<bool>(
                            value: true,
                            activeColor: Color(0xFF007BFF),
                          ),
                          Text('Team'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (rows.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 36),
                      child: Center(child: Text('No records found.')),
                    )
                  else
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(
                          const Color(0xFF212529),
                        ),
                        headingTextStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                        dataTextStyle: const TextStyle(
                          color: Color(0xFF343A40),
                          fontSize: 13,
                        ),
                        border: TableBorder.all(color: const Color(0xFFDEE2E6)),
                        columns: [
                          const DataColumn(label: Text('#')),
                          for (final column in _columns)
                            DataColumn(label: Text(column.$2)),
                        ],
                        rows: [
                          for (var index = 0; index < rows.length; index++)
                            DataRow(
                              cells: [
                                DataCell(
                                  Text(
                                    '${((currentPage - 1) * _pageSize) + index + 1}',
                                  ),
                                ),
                                for (final column in _columns)
                                  DataCell(
                                    Text(
                                      column.$3
                                          ? _money(rows[index][column.$1])
                                          : column.$1.toLowerCase().contains(
                                                  'date',
                                                ) ||
                                                column.$1.endsWith('At')
                                          ? _date(rows[index][column.$1])
                                          : '${rows[index][column.$1] ?? '—'}',
                                    ),
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  if (pages > 1) ...[
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Text(
                          '$total records · Page $currentPage of $pages',
                          style: const TextStyle(color: Color(0xFF6C757D)),
                        ),
                        const Spacer(),
                        IconButton.outlined(
                          onPressed: currentPage > 1
                              ? () => _reload(page: currentPage - 1)
                              : null,
                          icon: const Icon(Icons.chevron_left_rounded),
                        ),
                        const SizedBox(width: 8),
                        IconButton.outlined(
                          onPressed: currentPage < pages
                              ? () => _reload(page: currentPage + 1)
                              : null,
                          icon: const Icon(Icons.chevron_right_rounded),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      );
    },
  );
}

enum AgentProfileView { profile, bank, idCard }

class AgentProfilePage extends StatefulWidget {
  const AgentProfilePage({super.key, required this.api, required this.view});
  final ApiClient api;
  final AgentProfileView view;

  @override
  State<AgentProfilePage> createState() => _AgentProfilePageState();
}

class _AgentProfilePageState extends State<AgentProfilePage> {
  late Future<Map<String, dynamic>> _request = widget.api.get(
    'agent/portal?view=profile',
  );

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
    future: _request,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const _PortalLoading();
      }
      if (snapshot.hasError) {
        return _PortalError(
          error: snapshot.error,
          retry: () => setState(
            () => _request = widget.api.get(
              'agent/portal?view=profile',
              forceRefresh: true,
            ),
          ),
        );
      }
      final portal = _data(snapshot.data);
      final profile = Map<String, dynamic>.from(
        portal['profile'] as Map? ?? const {},
      );
      final summary = Map<String, dynamic>.from(
        portal['summary'] as Map? ?? const {},
      );
      if (widget.view == AgentProfileView.idCard) {
        return _idCard(profile, summary);
      }
      final bank = widget.view == AgentProfileView.bank;
      final fields = bank
          ? [
              ('Bank Name', profile['bankName']),
              ('Branch', profile['bankBranch']),
              ('Account No.', profile['bankAccount']),
              ('IFSC Code', profile['ifsc']),
              ('PAN No.', profile['pan']),
            ]
          : [
              ('Agent ID', profile['code'] ?? profile['id']),
              ('Agent Name', profile['name']),
              ('Rank', profile['rank']),
              ('Sponsor', profile['sponsor']),
              ('Join Date', _date(profile['joinedAt'])),
              ('Mobile 1', profile['phone']),
              ('Mobile 2', profile['alternatePhone']),
              ('Email', profile['email']),
              ('Address', profile['address']),
              ('City', profile['city']),
              ('State', profile['state']),
              ('Pincode', profile['pinCode']),
              ('PAN No.', profile['pan']),
              ('Aadhaar No.', profile['aadhar']),
              ('Nominee', profile['nomineeName']),
            ];
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          _LegacyPageHeader(
            title: bank ? 'Bank Details' : 'View Profile',
            section: 'Associate Details',
          ),
          Card(
            margin: EdgeInsets.zero,
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(2),
            ),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  for (final field in fields)
                    SizedBox(
                      width: 300,
                      child: _ProfileField(
                        label: field.$1,
                        value: '${field.$2 ?? '—'}',
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );

  Widget _idCard(Map<String, dynamic> profile, Map<String, dynamic> summary) =>
      ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          const _LegacyPageHeader(
            title: 'Print Id Card',
            section: 'Associate Details',
          ),
          Center(
            child: Container(
              width: 430,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_navy, Color(0xFF193455)],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 24,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    'SHREE SHANKHNAD',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 21,
                    ),
                  ),
                  const Text(
                    'REAL ESTATE · AGENT IDENTITY',
                    style: TextStyle(
                      color: _gold,
                      fontSize: 11,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const CircleAvatar(
                    radius: 44,
                    backgroundColor: _gold,
                    child: Icon(Icons.person_rounded, size: 50, color: _navy),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '${profile['name'] ?? 'Agent'}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${summary['rank'] ?? 'Agent'}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const Divider(height: 32, color: Colors.white24),
                  _IdRow(
                    label: 'AGENT ID',
                    value: '${summary['code'] ?? profile['id'] ?? '—'}',
                  ),
                  _IdRow(label: 'JOIN DATE', value: _date(summary['joinedAt'])),
                  _IdRow(label: 'MOBILE', value: '${profile['phone'] ?? '—'}'),
                ],
              ),
            ),
          ),
        ],
      );
}

enum AgentRequestType { walletTransfer, mobileUpdate }

class AgentRequestPage extends StatefulWidget {
  const AgentRequestPage({super.key, required this.api, required this.type});
  final ApiClient api;
  final AgentRequestType type;

  @override
  State<AgentRequestPage> createState() => _AgentRequestPageState();
}

class _AgentRequestPageState extends State<AgentRequestPage> {
  final _value = TextEditingController();
  String? _targetId;
  bool _saving = false;
  late Future<Map<String, dynamic>> _request = widget.api.get(
    'agent/portal?view=request',
  );

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    try {
      await widget.api.create(
        'agent/requests',
        widget.type == AgentRequestType.mobileUpdate
            ? {'type': 'mobileUpdate', 'mobile': _value.text}
            : {
                'type': 'walletTransfer',
                'targetId': _targetId,
                'amount': num.tryParse(_value.text),
              },
      );
      if (!mounted) return;
      _value.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request submitted successfully.')),
      );
      setState(
        () => _request = widget.api.get(
          'agent/portal?view=request',
          forceRefresh: true,
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString()),
            backgroundColor: const Color(0xFFB42318),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
    future: _request,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const _PortalLoading();
      }
      if (snapshot.hasError) {
        return _PortalError(
          error: snapshot.error,
          retry: () => setState(
            () => _request = widget.api.get(
              'agent/portal?view=request',
              forceRefresh: true,
            ),
          ),
        );
      }
      final portal = _data(snapshot.data);
      final summary = Map<String, dynamic>.from(
        portal['summary'] as Map? ?? const {},
      );
      final agents = (portal['directAgents'] as List? ?? const [])
          .whereType<Map>()
          .map(Map<String, dynamic>.from)
          .toList();
      final mobile = widget.type == AgentRequestType.mobileUpdate;
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          _LegacyPageHeader(
            title: mobile ? 'Update Mobile No.' : 'Wallet Fund Transfer',
            section: 'Associate Details',
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Card(
              margin: EdgeInsets.zero,
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(2),
              ),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!mobile) ...[
                      Text(
                        'Available balance: ${_money(summary['balance'])}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 18),
                      DropdownButtonFormField<String>(
                        initialValue: _targetId,
                        decoration: const InputDecoration(
                          labelText: 'Transfer to direct agent',
                        ),
                        items: agents
                            .map(
                              (agent) => DropdownMenuItem(
                                value: '${agent['id']}',
                                child: Text(
                                  '${agent['code'] ?? agent['id']} · ${agent['name'] ?? ''}',
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: widget.api.readOnly
                            ? null
                            : (value) => setState(() => _targetId = value),
                      ),
                      const SizedBox(height: 14),
                    ],
                    TextField(
                      controller: _value,
                      enabled: !widget.api.readOnly,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: mobile
                            ? 'New mobile number'
                            : 'Transfer amount',
                        prefixIcon: Icon(
                          mobile
                              ? Icons.phone_android_rounded
                              : Icons.currency_rupee_rounded,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: widget.api.readOnly || _saving
                          ? null
                          : _submit,
                      icon: _saving
                          ? const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send_rounded),
                      label: Text(
                        widget.api.readOnly
                            ? 'Live database is read only'
                            : 'Submit request',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: _line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: _muted,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value.isEmpty ? '—' : value,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class _IdRow extends StatelessWidget {
  const _IdRow({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(
              color: _gold,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

class _PortalLoading extends StatelessWidget {
  const _PortalLoading();
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      Container(
        width: 260,
        height: 28,
        decoration: BoxDecoration(
          color: const Color(0xFFE8ECF2),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      const SizedBox(height: 22),
      for (var row = 0; row < 3; row++) ...[
        Row(
          children: [
            for (var index = 0; index < 3; index++)
              Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: index == 2 ? 0 : 12),
                  height: 112,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F2F5),
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    ],
  );
}

class _PortalError extends StatelessWidget {
  const _PortalError({required this.error, required this.retry});
  final Object? error;
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 46,
            color: Color(0xFFB42318),
          ),
          const SizedBox(height: 12),
          Text('$error', textAlign: TextAlign.center),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: retry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
          ),
        ],
      ),
    ),
  );
}
