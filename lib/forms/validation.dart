import 'form_models.dart';

final _emailRe = RegExp(
    r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+$");
final _phoneRe = RegExp(r'^\+?[0-9]{7,15}$');
final _dateRe = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

String? validateField(FieldSpec f, Values values, Set<String> consents, {DateTime? now}) {
  final raw = values[f.id] ?? '';
  final v = f.kind == FieldKind.multiChoice ? raw : raw.trim();

  if (v.isEmpty) {
    if (!f.isRequired(values, consents)) return null;
    return switch (f.kind) {
      FieldKind.choice => 'Select one option for "${f.label}".',
      FieldKind.multiChoice => 'Select at least one option for "${f.label}".',
      _ => '"${f.label}" is required.',
    };
  }

  switch (f.kind) {
    case FieldKind.email:
      if (v.length > 254 || !_emailRe.hasMatch(v)) {
        return 'Enter a valid email address, for example name@example.com.';
      }
    case FieldKind.phone:
      final digits = v.replaceAll(RegExp(r'[\s\-().]'), '');
      if (!_phoneRe.hasMatch(digits)) {
        return 'Enter a phone number with 7 to 15 digits, optionally starting with +.';
      }
    case FieldKind.date:
      final m = _dateRe.firstMatch(v);
      if (m == null) return 'Enter the date as YYYY-MM-DD.';
      final y = int.parse(m[1]!), mo = int.parse(m[2]!), d = int.parse(m[3]!);
      final parsed = DateTime.utc(y, mo, d);
      if (parsed.year != y || parsed.month != mo || parsed.day != d) {
        return 'That date does not exist.';
      }
      final today = (now ?? DateTime.now()).toUtc();
      if (parsed.isAfter(DateTime.utc(today.year, today.month, today.day))) {
        return 'The date cannot be in the future.';
      }
    case FieldKind.choice:
      if (!f.options.contains(v)) return 'Choose one of the listed options.';
    case FieldKind.multiChoice:
      if (!multiValues(v).every(f.options.contains)) return 'Choose only from the listed options.';
    case FieldKind.text:
    case FieldKind.multiline:
      break;
  }

  if (f.kind != FieldKind.choice && f.kind != FieldKind.multiChoice) {
    if (f.minLength > 0 && v.length < f.minLength) {
      return '"${f.label}" needs at least ${f.minLength} characters (now ${v.length}).';
    }
    if (v.length > f.maxLength) {
      return '"${f.label}" can have at most ${f.maxLength} characters (now ${v.length}).';
    }
  }
  return null;
}

Map<String, String> validateForm(FormSpec spec, Values values, Set<String> consents, {DateTime? now}) {
  final errors = <String, String>{};
  for (final f in spec.fields) {
    final e = validateField(f, values, consents, now: now);
    if (e != null) errors[f.id] = e;
  }
  for (final c in spec.consents) {
    if (c.required && !consents.contains(c.id)) {
      errors[c.id] = 'This confirmation is required before you can submit.';
    }
  }
  return errors;
}

Map<String, Object?> buildPayload(FormSpec spec, Values values, Set<String> consents, DateTime now) => {
      'form': spec.id,
      'submitted_at': now.toUtc().toIso8601String(),
      'fields': {
        for (final f in spec.fields)
          if ((values[f.id] ?? '').trim().isNotEmpty)
            f.id: f.kind == FieldKind.multiChoice ? multiValues(values[f.id]!).toList() : values[f.id]!.trim(),
      },
      'consents': {for (final c in spec.consents) c.id: consents.contains(c.id)},
    };

String makeReference(FormSpec spec, DateTime now) {
  final n = now.toUtc();
  String two(int i) => i.toString().padLeft(2, '0');
  final tail = (n.microsecondsSinceEpoch % 0x1000000).toRadixString(36).toUpperCase().padLeft(5, '0');
  return '${spec.refPrefix}-${n.year}${two(n.month)}${two(n.day)}-$tail';
}
