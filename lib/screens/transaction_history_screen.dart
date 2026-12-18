import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/inventory_transaction.dart';
import '../services/audit_service.dart';
import '../utils/error_handler.dart';
import '../utils/transaction_history_utils.dart';
import '../widgets/empty_state_widget.dart';
import '../l10n/generated/app_localizations.dart';
import '../widgets/shell/shell_models.dart';
import '../widgets/transaction_history/delete_transaction_history_dialog.dart';
import '../widgets/transaction_history/transaction_detail_dialog.dart';
import '../widgets/transaction_history/transaction_history_selection_bar.dart';
import '../widgets/transaction_history/transaction_history_table.dart';
import '../widgets/transaction_history/transaction_history_toolbar.dart';
import '../themes/app_colors.dart';

/// Injectable data access used by widget tests and previews.
typedef TransactionHistoryLoader =
    Future<List<InventoryTransaction>> Function();
typedef TransactionHistoryDeleter =
    Future<void> Function(Iterable<String> transactionIds);

class TransactionHistoryScreen extends StatefulWidget {
  final TransactionHistoryLoader? loadTransactions;
  final TransactionHistoryDeleter? deleteTransactions;

  const TransactionHistoryScreen({
    super.key,
    this.loadTransactions,
    this.deleteTransactions,
  });

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  final AuditService _auditService = AuditService();

  List<InventoryTransaction> _transactions = const [];
  String _searchQuery = '';
  TransactionType? _selectedType;
  DateTimeRange? _dateRange;
  Set<String> _selectedReferences = <String>{};
  Object? _loadError;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
      _selectedReferences = <String>{};
    });

    try {
      final transactions =
          await (widget.loadTransactions?.call() ?? _auditService.auditTrail);
      if (!mounted) return;
      setState(() {
        _transactions = transactions;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error;
        _isLoading = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
      _selectedReferences = <String>{};
    });
  }

  void _onTypeChanged(TransactionType? type) {
    setState(() {
      _selectedType = type;
      _selectedReferences = <String>{};
    });
  }

  void _onDateRangeChanged(DateTimeRange? range) {
    setState(() {
      _dateRange = range;
      _selectedReferences = <String>{};
    });
  }

  List<TransactionHistoryEntry> _visibleEntries() {
    final filtered = filterInventoryTransactions(
      transactions: _transactions,
      searchQuery: _searchQuery,
      type: _selectedType,
      startDate: _dateRange?.start,
      endDate: _dateRange?.end,
    );
    return groupInventoryTransactions(filtered);
  }

  void _toggleSelection(TransactionHistoryEntry entry, bool selected) {
    setState(() {
      if (selected) {
        _selectedReferences.add(entry.referenceId);
      } else {
        _selectedReferences.remove(entry.referenceId);
      }
    });
  }

  void _toggleAll(List<TransactionHistoryEntry> entries, bool selected) {
    setState(() {
      if (selected) {
        _selectedReferences = entries.map((entry) => entry.referenceId).toSet();
      } else {
        _selectedReferences = <String>{};
      }
    });
  }

  Future<void> _copyReference(TransactionHistoryEntry entry) async {
    await Clipboard.setData(ClipboardData(text: entry.referenceId));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)?.transactionIdCopied ??
              'ID transaksi disalin',
        ),
      ),
    );
  }

  Future<void> _deleteSelected(List<TransactionHistoryEntry> entries) async {
    final selectedEntries = entries
        .where((entry) => _selectedReferences.contains(entry.referenceId))
        .toList(growable: false);
    if (selectedEntries.isEmpty) return;

    final confirmed = await showDeleteTransactionHistoryDialog(
      context,
      selectedEntries.length,
    );
    if (!confirmed || !mounted) return;

    final ids = selectedEntries
        .expand((entry) => entry.transactions.map((tx) => tx.id))
        .toSet();

    try {
      final deleter = widget.deleteTransactions;
      if (deleter != null) {
        await deleter(ids);
      } else {
        await _auditService.deleteTransactions(ids);
      }
      if (!mounted) return;

      setState(() {
        _selectedReferences = <String>{};
      });
      await _loadTransactions();
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)?.historyDeleted ?? 'Riwayat dihapus',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        error,
        customMessage:
            AppLocalizations.of(context)?.historyDeleteFailed ??
            'Gagal menghapus riwayat',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: PageHeader(
        title: localizations.transactionHistory,
        subtitle: localizations.historySubtitle,
      ),
      body: _buildBody(context, localizations),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations localizations,
  ) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 54,
                color: context.appColors.danger,
              ),
              const SizedBox(height: 16),
              Text(
                AppLocalizations.of(context)?.historyLoadFailed ??
                    'Gagal memuat riwayat transaksi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                ErrorHandler.getUserFriendlyMessage(_loadError!),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadTransactions,
                child: Text(
                  AppLocalizations.of(context)?.retry ?? 'Coba Lagi',
                ),
              ),
            ],
          ),
        ),
      );
    }

    final entries = _visibleEntries();
    final hasFilters =
        _searchQuery.isNotEmpty || _selectedType != null || _dateRange != null;

    return Column(
      children: [
        TransactionHistoryToolbar(
          searchQuery: _searchQuery,
          onSearchChanged: _onSearchChanged,
          selectedType: _selectedType,
          onTypeChanged: _onTypeChanged,
          dateRange: _dateRange,
          onDateRangeChanged: _onDateRangeChanged,
        ),
        if (_selectedReferences.isNotEmpty)
          TransactionHistorySelectionBar(
            selectedCount: _selectedReferences.length,
            onDelete: () => _deleteSelected(entries),
            onClear: () => setState(() => _selectedReferences = <String>{}),
          ),
        Expanded(
          child: entries.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.history,
                  title: hasFilters
                      ? localizations.noMatchingHistory
                      : localizations.noHistoryYet,
                  subtitle: hasFilters
                      ? localizations.noHistoryMatchHint
                      : localizations.historyEmptyHint,
                )
              : TransactionHistoryTable(
                  entries: entries,
                  selectedReferences: _selectedReferences,
                  onToggleSelection: _toggleSelection,
                  onToggleAll: (selected) => _toggleAll(entries, selected),
                  onDetail: (entry) =>
                      showTransactionDetailDialog(context, entry),
                  onCopy: _copyReference,
                ),
        ),
      ],
    );
  }
}
