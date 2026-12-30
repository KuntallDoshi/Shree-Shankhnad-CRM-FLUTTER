import 'package:flutter/material.dart';

import '../api_client.dart';
import '../widgets/crm_lookup_field.dart';
import '../widgets/crm_scrollable_table.dart';
import '../widgets/crm_shimmer.dart';
import '../widgets/crm_web_print.dart';

const _navy = Color(0xFF10223D);
const _gold = Color(0xFFD9A441);
const _ink = Color(0xFF101828);
const _muted = Color(0xFF475467);
const _line = Color(0xFFE4E7EC);

class ReportScreenSpec {
  const ReportScreenSpec({
    required this.keyName,
    required this.title,
    required this.description,
    required this.icon,
    required this.columns,
    this.aliases = const [],
    this.dateFilter = false,
    this.projectFilter = false,
    this.agentFilter = false,
    this.customerFilter = false,
    this.statusFilter = false,
  });

  final String keyName;
  final String title;
  final String description;
  final IconData icon;
  final Map<String, String> columns;
  final List<String> aliases;
  final bool dateFilter;
  final bool projectFilter;
  final bool agentFilter;
  final bool customerFilter;
  final bool statusFilter;
}

const reportScreenSpecs = <ReportScreenSpec>[
  ReportScreenSpec(
    keyName: 'agents',
    title: 'Agent List',
    description: 'Agent ID, contact, rank, sponsor and current balance.',
    icon: Icons.groups_rounded,
    statusFilter: true,
    columns: {
      'id': 'ID',
      'name': 'Agent Name',
      'phone': 'Mobile',
      'rank': 'Rank',
      'sponsor': 'Sponsor',
      'balance': 'Balance',
      'status': 'Status',
    },
  ),
  ReportScreenSpec(
    keyName: 'receipts',
    title: 'Print Receipt',
    description: 'Search and export customer payment receipts.',
    icon: Icons.receipt_long_rounded,
    dateFilter: true,
    projectFilter: true,
    agentFilter: true,
    customerFilter: true,
    statusFilter: true,
    columns: {
      'receiptNo': 'Receipt',
      'date': 'Date',
      'project': 'Project',
      'booking': 'Account ID',
      'customer': 'Customer',
      'agentId': 'Agent',
      'amount': 'Amount',
      'mode': 'Pay Via',
      'status': 'Status',
    },
  ),
  ReportScreenSpec(
    keyName: 'allotments',
    title: 'Print Allotment',
    aliases: ['Print Allotment Letter'],
    description: 'Allotted plots, customer, agent, value and paid position.',
    icon: Icons.description_rounded,
    dateFilter: true,
    projectFilter: true,
    agentFilter: true,
    customerFilter: true,
    statusFilter: true,
    columns: {
      'bookingNo': 'Account ID',
      'bookedAt': 'Booking Date',
      'project': 'Project',
      'plot': 'Plot',
      'customer': 'Customer',
      'agent': 'Agent',
      'plotValue': 'Plot Value',
      'paidAmount': 'Paid',
      'balance': 'Balance',
      'status': 'Status',
    },
  ),
  ReportScreenSpec(
    keyName: 'balance-transactions',
    title: 'Balance Transactions',
    description: 'Agent balance corrections and adjustment history.',
    icon: Icons.account_balance_wallet_rounded,
    agentFilter: true,
    statusFilter: true,
    columns: {
      'agentId': 'Agent ID',
      'agent': 'Agent',
      'correction': 'Correction',
      'amount': 'Amount',
      'status': 'Status',
    },
  ),
  ReportScreenSpec(
    keyName: 'daily',
    title: 'Daily Report',
    description: 'Date-wise collections, expenses and office cash activity.',
    icon: Icons.today_rounded,
    dateFilter: true,
    statusFilter: true,
    columns: {
      'date': 'Date',
      'type': 'Transaction',
      'reference': 'Reference',
      'party': 'Party / Particulars',
      'user': 'User',
      'amount': 'Amount',
      'mode': 'Mode',
      'status': 'Status',
    },
  ),
  ReportScreenSpec(
    keyName: 'fund-requests',
    title: 'Fund Requests',
    description: 'Requested and approved user fund transfers.',
    icon: Icons.send_rounded,
    dateFilter: true,
    statusFilter: true,
    columns: {
      'id': 'ID',
      'date': 'Date',
      'from': 'Requested By',
      'amount': 'Requested',
      'approvedAmount': 'Approved',
      'approvedAt': 'Approved On',
      'transactionNo': 'Transaction No.',
      'approver': 'Approver',
      'status': 'Status',
    },
  ),
  ReportScreenSpec(
    keyName: 'collections',
    title: 'Collection Report',
    description: 'Date-wise collection report matching the legacy CRM.',
    icon: Icons.analytics_rounded,
    dateFilter: true,
    projectFilter: true,
    agentFilter: true,
    customerFilter: true,
    statusFilter: true,
    columns: {
      'date': 'Date',
      'agentId': 'Agent',
      'project': 'Project',
      'booking': 'Account ID',
      'customer': 'Customer',
      'amount': 'Amount',
      'mode': 'Pay Via',
      'paidOn': 'Paid On',
      'status': 'Status',
    },
  ),
  ReportScreenSpec(
    keyName: 'plot-business',
    title: 'Plot Business',
    description: 'Project and agent-wise plot booking business.',
    icon: Icons.query_stats_rounded,
    dateFilter: true,
    projectFilter: true,
    agentFilter: true,
    statusFilter: true,
    columns: {
      'bookedAt': 'Date',
      'agentId': 'Agent ID',
      'agent': 'Agent',
      'project': 'Project',
      'bookingNo': 'Account ID',
      'customer': 'Customer',
      'plot': 'Plot',
      'plotValue': 'Value',
      'paidAmount': 'Paid',
      'balance': 'Balance',
    },
  ),
  ReportScreenSpec(
    keyName: 'development-receipts',
    title: 'Print Dev. Receipts',
    aliases: ['Development Receipt Report', 'Development Charge Report'],
    description: 'Development receipts with period and payment reference.',
    icon: Icons.construction_rounded,
    dateFilter: true,
    projectFilter: true,
    agentFilter: true,
    customerFilter: true,
    columns: {
      'receiptNo': 'Receipt',
      'date': 'Date',
      'project': 'Project',
      'booking': 'Account ID',
      'customer': 'Customer',
      'agent': 'Agent',
      'periodFrom': 'Period From',
      'periodTo': 'Period To',
      'amount': 'Amount',
      'mode': 'Mode',
      'transactionNo': 'Transaction No.',
      'status': 'Status',
    },
  ),
  ReportScreenSpec(
    keyName: 'pending-balances',
    title: 'Pending Balances',
    description: 'Agents with non-zero current wallet balances.',
    icon: Icons.pending_actions_rounded,
    agentFilter: true,
    statusFilter: true,
    columns: {
      'id': 'Agent ID',
      'name': 'Agent Name',
      'phone': 'Mobile',
      'rank': 'Rank',
      'balance': 'Balance',
      'status': 'Status',
    },
  ),
  ReportScreenSpec(
    keyName: 'kyc',
    title: 'KYC List',
    description: 'Agent PAN, Aadhaar and bank KYC status.',
    icon: Icons.fact_check_rounded,
    agentFilter: true,
    statusFilter: true,
    columns: {
      'id': 'Agent ID',
      'name': 'Agent Name',
      'phone': 'Mobile',
      'pan': 'PAN',
      'aadhar': 'Aadhaar',
      'bankAccount': 'Bank Account',
      'ifsc': 'IFSC',
      'kyc': 'KYC',
    },
  ),
  ReportScreenSpec(
    keyName: 'cash-submitted',
    title: 'Cash Submitted',
    description: 'Office cash submissions by staff and agents.',
    icon: Icons.business_center_rounded,
    dateFilter: true,
    statusFilter: true,
    columns: {
      'id': 'ID',
      'date': 'Date',
      'user': 'Submitted By',
      'particulars': 'Particulars',
      'amount': 'Amount',
      'status': 'Status',
    },
  ),
  ReportScreenSpec(
    keyName: 'file-charges',
    title: 'File Charges Report',
    description: 'Agent registration and kit charges.',
    icon: Icons.folder_copy_rounded,
    dateFilter: true,
    agentFilter: true,
    statusFilter: true,
    columns: {
      'id': 'Agent ID',
      'name': 'Agent Name',
      'joinedAt': 'Date',
      'registrationFees': 'Registration',
      'kitAmount': 'Kit Amount',
      'total': 'Total',
      'status': 'Status',
    },
  ),
  ReportScreenSpec(
    keyName: 'commissions',
    title: 'Commission Statement',
    description: 'Agent commission, TDS and net payable statement.',
    icon: Icons.workspace_premium_rounded,
    dateFilter: true,
    agentFilter: true,
    statusFilter: true,
    columns: {
      'calculatedAt': 'Date',
      'agentId': 'Agent ID',
      'agent': 'Agent',
      'bookingId': 'Booking',
      'rank': 'Rank',
      'baseAmount': 'Base',
      'percentage': 'Rate %',
      'commission': 'Commission',
      'tdsAmount': 'TDS',
      'netAmount': 'Net',
    },
  ),
  ReportScreenSpec(
    keyName: 'cash-received',
    title: 'Cash Received Report',
    description: 'Office cash received entries and staff references.',
    icon: Icons.price_check_rounded,
    dateFilter: true,
    statusFilter: true,
    columns: {
      'id': 'ID',
      'date': 'Date',
      'user': 'Received By',
      'particulars': 'Particulars',
      'amount': 'Amount',
      'status': 'Status',
    },
  ),
  ReportScreenSpec(
    keyName: 'income-entries',
    title: 'Income Entry Report',
    aliases: ['Income Report', 'Income Entry and Report'],
    description: 'Office income entries with date filters and export.',
    icon: Icons.savings_rounded,
    dateFilter: true,
    statusFilter: true,
    columns: {
      'receiptNo': 'Receipt',
      'date': 'Date',
      'particulars': 'Particulars',
      'receivedFrom': 'Received From',
      'user': 'Received By',
      'amount': 'Amount',
      'mode': 'Mode',
      'transactionNo': 'Transaction No.',
      'status': 'Status',
    },
  ),
  ReportScreenSpec(
    keyName: 'customers',
    title: 'Customer Report',
    aliases: ['Customer List'],
    description: 'Customer contact, assignment, project and KYC information.',
    icon: Icons.people_alt_rounded,
    projectFilter: true,
    agentFilter: true,
    customerFilter: true,
    statusFilter: true,
    columns: {
      'id': 'Customer ID',
      'name': 'Customer Name',
      'phone': 'Mobile 1',
      'alternatePhone': 'Mobile 2',
      'email': 'Email',
      'agent': 'Agent',
      'project': 'Project',
      'city': 'City',
      'state': 'State',
      'kyc': 'KYC',
    },
  ),
  ReportScreenSpec(
    keyName: 'rewards',
    title: 'Check Rewards',
    description: 'Rank and level reward targets.',
    icon: Icons.emoji_events_rounded,
    statusFilter: true,
    columns: {
      'rank': 'Rank',
      'level': 'Level',
      'metric': 'Metric',
      'threshold': 'Target',
      'reward': 'Reward',
      'allowedPercentage': 'Allowed %',
      'status': 'Status',
    },
  ),
  ReportScreenSpec(
    keyName: 'dues-customers',
    title: 'Customer Due Report',
    aliases: ['Dues Customer List'],
    description: 'Customers with outstanding plot instalments.',
    icon: Icons.warning_amber_rounded,
    dateFilter: true,
    projectFilter: true,
    agentFilter: true,
    customerFilter: true,
    statusFilter: true,
    columns: {
      'bookingNo': 'Account ID',
      'nextInstallmentDate': 'Due Date',
      'customer': 'Customer',
      'customerPhone': 'Mobile',
      'agent': 'Agent',
      'project': 'Project',
      'plot': 'Plot',
      'plotValue': 'Value',
      'paidAmount': 'Paid',
      'balance': 'Due',
    },
  ),
  ReportScreenSpec(
    keyName: 'maintenance-receipts',
    title: 'Print Maint. Receipt',
    aliases: ['Maintenance Receipt Report', 'Maintenance Receipt'],
    description: 'Maintenance receipts with coverage period.',
    icon: Icons.home_repair_service_rounded,
    dateFilter: true,
    projectFilter: true,
    agentFilter: true,
    customerFilter: true,
    columns: {
      'receiptNo': 'Receipt',
      'date': 'Date',
      'project': 'Project',
      'booking': 'Account ID',
      'customer': 'Customer',
      'agent': 'Agent',
      'periodFrom': 'Period From',
      'periodTo': 'Period To',
      'amount': 'Amount',
      'mode': 'Mode',
      'transactionNo': 'Transaction No.',
      'status': 'Status',
    },
  ),
  ReportScreenSpec(
    keyName: 'balance-used',
    title: 'Balance Use Report',
    description: 'Transferred and approved balance usage.',
    icon: Icons.account_balance_rounded,
    dateFilter: true,
    statusFilter: true,
    columns: {
      'id': 'ID',
      'date': 'Date',
      'from': 'User',
      'amount': 'Requested',
      'approvedAmount': 'Approved',
      'balanceUsed': 'Used',
      'transactionNo': 'Transaction No.',
      'status': 'Status',
    },
  ),
  ReportScreenSpec(
    keyName: 'pending-amounts',
    title: 'Pending Amount Report',
    aliases: ['Pending Amounts'],
    description: 'Booking-level pending and paid amount history.',
    icon: Icons.schedule_rounded,
    dateFilter: true,
    projectFilter: true,
    agentFilter: true,
    customerFilter: true,
    statusFilter: true,
    columns: {
      'date': 'Date',
      'booking': 'Account ID',
      'customer': 'Customer',
      'agent': 'Agent',
      'project': 'Project',
      'actualAmount': 'Actual Amount',
      'paidAmount': 'Paid',
      'balance': 'Pending',
      'status': 'Status',
    },
  ),
  ReportScreenSpec(
    keyName: 'withdrawals',
    title: 'Withdrawals',
    description: 'Agent withdrawal request and settlement report.',
    icon: Icons.currency_rupee_rounded,
    dateFilter: true,
    agentFilter: true,
    statusFilter: true,
    columns: {
      'id': 'ID',
      'requestDate': 'Request Date',
      'agentId': 'Agent ID',
      'agent': 'Agent',
      'requestedAmount': 'Requested',
      'requestMode': 'Mode',
      'approvedAmount': 'Approved',
      'approvedAt': 'Paid On',
      'transactionNo': 'Transaction No.',
      'status': 'Status',
    },
  ),
  ReportScreenSpec(
    keyName: 'project-dues',
    title: 'Project wise Dues',
    description: 'Outstanding customer balances grouped by project.',
    icon: Icons.domain_rounded,
    dateFilter: true,
    projectFilter: true,
    agentFilter: true,
    customerFilter: true,
    statusFilter: true,
    columns: {
      'project': 'Project',
      'bookingNo': 'Account ID',
      'customer': 'Customer',
      'agent': 'Agent',
      'plot': 'Plot',
      'plotValue': 'Value',
      'paidAmount': 'Paid',
      'balance': 'Due',
      'nextInstallmentDate': 'Next Due',
    },
  ),
  ReportScreenSpec(
    keyName: 'tds-payments',
    title: 'TDS Payment Report',
    description: 'Paid TDS amount, mode, date and staff reference.',
    icon: Icons.summarize_rounded,
    dateFilter: true,
    agentFilter: true,
    statusFilter: true,
    columns: {
      'id': 'Sr #',
      'agentId': 'Code',
      'agent': 'Name',
      'amount': 'Amount',
      'mode': 'Mode',
      'paymentDate': 'Date',
      'staff': 'Staff',
      'status': 'Status',
    },
  ),
];

ReportScreenSpec reportSpecFor(String label) {
  final normalized = label.trim().toLowerCase();
  return reportScreenSpecs.firstWhere(
    (spec) =>
        spec.title.toLowerCase() == normalized ||
        spec.keyName.toLowerCase() == normalized ||
        spec.aliases.any((alias) => alias.toLowerCase() == normalized),
    orElse: () => reportScreenSpecs.first,
  );
}

class ReportsCatalogPage extends StatelessWidget {
  const ReportsCatalogPage({super.key, required this.api});

  final ApiClient api;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      const Text(
        'Reports & exports',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: _ink,
        ),
      ),
      const SizedBox(height: 6),
      const Text(
        'All legacy reports with live filters, pagination, PDF and Excel export.',
        style: TextStyle(color: _muted),
      ),
      const SizedBox(height: 20),
      LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 1200
              ? 3
              : constraints.maxWidth >= 720
              ? 2
              : 1;
          final width = (constraints.maxWidth - ((columns - 1) * 14)) / columns;
          return Wrap(
            spacing: 14,
            runSpacing: 14,
            children: reportScreenSpecs
                .map(
                  (spec) => SizedBox(
                    width: width,
                    child: _ReportCatalogCard(
                      spec: spec,
                      onOpen: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) => Scaffold(
                            appBar: AppBar(title: Text(spec.title)),
                            body: ReportWorkspacePage(
                              api: api,
                              initialReport: spec.title,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          );
        },
      ),
    ],
  );
}

class _ReportCatalogCard extends StatelessWidget {
  const _ReportCatalogCard({required this.spec, required this.onOpen});

  final ReportScreenSpec spec;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: _line),
    ),
    child: InkWell(
      onTap: onOpen,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _navy.withValues(alpha: .07),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(spec.icon, color: _navy),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    spec.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    spec.description,
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: _muted),
          ],
        ),
      ),
    ),
  );
}

class ReportWorkspacePage extends StatefulWidget {
  const ReportWorkspacePage({
    super.key,
    required this.api,
    required this.initialReport,
  });

  final ApiClient api;
  final String initialReport;

  @override
  State<ReportWorkspacePage> createState() => _ReportWorkspacePageState();
}

class _ReportWorkspacePageState extends State<ReportWorkspacePage> {
  int _pageSize = 20;
  final _search = TextEditingController();
  final _fromDate = TextEditingController();
  final _toDate = TextEditingController();
  final _projectId = TextEditingController();
  final _agentId = TextEditingController();
  final _customerId = TextEditingController();
  late ReportScreenSpec _spec;
  ApiPage? _result;
  String? _status;
  String? _error;
  bool _loading = true;
  bool _exporting = false;
  String? _activeDocAction;

  static const _printableReportKeys = {
    'receipts',
    'development-receipts',
    'maintenance-receipts',
    'allotments',
  };

  bool get _hasReceiptPrint => _printableReportKeys.contains(_spec.keyName);

  String _recordRefForRow(Map<String, dynamic> row) =>
      '${row['receiptNo'] ?? row['bookingNo'] ?? row['booking'] ?? row['id'] ?? ''}'
          .trim();

  Future<void> _handleReceiptPdf(
    Map<String, dynamic> row, {
    required bool printView,
  }) async {
    final recordId = _recordRefForRow(row);
    if (recordId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No receipt or booking reference found for this row.'),
          backgroundColor: Color(0xFFB42318),
        ),
      );
      return;
    }
    final actionKey = '${printView ? 'print' : 'pdf'}:$recordId';
    if (_activeDocAction != null) return;
    setState(() => _activeDocAction = actionKey);
    try {
      if (printView) {
        final bytes = await widget.api.fetchReceiptPdf(
          _spec.keyName,
          recordId,
          inline: true,
        );
        final opened = openPdfBytesForPrint(bytes);
        if (!opened) {
          await widget.api.downloadReceiptPdf(_spec.keyName, recordId);
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                opened
                    ? 'Receipt opened in a new tab — use Print (Ctrl/Cmd + P).'
                    : 'Receipt PDF downloaded.',
              ),
            ),
          );
        }
      } else {
        await widget.api.downloadReceiptPdf(_spec.keyName, recordId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Receipt PDF downloaded ($recordId).')),
          );
        }
      }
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
      if (mounted) setState(() => _activeDocAction = null);
    }
  }

  @override
  void initState() {
    super.initState();
    _spec = reportSpecFor(widget.initialReport);
    _load();
  }

  @override
  void didUpdateWidget(covariant ReportWorkspacePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialReport != widget.initialReport) {
      _spec = reportSpecFor(widget.initialReport);
      _clearFilters(load: false);
      _result = null;
      _load();
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _search,
      _fromDate,
      _toDate,
      _projectId,
      _agentId,
      _customerId,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Map<String, String> get _filters => {
    if (_spec.dateFilter) 'fromDate': _fromDate.text,
    if (_spec.dateFilter) 'toDate': _toDate.text,
    if (_spec.projectFilter) 'projectId': _projectId.text,
    if (_spec.agentFilter) 'agentId': _agentId.text,
    if (_spec.customerFilter) 'customerId': _customerId.text,
    if (_spec.statusFilter && _status != null) 'status': _status!,
  };

  Future<void> _load({int page = 1, bool forceRefresh = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await widget.api.reportPage(
        _spec.keyName,
        query: _search.text,
        page: page,
        limit: _pageSize,
        filters: _filters,
        forceRefresh: forceRefresh,
      );
      if (mounted) setState(() => _result = result);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final current = DateTime.tryParse(controller.text);
    final selected = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime.now(),
      firstDate: DateTime(2014),
      lastDate: DateTime(2100),
    );
    if (selected == null) return;
    controller.text =
        '${selected.year.toString().padLeft(4, '0')}-'
        '${selected.month.toString().padLeft(2, '0')}-'
        '${selected.day.toString().padLeft(2, '0')}';
  }

  void _clearFilters({bool load = true}) {
    _search.clear();
    _fromDate.clear();
    _toDate.clear();
    _projectId.clear();
    _agentId.clear();
    _customerId.clear();
    _status = null;
    if (load) _load(page: 1);
  }

  Future<void> _export(String format) async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      await widget.api.downloadReport(
        _spec.keyName,
        format,
        query: _search.text,
        filters: _filters,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${format == 'xlsx' ? 'Excel' : 'PDF'} report downloaded with the current filters.',
            ),
          ),
        );
      }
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
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    final rows = result?.rows ?? const <Map<String, dynamic>>[];
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 560,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _spec.title,
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _spec.description,
                    style: const TextStyle(color: _muted),
                  ),
                ],
              ),
            ),
            OutlinedButton.icon(
              onPressed: _exporting ? null : () => _export('xlsx'),
              icon: const Icon(Icons.table_view_rounded, size: 18),
              label: const Text('Export Excel'),
            ),
            FilledButton.icon(
              onPressed: _exporting ? null : () => _export('pdf'),
              icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
              label: const Text('Export PDF'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: _line),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                _buildFilters(),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        color: Color(0xFFB42318),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                if (_loading)
                  const CrmTableSkeleton(rows: 8)
                else if (rows.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 58),
                    child: Column(
                      children: [
                        Icon(Icons.inbox_outlined, size: 36, color: _muted),
                        SizedBox(height: 10),
                        Text('No records found for the selected filters.'),
                      ],
                    ),
                  )
                else ...[
                  _ReportDataTable(
                    rows: rows,
                    columns: _spec.columns,
                    metadata: result?.metadata ?? const {},
                    showPrintColumn: _hasReceiptPrint,
                    activeDocAction: _activeDocAction,
                    recordRefBuilder: _recordRefForRow,
                    onPrintRow: (row) =>
                        _handleReceiptPdf(row, printView: true),
                    onDownloadPdfRow: (row) =>
                        _handleReceiptPdf(row, printView: false),
                  ),
                  _ReportGrandTotalsCard(
                    columns: _spec.columns,
                    metadata: result?.metadata ?? const {},
                    totalRecords: result?.total ?? rows.length,
                  ),
                ],
                CrmPaginationBar(
                  page: result?.page ?? 1,
                  pages: result?.pages ?? 1,
                  total: result?.total ?? 0,
                  pageSize: _pageSize,
                  visibleCount: rows.length,
                  loading: _loading,
                  onPageChanged: (page) => _load(page: page),
                  onPageSizeChanged: (size) {
                    setState(() => _pageSize = size);
                    _load(page: 1);
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilters() => Column(
    children: [
      Wrap(
        spacing: 10,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 340,
            child: TextField(
              controller: _search,
              onSubmitted: (_) => _load(page: 1),
              decoration: const InputDecoration(
                isDense: true,
                hintText: 'Search report...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          if (_spec.dateFilter) ...[
            _dateField('From date', _fromDate),
            _dateField('To date', _toDate),
          ],
          if (_spec.projectFilter)
            SizedBox(
              width: 220,
              child: CrmLookupField(
                api: widget.api,
                resource: 'projects',
                controller: _projectId,
                label: 'Project',
                hint: 'Name or code...',
                isDense: true,
              ),
            ),
          if (_spec.agentFilter)
            SizedBox(
              width: 230,
              child: CrmLookupField(
                api: widget.api,
                resource: 'agents',
                controller: _agentId,
                label: 'Agent (ID / Name)',
                hint: 'Code, ID or name...',
                isDense: true,
              ),
            ),
          if (_spec.customerFilter)
            SizedBox(
              width: 230,
              child: CrmLookupField(
                api: widget.api,
                resource: 'customers',
                controller: _customerId,
                label: 'Customer (ID / Name)',
                hint: 'Code, ID or name...',
                isDense: true,
              ),
            ),
          if (_spec.statusFilter)
            SizedBox(
              width: 155,
              child: DropdownButtonFormField<String>(
                initialValue: _status,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  isDense: true,
                ),
                items: const [
                  DropdownMenuItem(value: null, child: Text('All statuses')),
                  DropdownMenuItem(value: 'pending', child: Text('Pending')),
                  DropdownMenuItem(value: 'approved', child: Text('Approved')),
                  DropdownMenuItem(value: 'received', child: Text('Received')),
                  DropdownMenuItem(
                    value: 'submitted',
                    child: Text('Submitted'),
                  ),
                  DropdownMenuItem(value: 'paid', child: Text('Paid')),
                  DropdownMenuItem(value: 'active', child: Text('Active')),
                  DropdownMenuItem(value: 'sold', child: Text('Sold')),
                ],
                onChanged: (value) => setState(() => _status = value),
              ),
            ),
          FilledButton.icon(
            onPressed: _loading ? null : () => _load(page: 1),
            icon: const Icon(Icons.filter_alt_rounded, size: 18),
            label: const Text('Apply'),
          ),
          IconButton.filledTonal(
            onPressed: _loading ? null : () => _load(forceRefresh: true),
            tooltip: 'Refresh live data',
            icon: const Icon(Icons.refresh_rounded),
          ),
          TextButton(
            onPressed: _loading ? null : _clearFilters,
            child: const Text('Clear'),
          ),
        ],
      ),
    ],
  );

  Widget _dateField(String label, TextEditingController controller) => SizedBox(
    width: 155,
    child: TextField(
      controller: controller,
      readOnly: true,
      onTap: () => _pickDate(controller),
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        suffixIcon: const Icon(Icons.calendar_today_rounded, size: 17),
      ),
    ),
  );
}

List<String> _extractTotalFields(
  Map<String, String> columns,
  Map<String, dynamic> metadata,
) {
  final raw = metadata['totalFields'];
  if (raw is List) {
    return raw
        .map((e) => '$e')
        .where((key) => columns.containsKey(key))
        .toList();
  }
  return const [];
}

Map<String, num> _extractTotalsMap(
  Map<String, dynamic> metadata,
  String key,
) {
  final raw = metadata[key];
  if (raw is! Map) return const {};
  final result = <String, num>{};
  for (final entry in raw.entries) {
    final parsed = num.tryParse('${entry.value}');
    if (parsed != null) result['${entry.key}'] = parsed;
  }
  return result;
}

String _formatReportAmount(num value) {
  final negative = value < 0;
  final abs = value.abs();
  final fixed = abs.toStringAsFixed(2);
  final parts = fixed.split('.');
  final whole = parts[0];
  final decimals = parts[1];
  String grouped;
  if (whole.length <= 3) {
    grouped = whole;
  } else {
    final lastThree = whole.substring(whole.length - 3);
    final rest = whole.substring(0, whole.length - 3);
    final buffer = StringBuffer();
    for (var i = 0; i < rest.length; i++) {
      buffer.write(rest[i]);
      final remaining = rest.length - 1 - i;
      if (remaining > 0 && remaining % 2 == 0) buffer.write(',');
    }
    grouped = '${buffer.toString()},$lastThree';
  }
  final suffix = decimals == '00' ? '' : '.$decimals';
  return '${negative ? '-' : ''}₹$grouped$suffix';
}

class _ReportDataTable extends StatelessWidget {
  const _ReportDataTable({
    required this.rows,
    required this.columns,
    this.metadata = const {},
    this.showPrintColumn = false,
    this.activeDocAction,
    this.recordRefBuilder,
    this.onPrintRow,
    this.onDownloadPdfRow,
  });

  final List<Map<String, dynamic>> rows;
  final Map<String, String> columns;
  final Map<String, dynamic> metadata;
  final bool showPrintColumn;
  final String? activeDocAction;
  final String Function(Map<String, dynamic> row)? recordRefBuilder;
  final ValueChanged<Map<String, dynamic>>? onPrintRow;
  final ValueChanged<Map<String, dynamic>>? onDownloadPdfRow;

  @override
  Widget build(BuildContext context) {
    final totalFields = _extractTotalFields(columns, metadata);
    final totalFieldSet = totalFields.toSet();
    final apiPageTotals = _extractTotalsMap(metadata, 'pageTotals');
    final pageTotals = <String, num>{
      for (final field in totalFields)
        field:
            apiPageTotals[field] ??
            rows.fold<num>(
              0,
              (sum, row) => sum + (num.tryParse('${row[field]}') ?? 0),
            ),
    };
    final colKeys = columns.keys.toList();
    final firstTotalIndex = colKeys.indexWhere(totalFieldSet.contains);

    return CrmScrollableTable(
      maxHeight: (MediaQuery.sizeOf(context).height - 320).clamp(320.0, 680.0),
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(const Color(0xFFF2F4F7)),
        headingTextStyle: const TextStyle(
          color: _ink,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
        dataTextStyle: const TextStyle(
          color: _ink,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        headingRowHeight: 40,
        dataRowMinHeight: 38,
        dataRowMaxHeight: 50,
        horizontalMargin: 10,
        columnSpacing: 16,
        dividerThickness: .8,
        columns: [
          if (showPrintColumn) const DataColumn(label: Text('PRINT RECEIPT')),
          ...colKeys.map(
            (key) => DataColumn(
              numeric: totalFieldSet.contains(key),
              label: Text((columns[key] ?? key).toUpperCase()),
            ),
          ),
        ],
        rows: [
          ...rows.map((row) {
            final ref = recordRefBuilder?.call(row) ?? '';
            final printing = activeDocAction == 'print:$ref';
            final downloading = activeDocAction == 'pdf:$ref';
            return DataRow(
              cells: [
                if (showPrintColumn)
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton.filledTonal(
                          tooltip: 'Print Receipt',
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          padding: EdgeInsets.zero,
                          onPressed: activeDocAction != null
                              ? null
                              : () => onPrintRow?.call(row),
                          icon: printing
                              ? const CrmInlineShimmer(width: 16, height: 16)
                              : const Icon(
                                  Icons.print_rounded,
                                  size: 17,
                                  color: _navy,
                                ),
                        ),
                        const SizedBox(width: 6),
                        IconButton.filledTonal(
                          tooltip: 'Download PDF',
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          padding: EdgeInsets.zero,
                          onPressed: activeDocAction != null
                              ? null
                              : () => onDownloadPdfRow?.call(row),
                          icon: downloading
                              ? const CrmInlineShimmer(width: 16, height: 16)
                              : const Icon(
                                  Icons.picture_as_pdf_rounded,
                                  size: 17,
                                  color: Color(0xFFB42318),
                                ),
                        ),
                      ],
                    ),
                  ),
                ...colKeys.map((key) {
                  final value = row[key];
                  if (totalFieldSet.contains(key)) {
                    final numericValue = num.tryParse('${value ?? ''}');
                    return DataCell(
                      Text(
                        numericValue == null
                            ? '—'
                            : _formatReportAmount(numericValue),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _ink,
                        ),
                      ),
                    );
                  }
                  final text = value == null || '$value'.isEmpty
                      ? '—'
                      : '$value';
                  if (key == 'status' || key == 'kyc') {
                    return DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _gold.withValues(alpha: .16),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          text,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _ink,
                          ),
                        ),
                      ),
                    );
                  }
                  return DataCell(
                    Text(text, maxLines: 2, overflow: TextOverflow.ellipsis),
                  );
                }),
              ],
            );
          }),
          if (totalFields.isNotEmpty)
            DataRow(
              color: WidgetStateProperty.all(const Color(0xFFEFF6FF)),
              cells: [
                if (showPrintColumn)
                  const DataCell(
                    Text(
                      'PAGE TOTAL',
                      style: TextStyle(
                        color: _navy,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                for (var i = 0; i < colKeys.length; i++)
                  if (!showPrintColumn && i == 0 && firstTotalIndex != 0)
                    const DataCell(
                      Text(
                        'PAGE TOTAL',
                        style: TextStyle(
                          color: _navy,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                      ),
                    )
                  else if (totalFieldSet.contains(colKeys[i]))
                    DataCell(
                      Text(
                        _formatReportAmount(pageTotals[colKeys[i]] ?? 0),
                        style: const TextStyle(
                          color: _navy,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    )
                  else
                    const DataCell(SizedBox.shrink()),
              ],
            ),
        ],
      ),
    );
  }
}

class _ReportGrandTotalsCard extends StatelessWidget {
  const _ReportGrandTotalsCard({
    required this.columns,
    required this.metadata,
    required this.totalRecords,
  });

  final Map<String, String> columns;
  final Map<String, dynamic> metadata;
  final int totalRecords;

  @override
  Widget build(BuildContext context) {
    final totalFields = _extractTotalFields(columns, metadata);
    if (totalFields.isEmpty) return const SizedBox.shrink();
    final totals = _extractTotalsMap(metadata, 'totals');
    if (totals.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF10223D),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Wrap(
        spacing: 24,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'GRAND TOTAL',
                style: TextStyle(
                  color: Color(0xFFD9A441),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
              Text(
                'All $totalRecords filtered records',
                style: const TextStyle(
                  color: Color(0xFFD0D5DD),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          for (final field in totalFields)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  (columns[field] ?? field).toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFFD0D5DD),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatReportAmount(totals[field] ?? 0),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
