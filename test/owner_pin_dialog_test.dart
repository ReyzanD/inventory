import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/app_settings.dart';
import 'package:inventory/providers/settings_provider.dart';
import 'package:inventory/services/owner_pin_service.dart';
import 'package:inventory/services/settings_service.dart';
import 'package:inventory/widgets/security/owner_pin_dialog.dart';

class _StubSettingsService extends SettingsService {
  final AppSettings settings;
  _StubSettingsService(this.settings);

  @override
  Future<AppSettings> loadSettings() async => settings;

  @override
  Future<bool> saveSettings(AppSettings newSettings) async => true;
}

Widget _harness(
  String pin, {
  required Future<void> Function(BuildContext) onTap,
}) {
  return ProviderScope(
    overrides: [
      settingsProvider.overrideWith(
        (ref) => SettingsNotifier(
          _StubSettingsService(
            AppSettings(
              ownerPin: pin.isEmpty ? '' : OwnerPinService.hashPin(pin),
            ),
          ),
        ),
      ),
    ],
    child: MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => onTap(context),
              child: const Text('delete'),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('rejects a wrong PIN and stays open', (tester) async {
    bool? result;
    await tester.pumpWidget(
      _harness(
        '1234',
        onTap: (context) async {
          result = await confirmTransactionDeletion(
            context,
            transactionLabel: '#4',
          );
        },
      ),
    );

    await tester.tap(find.text('delete'));
    await tester.pumpAndSettle();
    expect(find.text('PIN Pemilik diperlukan'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '9999');
    await tester.tap(find.text('Hapus Transaksi'));
    await tester.pumpAndSettle();

    expect(find.text('PIN salah. Coba lagi.'), findsOneWidget);
    expect(find.text('PIN Pemilik diperlukan'), findsOneWidget);
    expect(result, isNull);
  });

  testWidgets('accepts the matching PIN and closes', (tester) async {
    bool? result;
    await tester.pumpWidget(
      _harness(
        '1234',
        onTap: (context) async {
          result = await confirmTransactionDeletion(
            context,
            transactionLabel: '#4',
            totalLabel: 'Rp 88.000',
          );
        },
      ),
    );

    await tester.tap(find.text('delete'));
    await tester.pumpAndSettle();

    // The dialog names the transaction and its total before asking for the PIN.
    expect(find.textContaining('#4'), findsOneWidget);
    expect(find.textContaining('Rp 88.000'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '1234');
    await tester.tap(find.text('Hapus Transaksi'));
    await tester.pumpAndSettle();

    expect(result, isTrue);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('blocks deletion until an owner PIN is created', (tester) async {
    bool? result;
    await tester.pumpWidget(
      _harness(
        '',
        onTap: (context) async {
          result = await confirmTransactionDeletion(
            context,
            transactionLabel: '#2',
          );
        },
      ),
    );

    await tester.tap(find.text('delete'));
    await tester.pumpAndSettle();

    expect(find.text('Buat PIN Pemilik'), findsOneWidget);
    // There is no way to delete without a PIN.
    expect(find.textContaining('tanpa PIN'), findsNothing);

    // Mismatched confirmation is rejected and nothing is deleted.
    await tester.enterText(find.byType(TextField).at(0), '1234');
    await tester.enterText(find.byType(TextField).at(1), '9999');
    await tester.tap(find.text('Buat PIN & Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Ulangi PIN tidak sama.'), findsOneWidget);
    expect(result, isNull);

    // Too short is rejected too.
    await tester.enterText(find.byType(TextField).at(0), '12');
    await tester.enterText(find.byType(TextField).at(1), '12');
    await tester.tap(find.text('Buat PIN & Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('PIN minimal 4 angka.'), findsOneWidget);

    // Saving a valid PIN stores it and lets the deletion continue.
    await tester.enterText(find.byType(TextField).at(0), '1234');
    await tester.enterText(find.byType(TextField).at(1), '1234');
    await tester.tap(find.text('Buat PIN & Hapus'));
    await tester.pumpAndSettle();

    // Kode pemulihan tampil sekali; tutup dulu sebelum dialog utama selesai.
    expect(
      find.byKey(const Key('owner-pin-recovery-code')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('owner-pin-recovery-done')));
    await tester.pumpAndSettle();

    expect(result, isTrue);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold)),
    );
    final storedPin = container.read(settingsProvider).ownerPin;
    expect(storedPin, isNot('1234'));
    expect(OwnerPinService.verifyPin('1234', storedPin), isTrue);
    expect(
      container.read(settingsProvider).ownerPinRecoveryHash,
      isNotEmpty,
    );
  });
}
