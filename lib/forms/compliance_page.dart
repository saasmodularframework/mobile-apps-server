import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter/widgets.dart';
import 'package:line_icons/line_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../routes.dart';
import '../services/db_service.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';
import '../widgets/breadcrumb.dart';
import '../widgets/metal_form.dart';
import '../widgets/page_shell.dart';
import 'compliance_config.dart';
import 'form_models.dart';
import 'form_widgets.dart';
import 'validation.dart';

enum FormStatus { editing, submitting, submitted, failed }

class CompliancePage extends StatefulWidget {
  final FormSpec spec;
  const CompliancePage({super.key, required this.spec});

  @override
  State<CompliancePage> createState() => _CompliancePageState();
}

class _CompliancePageState extends State<CompliancePage> {
  FormSpec get spec => widget.spec;

  final Values _values = {};
  final Set<String> _consents = {};
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, FocusNode> _focus = {};
  Map<String, String> _errors = {};
  bool _attempted = false;
  FormStatus _status = FormStatus.editing;
  String? _reference;
  DateTime? _submittedAt;
  String? _failure;

  @override
  void initState() {
    super.initState();
    for (final f in spec.fields) {
      _focus[f.id] = FocusNode(debugLabel: f.id);
      if (f.kind != FieldKind.choice && f.kind != FieldKind.multiChoice) {
        _controllers[f.id] = TextEditingController();
      }
    }
    for (final c in spec.consents) {
      _focus[c.id] = FocusNode(debugLabel: c.id);
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    for (final n in _focus.values) {
      n.dispose();
    }
    super.dispose();
  }

  void _revalidate() {
    if (_attempted) {
      _errors = validateForm(spec, _values, _consents);
    }
  }

  void _setValue(String id, String v) => setState(() {
        _values[id] = v;
        _revalidate();
      });

  void _toggleConsent(String id) => setState(() {
        if (_consents.contains(id)) {
          _consents.remove(id);
        } else {
          _consents.add(id);
        }
        _revalidate();
      });

  Future<void> _saveSubmission(String ref, DateTime now) async {
    final payload = buildPayload(spec, _values, _consents, now);

    await Db.addSubmission(ref, spec.id, payload);
  }

  Future<void> _submit() async {
    if (_status == FormStatus.submitting) return;
    setState(() {
      _attempted = true;
      _errors = validateForm(spec, _values, _consents);
    });
    if (_errors.isNotEmpty) {
      _focus[_errors.keys.first]?.requestFocus();
      return;
    }

    final now = DateTime.now();
    final ref = makeReference(spec, now);
    setState(() {
      _status = FormStatus.submitting;
      _failure = null;
    });

    try {
      await _saveSubmission(ref, now);
      if (!mounted) return;
      setState(() {
        _status = FormStatus.submitted;
        _reference = ref;
        _submittedAt = now;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _status = FormStatus.failed;
        _failure =
            'Your submission could not be saved ($e). Your answers are still here, so you can try again.';
      });
    }
  }

  void _reset() => setState(() {
        _values.clear();
        _consents.clear();
        for (final c in _controllers.values) {
          c.clear();
        }
        _errors = {};
        _attempted = false;
        _status = FormStatus.editing;
        _reference = null;
        _submittedAt = null;
        _failure = null;
      });

  String get _summaryText {
    final b = StringBuffer('${spec.title}\nReference: $_reference\n');
    for (final f in spec.fields) {
      final v = (_values[f.id] ?? '').trim();
      if (v.isNotEmpty) {
        final formatted =
            f.kind == FieldKind.multiChoice ? multiValues(v).join('; ') : v;
        b.writeln('${f.label}: $formatted');
      }
    }
    return b.toString();
  }

  Future<void> _sendByEmail() async {
    await launchUrl(
      Uri(
        scheme: 'mailto',
        path: kComplianceEmail,
        queryParameters: {
          'subject': '[$_reference] ${spec.title}',
          'body': _summaryText,
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PageShell(
        title: spec.title,
        crumbs: [const Crumb('Home', Routes.home), Crumb(spec.title)],
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppHeading(spec.title, subtitle: spec.subtitle, size: 28),
                FormLinks(current: spec.route),
                const SizedBox(height: 16),
                if (_status == FormStatus.submitted)
                  _receipt()
                else
                  ..._form(),
              ],
            ),
          ),
        ),
      );

  List<Widget> _form() {
    final submitting = _status == FormStatus.submitting;
    return [
      txt(spec.intro, height: 1.55),
      const SizedBox(height: 14),
      _disclosures(),
      const SizedBox(height: 18),
      if (_errors.isNotEmpty)
        _banner(
          'Please fix ${_errors.length} ${_errors.length == 1 ? 'problem' : 'problems'} before submitting.',
          _errors.values.toList(),
        ),
      if (_status == FormStatus.failed && _failure != null)
        _banner(_failure!, const []),
      Semantics(
        container: true,
        explicitChildNodes: true,
        label: '${spec.title} form',
        child: AppFrame(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final f in spec.fields) _field(f),
              const SizedBox(height: 4),
              txt(
                'CONFIRMATIONS',
                size: 11,
                spacing: 3,
                weight: FontWeight.w700,
                color: AppColors.light,
              ),
              const SizedBox(height: 10),
              for (final c in spec.consents)
                ConsentBlock(
                  text: c.text,
                  required: c.required,
                  checked: _consents.contains(c.id),
                  focusNode: _focus[c.id]!,
                  error: _errors[c.id],
                  linkLabel: c.linkLabel,
                  linkRoute: c.linkRoute,
                  onTap: () => _toggleConsent(c.id),
                ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    MetalAction(
                      submitting
                          ? 'Submitting...'
                          : (_status == FormStatus.failed
                              ? 'Try again'
                              : spec.submitLabel),
                      isDefaultAction: true,
                      onPressed: submitting ? null : _submit,
                    ),
                    MetalAction(
                      'Clear form',
                      onPressed: submitting ? null : _reset,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ];
  }

  Widget _field(FieldSpec f) {
    final required = f.isRequired(_values, _consents);
    if (f.kind == FieldKind.choice || f.kind == FieldKind.multiChoice) {
      return ChoiceBlock(
        spec: f,
        required: required,
        value: _values[f.id] ?? '',
        focusNode: _focus[f.id]!,
        error: _errors[f.id],
        onChanged: (v) => _setValue(f.id, v),
      );
    }
    return TextFieldBlock(
      spec: f,
      required: required,
      controller: _controllers[f.id]!,
      focusNode: _focus[f.id]!,
      error: _errors[f.id],
      onChanged: (v) => _setValue(f.id, v),
    );
  }

  Widget _disclosures() => AppFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            txt(
              'HOW YOUR DATA IS USED',
              size: 11,
              spacing: 3,
              weight: FontWeight.w700,
              color: AppColors.light,
            ),
            for (final d in spec.disclosures) ...[
              const SizedBox(height: 10),
              txt(d.$1, size: 13, weight: FontWeight.w700),
              const SizedBox(height: 2),
              txt(d.$2, size: 12, height: 1.5),
            ],
          ],
        ),
      );

  Widget _banner(String headline, List<String> items) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Semantics(
          liveRegion: true,
          container: true,
          label: 'Error: $headline ${items.join(' ')}',
          excludeSemantics: true,
          child: AppFrame(
            border: formErrorColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      LineIcons.exclamationTriangle,
                      size: 18,
                      color: formErrorColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: txt(
                        headline,
                        size: 13,
                        weight: FontWeight.w700,
                        color: formErrorColor,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
                for (final i in items)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, left: 26),
                    child: txt('\u2022 $i', size: 12, height: 1.4),
                  ),
              ],
            ),
          ),
        ),
      );

  Widget _receipt() {
    final at = _submittedAt!.toLocal();
    String two(int i) => i.toString().padLeft(2, '0');
    final stamp =
        '${at.year}-${two(at.month)}-${two(at.day)} ${two(at.hour)}:${two(at.minute)}';
    return Semantics(
      liveRegion: true,
      container: true,
      label: 'Submission received. Your reference is $_reference.',
      child: AppFrame(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(LineIcons.checkCircle, size: 22, color: AppColors.bronze),
                const SizedBox(width: 10),
                Expanded(
                  child: txt(
                    'Submission received',
                    size: 18,
                    weight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            txt('Your reference', size: 11, spacing: 3, color: AppColors.light),
            const SizedBox(height: 4),
            Semantics(
              label: 'Reference $_reference',
              child: txt(
                _reference!,
                size: 22,
                weight: FontWeight.w700,
                spacing: 2,
                color: AppColors.bronze,
              ),
            ),
            const SizedBox(height: 4),
            txt('Recorded $stamp', size: 12, color: AppColors.light),
            const SizedBox(height: 14),
            txt(
              'Keep this reference when you contact us about this ${spec.title.toLowerCase()}. '
              'It was saved in this browser\u2019s local database; it has not been sent to a services.',
              size: 13,
              height: 1.55,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                MetalAction(
                  'Copy receipt',
                  onPressed: () =>
                      Clipboard.setData(ClipboardData(text: _summaryText)),
                ),
                if (kComplianceEmail.isNotEmpty)
                  MetalAction(
                    'Send by email',
                    isDefaultAction: true,
                    onPressed: _sendByEmail,
                  ),
                MetalAction('Submit another', onPressed: _reset),
                MetalAction(
                  'Home',
                  onPressed: () => navigate(context, Routes.home),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}