library scroll_to_word;

import 'package:flutter/widgets.dart';

abstract class ScrollToWordController {
  void scrollToWord(int wordStartIndex, int wordEndIndex);
}

class ScrollToWord extends StatefulWidget {
  final String scrollableData;
  final TextStyle? highlightedWordStyle;
  final TextStyle? nonHighlightedWordStyle;
  final void Function(ScrollToWordController controller) onScrollerCreated;
  final Duration durationOfScroll;
  final Curve animationCurveOfScroll;

  const ScrollToWord({
    super.key,
    required this.scrollableData,
    required this.onScrollerCreated,
    this.highlightedWordStyle,
    this.nonHighlightedWordStyle,
    this.durationOfScroll = const Duration(milliseconds: 1000),
    this.animationCurveOfScroll = Curves.ease,
  });

  @override
  State<ScrollToWord> createState() => _ScrollToWordState();
}

class _ScrollToWordState extends State<ScrollToWord> implements ScrollToWordController {
  final ScrollController _scroll = ScrollController();
  int _start = 0;
  int _end = 0;
  double _width = 0;
  TextStyle _base = const TextStyle();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onScrollerCreated(this);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  TextSpan _span() {
    final data = widget.scrollableData;
    final s = _start.clamp(0, data.length).toInt();
    final e = _end.clamp(s, data.length).toInt();
    final highlight = widget.highlightedWordStyle ?? _base.copyWith(fontWeight: FontWeight.w700);
    return TextSpan(
      style: _base,
      children: [
        TextSpan(text: data.substring(0, s)),
        TextSpan(text: data.substring(s, e), style: highlight),
        TextSpan(text: data.substring(e)),
      ],
    );
  }

  @override
  void scrollToWord(int wordStartIndex, int wordEndIndex) {
    setState(() {
      _start = wordStartIndex;
      _end = wordEndIndex;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients || _width <= 0) return;
      final painter = TextPainter(text: _span(), textDirection: TextDirection.ltr)..layout(maxWidth: _width);
      final caret = painter.getOffsetForCaret(TextPosition(offset: _start.clamp(0, widget.scrollableData.length).toInt()), Rect.zero);
      painter.dispose();
      final position = _scroll.position;
      final target = (caret.dy - position.viewportDimension * 0.15).clamp(0.0, position.maxScrollExtent).toDouble();
      _scroll.animateTo(target, duration: widget.durationOfScroll, curve: widget.animationCurveOfScroll);
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          _width = constraints.maxWidth;
          _base = widget.nonHighlightedWordStyle ?? DefaultTextStyle.of(context).style;
          return SingleChildScrollView(
            controller: _scroll,
            child: RichText(text: _span()),
          );
        },
      );
}
