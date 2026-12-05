import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripmate/app.dart';
import 'package:tripmate/features/travel_inspiration/presentation/screens/travel_inspiration_page.dart';
import 'package:tripmate/shared/widgets/tripmate_bottom_nav.dart';

void main() {
  testWidgets('TripMate launches on the splash screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TripMateApp());

    expect(find.text('Start Exploring'), findsOneWidget);
  });

  testWidgets('Profile is a valid bottom navigation destination', (
    WidgetTester tester,
  ) async {
    int? selectedIndex;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: TripMateBottomNav(
            currentIndex: 3,
            onTap: (index) => selectedIndex = index,
          ),
        ),
      ),
    );

    expect(find.text('Profile'), findsOneWidget);
    await tester.tap(find.text('Profile'));
    expect(selectedIndex, 3);
  });

  testWidgets('Travel inspiration shows all configured destinations', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: TravelInspirationPage()));
    await tester.scrollUntilVisible(
      find.text('20 places'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('20 places'), findsOneWidget);
  });
}
