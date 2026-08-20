import 'package:flutter_test/flutter_test.dart';
import 'package:watt_split/models/snapshot.dart';
import 'package:watt_split/services/sheets_sync_service.dart';

MeterSnapshot snap(String id, {required int minute, double sub = 100}) {
  final DateTime t = DateTime(2025, 1, 1).add(Duration(minutes: minute));
  return MeterSnapshot(
    id: id,
    date: DateTime(2025, 1, 1),
    mainMeter: 1000,
    subMeter: sub,
    updatedAt: t,
  );
}

RemoteRecord remote(
  MeterSnapshot s, {
  bool deleted = false,
  double? subOverride,
}) {
  final MeterSnapshot payload =
      subOverride == null ? s : s.copyWith(subMeter: subOverride);
  return RemoteRecord(
    id: s.id,
    updatedAt: s.updatedAt,
    deleted: deleted,
    json: deleted ? null : payload.toJson(),
  );
}

MergeOutcome<MeterSnapshot> run(
  List<MeterSnapshot> local,
  List<RemoteRecord> remoteRows,
) {
  return mergeById<MeterSnapshot>(
    local: local,
    remote: remoteRows,
    idOf: (MeterSnapshot s) => s.id,
    updatedOf: (MeterSnapshot s) => s.updatedAt,
    fromJson: MeterSnapshot.fromJson,
  );
}

void main() {
  group('mergeById (cloud sync reconciliation)', () {
    test('remote-only record is adopted locally', () {
      final MergeOutcome<MeterSnapshot> out =
          run(<MeterSnapshot>[], <RemoteRecord>[remote(snap('a', minute: 0))]);
      expect(out.merged.map((MeterSnapshot s) => s.id), <String>['a']);
      expect(out.toPush, isEmpty);
    });

    test('local-only record is kept and queued for push', () {
      final MeterSnapshot a = snap('a', minute: 0);
      final MergeOutcome<MeterSnapshot> out = run(<MeterSnapshot>[a], <RemoteRecord>[]);
      expect(out.merged.single.id, 'a');
      expect(out.toPush.single.id, 'a');
    });

    test('newer remote edit wins over older local', () {
      final MeterSnapshot localOld = snap('a', minute: 0, sub: 100);
      final MeterSnapshot remoteNew = snap('a', minute: 10, sub: 250);
      final MergeOutcome<MeterSnapshot> out =
          run(<MeterSnapshot>[localOld], <RemoteRecord>[remote(remoteNew)]);
      expect(out.merged.single.subMeter, 250);
      expect(out.toPush, isEmpty);
    });

    test('newer local edit wins and is queued for push', () {
      final MeterSnapshot localNew = snap('a', minute: 10, sub: 300);
      final MeterSnapshot remoteOld = snap('a', minute: 0, sub: 100);
      final MergeOutcome<MeterSnapshot> out =
          run(<MeterSnapshot>[localNew], <RemoteRecord>[remote(remoteOld)]);
      expect(out.merged.single.subMeter, 300);
      expect(out.toPush.single.id, 'a');
    });

    test('a newer remote tombstone removes the local record', () {
      final MeterSnapshot localOld = snap('a', minute: 0);
      final RemoteRecord tomb = remote(snap('a', minute: 10), deleted: true);
      final MergeOutcome<MeterSnapshot> out =
          run(<MeterSnapshot>[localOld], <RemoteRecord>[tomb]);
      expect(out.merged, isEmpty);
      expect(out.toPush, isEmpty);
    });

    test('a stale remote tombstone does not remove a newer local edit', () {
      final MeterSnapshot localNew = snap('a', minute: 10, sub: 500);
      final RemoteRecord tomb = remote(snap('a', minute: 0), deleted: true);
      final MergeOutcome<MeterSnapshot> out =
          run(<MeterSnapshot>[localNew], <RemoteRecord>[tomb]);
      expect(out.merged.single.subMeter, 500);
      expect(out.toPush.single.id, 'a');
    });

    test('remote-only tombstone is simply ignored', () {
      final RemoteRecord tomb = remote(snap('a', minute: 5), deleted: true);
      final MergeOutcome<MeterSnapshot> out =
          run(<MeterSnapshot>[], <RemoteRecord>[tomb]);
      expect(out.merged, isEmpty);
      expect(out.toPush, isEmpty);
    });

    test('disjoint sets union without duplicates', () {
      final MeterSnapshot local = snap('local', minute: 0);
      final RemoteRecord onlyRemote = remote(snap('remote', minute: 0));
      final MergeOutcome<MeterSnapshot> out =
          run(<MeterSnapshot>[local], <RemoteRecord>[onlyRemote]);
      expect(out.merged.map((MeterSnapshot s) => s.id).toSet(),
          <String>{'local', 'remote'});
      expect(out.toPush.map((MeterSnapshot s) => s.id), <String>['local']);
    });
  });
}
