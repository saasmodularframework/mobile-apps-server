import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/applications.dart';
import '../theme/app_theme.dart';

class ObserveButton extends StatefulWidget {
  final String url;
  final String label;
  const ObserveButton({super.key, this.url = kObserveUrl, this.label = 'OBSERVE'});

  @override
  State<ObserveButton> createState() => _ObserveButtonState();
}

class _ObserveButtonState extends State<ObserveButton> {
  bool _down = false;
  bool _hover = false;
  bool _notified = true;
  String _message = '';

  Future<void> _open() async {
    setState(() {
      _notified = false;
      _message = 'Opening ${Uri.parse(widget.url).host}\u2026';
    });
    final ok = await launchUrl(Uri.parse(widget.url), mode: LaunchMode.externalApplication);
    if (!mounted) return;
    setState(() => _message = ok ? 'Opened ${widget.url}' : 'Could not open ${widget.url}');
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
                  child: txt(widget.label, size: 14, weight: FontWeight.w700, spacing: 3, color: const Color(0xFFFFFFFF)),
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
                          colors: [Color(0xFFF7EBD2), Color(0xFFD8C297)],
                        ),
                      ),
                      child: txt('1', size: 11, weight: FontWeight.w700, color: const Color(0xFF5A4630)),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (_message.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: txt(_message, size: 12)),
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          alignment: Alignment.topLeft,
          child: _showPoints
              ? Padding(padding: const EdgeInsets.only(top: 14), child: _SunsetPoints(onSelected: widget.onPointSelected))
              : const SizedBox(width: 0, height: 0),
        ),
      ],
    );
  }
}