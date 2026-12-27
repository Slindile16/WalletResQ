import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:walletresq/core/theme/app_theme.dart';
import 'package:walletresq/features/authentication/presentation/email_verification_screen.dart';

Future<void> pumpVerification(
  WidgetTester tester, {
  String email = 'slindile@example.com',
  ThemeData? theme,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? AppTheme.light,
      home: EmailVerificationScreen(email: email),
    ),
  );
}

void main() {
  testWidgets('renders verification content and the supplied email', (
    tester,
  ) async {
    await pumpVerification(tester);

    expect(find.text('Verify your email address'), findsOneWidget);
    expect(find.text('slindile@example.com'), findsOneWidget);
    expect(find.text('ENTER YOUR 6-DIGIT CODE'), findsOneWidget);
    expect(find.text('Verify email'), findsOneWidget);
    expect(find.text('Resend code'), findsOneWidget);
    expect(
      find.textContaining('Email delivery is not connected yet'),
      findsOneWidget,
    );
  });

  testWidgets('verification remains disabled until six digits are entered', (
    tester,
  ) async {
    await pumpVerification(tester);

    final verifyButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Verify email'),
    );
    expect(verifyButton.onPressed, isNull);

    await tester.ensureVisible(find.text('Resend code'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Resend code'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('No code has been sent'),
      findsOneWidget,
    );
  });

  testWidgets('six-digit entry enables verify but never fakes success', (
    tester,
  ) async {
    await pumpVerification(tester);

    await tester.tap(find.byKey(const Key('emailVerification_codeField')));
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pump();

    final verifyButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Verify email'),
    );
    expect(verifyButton.onPressed, isNotNull);

    await tester.ensureVisible(find.text('Verify email'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Verify email'));
    await tester.pumpAndSettle();

    expect(find.textContaining('No code has been sent'), findsOneWidget);
    expect(find.text('Email verified'), findsNothing);
  });

  testWidgets('missing email disables verification and resend', (tester) async {
    await pumpVerification(tester, email: '');

    expect(
      find.textContaining('No email address was provided'),
      findsOneWidget,
    );

    final verifyButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Verify email'),
    );
    expect(verifyButton.onPressed, isNull);

    final resendButton = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Resend code'),
    );
    expect(resendButton.onPressed, isNull);
  });

  testWidgets('renders using the dark WalletResQ theme', (tester) async {
    await pumpVerification(tester, theme: AppTheme.dark);

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(
      scaffold.backgroundColor ?? AppTheme.dark.scaffoldBackgroundColor,
      AppTheme.dark.scaffoldBackgroundColor,
    );
    expect(find.text('Verify your email address'), findsOneWidget);
  });
}
