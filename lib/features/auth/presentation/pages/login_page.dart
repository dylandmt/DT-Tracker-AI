import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_constants.dart';
import '../../../../core/onboarding/onboarding_controller.dart';
import '../../../../core/security/tracker_security_service.dart';
import '../../../../core/security/biometric_login.dart';
import '../../../../core/security/biometric_access.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/validators.dart';
import '../../../../injection_container.dart';
import '../../utils/permission_gate.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_text_field.dart';

/// Login page for email/password authentication
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  BiometricMethod? _biometricMethod;
  bool _signingIn = false;

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    if (!await sl<BiometricLogin>().available()) return;
    final method = await sl<BiometricAccess>().method();
    if (!mounted ||
        method == BiometricMethod.unavailable ||
        method == BiometricMethod.notEnrolled) {
      return;
    }
    setState(() => _biometricMethod = method);
  }

  Future<void> _biometricSignIn() async {
    if (_signingIn || context.read<AuthBloc>().state.isLoading) return;
    FocusScope.of(context).unfocus();
    setState(() => _signingIn = true);
    try {
      final ok = await sl<BiometricLogin>().signIn(context.l10n.bioLoginReason);
      if (!mounted) return;
      if (ok) {
        context.go(RouteConstants.splash);
      } else {
        context.showErrorSnackBar(context.l10n.bioLoginFailed);
      }
    } on CredentialRevoked {
      if (!mounted) return;
      setState(() => _biometricMethod = null);
      context.showErrorSnackBar(context.l10n.bioLoginRevoked);
    } catch (_) {
      if (mounted) context.showErrorSnackBar(context.l10n.bioLoginFailed);
    } finally {
      if (mounted) setState(() => _signingIn = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _onLogin() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthBloc>().add(
        SignInRequested(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        ),
      );
    }
  }

  void _onGoogleLogin() {
    context.read<AuthBloc>().add(const GoogleSignInRequested());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) async {
        if (state.isAuthenticated) {
          final user = state.user!;
          if (!sl<OnboardingController>().hasCompletedGeneral(user.id)) {
            context.go('${RouteConstants.onboarding}?userId=${user.id}');
            return;
          }
          try {
            final target = await resolvePostAuthRoute(
              sl<TrackerSecurityService>(),
            );
            if (context.mounted) context.go(target);
          } catch (_) {
            // Setup allows retrying the PIN lookup without granting permissions.
            if (context.mounted) context.go(RouteConstants.setup);
          }
        } else if (state.hasError && state.errorMessage != null) {
          context.showErrorSnackBar(state.errorMessage!);
          context.read<AuthBloc>().add(ClearAuthError());
        }
      },
      builder: (context, state) {
        return PopScope(
          canPop: !_signingIn,
          child: AbsorbPointer(
            absorbing: _signingIn,
            child: Scaffold(
              body: SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AuthHeader(
                            title: context.l10n.welcomeBack,
                            subtitle: context.l10n.signInToContinueTracking,
                          ),
                          EmailTextField(
                            controller: _emailController,
                            focusNode: _emailFocusNode,
                            validator: Validators.validateEmail,
                            enabled: !state.isLoading,
                            onFieldSubmitted: (_) {
                              _passwordFocusNode.requestFocus();
                            },
                          ),
                          const SizedBox(height: 16),
                          PasswordTextField(
                            controller: _passwordController,
                            focusNode: _passwordFocusNode,
                            validator: (value) => Validators.validateRequired(
                              value,
                              context.l10n.password,
                            ),
                            enabled: !state.isLoading,
                            onFieldSubmitted: (_) => _onLogin(),
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: AuthTextButton(
                              text: context.l10n.forgotPassword,
                              onPressed: () {
                                context.push(RouteConstants.forgotPassword);
                              },
                            ),
                          ),
                          const SizedBox(height: 24),
                          AuthButton(
                            text: context.l10n.signIn,
                            onPressed: _onLogin,
                            isLoading: state.isLoading,
                          ),
                          if (_biometricMethod != null) ...[
                            const SizedBox(height: 12),
                            AuthButton(
                              text: switch (_biometricMethod) {
                                BiometricMethod.faceId =>
                                  context.l10n.bioLoginFaceId,
                                BiometricMethod.touchId =>
                                  context.l10n.bioLoginTouchId,
                                BiometricMethod.fingerprint =>
                                  context.l10n.bioLoginFinger,
                                _ => context.l10n.bioLogin,
                              },
                              icon:
                                  _biometricMethod == BiometricMethod.faceId ||
                                      _biometricMethod == BiometricMethod.face
                                  ? Icons.face_outlined
                                  : Icons.fingerprint,
                              isOutlined: true,
                              isLoading: _signingIn,
                              onPressed: state.isLoading
                                  ? null
                                  : _biometricSignIn,
                            ),
                          ],
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: Divider(
                                  color: Theme.of(context).dividerColor,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: Text(context.l10n.or),
                              ),
                              Expanded(
                                child: Divider(
                                  color: Theme.of(context).dividerColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: state.isLoading ? null : _onGoogleLogin,
                            icon: SvgPicture.asset(
                              'assets/icons/google.svg',
                              width: 20,
                              height: 20,
                            ),
                            label: Text(context.l10n.continueWithGoogle),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                            ),
                          ),
                          const SizedBox(height: 24),
                          AuthLinkButton(
                            prefixText: context.l10n.dontHaveAccount,
                            linkText: context.l10n.signUp,
                            onPressed: () {
                              context.push(RouteConstants.register);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
