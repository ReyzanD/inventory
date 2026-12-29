import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/pos_transaction.dart';
import '../providers/inventory_provider.dart';
import '../services/backup_service.dart';
import '../services/local_database_service.dart';
import '../services/logging_service.dart';
import '../services/pos_import_service.dart';
import '../utils/app_icons.dart';
import '../utils/error_handler.dart';
import '../widgets/shell/shell_models.dart';
import 'pos_transaction_import_preview_screen.dart';
import '../themes/app_colors.dart';
import '../themes/app_theme.dart';
import 'settings_screen.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];

class BackupRestoreScreen extends StatefulWidget {
  const BackupRestoreScreen({super.key});

  @override
  State<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends State<BackupRestoreScreen> {
  final BackupService _backupService = BackupService();
  final PosImportService _posImportService = PosImportService();
  final LocalDatabaseService _databaseService = LocalDatabaseService.shared;

  bool _isBackingUp = false;
  bool _isRestoring = false;
  bool _isImportingPos = false;
  String _statusMessage = '';
  _StatusTone _statusTone = _StatusTone.neutral;
  DateTime? _lastBackupAt;

  @override
  void initState() {
    super.initState();
    _loadBackupStatus();
  }

  bool get _isDesktop =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.linux ||
          defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.macOS);

  Future<void> _loadBackupStatus() async {
    final lastBackup = await _backupService.lastBackupAt();
    if (!mounted) return;
    setState(() => _lastBackupAt = lastBackup);
  }

  Future<void> _createBackup() async {
    final localizations = AppLocalizations.of(context)!;
    setState(() {
      _isBackingUp = true;
      _statusMessage = localizations.backupInProgress;
      _statusTone = _StatusTone.info;
    });

    try {
      final bytes = await _backupService.createBackupArchive();
      if (!mounted) return;

      // Desktop file dialogs go through the XDG portal, which does not show a
      // usable dialog in every desktop session. Saving straight to Downloads
      // keeps the backup flow working there.
      if (_isDesktop) {
        final file = await _backupService.saveBackupCopy(bytes);
        if (!mounted) return;
        setState(() {
          _statusMessage = localizations.backupSavedTo(file.path);
          _statusTone = _StatusTone.success;
        });
        await _loadBackupStatus();
        return;
      }

      final action = await showDialog<String>(
        context: context,
        builder: (context) {
          final l10n = AppLocalizations.of(context)!;
          return AlertDialog(
            title: Text(l10n.backupData),
            content: Text(l10n.chooseExportMethod),
            actions: [
              TextButton.icon(
                icon: const Icon(Icons.save),
                label: Text(l10n.saveFile),
                onPressed: () => Navigator.pop(context, 'save'),
              ),
              TextButton.icon(
                icon: const Icon(Icons.share),
                label: Text(l10n.share),
                onPressed: () => Navigator.pop(context, 'share'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.cancel),
              ),
            ],
          );
        },
      );

      if (action == null) {
        setState(() {
          _statusMessage = '';
          _statusTone = _StatusTone.neutral;
        });
        return;
      }

      final fileName = 'BonInv-backup-${_fileTimestamp()}.zip';
      if (action == 'save') {
        final savedUri = await FilePicker.saveFile(
          dialogTitle: localizations.saveBackupDialogTitle,
          fileName: fileName,
          bytes: bytes,
          mimeType: 'application/zip',
        );
        if (savedUri != null) {
          await _backupService.recordBackup(filePath: savedUri.path);
          if (mounted) {
            setState(() {
              _statusMessage = '${localizations.fileSavedTo} ${savedUri.path}';
              _statusTone = _StatusTone.success;
            });
          }
        } else if (mounted) {
          setState(() {
            _statusMessage = '';
            _statusTone = _StatusTone.neutral;
          });
        }
      } else {
        final tempDirectory = await getTemporaryDirectory();
        final file = File('${tempDirectory.path}/$fileName');
        await file.writeAsBytes(bytes, flush: true);
        final result = await SharePlus.instance.share(
          ShareParams(
            files: [XFile(file.path, mimeType: 'application/zip')],
            text: localizations.backupShareText,
          ),
        );
        if (result.status != ShareResultStatus.dismissed) {
          await _backupService.recordBackup();
          if (mounted) {
            setState(() {
              _statusMessage = localizations.backupCreatedSuccessfully;
              _statusTone = _StatusTone.success;
            });
          }
        } else if (mounted) {
          setState(() {
            _statusMessage = '';
            _statusTone = _StatusTone.neutral;
          });
        }
      }

      await _loadBackupStatus();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _statusMessage = '${localizations.failedToCreateBackup}: $e';
        _statusTone = _StatusTone.danger;
      });
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: localizations.failedToCreateBackup,
      );
    } finally {
      if (mounted) setState(() => _isBackingUp = false);
    }
  }

  Future<void> _restoreBackup() async {
    final localizations = AppLocalizations.of(context)!;
    setState(() {
      _isRestoring = true;
      _statusMessage = localizations.restoreInProgress;
      _statusTone = _StatusTone.info;
    });

    try {
      final Uint8List bytes;

      if (_isDesktop) {
        final file = await _chooseDesktopBackupFile();
        if (file == null) {
          if (mounted) {
            setState(() {
              _statusMessage = '';
              _statusTone = _StatusTone.neutral;
            });
          }
          return;
        }
        bytes = await file.readAsBytes();
      } else {
        final files = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['zip'],
          dialogTitle: localizations.chooseBackupFile,
        );
        if (files.isEmpty || files.single.path == null) {
          setState(() {
            _statusMessage = '';
            _statusTone = _StatusTone.neutral;
          });
          return;
        }
        bytes = await File(files.single.path!).readAsBytes();
      }

      final manifest = await _backupService.inspectBackup(bytes);
      if (!mounted) return;

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) {
          final l10n = AppLocalizations.of(context)!;
          return AlertDialog(
            title: Text(l10n.restoreConfirmTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l10n.backupCreatedAtLabel}: '
                  '${_formatDateTime(context, manifest.createdAt)}',
                ),
                Text('${l10n.backupAppVersionLabel}: ${manifest.appVersion}'),
                const SizedBox(height: 12),
                Text(l10n.restoreConfirmWarning),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.restoreNow),
              ),
            ],
          );
        },
      );

      if (confirmed != true) {
        setState(() {
          _statusMessage = '';
          _statusTone = _StatusTone.neutral;
        });
        return;
      }

      await _backupService.stageRestore(bytes);
      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (context) {
          final l10n = AppLocalizations.of(context)!;
          return AlertDialog(
            title: Text(l10n.restoreReadyTitle),
            content: Text(l10n.restoreReadyMessage),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.understood),
              ),
            ],
          );
        },
      );

      if (mounted) {
        setState(() {
          _statusMessage = localizations.restoreReadyMessage;
          _statusTone = _StatusTone.success;
        });
      }
    } on BackupException catch (e) {
      if (!mounted) return;
      setState(() {
        _statusMessage = e.message;
        _statusTone = _StatusTone.danger;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _statusMessage = '${localizations.failedToRestoreBackup}: $e';
        _statusTone = _StatusTone.danger;
      });
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: localizations.failedToRestoreBackup,
      );
    } finally {
      if (mounted) setState(() => _isRestoring = false);
    }
  }

  Future<File?> _chooseDesktopBackupFile() async {
    final files = await _backupService.findLocalBackupFiles();
    if (!mounted) return null;

    if (files.isEmpty) {
      await showDialog<void>(
        context: context,
        builder: (context) {
          final l10n = AppLocalizations.of(context)!;
          return AlertDialog(
            title: Text(l10n.noLocalBackupsFound),
            content: Text(l10n.noLocalBackupsHint),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.understood),
              ),
            ],
          );
        },
      );
      return null;
    }

    return showDialog<File>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        return AlertDialog(
          title: Text(l10n.chooseBackupFile),
          content: SizedBox(
            width: 560,
            height: 340,
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: files.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final file = files[index];
                final modified = _modifiedAt(file);
                return ListTile(
                  leading: const Icon(Icons.archive_outlined),
                  title: Text(p.basename(file.path)),
                  subtitle: Text(
                    modified == null
                        ? p.dirname(file.path)
                        : '${_formatDateTime(context, modified)} · '
                              '${p.dirname(file.path)}',
                  ),
                  onTap: () => Navigator.pop(context, file),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
          ],
        );
      },
    );
  }

  DateTime? _modifiedAt(File file) {
    try {
      return file.statSync().modified;
    } catch (_) {
      return null;
    }
  }

  String _fileTimestamp() => DateFormat('yyyyMMdd-HHmm').format(DateTime.now());

  String _formatDateTime(BuildContext context, DateTime value) {
    final locale = Localizations.localeOf(context).toString();
    return DateFormat('dd MMM yyyy HH:mm', locale).format(value.toLocal());
  }

  Future<void> _importPosTransactions() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _isImportingPos = true;
      _statusMessage =
          l10n?.importPosSelectingFile ??
          'Please select a POS transaction file...';
      _statusTone = _StatusTone.info;
    });

    try {
      // Pick file
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'json'],
        dialogTitle:
            l10n?.selectPosTransactionFile ?? 'Select POS Transaction File',
      );

      if (files.isEmpty || files.single.path == null) {
        setState(() {
          _statusMessage = l10n?.noFileSelected ?? 'No file selected';
          _statusTone = _StatusTone.warning;
          _isImportingPos = false;
        });
        return;
      }

      final filePath = files.single.path!;
      final file = File(filePath);
      final fileContent = await file.readAsString();
      final fileName = files.single.name.toLowerCase();

      // Determine file type and import
      List<PosTransaction> transactions;
      if (fileName.endsWith('.json')) {
        if (!_posImportService.validateJson(fileContent)) {
          throw Exception(l10n?.posImportInvalidJson ?? 'Invalid JSON format');
        }
        transactions = _posImportService.importTransactionsFromJson(
          fileContent,
        );
      } else if (fileName.endsWith('.csv')) {
        if (!_posImportService.validateCsv(fileContent)) {
          throw Exception(l10n?.invalidCsvFormat ?? 'Invalid CSV format');
        }
        transactions = _posImportService.importTransactionsFromCsv(fileContent);
      } else {
        throw Exception(
          l10n?.unsupportedFileFormat ??
              'Unsupported file format. Please use CSV or JSON.',
        );
      }

      if (transactions.isEmpty) {
        setState(() {
          _statusMessage =
              l10n?.noValidTransactionsInFile ??
              'No valid transactions found in file';
          _statusTone = _StatusTone.warning;
          _isImportingPos = false;
        });
        return;
      }

      if (!mounted) return;

      // Show preview and edit screen
      final editedTransactions = await Navigator.push<List<PosTransaction>>(
        context,
        MaterialPageRoute(
          builder: (context) =>
              PosTransactionImportPreviewScreen(transactions: transactions),
        ),
      );

      if (editedTransactions == null || editedTransactions.isEmpty) {
        setState(() {
          _statusMessage =
              l10n?.importCancelledNoTransactions ??
              'Import cancelled or no transactions to import';
          _statusTone = _StatusTone.neutral;
          _isImportingPos = false;
        });
        return;
      }

      if (!mounted) return;

      // Show final confirmation dialog
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n?.confirmImport ?? 'Confirm Import'),
          content: Text(
            l10n?.confirmImportBody('${editedTransactions.length}') ??
                'Ready to import ${editedTransactions.length} transaction(s).\n\n'
                    'This will update inventory by reducing stock for sold products.\n\n'
                    'Continue?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n?.cancel ?? 'Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n?.importAction ?? 'Import'),
            ),
          ],
        ),
      );

      if (confirmed != true) {
        setState(() {
          _statusMessage = l10n?.importCancelled ?? 'Import cancelled';
          _statusTone = _StatusTone.neutral;
          _isImportingPos = false;
        });
        return;
      }

      // Save transactions to database and process
      final posService = await _databaseService.posTransactionService;
      if (!mounted) return;
      final provider = context.read<InventoryProvider>();

      int savedCount = 0;
      int skippedCount = 0;
      int failedCount = 0;
      final List<String> skippedTransactionIds = [];

      for (final transaction in editedTransactions) {
        // Check if transaction already exists
        final exists = await posService.transactionExists(transaction.id);
        if (exists) {
          skippedCount++;
          skippedTransactionIds.add(transaction.id);
          LoggingService.info(
            'Skipping transaction ${transaction.id}: already exists in database',
          );
          continue;
        }

        // Potong stok lebih dulu; bila gagal, transaksi tidak disimpan dan
        // potongan yang sempat terjadi dikembalikan.
        final deductedItems = <PosTransactionItem>[];
        try {
          for (final item in transaction.items) {
            await provider.reduceInventoryForSale(
              item.productId,
              item.quantity,
              variantId: item.variantId,
              addOnIds: item.addOnIds,
            );
            deductedItems.add(item);
          }

          await posService.insertPosTransaction(transaction);
          savedCount++;
        } catch (e) {
          for (final item in deductedItems) {
            try {
              await provider.restoreInventoryForCancelledTransaction(
                item.productId,
                item.quantity,
                variantId: item.variantId,
                addOnIds: item.addOnIds,
              );
            } catch (_) {
              // Kegagalan pemulihan dicatat lewat log transaksi di bawah.
            }
          }
          failedCount++;
          LoggingService.warning(
            'Failed to import transaction ${transaction.id}: $e',
          );
        }
      }

      // Refresh inventory
      await provider.loadInventoryItems();

      // Build detailed status message
      String statusMessage =
          l10n?.posImportSaved('$savedCount') ??
          'Import finished. Saved: $savedCount';
      if (skippedCount > 0) {
        statusMessage +=
            ', ${l10n?.posImportSkipped('$skippedCount') ?? 'Skipped: $skippedCount (already exist)'}';
        if (skippedTransactionIds.isNotEmpty &&
            skippedTransactionIds.length <= 5) {
          final ids = skippedTransactionIds.join(', ');
          statusMessage +=
              '\n${l10n?.posImportSkippedIds(ids) ?? 'Skipped IDs: $ids'}';
        }
      }
      if (failedCount > 0) {
        statusMessage +=
            ', ${l10n?.posImportFailedCount('$failedCount') ?? 'Failed: $failedCount (incomplete stock)'}';
      }

      setState(() {
        _statusMessage = statusMessage;
        _statusTone = (skippedCount > 0 || failedCount > 0)
            ? _StatusTone.warning
            : _StatusTone.success;
      });

      if (mounted) {
        final snackBarMessage = skippedCount > 0 || failedCount > 0
            ? (l10n?.posImportSnackPartial(
                    '$savedCount',
                    '$skippedCount',
                    '$failedCount',
                  ) ??
                  'Imported $savedCount transaction(s). '
                      '$skippedCount skipped (already exist), '
                      '$failedCount failed (incomplete stock).')
            : (l10n?.posImportSnackSuccess('$savedCount') ??
                  'Successfully imported $savedCount transaction(s)');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(snackBarMessage),
            backgroundColor: (skippedCount > 0 || failedCount > 0)
                ? context.appColors.warning
                : context.appColors.success,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      final errorMessage = ErrorHandler.getUserFriendlyMessage(e);
      setState(() {
        _statusMessage =
            l10n?.importFailedStatus(errorMessage) ??
            'Import failed: $errorMessage';
        _statusTone = _StatusTone.danger;
      });
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            l10n?.failedImportPosTransactions ??
            'Failed to import POS transactions',
      );
    } finally {
      setState(() {
        _isImportingPos = false;
      });
    }
  }

  Future<void> _openSettings() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
    if (!mounted) return;
    await _loadBackupStatus();
  }

  Widget _panel({Key? key, required Widget child}) {
    return Card(
      key: key,
      margin: EdgeInsets.zero,
      child: Padding(padding: const EdgeInsets.all(24), child: child),
    );
  }

  Widget _panelTitle(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: InventoryTheme.brandEmerald,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }

  Widget _busyIcon() => const SizedBox(
    width: 16,
    height: 16,
    child: CircularProgressIndicator(strokeWidth: 2),
  );

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    final backupPanel = _panel(
      key: const Key('backup-data-panel'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _panelTitle(context, localizations.backupData),
          const SizedBox(height: 10),
          Text(
            localizations.backupDataDescription,
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _isBackingUp ? null : _createBackup,
            icon: _isBackingUp ? _busyIcon() : Icon(AppIcons.export),
            label: Text(localizations.createBackupFile),
          ),
          const SizedBox(height: 12),
          Text(
            '${localizations.lastBackupLabel}: '
            '${_lastBackupAt == null ? localizations.neverBackedUp : _formatDateTime(context, _lastBackupAt!)}',
            style: TextStyle(
              fontSize: 13,
              color: muted,
              fontFeatures: _tabularFigures,
            ),
          ),
        ],
      ),
    );

    final restorePanel = _panel(
      key: const Key('restore-data-panel'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _panelTitle(context, localizations.restoreData),
          const SizedBox(height: 10),
          Text(
            localizations.restoreDataDescription,
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            key: const Key('backup-restore-note'),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(Icons.info_outline, size: 16, color: muted),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    localizations.restoreDataHint,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.35,
                      color: muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _isRestoring ? null : _restoreBackup,
            icon: _isRestoring ? _busyIcon() : Icon(AppIcons.import),
            label: Text(localizations.chooseBackupFile),
          ),
        ],
      ),
    );

    final autoBackupPanel = _panel(
      key: const Key('auto-backup-panel'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _panelTitle(context, localizations.autoBackup),
          const SizedBox(height: 10),
          Text(
            localizations.autoBackupHint,
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            key: const Key('backup-auto-settings-button'),
            onPressed: _openSettings,
            icon: Icon(AppIcons.settings, size: 18),
            label: Text(localizations.openSettings),
          ),
        ],
      ),
    );

    final importPanel = _panel(
      key: const Key('import-pos-panel'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _panelTitle(context, localizations.importPosTransactions),
          const SizedBox(height: 10),
          Text(
            localizations.importPosTransactionsDescription,
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _isImportingPos ? null : _importPosTransactions,
            icon: _isImportingPos ? _busyIcon() : Icon(AppIcons.upload),
            label: Text(localizations.importPosTransactions),
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: PageHeader(title: localizations.backupRestore),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 1000;
          final twoColumns = isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: backupPanel),
                    const SizedBox(width: 16),
                    Expanded(child: restorePanel),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    backupPanel,
                    const SizedBox(height: 16),
                    restorePanel,
                  ],
                );
          final secondaryColumns = isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: autoBackupPanel),
                    const SizedBox(width: 16),
                    Expanded(child: importPanel),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    autoBackupPanel,
                    const SizedBox(height: 16),
                    importPanel,
                  ],
                );

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    twoColumns,
                    const SizedBox(height: 16),
                    secondaryColumns,
                    if (_statusMessage.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _panel(
                        key: const Key('backup-status-card'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _panelTitle(context, localizations.status),
                            const SizedBox(height: 10),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  _statusIcon(_statusTone),
                                  size: 18,
                                  color: _statusToneColor(context, _statusTone),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _statusMessage,
                                    style: TextStyle(
                                      color: _statusToneColor(
                                        context,
                                        _statusTone,
                                      ),
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

IconData _statusIcon(_StatusTone tone) {
  return switch (tone) {
    _StatusTone.neutral => Icons.info_outline,
    _StatusTone.info => Icons.sync,
    _StatusTone.success => Icons.check_circle_outline,
    _StatusTone.warning => Icons.warning_amber_rounded,
    _StatusTone.danger => Icons.error_outline,
  };
}

enum _StatusTone { neutral, info, success, warning, danger }

Color _statusToneColor(BuildContext context, _StatusTone tone) {
  final colors = context.appColors;
  return switch (tone) {
    _StatusTone.neutral => colors.muted,
    _StatusTone.info => colors.info,
    _StatusTone.success => colors.success,
    _StatusTone.warning => colors.warning,
    _StatusTone.danger => colors.danger,
  };
}
