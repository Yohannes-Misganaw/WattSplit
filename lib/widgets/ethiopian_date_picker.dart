import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../utils/ethiopian_date.dart';
import '../utils/formatters.dart';

Future<DateTime?> showEthiopianDatePicker(
  BuildContext context, {
  required DateTime initialDate,
}) {
  return showDialog<DateTime>(
    context: context,
    builder: (_) => _EthiopianDatePickerDialog(initialDate: initialDate),
  );
}

class _EthiopianDatePickerDialog extends StatefulWidget {
  const _EthiopianDatePickerDialog({required this.initialDate});

  final DateTime initialDate;

  @override
  State<_EthiopianDatePickerDialog> createState() =>
      _EthiopianDatePickerDialogState();
}

class _EthiopianDatePickerDialogState
    extends State<_EthiopianDatePickerDialog> {
  late int _year;
  late int _month;
  late int _day;

  @override
  void initState() {
    super.initState();
    final EthiopianDate e = EthiopianDate.fromGregorian(widget.initialDate);
    _year = e.year;
    _month = e.month;
    _day = e.day;
  }

  DateTime get _gregorian => EthiopianDate(_year, _month, _day).toGregorian();

  void _setMonth(int m) {
    setState(() {
      _month = m;
      final int max = EthiopianDate.daysIn(_year, _month);
      if (_day > max) _day = max;
    });
  }

  void _setYear(int y) {
    setState(() {
      _year = y;
      final int max = EthiopianDate.daysIn(_year, _month);
      if (_day > max) _day = max;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppState app = context.watch<AppState>();
    final bool am = app.isAmharic;
    final loc = app.strings;
    final int dayCount = EthiopianDate.daysIn(_year, _month);
    final List<String> monthNames =
        am ? ethiopianMonthNamesAm : ethiopianMonthNames;

    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titlePadding: EdgeInsets.zero,
      contentPadding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      title: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[AppColors.emerald600, AppColors.emerald700],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              loc.selectDate,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              Fmt.ethShort(_gregorian),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            Text(
              Fmt.gregShort(_gregorian),
              style: TextStyle(
                fontSize: 13,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
      content: SizedBox(
        width: 320,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text(loc.year,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slate600)),
                  const Spacer(),
                  IconButton(
                    onPressed: () => _setYear(_year - 1),
                    icon: const Icon(Icons.remove_circle_outline),
                    color: AppColors.slate500,
                  ),
                  Text(
                    '$_year',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.slate900,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _setYear(_year + 1),
                    icon: const Icon(Icons.add_circle_outline),
                    color: AppColors.emerald600,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(loc.month,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: <Widget>[
                  for (int m = 1; m <= 13; m++)
                    ChoiceChip(
                      label: Text(monthNames[m]),
                      selected: _month == m,
                      onSelected: (_) => _setMonth(m),
                      labelStyle: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: _month == m ? Colors.white : AppColors.slate700,
                      ),
                      selectedColor: AppColors.emerald600,
                      backgroundColor: AppColors.slate100,
                      showCheckmark: false,
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(loc.colDate,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: <Widget>[
                  for (int d = 1; d <= dayCount; d++)
                    _DayCell(
                      day: d,
                      selected: _day == d,
                      onTap: () => setState(() => _day = d),
                    ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(loc.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _gregorian),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.emerald600,
            minimumSize: const Size(64, 44),
          ),
          child: Text(loc.ok),
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.selected,
    required this.onTap,
  });

  final int day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 38,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.emerald600 : AppColors.slate100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '$day',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.slate700,
          ),
        ),
      ),
    );
  }
}
