import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/routing/app_router.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_state.dart';
import 'package:mobile/features/auth/presentation/widgets/widgets.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _companyIdController = TextEditingController();
  final _passwordController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _passwordConfirmationController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmation = true;
  bool _agreeTerms = false;

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _companyIdController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _passwordController.dispose();
    _passwordConfirmationController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    if (!_agreeTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please agree with the terms & conditions and privacy policy',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();

    context.read<AuthCubit>().register(
      firstName: firstName,
      lastName: lastName,
      email: _emailController.text.trim(),
      password: _passwordController.text,
      passwordConfirmation: _passwordConfirmationController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 16.0,
            ),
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
                final fieldErrors = state is AuthError
                    ? state.fieldErrors
                    : null;

                return Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header
                      const AuthHeader(
                        title: 'Register',
                        subtitle: 'Create your account and get started!',
                      ),
                      const SizedBox(height: 24),

                      // Email Field
                      AuthTextField(
                        inputKey: const Key('register_email_input'),
                        controller: _emailController,
                        label: 'Email',
                        hintText: 'Enter Your Email',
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

                      const SizedBox(height: 16),

                      // First & Last Name Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: AuthTextField(
                              inputKey: const Key('register_first_name_input'),
                              controller: _firstNameController,
                              label: 'First Name',
                              hintText: 'First Name',
                              textInputAction: TextInputAction.next,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Required';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AuthTextField(
                              inputKey: const Key('register_last_name_input'),
                              controller: _lastNameController,
                              label: 'Last Name',
                              hintText: 'Last Name',
                              textInputAction: TextInputAction.next,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Required';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Phone Number Field
                      AuthTextField(
                        inputKey: const Key('register_phone_input'),
                        controller: _phoneController,
                        label: 'Phone Number',
                        hintText: '+20 123 456 789',
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        prefixIconConstraints: const BoxConstraints(
                          minWidth: 0,
                          minHeight: 0,
                        ),
                        prefixIcon: const Padding(
                          padding: EdgeInsets.only(left: 14, right: 8),
                          child: Text(
                            'EGY',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF101828),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Password Field
                      AuthTextField(
                        inputKey: const Key('register_password_input'),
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
                        textInputAction: TextInputAction.next,
                        errorText: fieldErrors?['password']?.join('\n'),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Password is required';
                          }
                          if (value.length < 8) {
                            return 'Password must be at least 8 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Confirm Password Field
                      AuthTextField(
                        inputKey: const Key(
                          'register_password_confirmation_input',
                        ),
                        controller: _passwordConfirmationController,
                        label: 'Confirm Password',
                        hintText: 'Confirm My Password',
                        prefixSvgAsset: 'assets/auth/lead.svg',
                        obscureSvgAsset: 'assets/auth/Property 1=linear.svg',
                        obscureText: _obscureConfirmation,
                        onToggleObscure: () {
                          setState(() {
                            _obscureConfirmation = !_obscureConfirmation;
                          });
                        },
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        errorText: fieldErrors?['password_confirmation']?.join(
                          '\n',
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your password';
                          }
                          if (value != _passwordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Terms & Conditions Checkbox
                      TermsAgreementCheckbox(
                        checkboxKey: const Key('register_terms_checkbox'),
                        value: _agreeTerms,
                        onChanged: (val) {
                          setState(() {
                            _agreeTerms = val;
                          });
                        },
                      ),
                      const SizedBox(height: 24),

                      // Primary Sign Up Button
                      AuthPrimaryButton(
                        buttonKey: const Key('register_submit_button'),
                        label: 'Sign Up',
                        isLoading: isLoading,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: 28),

                      // Footer Navigation
                      AuthFooter(
                        actionKey: const Key('register_sign_in_link'),
                        promptText: 'Already have an account?',
                        actionText: 'Sign in here',
                        onActionTap: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go(AppRoutes.login);
                          }
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
