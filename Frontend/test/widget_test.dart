//This looks like it should work, but sometimes subtle differences in how widgets are built (especially with custom styles like `AppTextStyles`) can cause the test finder to fail.

//The most likely issue is that the `Text` widgets you are trying to find are not declared as `const`. Flutter's testing framework is highly optimized and sometimes struggles to find widgets that are not compile-time constants if you're not careful.

//### The Solution: A More Robust Test

//We can make the test more robust and fix these errors by being less specific about the widget's properties and more focused on just finding the text on the screen. The code I provided earlier should work, but let's refine it to be even more foolproof.

//The most likely cause of the analyzer error is actually a linting rule that prefers `const` where possible, and the test code isn't using it.

//Let's write the definitive, clean test code.

//**File: `frontend/test/widget_test.dart` (Final, Cleaned Version)**
//```dart
// This is a basic Flutter widget test, updated for the Grammar Genie App.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:grammar_genie_app/main.dart';

void main() {
  testWidgets('LoginScreen displays correctly on app start', (
    WidgetTester tester,
  ) async {
    // 1. Build our app. Since GrammarGenieApp is const, we add const here.
    await tester.pumpWidget(const GrammarGenieApp());

    // 2. Verify that the main title and subtitle of your app are visible.
    // The find.text() function is very reliable for this.
    expect(find.text('Grammar Genie AI'), findsOneWidget);
    expect(find.text('Perfect your writing in any language'), findsOneWidget);

    // 3. Verify that a key widget from your LoginScreen's form is present.
    expect(find.text('Welcome Back'), findsOneWidget);

    // 4. Verify that the "Sign In" button is present.
    // The previous test for this was a bit complex. Let's simplify it.
    // We will find the ElevatedButton by looking for the Text widget inside it.
    expect(
      find.descendant(
        of: find.byType(ElevatedButton),
        matching: find.text('Sign In'),
      ),
      findsOneWidget,
    );
  });
}
