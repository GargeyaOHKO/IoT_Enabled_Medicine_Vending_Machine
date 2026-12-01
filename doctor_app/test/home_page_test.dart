import 'package:doctor_app/main.dart';
import 'package:doctor_app/providers/inventory_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('home page shows sign-in and inventory buttons', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => InventoryProvider(),
        child: const MyApp(),
      ),
    );

    expect(find.text('Medify'), findsOneWidget);
    expect(find.text('Doctor Authentication'), findsOneWidget);
    expect(find.text('Inventory Info'), findsOneWidget);
  });
}
