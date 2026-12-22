import 'package:flutter/widgets.dart';
import 'package:flutter_toast_message_bar/toast_message_bar.dart';

ToastMessageBar? _current;

Color switchAccent(String name) {
  final n = name.toLowerCase();
  if (n.startsWith('overview')) return const Color(0xFF38BDF8); 
  if (n.startsWith('presentation')) return const Color(0xFFFF9F1C); 
  if (n.startsWith('video')) return const Color(0xFFF72585); 
  if (n.startsWith('database')) return const Color(0xFF52D681); 
  return const Color(0xFFFFD60A); 
}

void showSwitchToast(BuildContext context, String name, {String? detail}) {
  final previous = _current;
  if (previous != null && (previous.isShowing() || previous.isAppearing())) {
    previous.dismiss();
  }

  final accent = switchAccent(name);
  final bar = ToastMessageBar(
    title: name.toUpperCase(),
    titleColor: const Color(0xFFFFFFFF),
    titleSize: 14,
    message: detail ?? 'Switched to $name',
    messageColor: const Color(0xFFD0D5DD),
    messageSize: 12,
    toastMessageBarPosition: ToastMessageBarPosition.top,
    toastMessageBarStyle: ToastMessageBarStyle.floating,
    backgroundColor: const Color(0xF2161B22),
    leftBarIndicatorColor: accent,
    borderColor: accent.withValues(alpha: 0.55),
    borderWidth: 1,
    borderRadius: BorderRadius.circular(12),
    margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
    maxWidth: 420,
    duration: const Duration(milliseconds: 1800),
    animationDuration: const Duration(milliseconds: 450),
    forwardAnimationCurve: Curves.easeOutCubic,
    reverseAnimationCurve: Curves.easeInCubic,
    shouldIconPulse: false,
  );
  _current = bar;
  bar.show(context);
}
