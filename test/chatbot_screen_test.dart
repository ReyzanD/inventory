import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/app_settings.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/providers/settings_provider.dart';
import 'package:inventory/screens/chatbot_screen.dart';
import 'package:inventory/services/chatbot_service.dart';
import 'package:inventory/services/local_database_service.dart';
import 'package:inventory/services/settings_service.dart';

class _StubSettingsService extends SettingsService {
  AppSettings settings;

  _StubSettingsService(this.settings);

  @override
  Future<AppSettings> loadSettings() async => settings;

  @override
  Future<bool> saveSettings(AppSettings newSettings) async {
    settings = newSettings;
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory dir;
  late LocalDatabaseService database;

  setUpAll(() {
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('boninv_chatbot');
    await databaseFactory.setDatabasesPath(dir.path);
    database = LocalDatabaseService();
    await database.database;
  });

  tearDown(() async {
    await (await database.database).close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  Future<void> pumpAsync(WidgetTester tester, {int rounds = 20}) async {
    for (var i = 0; i < rounds; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
  }

  Future<void> seedSale({
    required String id,
    required String product,
    required int quantity,
    required double unitPrice,
    required PaymentMethod method,
  }) async {
    final service = await database.posTransactionService;
    await service.insertPosTransaction(
      PosTransaction(
        id: id,
        items: [
          PosTransactionItem(
            productId: 'p-$product',
            productName: product,
            quantity: quantity,
            unitPrice: unitPrice,
            totalItemPrice: quantity * unitPrice,
          ),
        ],
        subtotal: quantity * unitPrice,
        tax: 0,
        discount: 0,
        total: quantity * unitPrice,
        paymentMethod: method,
        transactionDate: DateTime.now(),
      ),
    );
  }

  testWidgets('chatbot answers from local sales and shift data', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.runAsync(() async {
      await seedSale(
        id: 'tx-1',
        product: 'Kopi',
        quantity: 2,
        unitPrice: 15000,
        method: PaymentMethod.cash,
      );
      await seedSale(
        id: 'tx-2',
        product: 'Teh',
        quantity: 1,
        unitPrice: 20000,
        method: PaymentMethod.transfer,
      );
    });

    final settingsService = _StubSettingsService(
      AppSettings(
        shiftStartedAtMillis: DateTime.now()
            .subtract(const Duration(hours: 1))
            .millisecondsSinceEpoch,
        shiftOpeningCash: 100000,
      ),
    );
    final container = ProviderContainer(
      overrides: [
        settingsProvider.overrideWith(
          (ref) => SettingsNotifier(settingsService),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ChatbotScreen(
            service: ChatbotService(database: database),
          ),
        ),
      ),
    );
    await pumpAsync(tester);

    expect(find.textContaining('Halo! Saya bisa menjawab'), findsOneWidget);

    await tester.tap(
      find.byKey(const Key('chatbot-question-salesToday')),
    );
    await pumpAsync(tester);

    expect(
      find.text(
        'Penjualan hari ini Rp 50.000 dari 2 transaksi (3 item terjual).',
      ),
      findsOneWidget,
    );

    Future<void> tapQuestion(String name) async {
      final chip = find.byKey(Key('chatbot-question-$name'));
      if (chip.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          chip,
          150,
          scrollable: find.descendant(
            of: find.byKey(const Key('chatbot-questions')),
            matching: find.byType(Scrollable),
          ),
        );
        await tester.pump();
      }
      await tester.ensureVisible(chip);
      await tester.pump();
      await tester.tap(chip);
      await pumpAsync(tester);
    }

    await tapQuestion('salesLast7Days');
    expect(
      find.text(
        'Penjualan 7 hari terakhir Rp 50.000 dari 2 transaksi (3 item terjual).',
      ),
      findsOneWidget,
    );

    await tapQuestion('averageSaleToday');
    expect(
      find.text(
        'Rata-rata penjualan per transaksi hari ini Rp 25.000 dari 2 transaksi.',
      ),
      findsOneWidget,
    );

    await tapQuestion('discountToday');
    expect(find.text('Tidak ada diskon hari ini.'), findsOneWidget);

    await tapQuestion('grossProfitToday');
    expect(
      find.text(
        'Laba kotor hari ini Rp 50.000. Penjualan Rp 50.000 − HPP Rp 0 − limbah Rp 0.',
      ),
      findsOneWidget,
    );

    await tapQuestion('shiftItems');
    expect(
      find.textContaining('Barang terjual di shift ini:'),
      findsOneWidget,
    );
    expect(find.textContaining('Tunai: Rp 30.000'), findsOneWidget);
    expect(find.textContaining('Transfer: Rp 20.000'), findsOneWidget);
    expect(find.textContaining('Kopi ×2'), findsOneWidget);
    expect(find.textContaining('Teh ×1'), findsOneWidget);

    await tapQuestion('lowStock');
    expect(
      find.text('Tidak ada bahan yang stoknya menipis.'),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpAsync(tester, rounds: 10);
  });
}
