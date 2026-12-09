import 'package:flutter/services.dart' show TextInputType;
import 'package:flutter/widgets.dart';
import 'package:line_icons/line_icons.dart';

import '../app_state.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';
import '../widgets/metal_form.dart';
import 'form_models.dart';

/// Error colour that keeps contrast in both themes.
Color get formErrorColor => AppState.dark.value ? const Color(0xFFFF8A80) : const Color(0xFFB3261E);

/// Visible label. A trailing * marks required fields; the semantics say "required".
class FieldLabel extends StatelessWidget {
  final String label;
  final bool required;
  const FieldLabel(this.label, {super.key, this.required = false});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text.rich(
            TextSpan(children: [
              TextSpan(text: label),
              if (required) TextSpan(text: '  *', style: TextStyle(color: formErrorColor, fontWeight: FontWeight.w700)),
            ]),
            style: appStyle(size: 13, weight: FontWeight.w700, spacing: 0.5),
          ),
        ),
      );
}

/// Error message announced by screen readers (live region). Uses an icon and
/// the word "Error", so it is not conveyed by colour alone.
class FieldError extends StatelessWidget {
  final String? message;
  const FieldError(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    final m = message;
    if (m == null) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      label: 'Error: $m',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(LineIcons.exclamationTriangle, size: 16, color: formErrorColor),
            const SizedBox(width: 6),
            Expanded(child: txt(m, size: 12, color: formErrorColor, height: 1.4)),
          ],
        ),
      ),
    );
  }
}

/// Helper text under a field.
class FieldHelper extends StatelessWidget {
  final String? text;
  const FieldHelper(this.text, {super.key});

  @override
  Widget build(BuildContext context) => text == null
      ? const SizedBox.shrink()
      : Padding(padding: const EdgeInsets.only(top: 6), child: txt(text!, size: 11, color: AppColors.light, height: 1.4));
}

/// Typed text input (text, email, phone, date, multiline) with label, helper and error.
class TextFieldBlock extends StatelessWidget {
  final FieldSpec spec;
  final bool required;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String? error;
  final ValueChanged<String> onChanged;

  const TextFieldBlock({
    super.key,
    required this.spec,
    required this.required,
    required this.controller,
    required this.focusNode,
    required this.error,
    required this.onChanged,
  });

  TextInputType get _keyboard => switch (spec.kind) {
        FieldKind.email => TextInputType.emailAddress,
        FieldKind.phone => TextInputType.phone,
        FieldKind.date => TextInputType.datetime,
        FieldKind.multiline => TextInputType.multiline,
        _ => TextInputType.text,
      };

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Semantics(
          container: true,
          label: '${spec.label}${required ? ', required' : ', optional'}',
          hint: error == null ? spec.helper : 'Error: $error',
          textField: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FieldLabel(spec.label, required: required),
              MetalField(
                label: spec.label,
                showLabel: false,
                controller: controller,
                focusNode: focusNode,
                keyboardType: _keyboard,
                maxLength: spec.maxLength,
                hintText: spec.hint,
                maxLines: spec.kind == FieldKind.multiline ? 5 : 1,
                onChanged: onChanged,
              ),
              FieldHelper(spec.helper),
              FieldError(error),
            ],
          ),
        ),
      );
}

/// One focusable, keyboard-operable option (radio-like or checkbox-like).
class ToggleOption extends StatefulWidget {
  final String label;
  final bool selected;
  final bool checkbox;
  final FocusNode? focusNode;
  final VoidCallback onTap;
  final Widget? trailing;

  const ToggleOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.checkbox = false,
    this.focusNode,
    this.trailing,
  });

  @override
  State<ToggleOption> createState() => _ToggleOptionState();
}

class _ToggleOptionState extends State<ToggleOption> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final on = widget.selected;
    return FocusableActionDetector(
      focusNode: widget.focusNode,
      mouseCursor: SystemMouseCursors.click,
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
          widget.onTap();
          return null;
        }),
      },
      child: Semantics(
        checked: on,
        inMutuallyExclusiveGroup: widget.checkbox ? null : true,
        label: widget.label,
        onTap: widget.onTap,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: on ? AppColors.bronze.withValues(alpha: 0.22) : AppColors.navy,
              borderRadius: BorderRadius.circular(widget.checkbox ? 4 : 8),
              border: Border.all(color: _focused ? AppColors.cream : AppColors.light, width: _focused ? 3 : 1.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                MetalSwitch(value: on),
                const SizedBox(width: 10),
                Flexible(child: txt(widget.label, size: 13, height: 1.35)),
                if (widget.trailing != null) widget.trailing!,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Single-choice (radio group) or multi-choice (checkbox group) field.
class ChoiceBlock extends StatelessWidget {
  final FieldSpec spec;
  final bool required;
  final String value; // multi: joined with multiSeparator
  final FocusNode focusNode; // goes to the first option
  final String? error;
  final ValueChanged<String> onChanged;

  const ChoiceBlock({
    super.key,
    required this.spec,
    required this.required,
    required this.value,
    required this.focusNode,
    required this.error,
    required this.onChanged,
  });

  bool get _multi => spec.kind == FieldKind.multiChoice;

  void _pick(String option) {
    if (!_multi) {
      onChanged(option);
      return;
    }
    final set = multiValues(value);
    set.contains(option) ? set.remove(option) : set.add(option);
    onChanged(joinMulti(spec.options.where(set.contains)));
  }

  @override
  Widget build(BuildContext context) {
    final chosen = _multi ? multiValues(value) : {value};
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: '${spec.label}${required ? ', required' : ', optional'}',
        hint: error == null ? spec.helper : 'Error: $error',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FieldLabel(spec.label, required: required),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < spec.options.length; i++)
                  ToggleOption(
                    label: spec.options[i],
                    selected: chosen.contains(spec.options[i]),
                    checkbox: _multi,
                    focusNode: i == 0 ? focusNode : null,
                    onTap: () => _pick(spec.options[i]),
                  ),
              ],
            ),
            FieldHelper(spec.helper),
            FieldError(error),
          ],
        ),
      ),
    );
  }
}

/// Consent or acknowledgment checkbox with an optional link to the notice.
class ConsentBlock extends StatelessWidget {
  final String text;
  final bool required;
  final bool checked;
  final FocusNode focusNode;
  final String? error;
  final String? linkLabel, linkRoute;
  final VoidCallback onTap;

  const ConsentBlock({
    super.key,
    required this.text,
    required this.required,
    required this.checked,
    required this.focusNode,
    required this.error,
    required this.onTap,
    this.linkLabel,
    this.linkRoute,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ToggleOption(
              label: '$text${required ? ' (required)' : ' (optional)'}',
              selected: checked,
              checkbox: true,
              focusNode: focusNode,
              onTap: onTap,
            ),
            if (linkLabel != null && linkRoute != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: AppTap(
                  onTap: () => navigate(context, linkRoute!),
                  child: Semantics(
                    link: true,
                    label: linkLabel,
                    excludeSemantics: true,
                    child: Text(
                      linkLabel!,
                      style: appStyle(size: 12, color: AppColors.bronze).copyWith(decoration: TextDecoration.underline),
                    ),
                  ),
                ),
              ),
            FieldError(error),
          ],
        ),
      );
}

/// Links between the four compliance forms.
class FormLinks extends StatelessWidget {
  final String current;
  const FormLinks({super.key, required this.current});

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final f in Routes.forms)
            Semantics(
              link: true,
              selected: f.$2 == current,
              label: f.$1,
              excludeSemantics: true,
              child: AppTap(
                onTap: () {
                  if (f.$2 != current) navigate(context, f.$2);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.light, width: f.$2 == current ? 2 : 1),
                    color: f.$2 == current ? AppColors.bronze.withValues(alpha: 0.22) : null,
                  ),
                  child: txt(f.$1.toUpperCase(),
                      size: 11, spacing: 2, weight: f.$2 == current ? FontWeight.w700 : FontWeight.w400),
                ),
              ),
            ),
        ],
      );
}
