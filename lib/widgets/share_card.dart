import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/bill.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import 'common.dart';

class ShareCard extends StatelessWidget {
  const ShareCard({super.key, required this.bill, this.preview = false});

  final Bill bill;
  final bool preview;

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<AppState>().strings;
    final bool computed = bill.tenantBillShare != null;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.emerald600, AppColors.emerald700],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.emerald600.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  preview ? loc.estimatedShareToPay : loc.yourShareToPay,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  bill.gregorianPeriod ?? loc.cycle,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (computed) ...<Widget>[
            Text(
              Fmt.money(bill.tenantBillShare),
              style: const TextStyle(
                fontSize: 38,
                height: 1.0,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.0,
                color: Colors.white,
                fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                _miniChip(loc.ofTotalShare(Fmt.percent(bill.tenantSharePercent))),
                _miniChip(loc.usedKwh(Fmt.kwh(bill.tenantUsage))),
              ],
            ),
          ] else ...<Widget>[
            Text(
              loc.notEnoughData,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              loc.notEnoughDataMsg,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _miniChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

class BreakdownCard extends StatelessWidget {
  const BreakdownCard({super.key, required this.bill});

  final Bill bill;

  @override
  Widget build(BuildContext context) {
    final AppState app = context.watch<AppState>();
    final loc = app.strings;
    final String altLabel = app.isAmharic ? loc.gregorianDate : loc.ethiopianDate;

    return SectionCard(
      title: loc.calculationBreakdown,
      icon: Icons.calculate_outlined,
      child: Column(
        children: <Widget>[
          StatRow(loc.matchedReaderVisitDay, Fmt.date(bill.matchedDate)),
          if (bill.matchedDate != null)
            StatRow('  ↳ $altLabel', Fmt.dateAlt(bill.matchedDate),
                valueColor: AppColors.slate500),
          StatRow(loc.baselineDay, Fmt.date(bill.baselineDate)),
          const Divider(height: 18),
          StatRow(loc.matchedMainMeter, Fmt.meter(bill.matchedMainMeter)),
          StatRow(loc.eeuOfficialMainMeter, Fmt.meter(bill.eeuMeterReading)),
          if (bill.matchDiff != null)
            StatRow(loc.matchDifference, Fmt.kwh(bill.matchDiff),
                valueColor: (bill.matchDiff ?? 0) > 50
                    ? AppColors.amber700
                    : AppColors.slate500),
          const Divider(height: 18),
          StatRow(loc.subMeterCurrent, Fmt.kwh(bill.matchedSubMeter)),
          StatRow(loc.subMeterBaseline, Fmt.kwh(bill.baselineSubMeter)),
          StatRow(loc.tenantTrueUsage, Fmt.kwh(bill.tenantUsage),
              emphasize: true, valueColor: AppColors.slate900),
          const Divider(height: 18),
          StatRow(loc.compoundTotalConsumption, Fmt.kwh(bill.eeuConsumption)),
          StatRow(loc.tenantUsageShare, Fmt.percent(bill.tenantSharePercent),
              valueColor: AppColors.emerald700, emphasize: true),
          const Divider(height: 18),
          StatRow(loc.totalEeuBill, Fmt.money(bill.totalAmount)),
          StatRow(loc.yourShare, Fmt.money(bill.tenantBillShare),
              emphasize: true, valueColor: AppColors.emerald700),
          StatRow(loc.remainingLandlord, Fmt.money(bill.remainingBalance),
              valueColor: AppColors.slate700),
        ],
      ),
    );
  }
}
