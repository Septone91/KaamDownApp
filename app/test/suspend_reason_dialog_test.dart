import 'package:app/widgets/suspend_reason_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _buildHarness(void Function(Map<String, String>?) onResult) {
  return MaterialApp(
    home: Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () async {
            final result = await showDialog<Map<String, String>>(
              context: context,
              builder: (_) => const SuspendReasonDialog(targetName: 'Ava'),
            );
            onResult(result);
          },
          child: const Text('Open suspension'),
        ),
      ),
    ),
  );
}

Future<void> _openDialog(WidgetTester tester) async {
  await tester.pumpWidget(_buildHarness((_) {}));
  await tester.tap(find.text('Open suspension'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('requires a suspension description', (tester) async {
    await _openDialog(tester);

    await tester.tap(find.text('Suspend'));
    await tester.pump();

    expect(find.text('Description is required.'), findsOneWidget);
    expect(find.text('Suspend Ava'), findsOneWidget);
  });

  testWidgets('requires remediation steps after a description is entered', (
    tester,
  ) async {
    await _openDialog(tester);

    await tester.enterText(find.byType(TextField).at(0), 'Repeated spam');
    await tester.tap(find.text('Suspend'));
    await tester.pump();

    expect(find.text('Remediation steps are required.'), findsOneWidget);
    expect(find.text('Suspend Ava'), findsOneWidget);
  });

  testWidgets('returns trimmed description and remediation on submit', (
    tester,
  ) async {
    Map<String, String>? result;
    await tester.pumpWidget(_buildHarness((value) => result = value));
    await tester.tap(find.text('Open suspension'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), '  Repeated spam  ');
    await tester.enterText(find.byType(TextField).at(1), '  Remove the post  ');
    await tester.tap(find.text('Suspend'));
    await tester.pumpAndSettle();

    expect(result, {
      'reason': 'Repeated spam',
      'remediation': 'Remove the post',
    });
    expect(find.text('Suspend Ava'), findsNothing);
  });
}
