import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:squares_dice/main.dart";

void main() {
  testWidgets("Squares and Dice app smoke test", (WidgetTester tester) async {
    await tester.pumpWidget(const SquaresAndDiceApp());
    expect(find.text("Squares and Dice"), findsOneWidget);
    expect(find.text("Player 1"), findsOneWidget);
    expect(find.text("Player 2"), findsOneWidget);
    expect(find.text("1"), findsOneWidget);
  });
}
