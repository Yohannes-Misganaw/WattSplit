import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/bill.dart';
import '../models/snapshot.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';
import '../widgets/reading_window.dart';
import '../widgets/settings_sheet.dart';
import '../widgets/share_card.dart';
import '../widgets/snapshot_editor.dart';
import 'bill_input_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onNavigate});

  final void Function(int index) onNavigate;

  Future<void> _logToday(BuildContext context) async {
    final AppState state = context.read<AppState>();
    final SnapshotDraft? draft = await showSnapshotEditor(context);
    if (draft == null) return;
    await state.addSnapshot(
      date: draft.date,
      mainMeter: draft.mainMeter,
      subMeter: draft.subMeter,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.strings.snapshotLogged)),
      );
    }
  }

  void _newBill(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const BillInputScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watch<AppState>();
    final loc = state.strings;
    final Bill? bill = state.latestBill;
    final DateTime now = DateTime.now();
    final int todayCount = state.snapshots
        .where((MeterSnapshot s) =>
            s.date.year == now.year &&
            s.date.month == now.month &&
            s.date.day == now.day)
        .length;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        leadingWidth: 44,
        leading: const Padding(
          padding: EdgeInsets.only(left: 16),
          child: Center(child: WattSplitLogo(size: 26)),
        ),
        title: const Text('WattSplit'),
        actions: <Widget>[
          IconButton(
            tooltip: loc.language,
            onPressed: () => showSettingsSheet(context),
            icon: const Icon(Icons.translate_rounded),
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(20),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Text(
                loc.tagline,
                style: const TextStyle(fontSize: 13, color: AppColors.slate500),
              ),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: <Widget>[
          ReadingWindowCard(
            todayCount: todayCount,
            onLogToday: () => _logToday(context),
          ),
          const SizedBox(height: 16),

          if (bill != null) ...<Widget>[
            ShareCard(bill: bill),
            if (bill.warnings.isNotEmpty) ...<Widget>[
              const SizedBox(height: 12),
              WarningBanner(messages: bill.warnings),
            ],
            const SizedBox(height: 16),
            BreakdownCard(bill: bill),
            const SizedBox(height: 16),
          ] else ...<Widget>[
            SectionCard(
              child: EmptyState(
                icon: Icons.bolt_outlined,
                title: loc.noBillYet,
                message: loc.noBillYetMsg,
                action: FilledButton.icon(
                  onPressed: () => _newBill(context),
                  icon: const Icon(Icons.add),
                  label: Text(loc.processEeuBill),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          Row(
            children: <Widget>[
              Expanded(
                child: _MiniStat(
                  label: loc.navSnapshots,
                  value: '${state.snapshots.length}',
                  icon: Icons.event_note_rounded,
                  onTap: () => onNavigate(1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniStat(
                  label: loc.finalizedBills,
                  value: '${state.bills.length}',
                  icon: Icons.receipt_long_rounded,
                  onTap: () => onNavigate(2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (state.bills.length > 1) ...<Widget>[
            _RecentHistory(
              bills: state.bills.take(4).toList(),
              onSeeAll: () => onNavigate(2),
            ),
            const SizedBox(height: 16),
          ],

          OutlinedButton.icon(
            onPressed: () => _newBill(context),
            icon: const Icon(Icons.add),
            label: Text(loc.processNewEeuBill),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(icon, size: 20, color: AppColors.slate400),
              const SizedBox(height: 10),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slate900,
                ),
              ),
              Text(
                label,
                style: const TextStyle(fontSize: 13, color: AppColors.slate500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentHistory extends StatelessWidget {
  const _RecentHistory({required this.bills, required this.onSeeAll});

  final List<Bill> bills;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<AppState>().strings;
    return SectionCard(
      title: loc.recentCycles,
      icon: Icons.history_rounded,
      trailing: TextButton(
        onPressed: onSeeAll,
        child: Text(loc.seeAll),
      ),
      child: Column(
        children: <Widget>[
          for (final Bill b in bills)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          b.gregorianPeriod ??
                              b.ethiopianPeriod ??
                              loc.untitledCycle,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slate900,
                          ),
                        ),
                        Text(
                          '${Fmt.percent(b.tenantSharePercent)} · '
                          '${Fmt.kwh(b.tenantUsage)}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.slate500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    Fmt.money(b.tenantBillShare),
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.emerald700,
                      fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
