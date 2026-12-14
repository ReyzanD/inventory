import 'package:flutter/material.dart';
import '../models/inventory_item.dart';
import '../models/product.dart';
import '../models/product_variant.dart';
import '../models/product_addon.dart';
import '../utils/validation_utils.dart';
import '../utils/currency_utils.dart';
import '../utils/error_handler.dart';
import '../l10n/generated/app_localizations.dart';
import 'package:uuid/uuid.dart';

/// Helper utility for saving form data with consistent error handling
/// Extracted from long methods in add screens
class FormSaveHelper {
  /// Save inventory item with retry logic
  static Future<bool> saveInventoryItem({
    required BuildContext context,
    required GlobalKey<FormState> formKey,
    required InventoryItem? existingItem,
    required String name,
    required String description,
    required String quantity,
    required String unit,
    required String costPerUnit,
    required String sellingPrice,
    required String category,
    required String lowStockThreshold,
    required DateTime? expiryDate,
    String? supplierId,
    required Future<void> Function(InventoryItem) saveFunction,
    String successMessage = 'Inventory item saved successfully',
  }) async {
    if (!formKey.currentState!.validate()) {
      return false;
    }

    try {
      final item = existingItem != null
          ? InventoryItem(
              id: existingItem.id,
              name: ValidationUtils.sanitizeString(name),
              description: ValidationUtils.sanitizeString(description),
              quantity: _parseDecimal(quantity),
              unit: unit,
              costPerUnit: CurrencyUtils.tryParseRupiah(costPerUnit) ?? 0,
              sellingPricePerUnit: sellingPrice.isNotEmpty
                  ? CurrencyUtils.tryParseRupiah(sellingPrice)
                  : null,
              dateAdded: existingItem.dateAdded,
              category: category,
              lowStockThreshold: _parseDecimal(lowStockThreshold),
              expiryDate: expiryDate,
              // Supplier bisa dipilih di form; saat tidak dipilih, kaitan yang
              // sudah ada dipertahankan (mis. dari alur restock).
              supplierId: supplierId ?? existingItem.supplierId,
            )
          : InventoryItem(
              id: Uuid().v4(),
              name: ValidationUtils.sanitizeString(name),
              description: ValidationUtils.sanitizeString(description),
              quantity: _parseDecimal(quantity),
              unit: unit,
              costPerUnit: CurrencyUtils.tryParseRupiah(costPerUnit) ?? 0,
              sellingPricePerUnit: sellingPrice.isNotEmpty
                  ? CurrencyUtils.tryParseRupiah(sellingPrice)
                  : null,
              dateAdded: DateTime.now(),
              category: category,
              lowStockThreshold: _parseDecimal(lowStockThreshold),
              expiryDate: expiryDate,
              supplierId: supplierId,
            );

      await saveFunction(item);

      if (!context.mounted) return false;
      ErrorHandler.showSuccessSnackBar(context, successMessage);
      return true;
    } catch (e) {
      if (!context.mounted) return false;
      final localizations = AppLocalizations.of(context);
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            localizations?.failedToSaveInventoryItem ??
            'Failed to save inventory item',
        onRetry: () async {
          // Retry using the same helper
          await saveInventoryItem(
            context: context,
            formKey: formKey,
            existingItem: existingItem,
            name: name,
            description: description,
            quantity: quantity,
            unit: unit,
            costPerUnit: costPerUnit,
            sellingPrice: sellingPrice,
            category: category,
            lowStockThreshold: lowStockThreshold,
            expiryDate: expiryDate,
            saveFunction: saveFunction,
            successMessage: successMessage,
          );
        },
      );
      return false;
    }
  }

  /// Save product with retry logic
  static Future<bool> saveProduct({
    required BuildContext context,
    required GlobalKey<FormState> formKey,
    required Product? existingProduct,
    required String name,
    required String description,
    required String sellingPrice,
    required String category,
    required List<ProductComponent> components,
    required Future<void> Function(Product) saveFunction,
    String? barcode,
    List<ProductVariant> variants = const [],
    List<ProductAddOn> addOns = const [],
    String? productId, // For new products, use this ID if provided
    String? photoPath, // Kosong berarti produk tanpa foto
    String successMessage = 'Product saved successfully',
  }) async {
    if (!formKey.currentState!.validate()) {
      return false;
    }

    try {
      final productBarcode = barcode != null && barcode.trim().isNotEmpty
          ? barcode.trim()
          : null;

      // Use provided productId for new products, or generate one
      final newProductId =
          productId ??
          (variants.isNotEmpty ? variants.first.productId : null) ??
          (addOns.isNotEmpty ? addOns.first.productId : null) ??
          Uuid().v4();

      final product = existingProduct != null
          ? Product(
              id: existingProduct.id,
              name: ValidationUtils.sanitizeString(name),
              description: ValidationUtils.sanitizeString(description),
              sellingPrice: CurrencyUtils.tryParseRupiah(sellingPrice) ?? 0,
              components: components,
              dateCreated: existingProduct.dateCreated,
              category: category,
              barcode: productBarcode,
              variants: variants,
              addOns: addOns,
              archivedAt: existingProduct.archivedAt,
              photoPath: photoPath ?? existingProduct.photoPath,
            )
          : Product(
              id: newProductId,
              name: ValidationUtils.sanitizeString(name),
              description: ValidationUtils.sanitizeString(description),
              sellingPrice: CurrencyUtils.tryParseRupiah(sellingPrice) ?? 0,
              components: components,
              dateCreated: DateTime.now(),
              category: category,
              barcode: productBarcode,
              variants: variants,
              addOns: addOns,
              photoPath: photoPath ?? '',
            );

      await saveFunction(product);

      if (!context.mounted) return false;
      ErrorHandler.showSuccessSnackBar(context, successMessage);
      return true;
    } catch (e) {
      if (!context.mounted) return false;
      final localizations = AppLocalizations.of(context);
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            localizations?.failedToSaveProduct ?? 'Failed to save product',
        onRetry: () async {
          // Retry using the same helper
          await saveProduct(
            context: context,
            formKey: formKey,
            existingProduct: existingProduct,
            name: name,
            description: description,
            sellingPrice: sellingPrice,
            category: category,
            components: components,
            barcode: barcode,
            variants: variants,
            addOns: addOns,
            productId: productId,
            photoPath: photoPath,
            saveFunction: saveFunction,
            successMessage: successMessage,
          );
        },
      );
      return false;
    }
  }
}

double _parseDecimal(String value) {
  return double.tryParse(value.trim().replaceAll(',', '.')) ?? 0;
}
