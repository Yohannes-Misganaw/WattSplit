import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/strings.dart';
import '../models/bill.dart';
import '../models/snapshot.dart';
import '../services/calculator.dart';
import '../services/sheets_sync_service.dart';
import '../services/sync_config.dart';

class AppState extends ChangeNotifier {
  AppState({SheetsSyncService? sync})
      : _sync = sync ?? SheetsSyncService();

  static const String _snapshotsKey = 'watt_split.snapshots.v1';
  static const String _billsKey = 'watt_split.bills.v1';
  static const String _localeKey = 'watt_split.locale.v1';
  static const String _geezKey = 'watt_split.geez.v1';
  static const String _outboxKey = 'watt_split.outbox.v1';
  static const String _syncEndpointKey = 'watt_split.sync.endpoint.v1';
  static const String _syncTokenKey = 'watt_split.sync.token.v1';
  static const String _syncEnabledKey = 'watt_split.sync.enabled.v1';
  static const String _lastSyncKey = 'watt_split.sync.last.v1';

  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('am'),
  ];

  final List<MeterSnapshot> _snapshots = <MeterSnapshot>[];
  final List<Bill> _bills = <Bill>[];
  bool _loaded = false;

  Locale _locale = const Locale('am');
  bool _useGeezNumerals = false;

  final SheetsSyncService _sync;
  SyncConfig _syncConfig = const SyncConfig(
    endpoint: SyncConfig.defaultEndpoint,
    token: SyncConfig.defaultToken,
  );

  final List<Map<String, dynamic>> _outbox = <Map<String, dynamic>>[];

  bool _syncing = false;
  String? _syncError;
  DateTime? _lastSyncedAt;

  bool get isLoaded => _loaded;

  Locale get locale => _locale;
  bool get useGeezNumerals => _useGeezNumerals;
  bool get isAmharic => _locale.languageCode == 'am';

  S get strings => S.of(_locale);

  Future<void> setLocale(Locale locale) async {
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, locale.languageCode);
  }

  Future<void> toggleLanguage() =>
      setLocale(isAmharic ? const Locale('en') : const Locale('am'));

  Future<void> setUseGeezNumerals(bool value) async {
    if (_useGeezNumerals == value) return;
    _useGeezNumerals = value;
    notifyListeners();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_geezKey, value);
  }

  SyncConfig get syncConfig => _syncConfig;
  bool get isSyncing => _syncing;
  String? get syncError => _syncError;
  DateTime? get lastSyncedAt => _lastSyncedAt;

  bool get isSyncReady => _syncConfig.isConfigured && _syncConfig.enabled;

  int get pendingSyncCount => _outbox.length;

  Future<void> setSyncConfig({
    String? endpoint,
    String? token,
    bool? enabled,
  }) async {
    _syncConfig = _syncConfig.copyWith(
      endpoint: endpoint,
      token: token,
      enabled: enabled,
    );
    _syncError = null;
    notifyListeners();
    await _persistSyncMeta();
    if (isSyncReady) unawaited(syncNow(silent: true));
  }

  List<MeterSnapshot> get snapshots {
    final List<MeterSnapshot> list = List<MeterSnapshot>.of(_snapshots);
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<Bill> get bills {
    final List<Bill> list = List<Bill>.of(_bills);
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Bill? get latestBill => bills.isNotEmpty ? bills.first : null;

  Future<void> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final String? localeCode = prefs.getString(_localeKey);
    if (localeCode == 'en' || localeCode == 'am') {
      _locale = Locale(localeCode!);
    }
    _useGeezNumerals = prefs.getBool(_geezKey) ?? false;

    final String? snapJson = prefs.getString(_snapshotsKey);
    if (snapJson != null) {
      final List<dynamic> raw = jsonDecode(snapJson) as List<dynamic>;
      _snapshots
        ..clear()
        ..addAll(raw.map(
          (dynamic e) => MeterSnapshot.fromJson(e as Map<String, dynamic>),
        ));
    }

    final String? billJson = prefs.getString(_billsKey);
    if (billJson != null) {
      final List<dynamic> raw = jsonDecode(billJson) as List<dynamic>;
      _bills
        ..clear()
        ..addAll(raw.map(
          (dynamic e) => Bill.fromJson(e as Map<String, dynamic>),
        ));
    }

    _syncConfig = SyncConfig(
      endpoint: prefs.getString(_syncEndpointKey) ?? SyncConfig.defaultEndpoint,
      token: prefs.getString(_syncTokenKey) ?? SyncConfig.defaultToken,
      enabled: prefs.getBool(_syncEnabledKey) ?? true,
    );
    final String? outboxJson = prefs.getString(_outboxKey);
    if (outboxJson != null) {
      final List<dynamic> raw = jsonDecode(outboxJson) as List<dynamic>;
      _outbox
        ..clear()
        ..addAll(raw.map((dynamic e) => Map<String, dynamic>.from(e as Map)));
    }
    final int? lastMs = prefs.getInt(_lastSyncKey);
    if (lastMs != null) {
      _lastSyncedAt = DateTime.fromMillisecondsSinceEpoch(lastMs);
    }

    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _snapshotsKey,
      jsonEncode(_snapshots.map((MeterSnapshot s) => s.toJson()).toList()),
    );
    await prefs.setString(
      _billsKey,
      jsonEncode(_bills.map((Bill b) => b.toJson()).toList()),
    );
    await prefs.setString(_outboxKey, jsonEncode(_outbox));
  }

  Future<void> _persistSyncMeta() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_syncEndpointKey, _syncConfig.endpoint);
    await prefs.setString(_syncTokenKey, _syncConfig.token);
    await prefs.setBool(_syncEnabledKey, _syncConfig.enabled);
    if (_lastSyncedAt != null) {
      await prefs.setInt(_lastSyncKey, _lastSyncedAt!.millisecondsSinceEpoch);
    }
  }

  Future<MeterSnapshot> addSnapshot({
    required DateTime date,
    required double mainMeter,
    required double subMeter,
  }) async {
    final MeterSnapshot snapshot = MeterSnapshot(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      date: DateTime(date.year, date.month, date.day),
      mainMeter: mainMeter,
      subMeter: subMeter,
    );
    _snapshots.add(snapshot);
    _enqueue(_snapshotOp(snapshot));
    notifyListeners();
    await _persist();
    _kickBackgroundSync();
    return snapshot;
  }

  Future<void> updateSnapshot(
    String id, {
    DateTime? date,
    double? mainMeter,
    double? subMeter,
  }) async {
    final int i = _snapshots.indexWhere((MeterSnapshot s) => s.id == id);
    if (i == -1) return;
    _snapshots[i] = _snapshots[i].copyWith(
      date: date == null ? null : DateTime(date.year, date.month, date.day),
      mainMeter: mainMeter,
      subMeter: subMeter,
      updatedAt: DateTime.now(),
    );
    _enqueue(_snapshotOp(_snapshots[i]));
    notifyListeners();
    await _persist();
    _kickBackgroundSync();
  }

  Future<void> deleteSnapshot(String id) async {
    final int i = _snapshots.indexWhere((MeterSnapshot s) => s.id == id);
    if (i == -1) return;
    final MeterSnapshot removed = _snapshots.removeAt(i);
    _enqueue(_snapshotOp(removed, deleted: true));
    notifyListeners();
    await _persist();
    _kickBackgroundSync();
  }

  Bill previewBill({
    required double eeuMeterReading,
    required double eeuConsumption,
    required double totalAmount,
    String? gregorianPeriod,
    String? ethiopianPeriod,
    double? manualBaselineSubMeter,
  }) {
    return Calculator.buildBill(
      CalcInput(
        eeuMeterReading: eeuMeterReading,
        eeuConsumption: eeuConsumption,
        totalAmount: totalAmount,
        snapshots: snapshots,
        previousBill: latestBill,
        manualBaselineSubMeter: manualBaselineSubMeter,
        gregorianPeriod: gregorianPeriod,
        ethiopianPeriod: ethiopianPeriod,
      ),
      id: DateTime.now().microsecondsSinceEpoch.toString(),
    );
  }

  Future<void> addBill(Bill bill) async {
    _bills.add(bill);
    _enqueue(_billOp(bill));
    notifyListeners();
    await _persist();
    _kickBackgroundSync();
  }

  Future<void> deleteBill(String id) async {
    final int i = _bills.indexWhere((Bill b) => b.id == id);
    if (i == -1) return;
    final Bill removed = _bills.removeAt(i);
    _enqueue(_billOp(removed, deleted: true));
    notifyListeners();
    await _persist();
    _kickBackgroundSync();
  }

  Future<void> clearAll() async {
    _snapshots.clear();
    _bills.clear();
    notifyListeners();
    await _persist();
  }

  Future<void> syncNow({bool silent = false}) async {
    if (_syncing) return;
    if (!isSyncReady) {
      if (!silent) {
        _syncError = 'Backup is not set up yet.';
        notifyListeners();
      }
      return;
    }

    _syncing = true;
    _syncError = null;
    notifyListeners();

    try {
      await _flush();

      final RemoteData remote = await _sync.pull(_syncConfig);
      final MergeOutcome<MeterSnapshot> snaps = mergeById<MeterSnapshot>(
        local: _snapshots,
        remote: remote.snapshots,
        idOf: (MeterSnapshot s) => s.id,
        updatedOf: (MeterSnapshot s) => s.updatedAt,
        fromJson: MeterSnapshot.fromJson,
      );
      final MergeOutcome<Bill> bills = mergeById<Bill>(
        local: _bills,
        remote: remote.bills,
        idOf: (Bill b) => b.id,
        updatedOf: (Bill b) => b.updatedAt,
        fromJson: Bill.fromJson,
      );
      _snapshots
        ..clear()
        ..addAll(snaps.merged);
      _bills
        ..clear()
        ..addAll(bills.merged);

      for (final MeterSnapshot s in snaps.toPush) {
        _enqueue(_snapshotOp(s));
      }
      for (final Bill b in bills.toPush) {
        _enqueue(_billOp(b));
      }
      await _flush();

      _lastSyncedAt = DateTime.now();
      await _persist();
      await _persistSyncMeta();
      _syncError = null;
    } on SyncException catch (e) {
      _syncError = e.message;
    } catch (e) {
      _syncError = e.toString();
    } finally {
      _syncing = false;
      notifyListeners();
    }
  }

  void _kickBackgroundSync() {
    if (!isSyncReady || _outbox.isEmpty || _syncing) return;
    unawaited(_backgroundFlush());
  }

  Future<void> _backgroundFlush() async {
    if (_syncing || !isSyncReady || _outbox.isEmpty) return;
    _syncing = true;
    _syncError = null;
    notifyListeners();
    try {
      await _flush();
      _lastSyncedAt = DateTime.now();
      await _persist();
      await _persistSyncMeta();
    } on SyncException catch (e) {
      _syncError = e.message;
    } catch (e) {
      _syncError = e.toString();
    } finally {
      _syncing = false;
      notifyListeners();
    }
  }

  Future<void> _flush() async {
    if (_outbox.isEmpty) return;
    final List<Map<String, dynamic>> batch =
        List<Map<String, dynamic>>.from(_outbox);
    await _sync.push(_syncConfig, batch);
    _outbox.clear();
    await _persist();
  }

  void _enqueue(Map<String, dynamic> op) {
    _outbox.removeWhere(
      (Map<String, dynamic> o) => o['type'] == op['type'] && o['id'] == op['id'],
    );
    _outbox.add(op);
  }

  Map<String, dynamic> _snapshotOp(MeterSnapshot s, {bool deleted = false}) {
    return <String, dynamic>{
      'type': 'snapshot',
      'id': s.id,
      'deleted': deleted,
      'updatedAt': (deleted ? DateTime.now() : s.updatedAt)
          .millisecondsSinceEpoch,
      'record': s.toJson(),
      'fields': <String, dynamic>{
        'date': s.date.toIso8601String().split('T').first,
        'mainMeter': s.mainMeter,
        'subMeter': s.subMeter,
      },
    };
  }

  Map<String, dynamic> _billOp(Bill b, {bool deleted = false}) {
    return <String, dynamic>{
      'type': 'bill',
      'id': b.id,
      'deleted': deleted,
      'updatedAt': (deleted ? DateTime.now() : b.updatedAt)
          .millisecondsSinceEpoch,
      'record': b.toJson(),
      'fields': <String, dynamic>{
        'period': b.periodLabel,
        'totalAmount': b.totalAmount,
        'yourShare': b.tenantBillShare,
      },
    };
  }

  @override
  void dispose() {
    _sync.dispose();
    super.dispose();
  }
}
