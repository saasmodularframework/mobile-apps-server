import 'package:flutter/widgets.dart';

List<String> stageTitleLines(String label) {
  final lines = <String>[];
  var cur = StringBuffer();
  for (final ch in label.trim().split('')) {
    cur.write(ch);
    if (ch == '-') {
      lines.add(cur.toString().trim());
      cur = StringBuffer();
    }
  }
  lines.add(cur.toString().trim());
  return [for (final l in lines) if (l.isNotEmpty) l];
}

class StageTitle extends StatelessWidget {
  final String label;
  final double fontSize;
  const StageTitle({super.key, required this.label, this.fontSize = 16});

  @override
  Widget build(BuildContext context) {
    final lines = stageTitleLines(label);
    if (lines.isEmpty) return const SizedBox.shrink();
    return Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0x99000000),
          border: Border.all(color: const Color(0x66F5DEB3), width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final l in lines)
                Text(
                  l.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color(0xFFF5DEB3),
                    fontSize: fontSize,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    decoration: TextDecoration.none,
                    shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 3, offset: Offset(0, 1))],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
