import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/widgets/shell/app_sidebar.dart';
import 'package:inventory/widgets/shell/shell_models.dart';

List<ShellNavGroup> _groups() => [
  ShellNavGroup(
    label: 'Operasional',
    items: [
      ShellDestination(
        icon: Icons.inventory_2_outlined,
        label: 'Inventori',
        screen: const SizedBox.shrink(),
      ),
      ShellDestination(
        icon: Icons.point_of_sale_outlined,
        label: 'Kasir / POS',
        screen: const SizedBox.shrink(),
      ),
    ],
  ),
];

Widget _app({required bool collapsed}) {
  return MaterialApp(
    home: Scaffold(
      body: Row(
        children: [
          AppSidebar(
            groups: _groups(),
            selectedIndex: 0,
            onSelect: (_) {},
            collapsed: collapsed,
            onToggleCollapsed: () {},
            appVersion: '1.7.6+22',
            onCheckUpdate: () {},
          ),
        ],
      ),
    ),
  );
}

Future<void> _pumpAnimation(
  WidgetTester tester, {
  required bool collapsed,
}) async {
  await tester.pumpWidget(_app(collapsed: collapsed));
  // Step 1ms at a time so every intermediate animated width is laid out.
  for (var i = 0; i <= 200; i++) {
    await tester.pump(const Duration(milliseconds: 1));
    expect(
      tester.takeException(),
      isNull,
      reason: 'overflowed at ${i}ms while collapsed=$collapsed',
    );
  }
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('sidebar expands from collapsed without overflowing', (
    tester,
  ) async {
    await tester.pumpWidget(_app(collapsed: true));
    expect(tester.takeException(), isNull);

    await _pumpAnimation(tester, collapsed: false);
    expect(find.text('Inventori'), findsOneWidget);
    expect(find.text('Kasir / POS'), findsOneWidget);
  });

  testWidgets('sidebar collapses without overflowing', (tester) async {
    await tester.pumpWidget(_app(collapsed: false));
    expect(tester.takeException(), isNull);

    await _pumpAnimation(tester, collapsed: true);
    expect(find.text('Inventori'), findsNothing);
  });

  testWidgets('sidebar scrolls a deep selected destination into view', (
    tester,
  ) async {
    var selected = 0;
    late StateSetter setHostState;
    final groups = [
      ShellNavGroup(
        label: 'Semua Menu',
        items: List.generate(
          30,
          (i) => ShellDestination(
            icon: Icons.circle_outlined,
            label: 'Tujuan $i',
            screen: const SizedBox.shrink(),
          ),
        ),
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              setHostState = setState;
              return Row(
                children: [
                  SizedBox(
                    height: 420,
                    child: AppSidebar(
                      groups: groups,
                      selectedIndex: selected,
                      onSelect: (_) {},
                      collapsed: false,
                      onToggleCollapsed: () {},
                      appVersion: '1.7.6+22',
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();

    setHostState(() => selected = 25);
    await tester.pump();
    await tester.pumpAndSettle();

    final sidebarRect = tester.getRect(find.byKey(const Key('app-sidebar')));
    final itemRect = tester.getRect(find.text('Tujuan 25'));
    expect(itemRect.top, greaterThanOrEqualTo(sidebarRect.top));
    expect(itemRect.bottom, lessThanOrEqualTo(sidebarRect.bottom));
  });
}
