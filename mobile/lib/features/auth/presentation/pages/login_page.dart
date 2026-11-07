import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/routing/app_router.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_state.dart';
import 'package:mobile/features/auth/presentation/widgets/widgets.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;
          final fieldErrors = state is AuthError ? state.fieldErrors : null;

          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AuthHeader(
                  title: 'Sign In',
                  subtitle: 'Sign in to my account',
                ),
                const SizedBox(height: 28),
                AuthTextField(
                  inputKey: const Key('login_email_input'),
                  controller: _emailController,
                  label: 'Email',
                  hintText: 'My Email',
                  prefixSvgAsset: 'assets/auth/email_icon.svg',
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  errorText: fieldErrors?['email']?.join('\n'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Email is required';
                    }
                    if (!value.contains('@')) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                AuthTextField(
                  inputKey: const Key('login_password_input'),
                  controller: _passwordController,
                  label: 'Password',
                  hintText: 'My Password',
                  prefixSvgAsset: 'assets/auth/lead.svg',
                  obscureSvgAsset: 'assets/auth/Property 1=linear.svg',
                  obscureText: _obscurePassword,
                  onToggleObscure: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  errorText: fieldErrors?['password']?.join('\n'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Password is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: RememberMeCheckbox(
                        checkboxKey: const Key('login_remember_me'),
                        value: _rememberMe,
                        onChanged: (val) => setState(() => _rememberMe = val),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      key: const Key('login_forgot_password'),
                      onTap: () => context.push(AppRoutes.forgotPassword),
                      child: const Text(
                        'Forgot Password',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF7A5AF8),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                AuthPrimaryButton(
                  buttonKey: const Key('login_submit_button'),
                  label: 'Sign In',
                  isLoading: isLoading,
                  onPressed: _submit,
                ),
                const SizedBox(height: 24),
                const AuthDivider(text: 'OR'),
                const SizedBox(height: 24),
                AuthSecondaryButton(
                  buttonKey: const Key('login_employee_id_button'),
                  label: 'Sign in With Employee ID',
                  svgAsset: 'assets/auth/elp_id.svg',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Employee ID sign in coming soon'),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                AuthSecondaryButton(
                  buttonKey: const Key('login_phone_button'),
                  label: 'Sign in With Phone',
                  svgAsset: 'assets/auth/phone.svg',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Phone sign in coming soon'),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 28),
                AuthFooter(
                  actionKey: const Key('login_sign_up_link'),
                  promptText: "Don't have an account?",
                  actionText: 'Sign Up Here',
                  onActionTap: () => context.push(AppRoutes.register),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
