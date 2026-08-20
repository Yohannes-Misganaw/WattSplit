import 'dart:convert';

import 'package:http/http.dart' as http;

import 'sync_config.dart';

class RemoteRecord {
  RemoteRecord({
    required this.id,
    required this.updatedAt,
    required this.deleted,
    this.json,
  });

  final String id;
  final DateTime updatedAt;

  final bool deleted;

  final Map<String, dynamic>? json;
}

class RemoteData {
  RemoteData({required this.snapshots, required this.bills});
  final List<RemoteRecord> snapshots;
  final List<RemoteRecord> bills;
}

class SyncException implements Exception {
  SyncException(this.message);
  final String message;
  @override
  String toString() => message;
}

class MergeOutcome<T> {
  MergeOutcome(this.merged, this.toPush);
  final List<T> merged;
  final List<T> toPush;
}

class SheetsSyncService {
  SheetsSyncService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const Duration _timeout = Duration(seconds: 25);

  Future<RemoteData> pull(SyncConfig cfg) async {
    final Map<String, dynamic> body =
        await _post(cfg, <String, dynamic>{'action': 'pull'});
    return RemoteData(
      snapshots: _rows(body['snapshots']),
      bills: _rows(body['bills']),
    );
  }

  Future<void> push(SyncConfig cfg, List<Map<String, dynamic>> ops) async {
    if (ops.isEmpty) return;
    await _post(cfg, <String, dynamic>{'action': 'push', 'ops': ops});
  }

  List<RemoteRecord> _rows(dynamic raw) {
    if (raw is! List) return const <RemoteRecord>[];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(_toRemote)
        .toList(growable: false);
  }

  RemoteRecord _toRemote(Map<String, dynamic> m) {
    final dynamic ua = m['updatedAt'];
    final DateTime updatedAt = ua is num
        ? DateTime.fromMillisecondsSinceEpoch(ua.toInt())
        : DateTime.tryParse('$ua') ?? DateTime.fromMillisecondsSinceEpoch(0);

    final dynamic rawJson = m['json'];
    Map<String, dynamic>? json;
    if (rawJson is Map) {
      json = Map<String, dynamic>.from(rawJson);
    } else if (rawJson is String && rawJson.trim().isNotEmpty) {
      final dynamic decoded = jsonDecode(rawJson);
      if (decoded is Map) json = Map<String, dynamic>.from(decoded);
    }

    final dynamic del = m['deleted'];
    final bool deleted =
        del == true || del == 1 || del == 'TRUE' || del == 'true';

    return RemoteRecord(
      id: '${m['id']}',
      updatedAt: updatedAt,
      deleted: deleted,
      json: json,
    );
  }

  Future<Map<String, dynamic>> _post(
    SyncConfig cfg,
    Map<String, dynamic> payload,
  ) async {
    final Uri uri = Uri.parse(cfg.endpoint.trim());
    http.Response res;
    try {
      res = await _client
          .post(
            uri,
            headers: const <String, String>{
              'Content-Type': 'application/json',
            },
            body: jsonEncode(<String, dynamic>{'token': cfg.token, ...payload}),
          )
          .timeout(_timeout);
    } catch (e) {
      throw SyncException('Network error: $e');
    }

    if (res.statusCode != 200) {
      throw SyncException('Server returned HTTP ${res.statusCode}.');
    }

    Map<String, dynamic> body;
    try {
      body = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      throw SyncException(
        'Unexpected response. Check the Web App URL and that it is deployed '
        'with access set to "Anyone".',
      );
    }

    if (body['ok'] != true) {
      throw SyncException('${body['error'] ?? 'Sync failed.'}');
    }
    return body;
  }

  void dispose() => _client.close();
}

MergeOutcome<T> mergeById<T>({
  required List<T> local,
  required List<RemoteRecord> remote,
  required String Function(T) idOf,
  required DateTime Function(T) updatedOf,
  required T Function(Map<String, dynamic>) fromJson,
}) {
  final Map<String, T> localById = <String, T>{
    for (final T item in local) idOf(item): item,
  };
  final Map<String, RemoteRecord> remoteById = <String, RemoteRecord>{
    for (final RemoteRecord r in remote) r.id: r,
  };

  final List<T> merged = <T>[];
  final List<T> toPush = <T>[];
  final Set<String> ids = <String>{...localById.keys, ...remoteById.keys};

  for (final String id in ids) {
    final T? l = localById[id];
    final RemoteRecord? r = remoteById[id];

    if (r == null) {
      merged.add(l as T);
      toPush.add(l);
    } else if (l == null) {
      if (!r.deleted && r.json != null) merged.add(fromJson(r.json!));
    } else if (r.updatedAt.isAfter(updatedOf(l))) {
      if (r.deleted) {
      } else if (r.json != null) {
        merged.add(fromJson(r.json!));
      } else {
        merged.add(l);
      }
    } else if (updatedOf(l).isAfter(r.updatedAt)) {
      merged.add(l);
      toPush.add(l);
    } else {
      merged.add(l);
    }
  }

  return MergeOutcome<T>(merged, toPush);
}
