import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/themes/app_theme.dart';
import 'package:inventory/utils/app_icons.dart';
import 'package:inventory/widgets/dashboard_chart.dart';
import 'package:inventory/widgets/dashboard_widgets.dart';
import 'package:inventory/widgets/financial/financial_summary_cards.dart';
import 'package:inventory/widgets/financial/profit_target_card.dart';

InventoryItem _item({
  required String id,
  required String name,
  required double quantity,
  required double costPerUnit,
  String category = 'Bahan Baku',
  DateTime? dateAdded,
}) {
  return InventoryItem(
    id: id,
    name: name,
    description: name,
    quantity: quantity,
    unit: 'kg',
    costPerUnit: costPerUnit,
    sellingPricePerUnit: costPerUnit * 1.5,
    category: category,
    dateAdded: dateAdded ?? DateTime.now(),
    lowStockThreshold: 5,
  );
}

Widget _app(
  Widget child, {
  ThemeData? theme,
  Size size = const Size(1280, 900),
}) {
  return MediaQuery(
    data: MediaQueryData(size: size),
    child: MaterialApp(
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: theme ?? InventoryTheme.theme,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  group('DashboardCategoryChart single-category summary', () {
    testWidgets('replaces the 100% donut with a lean summary bar', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const SizedBox(
            width: 420,
            child: DashboardCategoryChart(
              items: [
                // Total cost: 10 × 20.000 = Rp 200.000.
              ],
            ),
          ),
        ),
      );
      // Rebuild with real items (const list above cannot hold constructors).
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 420,
            child: DashboardCategoryChart(
              items: [
                _item(
                  id: 'i1',
                  name: 'Gula Aren',
                  quantity: 6,
                  costPerUnit: 20000,
                ),
                _item(id: 'i2', name: 'Kopi', quantity: 4, costPerUnit: 20000),
              ],
            ),
          ),
        ),
      );

      expect(
        find.byKey(const Key('dashboard-category-summary-bar')),
        findsOneWidget,
      );
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('Bahan Baku'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      expect(find.textContaining('Rp 200.000'), findsOneWidget);
    });

    testWidgets('shows one horizontal bar per category when more than one category has stock', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 420,
            child: DashboardCategoryChart(
              items: [
                _item(
                  id: 'i1',
                  name: 'Gula Aren',
                  quantity: 6,
                  costPerUnit: 20000,
                ),
                _item(
                  id: 'i2',
                  name: 'Kopi',
                  quantity: 4,
                  costPerUnit: 20000,
                  category: 'Food',
                ),
              ],
            ),
          ),
        ),
      );

      expect(
        find.byKey(const Key('dashboard-category-summary-bar')),
        findsNothing,
      );
      expect(find.byKey(const Key('dashboard-category-bar-0')), findsOneWidget);
      expect(find.byKey(const Key('dashboard-category-bar-1')), findsOneWidget);
      expect(find.text('60%'), findsOneWidget);
      expect(find.text('40%'), findsOneWidget);
      expect(find.textContaining('Rp 120.000'), findsOneWidget);
      expect(find.textContaining('Rp 80.000'), findsOneWidget);
    });
  });

  group('Dashboard KPI contrast', () {
    testWidgets(
      'dark and light KPI values share one high-contrast color; icon keeps accent',
      (tester) async {
        for (final theme in [InventoryTheme.theme, InventoryTheme.darkTheme]) {
          await tester.pumpWidget(
            _app(
              Row(
                children: [
                  Expanded(
                    child: DashboardStatCard(
                      key: const Key('kpi-count'),
                      title: 'Item Inventori',
                      value: 4,
                      icon: AppIcons.inventory,
                      color: Colors.blue,
                    ),
                  ),
                  Expanded(
                    child: DashboardStatCard(
                      key: const Key('kpi-money'),
                      title: 'Total Nilai',
                      value: 1107000.0,
                      icon: AppIcons.money,
                      color: Colors.purple,
                      isCurrency: true,
                    ),
                  ),
                ],
              ),
              theme: theme,
            ),
          );

          final context = tester.element(find.byKey(const Key('kpi-count')));
          final expectedValueColor = Theme.of(context).colorScheme.onSurface;
          final expectedLabelColor = Theme.of(
            context,
          ).colorScheme.onSurfaceVariant;

          final countValue = tester.widget<Text>(
            find.descendant(
              of: find.byKey(const Key('kpi-count')),
              matching: find.text('4'),
            ),
          );
          final moneyValue = tester.widget<Text>(
            find.descendant(
              of: find.byKey(const Key('kpi-money')),
              matching: find.textContaining('Rp'),
            ),
          );
          expect(countValue.style?.color, expectedValueColor);
          expect(moneyValue.style?.color, expectedValueColor);

          final countLabel = tester.widget<Text>(
            find.descendant(
              of: find.byKey(const Key('kpi-count')),
              matching: find.text('Item Inventori'),
            ),
          );
          expect(countLabel.style?.color, expectedLabelColor);

          final icon = tester.widget<Icon>(
            find.descendant(
              of: find.byKey(const Key('kpi-count')),
              matching: find.byIcon(AppIcons.inventory),
            ),
          );
          expect(icon.color, isNot(expectedValueColor));
        }
      },
    );

    testWidgets('non-numeric KPI values use the same high-contrast color', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          DashboardStatCard(
            key: const Key('kpi-text'),
            title: 'Status',
            value: 'Aman',
            icon: AppIcons.inventory,
            color: Colors.blue,
          ),
          theme: InventoryTheme.darkTheme,
        ),
      );

      final context = tester.element(find.byKey(const Key('kpi-text')));
      final value = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const Key('kpi-text')),
          matching: find.text('Aman'),
        ),
      );
      expect(value.style?.color, Theme.of(context).colorScheme.onSurface);
    });
  });

  group('DashboardFinancialCostSummary', () {
    testWidgets('groups Potensial separately from Hari Ini', (tester) async {
      await tester.pumpWidget(
        _app(
          SingleChildScrollView(
            child: SizedBox(
              width: 700,
              child: DashboardFinancialCostSummary(
                totalInventoryCost: 100000,
                potentialRevenue: 250000,
                items: [
                  _item(
                    id: 'i1',
                    name: 'Gula Aren',
                    quantity: 5,
                    costPerUnit: 20000,
                  ),
                ],
                cogs: 36000,
                grossProfit: 40000,
              ),
            ),
          ),
        ),
      );

      final potentialHeader = find.byKey(
        const Key('dashboard-potential-section'),
      );
      final todayHeader = find.byKey(const Key('dashboard-today-section'));
      expect(potentialHeader, findsOneWidget);
      expect(todayHeader, findsOneWidget);
      expect(find.text('Valuasi & Potensi'), findsOneWidget);
      expect(find.text('Performa Hari Ini'), findsOneWidget);
      expect(find.text('Hari Ini'), findsOneWidget);

      double top(Finder finder) => tester.getTopLeft(finder).dy;

      expect(
        top(find.text('Total Biaya Inventori')),
        lessThan(top(find.text('Pendapatan Potensial'))),
      );
      expect(
        top(find.text('Pendapatan Potensial')),
        lessThan(top(find.text('Keuntungan Potensial'))),
      );
      expect(
        top(find.text('Keuntungan Potensial')),
        lessThan(top(todayHeader)),
      );
      expect(
        top(todayHeader),
        lessThan(top(find.text('HPP Penjualan Hari Ini'))),
      );
      expect(
        top(find.text('HPP Penjualan Hari Ini')),
        lessThan(top(find.text('Laba Kotor Hari Ini'))),
      );
      expect(
        top(find.text('Laba Kotor Hari Ini')),
        lessThan(top(find.text('Biaya Pembelian per Periode'))),
      );
    });

    testWidgets('hides the Hari Ini section when today data is absent', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const SizedBox(
            width: 700,
            child: DashboardFinancialCostSummary(
              totalInventoryCost: 100000,
              potentialRevenue: 250000,
              items: [],
            ),
          ),
        ),
      );

      expect(
        find.byKey(const Key('dashboard-potential-section')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('dashboard-today-section')), findsNothing);
      expect(find.text('HPP Penjualan Hari Ini'), findsNothing);
      expect(find.text('Laba Kotor Hari Ini'), findsNothing);
    });

    testWidgets('period cards use one high-contrast value color', (
      tester,
    ) async {
      for (final theme in [InventoryTheme.theme, InventoryTheme.darkTheme]) {
        await tester.pumpWidget(
          _app(
            SingleChildScrollView(
              child: SizedBox(
                width: 700,
                child: DashboardFinancialCostSummary(
                  totalInventoryCost: 100000,
                  potentialRevenue: 250000,
                  items: [
                    _item(
                      id: 'i1',
                      name: 'Gula Aren',
                      quantity: 5,
                      costPerUnit: 20000,
                    ),
                  ],
                ),
              ),
            ),
            theme: theme,
          ),
        );

        final context = tester.element(
          find.byKey(const Key('dashboard-period-value-today')),
        );
        final expectedValueColor = Theme.of(context).colorScheme.onSurface;
        final expectedLabelColor = Theme.of(
          context,
        ).colorScheme.onSurfaceVariant;

        for (final id in ['today', 'week', 'month', 'year']) {
          final value = tester.widget<Text>(
            find.byKey(Key('dashboard-period-value-$id')),
          );
          expect(
            value.style?.color,
            expectedValueColor,
            reason: 'period value $id',
          );
          final label = tester.widget<Text>(
            find.byKey(Key('dashboard-period-label-$id')),
          );
          expect(
            label.style?.color,
            expectedLabelColor,
            reason: 'period label $id',
          );
        }
      }
    });
  });

  group('FinancialSummaryCards contrast', () {
    testWidgets(
      'all KPI values use one high-contrast color in dark and light',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1280, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        const values = <String, String>{
          'financial-kpi-revenue': 'Rp 12.500.000',
          'financial-kpi-cogs': 'Rp 2.000.000',
          'financial-kpi-gross-profit': 'Rp 10.500.000',
          'financial-kpi-expenses': 'Rp 3.000.000',
          'financial-kpi-profit': 'Rp 7.500.000',
          'financial-kpi-margin': '60.00%',
        };

        for (final theme in [InventoryTheme.theme, InventoryTheme.darkTheme]) {
          await tester.pumpWidget(
            _app(
              const SingleChildScrollView(
                child: FinancialSummaryCards(
                  revenue: 12500000,
                  cogs: 2000000,
                  expenses: 3000000,
                  grossProfit: 10500000,
                  profit: 7500000,
                  profitMargin: 60,
                ),
              ),
              theme: theme,
            ),
          );

          final context = tester.element(
            find.byKey(const Key('financial-kpi-revenue')),
          );
          final expected = Theme.of(context).colorScheme.onSurface;

          for (final entry in values.entries) {
            final text = tester.widget<Text>(
              find.descendant(
                of: find.byKey(Key(entry.key)),
                matching: find.text(entry.value),
              ),
            );
            expect(
              text.style?.color,
              expected,
              reason: '${entry.key} value color',
            );
          }

          // Semantic accents stay on the icons, not the value text.
          final expenseIcon = tester.widget<Icon>(
            find.descendant(
              of: find.byKey(const Key('financial-kpi-expenses')),
              matching: find.byIcon(AppIcons.cost),
            ),
          );
          final profitIcon = tester.widget<Icon>(
            find.descendant(
              of: find.byKey(const Key('financial-kpi-profit')),
              matching: find.byIcon(AppIcons.profit),
            ),
          );
          expect(expenseIcon.color, isNot(expected));
          expect(profitIcon.color, isNot(expected));
        }
      },
    );
  });

  group('ProfitTargetCard empty state', () {
    testWidgets('is compact while keeping the configure action', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 700,
            child: ProfitTargetCard(
              target: 0,
              achieved: 0,
              periodLabel: 'Desember 2026',
              onConfigureTarget: () {},
            ),
          ),
        ),
      );

      final card = find.byKey(const Key('profit-target-card'));
      final emptyState = find.byKey(const Key('profit-target-empty-state'));
      expect(emptyState, findsOneWidget);
      expect(find.text('Belum ada target keuntungan.'), findsOneWidget);
      expect(find.byKey(const Key('profit-target-configure')), findsOneWidget);

      final cardHeight = tester.getSize(card).height;
      expect(
        cardHeight,
        lessThanOrEqualTo(70),
        reason: 'empty profit target card height was $cardHeight',
      );

      final messageRect = tester.getRect(
        find.text('Belum ada target keuntungan.'),
      );
      final actionRect = tester.getRect(
        find.byKey(const Key('profit-target-configure')),
      );
      expect(messageRect.left, lessThan(actionRect.left));
      expect(messageRect.center.dy, closeTo(actionRect.center.dy, 4));
    });
  });
}
