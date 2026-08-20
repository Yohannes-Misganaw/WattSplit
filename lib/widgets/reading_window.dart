import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../utils/ethiopian_date.dart';
import 'ethiopian_clock.dart';

class ReadingWindowCard extends StatelessWidget {
  const ReadingWindowCard({
    super.key,
    required this.onLogToday,
    this.todayCount = 0,
    this.today,
  });

  final VoidCallback onLogToday;

  final int todayCount;
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<AppState>().strings;
    final DateTime now = today ?? DateTime.now();
    final EthiopianDate eth = EthiopianDate.fromGregorian(now);
    final bool inWindow = eth.isInReadingWindow;
    final bool loggedToday = todayCount > 0;

    final Color accent = inWindow ? AppColors.emerald700 : AppColors.slate600;
    final Color bg = inWindow ? AppColors.emerald50 : AppColors.slate100;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: inWindow ? AppColors.emerald100 : AppColors.slate200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                inWindow
                    ? Icons.notifications_active_rounded
                    : Icons.event_available_outlined,
                color: accent,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  inWindow ? loc.readingWindowOpen : loc.readingWindowClosed,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const EthiopianClock(),
          const SizedBox(height: 12),
          Text(
            inWindow ? loc.readingWindowOpenMsg : loc.readingWindowClosedMsg,
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.4,
              color: AppColors.slate500,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              if (loggedToday)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.check_circle,
                          size: 16, color: AppColors.emerald600),
                      const SizedBox(width: 4),
                      Text(
                        loc.loggedToday(todayCount),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.emerald700,
                        ),
                      ),
                    ],
                  ),
                ),
              const Spacer(),
              FilledButton.tonalIcon(
                onPressed: onLogToday,
                icon: const Icon(Icons.add, size: 18),
                label: Text(loggedToday ? loc.logAgain : loc.logToday),
                style: FilledButton.styleFrom(
                  backgroundColor:
                      inWindow ? AppColors.emerald600 : AppColors.slate900,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
