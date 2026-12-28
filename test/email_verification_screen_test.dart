import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:walletresq/core/theme/app_theme.dart';
import 'package:walletresq/features/authentication/application/create_account_controller.dart';
import 'package:walletresq/features/authentication/domain/auth_repository.dart';
import 'package:walletresq/features/authentication/presentation/email_verification_screen.dart';

class FakeAuthRepository implements AuthRepository {
  bool shouldFailVerification = false;
  bool shouldFailResend = false;

  int verificationCalls = 0;
  int resendCalls = 0;

  String? verifiedUserId;
  String? verifiedCode;

  @override
  Future<RegistrationResult> createAccount({
    required String fullName,
    required String email,
    required String password,
    required bool acceptedTerms,
  }) async {
    return const RegistrationBackendUnavailable('Not used in this test.');
  }

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> verifyEmail({
    required String userId,
    required String code,
  }) async {
    verificationCalls++;
    verifiedUserId = userId;
    verifiedCode = code;

    if (shouldFailVerification) {
      throw StateError('Invalid verification token');
    }
  }

  @override
  Future<void> resendVerificationCode() async {
    resendCalls++;

    if (shouldFailResend) {
      throw StateError('Unable to resend verification code');
    }
  }
}

Future<void> pumpVerification(
  WidgetTester tester, {
  String email = 'slindile@example.com',
  String userId = 'test-user-123',
  bool codeSent = false,
  String? initialMessage,
  ThemeData? theme,
  FakeAuthRepository? repository,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          repository ?? FakeAuthRepository(),
        ),
      ],
      child: MaterialApp(
        theme: theme ?? AppTheme.light,
        home: EmailVerificationScreen(
          email: email,
          userId: userId,
          codeSent: codeSent,
          initialMessage: initialMessage,
        ),
      ),
    ),
  );
}

void main() {
  group('EmailVerificationScreen', () {
    testWidgets('renders verification content and supplied email', (
      tester,
    ) async {
      await pumpVerification(tester, codeSent: true);

      expect(find.text('Verify your email address'), findsOneWidget);
      expect(find.text('slindile@example.com'), findsOneWidget);
      expect(find.text('ENTER YOUR 6-DIGIT CODE'), findsOneWidget);
      expect(find.text('Verify email'), findsOneWidget);
      expect(find.text('Resend code'), findsOneWidget);
      expect(
        find.text('A verification code has been sent to your email.'),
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
    });

    testWidgets('six-digit entry enables verification', (tester) async {
      await pumpVerification(tester);

      await tester.enterText(
        find.byKey(const Key('emailVerification_codeField')),
        '123456',
      );
      await tester.pump();

      final verifyButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Verify email'),
      );
      expect(verifyButton.onPressed, isNotNull);
    });

    testWidgets(
      'successful verification only reports success after repository confirmation',
      (tester) async {
        final repository = FakeAuthRepository();

        await pumpVerification(tester, repository: repository);

        await tester.enterText(
          find.byKey(const Key('emailVerification_codeField')),
          '123456',
        );
        await tester.pump();

        await tester.ensureVisible(find.text('Verify email'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Verify email'));
        await tester.pumpAndSettle();

        expect(repository.verificationCalls, 1);
        expect(repository.verifiedUserId, 'test-user-123');
        expect(repository.verifiedCode, '123456');
        expect(
          find.text('Your email address has been verified.'),
          findsOneWidget,
        );
        expect(find.text('Email verified'), findsOneWidget);
        expect(find.text('Continue to sign in'), findsOneWidget);
      },
    );

    testWidgets(
      'failed verification displays an error and never reports success',
      (tester) async {
        final repository = FakeAuthRepository()..shouldFailVerification = true;

        await pumpVerification(tester, repository: repository);

        await tester.enterText(
          find.byKey(const Key('emailVerification_codeField')),
          '123456',
        );
        await tester.pump();

        await tester.ensureVisible(find.text('Verify email'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Verify email'));
        await tester.pumpAndSettle();

        expect(repository.verificationCalls, 1);
        expect(
          find.text(
            'That code is invalid or has expired. Please check it or request a new code.',
          ),
          findsOneWidget,
        );
        expect(find.text('Email verified'), findsNothing);
        expect(find.text('Continue to sign in'), findsNothing);
      },
    );

    testWidgets('resend requests a new verification code', (tester) async {
      final repository = FakeAuthRepository();

      await pumpVerification(tester, repository: repository);

      await tester.ensureVisible(find.text('Resend code'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Resend code'));
      await tester.pumpAndSettle();

      expect(repository.resendCalls, 1);
      expect(
        find.text('A new verification code has been sent.'),
        findsOneWidget,
      );
    });

    testWidgets('failed resend displays an error', (tester) async {
      final repository = FakeAuthRepository()..shouldFailResend = true;

      await pumpVerification(tester, repository: repository);

      await tester.ensureVisible(find.text('Resend code'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Resend code'));
      await tester.pumpAndSettle();

      expect(repository.resendCalls, 1);
      expect(
        find.text('We could not complete that request. Please try again.'),
        findsOneWidget,
      );
    });

    testWidgets('missing email disables verification and resend', (
      tester,
    ) async {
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

    testWidgets('missing user ID disables verification and resend', (
      tester,
    ) async {
      await pumpVerification(tester, userId: '');

      await tester.enterText(
        find.byKey(const Key('emailVerification_codeField')),
        '123456',
      );
      await tester.pump();

      final verifyButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Verify email'),
      );
      final resendButton = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Resend code'),
      );

      expect(verifyButton.onPressed, isNull);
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
  });
}
