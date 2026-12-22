import 'package:dt_tracker_ai/core/errors/exceptions.dart';
import 'package:dt_tracker_ai/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:dt_tracker_ai/core/errors/failures.dart';
import 'package:flutter_test/flutter_test.dart';

class _Auth extends Fake implements FirebaseAuth {
  final events = <String>[];
  @override
  String? tenantId = 'dev';

  @override
  Future<void> initializeRecaptchaConfig() async {
    events.add('prepare');
  }

  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    events.add('register');
    throw FirebaseAuthException(code: 'too-many-requests');
  }

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    events.add('login');
    throw FirebaseAuthException(code: 'invalid-credential');
  }

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
    ActionCodeSettings? actionCodeSettings,
  }) async {
    events.add('reset');
  }
}

void main() {
  test(
    'prepare verification before password requests and on tenant change',
    () async {
      final auth = _Auth();
      final source = AuthRemoteDataSourceImpl(
        firebaseAuth: auth,
        googleSignIn: GoogleSignIn.instance,
      );
      const email = 'test@example.invalid';
      await expectLater(
        source.signUpWithEmail(email: email, password: 'unused'),
        throwsA(isA<AuthException>()),
      );
      await expectLater(
        source.signInWithEmail(email: email, password: 'unused'),
        throwsA(isA<AuthException>()),
      );
      auth.tenantId = 'staging';
      await source.sendPasswordReset(email: email);
      expect(auth.events, ['prepare', 'register', 'login', 'prepare', 'reset']);
    },
  );

  test('login errors keep account state private', () {
    for (final code in ['wrong-password', 'user-disabled', 'user-not-found']) {
      expect(
        AuthFailure.fromCode(code),
        AuthFailure.fromCode('invalid-credential'),
      );
    }
    expect(
      AuthFailure.fromCode('email-already-in-use').message,
      isNot(contains('exists')),
    );
  });

  test('rate and verification errors are actionable and hide SDK details', () {
    expect(
      AuthFailure.fromCode('too-many-requests').message,
      contains('later'),
    );
    expect(
      AuthFailure.fromCode('invalid-recaptcha-token').message,
      contains('verify'),
    );
    expect(
      AuthFailure.fromCode('internal-details').message,
      isNot(contains('internal-details')),
    );
  });
}
