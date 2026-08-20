import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../models/snapshot.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/ethiopian_date.dart';
import '../utils/formatters.dart';
import 'common.dart';
import 'ethiopian_date_picker.dart';

Future<SnapshotDraft?> showSnapshotEditor(
  BuildContext context, {
  MeterSnapshot? existing,
  DateTime? initialDate,
}) {
  return showModalBottomSheet<SnapshotDraft>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (BuildContext ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: _SnapshotEditor(existing: existing, initialDate: initialDate),
    ),
  );
}

class SnapshotDraft {
  const SnapshotDraft({
    required this.date,
    required this.mainMeter,
    required this.subMeter,
  });

  final DateTime date;
  final double mainMeter;
  final double subMeter;
}

class _SnapshotEditor extends StatefulWidget {
  const _SnapshotEditor({this.existing, this.initialDate});

  final MeterSnapshot? existing;
  final DateTime? initialDate;

  @override
  State<_SnapshotEditor> createState() => _SnapshotEditorState();
}

class _SnapshotEditorState extends State<_SnapshotEditor> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late DateTime _date;
  late final TextEditingController _main;
  late final TextEditingController _sub;

  @override
  void initState() {
    super.initState();
    _date = widget.existing?.date ?? widget.initialDate ?? DateTime.now();
    _main = TextEditingController(
      text: widget.existing != null ? _trim(widget.existing!.mainMeter) : '',
    );
    _sub = TextEditingController(
      text: widget.existing != null ? _trim(widget.existing!.subMeter) : '',
    );
  }

  String _trim(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  @override
  void dispose() {
    _main.dispose();
    _sub.dispose();
    super.dispose();
  }

  bool _isToday(DateTime d) {
    final DateTime now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  Future<void> _pickDate() async {
    final DateTime? picked =
        await showEthiopianDatePicker(context, initialDate: _date);
    if (picked != null) setState(() => _date = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      SnapshotDraft(
        date: _date,
        mainMeter: double.parse(_main.text.trim()),
        subMeter: double.parse(_sub.text.trim()),
      ),
    );
  }

  String? _validateMeter(String? v, S loc) {
    if (v == null || v.trim().isEmpty) return loc.fieldRequired;
    final double? parsed = double.tryParse(v.trim());
    if (parsed == null) return loc.enterANumber;
    if (parsed < 0) return loc.mustBeNonNegative;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<AppState>().strings;
    final EthiopianDate eth = EthiopianDate.fromGregorian(_date);
    final bool inWindow = eth.isInReadingWindow;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.slate200,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.existing == null ? loc.logMeterSnapshot : loc.editSnapshot,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slate900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                loc.readingIntro,
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.35,
                  color: AppColors.slate500,
                ),
              ),
              const SizedBox(height: 18),

              Text(
                loc.readingDateLabel,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slate600,
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.slate100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.slate200),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.calendar_today_rounded,
                          size: 20, color: AppColors.slate500),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              _isToday(_date)
                                  ? '${loc.today} · ${Fmt.date(_date)}'
                                  : Fmt.date(_date),
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.slate900,
                              ),
                            ),
                            Text(
                              Fmt.dateAlt(_date),
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.slate500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (inWindow) ...<Widget>[
                        Pill(
                          loc.inWindow,
                          color: AppColors.emerald700,
                          background: AppColors.emerald50,
                          icon: Icons.check_circle,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        loc.change,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.emerald700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              _BigMeterField(
                controller: _main,
                title: loc.sharedMeterTitle,
                help: loc.sharedMeterHelp,
                hint: 'e.g. 96912',
                icon: Icons.electric_meter_outlined,
                validator: (String? v) => _validateMeter(v, loc),
              ),
              const SizedBox(height: 16),
              _BigMeterField(
                controller: _sub,
                title: loc.myMeterTitle,
                help: loc.myMeterHelp,
                hint: 'e.g. 4160',
                icon: Icons.home_outlined,
                validator: (String? v) => _validateMeter(v, loc),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.check_rounded, size: 22),
                label: Text(
                  widget.existing == null ? loc.saveSnapshot : loc.updateSnapshot,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BigMeterField extends StatelessWidget {
  const _BigMeterField({
    required this.controller,
    required this.title,
    required this.help,
    required this.hint,
    required this.icon,
    required this.validator,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String title;
  final String help;
  final String hint;
  final IconData icon;
  final String? Function(String?) validator;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.emerald50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: AppColors.emerald700),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.slate900,
                    ),
                  ),
                  Text(
                    help,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.slate500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          validator: validator,
          onFieldSubmitted: onSubmitted,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.slate900,
          ),
          decoration: InputDecoration(
            hintText: hint,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ],
    );
  }
}
