import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/inventory_item.dart';
import '../models/inventory_transaction.dart';
import '../models/product.dart';
import '../models/supplier.dart';
import 'inventory_database_service.dart';
import 'product_database_service.dart';
import 'transaction_database_service.dart';
import 'pos_transaction_database_service.dart';
import 'pos_product_database_service.dart';
import 'open_bill_database_service.dart';
import 'expense_database_service.dart';
import 'supplier_database_service.dart';
import 'shift_report_service.dart';
import 'category_service.dart';

class LocalDatabaseService {
  static const databaseName = "InventoryManagement.db";
  static const int databaseVersion = 28;

  static const String tableInventory = "inventory";
  static const String tableProducts = "products";
  static const String tableTransactions = "inventory_transactions";
  static const String tablePosTransactions = "pos_transactions";
  static const String tablePosTransactionItems = "pos_transaction_items";
  static const String tablePosProducts = "pos_products";
  static const String tablePosProductComponents = "pos_product_components";
  static const String tableExpenses = "expenses";
  static const String tablePosOpenBills = "pos_open_bills";
  static const String tableSuppliers = "suppliers";
  static const String tableShiftReports = "shift_reports";
  static const String tableStockAdjustments = "stock_adjustments";
  static const String tableWasteEvents = "waste_events";
  static const String tableIngredientPrices = "ingredient_price_history";

  /// Satu instance bersama untuk seluruh aplikasi, supaya semua layar dan
  /// layanan memakai koneksi database yang sama.
  static final LocalDatabaseService shared = LocalDatabaseService();

  Database? _database;
  late InventoryDatabaseService _inventoryService;
  late ProductDatabaseService _productService;
  late TransactionDatabaseService _transactionService;
  late PosTransactionDatabaseService _posTransactionService;
  late PosProductDatabaseService _posProductService;
  late OpenBillDatabaseService _openBillService;
  late SupplierDatabaseService _supplierService;
  late ShiftReportService _shiftReportService;
  late ExpenseDatabaseService _expenseService;
  late CategoryService _categoryService;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) return existing;
    // Handle yang tertutup (mis. setelah restore atau penutupan dari service
    // lain) tidak boleh dipakai lagi; buka ulang dan bangun ulang service.
    _database = null;
    _database = await _initDatabase();
    _inventoryService = InventoryDatabaseService(_database!);
    _productService = ProductDatabaseService(_database!);
    _transactionService = TransactionDatabaseService(_database!);
    _posTransactionService = PosTransactionDatabaseService(_database!);
    _posProductService = PosProductDatabaseService(_database!);
    _openBillService = OpenBillDatabaseService(_database!);
    _supplierService = SupplierDatabaseService(_database!);
    _shiftReportService = ShiftReportService(_database!);
    _expenseService = ExpenseDatabaseService(_database!);
    _categoryService = CategoryService(_database!);
    return _database!;
  }

  /// Buka ulang database bila handle sebelumnya sudah tertutup.
  Future<Database> reopen() async {
    final existing = _database;
    if (existing != null && existing.isOpen) return existing;
    _database = null;
    return database;
  }

  Future<TransactionDatabaseService> get transactionService async {
    await database; // Ensure database and services are initialized
    return _transactionService;
  }

  Future<PosTransactionDatabaseService> get posTransactionService async {
    await database; // Ensure database and services are initialized
    return _posTransactionService;
  }

  Future<ExpenseDatabaseService> get expenseService async {
    await database; // Ensure database and services are initialized
    return _expenseService;
  }

  Future<PosProductDatabaseService> get posProductService async {
    await database; // Ensure database and services are initialized
    return _posProductService;
  }

  Future<CategoryService> get categoryService async {
    await database; // Ensure database and services are initialized
    return _categoryService;
  }

  Future<OpenBillDatabaseService> get openBillService async {
    await database; // Ensure database and services are initialized
    return _openBillService;
  }

  Future<SupplierDatabaseService> get supplierService async {
    await database; // Ensure database and services are initialized
    return _supplierService;
  }

  Future<ShiftReportService> get shiftReportService async {
    await database; // Ensure database and services are initialized
    return _shiftReportService;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), databaseName);
    return await openDatabase(
      path,
      version: databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onCreate(Database db, int version) async {
    // Create inventory table
    await db.execute('''
      CREATE TABLE $tableInventory (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        costPerUnit REAL NOT NULL,
        sellingPricePerUnit REAL NOT NULL,
        dateAdded INTEGER NOT NULL,
        category TEXT,
        lowStockThreshold REAL NOT NULL DEFAULT 5,
        expiryDate INTEGER,
        supplierId TEXT
      )
    ''');

    // Create indexes for inventory table to optimize queries
    await db.execute('''
      CREATE INDEX idx_inventory_category ON $tableInventory(category)
    ''');
    await db.execute('''
      CREATE INDEX idx_inventory_dateAdded ON $tableInventory(dateAdded)
    ''');
    await db.execute('''
      CREATE INDEX idx_inventory_name ON $tableInventory(name)
    ''');
    await db.execute('''
      CREATE INDEX idx_inventory_quantity ON $tableInventory(quantity)
    ''');

    // Create products table
    await db.execute('''
      CREATE TABLE $tableProducts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        sellingPrice REAL NOT NULL,
        dateCreated INTEGER NOT NULL,
        category TEXT,
        barcode TEXT,
        archivedAt INTEGER,
        photoPath TEXT NOT NULL DEFAULT ''
      )
    ''');

    // Create indexes for products table to optimize queries
    await db.execute('''
      CREATE INDEX idx_products_category ON $tableProducts(category)
    ''');
    await db.execute('''
      CREATE INDEX idx_products_dateCreated ON $tableProducts(dateCreated)
    ''');
    await db.execute('''
      CREATE INDEX idx_products_name ON $tableProducts(name)
    ''');

    // Create product components table
    await db.execute('''
      CREATE TABLE product_components (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        productId TEXT NOT NULL,
        inventoryItemId TEXT NOT NULL,
        quantityNeeded REAL NOT NULL,
        unit TEXT NOT NULL,
        FOREIGN KEY (productId) REFERENCES $tableProducts(id),
        FOREIGN KEY (inventoryItemId) REFERENCES $tableInventory(id)
      )
    ''');

    // Create indexes for product_components table
    await db.execute('''
      CREATE INDEX idx_components_productId ON product_components(productId)
    ''');
    await db.execute('''
      CREATE INDEX idx_components_inventoryItemId ON product_components(inventoryItemId)
    ''');

    // Create product variants table
    await db.execute('''
      CREATE TABLE product_variants (
        id TEXT PRIMARY KEY,
        productId TEXT NOT NULL,
        name TEXT NOT NULL,
        priceModifier REAL NOT NULL DEFAULT 0,
        FOREIGN KEY (productId) REFERENCES $tableProducts(id) ON DELETE CASCADE
      )
    ''');

    // Create product variant components table
    await db.execute('''
      CREATE TABLE product_variant_components (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        variantId TEXT NOT NULL,
        inventoryItemId TEXT NOT NULL,
        quantityNeeded REAL NOT NULL,
        unit TEXT NOT NULL,
        FOREIGN KEY (variantId) REFERENCES product_variants(id) ON DELETE CASCADE,
        FOREIGN KEY (inventoryItemId) REFERENCES $tableInventory(id)
      )
    ''');

    // Create product addons table
    await db.execute('''
      CREATE TABLE product_addons (
        id TEXT PRIMARY KEY,
        productId TEXT NOT NULL,
        name TEXT NOT NULL,
        price REAL NOT NULL DEFAULT 0,
        FOREIGN KEY (productId) REFERENCES $tableProducts(id) ON DELETE CASCADE
      )
    ''');

    // Create product addon components table
    await db.execute('''
      CREATE TABLE product_addon_components (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        addonId TEXT NOT NULL,
        inventoryItemId TEXT NOT NULL,
        quantityNeeded REAL NOT NULL,
        unit TEXT NOT NULL,
        FOREIGN KEY (addonId) REFERENCES product_addons(id) ON DELETE CASCADE,
        FOREIGN KEY (inventoryItemId) REFERENCES $tableInventory(id)
      )
    ''');

    // Create indexes for variants and addons
    await db.execute('''
      CREATE INDEX idx_variants_productId ON product_variants(productId)
    ''');
    await db.execute('''
      CREATE INDEX idx_variant_components_variantId ON product_variant_components(variantId)
    ''');
    await db.execute('''
      CREATE INDEX idx_addons_productId ON product_addons(productId)
    ''');
    await db.execute('''
      CREATE INDEX idx_addon_components_addonId ON product_addon_components(addonId)
    ''');

    // Create inventory transactions table for audit trail
    await db.execute('''
      CREATE TABLE $tableTransactions (
        id TEXT PRIMARY KEY,
        inventoryItemId TEXT NOT NULL,
        itemName TEXT NOT NULL,
        type INTEGER NOT NULL,
        quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        reason TEXT,
        timestamp INTEGER NOT NULL,
        userId TEXT,
        FOREIGN KEY (inventoryItemId) REFERENCES $tableInventory(id)
      )
    ''');

    // Create index for faster queries
    await db.execute('''
      CREATE INDEX idx_transactions_itemId ON $tableTransactions(inventoryItemId)
    ''');
    await db.execute('''
      CREATE INDEX idx_transactions_timestamp ON $tableTransactions(timestamp)
    ''');
    await db.execute('''
      CREATE INDEX idx_transactions_type ON $tableTransactions(type)
    ''');

    // Create POS transactions table
    await db.execute('''
      CREATE TABLE $tablePosTransactions (
        id TEXT PRIMARY KEY,
        subtotal REAL NOT NULL,
        tax REAL NOT NULL,
        discount REAL NOT NULL,
        total REAL NOT NULL,
        paymentMethod INTEGER NOT NULL DEFAULT 0,
        transactionDate INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'completed',
        voidReason TEXT,
        voidAt INTEGER,
        voidBy TEXT,
        refundLines TEXT,
        refundReason TEXT,
        refundAt INTEGER,
        refundBy TEXT,
        refundAmount REAL NOT NULL DEFAULT 0,
        paymentReference TEXT,
        orderNumber INTEGER
      )
    ''');

    // Create POS transaction items table
    await db.execute('''
      CREATE TABLE $tablePosTransactionItems (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transactionId TEXT NOT NULL,
        productId TEXT NOT NULL,
        productName TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        unitPrice REAL NOT NULL,
        totalItemPrice REAL NOT NULL,
        variantId TEXT,
        variantName TEXT,
        addonIds TEXT,
        addonNames TEXT,
        unitCogs REAL,
        FOREIGN KEY (transactionId) REFERENCES $tablePosTransactions(id)
      )
    ''');

    // Create indexes for POS transactions
    await db.execute('''
      CREATE INDEX idx_pos_transactions_date ON $tablePosTransactions(transactionDate)
    ''');
    await db.execute('''
      CREATE INDEX idx_pos_transaction_items_transactionId ON $tablePosTransactionItems(transactionId)
    ''');
    await db.execute('''
      CREATE INDEX idx_pos_transaction_items_productId ON $tablePosTransactionItems(productId)
    ''');

    // Create suppliers table
    await db.execute('''
      CREATE TABLE $tableSuppliers (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        contactName TEXT,
        email TEXT,
        phone TEXT,
        address TEXT,
        city TEXT,
        country TEXT,
        taxId TEXT,
        isActive INTEGER NOT NULL DEFAULT 1,
        dateCreated INTEGER NOT NULL,
        dateUpdated INTEGER
      )
    ''');
    await db.execute('''
      CREATE INDEX idx_suppliers_name ON $tableSuppliers(name)
    ''');

    // Create open bills table (held POS carts)
    await db.execute('''
      CREATE TABLE $tablePosOpenBills (
        id TEXT PRIMARY KEY,
        label TEXT NOT NULL,
        items TEXT NOT NULL,
        taxRate REAL NOT NULL DEFAULT 0,
        discount REAL NOT NULL DEFAULT 0,
        createdAt INTEGER NOT NULL,
        updatedAt INTEGER NOT NULL
      )
    ''');

    // Create expenses table
    await db.execute('''
      CREATE TABLE $tableExpenses (
        id TEXT PRIMARY KEY,
        description TEXT NOT NULL,
        amount REAL NOT NULL,
        category INTEGER NOT NULL,
        expenseDate INTEGER NOT NULL,
        notes TEXT,
        dateCreated INTEGER NOT NULL,
        inventoryItemId TEXT,
        supplierId TEXT,
        paidFromDrawer INTEGER NOT NULL DEFAULT 0,
        receiptPath TEXT,
        isRecurring INTEGER NOT NULL DEFAULT 0,
        recurringIntervalDays INTEGER NOT NULL DEFAULT 30,
        recurringSourceId TEXT
      )
    ''');

    // Create shift reports table (closed shifts with cash reconciliation)
    await db.execute('''
      CREATE TABLE $tableShiftReports (
        id TEXT PRIMARY KEY,
        startedAt INTEGER NOT NULL,
        closedAt INTEGER NOT NULL,
        cashierName TEXT,
        storeName TEXT,
        transactionCount INTEGER NOT NULL DEFAULT 0,
        totalSales REAL NOT NULL DEFAULT 0,
        cashSales REAL NOT NULL DEFAULT 0,
        drawerExpenses REAL NOT NULL DEFAULT 0,
        openingCash REAL NOT NULL DEFAULT 0,
        expectedCash REAL NOT NULL DEFAULT 0,
        countedCash REAL NOT NULL DEFAULT 0,
        cogs REAL NOT NULL DEFAULT 0,
        grossProfit REAL NOT NULL DEFAULT 0,
        wasteTotal REAL NOT NULL DEFAULT 0,
        paymentBreakdown TEXT,
        itemsByPayment TEXT
      )
    ''');
    await db.execute('''
      CREATE INDEX idx_shift_reports_closedAt ON $tableShiftReports(closedAt)
    ''');

    // Perubahan stok dari pemilik yang harus diterapkan kasir sekali saja.
    await db.execute('''
      CREATE TABLE $tableStockAdjustments (
        id TEXT PRIMARY KEY,
        inventoryItemId TEXT NOT NULL,
        quantityDelta REAL NOT NULL,
        reason TEXT,
        createdAt INTEGER NOT NULL,
        appliedAt INTEGER
      )
    ''');
    await db.execute('''
      CREATE INDEX idx_stock_adjustments_applied
      ON $tableStockAdjustments(appliedAt)
    ''');

    // Limbah (tumpah, kedaluwarsa, rusak) dicatat terpisah dari HPP.
    await db.execute('''
      CREATE TABLE $tableWasteEvents (
        id TEXT PRIMARY KEY,
        inventoryItemId TEXT NOT NULL,
        itemName TEXT NOT NULL,
        quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        reason TEXT NOT NULL,
        note TEXT,
        unitCost REAL NOT NULL DEFAULT 0,
        createdAt INTEGER NOT NULL,
        recordedBy TEXT,
        appliedAt INTEGER
      )
    ''');
    await db.execute('''
      CREATE INDEX idx_waste_events_createdAt ON $tableWasteEvents(createdAt)
    ''');

    // Riwayat harga beli bahan per restock.
    await db.execute('''
      CREATE TABLE $tableIngredientPrices (
        id TEXT PRIMARY KEY,
        inventoryItemId TEXT NOT NULL,
        unitCost REAL NOT NULL,
        quantity REAL NOT NULL DEFAULT 0,
        supplierId TEXT,
        purchasedAt INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE INDEX idx_ingredient_prices_item
      ON $tableIngredientPrices(inventoryItemId, purchasedAt)
    ''');

    // Create indexes for expenses
    await db.execute('''
      CREATE INDEX idx_expenses_date ON $tableExpenses(expenseDate)
    ''');
    await db.execute('''
      CREATE INDEX idx_expenses_category ON $tableExpenses(category)
    ''');
    await db.execute('''
      CREATE INDEX idx_expenses_dateCreated ON $tableExpenses(dateCreated)
    ''');

    // Create POS products table
    await db.execute('''
      CREATE TABLE $tablePosProducts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        sellingPrice REAL NOT NULL,
        dateCreated INTEGER NOT NULL,
        category TEXT,
        importedAt INTEGER NOT NULL,
        barcode TEXT,
        photoPath TEXT NOT NULL DEFAULT ''
      )
    ''');

    // Create indexes for POS products table
    await db.execute('''
      CREATE INDEX idx_pos_products_category ON $tablePosProducts(category)
    ''');
    await db.execute('''
      CREATE INDEX idx_pos_products_dateCreated ON $tablePosProducts(dateCreated)
    ''');
    await db.execute('''
      CREATE INDEX idx_pos_products_name ON $tablePosProducts(name)
    ''');
    await db.execute('''
      CREATE INDEX idx_pos_products_importedAt ON $tablePosProducts(importedAt)
    ''');
    await db.execute('''
      CREATE INDEX idx_products_barcode ON $tableProducts(barcode)
    ''');
    await db.execute('''
      CREATE INDEX idx_pos_products_barcode ON $tablePosProducts(barcode)
    ''');

    // Create categories table
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL UNIQUE,
        type TEXT NOT NULL,
        dateCreated INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_categories_name ON categories(name)
    ''');

    // Initialize default categories
    final categoryService = CategoryService(db);
    await categoryService.initializeDefaultCategories();

    // Create POS product components table
    await db.execute('''
      CREATE TABLE $tablePosProductComponents (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        productId TEXT NOT NULL,
        inventoryItemId TEXT,
        quantityNeeded REAL NOT NULL,
        unit TEXT NOT NULL,
        FOREIGN KEY (productId) REFERENCES $tablePosProducts(id)
      )
    ''');

    // Create indexes for POS product components table
    await db.execute('''
      CREATE INDEX idx_pos_components_productId ON $tablePosProductComponents(productId)
    ''');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE $tableInventory ADD COLUMN LowStockThreshold REAL NOT NULL DEFAULT 5',
      );
      await db.execute(
        'ALTER TABLE $tableInventory ADD COLUMN expiryDate INTEGER',
      );
    }
    if (oldVersion < 3) {
      // Create inventory transactions table for audit trail
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $tableTransactions (
          id TEXT PRIMARY KEY,
          inventoryItemId TEXT NOT NULL,
          itemName TEXT NOT NULL,
          type INTEGER NOT NULL,
          quantity REAL NOT NULL,
          unit TEXT NOT NULL,
          reason TEXT,
          timestamp INTEGER NOT NULL,
          userId TEXT,
          FOREIGN KEY (inventoryItemId) REFERENCES $tableInventory(id)
        )
      ''');

      // Create indexes for faster queries
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_transactions_itemId ON $tableTransactions(inventoryItemId)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_transactions_timestamp ON $tableTransactions(timestamp)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_transactions_type ON $tableTransactions(type)
      ''');
    }
    if (oldVersion < 4) {
      // Add indexes for inventory table
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_inventory_category ON $tableInventory(category)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_inventory_dateAdded ON $tableInventory(dateAdded)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_inventory_name ON $tableInventory(name)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_inventory_quantity ON $tableInventory(quantity)
      ''');

      // Add indexes for products table
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_products_category ON $tableProducts(category)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_products_dateCreated ON $tableProducts(dateCreated)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_products_name ON $tableProducts(name)
      ''');

      // Add indexes for product_components table
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_components_productId ON product_components(productId)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_components_inventoryItemId ON product_components(inventoryItemId)
      ''');
    }
    if (oldVersion < 5) {
      // Create POS transactions table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $tablePosTransactions (
          id TEXT PRIMARY KEY,
          subtotal REAL NOT NULL,
          tax REAL NOT NULL,
          discount REAL NOT NULL,
          total REAL NOT NULL,
          transactionDate INTEGER NOT NULL
        )
      ''');

      // Create POS transaction items table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $tablePosTransactionItems (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          transactionId TEXT NOT NULL,
          productId TEXT NOT NULL,
          productName TEXT NOT NULL,
          quantity INTEGER NOT NULL,
          unitPrice REAL NOT NULL,
          totalItemPrice REAL NOT NULL,
          FOREIGN KEY (transactionId) REFERENCES $tablePosTransactions(id)
        )
      ''');

      // Create indexes for POS transactions
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_pos_transactions_date ON $tablePosTransactions(transactionDate)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_pos_transaction_items_transactionId ON $tablePosTransactionItems(transactionId)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_pos_transaction_items_productId ON $tablePosTransactionItems(productId)
      ''');
    }
    if (oldVersion < 6) {
      // Add payment method column to POS transactions
      await db.execute('''
        ALTER TABLE $tablePosTransactions ADD COLUMN paymentMethod INTEGER NOT NULL DEFAULT 0
      ''');

      // Create expenses table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $tableExpenses (
          id TEXT PRIMARY KEY,
          description TEXT NOT NULL,
          amount REAL NOT NULL,
          category INTEGER NOT NULL,
          expenseDate INTEGER NOT NULL,
          notes TEXT,
          dateCreated INTEGER NOT NULL
        )
      ''');

      // Create indexes for expenses
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_expenses_date ON $tableExpenses(expenseDate)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_expenses_category ON $tableExpenses(category)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_expenses_dateCreated ON $tableExpenses(dateCreated)
      ''');
    }
    if (oldVersion < 7) {
      // Create POS products table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $tablePosProducts (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          description TEXT,
          sellingPrice REAL NOT NULL,
          dateCreated INTEGER NOT NULL,
          category TEXT,
          importedAt INTEGER NOT NULL
        )
      ''');

      // Create indexes for POS products table
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_pos_products_category ON $tablePosProducts(category)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_pos_products_dateCreated ON $tablePosProducts(dateCreated)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_pos_products_name ON $tablePosProducts(name)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_pos_products_importedAt ON $tablePosProducts(importedAt)
      ''');

      // Create POS product components table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $tablePosProductComponents (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          productId TEXT NOT NULL,
          inventoryItemId TEXT,
          quantityNeeded REAL NOT NULL,
          unit TEXT NOT NULL,
          FOREIGN KEY (productId) REFERENCES $tablePosProducts(id)
        )
      ''');

      // Create indexes for POS product components table
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_pos_components_productId ON $tablePosProductComponents(productId)
      ''');
    }
    if (oldVersion < 8) {
      // Add barcode column to products table
      await db.execute('''
        ALTER TABLE $tableProducts ADD COLUMN barcode TEXT
      ''');

      // Add barcode column to pos_products table
      await db.execute('''
        ALTER TABLE $tablePosProducts ADD COLUMN barcode TEXT
      ''');

      // Create indexes for barcode lookup
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_products_barcode ON $tableProducts(barcode)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_pos_products_barcode ON $tablePosProducts(barcode)
      ''');
    }
    if (oldVersion < 10) {
      // Create categories table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS categories (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL UNIQUE,
          type TEXT NOT NULL,
          dateCreated INTEGER NOT NULL
        )
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_categories_name ON categories(name)
      ''');

      // Initialize default categories
      final categoryService = CategoryService(db);
      await categoryService.initializeDefaultCategories();
    }
    if (oldVersion < 11) {
      // Create product variants table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS product_variants (
          id TEXT PRIMARY KEY,
          productId TEXT NOT NULL,
          name TEXT NOT NULL,
          priceModifier REAL NOT NULL DEFAULT 0,
          FOREIGN KEY (productId) REFERENCES $tableProducts(id) ON DELETE CASCADE
        )
      ''');

      // Create product variant components table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS product_variant_components (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          variantId TEXT NOT NULL,
          inventoryItemId TEXT NOT NULL,
          quantityNeeded REAL NOT NULL,
          unit TEXT NOT NULL,
          FOREIGN KEY (variantId) REFERENCES product_variants(id) ON DELETE CASCADE,
          FOREIGN KEY (inventoryItemId) REFERENCES $tableInventory(id)
        )
      ''');

      // Create product addons table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS product_addons (
          id TEXT PRIMARY KEY,
          productId TEXT NOT NULL,
          name TEXT NOT NULL,
          price REAL NOT NULL DEFAULT 0,
          FOREIGN KEY (productId) REFERENCES $tableProducts(id) ON DELETE CASCADE
        )
      ''');

      // Create product addon components table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS product_addon_components (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          addonId TEXT NOT NULL,
          inventoryItemId TEXT NOT NULL,
          quantityNeeded REAL NOT NULL,
          unit TEXT NOT NULL,
          FOREIGN KEY (addonId) REFERENCES product_addons(id) ON DELETE CASCADE,
          FOREIGN KEY (inventoryItemId) REFERENCES $tableInventory(id)
        )
      ''');

      // Create indexes for variants and addons
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_variants_productId ON product_variants(productId)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_variant_components_variantId ON product_variant_components(variantId)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_addons_productId ON product_addons(productId)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_addon_components_addonId ON product_addon_components(addonId)
      ''');

      // Add variant and addon columns to POS transaction items table
      await db.execute('''
        ALTER TABLE $tablePosTransactionItems ADD COLUMN variantId TEXT
      ''');
      await db.execute('''
        ALTER TABLE $tablePosTransactionItems ADD COLUMN variantName TEXT
      ''');
      await db.execute('''
        ALTER TABLE $tablePosTransactionItems ADD COLUMN addonIds TEXT
      ''');
      await db.execute('''
        ALTER TABLE $tablePosTransactionItems ADD COLUMN addonNames TEXT
      ''');
    }
    if (oldVersion < 12) {
      // Soft delete produk: NULL = aktif, terisi = diarsipkan.
      await db.execute(
        'ALTER TABLE $tableProducts ADD COLUMN archivedAt INTEGER',
      );
    }
    if (oldVersion < 13) {
      // Kaitkan pengeluaran ke item inventori secara eksplisit, bukan lewat
      // teks deskripsi. Baris lama tetap NULL dan dikenali lewat pencocokan
      // teks saat dibuka, lalu ditulis ulang dengan ID-nya.
      await db.execute(
        'ALTER TABLE $tableExpenses ADD COLUMN inventoryItemId TEXT',
      );
    }
    if (oldVersion < 14) {
      // Bill POS yang ditahan (open bill).
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $tablePosOpenBills (
          id TEXT PRIMARY KEY,
          label TEXT NOT NULL,
          items TEXT NOT NULL,
          taxRate REAL NOT NULL DEFAULT 0,
          discount REAL NOT NULL DEFAULT 0,
          createdAt INTEGER NOT NULL,
          updatedAt INTEGER NOT NULL
        )
      ''');
    }
    if (oldVersion < 15) {
      // Supplier yang benar-benar tersimpan, dan kaitan item inventori ke
      // supplier pemasoknya (dipakai alur restock).
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $tableSuppliers (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          contactName TEXT,
          email TEXT,
          phone TEXT,
          address TEXT,
          city TEXT,
          country TEXT,
          taxId TEXT,
          isActive INTEGER NOT NULL DEFAULT 1,
          dateCreated INTEGER NOT NULL,
          dateUpdated INTEGER
        )
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_suppliers_name ON $tableSuppliers(name)
      ''');
      // Database yang dibuat versi lama selalu punya tabel inventory; cek dulu
      // supaya upgrade tidak gagal total bila file database tidak lengkap.
      final inventoryTables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
        [tableInventory],
      );
      if (inventoryTables.isNotEmpty) {
        await db.execute(
          'ALTER TABLE $tableInventory ADD COLUMN supplierId TEXT',
        );
      }
    }
    if (oldVersion < 16) {
      // Kaitkan pengeluaran ke supplier, supaya total belanja per supplier
      // dihitung dari data, bukan dari teks deskripsi.
      final expenseTables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
        [tableExpenses],
      );
      if (expenseTables.isNotEmpty) {
        await db.execute(
          'ALTER TABLE $tableExpenses ADD COLUMN supplierId TEXT',
        );
      }
    }
    if (oldVersion < 17) {
      // Tandai pengeluaran yang dibayar dari uang tunai kasir, supaya rekap
      // shift bisa mengurangkannya dari uang kas yang seharusnya ada.
      final expenseTables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
        [tableExpenses],
      );
      if (expenseTables.isNotEmpty) {
        await db.execute(
          'ALTER TABLE $tableExpenses ADD COLUMN paidFromDrawer INTEGER NOT NULL DEFAULT 0',
        );
      }
    }
    if (oldVersion < 19) {
      // Rekap shift yang sudah ditutup, termasuk uang fisik yang dihitung.
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $tableShiftReports (
          id TEXT PRIMARY KEY,
          startedAt INTEGER NOT NULL,
          closedAt INTEGER NOT NULL,
          cashierName TEXT,
          storeName TEXT,
          transactionCount INTEGER NOT NULL DEFAULT 0,
          totalSales REAL NOT NULL DEFAULT 0,
          cashSales REAL NOT NULL DEFAULT 0,
          drawerExpenses REAL NOT NULL DEFAULT 0,
          openingCash REAL NOT NULL DEFAULT 0,
          expectedCash REAL NOT NULL DEFAULT 0,
          countedCash REAL NOT NULL DEFAULT 0,
          cogs REAL NOT NULL DEFAULT 0,
          grossProfit REAL NOT NULL DEFAULT 0
        )
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_shift_reports_closedAt
        ON $tableShiftReports(closedAt)
      ''');

      // Lampiran struk dan pengeluaran berulang.
      final expenseTables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
        [tableExpenses],
      );
      if (expenseTables.isNotEmpty) {
        await db.execute(
          'ALTER TABLE $tableExpenses ADD COLUMN receiptPath TEXT',
        );
        await db.execute(
          'ALTER TABLE $tableExpenses ADD COLUMN isRecurring INTEGER NOT NULL DEFAULT 0',
        );
        await db.execute(
          'ALTER TABLE $tableExpenses ADD COLUMN recurringIntervalDays INTEGER NOT NULL DEFAULT 30',
        );
        await db.execute(
          'ALTER TABLE $tableExpenses ADD COLUMN recurringSourceId TEXT',
        );
      }
    }
    if (oldVersion < 18) {
      // Simpan HPP per unit pada saat transaksi, bukan menghitungnya ulang
      // dengan harga bahan hari ini ketika laporan dibuka.
      final posItemTables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
        [tablePosTransactionItems],
      );
      if (posItemTables.isNotEmpty) {
        await db.execute(
          'ALTER TABLE $tablePosTransactionItems ADD COLUMN unitCogs REAL',
        );
      }
    }
    if (oldVersion < 20) {
      // Rincian penjualan per metode pembayaran pada rekap shift.
      final shiftTables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
        [tableShiftReports],
      );
      if (shiftTables.isNotEmpty) {
        await db.execute(
          'ALTER TABLE $tableShiftReports ADD COLUMN paymentBreakdown TEXT',
        );
      }
    }
    if (oldVersion < 21) {
      // Perubahan stok dari pemilik yang diterapkan kasir secara idempoten.
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $tableStockAdjustments (
          id TEXT PRIMARY KEY,
          inventoryItemId TEXT NOT NULL,
          quantityDelta REAL NOT NULL,
          reason TEXT,
          createdAt INTEGER NOT NULL,
          appliedAt INTEGER
        )
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_stock_adjustments_applied
        ON $tableStockAdjustments(appliedAt)
      ''');
    }
    if (oldVersion < 22) {
      // Void dan refund menyimpan transaksi aslinya. Kolom baru semuanya
      // nullable sehingga transaksi lama otomatis dianggap selesai.
      final posTables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
        [tablePosTransactions],
      );
      if (posTables.isNotEmpty) {
        await db.execute(
          'ALTER TABLE $tablePosTransactions ADD COLUMN status TEXT NOT NULL DEFAULT \'completed\'',
        );
        await db.execute(
          'ALTER TABLE $tablePosTransactions ADD COLUMN voidReason TEXT',
        );
        await db.execute(
          'ALTER TABLE $tablePosTransactions ADD COLUMN voidAt INTEGER',
        );
        await db.execute(
          'ALTER TABLE $tablePosTransactions ADD COLUMN voidBy TEXT',
        );
        await db.execute(
          'ALTER TABLE $tablePosTransactions ADD COLUMN refundLines TEXT',
        );
        await db.execute(
          'ALTER TABLE $tablePosTransactions ADD COLUMN refundReason TEXT',
        );
        await db.execute(
          'ALTER TABLE $tablePosTransactions ADD COLUMN refundAt INTEGER',
        );
        await db.execute(
          'ALTER TABLE $tablePosTransactions ADD COLUMN refundBy TEXT',
        );
        await db.execute(
          'ALTER TABLE $tablePosTransactions ADD COLUMN refundAmount REAL NOT NULL DEFAULT 0',
        );
        await db.execute(
          'ALTER TABLE $tablePosTransactions ADD COLUMN paymentReference TEXT',
        );
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_pos_transactions_status
          ON $tablePosTransactions(status)
        ''');
      }
    }
    if (oldVersion < 23) {
      // Limbah (tumpah, kedaluwarsa, rusak) dicatat terpisah dari HPP.
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $tableWasteEvents (
          id TEXT PRIMARY KEY,
          inventoryItemId TEXT NOT NULL,
          itemName TEXT NOT NULL,
          quantity REAL NOT NULL,
          unit TEXT NOT NULL,
          reason TEXT NOT NULL,
          note TEXT,
          unitCost REAL NOT NULL DEFAULT 0,
          createdAt INTEGER NOT NULL,
          recordedBy TEXT,
          appliedAt INTEGER
        )
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_waste_events_createdAt
        ON $tableWasteEvents(createdAt)
      ''');
    }
    if (oldVersion < 24) {
      // Total harga pokok limbah pada rekap shift.
      final shiftTables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
        [tableShiftReports],
      );
      if (shiftTables.isNotEmpty) {
        await db.execute(
          'ALTER TABLE $tableShiftReports ADD COLUMN wasteTotal REAL NOT NULL DEFAULT 0',
        );
      }
    }
    if (oldVersion < 26) {
      // Foto produk disimpan sebagai path lokal di perangkat ini.
      for (final table in [tableProducts, tablePosProducts]) {
        final exists = await db.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
          [table],
        );
        if (exists.isEmpty) continue;
        final columns = await db.rawQuery('PRAGMA table_info($table)');
        final hasColumn = columns.any((row) => row['name'] == 'photoPath');
        if (hasColumn) continue;
        await db.execute(
          "ALTER TABLE $table ADD COLUMN photoPath TEXT NOT NULL DEFAULT ''",
        );
      }
    }
    if (oldVersion < 27) {
      // Barang terjual per metode pembayaran pada rekap shift.
      final shiftTables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
        [tableShiftReports],
      );
      if (shiftTables.isNotEmpty) {
        await db.execute(
          'ALTER TABLE $tableShiftReports ADD COLUMN itemsByPayment TEXT',
        );
      }
    }
    if (oldVersion < 25) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $tableIngredientPrices (
          id TEXT PRIMARY KEY,
          inventoryItemId TEXT NOT NULL,
          unitCost REAL NOT NULL,
          quantity REAL NOT NULL DEFAULT 0,
          supplierId TEXT,
          purchasedAt INTEGER NOT NULL
        )
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_ingredient_prices_item
        ON $tableIngredientPrices(inventoryItemId, purchasedAt)
      ''');
    }
    if (oldVersion < 28) {
      // Nomor transaksi harian yang dicetak di struk pelanggan dan barista.
      final posTables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
        [tablePosTransactions],
      );
      if (posTables.isNotEmpty) {
        await db.execute(
          'ALTER TABLE $tablePosTransactions ADD COLUMN orderNumber INTEGER',
        );
      }
    }
  }

  // Inventory Item methods
  Future<void> insertInventoryItem(InventoryItem item) async {
    await database; // Ensure database and services are initialized
    await _inventoryService.insertInventoryItem(item);
  }

  Future<void> updateInventoryItem(InventoryItem item) async {
    await database; // Ensure database and services are initialized
    await _inventoryService.updateInventoryItem(item);
  }

  /// Menulis semua perubahan stok dan riwayatnya dalam satu transaksi.
  ///
  /// Dipakai stock opname dan penjualan supaya kegagalan di tengah proses
  /// tidak meninggalkan sebagian penyesuaian sudah tersimpan.
  Future<void> applyInventoryAdjustments({
    required List<InventoryItem> updatedItems,
    required List<InventoryTransaction> transactions,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      for (final item in updatedItems) {
        await txn.update(
          tableInventory,
          item.toMap(),
          where: 'id = ?',
          whereArgs: [item.id],
        );
      }
      for (final transaction in transactions) {
        await txn.insert(
          tableTransactions,
          transaction.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<void> deleteInventoryItem(String id) async {
    await database; // Ensure database and services are initialized
    await _inventoryService.deleteInventoryItem(id);
  }

  Future<List<InventoryItem>> getAllInventoryItems() async {
    await database; // Ensure database and services are initialized
    return await _inventoryService.getAllInventoryItems();
  }

  Future<InventoryItem?> getInventoryItemById(String id) async {
    await database; // Ensure database and services are initialized
    return await _inventoryService.getInventoryItemById(id);
  }

  // Product methods
  Future<void> insertProduct(Product product) async {
    await database; // Ensure database and services are initialized
    await _productService.insertProduct(product);
  }

  Future<void> updateProduct(Product product) async {
    await database; // Ensure database and services are initialized
    await _productService.updateProduct(product);
  }

  Future<void> deleteProduct(String id) async {
    await database; // Ensure database and services are initialized
    await _productService.deleteProduct(id);
  }

  Future<void> setProductArchived(String id, DateTime? archivedAt) async {
    await database; // Ensure database and services are initialized
    await _productService.setProductArchived(id, archivedAt);
  }

  Future<List<Product>> getAllProducts() async {
    await database; // Ensure database and services are initialized
    return await _productService.getAllProducts();
  }

  Future<Product?> getProductById(String id) async {
    await database; // Ensure database and services are initialized
    return await _productService.getProductById(id);
  }

  // Supplier methods
  Future<void> insertSupplier(Supplier supplier) async {
    await database; // Ensure database and services are initialized
    await _supplierService.insertSupplier(supplier);
  }

  Future<void> updateSupplier(Supplier supplier) async {
    await database; // Ensure database and services are initialized
    await _supplierService.updateSupplier(supplier);
  }

  Future<void> deleteSupplier(String id) async {
    await database; // Ensure database and services are initialized
    await _supplierService.deleteSupplier(id);
  }

  Future<List<Supplier>> getAllSuppliers() async {
    await database; // Ensure database and services are initialized
    return await _supplierService.getAllSuppliers();
  }
}
