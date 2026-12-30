import 'package:appwrite/appwrite.dart';
import 'package:flutter/foundation.dart';

import '../domain/auth_repository.dart';

class AppwriteAuthRepository implements AuthRepository {
  AppwriteAuthRepository(this._account);

  final Account _account;

  @override
  Future<RegistrationResult> createAccount({
    required String fullName,
    required String email,
    required String password,
    required bool acceptedTerms,
  }) async {
    final normalizedEmail = email.trim();
    try {
      final user = await _account.create(
        userId: ID.unique(),
        email: normalizedEmail,
        password: password,
        name: fullName.trim(),
      );
      await _account.createEmailPasswordSession(
        email: normalizedEmail,
        password: password,
      );
      try {
        final token = await _account.createEmailVerificationOTP();
        return RegistrationVerificationRequired(
          email: normalizedEmail,
          userId: token.userId,
          codeSent: true,
        );
      } on AppwriteException {
        // The account and session exist. Let the user retry OTP delivery.
        return RegistrationVerificationRequired(
          email: normalizedEmail,
          userId: user.$id,
          codeSent: false,
          message: 'Your account was created, but we could not send the code. Please try Resend code.',
        );
      }
    } on AppwriteException catch (error) {
      return RegistrationBackendUnavailable(_registrationError(error));
    }
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _account.createEmailPasswordSession(
        email: email.trim(),
        password: password,
      );
      final user = await _account.get();
      if (!user.emailVerification) {
        await _account.deleteSession(sessionId: 'current');
        throw const AuthException(
          'Please verify your email address before signing in.',
        );
      }
    } on AppwriteException catch (error) {
      debugPrint(
        'WalletResQ sign-in Appwrite error: '
        'type=${error.type}, code=${error.code}, message=${error.message}',
      );
      switch (error.type) {
        case 'user_invalid_credentials':
        case 'user_unauthorized':
          throw const AuthException('The email or password is incorrect.');
        case 'user_not_found':
          throw const AuthException('No account was found for this email.');
        case 'general_rate_limit_exceeded':
          throw const AuthException(
            'Too many attempts. Please wait and try again.',
          );
        default:
          throw const AuthException(
            'We could not sign you in. Please try again.',
          );
      }
    }
  }

  @override
  Future<void> verifyEmail({
    required String userId,
    required String code,
  }) async {
    await _account.updateEmailVerificationOTP(
      userId: userId,
      secret: code.trim(),
    );
  }

  @override
  Future<void> resendVerificationCode() async {
    await _account.createEmailVerificationOTP();
  }

  String _registrationError(AppwriteException error) {
    switch (error.type) {
      case 'user_already_exists':
        return 'An account with this email already exists. Please sign in instead.';
      case 'user_invalid_email':
        return 'Please enter a valid email address.';
      case 'user_password_too_weak':
        return 'Please choose a stronger password.';
      case 'general_rate_limit_exceeded':
        return 'Too many attempts. Please wait a moment and try again.';
      default:
        return 'We could not create your account right now. Please try again.';
    }
  }
}
