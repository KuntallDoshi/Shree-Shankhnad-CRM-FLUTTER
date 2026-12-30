import 'dart:async';

import 'package:flutter/material.dart';

import '../api_client.dart';
import 'crm_shimmer.dart';

String? crmLookupResourceForField(String keyName) => switch (keyName) {
  'agentId' ||
  'assignedAgentId' ||
  'sponsorId' ||
  'fromId' ||
  'targetId' => 'agents',
  'customerId' || 'newCustomerId' || 'copyCustomerCode' => 'customers',
  'projectId' => 'projects',
  'plotId' || 'oldPlotId' || 'newPlotId' => 'plots',
  'bookingId' || 'primaryBookingId' => 'bookings',
  'userId' => 'users',
  _ => null,
};

String crmLookupCode(String resource, Map<String, dynamic> record) {
  final preferred = switch (resource) {
    'agents' || 'customers' || 'projects' => record['code'] ?? record['id'],
    'bookings' => record['bookingNo'] ?? record['accountId'] ?? record['id'],
    'plots' => record['id'] ?? record['number'],
    'users' => record['id'] ?? record['loginName'],
    _ => record['id'],
  };
  return '${preferred ?? record['id'] ?? ''}'.trim();
}

String crmLookupTitle(String resource, Map<String, dynamic> record) =>
    switch (resource) {
      'bookings' =>
        '${record['bookingNo'] ?? record['accountId'] ?? record['id'] ?? ''}'
            .trim(),
      'plots' => 'Plot ${record['number'] ?? record['id'] ?? ''}'.trim(),
      _ => '${record['name'] ?? record['loginName'] ?? record['id'] ?? ''}'
          .trim(),
    };

String crmLookupSubtitle(String resource, Map<String, dynamic> record) {
  final parts = <String>[];
  void add(String label, dynamic value) {
    final text = '${value ?? ''}'.trim();
    if (text.isNotEmpty) parts.add(label.isEmpty ? text : '$label: $text');
  }

  switch (resource) {
    case 'agents':
      add('ID', record['code'] ?? record['id']);
      add('Rank', record['rank']);
      add('', record['phone']);
      if (record['balance'] != null) add('Bal', '₹${record['balance']}');
    case 'customers':
      add('ID', record['code'] ?? record['id']);
      add('', record['phone']);
      add('City', record['city']);
      add('Agent', record['agent']);
    case 'projects':
      add('Code', record['code'] ?? record['id']);
      add('Status', record['status']);
    case 'plots':
      add('Project', record['project']);
      add('Size', record['size']);
      add('Rate', record['rate']);
      add('Status', record['status']);
    case 'bookings':
      add('Customer', record['customer']);
      add('Agent', record['agent']);
      add('Project', record['project']);
      add('Plot', record['plot']);
      if (record['plotValue'] != null) add('Value', '₹${record['plotValue']}');
    case 'users':
      add('Login', record['loginName'] ?? record['id']);
      add('Role', record['role']);
  }
  return parts.join(' · ');
}

void applyCrmLookupAutofill({
  required String fieldKey,
  required String resource,
  required Map<String, dynamic> record,
  required Map<String, TextEditingController> controllers,
}) {
  void setText(String key, dynamic value, {bool onlyIfEmpty = false}) {
    final ctrl = controllers[key];
    if (ctrl == null) return;
    if (onlyIfEmpty && ctrl.text.trim().isNotEmpty) return;
    final text = '${value ?? ''}'.trim();
    if (text.isNotEmpty) ctrl.text = text;
  }

  if (resource == 'agents') {
    setText('agent', record['name']);
    setText('agentName', record['name']);
    setText('agentPhone', record['phone']);
    if (fieldKey == 'sponsorId') {
      setText('sponsor', record['name']);
    } else {
      setText('rank', record['rank'], onlyIfEmpty: true);
    }
  } else if (resource == 'customers') {
    if (fieldKey == 'copyCustomerCode') {
      for (final key in const [
        'name',
        'birthDate',
        'phone',
        'alternatePhone',
        'email',
        'address',
        'city',
        'state',
        'pinCode',
        'pan',
        'aadhar',
        'nomineeName',
        'nomineeRelation',
        'nomineeBirthDate',
      ]) {
        setText(key, record[key]);
      }
      setText('sponsorId', record['assignedAgentId'], onlyIfEmpty: true);
    } else {
      setText('customer', record['name']);
      setText('customerName', record['name']);
      setText('phone', record['phone'], onlyIfEmpty: true);
      setText('alternatePhone', record['alternatePhone'], onlyIfEmpty: true);
      setText('email', record['email'], onlyIfEmpty: true);
      setText('address', record['address'], onlyIfEmpty: true);
      setText('city', record['city'], onlyIfEmpty: true);
      setText('state', record['state'], onlyIfEmpty: true);
      setText('pinCode', record['pinCode'], onlyIfEmpty: true);
      setText('pan', record['pan'], onlyIfEmpty: true);
      setText('aadhar', record['aadhar'], onlyIfEmpty: true);
      setText('nomineeName', record['nomineeName'], onlyIfEmpty: true);
      setText('nomineeRelation', record['nomineeRelation'], onlyIfEmpty: true);
      setText(
        'nomineeBirthDate',
        record['nomineeBirthDate'],
        onlyIfEmpty: true,
      );
      setText('agentId', record['assignedAgentId'], onlyIfEmpty: true);
    }
  } else if (resource == 'projects') {
    setText('project', record['name']);
    setText('projectName', record['name']);
  } else if (resource == 'plots') {
    if (fieldKey != 'oldPlotId') {
      setText('plot', record['number']);
      setText('size', record['size']);
      setText('rate', record['rate']);
      setText('value', record['value']);
      if (fieldKey == 'plotId') {
        setText('plotValue', record['value']);
        setText('projectId', record['projectId'], onlyIfEmpty: true);
        setText('project', record['project'], onlyIfEmpty: true);
      }
    }
  } else if (resource == 'bookings') {
    setText('booking', record['bookingNo'] ?? record['accountId']);
    setText('customerId', record['customerId'], onlyIfEmpty: false);
    setText('customer', record['customer']);
    setText('agentId', record['agentId'], onlyIfEmpty: false);
    setText('agent', record['agent']);
    setText('projectId', record['projectId'], onlyIfEmpty: false);
    setText('project', record['project']);
    setText('plotId', record['plotId'], onlyIfEmpty: false);
    setText('oldPlotId', record['plotId'], onlyIfEmpty: false);
    setText('plot', record['plot']);
    setText('plotValue', record['plotValue'], onlyIfEmpty: true);
  } else if (resource == 'users') {
    setText('userName', record['name'] ?? record['loginName']);
    setText('loginName', record['loginName']);
  }
}

class CrmLookupField extends StatefulWidget {
  const CrmLookupField({
    super.key,
    required this.api,
    required this.resource,
    required this.controller,
    required this.label,
    this.hint,
    this.helperText,
    this.readOnly = false,
    this.isDense = false,
    this.projectIdFilter,
    this.onResolved,
  });

  final ApiClient api;
  final String resource;
  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? helperText;
  final bool readOnly;
  final bool isDense;
  final String? Function()? projectIdFilter;
  final ValueChanged<Map<String, dynamic>>? onResolved;

  @override
  State<CrmLookupField> createState() => _CrmLookupFieldState();
}

class _CrmLookupFieldState extends State<CrmLookupField> {
  final LayerLink _layerLink = LayerLink();
  final FocusNode _focusNode = FocusNode();
  final GlobalKey _fieldKey = GlobalKey();
  OverlayEntry? _overlay;
  Timer? _debounce;
  List<Map<String, dynamic>> _options = const [];
  Map<String, dynamic>? _resolved;
  bool _loading = false;
  bool _notFound = false;
  bool _suppressNextSearch = false;
  int _requestSeq = 0;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
    if (widget.controller.text.trim().isNotEmpty) {
      unawaited(_lookupExact(widget.controller.text.trim(), autofill: false));
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _removeOverlay();
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus) {
      if (!widget.readOnly) {
        _search(widget.controller.text.trim());
      }
    } else {
      final text = widget.controller.text.trim();
      Future<void>.delayed(const Duration(milliseconds: 180), () {
        if (!mounted || _focusNode.hasFocus) return;
        _removeOverlay();
        if (text.isNotEmpty &&
            (_resolved == null ||
                crmLookupCode(widget.resource, _resolved!).toLowerCase() !=
                    text.toLowerCase())) {
          unawaited(_lookupExact(text, autofill: true));
        }
      });
    }
  }

  String _buildQuery(String basePath, String value) {
    final params = <String, String>{};
    if (basePath == 'q') {
      if (value.isNotEmpty) params['q'] = value;
      params['limit'] = '25';
    } else {
      params['exact'] = value;
    }
    final proj = widget.projectIdFilter?.call()?.trim() ?? '';
    if (widget.resource == 'plots' && proj.isNotEmpty) {
      params['projectId'] = proj;
    }
    final query = Uri(queryParameters: params).query;
    return 'lookup/${widget.resource}${query.isEmpty ? '' : '?$query'}';
  }

  Future<void> _search(String query) async {
    if (widget.readOnly || widget.api.token == null) return;
    final seq = ++_requestSeq;
    setState(() => _loading = true);
    _showOrUpdateOverlay();
    try {
      final response = await widget.api.get(_buildQuery('q', query));
      if (!mounted || seq != _requestSeq) return;
      final raw = response['data'];
      _options = raw is List
          ? raw
                .whereType<Map>()
                .map((row) => Map<String, dynamic>.from(row))
                .toList()
          : const [];
    } catch (_) {
      if (!mounted || seq != _requestSeq) return;
      _options = const [];
    } finally {
      if (mounted && seq == _requestSeq) {
        setState(() => _loading = false);
        _showOrUpdateOverlay();
      }
    }
  }

  Future<void> _lookupExact(String code, {bool autofill = true}) async {
    if (widget.api.token == null || code.isEmpty) return;
    final seq = ++_requestSeq;
    try {
      final response = await widget.api.get(_buildQuery('exact', code));
      if (!mounted || seq != _requestSeq) return;
      final data = response['data'];
      if (data is Map) {
        final record = Map<String, dynamic>.from(data);
        setState(() {
          _resolved = record;
          _notFound = false;
        });
        if (autofill) widget.onResolved?.call(record);
      }
    } on ApiException catch (error) {
      if (!mounted || seq != _requestSeq) return;
      if (error.statusCode == 404) {
        setState(() {
          _resolved = null;
          _notFound = true;
        });
      }
    } catch (_) {
      // Keep manual text untouched on transient errors.
    }
  }

  void _selectRecord(Map<String, dynamic> record) {
    final code = crmLookupCode(widget.resource, record);
    _suppressNextSearch = true;
    widget.controller.text = code;
    widget.controller.selection = TextSelection.collapsed(offset: code.length);
    setState(() {
      _resolved = record;
      _notFound = false;
    });
    _removeOverlay();
    widget.onResolved?.call(record);
    _focusNode.unfocus();
  }

  void _onChanged(String value) {
    if (_suppressNextSearch) {
      _suppressNextSearch = false;
      return;
    }
    setState(() {
      _notFound = false;
      if (value.trim().isEmpty) _resolved = null;
    });
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 220), () {
      if (!mounted) return;
      final trimmed = value.trim();
      _search(trimmed);
    });
  }

  void _showOrUpdateOverlay() {
    if (!mounted || !_focusNode.hasFocus) return;
    if (_overlay != null) {
      _overlay!.markNeedsBuild();
      return;
    }
    final overlayState = Overlay.maybeOf(context);
    if (overlayState == null) return;
    _overlay = OverlayEntry(builder: (_) => _buildOverlay());
    overlayState.insert(_overlay!);
  }

  void _removeOverlay() {
    _overlay?.remove();
    _overlay = null;
  }

  Widget _buildOverlay() {
    final box = _fieldKey.currentContext?.findRenderObject() as RenderBox?;
    final width = (box?.size.width ?? 320).clamp(260.0, 520.0);
    return Positioned(
      width: width,
      child: CompositedTransformFollower(
        link: _layerLink,
        showWhenUnlinked: false,
        offset: Offset(0, (box?.size.height ?? 48) + 4),
        child: Material(
          elevation: 8,
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
          child: Container(
            constraints: const BoxConstraints(maxHeight: 280),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFD0D5DD)),
            ),
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: CrmTableSkeleton(
                      rows: 3,
                      rowHeight: 36,
                      showHeader: false,
                    ),
                  )
                : _options.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: Text(
                      'No matching records found. Try searching by name, code, ID, or mobile.',
                      style: TextStyle(color: Color(0xFF475467), fontSize: 13),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    shrinkWrap: true,
                    itemCount: _options.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, color: Color(0xFFEAECF0)),
                    itemBuilder: (_, index) {
                      final record = _options[index];
                      final title = crmLookupTitle(widget.resource, record);
                      final code = crmLookupCode(widget.resource, record);
                      final subtitle = crmLookupSubtitle(
                        widget.resource,
                        record,
                      );
                      return InkWell(
                        onTap: () => _selectRecord(record),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      title.isEmpty ? code : title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Color(0xFF101828),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  if (code.isNotEmpty) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEFF6FF),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        code,
                                        style: const TextStyle(
                                          color: Color(0xFF175CD3),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (subtitle.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF475467),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolved = _resolved;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        CompositedTransformTarget(
          link: _layerLink,
          child: TextField(
            key: _fieldKey,
            controller: widget.controller,
            focusNode: _focusNode,
            readOnly: widget.readOnly,
            onChanged: _onChanged,
            onSubmitted: (value) {
              _removeOverlay();
              unawaited(_lookupExact(value.trim(), autofill: true));
            },
            decoration: InputDecoration(
              labelText: widget.label,
              hintText: widget.hint ?? 'Type ID, code, name or mobile...',
              helperText: widget.helperText,
              isDense: widget.isDense,
              prefixIcon: const Icon(Icons.search_rounded, size: 19),
              suffixIcon: widget.readOnly
                  ? null
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.controller.text.isNotEmpty)
                          IconButton(
                            tooltip: 'Clear',
                            iconSize: 17,
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              widget.controller.clear();
                              setState(() {
                                _resolved = null;
                                _notFound = false;
                              });
                              if (_focusNode.hasFocus) _search('');
                            },
                          ),
                        IconButton(
                          tooltip: 'Search & select',
                          iconSize: 20,
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.arrow_drop_down_rounded),
                          onPressed: () {
                            _focusNode.requestFocus();
                            _search(widget.controller.text.trim());
                          },
                        ),
                      ],
                    ),
            ),
          ),
        ),
        if (resolved != null) ...[
          const SizedBox(height: 5),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF3),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFABEFC6)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  size: 15,
                  color: Color(0xFF067647),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${crmLookupTitle(widget.resource, resolved)}'
                    '${crmLookupSubtitle(widget.resource, resolved).isEmpty ? '' : ' · ${crmLookupSubtitle(widget.resource, resolved)}'}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF067647),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ] else if (_notFound) ...[
          const SizedBox(height: 5),
          const Text(
            'No matching record found for that ID/code.',
            style: TextStyle(
              color: Color(0xFFB42318),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}
