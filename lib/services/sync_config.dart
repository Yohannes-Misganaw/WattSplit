class SyncConfig {
  const SyncConfig({
    required this.endpoint,
    required this.token,
    this.enabled = true,
  });

  final String endpoint;

  final String token;

  final bool enabled;

  bool get isConfigured =>
      endpoint.trim().isNotEmpty && token.trim().isNotEmpty;

  static const String defaultEndpoint =
      String.fromEnvironment('WATT_SYNC_URL', defaultValue: '');
  static const String defaultToken =
      String.fromEnvironment('WATT_SYNC_TOKEN', defaultValue: '');

  SyncConfig copyWith({String? endpoint, String? token, bool? enabled}) {
    return SyncConfig(
      endpoint: endpoint ?? this.endpoint,
      token: token ?? this.token,
      enabled: enabled ?? this.enabled,
    );
  }
}
