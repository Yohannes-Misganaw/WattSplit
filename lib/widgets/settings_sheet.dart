import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme.dart';

Future<void> showSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (_) => const _SettingsSheet(),
  );
}

class _SettingsSheet extends StatefulWidget {
  const _SettingsSheet();

  @override
  State<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<_SettingsSheet> {
  late final TextEditingController _urlCtl;
  late final TextEditingController _tokenCtl;

  @override
  void initState() {
    super.initState();
    final AppState app = context.read<AppState>();
    _urlCtl = TextEditingController(text: app.syncConfig.endpoint);
    _tokenCtl = TextEditingController(text: app.syncConfig.token);
  }

  @override
  void dispose() {
    _urlCtl.dispose();
    _tokenCtl.dispose();
    super.dispose();
  }

  void _saveConfig(AppState app, {bool? enabled}) {
    app.setSyncConfig(
      endpoint: _urlCtl.text.trim(),
      token: _tokenCtl.text.trim(),
      enabled: enabled,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState app = context.watch<AppState>();
    final S loc = app.strings;
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
        child: SingleChildScrollView(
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
                loc.settings,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slate900,
                ),
              ),
              const SizedBox(height: 18),

              _label(loc.language),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _LangButton(
                      label: loc.languageAmharic,
                      selected: app.isAmharic,
                      onTap: () => app.setLocale(const Locale('am')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _LangButton(
                      label: loc.languageEnglish,
                      selected: !app.isAmharic,
                      onTap: () => app.setLocale(const Locale('en')),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              _boxed(
                SwitchListTile(
                  value: app.useGeezNumerals,
                  onChanged: (bool v) => app.setUseGeezNumerals(v),
                  activeTrackColor: AppColors.emerald600,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                  title: Text(
                    loc.geezNumerals,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate900,
                    ),
                  ),
                  subtitle: Text(
                    loc.geezNumeralsSub,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.slate500,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 22),
              _label(loc.backupSync),
              const SizedBox(height: 4),
              Text(
                loc.backupSyncSub,
                style: const TextStyle(fontSize: 12.5, color: AppColors.slate500),
              ),
              const SizedBox(height: 10),

              _boxed(
                SwitchListTile(
                  value: app.syncConfig.enabled,
                  onChanged: (bool v) => _saveConfig(app, enabled: v),
                  activeTrackColor: AppColors.emerald600,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                  title: Text(
                    loc.autoBackup,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate900,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _urlCtl,
                keyboardType: TextInputType.url,
                autocorrect: false,
                enableSuggestions: false,
                style: const TextStyle(fontSize: 13.5),
                decoration: InputDecoration(
                  labelText: loc.webAppUrl,
                  hintText: loc.webAppUrlHint,
                ),
                onEditingComplete: () => _saveConfig(app),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _tokenCtl,
                autocorrect: false,
                enableSuggestions: false,
                style: const TextStyle(fontSize: 13.5),
                decoration: InputDecoration(
                  labelText: loc.sharedSecret,
                  hintText: loc.sharedSecretHint,
                ),
                onEditingComplete: () => _saveConfig(app),
              ),
              const SizedBox(height: 6),
              Text(
                loc.syncSetupHint,
                style: const TextStyle(fontSize: 11.5, color: AppColors.slate400),
              ),
              const SizedBox(height: 12),

              _SyncStatus(app: app, loc: loc),
              const SizedBox(height: 10),

              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: app.isSyncing
                          ? null
                          : () {
                              _saveConfig(app);
                              app.syncNow();
                            },
                      icon: app.isSyncing
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.cloud_sync_outlined, size: 20),
                      label: Text(app.isSyncing ? loc.syncingNow : loc.syncNow),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: Text(loc.done),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.slate600,
        ),
      );

  Widget _boxed(Widget child) => Container(
        decoration: BoxDecoration(
          color: AppColors.slate50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.slate200),
        ),
        child: child,
      );
}

class _SyncStatus extends StatelessWidget {
  const _SyncStatus({required this.app, required this.loc});

  final AppState app;
  final S loc;

  String _relative(DateTime t) {
    final Duration d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return loc.justNow;
    if (d.inHours < 1) return loc.agoMinutes(d.inMinutes);
    if (d.inDays < 1) return loc.agoHours(d.inHours);
    return loc.agoDays(d.inDays);
  }

  @override
  Widget build(BuildContext context) {
    late final IconData icon;
    late final Color color;
    late final String text;

    if (app.isSyncing) {
      icon = Icons.cloud_sync_outlined;
      color = AppColors.slate500;
      text = loc.syncingNow;
    } else if (app.syncError != null) {
      icon = Icons.error_outline;
      color = AppColors.red600;
      text = loc.syncFailed(app.syncError!);
    } else if (!app.syncConfig.isConfigured) {
      icon = Icons.cloud_off_outlined;
      color = AppColors.slate400;
      text = loc.notBackedUpYet;
    } else if (app.pendingSyncCount > 0) {
      icon = Icons.cloud_upload_outlined;
      color = AppColors.amber700;
      text = loc.pendingChanges(app.pendingSyncCount);
    } else if (app.lastSyncedAt != null) {
      icon = Icons.cloud_done_outlined;
      color = AppColors.emerald700;
      text = '${loc.backedUpAll} · ${_relative(app.lastSyncedAt!)}';
    } else {
      icon = Icons.cloud_queue_outlined;
      color = AppColors.slate400;
      text = loc.notBackedUpYet;
    }

    return Row(
      children: <Widget>[
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
                fontSize: 12.5, color: color, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _LangButton extends StatelessWidget {
  const _LangButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.emerald50 : AppColors.slate50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.emerald600 : AppColors.slate200,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (selected)
              const Padding(
                padding: EdgeInsets.only(right: 6),
                child: Icon(Icons.check_circle,
                    size: 18, color: AppColors.emerald700),
              ),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: selected ? AppColors.emerald700 : AppColors.slate700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
