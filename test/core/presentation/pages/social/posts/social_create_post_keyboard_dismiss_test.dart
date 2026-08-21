import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Regression test for the Post Create screen keyboard-dismiss fix.
///
/// The screen's TextFields use `onTapOutside` to unfocus on pointer down
/// outside the field, because the Flutter SDK default only unfocuses on web
/// (not Android/iOS). Unfocusing is what hides the keyboard on both platforms.
void main() {
  testWidgets('tapping outside a focused TextField unfocuses it', (
    tester,
  ) async {
    FocusNode focusNode = FocusNode();
    addTearDown(() => focusNode.dispose());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              // Mirrors the Post Create fields' onTapOutside configuration.
              TextField(
                focusNode: focusNode,
                onTapOutside: (_) =>
                    FocusManager.instance.primaryFocus?.unfocus(),
              ),
              const SizedBox(height: 200),
              // Empty tappable area outside the field (e.g. media preview).
              Container(width: 100, height: 100, color: Colors.black),
            ],
          ),
        ),
      ),
    );

    focusNode.requestFocus();
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);

    // Tap empty space outside the field.
    await tester.tapAt(const Offset(50, 300));
    await tester.pump();

    // The field's FocusNode losing focus is what hides the keyboard on
    // Android/iOS. Primary focus falls back to the enclosing scope.
    expect(focusNode.hasFocus, isFalse);
  });

  testWidgets('tapping another TextField moves focus instead of dropping it',
    (tester) async {
      final first = FocusNode();
      final second = FocusNode();
      addTearDown(() {
        first.dispose();
        second.dispose();
      });

      onTapOutside(PointerDownEvent _) =>
          FocusManager.instance.primaryFocus?.unfocus();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                TextField(focusNode: first, onTapOutside: onTapOutside),
                TextField(focusNode: second, onTapOutside: onTapOutside),
              ],
            ),
          ),
        ),
      );

      first.requestFocus();
      await tester.pump();
      expect(first.hasFocus, isTrue);

      // Tap into the second field: first field's outside-tap fires, then the
      // second field gains focus — input flow must not break.
      await tester.tap(find.byType(TextField).last);
      await tester.pumpAndSettle();

      expect(first.hasFocus, isFalse);
      expect(second.hasFocus, isTrue);
      expect(FocusManager.instance.primaryFocus, second);
    });
}
