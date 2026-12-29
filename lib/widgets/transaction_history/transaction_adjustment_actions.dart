import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../models/pos_transaction.dart';
import '../../providers/inventory_provider.dart';
import '../../services/local_database_service.dart';
import '../../services/settings_service.dart';
import '../../services/transaction_adjustment_service.dart';
import '../../utils/error_handler.dart';
import '../security/owner_pin_dialog.dart';
import 'void_refund_dialog.dart';

/// Alur void/refund lengkap: pilih jenis + alasan, minta PIN bila perangkat
/// ini dalam mode kasir, lalu simpan status dan kembalikan stok.
///
/// Mengembalikan true bila transaksi berubah.
Future<bool> showVoidRefundFlow(
  BuildContext context,
  PosTransaction transaction,
) async {
  final l10n = AppLocalizations.of(context);
  final request = await showVoidRefundDialog(context, transaction);
  if (request == null || !context.mounted) return false;

  final settings = await SettingsService().loadSettings();
  if (!context.mounted) return false;
  if (settings.isCashier) {
    final approved = await confirmOwnerPin(
      context,
      title: l10n?.voidRefundApproval,
      description: l10n?.voidReasonLabel,
    );
    if (!approved || !context.mounted) return false;
  }

  final performedBy = settings.cashierName.trim().isEmpty
      ? (settings.isCashier
            ? (AppLocalizations.of(context)?.roleCashier ?? 'Kasir')
            : (AppLocalizations.of(context)?.roleOwner ?? 'Pemilik'))
      : settings.cashierName.trim();

  final inventoryProvider = Provider.of<InventoryProvider>(
    context,
    listen: false,
  );
  final posService = await LocalDatabaseService.shared.posTransactionService;
  final service = TransactionAdjustmentService(
    posService: posService,
    restoreStock: (item, quantity) =>
        inventoryProvider.restoreInventoryForCancelledTransaction(
          item.productId,
          quantity,
          variantId: item.variantId,
          addOnIds: item.addOnIds,
        ),
  );

  try {
    if (request.type == TransactionAdjustmentType.voidSale) {
      await service.voidSale(
        transaction,
        reason: request.reason,
        performedBy: performedBy,
      );
    } else {
      await service.refundItems(
        transaction,
        request.lines,
        reason: request.reason,
        performedBy: performedBy,
      );
    }
    if (!context.mounted) return true;
    ErrorHandler.showSuccessSnackBar(
      context,
      request.type == TransactionAdjustmentType.voidSale
          ? (l10n?.voidSuccess ?? 'Sale voided')
          : (l10n?.refundSuccess ?? 'Refund saved'),
    );
    return true;
  } catch (e) {
    if (!context.mounted) return false;
    ErrorHandler.showErrorSnackBar(context, e);
    return false;
  }
}
