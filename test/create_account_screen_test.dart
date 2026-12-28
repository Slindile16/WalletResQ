import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:walletresq/app/walletresq_app.dart';
import 'package:walletresq/core/theme/app_colors.dart';
import 'package:walletresq/core/theme/app_theme.dart';
import 'package:walletresq/core/theme/theme_mode_provider.dart';
import 'package:walletresq/core/routing/app_router.dart';
import 'package:walletresq/features/authentication/application/create_account_controller.dart';
import 'package:walletresq/features/authentication/domain/auth_repository.dart';
import 'package:walletresq/features/authentication/presentation/create_account_screen.dart';
import 'package:walletresq/shared/widgets/route_placeholder_screen.dart';

class _SpyAuthRepository implements AuthRepository {
  _SpyAuthRepository(this._completer);

  final Completer<RegistrationResult> _completer;
  int callCount = 0;

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> verifyEmail({
    required String userId,
    required String code,
  }) async {}

  @override
  Future<void> resendVerificationCode() async {}

  @override
  Future<RegistrationResult> createAccount({
    required String fullName,
    required String email,
    required String password,
    required bool acceptedTerms,
  }) {
    callCount++;
    return _completer.future;
  }
}

class _LightThemeModeNotifier extends ThemeModeNotifier {
  @override
  ThemeMode build() => ThemeMode.light;
}

Future<void> _pumpCreateAccount(
  WidgetTester tester, {
  AuthRepository? repository,
  ThemeData? theme,
}) async {
  final router = GoRouter(
    initialLocation: AppRoutes.createAccount,
    routes: [
      GoRoute(
        path: AppRoutes.createAccount,
        builder: (context, state) => const CreateAccountScreen(),
      ),
      GoRoute(
        path: AppRoutes.terms,
        builder: (context, state) => const RoutePlaceholderScreen(
          title: 'Terms of Service',
          message: 'WalletResQ Terms of Service will be published here.',
        ),
      ),
      GoRoute(
        path: AppRoutes.privacy,
        builder: (context, state) => const RoutePlaceholderScreen(
          title: 'Privacy Policy',
          message: 'WalletResQ Privacy Policy will be published here.',
        ),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (repository != null)
          authRepositoryProvider.overrideWithValue(repository),
      ],
      child: MaterialApp.router(
        theme: theme ?? AppTheme.light,
        routerConfig: router,
      ),
    ),
  );
  await tester.pump();
}

FilledButton _submitButton(WidgetTester tester) => tester.widget<FilledButton>(
  find.byKey(const Key('createAccount_submitButton')),
);

Future<void> _fillValidForm(
  WidgetTester tester, {
  String fullName = 'Slindile Mthimunye',
  String email = 'slindile@example.com',
  String password = 'walletresq1!',
  String? confirmPassword,
  bool acceptTerms = true,
}) async {
  await tester.enterText(
    find.byKey(const Key('createAccount_fullNameField')),
    fullName,
  );
  await tester.enterText(
    find.byKey(const Key('createAccount_emailField')),
    email,
  );
  await tester.enterText(
    find.byKey(const Key('createAccount_passwordField')),
    password,
  );
  await tester.enterText(
    find.byKey(const Key('createAccount_confirmPasswordField')),
    confirmPassword ?? password,
  );
  if (acceptTerms) {
    await tester.ensureVisible(
      find.byKey(const Key('createAccount_termsCheckbox')),
    );
    await tester.tap(find.byKey(const Key('createAccount_termsCheckbox')));
  }
  await tester.pump();
}

void main() {
  testWidgets(
    'Create Account button starts disabled and empty fields cannot proceed',
    (tester) async {
      await _pumpCreateAccount(tester);

      expect(_submitButton(tester).onPressed, isNull);
      expect(find.text('Not set'), findsNothing);
      expect(find.text('Enter a password'), findsOneWidget);
    },
  );

  testWidgets('Invalid email prevents proceeding', (tester) async {
    await _pumpCreateAccount(tester);

    await _fillValidForm(tester, email: 'not-an-email');

    expect(_submitButton(tester).onPressed, isNull);
    expect(find.text('Please enter a valid email address.'), findsOneWidget);
  });

  testWidgets('Password shorter than 12 characters prevents proceeding', (
    tester,
  ) async {
    await _pumpCreateAccount(tester);

    await _fillValidForm(tester, password: 'short1!pass');

    expect(_submitButton(tester).onPressed, isNull);
    expect(
      find.text('Password must be at least 12 characters.'),
      findsOneWidget,
    );
  });

  testWidgets('Password without a digit prevents proceeding', (tester) async {
    await _pumpCreateAccount(tester);

    await _fillValidForm(tester, password: 'walletresq!!');

    expect(_submitButton(tester).onPressed, isNull);
    expect(
      find.text('Password must include at least one digit (0–9).'),
      findsOneWidget,
    );
  });

  testWidgets('Password without a special character prevents proceeding', (
    tester,
  ) async {
    await _pumpCreateAccount(tester);

    await _fillValidForm(tester, password: 'walletresq12');

    expect(_submitButton(tester).onPressed, isNull);
    expect(
      find.text('Password must include at least one special character.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'Password satisfying all 3 requirements is accepted without uppercase requirement',
    (tester) async {
      await _pumpCreateAccount(tester);

      // Lowercase-only + digit + special char + 12 chars must be Strong.
      await _fillValidForm(tester, password: 'walletresq1!');

      expect(find.text('Strong'), findsOneWidget);
      expect(_submitButton(tester).onPressed, isNotNull);
    },
  );

  testWidgets('Mismatched passwords prevent proceeding', (tester) async {
    await _pumpCreateAccount(tester);

    await _fillValidForm(
      tester,
      password: 'walletresq1!',
      confirmPassword: 'walletresq2!',
    );

    expect(_submitButton(tester).onPressed, isNull);
    expect(find.text('Passwords do not match.'), findsOneWidget);
  });

  testWidgets('Unaccepted terms prevent proceeding', (tester) async {
    await _pumpCreateAccount(tester);

    await _fillValidForm(tester, acceptTerms: false);

    expect(_submitButton(tester).onPressed, isNull);
  });

  testWidgets('Submission handler revalidates inputs directly', (tester) async {
    final completer = Completer<RegistrationResult>();
    final spy = _SpyAuthRepository(completer);
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(spy)],
    );
    addTearDown(container.dispose);

    await container
        .read(createAccountControllerProvider.notifier)
        .submit(
          fullName: 'Slindile',
          email: 'invalid-email',
          password: 'short',
          confirmPassword: 'short',
          acceptedTerms: false,
        );

    expect(spy.callCount, 0);
    expect(
      container.read(createAccountControllerProvider).feedbackMessage,
      isNotNull,
    );
  });

  testWidgets(
    'Shows loading state during submission and prevents duplicate submissions',
    (tester) async {
      final completer = Completer<RegistrationResult>();
      final spy = _SpyAuthRepository(completer);

      await _pumpCreateAccount(tester, repository: spy);
      await _fillValidForm(tester);

      await tester.ensureVisible(
        find.byKey(const Key('createAccount_submitButton')),
      );
      await tester.tap(find.byKey(const Key('createAccount_submitButton')));
      await tester.pump();

      expect(spy.callCount, 1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(_submitButton(tester).onPressed, isNull);

      // Second tap while loading must not trigger a duplicate call.
      await tester.tap(
        find.byKey(const Key('createAccount_submitButton')),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(spy.callCount, 1);

      completer.complete(
        const RegistrationBackendUnavailable('Backend not connected yet.'),
      );
      await tester.pump();

      expect(find.text('Backend not connected yet.'), findsOneWidget);
      expect(_submitButton(tester).onPressed, isNotNull);
    },
  );

  testWidgets('Password visibility toggles work for both password fields', (
    tester,
  ) async {
    await _pumpCreateAccount(tester);

    EditableText passwordEditable() => tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('createAccount_passwordField')),
        matching: find.byType(EditableText),
      ),
    );

    EditableText confirmEditable() => tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('createAccount_confirmPasswordField')),
        matching: find.byType(EditableText),
      ),
    );

    expect(passwordEditable().obscureText, isTrue);
    expect(confirmEditable().obscureText, isTrue);

    await tester.tap(find.byKey(const Key('createAccount_passwordVisibility')));
    await tester.pump();
    expect(passwordEditable().obscureText, isFalse);

    await tester.ensureVisible(
      find.byKey(const Key('createAccount_confirmPasswordVisibility')),
    );
    await tester.tap(
      find.byKey(const Key('createAccount_confirmPasswordVisibility')),
    );
    await tester.pump();
    expect(confirmEditable().obscureText, isFalse);
  });

  testWidgets(
    'Preserves entered form data when navigating to Terms of Service and returning',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            themeModeProvider.overrideWith(_LightThemeModeNotifier.new),
          ],
          child: const WalletResQApp(),
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.text('Get started'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.text('Skip'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.text('Get started'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(CreateAccountScreen), findsOneWidget);

      await _fillValidForm(
        tester,
        fullName: 'Slindile Mthimunye',
        email: 'slindile@example.com',
        password: 'walletresq1!',
      );

      // Find the consent RichText and tap the exact Terms of Service span.
      // Flutter's text finder matches the complete RichText rather than each
      // individual TextSpan, so calculate the link's actual rendered bounds.
      final consentText = find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains('Terms of Service'),
      );
      expect(consentText, findsOneWidget);
      await tester.ensureVisible(consentText);

      final paragraph = tester.renderObject<RenderParagraph>(consentText);
      final plainText = paragraph.text.toPlainText();
      final termsStart = plainText.indexOf('Terms of Service');
      final termsEnd = termsStart + 'Terms of Service'.length;
      final linkBoxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: termsStart, extentOffset: termsEnd),
      );
      expect(linkBoxes, isNotEmpty);

      final linkRect = linkBoxes.first.toRect();
      final linkPosition = paragraph.localToGlobal(linkRect.center);
      await tester.tapAt(linkPosition);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Terms of Service'), findsWidgets);

      // The underlying Create Account route also has a Back tooltip.
      // Tap the Back control belonging specifically to the Terms page AppBar.
      final termsAppBar = find.byType(AppBar).last;
      await tester.tap(
        find.descendant(of: termsAppBar, matching: find.byTooltip('Back')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.byType(CreateAccountScreen), findsOneWidget);
      expect(find.text('Slindile Mthimunye'), findsOneWidget);
      expect(find.text('slindile@example.com'), findsOneWidget);
    },
  );

  testWidgets('CreateAccountScreen renders properly in light and dark themes', (
    tester,
  ) async {
    await _pumpCreateAccount(tester, theme: AppTheme.light);
    final lightScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(
      lightScaffold.backgroundColor ?? AppTheme.light.scaffoldBackgroundColor,
      AppColors.softCream,
    );

    await _pumpCreateAccount(tester, theme: AppTheme.dark);
    final darkScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(
      darkScaffold.backgroundColor ?? AppTheme.dark.scaffoldBackgroundColor,
      AppColors.deepEmerald,
    );
  });
}
