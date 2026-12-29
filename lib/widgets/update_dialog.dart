import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../services/logging_service.dart';
import '../services/update_service.dart';

/// Silent check ran when the app opens. Shows the update dialog only when a
/// newer version exists; any error (for example offline) is ignored.
Future<void> checkForUpdateOnStartup(
  BuildContext context, {
  required String currentVersion,
  UpdateService? service,
}) async {
  if (!UpdateService.isSupported) return;
  try {
    final update = await (service ?? UpdateService()).checkForUpdate(
      currentVersion: currentVersion,
    );
    if (update == null || !context.mounted) return;
    await showUpdateDialog(
      context,
      update: update,
      currentVersion: currentVersion,
      service: service,
    );
  } catch (e) {
    LoggingService.info('Update check skipped: $e');
  }
}

/// Manual check from the sidebar button. Always gives feedback: opens the
/// dialog when an update exists, or shows a short message.
Future<void> runManualUpdateCheck(
  BuildContext context, {
  required String currentVersion,
  UpdateService? service,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    final update = await (service ?? UpdateService()).checkForUpdate(
      currentVersion: currentVersion,
    );
    if (!context.mounted) return;
    if (update != null) {
      await showUpdateDialog(
        context,
        update: update,
        currentVersion: currentVersion,
        service: service,
      );
    } else {
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.updateCheckUpToDate)),
      );
    }
  } catch (e) {
    LoggingService.warning('Update check failed: $e');
    messenger?.showSnackBar(
      SnackBar(
        content: Text(l10n.updateCheckFailed(updateErrorReason(l10n, e))),
      ),
    );
  }
}

/// Short, localized explanation for an update failure. Keeps the real cause
/// (TLS, timeout, proxy, server status) instead of blaming the connection for
/// every error.
String updateErrorReason(AppLocalizations l10n, Object error) {
  if (error is UpdateCheckException) {
    switch (error.kind) {
      case UpdateFailureKind.offline:
        return l10n.updateErrorOffline;
      case UpdateFailureKind.timeout:
        return l10n.updateErrorTimeout;
      case UpdateFailureKind.tls:
        return l10n.updateErrorTls;
      case UpdateFailureKind.proxy:
        return l10n.updateErrorProxy;
      case UpdateFailureKind.rateLimited:
        return l10n.updateErrorRateLimit;
      case UpdateFailureKind.httpStatus:
        final code = error.statusCode;
        if (code != null) return l10n.updateErrorServer(code);
        return l10n.updateErrorUnknown(error.detail);
      case UpdateFailureKind.unknown:
        return l10n.updateErrorUnknown(error.detail);
    }
  }
  return l10n.updateErrorUnknown(_cleanErrorText(error));
}

Future<void> showUpdateDialog(
  BuildContext context, {
  required AppUpdate update,
  required String currentVersion,
  UpdateService? service,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => UpdateDialog(
      update: update,
      currentVersion: currentVersion,
      service: service,
    ),
  );
}

enum _UpdatePhase { prompt, downloading, verifying, installing, failed }

/// Dialog that explains the new version, downloads the setup exe with a
/// progress bar, then runs the installer silently and restarts the app.
class UpdateDialog extends StatefulWidget {
  final AppUpdate update;
  final String currentVersion;
  final UpdateService? service;

  const UpdateDialog({
    super.key,
    required this.update,
    required this.currentVersion,
    this.service,
  });

  @override
  State<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<UpdateDialog> {
  _UpdatePhase _phase = _UpdatePhase.prompt;
  int _received = 0;
  int? _total;
  Object? _error;
  bool _installFailed = false;

  UpdateService get _service => widget.service ?? UpdateService();

  Future<void> _startUpdate() async {
    setState(() {
      _phase = _UpdatePhase.downloading;
      _received = 0;
      _total = null;
      _error = null;
      _installFailed = false;
    });
    try {
      final file = await _service.downloadUpdate(
        widget.update,
        onProgress: (received, total) {
          if (!mounted) return;
          setState(() {
            _received = received;
            _total = total;
          });
        },
      );
      if (!mounted) return;
      setState(() => _phase = _UpdatePhase.verifying);
      // Small pause so the "checking file" line does not flash on fast disks.
      await Future<void>.delayed(const Duration(milliseconds: 300));
      if (!mounted) return;
      setState(() => _phase = _UpdatePhase.installing);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      try {
        await _service.launchInstallerAndExit(file);
      } catch (e) {
        LoggingService.warning('Launching update installer failed: $e');
        if (!mounted) return;
        setState(() {
          _phase = _UpdatePhase.failed;
          _installFailed = true;
          _error = e;
        });
      }
    } catch (e) {
      LoggingService.warning('Update download failed: $e');
      if (!mounted) return;
      setState(() {
        _phase = _UpdatePhase.failed;
        _installFailed = false;
        _error = e;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final busy =
        _phase == _UpdatePhase.downloading ||
        _phase == _UpdatePhase.verifying ||
        _phase == _UpdatePhase.installing;

    return PopScope(
      canPop: !busy,
      child: AlertDialog(
        title: Row(
          children: [
            Icon(Icons.system_update_alt, color: theme.colorScheme.primary),
            const SizedBox(width: 10),
            Expanded(child: Text(l10n.updateAvailableTitle)),
          ],
        ),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.updateAvailableMessage(
                  widget.update.version,
                  widget.currentVersion,
                ),
              ),
              if (widget.update.notes.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  l10n.updateNotesTitle,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxHeight: 180),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.5,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      widget.update.notes,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              ..._buildStatus(l10n, theme),
            ],
          ),
        ),
        actions: _buildActions(l10n),
      ),
    );
  }

  List<Widget> _buildStatus(AppLocalizations l10n, ThemeData theme) {
    switch (_phase) {
      case _UpdatePhase.prompt:
        return const [];
      case _UpdatePhase.downloading:
        final total = _total;
        final percent = total != null && total > 0
            ? ((_received / total) * 100).clamp(0, 100).toInt()
            : 0;
        return [
          LinearProgressIndicator(
            value: total != null && total > 0 ? _received / total : null,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.updateDownloading(percent),
            style: theme.textTheme.bodySmall,
          ),
        ];
      case _UpdatePhase.verifying:
        return [
          const LinearProgressIndicator(),
          const SizedBox(height: 8),
          Text(l10n.updateVerifying, style: theme.textTheme.bodySmall),
        ];
      case _UpdatePhase.installing:
        return [
          const LinearProgressIndicator(),
          const SizedBox(height: 8),
          Text(l10n.updateInstalling, style: theme.textTheme.bodySmall),
        ];
      case _UpdatePhase.failed:
        final error = _error;
        final reason = error is UpdateVerificationException
            ? error.message
            : updateErrorReason(l10n, error ?? '');
        final message = _installFailed
            ? l10n.updateInstallFailed(reason)
            : l10n.updateDownloadFailed(reason);
        return [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.colorScheme.errorContainer.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
          ),
        ];
    }
  }

  List<Widget> _buildActions(AppLocalizations l10n) {
    switch (_phase) {
      case _UpdatePhase.prompt:
        return [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.updateLater),
          ),
          FilledButton.icon(
            onPressed: _startUpdate,
            icon: const Icon(Icons.download, size: 18),
            label: Text(l10n.updateInstallNow),
          ),
        ];
      case _UpdatePhase.downloading:
      case _UpdatePhase.verifying:
      case _UpdatePhase.installing:
        return const [];
      case _UpdatePhase.failed:
        return [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.updateClose),
          ),
          FilledButton(onPressed: _startUpdate, child: Text(l10n.updateRetry)),
        ];
    }
  }
}

String _cleanErrorText(Object error) {
  final text = error
      .toString()
      .replaceFirst(RegExp(r'^\w*Exception:?\s*'), '')
      .trim();
  return text.length > 120 ? '${text.substring(0, 120)}…' : text;
}
