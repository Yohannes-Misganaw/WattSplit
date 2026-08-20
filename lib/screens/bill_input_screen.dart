import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../models/bill.dart';
import '../services/eeu_parser.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';
import '../widgets/share_card.dart';

class BillInputScreen extends StatefulWidget {
  const BillInputScreen({super.key});

  @override
  State<BillInputScreen> createState() => _BillInputScreenState();
}

class _BillInputScreenState extends State<BillInputScreen> {
  final TextEditingController _sms = TextEditingController();
  final TextEditingController _greg = TextEditingController();
  final TextEditingController _eth = TextEditingController();
  final TextEditingController _meter = TextEditingController();
  final TextEditingController _consumption = TextEditingController();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _baseline = TextEditingController();

  bool _detailsVisible = false;

  static const String _sampleSms =
      'Your electricity bill for DEC-2025(TAHISAS 2018) with the Meter '
      'Reading(KWH)-96912.000and Consumption-640.000KWH has been generated '
      'with amount of 3833.15 Birr';

  @override
  void initState() {
    super.initState();
    for (final TextEditingController c in <TextEditingController>[
      _greg,
      _eth,
      _meter,
      _consumption,
      _amount,
      _baseline,
    ]) {
      c.addListener(_onChanged);
    }
  }

  @override
  void dispose() {
    for (final TextEditingController c in <TextEditingController>[
      _sms,
      _greg,
      _eth,
      _meter,
      _consumption,
      _amount,
      _baseline,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _onChanged() => setState(() {});

  double? _num(TextEditingController c) {
    final String t = c.text.trim().replaceAll(',', '');
    if (t.isEmpty) return null;
    return double.tryParse(t);
  }

  void _parse() {
    final loc = context.read<AppState>().strings;
    final EeuParseResult r = EeuParser.parse(_sms.text);
    setState(() {
      if (r.gregorianPeriod != null) _greg.text = r.gregorianPeriod!;
      if (r.ethiopianPeriod != null) _eth.text = r.ethiopianPeriod!;
      if (r.meterReading != null) _meter.text = _fmt(r.meterReading!);
      if (r.consumption != null) _consumption.text = _fmt(r.consumption!);
      if (r.amount != null) _amount.text = _fmt(r.amount!);
      _detailsVisible = true;
    });

    final List<String> missing = <String>[
      if (r.meterReading == null) loc.fieldMeterReading,
      if (r.consumption == null) loc.fieldConsumption,
      if (r.amount == null) loc.fieldBillAmount,
    ];
    final String msg = r.isComplete
        ? loc.parsedSuccess
        : missing.length == 3
            ? loc.parsedNothing
            : loc.parsedMissing(missing.join(', '));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor:
            r.isComplete ? AppColors.emerald700 : AppColors.amber700,
      ),
    );
  }

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  Bill? _buildPreview(AppState state) {
    final double? meter = _num(_meter);
    final double? cons = _num(_consumption);
    final double? amt = _num(_amount);
    if (meter == null || cons == null || amt == null) return null;
    return state.previewBill(
      eeuMeterReading: meter,
      eeuConsumption: cons,
      totalAmount: amt,
      gregorianPeriod: _greg.text.trim().isEmpty ? null : _greg.text.trim(),
      ethiopianPeriod: _eth.text.trim().isEmpty ? null : _eth.text.trim(),
      manualBaselineSubMeter: _num(_baseline),
    );
  }

  Future<void> _save(AppState state) async {
    final loc = state.strings;
    final Bill? preview = _buildPreview(state);
    if (preview == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(loc.enterFiguresFirst),
          backgroundColor: AppColors.red600,
        ),
      );
      return;
    }
    await state.addBill(preview);
    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.billSaved)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watch<AppState>();
    final loc = state.strings;
    final Bill? prev = state.latestBill;
    final Bill? preview = _buildPreview(state);

    return Scaffold(
      appBar: AppBar(title: Text(loc.processEeuBillTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          SectionCard(
            title: loc.step1PasteSms,
            subtitle: loc.step1Sub,
            icon: Icons.sms_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                TextField(
                  controller: _sms,
                  minLines: 3,
                  maxLines: 6,
                  textInputAction: TextInputAction.newline,
                  decoration: InputDecoration(hintText: loc.pasteHint),
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _parse,
                        icon: const Icon(Icons.auto_fix_high, size: 18),
                        label: Text(loc.parseSms),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: () => _sms.text = _sampleSms,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      child: Text(loc.sample),
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: () => setState(() => _detailsVisible = true),
                  icon: const Icon(Icons.edit_note, size: 18),
                  label: Text(loc.enterManually),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (_detailsVisible) ...<Widget>[
            SectionCard(
              title: loc.step2Confirm,
              subtitle: loc.step2Sub,
              icon: Icons.fact_check_outlined,
              child: Column(
                children: <Widget>[
                  _LabeledField(
                    controller: _meter,
                    label: loc.eeuMainMeterReading,
                    hint: '96912',
                    numeric: true,
                    icon: Icons.electric_meter_outlined,
                  ),
                  const SizedBox(height: 12),
                  _LabeledField(
                    controller: _consumption,
                    label: loc.totalConsumptionField,
                    hint: '640',
                    numeric: true,
                    icon: Icons.bolt_outlined,
                  ),
                  const SizedBox(height: 12),
                  _LabeledField(
                    controller: _amount,
                    label: loc.totalBillAmountField(loc.currency),
                    hint: '3833.15',
                    numeric: true,
                    icon: Icons.payments_outlined,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            _Collapsible(
              title: loc.moreOptions,
              subtitle: loc.moreOptionsSub,
              icon: Icons.tune_rounded,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _LabeledField(
                        controller: _greg,
                        label: loc.periodGregorian,
                        hint: 'DEC-2025',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _LabeledField(
                        controller: _eth,
                        label: loc.periodEthiopian,
                        hint: 'TAHISAS 2018',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _baselineBanner(loc, prev),
                const SizedBox(height: 12),
                _LabeledField(
                  controller: _baseline,
                  label: loc.baselineFieldLabel,
                  hint: prev?.matchedSubMeter != null
                      ? loc.baselineHintBlank(Fmt.meter(prev!.matchedSubMeter))
                      : 'e.g. 4000',
                  numeric: true,
                  icon: Icons.first_page_outlined,
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (preview != null) ...<Widget>[
              ShareCard(bill: preview, preview: true),
              if (preview.warnings.isNotEmpty) ...<Widget>[
                const SizedBox(height: 12),
                WarningBanner(messages: preview.warnings),
              ],
              const SizedBox(height: 14),
              _Collapsible(
                title: loc.seeHow,
                icon: Icons.calculate_outlined,
                children: <Widget>[BreakdownCard(bill: preview)],
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () => _save(state),
                icon: const Icon(Icons.check_circle_outline),
                label: Text(loc.saveBillToHistory),
              ),
            ] else
              SectionCard(
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.info_outline, color: AppColors.slate400),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        loc.fillInToSeeShare,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.slate500,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _baselineBanner(S loc, Bill? prev) {
    if (prev?.matchedSubMeter != null) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.emerald50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: <Widget>[
            const Icon(Icons.check_circle, size: 18, color: AppColors.emerald600),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                loc.autoBaseline(
                  Fmt.kwh(prev!.matchedSubMeter),
                  prev.gregorianPeriod ?? loc.cycle,
                  Fmt.date(prev.matchedDate),
                ),
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.35,
                  color: AppColors.emerald700,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.amber50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.amber200),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.info_outline, size: 18, color: AppColors.amber600),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              loc.noPreviousCycle,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.35,
                color: AppColors.amber700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.controller,
    required this.label,
    required this.hint,
    this.numeric = false,
    this.icon,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final bool numeric;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: numeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      inputFormatters: numeric
          ? <TextInputFormatter>[
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ]
          : null,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon == null ? null : Icon(icon, size: 20),
      ),
    );
  }
}

class _Collapsible extends StatelessWidget {
  const _Collapsible({
    required this.title,
    required this.icon,
    required this.children,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          leading: Icon(icon, size: 18, color: AppColors.slate500),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.slate900,
            ),
          ),
          subtitle: subtitle == null
              ? null
              : Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.slate500,
                  ),
                ),
          children: children,
        ),
      ),
    );
  }
}
