import 'package:flutter/material.dart' show Material, MaterialType;
import 'package:flutter/services.dart' show TextInputType;
import 'package:flutter/widgets.dart';
import 'package:metal_shader_fx/metal_shader_fx.dart';

import '../theme/app_theme.dart';

class MetalAction extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isDefaultAction;
  const MetalAction(this.label, {super.key, this.onPressed, this.isDefaultAction = false});

  @override
  Widget build(BuildContext context) => MetallicBorderButton(
        text: label,
        color: isDefaultAction ? AppColors.emerald : AppColors.bronze,
        height: 44,
        borderRadius: 10,
        textStyle: const TextStyle(
          color: Color(0xFFFFFFFF),
          fontSize: 14,
          fontWeight: FontWeight.w600,
          decoration: TextDecoration.none,
        ),
        onPressed: onPressed,
      );
}

class MetalField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final int maxLines;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final int? maxLength;
  final String? hintText;
  final bool enabled;
  final bool showLabel;
  final ValueChanged<String>? onChanged;

  const MetalField({
    super.key,
    required this.label,
    required this.controller,
    this.maxLines = 1,
    this.focusNode,
    this.keyboardType,
    this.maxLength,
    this.hintText,
    this.enabled = true,
    this.showLabel = true,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: ColoredBox(
            color: const Color(0xFF14181F),
            child: MetallicBorderTextField(
              controller: controller,
              labelText: showLabel ? label : null,
              hintText: hintText,
              color: AppColors.bronze,
              height: maxLines > 1 ? 40.0 + maxLines * 24 : 64,
              borderRadius: 10,
              maxLines: maxLines,
              focusNode: focusNode,
              keyboardType: keyboardType,
              maxLength: maxLength,
              enabled: enabled,
              onChanged: onChanged,
            ),
          ),
        ),
      );
}

class MetalSwitch extends StatelessWidget {
  final bool value;
  const MetalSwitch({super.key, required this.value});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 54,
        height: 30,
        child: ExcludeSemantics(
          child: IgnorePointer(
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                width: 200,
                height: 110,
                child: Material(
                  type: MaterialType.transparency,
                  child: MetalToggleCard(
                    value: value,
                    onChanged: (_) {},
                    accentColor: AppColors.emerald,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
