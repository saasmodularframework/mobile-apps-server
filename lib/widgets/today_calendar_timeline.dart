import 'dart:async';

import 'package:calendar_timeline/calendar_timeline.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import '../app_state.dart';
import '../theme/app_theme.dart';

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

class TodayCalendarTimeline extends StatefulWidget {
  const TodayCalendarTimeline({super.key});

  @override
  State<TodayCalendarTimeline> createState() => _TodayCalendarTimelineState();
}

class _TodayCalendarTimelineState extends State<TodayCalendarTimeline> {
  late DateTime _today = _dateOnly(DateTime.now());
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      final now = _dateOnly(DateTime.now());
      if (mounted && now != _today) setState(() => _today = now);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final today = _today;
    return ValueListenableBuilder<bool>(
      valueListenable: AppState.dark,
      builder: (context, dark, _) => _timeline(context, today),
    );
  }

  Widget _timeline(BuildContext context, DateTime today) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        dragDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
          PointerDeviceKind.stylus,
        },
      ),
      child: CalendarTimeline(
        key: ValueKey('$today-${AppState.dark.value}'),
        initialDate: today,
        firstDate: DateTime(today.year, today.month, 1),
        lastDate: DateTime(today.year, today.month + 1, 0), 
        onDateSelected: (_) {},
        selectableDayPredicate: (d) => d.year == today.year && d.month == today.month && d.day == today.day,
        locale: 'en',
        monthColor: AppColors.light,
        dayColor: AppColors.light,
        dayNameColor: AppColors.light,
        activeDayColor: AppColors.navy,
        activeBackgroundDayColor: AppColors.light,
        dotColor: AppColors.navy,
      ),
    );
  }
}
