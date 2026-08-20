import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../models/snapshot.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/ethiopian_date.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';
import '../widgets/snapshot_editor.dart';

class SnapshotLogScreen extends StatelessWidget {
  const SnapshotLogScreen({super.key});

  Future<void> _add(BuildContext context) async {
    final AppState state = context.read<AppState>();
    final SnapshotDraft? draft = await showSnapshotEditor(context);
    if (draft == null) return;
    await state.addSnapshot(
      date: draft.date,
      mainMeter: draft.mainMeter,
      subMeter: draft.subMeter,
    );
  }

  Future<void> _edit(BuildContext context, MeterSnapshot snapshot) async {
    final AppState state = context.read<AppState>();
    final SnapshotDraft? draft =
        await showSnapshotEditor(context, existing: snapshot);
    if (draft == null) return;
    await state.updateSnapshot(
      snapshot.id,
      date: draft.date,
      mainMeter: draft.mainMeter,
      subMeter: draft.subMeter,
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, MeterSnapshot snapshot) async {
    final AppState state = context.read<AppState>();
    final loc = state.strings;
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(loc.deleteSnapshotTitle),
        content: Text(loc.deleteSnapshotMsg(Fmt.date(snapshot.date))),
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
      await state.deleteSnapshot(snapshot.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watch<AppState>();
    final loc = state.strings;
    final List<MeterSnapshot> snaps = state.snapshots;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.dailySnapshots),
        actions: <Widget>[
          IconButton(
            tooltip: loc.addSnapshot,
            onPressed: () => _add(context),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context),
        backgroundColor: AppColors.emerald600,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(loc.logReading),
      ),
      body: snaps.isEmpty
          ? EmptyState(
              icon: Icons.event_note_outlined,
              title: loc.noSnapshotsYet,
              message: loc.noSnapshotsYetMsg,
              action: FilledButton.icon(
                onPressed: () => _add(context),
                icon: const Icon(Icons.add),
                label: Text(loc.logFirstReading),
              ),
            )
          : _buildList(context, snaps, loc),
    );
  }

  Widget _buildList(BuildContext context, List<MeterSnapshot> snaps, S loc) {
    final List<MeterSnapshot> asc = snaps.reversed.toList();
    final Map<String, double?> subDelta = <String, double?>{};
    for (int i = 0; i < asc.length; i++) {
      subDelta[asc[i].id] =
          i == 0 ? null : asc[i].subMeter - asc[i - 1].subMeter;
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: <Widget>[
        Text(
          loc.readingsLogged(snaps.length),
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.slate500,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        _SnapshotTable(
          snaps: snaps,
          subDelta: subDelta,
          onEdit: (MeterSnapshot s) => _edit(context, s),
          onDelete: (MeterSnapshot s) => _confirmDelete(context, s),
        ),
      ],
    );
  }
}

class _SnapshotTable extends StatelessWidget {
  const _SnapshotTable({
    required this.snaps,
    required this.subDelta,
    required this.onEdit,
    required this.onDelete,
  });

  final List<MeterSnapshot> snaps;
  final Map<String, double?> subDelta;
  final ValueChanged<MeterSnapshot> onEdit;
  final ValueChanged<MeterSnapshot> onDelete;

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<AppState>().strings;
    return Card(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: MediaQuery.of(context).size.width - 32,
            ),
            child: DataTable(
              headingRowHeight: 44,
              dataRowMinHeight: 52,
              dataRowMaxHeight: 64,
              headingTextStyle: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.slate600,
              ),
              dataTextStyle: const TextStyle(
                fontSize: 13.5,
                color: AppColors.slate900,
                fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
              ),
              headingRowColor: WidgetStateProperty.all(AppColors.slate50),
              columns: <DataColumn>[
                DataColumn(label: Text(loc.colDate)),
                DataColumn(label: Text(loc.colMain), numeric: true),
                DataColumn(label: Text(loc.colSub), numeric: true),
                DataColumn(label: Text(loc.colDeltaSub), numeric: true),
                const DataColumn(label: Text('')),
              ],
              rows: <DataRow>[
                for (final MeterSnapshot s in snaps)
                  DataRow(
                    cells: <DataCell>[
                      DataCell(
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  Fmt.date(s.date),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                  ),
                                ),
                                if (EthiopianDate.fromGregorian(s.date)
                                    .isInReadingWindow)
                                  const Padding(
                                    padding: EdgeInsets.only(left: 6),
                                    child: Icon(Icons.star_rounded,
                                        size: 14, color: AppColors.emerald600),
                                  ),
                              ],
                            ),
                            Text(
                              Fmt.dateAlt(s.date),
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.slate400,
                              ),
                            ),
                          ],
                        ),
                        onTap: () => onEdit(s),
                      ),
                      DataCell(Text(Fmt.meter(s.mainMeter)),
                          onTap: () => onEdit(s)),
                      DataCell(Text(Fmt.meter(s.subMeter)),
                          onTap: () => onEdit(s)),
                      DataCell(
                        Text(
                          subDelta[s.id] == null
                              ? '—'
                              : '+${Fmt.meter(subDelta[s.id])}',
                          style: const TextStyle(
                            color: AppColors.slate500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      DataCell(
                        IconButton(
                          tooltip: loc.delete,
                          icon: const Icon(Icons.delete_outline,
                              size: 20, color: AppColors.slate400),
                          onPressed: () => onDelete(s),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
