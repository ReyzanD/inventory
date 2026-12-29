part of 'pos_screen.dart';

extension _PosCartOps on _POSScreenState {
  Future<void> _addToCart(Product product) async {
    if (_isAddingToCart) return; // Prevent multiple rapid additions

    _isAddingToCart = true;

    try {
      // Debug: Log product variants and add-ons
      debugPrint('POS: Adding product ${product.name} to cart');
      debugPrint('POS: Product has ${product.variants.length} variants');
      debugPrint('POS: Product has ${product.addOns.length} add-ons');

      String? selectedVariantId;
      String? selectedVariantName;
      List<String> selectedAddOnIds = [];
      List<String> selectedAddOnNames = [];

      // Show variant selection dialog if product has variants
      if (product.variants.isNotEmpty) {
        debugPrint('POS: Showing variant dialog for ${product.name}');
        selectedVariantId = await ProductVariantDialog.show(
          context,
          product.variants,
        );
        if (selectedVariantId == null) {
          // User cancelled variant selection
          _isAddingToCart = false;
          return;
        }
        final selectedVariant = product.variants.firstWhere(
          (v) => v.id == selectedVariantId,
        );
        selectedVariantName = selectedVariant.name;
      }

      // Show add-on selection dialog if product has add-ons
      if (product.addOns.isNotEmpty) {
        debugPrint('POS: Showing add-on dialog for ${product.name}');
        if (!mounted) return;
        final result = await ProductAddOnDialog.show(context, product.addOns);
        if (result == null) {
          // User cancelled add-on selection
          _isAddingToCart = false;
          return;
        }
        selectedAddOnIds = result;
        // Get add-on names
        for (final addOnId in selectedAddOnIds) {
          final addOn = product.addOns.firstWhere((a) => a.id == addOnId);
          selectedAddOnNames.add(addOn.name);
        }
      }

      // Calculate final price
      final finalPrice = product.calculatePriceWithOptions(
        variantId: selectedVariantId,
        addOnIds: selectedAddOnIds,
      );

      // Build product name with variant
      String displayName = product.name;
      if (selectedVariantName != null) {
        displayName = '$displayName ($selectedVariantName)';
      }

      if (mounted) {
        _updateState(() {
          // Create new item with variant and add-ons
          final newItem = PosTransactionItem(
            productId: product.id,
            productName: displayName,
            quantity: 1,
            unitPrice: finalPrice,
            totalItemPrice: finalPrice,
            variantId: selectedVariantId,
            variantName: selectedVariantName,
            addOnIds: selectedAddOnIds,
            addOnNames: selectedAddOnNames,
          );

          // Check if same item (same product + variant + add-ons) already exists
          final existingItemIndex = _cart.indexWhere(
            (item) => item.isSameItem(newItem),
          );

          if (existingItemIndex != -1) {
            // Item sudah ada di cart, increment quantity
            final existingItem = _cart[existingItemIndex];
            final newQuantity = existingItem.quantity + 1;
            final newTotalItemPrice = existingItem.unitPrice * newQuantity;

            // Replace item dengan quantity baru
            _cart[existingItemIndex] = PosTransactionItem(
              productId: existingItem.productId,
              productName: existingItem.productName,
              quantity: newQuantity,
              unitPrice: existingItem.unitPrice,
              totalItemPrice: newTotalItemPrice,
              variantId: existingItem.variantId,
              variantName: existingItem.variantName,
              addOnIds: existingItem.addOnIds,
              addOnNames: existingItem.addOnNames,
            );
          } else {
            // Item belum ada, tambahkan item baru
            _cart.add(newItem);
          }
        });
      }
    } finally {
      // Reset the flag after a short delay
      Future.delayed(Duration(milliseconds: 150), () {
        if (mounted) {
          _isAddingToCart = false;
        }
      });
    }
  }

  /// Masukkan item inventori yang dipilih lewat aksi "Jual sekarang".
  ///
  /// Item hanya bisa dijual bila punya harga jual per satuan. HPP disalin ke
  /// baris keranjang, dan stok item dikurangi langsung saat transaksi diproses.
  void _seedInitialInventoryItem(InventoryItem? item) {
    if (item == null) return;
    final price = item.sellingPricePerUnit;
    if (price == null || price <= 0) return;
    final newItem = PosTransactionItem(
      productId: item.id,
      productName: item.name,
      quantity: 1,
      unitPrice: price,
      totalItemPrice: price,
      unitCogs: item.costPerUnit,
    );
    _updateState(() {
      if (!_cart.any((existing) => existing.isSameItem(newItem))) {
        _cart.add(newItem);
      }
    });
  }

  /// Tambah item ke keranjang dari isian manual atau dari produk inventori.
  ///
  /// Item manual tidak menyentuh stok (HPP 0). Item yang diambil dari produk
  /// memakai id produk asli sehingga stok dan HPP-nya ikut dihitung saat
  /// transaksi diproses.
  Future<void> _addManualSaleItem() async {
    List<Product> products;
    try {
      products = Provider.of<PosProductProvider>(
        context,
        listen: false,
      ).importedProducts.where((product) => !product.isArchived).toList();
    } catch (_) {
      // Provider tidak tersedia (mis. mode POS mandiri): hanya isian manual.
      products = const [];
    }
    if (!mounted) return;

    final input = await ManualSaleItemDialog.show(context, products: products);
    if (input == null || !mounted) return;

    final item = PosTransactionItem(
      productId:
          input.productId ?? 'manual_${DateTime.now().microsecondsSinceEpoch}',
      productName: input.name,
      quantity: input.quantity,
      unitPrice: input.unitPrice,
      totalItemPrice: input.totalPrice,
      // Item manual diberi HPP 0; item dari produk dihitung saat transaksi.
      unitCogs: input.isLinkedToProduct ? null : 0.0,
    );

    _updateState(() {
      _cart.add(item);
    });
  }

  /// Catat uang kas yang keluar untuk pembelian mendadak saat melayani POS.
  ///
  /// Berbeda dari restock di menu Supplier, ini tidak menyentuh stok: hanya
  /// mencatat pengeluaran supaya uang keluar tidak tampak sebagai selisih kas.
  Future<void> _addManualExpense() async {
    final input = await ManualExpenseDialog.show(context);
    if (input == null || !mounted) return;

    try {
      final expense = Expense(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        description: input.description,
        amount: input.amount,
        category: input.category,
        expenseDate: DateTime.now(),
        notes:
            AppLocalizations.of(context)?.manualExpenseNotes ??
            'Dicatat dari POS',
        dateCreated: DateTime.now(),
        // Uangnya keluar dari kasir, jadi rekap shift menguranginya.
        paidFromDrawer: true,
      );
      final database = LocalDatabaseService.shared;
      final expenseService = await database.expenseService;
      await expenseService.insertExpense(expense);

      if (!mounted) return;
      ErrorHandler.showSuccessSnackBar(
        context,
        AppLocalizations.of(context)?.manualExpenseRecorded(
              CurrencyUtils.formatRupiah(expense.amount),
            ) ??
            'Pengeluaran ${CurrencyUtils.formatRupiah(expense.amount)} dicatat.',
      );
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            AppLocalizations.of(context)?.manualExpenseFailed ??
            'Gagal mencatat pengeluaran',
      );
    }
  }
}
