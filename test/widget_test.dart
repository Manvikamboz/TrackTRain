import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:track_train/main.dart';

void main() {
  setUp(() {
    // Mock SharedPreferences values for local persistence simulation
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App load and initial empty depot state test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TrackTrainApp());

    // Wait for the asynchronous loader of user stats/habits to complete
    await tester.pump(); // Start loading
    await tester.pump(const Duration(milliseconds: 500)); // Finish loading

    // Verify that the depot shows its empty-state title
    expect(find.text('Depot is Empty'), findsOneWidget);
  });
}

