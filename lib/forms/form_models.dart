enum FieldKind { text, email, phone, multiline, date, choice, multiChoice }

typedef Values = Map<String, String>;

typedef RequiredWhen = bool Function(Values values, Set<String> consents);

class FieldSpec {
  final String id, label;
  final FieldKind kind;
  final bool required;
  final RequiredWhen? requiredWhen;
  final List<String> options;
  final int minLength, maxLength;
  final String? helper, hint;

  const FieldSpec({
    required this.id,
    required this.label,
    this.kind = FieldKind.text,
    this.required = false,
    this.requiredWhen,
    this.options = const [],
    this.minLength = 0,
    this.maxLength = 200,
    this.helper,
    this.hint,
  });

  bool isRequired(Values values, Set<String> consents) =>
      required || (requiredWhen?.call(values, consents) ?? false);
}

class ConsentSpec {
  final String id, text;
  final bool required;
  final String? linkLabel, linkRoute;
  const ConsentSpec({
    required this.id,
    required this.text,
    this.required = true,
    this.linkLabel,
    this.linkRoute,
  });
}

class FormSpec {
  final String id, route, title, subtitle, intro, refPrefix, submitLabel;
  final List<(String, String)> disclosures; // (heading, body)
  final List<FieldSpec> fields;
  final List<ConsentSpec> consents;

  const FormSpec({
    required this.id,
    required this.route,
    required this.title,
    required this.subtitle,
    required this.intro,
    required this.refPrefix,
    required this.disclosures,
    required this.fields,
    required this.consents,
    this.submitLabel = 'Submit',
  });
}

const multiSeparator = '|';

Set<String> multiValues(String raw) =>
    raw.isEmpty ? <String>{} : raw.split(multiSeparator).toSet();

String joinMulti(Iterable<String> v) => v.join(multiSeparator);
