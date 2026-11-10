import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:inventra/main.dart';
import 'package:inventra/services/app_state_provider.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  testWidgets('INVENTRA app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AppStateProvider()),
        ],
        child: const InventraApp(),
      ),
    );

    // Initial frame on splash screen
    expect(find.text('INVEN'), findsOneWidget);
    expect(find.text('TRA'), findsOneWidget);
    expect(find.text('Satu Platform, Berbagi Inventaris'), findsOneWidget);

    // Fast-forward past the splash timer and animation
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // Now on MainNavigationScreen Home tab
    expect(find.text('Temukan dan Pinjam\nInventaris dengan Mudah'), findsOneWidget);
    expect(find.text('Katalog Inventaris'), findsNothing); // It's on home tab
    expect(find.text('Daftar Barang Terbaru'), findsOneWidget);
  });
}
