import 'package:flutter/material.dart';

import '../api_client.dart';
import '../widgets/crm_scrollable_table.dart';
import '../widgets/crm_shimmer.dart';

const _navy = Color(0xFF10223D);
const _muted = Color(0xFF667085);
String _money(Object? value) {
  final raw = '$value'.replaceAll('₹', '').replaceAll(',', '').trim();
  final parenthesized = raw.startsWith('(') && raw.endsWith(')');
  final number =
      num.tryParse(parenthesized ? raw.substring(1, raw.length - 1) : raw) ?? 0;
  final signed = parenthesized ? -number.abs() : number;
  return '₹${signed.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',')}';
}

String _formatDate(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

void _message(BuildContext context, String text, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(text),
      backgroundColor: error ? const Color(0xFFB42318) : _navy,
    ),
  );
}

class PhasePageHeader extends StatelessWidget {
  const PhasePageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.section,
    this.action,
  });

  final String title;
  final String subtitle;
  final String section;
  final Widget? action;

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
      ?action,
      const SizedBox(width: 16),
      if (MediaQuery.sizeOf(context).width >= 900)
        Text(
          'Home  /  $section  /  $title',
          style: const TextStyle(
            color: _muted,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
    ],
  );
}

class PhaseOneDashboardPage extends StatefulWidget {
  const PhaseOneDashboardPage({
    super.key,
    required this.api,
    required this.user,
  });
  final ApiClient api;
  final Map<String, dynamic> user;

  @override
  State<PhaseOneDashboardPage> createState() => _PhaseOneDashboardPageState();
}

class _PhaseOneDashboardPageState extends State<PhaseOneDashboardPage> {
  DateTime _date = DateTime.now();
  late Future<Map<String, dynamic>> _request = _load();

  Future<Map<String, dynamic>> _load({bool forceRefresh = false}) => widget.api
      .get('dashboard?date=${_formatDate(_date)}', forceRefresh: forceRefresh);

  void _refresh() => setState(() => _request = _load(forceRefresh: true));

  Future<void> _pickDate() async {
    final value = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2014),
      lastDate: DateTime(2100),
    );
    if (value == null) return;
    setState(() {
      _date = value;
      _request = _load();
    });
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
    future: _request,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const _PhaseLoading(cards: 6);
      }
      if (snapshot.hasError) {
        return _PhaseError(error: snapshot.error, onRetry: _refresh);
      }
      final data = Map<String, dynamic>.from(
        snapshot.data?['data'] as Map? ?? const {},
      );
      final balances = (data['userBalances'] as List? ?? const [])
          .whereType<Map>()
          .map(Map<String, dynamic>.from)
          .toList();
      final name = widget.user['name']?.toString() ?? 'Admin';
      return RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            PhasePageHeader(
              title: 'Dashboard',
              subtitle: 'Welcome $name to the Admin Panel',
              section: 'Dashboard',
              action: widget.api.readOnly
                  ? const _PhaseBadge('Live database · read only')
                  : const _PhaseBadge('Live data'),
            ),
            const SizedBox(height: 22),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 1200
                    ? 4
                    : constraints.maxWidth >= 760
                    ? 2
                    : 1;
                final width =
                    (constraints.maxWidth - ((columns - 1) * 14)) / columns;
                return Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    for (final balance in balances)
                      SizedBox(
                        width: width,
                        child: _BalanceCard(
                          name: balance['name']?.toString() ?? 'User',
                          amount: balance['balance'],
                        ),
                      ),
                    if (balances.isEmpty)
                      SizedBox(
                        width: width,
                        child: const _BalanceCard(
                          name: 'No user balances available',
                          amount: 0,
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                final stacked = constraints.maxWidth < 760;
                final cards = [
                  _DateCollectionCard(date: _date, onPick: _pickDate),
                  _CollectionCard(
                    label: 'Cash Collection',
                    value: data['cashCollection'],
                    icon: Icons.payments_rounded,
                    color: const Color(0xFF0E7490),
                  ),
                  _CollectionCard(
                    label: 'Other Collection',
                    value: data['otherCollection'],
                    icon: Icons.credit_card_rounded,
                    color: const Color(0xFF15803D),
                  ),
                ];
                if (stacked) {
                  return Column(
                    children: [
                      for (final card in cards) ...[
                        card,
                        const SizedBox(height: 12),
                      ],
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var index = 0; index < cards.length; index++) ...[
                      Expanded(child: cards[index]),
                      if (index != cards.length - 1) const SizedBox(width: 14),
                    ],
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

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.name, required this.amount});
  final String name;
  final Object? amount;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: const Color(0xFF0E9CB5),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Stack(
      children: [
        Positioned(
          right: 0,
          top: 0,
          child: Icon(
            Icons.account_balance_wallet_outlined,
            size: 54,
            color: Colors.white.withValues(alpha: .18),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _money(amount),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$name Cash',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _DateCollectionCard extends StatelessWidget {
  const _DateCollectionCard({required this.date, required this.onPick});
  final DateTime date;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Collection date',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onPick,
            icon: const Icon(Icons.calendar_today_rounded, size: 18),
            label: Text(_formatDate(date)),
          ),
        ],
      ),
    ),
  );
}

class _CollectionCard extends StatelessWidget {
  const _CollectionCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
  final String label;
  final Object? value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _money(value),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(color: Colors.white)),
            ],
          ),
        ),
        Icon(icon, size: 46, color: Colors.white.withValues(alpha: .28)),
      ],
    ),
  );
}

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key, required this.api});
  final ApiClient api;

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_next.text.length < 8 || _next.text != _confirm.text) {
      _message(
        context,
        'Passwords must match and contain at least 8 characters.',
        error: true,
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.api.create('auth/change-password', {
        'currentPassword': _current.text,
        'newPassword': _next.text,
      });
      if (!mounted) return;
      _current.clear();
      _next.clear();
      _confirm.clear();
      _message(context, 'Password changed successfully.');
    } catch (error) {
      if (mounted) _message(context, error.toString(), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => _SettingsFormScaffold(
    title: 'Change Password',
    subtitle: 'Update the password for the signed-in CRM account.',
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: Column(
        children: [
          TextField(
            controller: _current,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Current Password'),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _next,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'New Password'),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _confirm,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Confirm Password'),
          ),
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              onPressed: _saving || widget.api.readOnly ? null : _save,
              icon: const Icon(Icons.lock_reset_rounded),
              label: Text(_saving ? 'Saving...' : 'Change Password'),
            ),
          ),
        ],
      ),
    ),
  );
}

class AdminUsersPage extends StatefulWidget {
  const AdminUsersPage({super.key, required this.api});
  final ApiClient api;

  @override
  State<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<AdminUsersPage> {
  int _pageSize = 20;
  final _username = TextEditingController();
  final _password = TextEditingController();
  String? _selectedId;
  int _page = 1;
  late Future<ApiPage> _request = _load();

  Future<ApiPage> _load({bool forceRefresh = false}) => widget.api.listPage(
    'users',
    page: _page,
    limit: _pageSize,
    filters: const {'role': 'staff', 'active': 'true'},
    forceRefresh: forceRefresh,
  );

  void _refresh({bool forceRefresh = true}) =>
      setState(() => _request = _load(forceRefresh: forceRefresh));

  void _changePage(int value) => setState(() {
    _page = value;
    _selectedId = null;
    _request = _load();
  });

  void _select(Map<String, dynamic> row) {
    setState(() {
      _selectedId = row['id']?.toString();
      _username.text =
          row['loginName']?.toString() ?? row['email']?.toString() ?? '';
      _password.clear();
    });
  }

  void _clear() {
    setState(() {
      _selectedId = null;
      _username.clear();
      _password.clear();
    });
  }

  Future<void> _save() async {
    if (_username.text.trim().isEmpty ||
        (_selectedId == null && _password.text.isEmpty)) {
      _message(context, 'Username and password are required.', error: true);
      return;
    }
    final username = _username.text.trim();
    final payload = <String, dynamic>{
      'name': username,
      'email': username,
      'loginName': username,
      'role': 'staff',
      if (_password.text.isNotEmpty) 'password': _password.text,
    };
    try {
      if (_selectedId == null) {
        await widget.api.create('users', payload);
      } else {
        await widget.api.update('users', _selectedId!, payload);
      }
      if (!mounted) return;
      _clear();
      _page = 1;
      _refresh();
      _message(context, 'Admin user saved successfully.');
    } catch (error) {
      if (mounted) _message(context, error.toString(), error: true);
    }
  }

  Future<void> _delete() async {
    if (_selectedId == null) return;
    try {
      await widget.api.delete('users', _selectedId!);
      if (!mounted) return;
      _clear();
      _refresh();
      _message(context, 'Admin user removed.');
    } catch (error) {
      if (mounted) _message(context, error.toString(), error: true);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<ApiPage>(
    future: _request,
    builder: (context, snapshot) {
      final result = snapshot.data;
      final rows = result?.rows ?? const <Map<String, dynamic>>[];
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const PhasePageHeader(
            title: 'Admin Users',
            subtitle:
                'Create and maintain staff login accounts without exposing passwords.',
            section: 'Settings',
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth < 720
                          ? constraints.maxWidth
                          : (constraints.maxWidth - 14) / 2;
                      return Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: [
                          SizedBox(
                            width: width,
                            child: TextField(
                              controller: _username,
                              decoration: const InputDecoration(
                                labelText: 'User Name',
                              ),
                            ),
                          ),
                          SizedBox(
                            width: width,
                            child: TextField(
                              controller: _password,
                              obscureText: true,
                              decoration: InputDecoration(
                                labelText: _selectedId == null
                                    ? 'Password'
                                    : 'New Password (optional)',
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      FilledButton.icon(
                        onPressed: widget.api.readOnly ? null : _save,
                        icon: const Icon(Icons.save_rounded),
                        label: const Text('Save'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: _clear,
                        child: const Text('Clear'),
                      ),
                      const SizedBox(width: 8),
                      if (_selectedId != null)
                        TextButton.icon(
                          onPressed: widget.api.readOnly ? null : _delete,
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('Delete'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _PhaseTable(
                    columns: const ['#', 'Username', 'Password'],
                    rows: [
                      for (var index = 0; index < rows.length; index++)
                        [
                          '${((_page - 1) * _pageSize) + index + 1}',
                          rows[index]['loginName']?.toString() ??
                              rows[index]['email']?.toString() ??
                              '',
                          '••••••••',
                        ],
                    ],
                    onSelect: (index) => _select(rows[index]),
                    loading: snapshot.connectionState != ConnectionState.done,
                  ),
                  if (result != null)
                    _PaginationBar(
                      page: result.page,
                      pages: result.pages,
                      total: result.total,
                      pageSize: _pageSize,
                      visibleCount: result.rows.length,
                      onChanged: _changePage,
                      onPageSizeChanged: (size) => setState(() {
                        _pageSize = size;
                        _page = 1;
                        _request = _load();
                      }),
                    ),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );
}

class UserRightsPage extends StatefulWidget {
  const UserRightsPage({super.key, required this.api});
  final ApiClient api;

  @override
  State<UserRightsPage> createState() => _UserRightsPageState();
}

class _UserRightsPageState extends State<UserRightsPage> {
  int _pageSize = 20;
  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _menus = [];
  final Map<String, Set<String>> _rights = {};
  String? _loginId;
  bool _loading = true;
  int _page = 1;

  int get _pages =>
      _menus.isEmpty ? 1 : ((_menus.length + _pageSize - 1) ~/ _pageSize);

  List<Map<String, dynamic>> get _visibleMenus {
    final start = (_page - 1) * _pageSize;
    if (start >= _menus.length) return const [];
    final end = (start + _pageSize).clamp(0, _menus.length);
    return _menus.sublist(start, end);
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final values = await Future.wait<Object>([
        widget.api.list(
          'users',
          limit: 100,
          filters: const {'role': 'staff', 'active': 'true'},
        ),
        widget.api.get('access/menus'),
      ]);
      _users = List<Map<String, dynamic>>.from(values[0] as List);
      final body = Map<String, dynamic>.from(values[1] as Map);
      _menus = (body['data'] as List? ?? const [])
          .whereType<Map>()
          .map(Map<String, dynamic>.from)
          .where((menu) => '${menu['parentId']}' != '0')
          .toList();
      _loginId = _users.isEmpty
          ? null
          : (_users.first['loginId'] ?? _users.first['id']).toString();
      _page = 1;
      await _loadRights();
    } catch (error) {
      if (mounted) _message(context, error.toString(), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadRights() async {
    if (_loginId == null) return;
    final body = await widget.api.get('access/rights?loginId=$_loginId');
    final rows = (body['data'] as List? ?? const []).whereType<Map>();
    _rights.clear();
    for (final row in rows) {
      final menuId = '${row['menuId']}';
      _rights[menuId] = {
        if (row['add'] == true) 'add',
        if (row['update'] == true) 'update',
        if (row['delete'] == true) 'delete',
        if (row['view'] == true) 'view',
      };
    }
    if (mounted) setState(() {});
  }

  void _setAll(bool selected) {
    setState(() {
      for (final menu in _menus) {
        _rights['${menu['id']}'] = selected
            ? {'add', 'update', 'delete', 'view'}
            : <String>{};
      }
    });
  }

  Future<void> _save() async {
    try {
      await widget.api.create('access/rights', {
        'loginId': _loginId,
        'rights': [
          for (final menu in _menus)
            {
              'menuId': '${menu['id']}',
              for (final permission in ['add', 'update', 'delete', 'view'])
                permission:
                    _rights['${menu['id']}']?.contains(permission) ?? false,
            },
        ],
      });
      if (mounted) _message(context, 'User rights saved successfully.');
    } catch (error) {
      if (mounted) _message(context, error.toString(), error: true);
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      const PhasePageHeader(
        title: 'User Rights',
        subtitle:
            'Assign Add, Update, Delete and View permissions exactly like the existing CRM.',
        section: 'Settings',
      ),
      const SizedBox(height: 20),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: DropdownButtonFormField<String>(
                  initialValue: _loginId,
                  decoration: const InputDecoration(labelText: 'Select User'),
                  items: _users.map((user) {
                    final id = (user['loginId'] ?? user['id']).toString();
                    return DropdownMenuItem(
                      value: id,
                      child: Text(
                        user['loginName']?.toString() ??
                            user['name']?.toString() ??
                            id,
                      ),
                    );
                  }).toList(),
                  onChanged: (value) async {
                    setState(() => _loginId = value);
                    await _loadRights();
                  },
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: () => _setAll(true),
                    child: const Text('Select All'),
                  ),
                  OutlinedButton(
                    onPressed: () => _setAll(false),
                    child: const Text('Select None'),
                  ),
                  FilledButton.icon(
                    onPressed: widget.api.readOnly || _loginId == null
                        ? null
                        : _save,
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('Save Rights'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (_loading)
                const CrmTableSkeleton(rows: 7)
              else ...[
                CrmHorizontalScroll(
                  expandToMinWidth: true,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(
                      const Color(0xFFF2F4F7),
                    ),
                    headingRowHeight: 40,
                    dataRowMinHeight: 36,
                    dataRowMaxHeight: 48,
                    horizontalMargin: 10,
                    columnSpacing: 16,
                    columns: const [
                      DataColumn(label: Text('MENU NAME')),
                      DataColumn(label: Text('URL')),
                      DataColumn(label: Text('ADD')),
                      DataColumn(label: Text('UPDATE')),
                      DataColumn(label: Text('DELETE')),
                      DataColumn(label: Text('VIEW')),
                    ],
                    rows: _visibleMenus.map((menu) {
                      final id = '${menu['id']}';
                      return DataRow(
                        cells: [
                          DataCell(Text(menu['name']?.toString() ?? '')),
                          DataCell(Text(menu['link']?.toString() ?? '')),
                          for (final permission in [
                            'add',
                            'update',
                            'delete',
                            'view',
                          ])
                            DataCell(
                              Checkbox(
                                value:
                                    _rights[id]?.contains(permission) ?? false,
                                onChanged: (value) => setState(() {
                                  final permissions = _rights.putIfAbsent(
                                    id,
                                    () => <String>{},
                                  );
                                  value == true
                                      ? permissions.add(permission)
                                      : permissions.remove(permission);
                                }),
                              ),
                            ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
                _PaginationBar(
                  page: _page,
                  pages: _pages,
                  total: _menus.length,
                  pageSize: _pageSize,
                  visibleCount: _visibleMenus.length,
                  loading: _loading,
                  onChanged: (value) => setState(() => _page = value),
                  onPageSizeChanged: (size) => setState(() {
                    _pageSize = size;
                    _page = 1;
                  }),
                ),
              ],
            ],
          ),
        ),
      ),
    ],
  );
}

class BalanceAllocationPage extends StatefulWidget {
  const BalanceAllocationPage({super.key, required this.api});
  final ApiClient api;

  @override
  State<BalanceAllocationPage> createState() => _BalanceAllocationPageState();
}

class _BalanceAllocationPageState extends State<BalanceAllocationPage> {
  final _amount = TextEditingController();
  List<Map<String, dynamic>> _users = [];
  String? _userId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _users = await widget.api.list(
        'users',
        limit: 100,
        filters: const {'role': 'staff', 'active': 'true'},
      );
      _userId = _users.isEmpty ? null : _users.first['id']?.toString();
    } catch (error) {
      if (mounted) _message(context, error.toString(), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Map<String, dynamic>? get _selected => _users
      .cast<Map<String, dynamic>?>()
      .firstWhere((user) => '${user?['id']}' == _userId, orElse: () => null);

  Future<void> _send() async {
    final amount = num.tryParse(_amount.text);
    if (_userId == null || amount == null || amount <= 0) {
      _message(context, 'Select a user and enter a valid amount.', error: true);
      return;
    }
    try {
      final response = await widget.api.create('access/balance', {
        'userId': _userId,
        'amount': amount,
      });
      final updated = Map<String, dynamic>.from(response['data'] as Map);
      final index = _users.indexWhere((user) => '${user['id']}' == _userId);
      if (index >= 0) _users[index] = updated;
      _amount.clear();
      if (mounted) {
        setState(() {});
        _message(context, 'Balance allocated successfully.');
      }
    } catch (error) {
      if (mounted) _message(context, error.toString(), error: true);
    }
  }

  @override
  Widget build(BuildContext context) => _SettingsFormScaffold(
    title: 'Send Balance to User',
    subtitle:
        'Allocate an amount to a staff account and retain an audit entry.',
    child: _loading
        ? const CrmFormSkeleton(fields: 3)
        : ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _userId,
                  decoration: const InputDecoration(labelText: 'User'),
                  items: _users
                      .map(
                        (user) => DropdownMenuItem(
                          value: '${user['id']}',
                          child: Text(
                            user['loginName']?.toString() ??
                                user['name']?.toString() ??
                                '${user['id']}',
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _userId = value),
                ),
                const SizedBox(height: 14),
                InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Current Balance',
                  ),
                  child: Text(
                    _money(_selected?['balance']),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _amount,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Amount Paid'),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    FilledButton.icon(
                      onPressed: widget.api.readOnly ? null : _send,
                      icon: const Icon(Icons.send_rounded),
                      label: const Text('Send Now'),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: _amount.clear,
                      child: const Text('Cancel'),
                    ),
                  ],
                ),
              ],
            ),
          ),
  );
}

class _SettingsFormScaffold extends StatelessWidget {
  const _SettingsFormScaffold({
    required this.title,
    required this.subtitle,
    required this.child,
  });
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      PhasePageHeader(title: title, subtitle: subtitle, section: 'Settings'),
      const SizedBox(height: 20),
      Card(
        child: Padding(padding: const EdgeInsets.all(20), child: child),
      ),
    ],
  );
}

class MasterCrudPage extends StatefulWidget {
  const MasterCrudPage({
    super.key,
    required this.api,
    required this.title,
    required this.resource,
    required this.fieldLabel,
    this.percentage = false,
  });
  final ApiClient api;
  final String title;
  final String resource;
  final String fieldLabel;
  final bool percentage;

  @override
  State<MasterCrudPage> createState() => _MasterCrudPageState();
}

class _MasterCrudPageState extends State<MasterCrudPage> {
  int _pageSize = 20;
  final _name = TextEditingController();
  final _percentage = TextEditingController();
  String? _selectedId;
  int _page = 1;
  late Future<ApiPage> _request = _load();

  Future<ApiPage> _load({bool forceRefresh = false}) => widget.api.listPage(
    widget.resource,
    page: _page,
    limit: _pageSize,
    forceRefresh: forceRefresh,
  );
  void _refresh({bool forceRefresh = true}) =>
      setState(() => _request = _load(forceRefresh: forceRefresh));

  void _changePage(int value) => setState(() {
    _page = value;
    _selectedId = null;
    _request = _load();
  });

  void _select(Map<String, dynamic> row) => setState(() {
    _selectedId = row['id']?.toString();
    _name.text = row['name']?.toString() ?? '';
    _percentage.text = row['percentage']?.toString() ?? '';
  });

  void _clear() => setState(() {
    _selectedId = null;
    _name.clear();
    _percentage.clear();
  });

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      _message(context, '${widget.fieldLabel} is required.', error: true);
      return;
    }
    final payload = <String, dynamic>{
      'name': _name.text.trim(),
      if (widget.percentage) 'percentage': num.tryParse(_percentage.text) ?? 0,
    };
    try {
      if (_selectedId == null) {
        await widget.api.create(widget.resource, payload);
      } else {
        await widget.api.update(widget.resource, _selectedId!, payload);
      }
      if (!mounted) return;
      _clear();
      _page = 1;
      _refresh();
      _message(context, '${widget.fieldLabel} saved successfully.');
    } catch (error) {
      if (mounted) _message(context, error.toString(), error: true);
    }
  }

  Future<void> _delete() async {
    if (_selectedId == null) return;
    try {
      await widget.api.delete(widget.resource, _selectedId!);
      if (!mounted) return;
      _clear();
      _refresh();
      _message(context, '${widget.fieldLabel} deleted.');
    } catch (error) {
      if (mounted) _message(context, error.toString(), error: true);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<ApiPage>(
    future: _request,
    builder: (context, snapshot) {
      final result = snapshot.data;
      final rows = result?.rows ?? const <Map<String, dynamic>>[];
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          PhasePageHeader(
            title: widget.title,
            subtitle:
                'Maintain ${widget.title.toLowerCase()} used across CRM forms.',
            section: 'Masters',
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _name,
                          decoration: InputDecoration(
                            labelText: widget.fieldLabel,
                          ),
                        ),
                      ),
                      if (widget.percentage) ...[
                        const SizedBox(width: 14),
                        SizedBox(
                          width: 180,
                          child: TextField(
                            controller: _percentage,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Commission %',
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      FilledButton.icon(
                        onPressed: widget.api.readOnly ? null : _save,
                        icon: const Icon(Icons.save_rounded),
                        label: const Text('Save'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: _clear,
                        child: const Text('Clear'),
                      ),
                      if (_selectedId != null) ...[
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: widget.api.readOnly ? null : _delete,
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('Delete'),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 18),
                  _PhaseTable(
                    columns: [
                      '#',
                      widget.fieldLabel,
                      if (widget.percentage) 'Comm %',
                    ],
                    rows: [
                      for (var index = 0; index < rows.length; index++)
                        [
                          '${((_page - 1) * _pageSize) + index + 1}',
                          rows[index]['name']?.toString() ?? '',
                          if (widget.percentage)
                            rows[index]['percentage']?.toString() ?? '0',
                        ],
                    ],
                    onSelect: (index) => _select(rows[index]),
                    loading: snapshot.connectionState != ConnectionState.done,
                  ),
                  if (result != null)
                    _PaginationBar(
                      page: result.page,
                      pages: result.pages,
                      total: result.total,
                      pageSize: _pageSize,
                      visibleCount: result.rows.length,
                      onChanged: _changePage,
                      onPageSizeChanged: (size) => setState(() {
                        _pageSize = size;
                        _page = 1;
                        _request = _load();
                      }),
                    ),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );
}

class ProjectsMasterPage extends StatefulWidget {
  const ProjectsMasterPage({
    super.key,
    required this.api,
    required this.onManage,
  });
  final ApiClient api;
  final Future<void> Function(Map<String, dynamic>? project) onManage;

  @override
  State<ProjectsMasterPage> createState() => _ProjectsMasterPageState();
}

class _ProjectsMasterPageState extends State<ProjectsMasterPage> {
  int _pageSize = 20;
  int _page = 1;
  late Future<ApiPage> _request = _load();
  int? _selected;

  Future<ApiPage> _load({bool forceRefresh = false}) => widget.api.listPage(
    'projects',
    page: _page,
    limit: _pageSize,
    forceRefresh: forceRefresh,
  );

  void _changePage(int value) => setState(() {
    _page = value;
    _selected = null;
    _request = _load();
  });

  Future<void> _manage(Map<String, dynamic>? project) async {
    await widget.onManage(project);
    if (mounted) {
      setState(() {
        _selected = null;
        _page = 1;
        _request = _load(forceRefresh: true);
      });
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<ApiPage>(
    future: _request,
    builder: (context, snapshot) {
      final result = snapshot.data;
      final rows = result?.rows ?? const <Map<String, dynamic>>[];
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const PhasePageHeader(
            title: 'List of Projects',
            subtitle:
                'Project master list with the same operational columns as the existing CRM.',
            section: 'Masters',
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _PhaseTable(
                    columns: const [
                      '#',
                      'Project Name',
                      'Location',
                      'Project Type',
                      'Total Units',
                      'Rate / Unit',
                    ],
                    rows: [
                      for (var index = 0; index < rows.length; index++)
                        [
                          '${((_page - 1) * _pageSize) + index + 1}',
                          rows[index]['name']?.toString() ?? '',
                          rows[index]['location']?.toString() ?? '',
                          rows[index]['type']?.toString() ?? '',
                          rows[index]['totalPlots']?.toString() ??
                              rows[index]['plots']?.toString() ??
                              '0',
                          rows[index]['rate']?.toString() ?? '0',
                        ],
                    ],
                    selectedIndex: _selected,
                    onSelect: (index) => setState(() => _selected = index),
                    loading: snapshot.connectionState != ConnectionState.done,
                  ),
                  if (result != null)
                    _PaginationBar(
                      page: result.page,
                      pages: result.pages,
                      total: result.total,
                      pageSize: _pageSize,
                      visibleCount: result.rows.length,
                      onChanged: _changePage,
                      onPageSizeChanged: (size) => setState(() {
                        _pageSize = size;
                        _page = 1;
                        _request = _load();
                      }),
                    ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      FilledButton.icon(
                        onPressed: widget.api.readOnly
                            ? null
                            : () => _manage(null),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add Project'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: widget.api.readOnly || _selected == null
                            ? null
                            : () => _manage(rows[_selected!]),
                        icon: const Icon(Icons.edit_rounded),
                        label: const Text('Edit Project'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );
}

class VacancyPage extends StatefulWidget {
  const VacancyPage({super.key, required this.api});
  final ApiClient api;

  @override
  State<VacancyPage> createState() => _VacancyPageState();
}

class _VacancyPageState extends State<VacancyPage> {
  int _pageSize = 20;
  List<Map<String, dynamic>> _projects = [];
  List<Map<String, dynamic>> _plots = [];
  List<String> _sizes = [];
  String? _projectId;
  String? _size;
  String? _status;
  bool _loading = true;
  int _page = 1;
  int _pages = 1;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _load(loadProjects: true);
  }

  Future<void> _load({
    bool loadProjects = false,
    bool forceRefresh = false,
  }) async {
    if (mounted) setState(() => _loading = true);
    try {
      if (loadProjects) {
        _projects = await widget.api.list(
          'projects',
          limit: 200,
          forceRefresh: forceRefresh,
        );
        _projectId = _projects.isEmpty ? null : '${_projects.first['id']}';
      }
      if (_projectId == null) {
        _plots = [];
        _sizes = [];
        _pages = 1;
        _total = 0;
      } else {
        final result = await widget.api.listPage(
          'plots',
          page: _page,
          limit: _pageSize,
          filters: {
            'projectId': _projectId!,
            'size': ?_size,
            'status': ?_status,
          },
          forceRefresh: forceRefresh,
        );
        _plots = result.rows;
        _page = result.page;
        _pages = result.pages;
        _total = result.total;
        final facets = result.metadata['facets'];
        _sizes = facets is Map && facets['sizes'] is List
            ? (facets['sizes'] as List).map((value) => '$value').toList()
            : <String>[];
      }
    } catch (error) {
      if (mounted) _message(context, error.toString(), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _changePage(int value) {
    _page = value;
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const PhasePageHeader(
          title: 'Show Vacancy',
          subtitle:
              'Filter project units by project, plot size and current status.',
          section: 'Masters',
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    SizedBox(
                      width: 300,
                      child: DropdownButtonFormField<String>(
                        initialValue: _projectId,
                        decoration: const InputDecoration(
                          labelText: 'Select Project',
                        ),
                        items: _projects
                            .map(
                              (project) => DropdownMenuItem(
                                value: '${project['id']}',
                                child: Text(project['name']?.toString() ?? ''),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            _projectId = value;
                            _size = null;
                            _page = 1;
                          });
                          _load(forceRefresh: true);
                        },
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: DropdownButtonFormField<String?>(
                        initialValue: _size,
                        decoration: InputDecoration(
                          labelText: 'Select Size (${_sizes.length})',
                        ),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('All sizes'),
                          ),
                          ..._sizes.map(
                            (size) => DropdownMenuItem<String?>(
                              value: size,
                              child: Text(size),
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _size = value;
                            _page = 1;
                          });
                          _load();
                        },
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: DropdownButtonFormField<String?>(
                        initialValue: _status,
                        decoration: const InputDecoration(labelText: 'Status'),
                        items: const [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text('All'),
                          ),
                          DropdownMenuItem(
                            value: 'available',
                            child: Text('Available'),
                          ),
                          DropdownMenuItem(value: 'hold', child: Text('Hold')),
                          DropdownMenuItem(
                            value: 'booked',
                            child: Text('Allotted'),
                          ),
                          DropdownMenuItem(value: 'sold', child: Text('Sold')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _status = value;
                            _page = 1;
                          });
                          _load();
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _PhaseTable(
                  columns: const [
                    '#',
                    'Unit',
                    'Size',
                    'Status',
                    'Holder ID',
                    'Holder Name',
                    'Price',
                    'Amt. Paid',
                  ],
                  rows: [
                    for (var index = 0; index < _plots.length; index++)
                      [
                        '${((_page - 1) * _pageSize) + index + 1}',
                        _plots[index]['number']?.toString() ?? '',
                        _plots[index]['size']?.toString() ?? '',
                        _plots[index]['status']?.toString() ?? '',
                        _plots[index]['customerId']?.toString() ?? '',
                        _plots[index]['customerName']?.toString() ?? '',
                        _plots[index]['value']?.toString() ?? '0',
                        _plots[index]['paidAmount']?.toString() ?? '0',
                      ],
                  ],
                  onSelect: (_) {},
                  loading: _loading,
                ),
                if (!_loading)
                  _PaginationBar(
                    page: _page,
                    pages: _pages,
                    total: _total,
                    pageSize: _pageSize,
                    visibleCount: _plots.length,
                    loading: _loading,
                    onChanged: _changePage,
                    onPageSizeChanged: (size) {
                      setState(() {
                        _pageSize = size;
                        _page = 1;
                      });
                      _load();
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

class _PhaseTable extends StatelessWidget {
  const _PhaseTable({
    required this.columns,
    required this.rows,
    required this.onSelect,
    this.loading = false,
    this.selectedIndex,
  });
  final List<String> columns;
  final List<List<String>> rows;
  final ValueChanged<int> onSelect;
  final bool loading;
  final int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    if (loading) return const CrmTableSkeleton(rows: 6);
    if (rows.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(28),
        child: Text('No records found.', style: TextStyle(color: _muted)),
      );
    }
    return CrmScrollableTable(
      maxHeight: (MediaQuery.sizeOf(context).height - 300).clamp(320.0, 680.0),
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(const Color(0xFFF2F4F7)),
        headingRowHeight: 40,
        dataRowMinHeight: 36,
        dataRowMaxHeight: 48,
        horizontalMargin: 10,
        columnSpacing: 16,
        columns: columns
            .map((column) => DataColumn(label: Text(column.toUpperCase())))
            .toList(),
        rows: [
          for (var index = 0; index < rows.length; index++)
            DataRow(
              selected: selectedIndex == index,
              onSelectChanged: (_) => onSelect(index),
              cells: rows[index]
                  .map((value) => DataCell(Text(value)))
                  .toList(),
            ),
        ],
      ),
    );
  }
}

class _PaginationBar extends StatelessWidget {
  const _PaginationBar({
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

class _PhaseBadge extends StatelessWidget {
  const _PhaseBadge(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
    decoration: BoxDecoration(
      color: const Color(0xFFEFF6FF),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: Color(0xFF175CD3),
        fontSize: 11,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

class _PhaseLoading extends StatelessWidget {
  const _PhaseLoading({required this.cards});
  final int cards;

  @override
  Widget build(BuildContext context) => CrmShimmer(
    child: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const CrmSkeletonBlock(height: 56, radius: 8),
        const SizedBox(height: 20),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            for (var index = 0; index < cards; index++)
              const SizedBox(
                width: 270,
                height: 130,
                child: CrmSkeletonBlock(height: 130, radius: 8),
              ),
          ],
        ),
      ],
    ),
  );
}

class _PhaseError extends StatelessWidget {
  const _PhaseError({required this.error, required this.onRetry});
  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.cloud_off_rounded, size: 44, color: _muted),
        const SizedBox(height: 12),
        Text('$error'),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Retry'),
        ),
      ],
    ),
  );
}
