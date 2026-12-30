import 'package:flutter/material.dart';

import '../api_client.dart';
import '../widgets/crm_lookup_field.dart';
import '../widgets/crm_scrollable_table.dart';
import '../widgets/crm_shimmer.dart';
import '../forms/form_schema.dart';

const _navy = Color(0xFF10223D);
const _muted = Color(0xFF667085);
const _line = Color(0xFFE4E7EC);

const _agentEditorFields = <EntryField>[
  EntryField(
    'copyCustomerCode',
    'Copy from Customer Data',
    required: false,
    section: 'Agent details',
  ),
  EntryField('sponsorId', 'Sponsor ID', section: 'Sponsor & rank'),
  EntryField('rank', 'Rank', section: 'Sponsor & rank'),
  EntryField('name', 'Agent Name', section: 'Agent details'),
  EntryField(
    'address',
    'Address',
    required: false,
    section: 'Address',
    type: EntryFieldType.multiline,
  ),
  EntryField('city', 'City', section: 'Address'),
  EntryField(
    'state',
    'State',
    required: false,
    section: 'Address',
    options: [
      'Andaman and Nicobar Islands',
      'Andhra Pradesh',
      'Arunachal Pradesh',
      'Assam',
      'Bihar',
      'Chandigarh',
      'Chhattisgarh',
      'Dadra and Nagar Haveli and Daman and Diu',
      'Delhi',
      'Goa',
      'Gujarat',
      'Haryana',
      'Himachal Pradesh',
      'Jammu and Kashmir',
      'Jharkhand',
      'Karnataka',
      'Kerala',
      'Madhya Pradesh',
      'Maharashtra',
      'Odisha',
      'Punjab',
      'Rajasthan',
      'Tamil Nadu',
      'Telangana',
      'Uttar Pradesh',
      'Uttarakhand',
      'West Bengal',
    ],
  ),
  EntryField('pinCode', 'Pincode', required: false, section: 'Address'),
  EntryField(
    'phone',
    'Mobile 1',
    section: 'Contact details',
    type: EntryFieldType.phone,
  ),
  EntryField(
    'alternatePhone',
    'Mobile 2',
    required: false,
    section: 'Contact details',
    type: EntryFieldType.phone,
  ),
  EntryField(
    'email',
    'Email',
    required: false,
    section: 'Contact details',
    type: EntryFieldType.email,
  ),
  EntryField(
    'birthDate',
    'Birth Date',
    required: false,
    section: 'Agent details',
    type: EntryFieldType.date,
  ),
  EntryField('pan', 'PAN No.', required: false, section: 'KYC'),
  EntryField('aadhar', 'Aadhaar No.', required: false, section: 'KYC'),
  EntryField(
    'bankAccount',
    'Bank Account No.',
    required: false,
    section: 'Bank details',
  ),
  EntryField('ifsc', 'IFSC Code', required: false, section: 'Bank details'),
  EntryField('bankName', 'Bank Name', required: false, section: 'Bank details'),
  EntryField(
    'bankBranch',
    'Bank Branch',
    required: false,
    section: 'Bank details',
  ),
  EntryField(
    'nomineeName',
    'Nominee Name',
    required: false,
    section: 'Nominee',
  ),
  EntryField(
    'nomineeRelation',
    'Nominee Relation',
    required: false,
    section: 'Nominee',
  ),
  EntryField(
    'nomineeBirthDate',
    'Nominee Birth Date',
    required: false,
    section: 'Nominee',
    type: EntryFieldType.date,
  ),
  EntryField(
    'password',
    'Password / Reset Password',
    required: false,
    section: 'Login security',
    type: EntryFieldType.password,
    helperText: 'Stored securely and never returned in the agent list.',
  ),
];

enum _AgentView { directory, direct, teamList, teamTree }

class AgentsWorkspacePage extends StatefulWidget {
  const AgentsWorkspacePage({
    super.key,
    required this.api,
    this.rootAgentId,
    this.initialView = 'directory',
    this.legacyAgent = false,
  });
  final ApiClient api;
  final String? rootAgentId;
  final String initialView;
  final bool legacyAgent;

  @override
  State<AgentsWorkspacePage> createState() => _AgentsWorkspacePageState();
}

class _AgentsWorkspacePageState extends State<AgentsWorkspacePage> {
  int _pageSize = 20;
  final _search = TextEditingController();
  final _networkSearch = TextEditingController();
  ApiPage? _directory;
  ApiPage? _network;
  Map<String, dynamic>? _tree;
  Map<String, dynamic>? _selected;
  List<String> _ranks = [];
  _AgentView _view = _AgentView.directory;
  bool _loading = true;
  bool _networkLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _view = switch (widget.initialView) {
      'direct' => _AgentView.direct,
      'teamList' => _AgentView.teamList,
      'teamTree' => _AgentView.teamTree,
      _ => _AgentView.directory,
    };
    if (widget.rootAgentId?.isNotEmpty == true) {
      _selected = {'id': widget.rootAgentId, 'name': 'My agent account'};
    }
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    try {
      final ranks = await widget.api.list('ranks', limit: 200);
      _ranks = ranks
          .map((row) => row['name']?.toString() ?? '')
          .where((value) => value.isNotEmpty)
          .toList();
    } catch (_) {
      _ranks = [];
    }
    await _loadDirectory();
  }

  Future<void> _loadDirectory({int page = 1, bool forceRefresh = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await widget.api.listPage(
        'agents',
        query: _search.text,
        page: page,
        limit: _pageSize,
        forceRefresh: forceRefresh,
      );
      if (!mounted) return;
      setState(() {
        _directory = result;
        if (_selected == null && widget.rootAgentId?.isNotEmpty == true) {
          for (final row in result.rows) {
            if ('${row['id']}' == widget.rootAgentId) {
              _selected = row;
              break;
            }
          }
        }
        if (_selected != null &&
            '${_selected?['id']}' != widget.rootAgentId &&
            !result.rows.any((row) => row['id'] == _selected?['id'])) {
          _selected = null;
        }
      });
      if (_view != _AgentView.directory && _selected != null) {
        await _loadNetwork(page: 1, forceRefresh: forceRefresh);
      }
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _select(Map<String, dynamic> row) {
    setState(() => _selected = row);
    if (_view != _AgentView.directory) _loadNetwork(page: 1);
  }

  Future<void> _changeView(_AgentView view) async {
    setState(() => _view = view);
    if (view != _AgentView.directory && _selected != null) {
      await _loadNetwork(page: 1);
    }
  }

  Future<void> _loadNetwork({int page = 1, bool forceRefresh = false}) async {
    final id = _selected?['id']?.toString();
    if (id == null) return;
    setState(() {
      _networkLoading = true;
      _error = null;
    });
    try {
      if (_view == _AgentView.teamTree) {
        final response = await widget.api.get(
          'agents/$id/tree',
          forceRefresh: forceRefresh,
        );
        final rows = response['data'];
        _tree = rows is List && rows.isNotEmpty && rows.first is Map
            ? Map<String, dynamic>.from(rows.first as Map)
            : null;
      } else {
        final path = _view == _AgentView.direct ? 'direct' : 'network';
        _network = await widget.api.listPage(
          'agents/$id/$path',
          query: _networkSearch.text,
          page: page,
          limit: _pageSize,
          forceRefresh: forceRefresh,
        );
      }
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _networkLoading = false);
    }
  }

  Future<void> _edit([Map<String, dynamic>? row]) async {
    final values = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          _AgentEditorDialog(api: widget.api, initial: row, ranks: _ranks),
    );
    if (values == null || !mounted) return;
    try {
      if (row == null) {
        values['code'] = 'AG-${DateTime.now().millisecondsSinceEpoch}';
        await widget.api.create('agents', values);
      } else {
        await widget.api.update('agents', '${row['id']}', values);
      }
      if (!mounted) return;
      _selected = null;
      await _loadDirectory(page: 1, forceRefresh: true);
      if (mounted) _notice(row == null ? 'Agent added.' : 'Agent updated.');
    } catch (error) {
      if (mounted) _notice(error.toString(), error: true);
    }
  }

  Future<void> _delete() async {
    final row = _selected;
    if (row == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete agent?'),
        content: Text(
          'Delete ${row['name'] ?? row['code']} from the active directory?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.api.delete('agents', '${row['id']}');
      _selected = null;
      await _loadDirectory(page: 1, forceRefresh: true);
      if (mounted) _notice('Agent deleted.');
    } catch (error) {
      if (mounted) _notice(error.toString(), error: true);
    }
  }

  void _notice(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? const Color(0xFFB42318) : _navy,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: widget.legacyAgent
        ? const EdgeInsets.fromLTRB(20, 18, 20, 24)
        : const EdgeInsets.all(24),
    children: [
      if (widget.legacyAgent)
        _LegacyAgentPageTitle(
          title: switch (_view) {
            _AgentView.direct => 'My Directs',
            _AgentView.teamList => 'My Team',
            _AgentView.teamTree => 'Team Tree',
            _ => 'Manage Agents',
          },
        )
      else ...[
        _PageTitle(
          title: 'Manage Agents',
          subtitle: 'Agent directory, sponsor downline, team list and team tree in one workspace.',
          badge: widget.api.readOnly
              ? 'Live database · read only'
              : 'Live data',
        ),
        const SizedBox(height: 18),
      ],
      Card(
        margin: EdgeInsets.zero,
        elevation: widget.legacyAgent ? 1 : null,
        shape: widget.legacyAgent
            ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(2))
            : null,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!widget.legacyAgent) ...[
                CrmHorizontalScroll(
                  bottomPadding: 8,
                  child: SegmentedButton<_AgentView>(
                    segments: const [
                      ButtonSegment(
                        value: _AgentView.directory,
                        label: Text('Agent List'),
                        icon: Icon(Icons.badge_outlined),
                      ),
                      ButtonSegment(
                        value: _AgentView.direct,
                        label: Text('Direct Downline'),
                        icon: Icon(Icons.call_split_rounded),
                      ),
                      ButtonSegment(
                        value: _AgentView.teamList,
                        label: Text('Team List'),
                        icon: Icon(Icons.format_list_bulleted_rounded),
                      ),
                      ButtonSegment(
                        value: _AgentView.teamTree,
                        label: Text('Team Tree'),
                        icon: Icon(Icons.account_tree_rounded),
                      ),
                    ],
                    selected: {_view},
                    onSelectionChanged: (values) => _changeView(values.first),
                  ),
                ),
                const SizedBox(height: 18),
              ],
              if (_view == _AgentView.directory)
                _directoryView()
              else
                _networkView(),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _directoryView() {
    final result = _directory;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _search,
                onSubmitted: (_) => _loadDirectory(page: 1),
                decoration: const InputDecoration(
                  hintText:
                      'Search agent code, name, sponsor, city or mobile...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),
            const SizedBox(width: 10),
            FilledButton.icon(
              onPressed: widget.api.readOnly ? null : () => _edit(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Agent'),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: widget.api.readOnly || _selected == null
                  ? null
                  : () => _edit(_selected),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit Agent'),
            ),
            const SizedBox(width: 8),
            IconButton.outlined(
              tooltip: 'Delete selected agent',
              onPressed: widget.api.readOnly || _selected == null
                  ? null
                  : _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: 'Refresh live data',
              onPressed: _loading
                  ? null
                  : () => _loadDirectory(
                      page: result?.page ?? 1,
                      forceRefresh: true,
                    ),
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        if (_error != null) _ErrorText(_error!),
        const SizedBox(height: 14),
        if (_loading)
          const _TableSkeleton()
        else
          _AgentTable(
            rows: result?.rows ?? const [],
            page: result?.page ?? 1,
            pageSize: _pageSize,
            selectedId: _selected?['id']?.toString(),
            onSelect: _select,
            showRank: true,
            legacy: widget.legacyAgent,
          ),
        if (result != null)
          _Pager(
            page: result.page,
            pages: result.pages,
            total: result.total,
            pageSize: _pageSize,
            visibleCount: result.rows.length,
            loading: _loading,
            onChanged: (page) => _loadDirectory(page: page),
            onPageSizeChanged: (size) {
              setState(() => _pageSize = size);
              _loadDirectory(page: 1);
            },
          ),
      ],
    );
  }

  Widget _networkView() {
    if (_selected == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _line),
        ),
        child: Column(
          children: [
            const Icon(Icons.touch_app_rounded, size: 36, color: _muted),
            const SizedBox(height: 10),
            const Text(
              'Select an agent from Agent List first.',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => _changeView(_AgentView.directory),
              child: const Text('Open Agent List'),
            ),
          ],
        ),
      );
    }
    final label = _selected?['name'] ?? _selected?['code'] ?? 'Agent';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Selected agent: $label (${_selected?['code'] ?? _selected?['id']})',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            if (_view != _AgentView.teamTree) ...[
              SizedBox(
                width: 360,
                child: TextField(
                  controller: _networkSearch,
                  onSubmitted: (_) => _loadNetwork(page: 1),
                  decoration: const InputDecoration(
                    hintText: 'Search this network...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            IconButton.filledTonal(
              tooltip: 'Refresh live data',
              onPressed: _networkLoading
                  ? null
                  : () => _loadNetwork(
                      page: _network?.page ?? 1,
                      forceRefresh: true,
                    ),
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        if (_error != null) _ErrorText(_error!),
        const SizedBox(height: 14),
        if (_networkLoading)
          const _TableSkeleton()
        else if (_view == _AgentView.teamTree)
          _tree == null
              ? const Text('No team tree is available for this agent.')
              : _AgentTreeNode(node: _tree!)
        else ...[
          _AgentTable(
            rows: _network?.rows ?? const [],
            page: _network?.page ?? 1,
            pageSize: _pageSize,
            onSelect: _select,
            legacy: widget.legacyAgent,
          ),
          if (_network != null)
            _Pager(
              page: _network!.page,
              pages: _network!.pages,
              total: _network!.total,
              pageSize: _pageSize,
              visibleCount: _network!.rows.length,
              loading: _networkLoading,
              onChanged: (page) => _loadNetwork(page: page),
              onPageSizeChanged: (size) {
                setState(() => _pageSize = size);
                _loadNetwork(page: 1);
              },
            ),
        ],
      ],
    );
  }
}

class CustomersDirectoryPage extends StatefulWidget {
  const CustomersDirectoryPage({super.key, required this.api});
  final ApiClient api;

  @override
  State<CustomersDirectoryPage> createState() => _CustomersDirectoryPageState();
}

class _CustomersDirectoryPageState extends State<CustomersDirectoryPage> {
  int _pageSize = 20;
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  ApiPage? _result;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({int page = 1, bool forceRefresh = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await widget.api.listPage(
        'customers',
        page: page,
        limit: _pageSize,
        filters: {
          'name': ?(_name.text.trim().isEmpty ? null : _name.text.trim()),
          'phone': ?(_mobile.text.trim().isEmpty ? null : _mobile.text.trim()),
        },
        forceRefresh: forceRefresh,
      );
      if (mounted) setState(() => _result = result);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _PageTitle(
          title: 'Manage Customers',
          subtitle: 'Search the live customer register by customer name or mobile number.',
          badge: widget.api.readOnly
              ? 'Live database · read only'
              : 'Live data',
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 300,
                      child: TextField(
                        controller: _name,
                        onSubmitted: (_) => _load(page: 1),
                        decoration: const InputDecoration(
                          labelText: 'Customer Name',
                          prefixIcon: Icon(Icons.person_search_rounded),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 260,
                      child: TextField(
                        controller: _mobile,
                        onSubmitted: (_) => _load(page: 1),
                        decoration: const InputDecoration(
                          labelText: 'Mobile No.',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: _loading ? null : () => _load(page: 1),
                      icon: const Icon(Icons.search_rounded),
                      label: const Text('Show Data'),
                    ),
                    OutlinedButton(
                      onPressed: () {
                        _name.clear();
                        _mobile.clear();
                        _load(page: 1, forceRefresh: true);
                      },
                      child: const Text('Reset'),
                    ),
                  ],
                ),
                if (_error != null) _ErrorText(_error!),
                const SizedBox(height: 18),
                if (_loading)
                  const _TableSkeleton()
                else
                  _CustomerTable(
                    rows: result?.rows ?? const [],
                    page: result?.page ?? 1,
                    pageSize: _pageSize,
                  ),
                if (result != null)
                  _Pager(
                    page: result.page,
                    pages: result.pages,
                    total: result.total,
                    pageSize: _pageSize,
                    visibleCount: result.rows.length,
                    loading: _loading,
                    onChanged: (page) => _load(page: page),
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
}

class _AgentEditorDialog extends StatefulWidget {
  const _AgentEditorDialog({
    required this.api,
    this.initial,
    required this.ranks,
  });
  final ApiClient api;
  final Map<String, dynamic>? initial;
  final List<String> ranks;

  @override
  State<_AgentEditorDialog> createState() => _AgentEditorDialogState();
}

class _AgentEditorDialogState extends State<_AgentEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _controllers = {
    for (final field in _agentEditorFields)
      field.keyName: TextEditingController(
        text: field.keyName == 'password'
            ? ''
            : widget.initial?[field.keyName]?.toString() ?? '',
      ),
  };

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Dialog(
    insetPadding: const EdgeInsets.all(24),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1100, maxHeight: 850),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 12, 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.initial == null ? 'Add Agent' : 'Edit Agent',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    for (final field in _agentEditorFields)
                      SizedBox(width: _fieldWidth(field), child: _field(field)),
                  ],
                ),
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Save Agent'),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  double _fieldWidth(EntryField field) =>
      field.resolvedType == EntryFieldType.multiline ? 700 : 330;

  Widget _field(EntryField field) {
    final controller = _controllers[field.keyName]!;
    final options = switch (field.keyName) {
      'rank' => widget.ranks,
      'nomineeRelation' => const [
        'Husband',
        'Wife',
        'Father',
        'Mother',
        'Son',
        'Daughter',
        'Other',
      ],
      _ => field.options,
    };
    if (options.isNotEmpty) {
      final current = options.contains(controller.text)
          ? controller.text
          : null;
      return DropdownButtonFormField<String>(
        initialValue: current,
        decoration: InputDecoration(labelText: field.label),
        items: options
            .map((value) => DropdownMenuItem(value: value, child: Text(value)))
            .toList(),
        onChanged: (value) => controller.text = value ?? '',
        validator: (_) => field.validate(controller.text),
      );
    }
    final lookupResource = crmLookupResourceForField(field.keyName);
    if (lookupResource != null) {
      return CrmLookupField(
        api: widget.api,
        resource: lookupResource,
        controller: controller,
        label: field.required ? '${field.label} *' : field.label,
        hint: field.hint,
        helperText: field.helperText,
        onResolved: (record) {
          if (!mounted) return;
          applyCrmLookupAutofill(
            fieldKey: field.keyName,
            resource: lookupResource,
            record: record,
            controllers: _controllers,
          );
          setState(() {});
        },
      );
    }
    return TextFormField(
      controller: controller,
      obscureText: field.resolvedType == EntryFieldType.password,
      maxLines: field.resolvedType == EntryFieldType.multiline ? 3 : 1,
      keyboardType: switch (field.resolvedType) {
        EntryFieldType.number => TextInputType.number,
        EntryFieldType.phone => TextInputType.phone,
        EntryFieldType.email => TextInputType.emailAddress,
        _ => TextInputType.text,
      },
      decoration: InputDecoration(
        labelText: field.label,
        helperText: field.helperText,
      ),
      validator: (value) => field.validate(value ?? ''),
    );
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final values = <String, dynamic>{};
    for (final field in _agentEditorFields) {
      final raw = _controllers[field.keyName]!.text;
      if (raw.trim().isEmpty && !field.required) continue;
      values[field.keyName] = field.parse(raw);
    }
    Navigator.pop(context, values);
  }
}

class _AgentTable extends StatelessWidget {
  const _AgentTable({
    required this.rows,
    required this.page,
    required this.pageSize,
    required this.onSelect,
    this.selectedId,
    this.showRank = false,
    this.legacy = false,
  });
  final List<Map<String, dynamic>> rows;
  final int page;
  final int pageSize;
  final ValueChanged<Map<String, dynamic>> onSelect;
  final String? selectedId;
  final bool showRank;
  final bool legacy;

  @override
  Widget build(BuildContext context) => _HorizontalTable(
    columns: [
      '#',
      'Agent Code',
      'Agent Name',
      'Sponsor',
      if (showRank) 'Rank',
      'City',
      'Mobile 1',
      'Password',
    ],
    rows: [
      for (var index = 0; index < rows.length; index++)
        [
          '${((page - 1) * pageSize) + index + 1}',
          rows[index]['code']?.toString() ??
              rows[index]['id']?.toString() ??
              '',
          rows[index]['name']?.toString() ?? '',
          rows[index]['sponsor']?.toString() ?? '',
          if (showRank) rows[index]['rank']?.toString() ?? '',
          rows[index]['city']?.toString() ?? '',
          rows[index]['phone']?.toString() ?? '',
          '••••••••',
        ],
    ],
    selectedIndex: selectedId == null
        ? null
        : rows.indexWhere((row) => '${row['id']}' == selectedId),
    onSelect: (index) => onSelect(rows[index]),
    legacy: legacy,
  );
}

class _CustomerTable extends StatelessWidget {
  const _CustomerTable({
    required this.rows,
    required this.page,
    required this.pageSize,
  });
  final List<Map<String, dynamic>> rows;
  final int page;
  final int pageSize;

  @override
  Widget build(BuildContext context) => _HorizontalTable(
    columns: const ['#', 'Customer Code', 'Customer Name', 'City', 'Mobile 1'],
    rows: [
      for (var index = 0; index < rows.length; index++)
        [
          '${((page - 1) * pageSize) + index + 1}',
          rows[index]['code']?.toString() ??
              rows[index]['id']?.toString() ??
              '',
          rows[index]['name']?.toString() ?? '',
          rows[index]['city']?.toString() ?? '',
          rows[index]['phone']?.toString() ?? '',
        ],
    ],
  );
}

class _HorizontalTable extends StatelessWidget {
  const _HorizontalTable({
    required this.columns,
    required this.rows,
    this.onSelect,
    this.selectedIndex,
    this.legacy = false,
  });
  final List<String> columns;
  final List<List<String>> rows;
  final ValueChanged<int>? onSelect;
  final int? selectedIndex;
  final bool legacy;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(30),
        child: Text('No records found.', style: TextStyle(color: _muted)),
      );
    }
    return CrmScrollableTable(
      maxHeight: (MediaQuery.sizeOf(context).height - 300).clamp(320.0, 680.0),
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(
          legacy ? const Color(0xFF212529) : const Color(0xFFF2F4F7),
        ),
        headingRowHeight: 40,
        dataRowMinHeight: 36,
        dataRowMaxHeight: 48,
        horizontalMargin: 10,
        columnSpacing: 16,
            headingTextStyle: legacy
                ? const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  )
                : null,
            border: legacy
                ? TableBorder.all(color: const Color(0xFFDEE2E6))
                : null,
            columns: columns
                .map((label) => DataColumn(label: Text(label.toUpperCase())))
                .toList(),
            rows: [
              for (var index = 0; index < rows.length; index++)
                DataRow(
                  selected: selectedIndex == index,
                  onSelectChanged: onSelect == null
                      ? null
                      : (_) => onSelect!(index),
                  cells: rows[index]
                      .map((value) => DataCell(Text(value)))
                      .toList(),
                ),
            ],
      ),
    );
  }
}

class _AgentTreeNode extends StatelessWidget {
  const _AgentTreeNode({required this.node, this.level = 0});
  final Map<String, dynamic> node;
  final int level;

  @override
  Widget build(BuildContext context) {
    final children = (node['children'] as List? ?? const [])
        .whereType<Map>()
        .map(Map<String, dynamic>.from)
        .toList();
    final tile = ListTile(
      leading: CircleAvatar(
        backgroundColor: level == 0 ? const Color(0xFFE2A62B) : _navy,
        child: Text(
          (node['name']?.toString().trim().isNotEmpty ?? false)
              ? node['name'].toString().trim()[0]
              : 'A',
          style: const TextStyle(color: Colors.white),
        ),
      ),
      title: Text(
        node['name']?.toString() ?? 'Agent',
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        '${node['code'] ?? node['id'] ?? ''} · ${node['rank'] ?? ''}',
      ),
    );
    if (children.isEmpty) return tile;
    return Card(
      margin: EdgeInsets.only(left: level * 14.0, bottom: 8),
      elevation: 0,
      color: level == 0 ? const Color(0xFFFFFAEB) : const Color(0xFFF8FAFC),
      child: ExpansionTile(
        initiallyExpanded: level < 1,
        leading: tile.leading,
        title: tile.title!,
        subtitle: tile.subtitle,
        children: [
          for (final child in children)
            _AgentTreeNode(node: child, level: level + 1),
        ],
      ),
    );
  }
}

class _LegacyAgentPageTitle extends StatelessWidget {
  const _LegacyAgentPageTitle({required this.title});

  final String title;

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
                  text: 'Home  /  ',
                  style: TextStyle(color: Color(0xFF007BFF)),
                ),
                const TextSpan(
                  text: 'My Downline  /  ',
                  style: TextStyle(color: Color(0xFF007BFF)),
                ),
                TextSpan(text: title),
              ],
            ),
            style: const TextStyle(color: Color(0xFF6C757D), fontSize: 14),
          ),
      ],
    ),
  );
}

class _PageTitle extends StatelessWidget {
  const _PageTitle({
    required this.title,
    required this.subtitle,
    required this.badge,
  });
  final String title;
  final String subtitle;
  final String badge;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 5),
            Text(subtitle, style: const TextStyle(color: _muted)),
          ],
        ),
      ),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          badge,
          style: const TextStyle(
            color: Color(0xFF175CD3),
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ],
  );
}

class _Pager extends StatelessWidget {
  const _Pager({
    required this.page,
    required this.pages,
    required this.total,
    required this.pageSize,
    required this.onChanged,
    required this.onPageSizeChanged,
    this.loading = false,
    this.visibleCount,
  });
  final int page;
  final int pages;
  final int total;
  final int pageSize;
  final ValueChanged<int> onChanged;
  final ValueChanged<int> onPageSizeChanged;
  final bool loading;
  final int? visibleCount;

  @override
  Widget build(BuildContext context) => CrmPaginationBar(
    page: page,
    pages: pages,
    total: total,
    pageSize: pageSize,
    visibleCount: visibleCount,
    loading: loading,
    onPageChanged: onChanged,
    onPageSizeChanged: onPageSizeChanged,
  );
}

class _TableSkeleton extends StatelessWidget {
  const _TableSkeleton();

  @override
  Widget build(BuildContext context) => const CrmTableSkeleton();
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.message);
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Text(
        message,
        style: const TextStyle(
          color: Color(0xFFB42318),
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
