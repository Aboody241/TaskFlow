import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/routing/app_router.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_motion.dart';
import 'package:mobile/core/widgets/entrance_motion.dart';
import 'package:mobile/core/widgets/tap_scale.dart';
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

  int _emailShakeCount = 0;
  int _firstNameShakeCount = 0;
  int _lastNameShakeCount = 0;
  int _passwordShakeCount = 0;
  int _confirmPasswordShakeCount = 0;
  int _termsShakeCount = 0;

  bool get _passwordsMatch =>
      _passwordConfirmationController.text.isNotEmpty &&
      _passwordConfirmationController.text == _passwordController.text;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_onPasswordInputsChanged);
    _passwordConfirmationController.addListener(_onPasswordInputsChanged);
  }

  void _onPasswordInputsChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _passwordController.removeListener(_onPasswordInputsChanged);
    _passwordConfirmationController.removeListener(_onPasswordInputsChanged);
    _emailController.dispose();
    _phoneController.dispose();
    _companyIdController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _passwordController.dispose();
    _passwordConfirmationController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    if (!value.contains('@')) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Required';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  void _submit() {
    final emailErr = _validateEmail(_emailController.text) != null;
    final firstErr = _validateRequired(_firstNameController.text) != null;
    final lastErr = _validateRequired(_lastNameController.text) != null;
    final passErr = _validatePassword(_passwordController.text) != null;
    final confirmErr =
        _validateConfirmPassword(_passwordConfirmationController.text) != null;

    if (!_formKey.currentState!.validate()) {
      setState(() {
        if (emailErr) _emailShakeCount++;
        if (firstErr) _firstNameShakeCount++;
        if (lastErr) _lastNameShakeCount++;
        if (passErr) _passwordShakeCount++;
        if (confirmErr) _confirmPasswordShakeCount++;
      });
      return;
    }

    if (!_agreeTerms) {
      setState(() => _termsShakeCount++);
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
    final reduced = AppMotion.isReduced(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
                final isSuccess = state is Authenticated;
                final fieldErrors = state is AuthError
                    ? state.fieldErrors
                    : null;

                return Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header (0ms)
                      const EntranceMotion(
                        delay: Duration(milliseconds: 50),
                        slideOffset: Offset(0, 14),
                        child: AuthHeader(
                          title: 'Register',
                          subtitle: 'Create your account and get started!',
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Email Field (100ms)
                      EntranceMotion(
                        delay: const Duration(milliseconds: 100),
                        slideOffset: const Offset(0, 14),
                        child: AuthTextField(
                          inputKey: const Key('register_email_input'),
                          controller: _emailController,
                          label: 'Email',
                          hintText: 'Enter Your Email',
                          prefixSvgAsset: 'assets/auth/email_icon.svg',
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          errorText: fieldErrors?['email']?.join('\n'),
                          shakeTrigger: _emailShakeCount,
                          validator: _validateEmail,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // First & Last Name Row (150ms)
                      EntranceMotion(
                        delay: const Duration(milliseconds: 150),
                        slideOffset: const Offset(0, 14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: AuthTextField(
                                inputKey: const Key(
                                  'register_first_name_input',
                                ),
                                controller: _firstNameController,
                                label: 'First Name',
                                hintText: 'First Name',
                                textInputAction: TextInputAction.next,
                                shakeTrigger: _firstNameShakeCount,
                                validator: _validateRequired,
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
                                shakeTrigger: _lastNameShakeCount,
                                validator: _validateRequired,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Phone Number Field (200ms)
                      EntranceMotion(
                        delay: const Duration(milliseconds: 200),
                        slideOffset: const Offset(0, 14),
                        child: AuthTextField(
                          inputKey: const Key('register_phone_input'),
                          controller: _phoneController,
                          label: 'Phone Number',
                          hintText: '+20 100 123 4567',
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
                      ),
                      const SizedBox(height: 16),

                      // Password Field (250ms)
                      EntranceMotion(
                        delay: const Duration(milliseconds: 250),
                        slideOffset: const Offset(0, 14),
                        child: AuthTextField(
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
                          shakeTrigger: _passwordShakeCount,
                          validator: _validatePassword,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Confirm Password Field (300ms)
                      EntranceMotion(
                        delay: const Duration(milliseconds: 300),
                        slideOffset: const Offset(0, 14),
                        child: AuthTextField(
                          inputKey: const Key(
                            'register_password_confirmation_input',
                          ),
                          controller: _passwordConfirmationController,
                          label: 'Confirm Password',
                          hintText: 'Confirm My Password',
                          prefixSvgAsset: 'assets/auth/lead.svg',
                          obscureSvgAsset: 'assets/auth/Property 1=linear.svg',
                          obscureText: _obscureConfirmation,
                          extraSuffixIcon: AnimatedSwitcher(
                            duration: reduced
                                ? Duration.zero
                                : AppMotion.fast,
                            transitionBuilder: (child, anim) => ScaleTransition(
                              scale: anim,
                              child: FadeTransition(opacity: anim, child: child),
                            ),
                            child: _passwordsMatch
                                ? const Padding(
                                    key: ValueKey<String>('pw_match'),
                                    padding: EdgeInsets.only(right: 4),
                                    child: Icon(
                                      Icons.check_circle_rounded,
                                      size: 18,
                                      color: AppColors.statusCompleted,
                                    ),
                                  )
                                : const SizedBox.shrink(
                                    key: ValueKey<String>('pw_no_match'),
                                  ),
                          ),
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
                          shakeTrigger: _confirmPasswordShakeCount,
                          validator: _validateConfirmPassword,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Terms & Conditions Checkbox (350ms)
                      EntranceMotion(
                        delay: const Duration(milliseconds: 350),
                        slideOffset: const Offset(0, 6),
                        child: TermsAgreementCheckbox(
                          checkboxKey: const Key('register_terms_checkbox'),
                          value: _agreeTerms,
                          shakeTrigger: _termsShakeCount,
                          onChanged: (val) {
                            setState(() {
                              _agreeTerms = val;
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Primary Sign Up Button (400ms)
                      EntranceMotion(
                        delay: const Duration(milliseconds: 400),
                        initialScale: 0.94,
                        scaleCurve: AppMotion.entranceScaleCurve,
                        child: AuthPrimaryButton(
                          buttonKey: const Key('register_submit_button'),
                          label: 'Sign Up',
                          isLoading: isLoading,
                          isSuccess: isSuccess,
                          onPressed: _submit,
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Footer Navigation (450ms)
                      EntranceMotion(
                        delay: const Duration(milliseconds: 450),
                        child: TapScale(
                          child: AuthFooter(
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
                        ),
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
