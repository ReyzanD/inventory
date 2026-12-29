import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/app_settings.dart';
import 'package:inventory/services/receipt_image_service.dart';
import 'package:inventory/widgets/settings/receipt_settings_section.dart';

class _FakeReceiptImageService extends ReceiptImageService {
  String? logoPath = '/docs/receipt_logo.png';
  String? qrisPath = '/docs/qris_logo.png';
  bool fail = false;

  @override
  Future<String?> pickLogo() async {
    if (fail) throw const ReceiptImageException('not-an-image');
    return logoPath;
  }

  @override
  Future<String?> pickQris() async {
    if (fail) throw const ReceiptImageException('not-an-image');
    return qrisPath;
  }
}

Widget _wrap(Widget child) => MaterialApp(
  locale: const Locale('id'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  testWidgets('picks and clears the receipt logo and toggles QRIS printing', (
    tester,
  ) async {
    final images = _FakeReceiptImageService();
    var settings = AppSettings();
    final updates = <AppSettings>[];

    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setState) => ReceiptSettingsSection(
            settings: settings,
            imageService: images,
            onSettingsChanged: (next) {
              updates.add(next);
              setState(() => settings = next);
            },
          ),
        ),
      ),
    );

    expect(find.text('Logo struk'), findsOneWidget);
    expect(find.text('Belum ada logo'), findsOneWidget);
    expect(find.text('Cetak QRIS di struk'), findsOneWidget);

    await tester.tap(find.byKey(const Key('receipt-logo-pick')));
    await tester.pumpAndSettle();
    expect(updates.last.receiptLogoPath, '/docs/receipt_logo.png');
    expect(find.text('receipt_logo.png'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('receipt-qris-toggle')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('receipt-qris-toggle')));
    await tester.pumpAndSettle();
    expect(updates.last.showQrisOnReceipt, isTrue);

    await tester.ensureVisible(find.byKey(const Key('receipt-logo-clear')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('receipt-logo-clear')));
    await tester.pumpAndSettle();
    expect(updates.last.receiptLogoPath, '');
    expect(find.text('Belum ada logo'), findsOneWidget);
  });

  testWidgets('uses the image service for QRIS and reports invalid images', (
    tester,
  ) async {
    final images = _FakeReceiptImageService();
    var settings = AppSettings();
    final updates = <AppSettings>[];

    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setState) => ReceiptSettingsSection(
            settings: settings,
            imageService: images,
            onSettingsChanged: (next) {
              updates.add(next);
              setState(() => settings = next);
            },
          ),
        ),
      ),
    );

    await tester.ensureVisible(find.text('Pilih gambar QRIS'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pilih gambar QRIS'));
    await tester.pumpAndSettle();
    expect(updates.single.qrisImagePath, '/docs/qris_logo.png');

    images.fail = true;
    final before = updates.length;
    await tester.ensureVisible(find.byKey(const Key('receipt-logo-pick')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('receipt-logo-pick')));
    await tester.pumpAndSettle();

    expect(updates.length, before);
    expect(
      find.text('Gambar tidak bisa dipakai. Coba gambar lain.'),
      findsOneWidget,
    );
  });
}
