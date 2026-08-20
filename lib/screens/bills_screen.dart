import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/bill.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';
import '../widgets/share_card.dart';
import 'bill_input_screen.dart';

class BillsScreen extends StatelessWidget {
  const BillsScreen({super.key});

  void _newBill(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const BillInputScreen()),
    );
  }

  Future<void> _openDetail(BuildContext context, Bill bill) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.slate50,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (BuildContext ctx) => _BillDetailSheet(bill: bill),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watch<AppState>();
    final loc = state.strings;
    final List<Bill> bills = state.bills;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.bills),
        actions: <Widget>[
          IconButton(
            tooltip: loc.processNewEeuBill,
            onPressed: () => _newBill(context),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: bills.isEmpty
          ? EmptyState(
              icon: Icons.receipt_long_outlined,
              title: loc.noBillsYet,
              message: loc.noBillsYetMsg,
              action: FilledButton.icon(
                onPressed: () => _newBill(context),
                icon: const Icon(Icons.add),
                label: Text(loc.processEeuBill),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: <Widget>[
                FilledButton.icon(
                  onPressed: () => _newBill(context),
                  icon: const Icon(Icons.add),
                  label: Text(loc.processNewEeuBill),
                ),
                const SizedBox(height: 16),
                for (final Bill b in bills)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _BillCard(
                      bill: b,
                      onTap: () => _openDetail(context, b),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _BillCard extends StatelessWidget {
  const _BillCard({required this.bill, required this.onTap});

  final Bill bill;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<AppState>().strings;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          bill.gregorianPeriod ??
                              bill.ethiopianPeriod ??
                              loc.untitledCycle,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.slate900,
                          ),
                        ),
                        if (bill.ethiopianPeriod != null)
                          Text(
                            bill.ethiopianPeriod!,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.slate500,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (bill.tenantSharePercent != null)
                    Pill(
                      Fmt.percent(bill.tenantSharePercent),
                      color: AppColors.emerald700,
                      background: AppColors.emerald50,
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          loc.yourShare,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.slate500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          Fmt.money(bill.tenantBillShare),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.emerald700,
                            fontFeatures: <FontFeature>[
                              FontFeature.tabularFigures()
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        Fmt.money(bill.totalAmount),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slate600,
                        ),
                      ),
                      Text(
                        loc.usedKwh(Fmt.kwh(bill.tenantUsage)),
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.slate500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (bill.warnings.isNotEmpty) ...<Widget>[
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    const Icon(Icons.warning_amber_rounded,
                        size: 15, color: AppColors.amber600),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        loc.notesToReview(bill.warnings.length),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.amber700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BillDetailSheet extends StatelessWidget {
  const _BillDetailSheet({required this.bill});

  final Bill bill;

  Future<void> _delete(BuildContext context) async {
    final AppState state = context.read<AppState>();
    final loc = state.strings;
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(loc.deleteBillTitle),
        content: Text(loc.deleteBillMsg),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(loc.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.red600),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(loc.delete),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await state.deleteBill(bill.id);
      if (context.mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<AppState>().strings;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (BuildContext context, ScrollController controller) {
        return ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: <Widget>[
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.slate300,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ShareCard(bill: bill),
            if (bill.warnings.isNotEmpty) ...<Widget>[
              const SizedBox(height: 12),
              WarningBanner(messages: bill.warnings),
            ],
            const SizedBox(height: 16),
            BreakdownCard(bill: bill),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => _delete(context),
              icon: const Icon(Icons.delete_outline, color: AppColors.red600),
              label: Text(
                loc.deleteBill,
                style: const TextStyle(color: AppColors.red600),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.slate300),
              ),
            ),
          ],
        );
      },
    );
  }
}
