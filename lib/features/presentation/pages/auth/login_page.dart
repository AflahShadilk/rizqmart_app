import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/auth/google/google.state.dart';
import 'package:rizqmart/features/presentation/bloc/auth/google/google_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/auth/google/google_event.dart';
import 'package:rizqmart/features/presentation/bloc/auth/signIn/signin_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/auth/signIn/signin_event.dart';
import 'package:rizqmart/features/presentation/bloc/auth/signIn/signin_state.dart';
import 'package:rizqmart/features/presentation/pages/auth/widgets/auth_page_layout.dart';
import 'package:rizqmart/features/presentation/pages/validators/email_validator.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/routes/auth_navigation.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/google_sign_button.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/reusable_main_button.dart';
import 'package:rizqmart/features/presentation/widgets/common/auth_text_field.dart';

class LoginPage extends StatefulWidget {
  final Future<void> Function()? onAuthenticated;
  const LoginPage({super.key, this.onAuthenticated});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _submitting = false;
  bool _navigated = false;
  String? _message;
  bool _isError = false;

  bool get _busy =>
      _submitting ||
      context.read<SigninBloc>().state is SignInLoadingState ||
      context.read<GooogleAuthBloc>().state is GooogleAuthLoading;

  void _submit({bool google = false}) {
    if (_busy || _navigated) return;
    if (!google && !(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _submitting = true;
      _message = null;
    });
    if (google) {
      context.read<GooogleAuthBloc>().add(SignInWithGoogleEvent());
    } else {
      context.read<SigninBloc>().add(SignInSubmittedEvent(
          emailId: _email.text.trim(), password: _password.text));
    }
  }

  void _signedIn() {
    if (_navigated) return;
    _navigated = true;
    TextInput.finishAutofillContext();
    _password.clear();
    finishSignIn(context, onReady: widget.onAuthenticated);
  }

  void _failed(String message, {bool isError = true}) {
    setState(() {
      _submitting = false;
      _message = message;
      _isError = isError;
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
        listeners: [
          BlocListener<SigninBloc, SignInState>(
            listener: (context, state) {
              if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
              if (state is SignInSuccessState) _signedIn();
              if (state is SignInFailureState) _failed(state.error);
            },
          ),
          BlocListener<GooogleAuthBloc, GooogleAuthState>(
            listener: (context, state) {
              if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
              if (state is GooogleAuthSuccess) _signedIn();
              if (state is GooogleAuthFailure) {
                final cancelled =
                    state.message.toLowerCase().contains('cancel');
                _failed(
                    cancelled
                        ? 'Google sign-in was cancelled. You can try again.'
                        : state.message,
                    isError: !cancelled);
              }
            },
          ),
        ],
        child: BlocBuilder<SigninBloc, SignInState>(
            builder: (context, state) =>
                BlocBuilder<GooogleAuthBloc, GooogleAuthState>(
                    builder: (context, googleState) {
                  final busy = _busy;
                  return PopScope(
                      canPop: !busy,
                      child: AuthPageLayout(
                        title: 'Welcome back',
                        subtitle: 'Sign in to pick up where you left off.',
                        child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (_message != null)
                                  AuthStatusMessage(
                                      message: _message!, isError: _isError),
                                TextFormFLogin(
                                    controller: _email,
                                    label: 'Email',
                                    hint: 'you@example.com',
                                    validator: emailValidator,
                                    enabled: !busy,
                                    keyboardType: TextInputType.emailAddress,
                                    autofillHints: const [
                                      AutofillHints.username
                                    ],
                                    textInputAction: TextInputAction.next),
                                const SizedBox(height: 16),
                                TextFormFLogin(
                                    controller: _password,
                                    label: 'Password',
                                    validator: (value) =>
                                        value == null || value.isEmpty
                                            ? 'Password is required'
                                            : null,
                                    enabled: !busy,
                                    obscureText: true,
                                    autofillHints: const [
                                      AutofillHints.password
                                    ],
                                    textInputAction: TextInputAction.done,
                                    onFieldSubmitted: (_) => _submit()),
                                Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                        onPressed: busy
                                            ? null
                                            : () => Navigator.pushNamed(
                                                context, AppRoutes.forgot),
                                        child: const Text('Forgot password?'))),
                                const SizedBox(height: 8),
                                MainButton(
                                    label: 'Sign in',
                                    onPress: busy ? null : _submit,
                                    isLoading: state is SignInLoadingState ||
                                        (_submitting &&
                                            googleState
                                                is! GooogleAuthLoading)),
                                const SizedBox(height: 16),
                                Row(children: [
                                  const Expanded(child: Divider()),
                                  Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16),
                                      child: Text('or',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium)),
                                  const Expanded(child: Divider()),
                                ]),
                                const SizedBox(height: 16),
                                GoogleSignInButton(
                                    onPressed: busy
                                        ? null
                                        : () => _submit(google: true),
                                    isLoading:
                                        googleState is GooogleAuthLoading),
                                const SizedBox(height: 16),
                                TextButton(
                                    onPressed: busy
                                        ? null
                                        : () => Navigator.pushNamed(
                                            context, AppRoutes.signUp),
                                    child: const Text(
                                        'New to Rizq Mart? Create an account')),
                              ],
                            )),
                      ));
                })),
      );
}
