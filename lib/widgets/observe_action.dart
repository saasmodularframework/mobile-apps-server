import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/applications.dart';
import '../theme/app_theme.dart';
import 'switch_steps.dart';
import 'switch_toast.dart';

const _greyBadgeColors = [Color(0xFF9E9E9E), Color(0xFF616161)];
const _badgeInkColor = Color(0xFFFFFFFF);

const _points = ['Overview', 'Video', 'Database', 'Application'];

class ObserveButton extends StatefulWidget {
  final String url;
  final String label;
  final ValueChanged<String>? onPointSelected;

  const ObserveButton({
    super.key,
    this.url = kObserveUrl,
    this.label = 'OBSERVE',
    this.onPointSelected,
  });

  @override
  State<ObserveButton> createState() => _ObserveButtonState();
}

class _ObserveButtonState extends State<ObserveButton> {
  bool _down = false;
  bool _hover = false;
  bool _notified = true;
  bool _showPoints = false;
  String _message = '';

  Future<void> _open() async {
    setState(() {
      _notified = false;
      _showPoints = true;
      _message = 'Opening ${Uri.parse(widget.url).host}\u2026';
    });

    final ok = await launchUrl(
      Uri.parse(widget.url),
      mode: LaunchMode.externalApplication,
    );
    if (!mounted) return;
    setState(
      () => _message = ok ? 'Opened ${widget.url}' : 'Could not open ${widget.url}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final base = AppColors.bronze;
    final hi = Color.alphaBlend(const Color(0x40FFFFFF), base);
    final lo = Color.alphaBlend(const Color(0x59000000), base);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hover = true),
          onExit: (_) => setState(() => _hover = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => setState(() => _down = true),
            onTapCancel: () => setState(() => _down = false),
            onTapUp: (_) => setState(() => _down = false),
            onTap: _open,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 90),
                  transform: Matrix4.translationValues(0, _down ? 4 : 0, 0),
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: _hover ? [hi, base] : [base, lo],
                    ),
                    border: Border(
                      top: BorderSide(color: hi, width: 2),
                      left: BorderSide(color: hi, width: 2),
                      bottom: BorderSide(color: lo, width: 2),
                      right: BorderSide(color: lo, width: 2),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0x99000000),
                        offset: Offset(0, _down ? 1 : 5),
                        blurRadius: _down ? 2 : 6,
                      ),
                    ],
                  ),
                  child: txt(
                    widget.label,
                    size: 14,
                    weight: FontWeight.w700,
                    spacing: 3,
                    color: const Color(0xFFFFFFFF),
                  ),
                ),
                if (_notified)
                  Positioned(
                    right: -8,
                    top: -8,
                    child: Container(
                      width: 22,
                      height: 22,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: const Color(0xFFFFFFFF), width: 2),
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: _greyBadgeColors,
                        ),
                      ),
                      child: txt('1', size: 11, weight: FontWeight.w700, color: _badgeInkColor),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (_message.isNotEmpty)
          Padding(padding: const EdgeInsets.only(top: 10), child: txt(_message, size: 12)),
        AnimatedSize(
          duration: const Duration(milliseconds: 240),
          alignment: Alignment.topLeft,
          child: _showPoints
              ? Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: _SunsetPoints(onSelected: widget.onPointSelected),
                )
              : const SizedBox(width: 0, height: 0),
        ),
      ],
    );
  }
}

class _SunsetPoints extends StatefulWidget {
  final ValueChanged<String>? onSelected;
  const _SunsetPoints({this.onSelected});

  @override
  State<_SunsetPoints> createState() => _SunsetPointsState();
}

class _SunsetPointsState extends State<_SunsetPoints> {
  int _selected = -1;

  void _select(int i) {
    final changed = i != _selected;
    setState(() => _selected = i);
    widget.onSelected?.call(_points[i]);
    if (changed) showSwitchToast(context, _points[i], detail: 'Switched to ${_points[i]}');
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 620, minHeight: 200),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF241552),
                Color(0xFF5B3A9E),
                Color(0xFFC86DA0),
                Color(0xFF3F5FB5),
              ],
              stops: [0.0, 0.4, 0.75, 1.0],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: 16,
                runSpacing: 14,
                children: [
                  for (var i = 0; i < _points.length; i++)
                    Padding(
                      padding: EdgeInsets.only(top: i.isOdd ? 22.0 : 0),
                      child: _CloudPoint(
                        label: _points[i],
                        selected: i == _selected,
                        onTap: () => _select(i),
                      ),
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

class _CloudPoint extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CloudPoint({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _button(),
          const SizedBox(height: 6),
          SizedBox(
            width: 36 + label.length * 10.5,
            child: SwitchStepIndicator(selected: selected, color: switchAccent(label)),
          ),
        ],
      );

  Widget _button() => MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              color: selected ? const Color(0x66FFFFFF) : const Color(0x33FFFFFF),
              border: Border.all(
                color: selected ? const Color(0xFFFFFFFF) : const Color(0x66FFFFFF),
                width: selected ? 1.5 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(selected ? 0x99FFB3D1 : 0x55FFB3D1),
                  blurRadius: selected ? 26 : 18,
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(color: const Color(0xFFFFFFFF), width: 1),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: _greyBadgeColors,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  txt(
                    label.toUpperCase(),
                    size: 13,
                    weight: FontWeight.w700,
                    spacing: 1.5,
                    color: const Color(0xFFFFFFFF),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
