import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/auth/signUp/signup_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/auth/signUp/signup_event.dart';
import 'package:rizqmart/features/presentation/bloc/auth/signUp/signup_state.dart';
import 'package:rizqmart/features/presentation/pages/auth/widgets/auth_page_layout.dart';
import 'package:rizqmart/features/presentation/pages/validators/email_validator.dart';
import 'package:rizqmart/features/presentation/pages/validators/name_validator.dart';
import 'package:rizqmart/features/presentation/pages/validators/password_validator.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';
import 'package:rizqmart/features/presentation/routes/auth_navigation.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/reusable_main_button.dart';
import 'package:rizqmart/features/presentation/widgets/common/auth_text_field.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});
  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _submitting = false;
  bool _complete = false;
  String? _error;
  bool get _busy =>
      _submitting || context.read<SignupBloc>().state is SignUploading;

  void _submit() {
    if (_busy || _complete || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _submitting = true;
      _error = null;
    });
    context.read<SignupBloc>().add(SignupSubmitted(
        name: _name.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
        conformPass: _confirmation.text));
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<SignupBloc, SignUpState>(
        listener: (context, state) {
          if (state is SignupFailure) {
            setState(() {
              _submitting = false;
              _error = state.message;
            });
          }
          if (state is SignUpSuccess) {
            TextInput.finishAutofillContext();
            _password.clear();
            _confirmation.clear();
            setState(() {
              _submitting = false;
              _complete = true;
            });
          }
        },
        builder: (context, state) {
          final busy = _busy;
          return PopScope(
              canPop: !busy,
              child: AuthPageLayout(
                title: _complete ? 'Account created' : 'Create your account',
                subtitle: _complete
                    ? 'You are ready to start shopping.'
                    : 'Your groceries, organised around you.',
                showBack: true,
                onBack: busy ? null : () => returnToSignIn(context),
                child: _complete
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                            const AuthStatusMessage(
                                message:
                                    'Your account is ready. Sign in to continue.'),
                            MainButton(
                                label: 'Continue to sign in',
                                onPress: () =>
                                    AppNavigation.showSignIn(context)),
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
                                controller: _name,
                                label: 'Full name',
                                validator: nameFieldValidator,
                                enabled: !busy,
                                textCapitalization: TextCapitalization.words,
                                autofillHints: const [AutofillHints.name],
                                textInputAction: TextInputAction.next),
                            const SizedBox(height: 16),
                            TextFormFLogin(
                                controller: _email,
                                label: 'Email',
                                hint: 'you@example.com',
                                validator: emailValidator,
                                enabled: !busy,
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                textInputAction: TextInputAction.next),
                            const SizedBox(height: 16),
                            TextFormFLogin(
                                controller: _password,
                                label: 'Password',
                                validator: passwordValidator,
                                enabled: !busy,
                                obscureText: true,
                                autofillHints: const [
                                  AutofillHints.newPassword
                                ],
                                textInputAction: TextInputAction.next,
                                onChanged: (_) {
                                  if (_confirmation.text.isNotEmpty) {
                                    _formKey.currentState?.validate();
                                  }
                                }),
                            const SizedBox(height: 8),
                            Text(
                                'Use 8 or more characters, with uppercase, lowercase, a number and a special character.',
                                style: Theme.of(context).textTheme.bodySmall),
                            const SizedBox(height: 16),
                            TextFormFLogin(
                                controller: _confirmation,
                                label: 'Confirm password',
                                enabled: !busy,
                                obscureText: true,
                                autofillHints: const [
                                  AutofillHints.newPassword
                                ],
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _submit(),
                                validator: (value) =>
                                    value == null || value.isEmpty
                                        ? 'Confirm your password'
                                        : value != _password.text
                                            ? 'Passwords do not match'
                                            : null),
                            const SizedBox(height: 24),
                            MainButton(
                                label: 'Create account',
                                onPress: busy ? null : _submit,
                                isLoading: busy),
                            const SizedBox(height: 16),
                            TextButton(
                                onPressed:
                                    busy ? null : () => returnToSignIn(context),
                                child: const Text(
                                    'Already have an account? Sign in')),
                          ],
                        )),
              ));
        },
      );
}
