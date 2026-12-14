import 'package:flutter/material.dart';

enum EntryFieldType {
  text,
  number,
  date,
  phone,
  email,
  multiline,
  select,
  password,
}

class EntryField {
  const EntryField(
    this.keyName,
    this.label, {
    this.numeric = false,
    this.required = true,
    this.section = 'Details',
    this.type,
    this.options = const [],
    this.hint,
    this.helperText,
    this.readOnly = false,
  });

  final String keyName;
  final String label;
  final bool numeric;
  final bool required;
  final String section;
  final EntryFieldType? type;
  final List<String> options;
  final String? hint;
  final String? helperText;
  final bool readOnly;

  EntryFieldType get resolvedType {
    if (type != null) return type!;
    if (numeric) return EntryFieldType.number;
    final key = keyName.toLowerCase();
    final title = label.toLowerCase();
    if (options.isNotEmpty) return EntryFieldType.select;
    if (key.contains('password')) return EntryFieldType.password;
    if (key.contains('email')) return EntryFieldType.email;
    if (key.contains('phone') || key.contains('mobile')) {
      return EntryFieldType.phone;
    }
    if (key.endsWith('date') ||
        key.endsWith('at') ||
        title.contains('date (yyyy-mm-dd)')) {
      return EntryFieldType.date;
    }
    if (key.contains('address') ||
        key.contains('particular') ||
        key.contains('remark') ||
        key.contains('notes') ||
        key.contains('reason')) {
      return EntryFieldType.multiline;
    }
    return EntryFieldType.text;
  }

  String? validate(String raw) {
    final value = raw.trim();
    if (required && value.isEmpty) return '$label is required.';
    if (value.isEmpty) return null;
    if (resolvedType == EntryFieldType.number && num.tryParse(value) == null) {
      return '$label must be a valid number.';
    }
    if (resolvedType == EntryFieldType.email &&
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
      return 'Enter a valid email address.';
    }
    if (resolvedType == EntryFieldType.phone &&
        !RegExp(r'^[0-9+()\-\s]{7,18}$').hasMatch(value)) {
      return 'Enter a valid mobile number.';
    }
    if (resolvedType == EntryFieldType.date &&
        DateTime.tryParse(value) == null) {
      return '$label must use YYYY-MM-DD format.';
    }
    return null;
  }

  dynamic parse(String raw) {
    final value = raw.trim();
    if (resolvedType == EntryFieldType.number) {
      return value.isEmpty ? null : num.parse(value);
    }
    return value;
  }
}

enum WorkflowGroup { requests, ownership, cash, tax }

class WorkflowSpec {
  const WorkflowSpec({
    required this.keyName,
    required this.title,
    required this.description,
    required this.icon,
    required this.fields,
  });

  final String keyName;
  final String title;
  final String description;
  final IconData icon;
  final List<EntryField> fields;
}
