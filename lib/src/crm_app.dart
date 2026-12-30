import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'api_client.dart';
import 'forms/form_schema.dart';
import 'forms/legacy_form_catalog.dart';
import 'pages/agent_pages.dart';
import 'pages/agent_portal_pages.dart';
import 'pages/phase_one_pages.dart';
import 'pages/report_pages.dart';
import 'sample_data.dart' as sample;
import 'state/crm_state.dart';
import 'widgets/crm_brand_logo.dart';
import 'widgets/crm_lookup_field.dart';
import 'widgets/crm_scrollable_table.dart';
import 'widgets/crm_shimmer.dart';

const _navy = Color(0xFF10223D);
const _navyLight = Color(0xFF193455);
const _gold = Color(0xFFD9A441);
const _canvas = Color(0xFFF4F6F9);
const _legacySidebar = Color(0xFF343A40);
const _legacyActive = Color(0xFF007BFF);
const _ink = Color(0xFF101828);
const _muted = Color(0xFF475467);
const _line = Color(0xFFE4E7EC);

class ShreeShankhnadCrm extends StatelessWidget {
  const ShreeShankhnadCrm({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => CrmState(),
    child: const _CrmRoot(),
  );
}

class _CrmRoot extends StatelessWidget {
  const _CrmRoot();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CrmState>();
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _legacyActive,
      primary: _legacyActive,
      secondary: _gold,
      surface: Colors.white,
      brightness: Brightness.light,
    );
    return MaterialApp(
      title: 'Shree Shankhnad CRM',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const CrmScrollBehavior(),
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: _canvas,
        scrollbarTheme: ScrollbarThemeData(
          interactive: true,
          thickness: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.dragged)
                ? 11
                : 9,
          ),
          radius: const Radius.circular(6),
          thumbColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.dragged)
                ? const Color(0xFF475467)
                : const Color(0xFF98A2B3),
          ),
          trackColor: WidgetStateProperty.all(const Color(0xFFEAECF0)),
          trackBorderColor: WidgetStateProperty.all(Colors.transparent),
        ),
        fontFamily: 'Roboto',
        fontFamilyFallback: const [
          'Roboto',
          'Segoe UI',
          'Helvetica Neue',
          'Arial',
          'sans-serif',
        ],
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            color: _ink,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
          headlineSmall: TextStyle(
            color: _ink,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
          titleLarge: TextStyle(color: _ink, fontWeight: FontWeight.w700),
          titleMedium: TextStyle(color: _ink, fontWeight: FontWeight.w600),
          bodyLarge: TextStyle(
            color: _ink,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          bodyMedium: TextStyle(
            color: _muted,
            fontSize: 13.5,
            fontWeight: FontWeight.w400,
          ),
        ),
        cardTheme: const CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
            side: BorderSide(color: _line),
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
            borderSide: BorderSide(color: _line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
            borderSide: BorderSide(color: _line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
            borderSide: BorderSide(color: _legacyActive, width: 1.5),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: _legacyActive,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
      home: state.restoring
          ? const _SessionRestoreScreen()
          : state.restoreError != null && state.user == null
          ? _SessionRestoreErrorScreen(
              message: state.restoreError!,
              onRetry: state.retryRestore,
              onSignInAgain: state.logout,
            )
          : state.user == null
          ? LoginPage(api: state.api, onSignedIn: state.completeLogin)
          : CrmShell(api: state.api, user: state.user!, onLogout: state.logout),
    );
  }
}

class _SessionRestoreScreen extends StatelessWidget {
  const _SessionRestoreScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: SizedBox(
            width: 360,
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CrmBrandLogo(size: 64, borderWidth: 2),
                    SizedBox(height: 18),
                    CrmShimmer(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CrmSkeletonBlock(width: 180, height: 22, radius: 6),
                          SizedBox(height: 10),
                          CrmSkeletonBlock(width: 260, height: 14, radius: 4),
                          SizedBox(height: 20),
                          CrmSkeletonBlock(height: 44, radius: 6),
                          SizedBox(height: 12),
                          CrmSkeletonBlock(height: 44, radius: 6),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SessionRestoreErrorScreen extends StatelessWidget {
  const _SessionRestoreErrorScreen({
    required this.message,
    required this.onRetry,
    required this.onSignInAgain,
  });

  final String message;
  final Future<void> Function() onRetry;
  final VoidCallback onSignInAgain;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_outlined, size: 40, color: _muted),
                  const SizedBox(height: 12),
                  Text(
                    'Unable to resume session',
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton(
                        onPressed: onSignInAgain,
                        child: const Text('Sign in again'),
                      ),
                      const SizedBox(width: 12),
                      FilledButton(
                        onPressed: onRetry,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.api, required this.onSignedIn});
  final ApiClient api;
  final ValueChanged<Map<String, dynamic>> onSignedIn;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _obscure = true;
  String? _error;

  Future<void> _login() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final response = await widget.api.login(
        _email.text.trim(),
        _password.text,
      );
      widget.onSignedIn({
        ...Map<String, dynamic>.from(response['user'] as Map),
        'readOnly': widget.api.readOnly,
      });
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is ApiException
              ? error.message
              : 'Could not connect to the CRM API. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          if (MediaQuery.sizeOf(context).width >= 900)
            Expanded(
              flex: 11,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [_navy, Color(0xFF071526)],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -160,
                      top: -160,
                      child: _Glow(
                        size: 520,
                        color: _gold.withValues(alpha: .12),
                      ),
                    ),
                    Positioned(
                      left: -120,
                      bottom: -180,
                      child: _Glow(
                        size: 470,
                        color: Colors.white.withValues(alpha: .05),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(56),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _BrandMark(light: true),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: _gold.withValues(alpha: .14),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: _gold.withValues(alpha: .35),
                              ),
                            ),
                            child: const Text(
                              'REAL ESTATE OPERATIONS, UNIFIED',
                              style: TextStyle(
                                color: Color(0xFFFFD985),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.3,
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          const Text(
                            'One workspace for every\nplot, person and payment.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 42,
                              height: 1.12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1.4,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'Track inventory, manage agent networks, collect instalments, calculate commissions and export audited reports.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: .68),
                              fontSize: 16,
                              height: 1.6,
                            ),
                            maxLines: 3,
                          ),
                          const SizedBox(height: 38),
                          const Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              _FeaturePill(
                                icon: Icons.apartment_rounded,
                                label: 'Project inventory',
                              ),
                              _FeaturePill(
                                icon: Icons.account_tree_rounded,
                                label: 'Agent hierarchy',
                              ),
                              _FeaturePill(
                                icon: Icons.receipt_long_rounded,
                                label: 'Finance & reports',
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            'Secure role-based access • Audit trail • PDF & CSV exports',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: .45),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            flex: 9,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (MediaQuery.sizeOf(context).width < 900) ...[
                        const _BrandMark(),
                        const SizedBox(height: 50),
                      ],
                      Text(
                        'Welcome back',
                        style: Theme.of(
                          context,
                        ).textTheme.headlineLarge?.copyWith(fontSize: 34),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Sign in with your assigned role to continue.',
                      ),
                      const SizedBox(height: 32),
                      const Text(
                        'User ID or email',
                        style: TextStyle(
                          color: _ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.mail_outline_rounded),
                          hintText: 'Enter your assigned login',
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Password',
                        style: TextStyle(
                          color: _ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _password,
                        obscureText: _obscure,
                        onSubmitted: (_) => _login(),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          hintText: 'Enter your password',
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 14),
                        Text(
                          _error!,
                          style: const TextStyle(
                            color: Color(0xFFB42318),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: _busy ? null : _login,
                        child: _busy
                            ? const _Shimmer(
                                child: _ShimmerBox(
                                  width: 110,
                                  height: 14,
                                  radius: 7,
                                ),
                              )
                            : const Text('Sign in securely'),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Use the same credentials assigned in the existing CRM.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: _muted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .07),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Colors.white.withValues(alpha: .08)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: _gold, size: 18),
        const SizedBox(width: 9),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({this.light = false});
  final bool light;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const CrmBrandLogo(size: 46),
      const SizedBox(width: 12),
      Flexible(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SHREE SHANKHNAD',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: light ? Colors.white : _navy,
                fontWeight: FontWeight.w900,
                letterSpacing: .7,
              ),
            ),
            Text(
              'REAL ESTATE CRM',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: light ? Colors.white54 : _muted,
                fontSize: 10,
                letterSpacing: 1.4,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _NavItem {
  const _NavItem(this.label, this.icon, {this.section, String? route})
    : route = route ?? label;
  final String label;
  final IconData icon;
  final String? section;
  final String route;
}

const _navigation = [
  _NavItem('Dashboard', Icons.grid_view_rounded, section: 'MAIN'),
  _NavItem(
    'Change Password',
    Icons.password_rounded,
    section: 'SETTINGS',
    route: 'Security',
  ),
  _NavItem(
    'Admin Users',
    Icons.manage_accounts_rounded,
    section: 'SETTINGS',
    route: 'Admin Users',
  ),
  _NavItem(
    'User Rights',
    Icons.admin_panel_settings_rounded,
    section: 'SETTINGS',
    route: 'User Rights',
  ),
  _NavItem(
    'Send Balance to User',
    Icons.account_balance_wallet_rounded,
    section: 'SETTINGS',
    route: 'Balance Allocation',
  ),
  _NavItem('Payment Options', Icons.payments_rounded, section: 'MASTERS'),
  _NavItem('Measurement Units', Icons.straighten_rounded, section: 'MASTERS'),
  _NavItem('Project Types', Icons.category_rounded, section: 'MASTERS'),
  _NavItem('Projects', Icons.apartment_rounded, section: 'MASTERS'),
  _NavItem('Ranks', Icons.military_tech_rounded, section: 'MASTERS'),
  _NavItem('Expense Heads', Icons.receipt_long_rounded, section: 'MASTERS'),
  _NavItem(
    'Show Vacancy',
    Icons.grid_4x4_rounded,
    section: 'MASTERS',
    route: 'Plot Inventory',
  ),
  _NavItem(
    'Manage Agents',
    Icons.badge_rounded,
    section: 'AGENTS',
    route: 'Agents & Teams',
  ),
  _NavItem(
    'Manage Customers',
    Icons.people_alt_rounded,
    section: 'AGENTS',
    route: 'Customers',
  ),
  _NavItem(
    'New Booking',
    Icons.assignment_add,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'Advance Payment',
    Icons.payments_outlined,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'Pay Installments',
    Icons.receipt_rounded,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'Pending Withdrawals',
    Icons.currency_rupee_rounded,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'Expense Vouchers',
    Icons.request_quote_rounded,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'Mobile Update Request',
    Icons.phone_android_rounded,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'Plot Hold Requests',
    Icons.pause_circle_rounded,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'Add Dev. Receipts',
    Icons.construction_rounded,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'Send & Approve Funds',
    Icons.send_rounded,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'Submit Office Cash',
    Icons.business_center_rounded,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'File Charges',
    Icons.folder_copy_rounded,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'Final Sales',
    Icons.verified_rounded,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'Cash Received',
    Icons.price_check_rounded,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'Income Entry',
    Icons.savings_rounded,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'Block to Sold',
    Icons.lock_open_rounded,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'Edit Receipt',
    Icons.edit_note_rounded,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'Change Plot No',
    Icons.swap_horiz_rounded,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'Merge Bookings',
    Icons.merge_rounded,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'Manage Dev. Receipt',
    Icons.manage_search_rounded,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'Add Maint. Receipt',
    Icons.home_repair_service_rounded,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'Name Transfer Req.',
    Icons.person_add_alt_1_rounded,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'Manage Transfer Req.',
    Icons.how_to_reg_rounded,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'Pending Amounts',
    Icons.schedule_rounded,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'Pay Balance TDS',
    Icons.percent_rounded,
    section: 'TRANSACTIONS',
    route: 'Transaction',
  ),
  _NavItem(
    'Agent List',
    Icons.groups_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'Print Receipt',
    Icons.print_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'Print Allotment',
    Icons.description_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'Balance Transactions',
    Icons.account_balance_wallet_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'Daily Report',
    Icons.today_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'Fund Requests',
    Icons.send_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'Collection Report',
    Icons.analytics_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'Plot Business',
    Icons.query_stats_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'Print Dev. Receipts',
    Icons.construction_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'Pending Balances',
    Icons.pending_actions_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'KYC List',
    Icons.fact_check_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'Cash Submitted',
    Icons.business_center_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'File Charges Report',
    Icons.folder_copy_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'Commission Statement',
    Icons.workspace_premium_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'Cash Received Report',
    Icons.price_check_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'Income Entry Report',
    Icons.savings_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'Customer Report',
    Icons.people_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'Check Rewards',
    Icons.emoji_events_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'Dues Customer List',
    Icons.warning_amber_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'Print Maint. Receipt',
    Icons.home_repair_service_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'Balance Use Report',
    Icons.account_balance_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'Pending Amount Report',
    Icons.schedule_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'Withdrawals',
    Icons.currency_rupee_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'Project wise Dues',
    Icons.domain_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
  _NavItem(
    'TDS Payment Report',
    Icons.summarize_rounded,
    section: 'REPORTS',
    route: 'Report',
  ),
];

List<_NavItem> _navigationForRole(String role) {
  if (role == 'admin' || role == 'super_admin') return _navigation;
  if (role == 'staff' || role == 'manager') {
    const restricted = {'Admin Users', 'User Rights'};
    return _navigation
        .where((item) => !restricted.contains(item.label))
        .toList();
  }
  if (role == 'finance') {
    const allowedRoutes = {
      'Dashboard',
      'Customers',
      'Transaction',
      'Bookings',
      'Payments',
      'Expenses',
      'Cash & Funds',
      'Withdrawals & TDS',
      'Report',
      'Reports',
      'Security',
    };
    return _navigation
        .where((item) => allowedRoutes.contains(item.route))
        .toList();
  }
  if (role == 'sales_manager') {
    const blockedRoutes = {'Access Control', 'Cash & Funds'};
    return _navigation
        .where((item) => !blockedRoutes.contains(item.route))
        .toList();
  }
  if (role == 'agent') {
    return const [
      _NavItem(
        'Dashboard',
        Icons.dashboard_rounded,
        section: 'MAIN',
        route: 'Agent Dashboard',
      ),
      _NavItem(
        'Plot Check Availability',
        Icons.grid_view_rounded,
        section: 'MAIN',
        route: 'Agent Plot Booking',
      ),
      _NavItem(
        'Due Instalments',
        Icons.event_busy_rounded,
        section: 'ASSOCIATE DETAILS',
        route: 'Agent Dues',
      ),
      _NavItem(
        'Business Details',
        Icons.business_center_rounded,
        section: 'ASSOCIATE DETAILS',
        route: 'Agent Business',
      ),
      _NavItem(
        'Commission View',
        Icons.workspace_premium_rounded,
        section: 'ASSOCIATE DETAILS',
        route: 'Agent Commission',
      ),
      _NavItem(
        'Wallet Fund Transfer',
        Icons.account_balance_wallet_rounded,
        section: 'ASSOCIATE DETAILS',
        route: 'Agent Wallet',
      ),
      _NavItem(
        'View Profile',
        Icons.person_rounded,
        section: 'ASSOCIATE DETAILS',
        route: 'Agent Profile',
      ),
      _NavItem(
        'Bank Details',
        Icons.account_balance_rounded,
        section: 'ASSOCIATE DETAILS',
        route: 'Agent Bank',
      ),
      _NavItem(
        'Change Password',
        Icons.password_rounded,
        section: 'ASSOCIATE DETAILS',
        route: 'Security',
      ),
      _NavItem(
        'Fund Request Details',
        Icons.request_quote_rounded,
        section: 'ASSOCIATE DETAILS',
        route: 'Agent Fund Requests',
      ),
      _NavItem(
        'Update Mobile No.',
        Icons.phone_android_rounded,
        section: 'ASSOCIATE DETAILS',
        route: 'Agent Mobile',
      ),
      _NavItem(
        'Circular Reward',
        Icons.card_giftcard_rounded,
        section: 'ASSOCIATE DETAILS',
        route: 'Agent Rewards',
      ),
      _NavItem(
        'Print ID Card',
        Icons.badge_rounded,
        section: 'ASSOCIATE DETAILS',
        route: 'Agent ID Card',
      ),
      _NavItem(
        'My Directs',
        Icons.call_split_rounded,
        section: 'MY DOWNLINE',
        route: 'Agent Direct',
      ),
      _NavItem(
        'My Team',
        Icons.groups_rounded,
        section: 'MY DOWNLINE',
        route: 'Agent Team',
      ),
      _NavItem(
        'Team Tree',
        Icons.account_tree_rounded,
        section: 'MY DOWNLINE',
        route: 'Agent Tree',
      ),
    ];
  }
  const customerLabels = {
    'Dashboard',
    'Change Password',
    'Print Receipt',
    'Print Allotment',
    'Dues Customer List',
  };
  return _navigation
      .where((item) => customerLabels.contains(item.label))
      .toList();
}

String _legacyRoute(String name, String section) {
  if (section.toUpperCase().contains('TRANSACTION')) return 'Transaction';
  if (section.toUpperCase().contains('REPORT')) return 'Report';
  const routes = {
    'Dashboard': 'Dashboard',
    'Change Password': 'Security',
    'Admin Users': 'Admin Users',
    'User Rights': 'User Rights',
    'Send Balance to User': 'Balance Allocation',
    'User Balance Allocation': 'Balance Allocation',
    'Payment Options': 'Payment Options',
    'Measurement Units': 'Measurement Units',
    'Project Types': 'Project Types',
    'Projects': 'Projects',
    'Manage Projects': 'Projects',
    'Ranks': 'Ranks',
    'Expense Heads': 'Expense Heads',
    'Show Vacancy': 'Plot Inventory',
    'Manage Agents': 'Agents & Teams',
    'Direct Downline': 'Agents & Teams',
    'Team List View': 'Agents & Teams',
    'Team Tree View': 'Agents & Teams',
    'Manage Customers': 'Customers',
  };
  final direct = routes[name];
  if (direct != null) return direct;
  final normalized = section.toUpperCase();
  if (normalized.contains('REPORT')) return 'Report';
  if (normalized.contains('MASTER')) return 'Inventory';
  if (normalized.contains('AGENT')) return 'People';
  if (normalized.contains('TRANSACTION')) return 'Transaction';
  if (normalized.contains('SETTING')) return 'Access Control';
  return 'Dashboard';
}

IconData _legacyIcon(String name, String route) {
  for (final item in _navigation) {
    if (item.label == name) return item.icon;
  }
  return switch (route) {
    'Projects' || 'Inventory' => Icons.apartment_rounded,
    'Plot Inventory' => Icons.grid_4x4_rounded,
    'Agents & Teams' || 'People' => Icons.groups_rounded,
    'Customers' => Icons.people_alt_rounded,
    'Bookings' || 'Sales' => Icons.assignment_rounded,
    'Payments' => Icons.receipt_rounded,
    'Expenses' => Icons.request_quote_rounded,
    'Reports' => Icons.analytics_rounded,
    'Security' => Icons.password_rounded,
    'Access Control' => Icons.admin_panel_settings_rounded,
    _ => Icons.circle_outlined,
  };
}

List<_NavItem> _navigationFromApi(Object? raw, {String? role}) {
  final rows = raw is List
      ? raw.whereType<Map>().map(Map<String, dynamic>.from).toList()
      : <Map<String, dynamic>>[];
  if (rows.isEmpty) return const [];
  final parents = <String, String>{
    for (final row in rows)
      if ('${row['parentId'] ?? '0'}' == '0')
        '${row['id']}': row['name']?.toString() ?? '',
  };
  final items = <_NavItem>[];
  for (final row in rows) {
    final name = row['name']?.toString().trim() ?? '';
    if (name.isEmpty || name.toLowerCase() == 'sign out') continue;
    if (const {
      'Direct Downline',
      'Team List View',
      'Team Tree View',
    }.contains(name)) {
      continue;
    }
    final parentId = '${row['parentId'] ?? '0'}';
    if (parentId == '0' && name.toLowerCase() != 'dashboard') continue;
    final section = parentId == '0' ? 'MAIN' : (parents[parentId] ?? 'MENU');
    final route = _legacyRoute(name, section);
    items.add(
      _NavItem(
        name,
        _legacyIcon(name, route),
        section: section.toUpperCase(),
        route: route,
      ),
    );
  }
  if (const {'admin', 'super_admin', 'manager', 'finance'}.contains(role)) {
    for (final item in const [
      _NavItem(
        'Income Entry',
        Icons.savings_rounded,
        section: 'TRANSACTIONS',
        route: 'Transaction',
      ),
      _NavItem(
        'Income Entry Report',
        Icons.savings_rounded,
        section: 'REPORTS',
        route: 'Report',
      ),
    ]) {
      if (!items.any((existing) => existing.label == item.label)) {
        items.add(item);
      }
    }
  }
  return items;
}

class CrmShell extends StatefulWidget {
  const CrmShell({
    super.key,
    required this.api,
    required this.user,
    required this.onLogout,
  });
  final ApiClient api;
  final Map<String, dynamic> user;
  final VoidCallback onLogout;
  @override
  State<CrmShell> createState() => _CrmShellState();
}

class _CrmShellState extends State<CrmShell> {
  int _selected = 0;
  List<_NavItem>? _serverNavigation;
  bool _agentSidebarCollapsed = false;

  @override
  void initState() {
    super.initState();
    _loadNavigation();
  }

  Future<void> _loadNavigation() async {
    if (widget.user['role']?.toString() == 'agent') return;
    try {
      final response = await widget.api.get('navigation');
      final navigation = _navigationFromApi(
        response['data'],
        role: widget.user['role']?.toString(),
      );
      if (!mounted || navigation.isEmpty) return;
      setState(() {
        _serverNavigation = navigation;
        _selected = 0;
      });
    } catch (_) {
      // Keep the role-based fallback when the legacy menu endpoint is offline.
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 980;
    final agentPortal = widget.user['role']?.toString() == 'agent';
    final navigation =
        _serverNavigation ??
        _navigationForRole(widget.user['role']?.toString() ?? 'agent');
    final sidebarWidth = agentPortal
        ? (_agentSidebarCollapsed && !compact ? 76.0 : 286.0)
        : 250.0;
    return Scaffold(
      backgroundColor: agentPortal
          ? const Color(0xFFF4F6F9)
          : Theme.of(context).scaffoldBackgroundColor,
      drawer: compact
          ? Drawer(
              width: sidebarWidth,
              child: _SideNav(
                selected: _selected,
                onSelected: _select,
                onLogout: widget.onLogout,
                user: widget.user,
                navigation: navigation,
                collapsed: false,
              ),
            )
          : null,
      body: SizedBox.expand(
        child: Row(
          children: [
            if (!compact)
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: sidebarWidth,
                child: _SideNav(
                  selected: _selected,
                  onSelected: _select,
                  onLogout: widget.onLogout,
                  user: widget.user,
                  navigation: navigation,
                  collapsed: agentPortal && _agentSidebarCollapsed,
                ),
              ),
            Expanded(
              child: Column(
                children: [
                  if (agentPortal)
                    _AgentLegacyTopBar(
                      showMenu: compact,
                      onToggleSidebar: () => setState(
                        () => _agentSidebarCollapsed = !_agentSidebarCollapsed,
                      ),
                    )
                  else
                    _TopBar(
                      title: navigation[_selected].label,
                      user: widget.user,
                      showMenu: compact,
                    ),
                  Expanded(child: _page(navigation[_selected])),
                  if (agentPortal)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(
                          top: BorderSide(color: Color(0xFFDEE2E6)),
                        ),
                      ),
                      child: const Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text:
                                  'Copyright © 2014-2021 Shree Shankhnad Real Estate (P) Ltd. ',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            TextSpan(text: 'All rights reserved.'),
                          ],
                        ),
                        style: TextStyle(
                          color: Color(0xFF6C757D),
                          fontSize: 13,
                        ),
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

  void _select(int index) {
    setState(() => _selected = index);
    if (Scaffold.maybeOf(context)?.isDrawerOpen ?? false) {
      Navigator.pop(context);
    }
  }

  Widget _page(_NavItem item) => switch (item.route) {
    'Dashboard' => PhaseOneDashboardPage(api: widget.api, user: widget.user),
    'Agent Dashboard' => AgentPortalDashboardPage(
      api: widget.api,
      user: widget.user,
    ),
    'Agent Plot Booking' => AgentPlotBookingPage(
      api: widget.api,
      agentId: '${widget.user['agentId'] ?? ''}',
    ),
    'Agent Dues' => AgentPortalDetailPage(
      api: widget.api,
      section: AgentPortalSection.dues,
    ),
    'Agent Business' => AgentPortalDetailPage(
      api: widget.api,
      section: AgentPortalSection.business,
    ),
    'Agent Commission' => AgentPortalDetailPage(
      api: widget.api,
      section: AgentPortalSection.commissions,
    ),
    'Agent Fund Requests' => AgentPortalDetailPage(
      api: widget.api,
      section: AgentPortalSection.fundRequests,
    ),
    'Agent Rewards' => AgentPortalDetailPage(
      api: widget.api,
      section: AgentPortalSection.rewards,
    ),
    'Agent Wallet' => AgentRequestPage(
      api: widget.api,
      type: AgentRequestType.walletTransfer,
    ),
    'Agent Mobile' => AgentRequestPage(
      api: widget.api,
      type: AgentRequestType.mobileUpdate,
    ),
    'Agent Profile' => AgentProfilePage(
      api: widget.api,
      view: AgentProfileView.profile,
    ),
    'Agent Bank' => AgentProfilePage(
      api: widget.api,
      view: AgentProfileView.bank,
    ),
    'Agent ID Card' => AgentProfilePage(
      api: widget.api,
      view: AgentProfileView.idCard,
    ),
    'Agent Direct' => AgentsWorkspacePage(
      api: widget.api,
      rootAgentId: '${widget.user['agentId'] ?? ''}',
      initialView: 'direct',
      legacyAgent: true,
    ),
    'Agent Team' => AgentsWorkspacePage(
      api: widget.api,
      rootAgentId: '${widget.user['agentId'] ?? ''}',
      initialView: 'teamList',
      legacyAgent: true,
    ),
    'Agent Tree' => AgentsWorkspacePage(
      api: widget.api,
      rootAgentId: '${widget.user['agentId'] ?? ''}',
      initialView: 'teamTree',
      legacyAgent: true,
    ),
    'Security' => ChangePasswordPage(api: widget.api),
    'Admin Users' => AdminUsersPage(api: widget.api),
    'User Rights' => UserRightsPage(api: widget.api),
    'Balance Allocation' => BalanceAllocationPage(api: widget.api),
    'Payment Options' => MasterCrudPage(
      api: widget.api,
      title: 'Payment Options',
      resource: 'paymentOptions',
      fieldLabel: 'Payment Option',
    ),
    'Measurement Units' => MasterCrudPage(
      api: widget.api,
      title: 'Measurement Units',
      resource: 'measureUnits',
      fieldLabel: 'Unit Name',
    ),
    'Project Types' => MasterCrudPage(
      api: widget.api,
      title: 'Project Types',
      resource: 'projectTypes',
      fieldLabel: 'Project Type',
    ),
    'Ranks' => MasterCrudPage(
      api: widget.api,
      title: 'Ranks',
      resource: 'ranks',
      fieldLabel: 'Rank Name',
      percentage: true,
    ),
    'Expense Heads' => MasterCrudPage(
      api: widget.api,
      title: 'Expense Heads',
      resource: 'expenseHeads',
      fieldLabel: 'Expense Name',
    ),
    'Transaction' => TransactionWorkspacePage(
      api: widget.api,
      initialWorkflow: item.label,
    ),
    'Requests & Approvals' => WorkflowCatalogPage(
      api: widget.api,
      group: WorkflowGroup.requests,
    ),
    'Ownership & Closing' => WorkflowCatalogPage(
      api: widget.api,
      group: WorkflowGroup.ownership,
    ),
    'Cash & Funds' => WorkflowCatalogPage(
      api: widget.api,
      group: WorkflowGroup.cash,
    ),
    'Withdrawals & TDS' => WorkflowCatalogPage(
      api: widget.api,
      group: WorkflowGroup.tax,
    ),
    'Inventory' => _WorkspacePage(
      tabs: [
        _WorkspaceTab(
          'Projects',
          Icons.apartment_rounded,
          _page(const _NavItem('Projects', Icons.apartment_rounded)),
        ),
        _WorkspaceTab(
          'Plots & vacancy',
          Icons.grid_4x4_rounded,
          _page(const _NavItem('Plot Inventory', Icons.grid_4x4_rounded)),
        ),
        _WorkspaceTab(
          'Payment options',
          Icons.payments_rounded,
          _masterModule('Payment options', 'paymentOptions', 'Payment option'),
        ),
        _WorkspaceTab(
          'Measurement units',
          Icons.straighten_rounded,
          _masterModule('Measurement units', 'measureUnits', 'Unit name'),
        ),
        _WorkspaceTab(
          'Project types',
          Icons.category_rounded,
          _masterModule('Project types', 'projectTypes', 'Project type'),
        ),
        _WorkspaceTab('Ranks', Icons.military_tech_rounded, _rankModule()),
        _WorkspaceTab(
          'Expense heads',
          Icons.receipt_long_rounded,
          _masterModule('Expense heads', 'expenseHeads', 'Expense name'),
        ),
      ],
    ),
    'People' => _WorkspacePage(
      tabs: [
        _WorkspaceTab(
          'Agents & teams',
          Icons.account_tree_rounded,
          _page(const _NavItem('Agents & Teams', Icons.account_tree_rounded)),
        ),
        _WorkspaceTab(
          'Customers',
          Icons.people_alt_rounded,
          _page(const _NavItem('Customers', Icons.people_alt_rounded)),
        ),
      ],
    ),
    'Sales' => _WorkspacePage(
      tabs: [
        _WorkspaceTab(
          'Bookings',
          Icons.assignment_rounded,
          _page(const _NavItem('Bookings', Icons.assignment_rounded)),
        ),
        _WorkspaceTab(
          'Collections',
          Icons.receipt_rounded,
          _page(const _NavItem('Payments', Icons.receipt_rounded)),
        ),
        _WorkspaceTab(
          'Requests & approvals',
          Icons.approval_rounded,
          WorkflowCatalogPage(api: widget.api, group: WorkflowGroup.requests),
        ),
        _WorkspaceTab(
          'Ownership & closing',
          Icons.real_estate_agent_rounded,
          WorkflowCatalogPage(api: widget.api, group: WorkflowGroup.ownership),
        ),
      ],
    ),
    'Finance' => _WorkspacePage(
      tabs: [
        _WorkspaceTab(
          'Commission & rewards',
          Icons.workspace_premium_rounded,
          _page(const _NavItem('Commissions', Icons.workspace_premium_rounded)),
        ),
        _WorkspaceTab(
          'Expenses',
          Icons.payments_outlined,
          _page(const _NavItem('Expenses', Icons.payments_outlined)),
        ),
        _WorkspaceTab(
          'Cash & funds',
          Icons.account_balance_rounded,
          WorkflowCatalogPage(api: widget.api, group: WorkflowGroup.cash),
        ),
        _WorkspaceTab(
          'Withdrawals & TDS',
          Icons.request_quote_rounded,
          WorkflowCatalogPage(api: widget.api, group: WorkflowGroup.tax),
        ),
      ],
    ),
    'Administration' => _WorkspacePage(
      tabs: [
        _WorkspaceTab(
          'Users & rights',
          Icons.admin_panel_settings_rounded,
          UserRightsPage(api: widget.api),
        ),
        _WorkspaceTab(
          'Security',
          Icons.password_rounded,
          ChangePasswordPage(api: widget.api),
        ),
      ],
    ),
    'Projects' => ProjectsMasterPage(api: widget.api, onManage: _manageProject),
    'Plot Inventory' => VacancyPage(api: widget.api),
    'Agents & Teams' => AgentsWorkspacePage(api: widget.api),
    'Customers' => CustomersDirectoryPage(api: widget.api),
    'Bookings' => ModulePage(
      title: 'Bookings',
      subtitle: 'Create bookings and track plot allotment and payment plans.',
      resource: 'bookings',
      addLabel: 'New booking',
      rows: sample.bookings,
      columns: const {
        'booking': 'Booking no.',
        'customer': 'Customer',
        'project': 'Project',
        'plot': 'Plot',
        'agent': 'Agent',
        'value': 'Plot value',
        'paid': 'Paid',
        'status': 'Status',
      },
      fields: bookingFields,
      api: widget.api,
    ),
    'Payments' => ModulePage(
      title: 'Payments & receipts',
      subtitle:
          'Approve collections, instalments, expenses and cash submissions.',
      resource: 'payments',
      addLabel: 'Record payment',
      rows: sample.payments,
      columns: const {
        'receipt': 'Receipt',
        'date': 'Date',
        'customer': 'Customer',
        'booking': 'Booking',
        'type': 'Type',
        'mode': 'Mode',
        'amount': 'Amount',
        'status': 'Status',
      },
      fields: paymentFields,
      api: widget.api,
    ),
    'Commissions' => LiveCommissionPage(api: widget.api),
    'Expenses' => ModulePage(
      title: 'Expense vouchers',
      subtitle: 'Record expense heads, particulars and voucher amounts.',
      resource: 'expenses',
      addLabel: 'New expense voucher',
      rows: const [],
      columns: const {
        'transactionNo': 'Voucher no.',
        'date': 'Date',
        'head': 'Expense head',
        'particulars': 'Particulars',
        'amount': 'Amount',
        'status': 'Status',
      },
      fields: expenseFields,
      api: widget.api,
    ),
    'Report' => ReportWorkspacePage(api: widget.api, initialReport: item.label),
    'Reports' => ReportsCatalogPage(api: widget.api),
    _ => const AccessControlPage(),
  };

  Future<void> _manageProject(Map<String, dynamic>? project) async {
    final values = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (context) => EntryDialog(
        title: project == null ? 'Add Project' : 'Edit Project',
        fields: projectFields,
        initialValues: project ?? const {},
      ),
    );
    if (values == null || !mounted) return;
    try {
      if (project == null) {
        await widget.api.create('projects', values);
      } else {
        await widget.api.update('projects', '${project['id']}', values);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Project saved successfully.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Widget _masterModule(String title, String resource, String fieldLabel) =>
      ModulePage(
        title: title,
        subtitle: 'Legacy master values used by forms across the CRM.',
        resource: resource,
        addLabel: 'Add $fieldLabel',
        rows: const [],
        columns: const {'id': 'ID', 'name': 'Name', 'status': 'Status'},
        fields: [EntryField('name', fieldLabel, section: 'Master value')],
        api: widget.api,
      );

  Widget _rankModule() => ModulePage(
    title: 'Ranks',
    subtitle: 'Agent hierarchy ranks and their default commission percentage.',
    resource: 'ranks',
    addLabel: 'Add rank',
    rows: const [],
    columns: const {
      'id': 'ID',
      'name': 'Rank',
      'percentage': 'Commission %',
      'status': 'Status',
    },
    fields: const [
      EntryField('name', 'Rank name', section: 'Rank'),
      EntryField(
        'percentage',
        'Commission percentage',
        numeric: true,
        section: 'Rank',
      ),
    ],
    api: widget.api,
  );
}

class _SideNav extends StatefulWidget {
  const _SideNav({
    required this.selected,
    required this.onSelected,
    required this.onLogout,
    required this.user,
    required this.navigation,
    this.collapsed = false,
  });
  final int selected;
  final ValueChanged<int> onSelected;
  final VoidCallback onLogout;
  final Map<String, dynamic> user;
  final List<_NavItem> navigation;
  final bool collapsed;

  @override
  State<_SideNav> createState() => _SideNavState();
}

class _SideNavState extends State<_SideNav> {
  final Set<String> _expanded = {'MAIN'};

  @override
  void initState() {
    super.initState();
    _expandSelected();
  }

  @override
  void didUpdateWidget(covariant _SideNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected ||
        oldWidget.navigation != widget.navigation) {
      _expandSelected();
    }
  }

  void _expandSelected() {
    if (widget.navigation.isEmpty) return;
    final safeIndex = widget.selected.clamp(0, widget.navigation.length - 1);
    _expanded.add(widget.navigation[safeIndex].section ?? 'MAIN');
  }

  IconData _sectionIcon(String section) => switch (section) {
    'SETTINGS' => Icons.settings_rounded,
    'MASTERS' => Icons.storage_rounded,
    'AGENTS' => Icons.person_rounded,
    'TRANSACTIONS' => Icons.swap_horiz_rounded,
    'REPORTS' => Icons.description_rounded,
    'ASSOCIATE DETAILS' => Icons.badge_rounded,
    'MY DOWNLINE' => Icons.account_tree_rounded,
    _ => Icons.menu_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final agentPortal = widget.user['role']?.toString() == 'agent';
    if (agentPortal) return _agentNavigation(context);
    return Container(
      color: _legacySidebar,
      child: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(22, 20, 20, 24),
              child: _BrandMark(light: true),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: _buildSections(context),
              ),
            ),
            Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .06),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: _gold,
                    child: Text(
                      (widget.user['name']?.toString() ?? 'A').substring(0, 1),
                      style: const TextStyle(
                        color: _navy,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.user['name']?.toString() ?? 'Admin',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          _humanize(widget.user['role']?.toString() ?? 'admin'),
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onLogout,
                    tooltip: 'Sign out',
                    icon: const Icon(
                      Icons.logout_rounded,
                      color: Colors.white54,
                      size: 19,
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

  Widget _agentNavigation(BuildContext context) => Container(
    color: const Color(0xFF343A40),
    child: SafeArea(
      child: Column(
        children: [
          Container(
            height: 74,
            padding: EdgeInsets.symmetric(
              horizontal: widget.collapsed ? 14 : 20,
            ),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFF4B545C))),
            ),
            child: Row(
              mainAxisAlignment: widget.collapsed
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                const CrmBrandLogo(size: 44),
                if (!widget.collapsed) ...[
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Shree Shankhnad',
                      style: TextStyle(
                        color: Color(0xFFF2F2F2),
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(8, 16, 8, 12),
              children: [
                ..._buildAgentSections(context),
                const SizedBox(height: 4),
                _agentMenuTile(
                  icon: Icons.logout_rounded,
                  label: 'Signout',
                  onTap: widget.onLogout,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  List<Widget> _buildAgentSections(BuildContext context) {
    final grouped = <String, List<MapEntry<int, _NavItem>>>{};
    for (var index = 0; index < widget.navigation.length; index++) {
      final item = widget.navigation[index];
      grouped
          .putIfAbsent(item.section ?? 'MAIN', () => [])
          .add(MapEntry(index, item));
    }
    final widgets = <Widget>[];
    for (final group in grouped.entries) {
      if (group.key == 'MAIN') {
        widgets.addAll(
          group.value.map(
            (entry) => _agentMenuTile(
              icon: entry.value.icon,
              label: entry.value.label,
              selected: widget.selected == entry.key,
              onTap: () => widget.onSelected(entry.key),
            ),
          ),
        );
        continue;
      }
      final expanded = _expanded.contains(group.key);
      widgets.add(
        _agentMenuTile(
          icon: _sectionIcon(group.key),
          label: _humanize(group.key.toLowerCase()),
          trailing: AnimatedRotation(
            turns: expanded ? .5 : 0,
            duration: const Duration(milliseconds: 160),
            child: const Icon(
              Icons.chevron_left_rounded,
              color: Color(0xFFC2C7D0),
              size: 20,
            ),
          ),
          onTap: () => setState(() {
            expanded ? _expanded.remove(group.key) : _expanded.add(group.key);
          }),
        ),
      );
      if (expanded && !widget.collapsed) {
        widgets.addAll(
          group.value.map(
            (entry) => _agentMenuTile(
              icon: Icons.circle_outlined,
              label: entry.value.label,
              child: true,
              selected: widget.selected == entry.key,
              onTap: () => widget.onSelected(entry.key),
            ),
          ),
        );
      }
    }
    return widgets;
  }

  Widget _agentMenuTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool selected = false,
    bool child = false,
    Widget? trailing,
  }) => Padding(
    padding: EdgeInsets.only(left: child ? 24 : 0, bottom: 3),
    child: Material(
      color: selected ? const Color(0xFF494E53) : Colors.transparent,
      child: Tooltip(
        message: widget.collapsed ? label : '',
        child: ListTile(
          dense: true,
          minLeadingWidth: 26,
          contentPadding: EdgeInsets.symmetric(
            horizontal: widget.collapsed ? 17 : 14,
            vertical: child ? 0 : 4,
          ),
          leading: Icon(
            icon,
            color: const Color(0xFFC2C7D0),
            size: child ? 14 : 21,
          ),
          title: widget.collapsed
              ? null
              : Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFFC2C7D0),
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                  ),
                ),
          trailing: widget.collapsed ? null : trailing,
          onTap: onTap,
        ),
      ),
    ),
  );

  List<Widget> _buildSections(BuildContext context) {
    final grouped = <String, List<MapEntry<int, _NavItem>>>{};
    for (var index = 0; index < widget.navigation.length; index++) {
      final item = widget.navigation[index];
      grouped
          .putIfAbsent(item.section ?? 'MAIN', () => [])
          .add(MapEntry(index, item));
    }
    return [
      for (final group in grouped.entries) ...[
        if (group.key != 'MAIN') _sectionHeader(group.key, group.value),
        if (group.key == 'MAIN' || _expanded.contains(group.key))
          ...group.value.map((entry) => _navTile(context, entry)),
        if (group.key != 'MAIN') const SizedBox(height: 4),
      ],
    ];
  }

  Widget _sectionHeader(String section, List<MapEntry<int, _NavItem>> entries) {
    final expanded = _expanded.contains(section);
    final active = entries.any((entry) => entry.key == widget.selected);
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 4),
      child: Material(
        color: active ? _legacyActive : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
        child: ListTile(
          dense: true,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          leading: Icon(
            _sectionIcon(section),
            size: 20,
            color: active ? Colors.white : Colors.white70,
          ),
          title: Text(
            _humanize(section.toLowerCase()),
            style: TextStyle(
              color: active ? Colors.white : Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          trailing: AnimatedRotation(
            turns: expanded ? .5 : 0,
            duration: const Duration(milliseconds: 180),
            child: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Colors.white60,
              size: 20,
            ),
          ),
          onTap: () => setState(() {
            expanded ? _expanded.remove(section) : _expanded.add(section);
          }),
        ),
      ),
    );
  }

  Widget _navTile(BuildContext context, MapEntry<int, _NavItem> entry) {
    final index = entry.key;
    final item = entry.value;
    final active = widget.selected == index;
    final child = item.section != null && item.section != 'MAIN';
    return Padding(
      padding: EdgeInsets.only(left: child ? 10 : 0, bottom: 4),
      child: Material(
        color: active ? _legacyActive : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
        child: ListTile(
          dense: true,
          minLeadingWidth: 22,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          leading: Icon(
            child ? Icons.circle_outlined : item.icon,
            color: active ? Colors.white : Colors.white54,
            size: child ? 17 : 21,
          ),
          title: Text(
            item.label,
            style: TextStyle(
              color: active ? Colors.white : Colors.white70,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              fontSize: 13,
            ),
          ),
          onTap: () {
            widget.onSelected(index);
            final scaffold = Scaffold.maybeOf(context);
            if (scaffold?.isDrawerOpen ?? false) Navigator.pop(context);
          },
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.user,
    required this.showMenu,
  });
  final String title;
  final Map<String, dynamic> user;
  final bool showMenu;
  @override
  Widget build(BuildContext context) => Container(
    height: 70,
    color: Colors.white,
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: Row(
      children: [
        if (showMenu)
          Builder(
            builder: (context) => IconButton(
              onPressed: () => Scaffold.of(context).openDrawer(),
              icon: const Icon(Icons.menu_rounded),
            ),
          ),
        if (showMenu) const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const Spacer(),
        if (MediaQuery.sizeOf(context).width >= 700) ...[
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 250),
            child: const TextField(
              decoration: InputDecoration(
                isDense: true,
                hintText: 'Search CRM...',
                prefixIcon: Icon(Icons.search_rounded),
                contentPadding: EdgeInsets.symmetric(vertical: 11),
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
        IconButton(
          onPressed: () {},
          tooltip: 'Notifications',
          icon: Badge(child: const Icon(Icons.notifications_none_rounded)),
        ),
        const SizedBox(width: 4),
        CircleAvatar(
          radius: 17,
          backgroundColor: const Color(0xFFE9EDF4),
          child: Text(
            (user['name']?.toString() ?? 'A').substring(0, 1),
            style: const TextStyle(color: _navy, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    ),
  );
}

class _AgentLegacyTopBar extends StatelessWidget {
  const _AgentLegacyTopBar({
    required this.showMenu,
    required this.onToggleSidebar,
  });

  final bool showMenu;
  final VoidCallback onToggleSidebar;

  @override
  Widget build(BuildContext context) => Container(
    height: 64,
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: Color(0xFFDEE2E6))),
    ),
    alignment: Alignment.centerLeft,
    child: Builder(
      builder: (innerContext) => IconButton(
        onPressed: showMenu
            ? () => Scaffold.of(innerContext).openDrawer()
            : onToggleSidebar,
        tooltip: 'Toggle navigation',
        icon: const Icon(
          Icons.menu_rounded,
          color: Color(0xFF6C757D),
          size: 28,
        ),
      ),
    ),
  );
}

class LiveDashboardPage extends StatefulWidget {
  const LiveDashboardPage({super.key, required this.api, required this.user});
  final ApiClient api;
  final Map<String, dynamic> user;

  @override
  State<LiveDashboardPage> createState() => _LiveDashboardPageState();
}

class _LiveDashboardPageState extends State<LiveDashboardPage> {
  late Future<Map<String, dynamic>> _request = widget.api.get('dashboard');

  Future<void> _refresh() async {
    final request = widget.api.get('dashboard', forceRefresh: true);
    setState(() => _request = request);
    try {
      await request;
    } catch (_) {
      // FutureBuilder renders the request error and keeps the retry control visible.
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
    future: _request,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const _DashboardLoading();
      }
      if (snapshot.hasError) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_rounded, size: 44, color: _muted),
                const SizedBox(height: 12),
                Text(snapshot.error.toString(), textAlign: TextAlign.center),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: _refresh,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        );
      }
      final data = Map<String, dynamic>.from(
        snapshot.data?['data'] as Map? ?? const {},
      );
      final metrics = Map<String, dynamic>.from(
        data['metrics'] as Map? ?? const {},
      );
      final recent = (data['recentBookings'] as List? ?? const [])
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row))
          .toList();
      final plotStatus = (data['plotStatus'] as List? ?? const [])
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row))
          .toList();
      final name = widget.user['name']?.toString() ?? 'User';
      return RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            PageHeading(
              title: 'Welcome, $name',
              subtitle:
                  'Live business position from the connected CRM database.',
              action: widget.api.readOnly
                  ? const _StatusBadge(
                      'Production data · read only',
                      color: Color(0xFF175CD3),
                    )
                  : const _StatusBadge(
                      'Production data · live',
                      color: Color(0xFF027A48),
                    ),
            ),
            const SizedBox(height: 22),
            _ResponsiveGrid(
              maxColumns: 4,
              children: [
                MetricCard(
                  label: 'Total collection',
                  value: _formatMoney(metrics['collection']),
                  change: 'Approved receipts',
                  icon: Icons.currency_rupee_rounded,
                  accent: const Color(0xFF027A48),
                ),
                MetricCard(
                  label: 'Bookings',
                  value: '${metrics['bookings'] ?? 0}',
                  change: '${metrics['customers'] ?? 0} customers',
                  icon: Icons.assignment_turned_in_rounded,
                  accent: const Color(0xFF175CD3),
                ),
                MetricCard(
                  label: 'Available plots',
                  value: '${metrics['availablePlots'] ?? 0}',
                  change: '${metrics['activeProjects'] ?? 0} active projects',
                  icon: Icons.grid_4x4_rounded,
                  accent: const Color(0xFFD97706),
                ),
                MetricCard(
                  label: 'Agents',
                  value: '${metrics['agents'] ?? 0}',
                  change: 'Role-scoped network',
                  icon: Icons.groups_rounded,
                  accent: const Color(0xFF7A5AF8),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Plot inventory',
                      style: TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _ResponsiveGrid(
                      maxColumns: 4,
                      spacing: 12,
                      children: plotStatus
                          .map(
                            (row) => _InventoryChip(
                              label: row['status']?.toString() ?? 'Unknown',
                              value: row['count'] ?? 0,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Recent bookings',
                      style: TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 14),
                    DataTableWidget(
                      rows: recent,
                      columns: const {
                        'booking': 'Booking',
                        'customer': 'Customer',
                        'project': 'Project',
                        'plot': 'Plot',
                        'agent': 'Agent',
                        'value': 'Value',
                        'status': 'Status',
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _InventoryChip extends StatelessWidget {
  const _InventoryChip({required this.label, required this.value});
  final String label;
  final Object value;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: _canvas,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: _line),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            _humanize(label),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        Text(
          '$value',
          style: const TextStyle(
            color: _navy,
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
      ],
    ),
  );
}

String _formatMoney(Object? value) {
  final raw = (value?.toString() ?? '')
      .replaceAll('₹', '')
      .replaceAll(',', '')
      .trim();
  final parenthesized = raw.startsWith('(') && raw.endsWith(')');
  final parsed =
      num.tryParse(parenthesized ? raw.substring(1, raw.length - 1) : raw) ?? 0;
  final number = parenthesized ? -parsed.abs() : parsed;
  if (number.abs() >= 10000000) {
    return '₹${(number / 10000000).toStringAsFixed(2)}Cr';
  }
  if (number.abs() >= 100000) {
    return '₹${(number / 100000).toStringAsFixed(2)}L';
  }
  if (number.abs() >= 1000) {
    return '₹${(number / 1000).toStringAsFixed(1)}K';
  }
  return '₹${number.toStringAsFixed(0)}';
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      const PageHeading(
        title: 'Good morning, Admin',
        subtitle:
            'Here is what is happening across your real-estate business today.',
      ),
      const SizedBox(height: 22),
      const _ResponsiveGrid(
        maxColumns: 4,
        children: [
          MetricCard(
            label: 'Total collection',
            value: '₹42.86L',
            change: '+18.2% this month',
            icon: Icons.currency_rupee_rounded,
            accent: Color(0xFF027A48),
          ),
          MetricCard(
            label: 'Active bookings',
            value: '128',
            change: '+12 this month',
            icon: Icons.assignment_turned_in_rounded,
            accent: Color(0xFF175CD3),
          ),
          MetricCard(
            label: 'Available plots',
            value: '49',
            change: 'Across 2 projects',
            icon: Icons.grid_4x4_rounded,
            accent: Color(0xFFD97706),
          ),
          MetricCard(
            label: 'Active agents',
            value: '2,641',
            change: '+34 this month',
            icon: Icons.groups_rounded,
            accent: Color(0xFF7A5AF8),
          ),
        ],
      ),
      const SizedBox(height: 14),
      LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 900;
          final chart = const Expanded(flex: 3, child: _CollectionChart());
          final status = const Expanded(flex: 2, child: _PlotStatusCard());
          return narrow
              ? const Column(
                  children: [
                    _CollectionChart(),
                    SizedBox(height: 14),
                    _PlotStatusCard(),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [chart, const SizedBox(width: 14), status],
                );
        },
      ),
      const SizedBox(height: 14),
      const _RecentBookings(),
    ],
  );
}

class PageHeading extends StatelessWidget {
  const PageHeading({
    super.key,
    required this.title,
    required this.subtitle,
    this.action,
  });
  final String title;
  final String subtitle;
  final Widget? action;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final copy = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 5),
          Text(subtitle),
        ],
      );
      if (constraints.maxWidth < 620 && action != null) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [copy, const SizedBox(height: 14), action!],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: copy),
          if (action != null) ...[const SizedBox(width: 16), action!],
        ],
      );
    },
  );
}

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.change,
    required this.icon,
    required this.accent,
  });
  final String label;
  final String value;
  final String change;
  final IconData icon;
  final Color accent;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: accent, size: 21),
              ),
              const Spacer(),
              const Icon(Icons.more_horiz_rounded, color: _muted),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            value,
            style: const TextStyle(
              fontSize: 25,
              color: _ink,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(color: _muted, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Text(
            change,
            style: TextStyle(
              color: accent,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}

class _ResponsiveGrid extends StatelessWidget {
  const _ResponsiveGrid({
    required this.children,
    this.maxColumns = 4,
    this.spacing = 14,
  });

  final List<Widget> children;
  final int maxColumns;
  final double spacing;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final preferredColumns = constraints.maxWidth >= 1180
          ? 4
          : constraints.maxWidth >= 760
          ? 3
          : constraints.maxWidth >= 520
          ? 2
          : 1;
      final columns = math.min(
        math.min(preferredColumns, maxColumns),
        math.max(children.length, 1),
      );
      final width =
          (constraints.maxWidth - (spacing * (columns - 1))) / columns;
      return Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}

class _Shimmer extends StatelessWidget {
  const _Shimmer({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => CrmShimmer(child: child);
}

class _ShimmerBox extends StatelessWidget {
  const _ShimmerBox({this.width, required this.height, this.radius = 8});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: const Color(0xFFE4E7EC),
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

class _SkeletonMetricCard extends StatelessWidget {
  const _SkeletonMetricCard();

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Row(
            children: [
              _ShimmerBox(width: 38, height: 38, radius: 10),
              Spacer(),
              _ShimmerBox(width: 24, height: 8, radius: 4),
            ],
          ),
          SizedBox(height: 20),
          _ShimmerBox(width: 105, height: 27),
          SizedBox(height: 9),
          _ShimmerBox(width: 130, height: 14),
          SizedBox(height: 14),
          _ShimmerBox(width: 95, height: 11),
        ],
      ),
    ),
  );
}

class _TableLoading extends StatelessWidget {
  const _TableLoading({this.columnCount = 6, this.rowCount = 6});
  final int columnCount;
  final int rowCount;

  @override
  Widget build(BuildContext context) => _Shimmer(
    child: Column(
      children: [
        Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          color: const Color(0xFFF2F4F7),
          child: Row(
            children: [
              for (var index = 0; index < columnCount; index++) ...[
                Expanded(
                  flex: index == 1 ? 2 : 1,
                  child: const _ShimmerBox(height: 10, radius: 5),
                ),
                if (index < columnCount - 1) const SizedBox(width: 24),
              ],
            ],
          ),
        ),
        for (var row = 0; row < rowCount; row++)
          Container(
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: _line, width: .7)),
            ),
            child: Row(
              children: [
                for (var index = 0; index < columnCount; index++) ...[
                  Expanded(
                    flex: index == 1 ? 2 : 1,
                    child: FractionallySizedBox(
                      widthFactor: index.isEven ? .72 : .88,
                      alignment: Alignment.centerLeft,
                      child: const _ShimmerBox(height: 11, radius: 5),
                    ),
                  ),
                  if (index < columnCount - 1) const SizedBox(width: 24),
                ],
              ],
            ),
          ),
      ],
    ),
  );
}

class _DashboardLoading extends StatelessWidget {
  const _DashboardLoading();

  @override
  Widget build(BuildContext context) => _Shimmer(
    child: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const _ShimmerBox(width: 220, height: 28),
        const SizedBox(height: 10),
        const _ShimmerBox(width: 360, height: 14),
        const SizedBox(height: 24),
        _ResponsiveGrid(
          maxColumns: 4,
          children: List.generate(4, (_) => const _SkeletonMetricCard()),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _ShimmerBox(width: 140, height: 17),
                const SizedBox(height: 16),
                _ResponsiveGrid(
                  maxColumns: 4,
                  spacing: 12,
                  children: List.generate(
                    4,
                    (_) => const _ShimmerBox(height: 58, radius: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ShimmerBox(width: 150, height: 17),
                SizedBox(height: 16),
                _TableLoading(columnCount: 7, rowCount: 5),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _CommissionLoading extends StatelessWidget {
  const _CommissionLoading();

  @override
  Widget build(BuildContext context) => _Shimmer(
    child: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const _ShimmerBox(width: 280, height: 28),
        const SizedBox(height: 10),
        const _ShimmerBox(width: 410, height: 14),
        const SizedBox(height: 24),
        _ResponsiveGrid(
          maxColumns: 3,
          children: List.generate(3, (_) => const _SkeletonMetricCard()),
        ),
        const SizedBox(height: 14),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(18),
            child: _TableLoading(columnCount: 7, rowCount: 7),
          ),
        ),
      ],
    ),
  );
}

class _CollectionChart extends StatelessWidget {
  const _CollectionChart();
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Collection overview',
                      style: TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Approved receipts over the last 7 months',
                      style: TextStyle(color: _muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              _StatusBadge('FY 2026–27', color: _navy),
            ],
          ),
          const SizedBox(height: 26),
          SizedBox(
            width: double.infinity,
            height: 210,
            child: CustomPaint(
              painter: _BarChartPainter(
                values: const [32, 48, 41, 68, 57, 76, 86],
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text('Mar'),
              Text('Apr'),
              Text('May'),
              Text('Jun'),
              Text('Jul'),
              Text('Aug'),
              Text('Sep'),
            ],
          ),
        ],
      ),
    ),
  );
}

class _BarChartPainter extends CustomPainter {
  _BarChartPainter({required this.values});
  final List<double> values;
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = _line
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final gap = size.width / values.length;
    final barWidth = math.min(30.0, gap * .48);
    for (var i = 0; i < values.length; i++) {
      final height = size.height * values[i] / 100;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          i * gap + (gap - barWidth) / 2,
          size.height - height,
          barWidth,
          height,
        ),
        const Radius.circular(6),
      );
      canvas.drawRRect(
        rect,
        Paint()..color = i == values.length - 1 ? _gold : _navyLight,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) =>
      oldDelegate.values != values;
}

class _PlotStatusCard extends StatelessWidget {
  const _PlotStatusCard();
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Plot inventory',
            style: TextStyle(
              color: _ink,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Live availability across projects',
            style: TextStyle(color: _muted, fontSize: 12),
          ),
          const SizedBox(height: 24),
          const Center(
            child: SizedBox(
              width: 130,
              height: 130,
              child: CustomPaint(painter: _DonutPainter()),
            ),
          ),
          const SizedBox(height: 22),
          const _Legend(
            color: Color(0xFF12B76A),
            label: 'Available',
            value: '49',
          ),
          const _Legend(color: Color(0xFFF79009), label: 'On hold', value: '8'),
          const _Legend(color: Color(0xFF2E90FA), label: 'Booked', value: '36'),
          const _Legend(color: Color(0xFF667085), label: 'Sold', value: '89'),
        ],
      ),
    ),
  );
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter();
  @override
  void paint(Canvas canvas, Size size) {
    const colors = [
      Color(0xFF12B76A),
      Color(0xFFF79009),
      Color(0xFF2E90FA),
      Color(0xFF667085),
    ];
    const values = [49.0, 8.0, 36.0, 89.0];
    final total = values.reduce((a, b) => a + b);
    final rect = Offset.zero & size;
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = math.pi * 2 * values[i] / total;
      canvas.drawArc(
        rect.deflate(10),
        start,
        sweep - .035,
        false,
        Paint()
          ..color = colors[i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 17
          ..strokeCap = StrokeCap.round,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Legend extends StatelessWidget {
  const _Legend({
    required this.color,
    required this.label,
    required this.value,
  });
  final Color color;
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: _muted, fontSize: 12),
          ),
        ),
        Text(
          value,
          style: const TextStyle(color: _ink, fontWeight: FontWeight.w800),
        ),
      ],
    ),
  );
}

class _RecentBookings extends StatelessWidget {
  const _RecentBookings();
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent bookings',
            style: TextStyle(
              color: _ink,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 16),
          DataTableWidget(
            rows: sample.bookings,
            columns: const {
              'booking': 'Booking',
              'customer': 'Customer',
              'project': 'Project',
              'plot': 'Plot',
              'agent': 'Agent',
              'value': 'Value',
              'status': 'Status',
            },
          ),
        ],
      ),
    ),
  );
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge(this.text, {this.color});
  final String text;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final lower = text.toLowerCase();
    final resolved =
        color ??
        (lower.contains('active') ||
                lower.contains('verified') ||
                lower.contains('available') ||
                lower.contains('approved') ||
                lower.contains('confirmed')
            ? const Color(0xFF027A48)
            : lower.contains('pending') || lower.contains('hold')
            ? const Color(0xFFB54708)
            : const Color(0xFF344054));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: resolved.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: resolved,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class ModulePage extends StatefulWidget {
  const ModulePage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.resource,
    required this.addLabel,
    required this.rows,
    required this.columns,
    required this.fields,
    required this.api,
    this.embedded = false,
  });
  final String title;
  final String subtitle;
  final String resource;
  final String addLabel;
  final List<Map<String, dynamic>> rows;
  final Map<String, String> columns;
  final List<EntryField> fields;
  final ApiClient api;
  final bool embedded;
  @override
  State<ModulePage> createState() => _ModulePageState();
}

class _ModulePageState extends State<ModulePage> {
  late List<Map<String, dynamic>> _rows;
  String _query = '';
  String? _statusFilter;
  bool _loading = false;
  String? _loadError;
  int _page = 1;
  int _pageSize = 20;
  int _pages = 1;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _rows = widget.rows.map(Map<String, dynamic>.from).toList();
    _total = _rows.length;
    if (widget.api.token != null) _load();
  }

  @override
  void didUpdateWidget(covariant ModulePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resource != widget.resource) _load();
  }

  Future<void> _load({int? page, bool forceRefresh = false}) async {
    final requestedPage = page ?? _page;
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final result = await widget.api.listPage(
        widget.resource,
        query: _query,
        status: _statusFilter,
        page: requestedPage,
        limit: _pageSize,
        forceRefresh: forceRefresh,
      );
      if (!mounted) return;
      setState(() {
        _rows = result.rows;
        _page = result.page;
        _pages = result.pages == 0 ? 1 : result.pages;
        _total = result.total;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = _rows;
    final children = <Widget>[
      PageHeading(
        title: widget.title,
        subtitle: widget.subtitle,
        action: widget.api.readOnly
            ? const _StatusBadge(
                'Live database · read only',
                color: Color(0xFF175CD3),
              )
            : FilledButton.icon(
                onPressed: _add,
                icon: const Icon(Icons.add_rounded, size: 19),
                label: Text(widget.addLabel),
              ),
      ),
      const SizedBox(height: 22),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (value) => setState(() => _query = value),
                      onSubmitted: (_) => _load(page: 1),
                      decoration: const InputDecoration(
                        isDense: true,
                        hintText: 'Search records and press Enter...',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  PopupMenuButton<String>(
                    tooltip: 'Filter by status',
                    onSelected: (value) {
                      setState(
                        () => _statusFilter = value == '__all__' ? null : value,
                      );
                      _load(page: 1);
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: '__all__',
                        child: Text('All statuses'),
                      ),
                      PopupMenuItem(value: 'active', child: Text('Active')),
                      PopupMenuItem(
                        value: 'available',
                        child: Text('Available'),
                      ),
                      PopupMenuItem(value: 'hold', child: Text('Hold')),
                      PopupMenuItem(value: 'booked', child: Text('Booked')),
                      PopupMenuItem(value: 'sold', child: Text('Sold')),
                      PopupMenuItem(value: 'approved', child: Text('Approved')),
                      PopupMenuItem(value: 'pending', child: Text('Pending')),
                    ],
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: _line),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.filter_list_rounded, size: 18),
                          const SizedBox(width: 7),
                          Text(_statusFilter ?? 'Filter'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    onPressed: _loading
                        ? null
                        : () => _load(forceRefresh: true),
                    tooltip: 'Refresh',
                    icon: _loading
                        ? const _Shimmer(
                            child: _ShimmerBox(
                              width: 17,
                              height: 17,
                              radius: 9,
                            ),
                          )
                        : const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
              if (_loadError != null) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _loadError!,
                    style: const TextStyle(
                      color: Color(0xFFB42318),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              if (_loading)
                _TableLoading(columnCount: widget.columns.length + 1)
              else
                DataTableWidget(
                  rows: visible,
                  columns: widget.columns,
                  onAction: _handleAction,
                ),
              const SizedBox(height: 8),
              CrmPaginationBar(
                page: _page,
                pages: _pages,
                total: _total,
                pageSize: _pageSize,
                visibleCount: visible.length,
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
    ];
    return widget.embedded
        ? Column(children: children)
        : ListView(padding: const EdgeInsets.all(24), children: children);
  }

  Future<void> _add() async {
    final values = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          EntryDialog(title: widget.addLabel, fields: widget.fields),
    );
    if (values == null || !mounted) return;
    try {
      if (widget.api.token != null) {
        await widget.api.create(widget.resource, values);
        await _load(page: 1, forceRefresh: true);
      } else {
        setState(
          () => _rows.insert(0, {
            ...values,
            'status': values['status'] ?? 'Active',
          }),
        );
      }
      _notify('${widget.addLabel} saved successfully.');
    } catch (error) {
      _notify(error.toString(), error: true);
    }
  }

  Future<void> _handleAction(String action, Map<String, dynamic> record) async {
    if (action == 'download-document') {
      final id = record['id']?.toString();
      if (id == null || id.isEmpty) {
        _notify('This booking does not have an API ID.', error: true);
        return;
      }
      try {
        await widget.api.downloadBookingDocument(
          id,
          fileName: record['dastavejFileName']?.toString(),
        );
        if (mounted) _notify('Dastavej file downloaded.');
      } catch (error) {
        if (mounted) _notify(error.toString(), error: true);
      }
      return;
    }
    if (action == 'history') {
      _notify('Audit history is retained by the API for this record.');
      return;
    }
    final editing = action == 'edit';
    if (editing && widget.api.readOnly) {
      _notify('Production data is read only.', error: true);
      return;
    }
    final values = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (context) => EntryDialog(
        title: editing ? 'Edit ${widget.title}' : '${widget.title} details',
        fields: widget.fields,
        initialValues: record,
        previewOnly: !editing,
      ),
    );
    if (!editing || values == null || !mounted) return;
    final id = record['id']?.toString();
    if (id == null || id.isEmpty) {
      _notify('This record does not have an API ID.', error: true);
      return;
    }
    try {
      final response = await widget.api.update(widget.resource, id, values);
      final updated = Map<String, dynamic>.from(response['data'] as Map);
      setState(() {
        final index = _rows.indexWhere((item) => '${item['id']}' == id);
        if (index >= 0) _rows[index] = updated;
      });
      _notify('Record updated successfully.');
    } catch (error) {
      _notify(error.toString(), error: true);
    }
  }

  void _notify(String message, {bool error = false}) =>
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: error ? const Color(0xFFB42318) : _navy,
        ),
      );
}

class EntryDialog extends StatefulWidget {
  const EntryDialog({
    super.key,
    required this.title,
    required this.fields,
    this.previewOnly = false,
    this.initialValues = const {},
  });
  final String title;
  final List<EntryField> fields;
  final bool previewOnly;
  final Map<String, dynamic> initialValues;
  @override
  State<EntryDialog> createState() => _EntryDialogState();
}

class _EntryDialogState extends State<EntryDialog> {
  late final Map<String, TextEditingController> _controllers = {
    for (final field in widget.fields)
      field.keyName: TextEditingController(
        text: widget.initialValues[field.keyName]?.toString() ?? '',
      ),
  };
  String? _error;
  bool _applyingCalculation = false;

  @override
  void initState() {
    super.initState();
    for (final key in [
      'size',
      'rate',
      'plotValue',
      'bookingAmount',
      'installmentCount',
    ]) {
      _controllers[key]?.addListener(_applyLegacyCalculations);
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _save() {
    final values = <String, dynamic>{};
    for (final field in widget.fields) {
      final raw = _controllers[field.keyName]!.text.trim();
      final validationError = field.validate(raw);
      if (validationError != null) {
        setState(() => _error = validationError);
        return;
      }
      values[field.keyName] = field.parse(raw);
    }
    Navigator.pop(context, values);
  }

  void _applyLegacyCalculations() {
    if (_applyingCalculation) return;
    _applyingCalculation = true;
    final size = num.tryParse(_controllers['size']?.text ?? '');
    final rate = num.tryParse(_controllers['rate']?.text ?? '');
    if (size != null && rate != null && _controllers['value'] != null) {
      _controllers['value']!.text = _cleanNumber(size * rate);
    }

    final plotValue = num.tryParse(_controllers['plotValue']?.text ?? '');
    final booking = num.tryParse(_controllers['bookingAmount']?.text ?? '');
    final count = num.tryParse(_controllers['installmentCount']?.text ?? '');
    if (plotValue != null &&
        booking != null &&
        count != null &&
        count > 0 &&
        _controllers['installmentAmount'] != null) {
      final balance = math.max<num>(0, plotValue - booking);
      _controllers['installmentAmount']!.text = _cleanNumber(balance / count);
    }
    _applyingCalculation = false;
  }

  String _cleanNumber(num value) {
    final formatted = value.toStringAsFixed(2);
    return formatted.replaceFirst(RegExp(r'\.00$'), '');
  }

  Future<void> _pickDate(EntryField field) async {
    if (widget.previewOnly || field.readOnly) return;
    final current = DateTime.tryParse(_controllers[field.keyName]!.text);
    final selected = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );
    if (selected == null) return;
    _controllers[field.keyName]!.text =
        '${selected.year.toString().padLeft(4, '0')}-'
        '${selected.month.toString().padLeft(2, '0')}-'
        '${selected.day.toString().padLeft(2, '0')}';
  }

  Widget _fieldInput(EntryField field) {
    final type = field.resolvedType;
    final label = field.required ? '${field.label} *' : field.label;
    final decoration = InputDecoration(
      labelText: label,
      hintText: field.hint,
      helperText: field.helperText,
      suffixIcon: type == EntryFieldType.date
          ? const Icon(Icons.calendar_today_rounded, size: 18)
          : null,
    );
    if (type == EntryFieldType.select) {
      final current = _controllers[field.keyName]!.text;
      final options = <String>[
        ...field.options,
        if (current.isNotEmpty && !field.options.contains(current)) current,
      ];
      return DropdownButtonFormField<String>(
        initialValue: current.isEmpty ? null : current,
        decoration: decoration,
        items: options
            .map(
              (option) => DropdownMenuItem(value: option, child: Text(option)),
            )
            .toList(),
        onChanged: widget.previewOnly || field.readOnly
            ? null
            : (value) => _controllers[field.keyName]!.text = value ?? '',
      );
    }
    final lookupResource = crmLookupResourceForField(field.keyName);
    if (lookupResource != null) {
      CrmState? crmState;
      try {
        crmState = context.read<CrmState>();
      } catch (_) {
        crmState = null;
      }
      final api = crmState?.api;
      if (api != null && api.token != null) {
        return CrmLookupField(
          api: api,
          resource: lookupResource,
          controller: _controllers[field.keyName]!,
          label: label,
          hint: field.hint,
          helperText: field.helperText,
          readOnly: widget.previewOnly || field.readOnly,
          projectIdFilter: lookupResource == 'plots'
              ? () => _controllers['projectId']?.text
              : null,
          onResolved: (record) {
            if (!mounted) return;
            applyCrmLookupAutofill(
              fieldKey: field.keyName,
              resource: lookupResource,
              record: record,
              controllers: _controllers,
            );
            _applyLegacyCalculations();
            setState(() {});
          },
        );
      }
    }
    return TextField(
      controller: _controllers[field.keyName],
      readOnly:
          widget.previewOnly || field.readOnly || type == EntryFieldType.date,
      onTap: type == EntryFieldType.date ? () => _pickDate(field) : null,
      obscureText: type == EntryFieldType.password,
      maxLines: type == EntryFieldType.multiline ? 3 : 1,
      keyboardType: switch (type) {
        EntryFieldType.number => const TextInputType.numberWithOptions(
          decimal: true,
        ),
        EntryFieldType.phone => TextInputType.phone,
        EntryFieldType.email => TextInputType.emailAddress,
        EntryFieldType.multiline => TextInputType.multiline,
        _ => TextInputType.text,
      },
      decoration: decoration,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sections = <String, List<EntryField>>{};
    for (final field in widget.fields) {
      sections.putIfAbsent(field.section, () => []).add(field);
    }
    return Dialog.fullscreen(
      child: Scaffold(
        backgroundColor: _canvas,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded),
            tooltip: 'Close form',
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.title),
              Text(
                widget.previewOnly
                    ? 'Production data is read only; review the mapped legacy fields.'
                    : 'Complete the required fields marked with *',
                style: TextStyle(
                  color: _muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            const SizedBox(width: 8),
            if (!widget.previewOnly)
              Padding(
                padding: const EdgeInsets.only(right: 20),
                child: FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save_rounded, size: 18),
                  label: const Text('Save record'),
                ),
              ),
          ],
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final horizontal = constraints.maxWidth < 700 ? 16.0 : 32.0;
            final columnCount = constraints.maxWidth >= 1320
                ? 3
                : constraints.maxWidth >= 760
                ? 2
                : 1;
            final available = constraints.maxWidth - (horizontal * 2);
            final fieldWidth = columnCount == 1
                ? available
                : (available - ((columnCount - 1) * 16)) / columnCount;
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(horizontal, 28, horizontal, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFB2CCFF)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: Color(0xFF175CD3),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '${sections.length} sections · ${widget.fields.length} legacy fields. '
                            'Related values and totals are calculated automatically.',
                            style: const TextStyle(
                              color: Color(0xFF1849A9),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final section in sections.entries) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  section.key,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                const Spacer(),
                                _StatusBadge('${section.value.length} fields'),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 16,
                              runSpacing: 16,
                              children: [
                                for (final field in section.value)
                                  SizedBox(
                                    width: fieldWidth,
                                    child: _fieldInput(field),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (_error != null)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3F2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFECDCA)),
                      ),
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          color: Color(0xFFB42318),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class DataTableWidget extends StatelessWidget {
  const DataTableWidget({
    super.key,
    required this.rows,
    required this.columns,
    this.onAction,
  });
  final List<Map<String, dynamic>> rows;
  final Map<String, String> columns;
  final void Function(String action, Map<String, dynamic> row)? onAction;
  @override
  Widget build(BuildContext context) => CrmScrollableTable(
    maxHeight: math.max(360, MediaQuery.sizeOf(context).height - 290),
    child: DataTable(
      headingRowColor: WidgetStateProperty.all(const Color(0xFFF2F4F7)),
      headingTextStyle: const TextStyle(
        color: _ink,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: .25,
      ),
      dataTextStyle: const TextStyle(
        color: _ink,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      headingRowHeight: 40,
      dataRowMinHeight: 36,
      dataRowMaxHeight: 48,
      horizontalMargin: 10,
      columnSpacing: 16,
      dividerThickness: .7,
          columns: [
            ...columns.values.map(
              (label) => DataColumn(label: Text(label.toUpperCase())),
            ),
            const DataColumn(label: Text('')),
          ],
          rows: rows.asMap().entries.map((entry) {
            final row = entry.value;
            return DataRow(
              color: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const Color(0xFFDDEBFF);
                }
                return entry.key.isOdd ? const Color(0xFFF8F9FA) : Colors.white;
              }),
              cells: [
                ...columns.keys.map((key) {
                  final text = row[key]?.toString() ?? '—';
                  return DataCell(
                    key == 'status' || key == 'kyc' || key == 'stage'
                        ? _StatusBadge(text)
                        : Text(
                            text,
                            style: TextStyle(
                              fontWeight:
                                  key == columns.keys.first || key == 'name'
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                  );
                }),
                DataCell(
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_horiz_rounded, size: 19),
                    onSelected: (action) => onAction?.call(action, row),
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'view',
                        child: Text('View details'),
                      ),
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit record'),
                      ),
                      const PopupMenuItem(
                        value: 'history',
                        child: Text('Audit history'),
                      ),
                      if (row['dastavejFileId']?.toString().isNotEmpty == true)
                        const PopupMenuItem(
                          value: 'download-document',
                          child: Text('Download Dastavej'),
                        ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
    ),
  );
}

class _WorkspaceTab {
  const _WorkspaceTab(this.label, this.icon, this.child);
  final String label;
  final IconData icon;
  final Widget child;
}

class _WorkspacePage extends StatefulWidget {
  const _WorkspacePage({required this.tabs});
  final List<_WorkspaceTab> tabs;

  @override
  State<_WorkspacePage> createState() => _WorkspacePageState();
}

class _WorkspacePageState extends State<_WorkspacePage> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Material(
        color: Colors.white,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 11),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: _line)),
          ),
          child: CrmHorizontalScroll(
            bottomPadding: 8,
            child: Row(
              children: [
                for (var index = 0; index < widget.tabs.length; index++) ...[
                  _WorkspaceTabButton(
                    tab: widget.tabs[index],
                    selected: index == _selected,
                    onPressed: () => setState(() => _selected = index),
                  ),
                  if (index != widget.tabs.length - 1) const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        ),
      ),
      Expanded(
        child: IndexedStack(
          index: _selected,
          children: widget.tabs.map((tab) => tab.child).toList(),
        ),
      ),
    ],
  );
}

class _WorkspaceTabButton extends StatelessWidget {
  const _WorkspaceTabButton({
    required this.tab,
    required this.selected,
    required this.onPressed,
  });
  final _WorkspaceTab tab;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onPressed,
    borderRadius: BorderRadius.circular(10),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(
        color: selected ? _navy : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: selected ? _navy : _line),
      ),
      child: Row(
        children: [
          Icon(tab.icon, size: 17, color: selected ? Colors.white : _muted),
          const SizedBox(width: 7),
          Text(
            tab.label,
            style: TextStyle(
              color: selected ? Colors.white : _ink,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}

class _TransactionScreenSpec {
  const _TransactionScreenSpec({
    required this.name,
    required this.description,
    required this.icon,
    required this.resource,
    required this.columns,
    required this.fields,
    required this.actionLabel,
    this.saveResource,
    this.aliases = const [],
  });

  final String name;
  final String description;
  final IconData icon;
  final String resource;
  final Map<String, String> columns;
  final List<EntryField> fields;
  final String actionLabel;
  final String? saveResource;
  final List<String> aliases;
}

String? _transactionWorkflowKey(String name) => switch (name) {
  'Pending Withdrawals' => 'withdrawal',
  'Mobile Update Request' => 'mobile-update',
  'Plot Hold Requests' => 'plot-hold',
  'Add Dev. Receipts' ||
  'Development Charge' ||
  'Development Receipt' => 'development-receipt',
  'Manage Dev. Receipt' => 'receipt-correction',
  'Add Maint. Receipt' || 'Maintenance Receipt' => 'maintenance-receipt',
  'Income Entry' || 'Income Entry and Report' => 'income-entry',
  'Send & Approve Funds' => 'fund-transfer',
  'Submit Office Cash' => 'cash-submit',
  'File Charges' => 'file-charges',
  'Final Sales' => 'final-sale',
  'Cash Received' => 'cash-received',
  'Block to Sold' => 'block-to-sold',
  'Merge Bookings' => 'merge-bookings',
  'Edit Receipt' => 'receipt-correction',
  'Change Plot No' => 'change-plot',
  'Name Transfer Req.' || 'Manage Transfer Req.' => 'name-transfer',
  'Pending Amounts' => 'pending-amount',
  'Pay Balance TDS' => 'tds-payment',
  _ => null,
};

const _transactionScreens = <_TransactionScreenSpec>[
  _TransactionScreenSpec(
    name: 'New Booking',
    description:
        'Create a customer booking with the project, plot, agent and opening payment used in the legacy CRM.',
    icon: Icons.assignment_add,
    resource: 'bookings',
    saveResource: 'bookings',
    actionLabel: 'New booking',
    columns: {
      'bookingNo': 'Booking ID',
      'customer': 'Customer',
      'project': 'Project',
      'plot': 'Plot',
      'agent': 'Agent',
      'plotValue': 'Plot value',
      'paidAmount': 'Amount paid',
      'status': 'Status',
    },
    fields: [
      EntryField('projectId', 'Project', section: 'Booking allocation'),
      EntryField('customerId', 'Customer', section: 'Booking allocation'),
      EntryField('agentId', 'Agent', section: 'Booking allocation'),
      EntryField('plotId', 'Plot', section: 'Booking allocation'),
      EntryField('plotValue', 'Plot Value', numeric: true, section: 'Value'),
      EntryField(
        'bookingAmount',
        'Booking Amount',
        numeric: true,
        section: 'Value',
      ),
      EntryField(
        'paidAmount',
        'Amount Paid',
        numeric: true,
        section: 'Opening payment',
      ),
      EntryField(
        'paymentMode',
        'Payment Mode',
        section: 'Opening payment',
        options: paymentModes,
      ),
      EntryField(
        'bookedAt',
        'Payment Date',
        section: 'Opening payment',
        type: EntryFieldType.date,
      ),
    ],
  ),
  _TransactionScreenSpec(
    name: 'Advance Payment',
    description:
        'Find a project, agent and customer booking and record an advance collection.',
    icon: Icons.payments_outlined,
    resource: 'payments',
    saveResource: 'payments',
    actionLabel: 'Add advance payment',
    columns: {
      'receiptNo': 'Receipt',
      'date': 'Date',
      'customer': 'Customer',
      'project': 'Project',
      'booking': 'Booking',
      'amount': 'Amount',
      'mode': 'Mode',
      'status': 'Status',
    },
    fields: [
      EntryField('projectId', 'Select Project', section: 'Find booking'),
      EntryField('agentId', 'Select Agent', section: 'Find booking'),
      EntryField('customerId', 'Select Customer', section: 'Find booking'),
      EntryField('bookingId', 'Booking ID', section: 'Payment'),
      EntryField('amount', 'Amount Paid', numeric: true, section: 'Payment'),
      EntryField(
        'mode',
        'Payment Mode',
        section: 'Payment',
        options: paymentModes,
      ),
      EntryField(
        'date',
        'Payment Date',
        section: 'Payment',
        type: EntryFieldType.date,
      ),
    ],
  ),
  _TransactionScreenSpec(
    name: 'Pay Installments',
    aliases: ['Pay Instalments'],
    description:
        'Search the customer booking and post its next scheduled instalment.',
    icon: Icons.receipt_long_rounded,
    resource: 'payments',
    saveResource: 'payments',
    actionLabel: 'Pay installment',
    columns: {
      'receiptNo': 'Receipt',
      'date': 'Date',
      'customer': 'Customer',
      'booking': 'Booking',
      'installmentNo': 'Inst. no.',
      'amount': 'Amount',
      'mode': 'Mode',
      'status': 'Status',
    },
    fields: [
      EntryField('projectId', 'Select Project', section: 'Find booking'),
      EntryField('agentId', 'Select Agent', section: 'Find booking'),
      EntryField('customerId', 'Select Customer', section: 'Find booking'),
      EntryField('bookingId', 'Booking ID', section: 'Installment'),
      EntryField(
        'installmentNo',
        'Installment No.',
        numeric: true,
        section: 'Installment',
      ),
      EntryField(
        'amount',
        'Amount Paid',
        numeric: true,
        section: 'Installment',
      ),
      EntryField(
        'mode',
        'Payment Mode',
        section: 'Installment',
        options: paymentModes,
      ),
      EntryField(
        'date',
        'Payment Date',
        section: 'Installment',
        type: EntryFieldType.date,
      ),
    ],
  ),
  _TransactionScreenSpec(
    name: 'Pending Withdrawals',
    aliases: ['Withdrawals'],
    description:
        'Review agent withdrawal requests and retain amount-sent and bank transaction details.',
    icon: Icons.currency_rupee_rounded,
    resource: 'commissions',
    actionLabel: 'Process withdrawal',
    columns: {
      'agentId': 'ID',
      'agent': 'Agent name',
      'amount': 'Available amount',
      'tdsAmount': 'TDS',
      'status': 'Status',
    },
    fields: [
      EntryField('agentId', 'Agent ID', section: 'Request'),
      EntryField(
        'requestedAmount',
        'Requested Amount',
        numeric: true,
        section: 'Request',
      ),
      EntryField(
        'requestMode',
        'Requested Mode',
        section: 'Request',
        options: paymentModes,
      ),
      EntryField(
        'amountSent',
        'Amount Sent',
        numeric: true,
        section: 'Settlement',
      ),
      EntryField(
        'sentOn',
        'Sent On',
        section: 'Settlement',
        type: EntryFieldType.date,
      ),
      EntryField(
        'paymentTransactionNo',
        'Payment Transaction No.',
        section: 'Settlement',
      ),
    ],
  ),
  _TransactionScreenSpec(
    name: 'Expense Vouchers',
    description:
        'Create and manage expense vouchers with the same head, particulars and amount fields.',
    icon: Icons.request_quote_rounded,
    resource: 'expenses',
    saveResource: 'expenses',
    actionLabel: 'Add voucher',
    columns: {
      'transactionNo': 'Voucher no.',
      'date': 'Voucher date',
      'head': 'Expense head',
      'particulars': 'Particulars',
      'amount': 'Amount',
      'status': 'Status',
    },
    fields: [
      EntryField(
        'transactionNo',
        'Voucher No.',
        required: false,
        section: 'Voucher',
      ),
      EntryField(
        'date',
        'Voucher Date',
        section: 'Voucher',
        type: EntryFieldType.date,
      ),
      EntryField('head', 'Expense Head', section: 'Voucher'),
      EntryField(
        'particulars',
        'Particulars',
        section: 'Voucher',
        type: EntryFieldType.multiline,
      ),
      EntryField('amount', 'Amount', numeric: true, section: 'Voucher'),
    ],
  ),
  _TransactionScreenSpec(
    name: 'Mobile Update Request',
    description: 'Review and submit registered mobile-number change requests.',
    icon: Icons.phone_android_rounded,
    resource: 'agents',
    actionLabel: 'New mobile request',
    columns: {
      'id': 'ID',
      'name': 'Name',
      'phone': 'Current mobile',
      'alternatePhone': 'Alternate mobile',
      'status': 'Status',
    },
    fields: [
      EntryField('memberId', 'Agent / Customer ID', section: 'Mobile request'),
      EntryField(
        'currentMobile',
        'Old Mobile',
        section: 'Mobile request',
        type: EntryFieldType.phone,
      ),
      EntryField(
        'newMobile',
        'New Mobile',
        section: 'Mobile request',
        type: EntryFieldType.phone,
      ),
      EntryField(
        'reason',
        'Reason',
        required: false,
        section: 'Mobile request',
        type: EntryFieldType.multiline,
      ),
    ],
  ),
  _TransactionScreenSpec(
    name: 'Plot Hold Requests',
    aliases: ['Plot Hold', 'Plot Hold Request'],
    description: 'Hold or release an available plot for an associate.',
    icon: Icons.pause_circle_rounded,
    resource: 'plots',
    actionLabel: 'New hold request',
    columns: {
      'project': 'Project',
      'number': 'Plot no.',
      'size': 'Size',
      'status': 'Status',
      'value': 'Value',
    },
    fields: [
      EntryField('agentId', 'Associate ID', section: 'Hold request'),
      EntryField('projectId', 'Project', section: 'Hold request'),
      EntryField('plotId', 'Plot No.', section: 'Hold request'),
      EntryField(
        'holdDate',
        'Hold Date',
        section: 'Hold request',
        type: EntryFieldType.date,
      ),
      EntryField(
        'notes',
        'Remarks',
        required: false,
        section: 'Hold request',
        type: EntryFieldType.multiline,
      ),
    ],
  ),
  _TransactionScreenSpec(
    name: 'Add Dev. Receipts',
    aliases: [
      'Development Receipt',
      'Add Development Receipt',
      'Development Charge',
    ],
    description: 'Record development charges received against a booking.',
    icon: Icons.construction_rounded,
    resource: 'reports/development-receipts',
    saveResource: 'payments',
    actionLabel: 'Add development receipt',
    columns: {
      'receiptNo': 'Receipt',
      'date': 'Date',
      'project': 'Project',
      'customer': 'Customer',
      'booking': 'Booking',
      'plot': 'Plot',
      'agent': 'Agent',
      'periodFrom': 'Period From',
      'periodTo': 'Period To',
      'amount': 'Amount',
      'mode': 'Mode',
      'transactionNo': 'Transaction No.',
      'status': 'Status',
    },
    fields: [
      EntryField('projectId', 'Project', section: 'Booking'),
      EntryField('agentId', 'Agent', section: 'Booking'),
      EntryField('customerId', 'Customer', section: 'Booking'),
      EntryField('bookingId', 'Booking ID', section: 'Receipt'),
      EntryField('amount', 'Receipt Amount', numeric: true, section: 'Receipt'),
      EntryField(
        'mode',
        'Payment Mode',
        section: 'Receipt',
        options: paymentModes,
      ),
      EntryField(
        'date',
        'Receipt Date',
        section: 'Receipt',
        type: EntryFieldType.date,
      ),
      EntryField(
        'periodFrom',
        'Period From',
        required: false,
        section: 'Receipt period',
        type: EntryFieldType.date,
      ),
      EntryField(
        'periodTo',
        'Period To',
        required: false,
        section: 'Receipt period',
        type: EntryFieldType.date,
      ),
      EntryField(
        'transactionNo',
        'Bank / Transaction No.',
        required: false,
        section: 'Payment reference',
      ),
    ],
  ),
  _TransactionScreenSpec(
    name: 'Send & Approve Funds',
    description:
        'Send user funds and approve the transfer with an auditable reference.',
    icon: Icons.send_rounded,
    resource: 'agents',
    actionLabel: 'Send funds',
    columns: {
      'id': 'User ID',
      'name': 'User name',
      'balance': 'Balance',
      'rank': 'Rank',
      'status': 'Status',
    },
    fields: [
      EntryField('fromUserId', 'From User', section: 'Fund transfer'),
      EntryField('toUserId', 'To User', section: 'Fund transfer'),
      EntryField('amount', 'Amount', numeric: true, section: 'Fund transfer'),
      EntryField(
        'date',
        'Transfer Date',
        section: 'Fund transfer',
        type: EntryFieldType.date,
      ),
      EntryField(
        'remarks',
        'Remarks',
        required: false,
        section: 'Fund transfer',
        type: EntryFieldType.multiline,
      ),
    ],
  ),
  _TransactionScreenSpec(
    name: 'Submit Office Cash',
    aliases: ['Cash Submission'],
    description: 'Submit cash collected to the company office.',
    icon: Icons.business_center_rounded,
    resource: 'payments',
    actionLabel: 'Submit office cash',
    columns: {
      'receiptNo': 'Reference',
      'date': 'Date',
      'agentId': 'Submitted by',
      'amount': 'Amount',
      'mode': 'Mode',
      'status': 'Status',
    },
    fields: [
      EntryField(
        'date',
        'Submit Date',
        section: 'Cash submission',
        type: EntryFieldType.date,
      ),
      EntryField(
        'particulars',
        'Particulars',
        section: 'Cash submission',
        type: EntryFieldType.multiline,
      ),
      EntryField('amount', 'Amount', numeric: true, section: 'Cash submission'),
    ],
  ),
  _TransactionScreenSpec(
    name: 'File Charges',
    description: 'Manage agent registration and kit/file charges.',
    icon: Icons.folder_copy_rounded,
    resource: 'agents',
    actionLabel: 'Add charges',
    columns: {
      'id': 'Agent code',
      'name': 'Agent name',
      'registrationFees': 'Reg. charge',
      'kitAmount': 'Kit amount',
      'status': 'Status',
    },
    fields: [
      EntryField(
        'date',
        'Date',
        section: 'File charges',
        type: EntryFieldType.date,
      ),
      EntryField('agentId', 'Agent', section: 'File charges'),
      EntryField(
        'registrationFees',
        'Registration Charge',
        numeric: true,
        section: 'File charges',
      ),
      EntryField(
        'kitAmount',
        'Kit Amount',
        numeric: true,
        section: 'File charges',
      ),
    ],
  ),
  _TransactionScreenSpec(
    name: 'Final Sales',
    description: 'Review booked plots and complete final sale details.',
    icon: Icons.verified_rounded,
    resource: 'bookings',
    actionLabel: 'Complete final sale',
    columns: {
      'project': 'Project',
      'accountId': 'Account ID',
      'customer': 'Customer',
      'plot': 'Plot no.',
      'plotValue': 'Plot value',
      'paidAmount': 'Amount paid',
      'status': 'Status',
    },
    fields: [
      EntryField('projectId', 'Select Project', section: 'Find booking'),
      EntryField('agentId', 'Select Agent', section: 'Find booking'),
      EntryField('bookingId', 'Booking / Account ID', section: 'Final sale'),
      EntryField('documentNo', 'Document No.', section: 'Final sale'),
      EntryField(
        'saleDate',
        'Sale Date',
        section: 'Final sale',
        type: EntryFieldType.date,
      ),
      EntryField(
        'finalAmount',
        'Final Amount',
        numeric: true,
        section: 'Final sale',
      ),
    ],
  ),
  _TransactionScreenSpec(
    name: 'Cash Received',
    description: 'Confirm office cash received from an agent or staff member.',
    icon: Icons.price_check_rounded,
    resource: 'payments',
    actionLabel: 'Confirm cash received',
    columns: {
      'receiptNo': 'Reference',
      'date': 'Date',
      'agentId': 'User ID',
      'amount': 'Amount',
      'mode': 'Mode',
      'status': 'Status',
    },
    fields: [
      EntryField(
        'submissionId',
        'Submission / Reference ID',
        section: 'Cash receipt',
      ),
      EntryField('receivedBy', 'Received By', section: 'Cash receipt'),
      EntryField(
        'amount',
        'Amount Received',
        numeric: true,
        section: 'Cash receipt',
      ),
      EntryField(
        'date',
        'Received Date',
        section: 'Cash receipt',
        type: EntryFieldType.date,
      ),
    ],
  ),
  _TransactionScreenSpec(
    name: 'Income Entry',
    aliases: ['Income Entry and Report'],
    description: 'Record office income and review its date-wise report.',
    icon: Icons.savings_rounded,
    resource: 'reports/income-entries',
    actionLabel: 'Add income entry',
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
    fields: [
      EntryField(
        'date',
        'Income Date',
        section: 'Income details',
        type: EntryFieldType.date,
      ),
      EntryField(
        'particulars',
        'Particulars',
        section: 'Income details',
        type: EntryFieldType.multiline,
      ),
      EntryField(
        'amount',
        'Amount Received',
        numeric: true,
        section: 'Income details',
      ),
      EntryField(
        'mode',
        'Payment Mode',
        section: 'Payment details',
        options: paymentModes,
      ),
      EntryField(
        'transactionNo',
        'Bank / Transaction No.',
        required: false,
        section: 'Payment details',
      ),
      EntryField(
        'receivedFrom',
        'Received From',
        required: false,
        section: 'Payment details',
      ),
    ],
  ),
  _TransactionScreenSpec(
    name: 'Block to Sold',
    description: 'Approve a held or blocked plot and mark it sold.',
    icon: Icons.lock_open_rounded,
    resource: 'bookings',
    actionLabel: 'Approve block to sold',
    columns: {
      'bookingNo': 'Booking ID',
      'customer': 'Customer',
      'agent': 'Agent',
      'project': 'Project',
      'plot': 'Plot',
      'status': 'Status',
    },
    fields: [
      EntryField('projectId', 'Select Project', section: 'Find booking'),
      EntryField('agentId', 'Select Agent', section: 'Find booking'),
      EntryField('customerId', 'Select Customer', section: 'Find booking'),
      EntryField('bookingId', 'Booking ID', section: 'Approval'),
      EntryField(
        'approvalDate',
        'Approval Date',
        section: 'Approval',
        type: EntryFieldType.date,
      ),
      EntryField(
        'remarks',
        'Remarks',
        required: false,
        section: 'Approval',
        type: EntryFieldType.multiline,
      ),
    ],
  ),
  _TransactionScreenSpec(
    name: 'Merge Bookings',
    description:
        'Merge linked booking records while retaining an audit reason.',
    icon: Icons.merge_rounded,
    resource: 'bookings',
    actionLabel: 'Merge bookings',
    columns: {
      'bookingNo': 'Booking ID',
      'customer': 'Customer',
      'project': 'Project',
      'plot': 'Plot',
      'paidAmount': 'Paid',
      'status': 'Status',
    },
    fields: [
      EntryField('primaryBookingId', 'Primary Booking ID', section: 'Merge'),
      EntryField(
        'bookingIds',
        'Booking IDs to Merge',
        section: 'Merge',
        hint: 'Comma-separated booking IDs',
      ),
      EntryField(
        'reason',
        'Reason',
        required: false,
        section: 'Merge',
        type: EntryFieldType.multiline,
      ),
    ],
  ),
  _TransactionScreenSpec(
    name: 'Edit Receipt',
    description:
        'Locate a receipt and correct its payment details with a reason.',
    icon: Icons.edit_note_rounded,
    resource: 'payments',
    actionLabel: 'Edit receipt',
    columns: {
      'receiptNo': 'Receipt',
      'date': 'Date',
      'project': 'Project',
      'customer': 'Customer',
      'booking': 'Booking',
      'plot': 'Plot',
      'agent': 'Agent',
      'periodFrom': 'Period From',
      'periodTo': 'Period To',
      'amount': 'Amount',
      'mode': 'Mode',
      'transactionNo': 'Transaction No.',
      'status': 'Status',
    },
    fields: [
      EntryField('receiptId', 'Receipt / Transaction ID', section: 'Receipt'),
      EntryField(
        'revisedAmount',
        'Revised Amount',
        numeric: true,
        section: 'Correction',
      ),
      EntryField(
        'mode',
        'Payment Mode',
        section: 'Correction',
        options: paymentModes,
      ),
      EntryField(
        'date',
        'Payment Date',
        section: 'Correction',
        type: EntryFieldType.date,
      ),
      EntryField(
        'reason',
        'Correction Reason',
        section: 'Correction',
        type: EntryFieldType.multiline,
      ),
    ],
  ),
  _TransactionScreenSpec(
    name: 'Change Plot No',
    description: 'Move an existing booking to another available plot.',
    icon: Icons.swap_horiz_rounded,
    resource: 'bookings',
    actionLabel: 'Change plot',
    columns: {
      'bookingNo': 'Booking ID',
      'customer': 'Customer',
      'project': 'Project',
      'plot': 'Current plot',
      'plotValue': 'Plot value',
      'status': 'Status',
    },
    fields: [
      EntryField('bookingId', 'Booking / Account ID', section: 'Plot change'),
      EntryField('oldPlotId', 'Current Plot No.', section: 'Plot change'),
      EntryField('newPlotId', 'New Plot No.', section: 'Plot change'),
      EntryField(
        'rateDifference',
        'Rate Difference',
        numeric: true,
        required: false,
        section: 'Plot change',
      ),
      EntryField(
        'reason',
        'Reason',
        section: 'Plot change',
        type: EntryFieldType.multiline,
      ),
    ],
  ),
  _TransactionScreenSpec(
    name: 'Manage Dev. Receipt',
    aliases: ['Manage Development Receipt'],
    description: 'Search, review and correct development receipts.',
    icon: Icons.manage_search_rounded,
    resource: 'reports/development-receipts',
    actionLabel: 'Manage development receipt',
    columns: {
      'receiptNo': 'Receipt',
      'date': 'Date',
      'project': 'Project',
      'customer': 'Customer',
      'booking': 'Booking',
      'plot': 'Plot',
      'agent': 'Agent',
      'periodFrom': 'Period From',
      'periodTo': 'Period To',
      'amount': 'Amount',
      'mode': 'Mode',
      'transactionNo': 'Transaction No.',
      'status': 'Status',
    },
    fields: [
      EntryField('receiptId', 'Development Receipt ID', section: 'Receipt'),
      EntryField('bookingId', 'Booking ID', section: 'Receipt'),
      EntryField('amount', 'Receipt Amount', numeric: true, section: 'Receipt'),
      EntryField(
        'mode',
        'Payment Mode',
        section: 'Receipt',
        options: paymentModes,
      ),
      EntryField(
        'date',
        'Receipt Date',
        section: 'Receipt',
        type: EntryFieldType.date,
      ),
    ],
  ),
  _TransactionScreenSpec(
    name: 'Add Maint. Receipt',
    aliases: ['Maintenance Receipt', 'Add Maintenance Receipt'],
    description: 'Record a maintenance receipt for a booking and period.',
    icon: Icons.home_repair_service_rounded,
    resource: 'reports/maintenance-receipts',
    saveResource: 'payments',
    actionLabel: 'Add maintenance receipt',
    columns: {
      'receiptNo': 'Receipt',
      'date': 'Date',
      'project': 'Project',
      'customer': 'Customer',
      'booking': 'Booking',
      'plot': 'Plot',
      'agent': 'Agent',
      'periodFrom': 'Period From',
      'periodTo': 'Period To',
      'amount': 'Amount',
      'mode': 'Mode',
      'transactionNo': 'Transaction No.',
      'status': 'Status',
    },
    fields: [
      EntryField('projectId', 'Project', section: 'Booking'),
      EntryField('agentId', 'Agent', section: 'Booking'),
      EntryField('customerId', 'Customer', section: 'Booking'),
      EntryField('bookingId', 'Booking ID', section: 'Receipt'),
      EntryField('amount', 'Receipt Amount', numeric: true, section: 'Receipt'),
      EntryField(
        'mode',
        'Payment Mode',
        section: 'Receipt',
        options: paymentModes,
      ),
      EntryField(
        'periodFrom',
        'Period From',
        section: 'Coverage period',
        type: EntryFieldType.date,
      ),
      EntryField(
        'periodTo',
        'Period To',
        section: 'Coverage period',
        type: EntryFieldType.date,
      ),
      EntryField(
        'date',
        'Receipt Date',
        section: 'Receipt',
        type: EntryFieldType.date,
      ),
      EntryField(
        'transactionNo',
        'Bank / Transaction No.',
        required: false,
        section: 'Payment reference',
      ),
    ],
  ),
  _TransactionScreenSpec(
    name: 'Name Transfer Req.',
    aliases: ['Name Transfer', 'Name Transfer Request'],
    description:
        'Request a booking ownership transfer with full new-customer and nominee details.',
    icon: Icons.person_add_alt_1_rounded,
    resource: 'bookings',
    actionLabel: 'New name transfer request',
    columns: {
      'bookingNo': 'Booking ID',
      'customer': 'Customer name',
      'agent': 'Agent',
      'project': 'Project',
      'plot': 'Plot',
      'status': 'Status',
    },
    fields: [
      EntryField('bookingId', 'Booking ID', section: 'Booking'),
      EntryField('customerName', 'Customer Name', section: 'New customer'),
      EntryField(
        'agentName',
        'Agent Name',
        required: false,
        section: 'Booking',
      ),
      EntryField(
        'address',
        'Address',
        section: 'New customer',
        type: EntryFieldType.multiline,
      ),
      EntryField('city', 'City', section: 'New customer'),
      EntryField('state', 'State', section: 'New customer'),
      EntryField('pinCode', 'Pincode', section: 'New customer'),
      EntryField(
        'phone',
        'Mobile 1',
        section: 'Contact',
        type: EntryFieldType.phone,
      ),
      EntryField(
        'alternatePhone',
        'Mobile 2',
        required: false,
        section: 'Contact',
        type: EntryFieldType.phone,
      ),
      EntryField(
        'email',
        'Email',
        required: false,
        section: 'Contact',
        type: EntryFieldType.email,
      ),
      EntryField(
        'birthDate',
        'Birth Date',
        required: false,
        section: 'KYC',
        type: EntryFieldType.date,
      ),
      EntryField('pan', 'PAN No.', required: false, section: 'KYC'),
      EntryField('aadhar', 'Aadhaar No.', required: false, section: 'KYC'),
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
    ],
  ),
  _TransactionScreenSpec(
    name: 'Manage Transfer Req.',
    aliases: ['Manage Transfer Request'],
    description:
        'Review pending, approved, rejected or all customer name-change requests.',
    icon: Icons.how_to_reg_rounded,
    resource: 'bookings',
    actionLabel: 'Review transfer request',
    columns: {
      'bookingNo': 'Booking ID',
      'customer': 'Customer name',
      'agent': 'Agent',
      'project': 'New customer / project',
      'status': 'Status',
    },
    fields: [
      EntryField('requestId', 'Request ID', section: 'Review'),
      EntryField('bookingId', 'Booking ID', section: 'Review'),
      EntryField(
        'status',
        'Decision',
        section: 'Review',
        options: ['pending', 'approved', 'rejected'],
      ),
      EntryField(
        'remarks',
        'Remarks',
        required: false,
        section: 'Review',
        type: EntryFieldType.multiline,
      ),
    ],
  ),
  _TransactionScreenSpec(
    name: 'Pending Amounts',
    aliases: ['Pending Amount'],
    description:
        'Add or edit booking-level pending amounts and collected balances.',
    icon: Icons.schedule_rounded,
    resource: 'bookings',
    actionLabel: 'Add pending amount',
    columns: {
      'bookedAt': 'Date',
      'customer': 'Customer',
      'agent': 'Agent',
      'plotValue': 'Amount to pay',
      'paidAmount': 'Amount paid',
      'status': 'Status',
    },
    fields: [
      EntryField('bookingId', 'Booking ID', section: 'Pending amount'),
      EntryField(
        'transactionDate',
        'Transaction Date',
        section: 'Pending amount',
        type: EntryFieldType.date,
      ),
      EntryField(
        'actualAmount',
        'Actual Amount',
        numeric: true,
        section: 'Pending amount',
      ),
      EntryField(
        'paidTillDate',
        'Paid Till Date',
        numeric: true,
        required: false,
        section: 'Pending amount',
        readOnly: true,
      ),
      EntryField(
        'amountPaid',
        'Amount Paid',
        numeric: true,
        section: 'Pending amount',
      ),
    ],
  ),
  _TransactionScreenSpec(
    name: 'Pay Balance TDS',
    aliases: ['TDS Payment', 'Pay TDS'],
    description:
        'Review agent commission, TDS due and previously paid TDS before posting the balance.',
    icon: Icons.percent_rounded,
    resource: 'commissions',
    actionLabel: 'Pay TDS',
    columns: {
      'agentId': 'Agent ID',
      'agent': 'Agent name',
      'calculatedAt': 'From / calculation date',
      'commission': 'Commission',
      'tdsAmount': 'TDS amount',
      'amount': 'Net amount',
      'status': 'Status',
    },
    fields: [
      EntryField('agentId', 'Agent ID', section: 'TDS payment'),
      EntryField(
        'fromDate',
        'From Date',
        section: 'TDS payment',
        type: EntryFieldType.date,
      ),
      EntryField(
        'toDate',
        'To Date',
        section: 'TDS payment',
        type: EntryFieldType.date,
      ),
      EntryField(
        'commission',
        'Commission',
        numeric: true,
        section: 'TDS payment',
      ),
      EntryField(
        'tdsAmount',
        'TDS Amount',
        numeric: true,
        section: 'TDS payment',
      ),
      EntryField('tdsPaid', 'TDS Paid', numeric: true, section: 'TDS payment'),
      EntryField(
        'paymentDate',
        'Payment Date',
        section: 'TDS payment',
        type: EntryFieldType.date,
      ),
      EntryField(
        'reference',
        'Payment Reference',
        required: false,
        section: 'TDS payment',
      ),
    ],
  ),
];

class TransactionWorkspacePage extends StatefulWidget {
  const TransactionWorkspacePage({
    super.key,
    required this.api,
    required this.initialWorkflow,
  });

  final ApiClient api;
  final String initialWorkflow;

  @override
  State<TransactionWorkspacePage> createState() =>
      _TransactionWorkspacePageState();
}

class _TransactionWorkspacePageState extends State<TransactionWorkspacePage> {
  int _pageSize = 20;
  final _search = TextEditingController();
  late _TransactionScreenSpec _spec;
  ApiPage? _result;
  String? _status;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _spec = _findSpec(widget.initialWorkflow);
    _load();
  }

  @override
  void didUpdateWidget(covariant TransactionWorkspacePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialWorkflow != widget.initialWorkflow) {
      _spec = _findSpec(widget.initialWorkflow);
      _search.clear();
      _status = null;
      _result = null;
      _load();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  _TransactionScreenSpec _findSpec(String name) {
    final normalized = name.trim().toLowerCase();
    return _transactionScreens.firstWhere(
      (spec) =>
          spec.name.toLowerCase() == normalized ||
          spec.aliases.any((alias) => alias.toLowerCase() == normalized),
      orElse: () => _transactionScreens.first,
    );
  }

  Future<void> _load({int page = 1, bool forceRefresh = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await widget.api.listPage(
        _spec.resource,
        query: _search.text,
        status: _status,
        page: page,
        limit: _pageSize,
        forceRefresh: forceRefresh,
      );
      if (mounted) setState(() => _result = result);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openForm([
    Map<String, dynamic>? record,
    bool previewOnly = false,
  ]) async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final initialValues = <String, dynamic>{
      for (final field in _spec.fields)
        if (field.resolvedType == EntryFieldType.date) field.keyName: today,
      ...?record,
    };
    final editing = record != null && !previewOnly;
    final values = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (context) => EntryDialog(
        title: previewOnly
            ? '${_spec.name} details'
            : editing
            ? 'Edit ${_spec.name}'
            : _spec.actionLabel,
        fields: _spec.fields,
        initialValues: initialValues,
        previewOnly: previewOnly,
      ),
    );
    if (values == null || previewOnly || !mounted) return;
    if (widget.api.readOnly) {
      _notify(
        'Form validated. The connected production database is read only, so no data was changed.',
      );
      return;
    }
    try {
      final workflowKey = _transactionWorkflowKey(_spec.name);
      final resource = _spec.saveResource;
      final existingId = record?['id']?.toString();
      if (editing &&
          workflowKey == null &&
          resource != null &&
          existingId != null &&
          existingId.isNotEmpty) {
        await widget.api.update(resource, existingId, values);
        _notify('${_spec.name} updated successfully.');
      } else if (workflowKey != null) {
        await widget.api.create('workflows/$workflowKey', values);
        _notify('${_spec.actionLabel} saved successfully.');
      } else if (resource != null) {
        await widget.api.create(resource, values);
        _notify('${_spec.actionLabel} saved successfully.');
      } else {
        throw const ApiException(
          'This transaction does not have a write mapping.',
        );
      }
      await _load(page: editing ? (_result?.page ?? 1) : 1, forceRefresh: true);
    } catch (error) {
      _notify(error.toString(), error: true);
    }
  }

  void _notify(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? const Color(0xFFB42318) : _navy,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    final rows = result?.rows ?? const <Map<String, dynamic>>[];
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        PageHeading(
          title: _spec.name,
          subtitle: _spec.description,
          action: FilledButton.icon(
            onPressed: () => _openForm(),
            icon: Icon(_spec.icon, size: 18),
            label: Text(_spec.actionLabel),
          ),
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 430,
                      child: TextField(
                        controller: _search,
                        onSubmitted: (_) => _load(page: 1),
                        decoration: const InputDecoration(
                          isDense: true,
                          hintText: 'Search live transaction data...',
                          prefixIcon: Icon(Icons.search_rounded),
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'Filter by status',
                      onSelected: (value) {
                        setState(
                          () => _status = value == '__all__' ? null : value,
                        );
                        _load(page: 1);
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: '__all__',
                          child: Text('All statuses'),
                        ),
                        PopupMenuItem(value: 'pending', child: Text('Pending')),
                        PopupMenuItem(
                          value: 'received',
                          child: Text('Received'),
                        ),
                        PopupMenuItem(
                          value: 'approved',
                          child: Text('Approved'),
                        ),
                        PopupMenuItem(value: 'booked', child: Text('Booked')),
                        PopupMenuItem(
                          value: 'confirmed',
                          child: Text('Confirmed'),
                        ),
                        PopupMenuItem(value: 'sold', child: Text('Sold')),
                        PopupMenuItem(
                          value: 'rejected',
                          child: Text('Rejected'),
                        ),
                      ],
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: _line),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.filter_list_rounded, size: 18),
                            const SizedBox(width: 7),
                            Text(
                              _status == null
                                  ? 'All statuses'
                                  : _humanize(_status!),
                            ),
                          ],
                        ),
                      ),
                    ),
                    IconButton.filledTonal(
                      onPressed: _loading
                          ? null
                          : () => _load(forceRefresh: true),
                      tooltip: 'Refresh live data',
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                    if (widget.api.readOnly)
                      const _StatusBadge(
                        'Live database · read only',
                        color: Color(0xFF175CD3),
                      ),
                  ],
                ),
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
                const SizedBox(height: 14),
                if (_loading)
                  _TableLoading(columnCount: _spec.columns.length + 1)
                else if (rows.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 56),
                    child: Column(
                      children: [
                        Icon(Icons.inbox_outlined, size: 34, color: _muted),
                        SizedBox(height: 10),
                        Text('No matching records found.'),
                      ],
                    ),
                  )
                else
                  DataTableWidget(
                    rows: rows,
                    columns: _spec.columns,
                    onAction: (action, row) {
                      if (action == 'view') _openForm(row, true);
                      if (action == 'edit') _openForm(row, false);
                      if (action == 'history') {
                        _notify(
                          'Audit history remains available for this transaction.',
                        );
                      }
                    },
                  ),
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
}

class WorkflowCatalogPage extends StatelessWidget {
  const WorkflowCatalogPage({
    super.key,
    required this.api,
    required this.group,
  });
  final ApiClient api;
  final WorkflowGroup group;

  @override
  Widget build(BuildContext context) {
    final specs = workflowSpecs[group] ?? const [];
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        PageHeading(
          title: switch (group) {
            WorkflowGroup.requests => 'Requests & approvals',
            WorkflowGroup.ownership => 'Ownership & closing',
            WorkflowGroup.cash => 'Cash & fund movement',
            WorkflowGroup.tax => 'Withdrawals & tax',
          },
          subtitle: 'Legacy workflows grouped into one focused workspace.',
          action: api.readOnly
              ? const _StatusBadge(
                  'Form preview · read only',
                  color: Color(0xFF175CD3),
                )
              : null,
        ),
        const SizedBox(height: 20),
        _ResponsiveGrid(
          maxColumns: 3,
          children: specs
              .map(
                (spec) =>
                    _WorkflowCard(api: api, spec: spec, readOnly: api.readOnly),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _WorkflowCard extends StatelessWidget {
  const _WorkflowCard({
    required this.api,
    required this.spec,
    required this.readOnly,
  });
  final ApiClient api;
  final WorkflowSpec spec;
  final bool readOnly;

  Future<void> _open(BuildContext context) async {
    final values = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (context) => EntryDialog(
        title: spec.title,
        fields: spec.fields,
        previewOnly: readOnly,
      ),
    );
    if (values == null || readOnly || !context.mounted) return;
    try {
      await api.create('workflows/${spec.keyName}', values);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${spec.title} saved successfully.')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
          backgroundColor: const Color(0xFFB42318),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => _open(context),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: _gold.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(spec.icon, color: const Color(0xFFB7791F)),
            ),
            const SizedBox(height: 15),
            Text(
              spec.title,
              style: const TextStyle(
                color: _ink,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              spec.description,
              style: const TextStyle(color: _muted, fontSize: 12, height: 1.4),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  readOnly ? 'Preview form' : 'Open form',
                  style: const TextStyle(
                    color: _navy,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_forward_rounded, color: _navy, size: 16),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class SecuritySettingsPage extends StatelessWidget {
  const SecuritySettingsPage({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      const PageHeading(
        title: 'Security settings',
        subtitle:
            'Change credentials without exposing passwords in lists or API responses.',
      ),
      const SizedBox(height: 20),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Change password',
                style: TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              const _SecurityPasswordField(label: 'Current password'),
              const SizedBox(height: 14),
              const _SecurityPasswordField(label: 'New password'),
              const SizedBox(height: 14),
              const _SecurityPasswordField(label: 'Retype new password'),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: null,
                icon: const Icon(Icons.lock_reset_rounded),
                label: const Text('Update after write mapping approval'),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _SecurityPasswordField extends StatelessWidget {
  const _SecurityPasswordField({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 560),
    child: TextField(
      obscureText: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_outline_rounded),
      ),
    ),
  );
}

class AgentsPage extends StatelessWidget {
  const AgentsPage({super.key, required this.api});
  final ApiClient api;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      const PageHeading(
        title: 'Agents & teams',
        subtitle:
            'Manage sponsor relationships, ranks, performance and downline access.',
      ),
      const SizedBox(height: 20),
      _LiveTeamPreview(api: api),
      const SizedBox(height: 14),
      ModulePage(
        title: 'Agent directory',
        subtitle: 'Search the complete team network.',
        resource: 'agents',
        addLabel: 'Add agent',
        rows: sample.agents,
        columns: const {
          'code': 'Agent ID',
          'name': 'Agent',
          'sponsor': 'Sponsor',
          'rank': 'Rank',
          'team': 'Team size',
          'business': 'Business',
          'status': 'Status',
        },
        fields: agentFields,
        api: api,
        embedded: true,
      ),
    ],
  );
}

class _LiveTeamPreview extends StatefulWidget {
  const _LiveTeamPreview({required this.api});
  final ApiClient api;

  @override
  State<_LiveTeamPreview> createState() => _LiveTeamPreviewState();
}

class _LiveTeamPreviewState extends State<_LiveTeamPreview> {
  late Future<Map<String, dynamic>> _request = widget.api.get('team/tree');

  List<Map<String, dynamic>> _lineage(Object? value) {
    final result = <Map<String, dynamic>>[];
    Object? current = value;
    while (current is List && current.isNotEmpty && result.length < 4) {
      final first = current.first;
      if (first is! Map) break;
      final agent = Map<String, dynamic>.from(first);
      result.add(agent);
      current = agent['children'];
    }
    return result;
  }

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: FutureBuilder<Map<String, dynamic>>(
        future: _request,
        builder: (context, snapshot) {
          final lineage = _lineage(snapshot.data?['data']);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.account_tree_rounded, color: _gold),
                  const SizedBox(width: 10),
                  const Text(
                    'Team lineage preview',
                    style: TextStyle(color: _ink, fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const _Shimmer(
                      child: _ShimmerBox(width: 70, height: 24, radius: 12),
                    )
                  else
                    _StatusBadge('${lineage.length} levels'),
                ],
              ),
              const SizedBox(height: 18),
              if (snapshot.connectionState == ConnectionState.waiting)
                const _Shimmer(
                  child: Row(
                    children: [
                      _ShimmerBox(width: 180, height: 66, radius: 12),
                      SizedBox(width: 24),
                      _ShimmerBox(width: 180, height: 66, radius: 12),
                    ],
                  ),
                )
              else if (snapshot.hasError)
                Row(
                  children: [
                    const Expanded(child: Text('Unable to load team tree.')),
                    TextButton.icon(
                      onPressed: () => setState(
                        () => _request = widget.api.get('team/tree'),
                      ),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Retry'),
                    ),
                  ],
                )
              else if (lineage.isEmpty)
                const Text('No sponsor lineage is available for this role.')
              else
                CrmHorizontalScroll(
                  bottomPadding: 8,
                  child: Row(
                    children: [
                      for (var index = 0; index < lineage.length; index++) ...[
                        _AgentNode(
                          name: lineage[index]['name']?.toString() ?? 'Agent',
                          rank: lineage[index]['rank']?.toString() ?? '',
                          color: index == 0 ? _gold : _navy,
                        ),
                        if (index != lineage.length - 1) const _TreeArrow(),
                      ],
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}

class _AgentNode extends StatelessWidget {
  const _AgentNode({
    required this.name,
    required this.rank,
    this.color = _navy,
  });
  final String name;
  final String rank;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: 180,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .06),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: color.withValues(alpha: .22)),
    ),
    child: Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: color,
          child: Text(
            name.substring(0, 1),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
              Text(
                rank,
                style: const TextStyle(color: _muted, fontSize: 10),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _TreeArrow extends StatelessWidget {
  const _TreeArrow();
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 8),
    child: Icon(Icons.arrow_forward_rounded, color: _gold, size: 20),
  );
}

class LiveCommissionPage extends StatefulWidget {
  const LiveCommissionPage({super.key, required this.api});
  final ApiClient api;

  @override
  State<LiveCommissionPage> createState() => _LiveCommissionPageState();
}

class _LiveCommissionPageState extends State<LiveCommissionPage> {
  int _pageSize = 20;
  int _page = 1;
  late Future<List<Object>> _request = _load();

  Future<List<Object>> _load() async {
    final values = await Future.wait<Object>([
      widget.api.listPage('commissions', page: _page, limit: _pageSize),
      widget.api.get('leaderboard'),
    ]);
    return values;
  }

  void _refresh({int? page}) => setState(() {
    if (page != null) _page = page;
    _request = _load();
  });

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Object>>(
    future: _request,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const _CommissionLoading();
      }
      if (snapshot.hasError) {
        return Center(
          child: FilledButton.icon(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh_rounded),
            label: Text('Retry: ${snapshot.error}'),
          ),
        );
      }
      final commissionPage = snapshot.data?.first as ApiPage;
      final commissions = commissionPage.rows;
      final leaderboardBody = Map<String, dynamic>.from(
        snapshot.data?[1] as Map? ?? const {},
      );
      final leaders = (leaderboardBody['data'] as List? ?? const [])
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row))
          .take(10)
          .toList();
      final totalNet = commissions.fold<num>(
        0,
        (sum, row) => sum + (num.tryParse('${row['amount']}') ?? 0),
      );
      final totalGross = commissions.fold<num>(
        0,
        (sum, row) => sum + (num.tryParse('${row['commission']}') ?? 0),
      );
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          PageHeading(
            title: 'Commissions & rewards',
            subtitle:
                'Live sponsor-chain commission records and agent ranking.',
            action: widget.api.readOnly
                ? const _StatusBadge(
                    'Calculated by legacy CRM',
                    color: Color(0xFF175CD3),
                  )
                : FilledButton.icon(
                    onPressed: () =>
                        CommissionPage(api: widget.api).calculate(context),
                    icon: const Icon(Icons.calculate_rounded),
                    label: const Text('Calculate booking'),
                  ),
          ),
          const SizedBox(height: 20),
          _ResponsiveGrid(
            maxColumns: 3,
            children: [
              MetricCard(
                label: 'Loaded commission',
                value: _formatMoney(totalGross),
                change: '${commissions.length} recent rows',
                icon: Icons.workspace_premium_rounded,
                accent: const Color(0xFF7A5AF8),
              ),
              MetricCard(
                label: 'Net after deductions',
                value: _formatMoney(totalNet),
                change: 'Role-scoped view',
                icon: Icons.verified_rounded,
                accent: const Color(0xFF027A48),
              ),
              MetricCard(
                label: 'Ranked agents',
                value: '${leaders.length}',
                change: 'Top performers loaded',
                icon: Icons.emoji_events_rounded,
                accent: const Color(0xFFD97706),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Commission statement',
                    style: TextStyle(
                      color: _ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 14),
                  DataTableWidget(
                    rows: commissions,
                    columns: const {
                      'agent': 'Beneficiary',
                      'rank': 'Rank',
                      'base': 'Realised base',
                      'rate': 'Rate %',
                      'commission': 'Gross',
                      'amount': 'Net',
                      'status': 'Status',
                    },
                  ),
                  CrmPaginationBar(
                    page: commissionPage.page,
                    pages: commissionPage.pages,
                    total: commissionPage.total,
                    pageSize: _pageSize,
                    visibleCount: commissions.length,
                    onPageChanged: (page) => _refresh(page: page),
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
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Agent leaderboard',
                    style: TextStyle(
                      color: _ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final row in leaders)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: row['position'] == 1
                            ? _gold
                            : const Color(0xFFE9EDF4),
                        child: Text(
                          '${row['position'] ?? '-'}',
                          style: const TextStyle(
                            color: _navy,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      title: Text(
                        row['name']?.toString() ?? 'Agent',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(row['rank']?.toString() ?? ''),
                      trailing: Text(
                        _formatMoney(row['businessValue']),
                        style: const TextStyle(
                          color: _ink,
                          fontWeight: FontWeight.w800,
                        ),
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
}

class CommissionPage extends StatelessWidget {
  const CommissionPage({super.key, required this.api});
  final ApiClient api;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      PageHeading(
        title: 'Commissions & rewards',
        subtitle:
            'Transparent rank-based calculations from approved customer collections.',
        action: FilledButton.icon(
          onPressed: () => calculate(context),
          icon: const Icon(Icons.calculate_rounded),
          label: const Text('Calculate booking'),
        ),
      ),
      const SizedBox(height: 20),
      const _ResponsiveGrid(
        maxColumns: 3,
        children: [
          MetricCard(
            label: 'Pending payout',
            value: '₹1.84L',
            change: 'Across 91 agents',
            icon: Icons.pending_actions_rounded,
            accent: Color(0xFFD97706),
          ),
          MetricCard(
            label: 'Paid this month',
            value: '₹6.42L',
            change: '+14.8% vs last month',
            icon: Icons.verified_rounded,
            accent: Color(0xFF027A48),
          ),
          MetricCard(
            label: 'Top team business',
            value: '₹3.42Cr',
            change: 'Aarav Shah network',
            icon: Icons.emoji_events_rounded,
            accent: Color(0xFF7A5AF8),
          ),
        ],
      ),
      const SizedBox(height: 14),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Commission statement · BK-2026-001',
                style: TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 14),
              DataTableWidget(
                rows: sample.commissions,
                columns: const {
                  'agent': 'Beneficiary',
                  'rank': 'Rank',
                  'base': 'Realised base',
                  'rate': 'Rate',
                  'commission': 'Commission',
                  'status': 'Status',
                },
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 14),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Monthly leaderboard',
                style: TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 14),
              ...sample.agents
                  .take(3)
                  .toList()
                  .asMap()
                  .entries
                  .map(
                    (entry) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: entry.key == 0
                            ? _gold
                            : const Color(0xFFE9EDF4),
                        child: Text(
                          '${entry.key + 1}',
                          style: const TextStyle(
                            color: _navy,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      title: Text(
                        entry.value['name']!,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(entry.value['rank']!),
                      trailing: Text(
                        entry.value['business']!,
                        style: const TextStyle(
                          color: _ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    ],
  );

  Future<void> calculate(BuildContext context) async {
    final controller = TextEditingController(text: 'b-101');
    final bookingId = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Calculate commission'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Booking ID'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Calculate'),
          ),
        ],
      ),
    );
    if (bookingId == null || !context.mounted) return;
    if (api.token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Sign in to calculate live commission. Preview shows the calculation design.',
          ),
        ),
      );
      return;
    }
    try {
      final result = await api.create('commissions/calculate', {
        'bookingId': bookingId,
      });
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Calculated ${(result['data'] as List).length} sponsor-chain commissions.',
            ),
          ),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }
}

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key, required this.api, required this.preview});
  final ApiClient api;
  final bool preview;
  static const reports = [
    (
      'agents',
      'Agent directory',
      'Ranks, sponsors, contact details and team structure',
      Icons.groups_rounded,
    ),
    (
      'customers',
      'Customer register',
      'Customer, KYC, assignment and contact information',
      Icons.people_alt_rounded,
    ),
    (
      'plots',
      'Plot inventory',
      'Project-wise availability, rate, value and status',
      Icons.grid_4x4_rounded,
    ),
    (
      'bookings',
      'Booking register',
      'All allotments, values, agents and collection position',
      Icons.assignment_rounded,
    ),
    (
      'payments',
      'Collection report',
      'Receipts, instalments, modes and approval status',
      Icons.receipt_long_rounded,
    ),
    (
      'commissions',
      'Commission statement',
      'Agent-wise sponsor-chain earnings and payout status',
      Icons.workspace_premium_rounded,
    ),
  ];
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      const PageHeading(
        title: 'Reports & exports',
        subtitle:
            'Download clean operational data as PDF or CSV for analysis and audit.',
      ),
      const SizedBox(height: 20),
      LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth < 700
              ? constraints.maxWidth
              : (constraints.maxWidth - 28) /
                    (constraints.maxWidth < 1100 ? 2 : 3);
          return Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              for (final report in reports)
                SizedBox(
                  width: width,
                  child: _ReportCard(
                    report: report,
                    onDownload: (format) =>
                        _download(context, report.$1, format),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );

  Future<void> _download(
    BuildContext context,
    String report,
    String format,
  ) async {
    if (preview || api.token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sign in to the API to download live report data.'),
        ),
      );
      return;
    }
    try {
      await api.downloadReport(report, format);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${format.toUpperCase()} export downloaded.')),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.report, required this.onDownload});
  final (String, String, String, IconData) report;
  final ValueChanged<String> onDownload;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _navy.withValues(alpha: .07),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(report.$4, color: _navy),
          ),
          const SizedBox(height: 15),
          Text(
            report.$2,
            style: const TextStyle(
              color: _ink,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            report.$3,
            style: const TextStyle(color: _muted, fontSize: 12, height: 1.45),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => onDownload('csv'),
                  icon: const Icon(Icons.table_view_rounded, size: 17),
                  label: const Text('CSV'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => onDownload('pdf'),
                  icon: const Icon(Icons.picture_as_pdf_rounded, size: 17),
                  label: const Text('PDF'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class AccessControlPage extends StatelessWidget {
  const AccessControlPage({super.key});
  static const roles = [
    'Admin',
    'Manager',
    'Finance',
    'Sales manager',
    'Agent',
  ];
  static const rights = [
    ('Dashboard', [true, true, true, true, true]),
    ('Projects & plots', [true, true, false, false, false]),
    ('Agents & teams', [true, true, false, true, false]),
    ('Customers', [true, true, false, true, true]),
    ('Bookings', [true, true, false, true, true]),
    ('Payments & cash', [true, true, true, false, false]),
    ('Commission rules', [true, false, true, false, false]),
    ('Reports & exports', [true, true, true, true, false]),
  ];
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      const PageHeading(
        title: 'Access control',
        subtitle:
            'Assign least-privilege permissions for administrators, managers, finance teams and agents.',
      ),
      const SizedBox(height: 20),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: CrmHorizontalScroll(
            expandToMinWidth: true,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(const Color(0xFFF2F4F7)),
              headingRowHeight: 40,
              dataRowMinHeight: 36,
              dataRowMaxHeight: 48,
              horizontalMargin: 10,
              columnSpacing: 16,
              columns: [
                const DataColumn(label: Text('MODULE')),
                ...roles.map(
                  (role) => DataColumn(label: Text(role.toUpperCase())),
                ),
              ],
              rows: rights
                  .map(
                    (right) => DataRow(
                      cells: [
                        DataCell(
                          Text(
                            right.$1,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        ...right.$2.map(
                          (allowed) => DataCell(
                            Icon(
                              allowed
                                  ? Icons.check_circle_rounded
                                  : Icons.remove_circle_outline_rounded,
                              color: allowed
                                  ? const Color(0xFF12B76A)
                                  : const Color(0xFFD0D5DD),
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ),
      const SizedBox(height: 14),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Security baseline',
                style: TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 14),
              const _SecurityLine(
                icon: Icons.password_rounded,
                title: 'Passwords are hashed',
                subtitle:
                    'Credentials are never returned by the API or displayed in agent lists.',
              ),
              const _SecurityLine(
                icon: Icons.manage_history_rounded,
                title: 'Every change is audited',
                subtitle:
                    'Create, edit, delete and commission actions retain actor and timestamp.',
              ),
              const _SecurityLine(
                icon: Icons.policy_rounded,
                title: 'Team-scoped visibility',
                subtitle:
                    'Agents only see their own downline, customers, bookings and earnings.',
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _SecurityLine extends StatelessWidget {
  const _SecurityLine({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFECFDF3),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: const Color(0xFF027A48), size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(color: _muted, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

String _humanize(String value) => value
    .split('_')
    .map(
      (part) =>
          part.isEmpty ? part : '${part[0].toUpperCase()}${part.substring(1)}',
    )
    .join(' ');
