import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/screens/backup_restore_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('offers full backup and restore instead of sample imports', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const BackupRestoreScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Buat File Backup'), findsOneWidget);
    expect(find.text('Pilih File Backup'), findsOneWidget);
    expect(
      find.text(
        'Buat satu file berisi seluruh database (stok, produk, transaksi, pengeluaran) dan pengaturan aplikasi.',
      ),
      findsOneWidget,
    );

    // The old fake CSV import that wrote Sample Item / Sample Product rows is
    // gone; only POS transaction import remains as a separate action.
    expect(find.text('Impor Data'), findsNothing);
    expect(find.textContaining('Sample Item'), findsNothing);
  });
}
