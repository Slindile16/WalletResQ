/// Outcome returned by [AuthRepository.createAccount].
sealed class RegistrationResult {
  const RegistrationResult();
}

/// Returned when all client-side validation passed, but backend registration
/// is not yet connected (Phase 4).
class RegistrationBackendUnavailable extends RegistrationResult {
  const RegistrationBackendUnavailable(this.message);

  final String message;
}

/// Returned when a real backend creates the account and expects verification.
class RegistrationVerificationRequired extends RegistrationResult {
  const RegistrationVerificationRequired({required this.email});

  final String email;
}

/// Contract for authentication operations.
abstract interface class AuthRepository {
  Future<RegistrationResult> createAccount({
    required String fullName,
    required String email,
    required String password,
    required bool acceptedTerms,
  });
}

/// Default Phase 2 implementation until Supabase Auth is wired in Phase 4.
///
/// Never pretends an account was created without a working backend.
class UnconfiguredAuthRepository implements AuthRepository {
  const UnconfiguredAuthRepository();

  @override
  Future<RegistrationResult> createAccount({
    required String fullName,
    required String email,
    required String password,
    required bool acceptedTerms,
  }) async {
    return const RegistrationBackendUnavailable(
      'Account registration will be connected when Supabase authentication is set up in Phase 4.',
    );
  }
}
