import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/auth/forgot/forgot_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/auth/forgot/forgot_event.dart';
import 'package:rizqmart/features/presentation/bloc/auth/forgot/forgot_state.dart';
import 'package:rizqmart/features/presentation/pages/auth/widgets/auth_page_layout.dart';
import 'package:rizqmart/features/presentation/pages/validators/email_validator.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';
import 'package:rizqmart/features/presentation/routes/auth_navigation.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/reusable_main_button.dart';
import 'package:rizqmart/features/presentation/widgets/common/auth_text_field.dart';

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});
  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _submitting = false;
  bool _sent = false;
  String? _error;
  bool get _busy =>
      _submitting || context.read<ForgotBloc>().state is ForgotLoading;

  void _submit() {
    if (_busy || _sent || !(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _submitting = true;
      _error = null;
    });
    context.read<ForgotBloc>().add(ForgotSubmitted(_email.text.trim()));
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<ForgotBloc, ForgotState>(
        listener: (context, state) {
          if (state is ForgotFailure) {
            setState(() {
              _submitting = false;
              _error = state.error;
            });
          }
          if (state is ForgotSuccess) {
            setState(() {
              _submitting = false;
              _sent = true;
            });
          }
        },
        builder: (context, state) {
          final busy = _busy;
          return PopScope(
              canPop: !busy,
              child: AuthPageLayout(
                title: _sent ? 'Check your inbox' : 'Reset your password',
                subtitle: _sent
                    ? 'Look for your password reset email.'
                    : 'We will help you get back to your account.',
                showBack: true,
                onBack: busy ? null : () => returnToSignIn(context),
                child: _sent
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                            const AuthStatusMessage(
                                message:
                                    'If an account exists for this email, a password reset link has been sent.'),
                            MainButton(
                                label: 'Back to sign in',
                                onPress: () =>
                                    AppNavigation.showSignIn(context)),
                            TextButton(
                                onPressed: () => setState(() {
                                      _sent = false;
                                      _email.clear();
                                    }),
                                child: const Text('Use another email')),
                          ])
                    : Form(
                        key: _formKey,
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (_error != null)
                                AuthStatusMessage(
                                    message: _error!, isError: true),
                              TextFormFLogin(
                                  controller: _email,
                                  label: 'Email',
                                  hint: 'you@example.com',
                                  validator: emailValidator,
                                  enabled: !busy,
                                  keyboardType: TextInputType.emailAddress,
                                  autofillHints: const [AutofillHints.email],
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => _submit()),
                              const SizedBox(height: 24),
                              MainButton(
                                  label: 'Send reset link',
                                  onPress: busy ? null : _submit,
                                  isLoading: busy),
                              const SizedBox(height: 16),
                              TextButton(
                                  onPressed: busy
                                      ? null
                                      : () => returnToSignIn(context),
                                  child: const Text('Back to sign in')),
                            ])),
              ));
        },
      );
}
