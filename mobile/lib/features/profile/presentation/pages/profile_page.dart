import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/errors/exceptions.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_motion.dart';
import 'package:mobile/core/theme/theme_cubit.dart';
import 'package:mobile/core/widgets/entrance_motion.dart';
import 'package:mobile/features/auth/domain/entities/user_entity.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_state.dart';
import 'package:mobile/features/profile/presentation/widgets/profile_card_container.dart';
import 'package:mobile/features/profile/presentation/widgets/profile_header.dart';
import 'package:mobile/features/profile/presentation/widgets/profile_menu_item.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _headerEntranceController;
  bool _headerInitialized = false;
  double _logoutIconOffsetX = 0.0;

  @override
  void initState() {
    super.initState();
    _headerEntranceController = AnimationController(
      vsync: this,
      duration: AppMotion.entrance,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_headerInitialized) return;
    _headerInitialized = true;
    if (AppMotion.isReduced(context)) {
      _headerEntranceController.value = 1.0;
    } else {
      _headerEntranceController.forward();
    }
  }

  @override
  void dispose() {
    _headerEntranceController.dispose();
    super.dispose();
  }

  Future<void> _showPersonalDataSheet(
    BuildContext context,
    UserEntity? user,
  ) async {
    final nameController = TextEditingController(text: user?.name ?? '');
    final formKey = GlobalKey<FormState>();
    var isSaving = false;
    String? errorMessage;

    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        final keyboardPadding = MediaQuery.of(sheetCtx).viewInsets.bottom;

        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) => Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 12,
              bottom: keyboardPadding > 0 ? keyboardPadding + 16 : 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                // Header
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.badgePurpleOf(sheetCtx),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Personal Data',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimaryOf(sheetCtx),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'View account information and edit display name',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondaryOf(sheetCtx),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 22),
                      color: AppColors.textSecondaryOf(sheetCtx),
                      onPressed: () => Navigator.of(sheetCtx).pop(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Form
                Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Display Name',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimaryOf(sheetCtx),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: nameController,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimaryOf(sheetCtx),
                        ),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(
                            Icons.badge_outlined,
                            size: 20,
                            color: AppColors.primary,
                          ),
                          filled: true,
                          fillColor: AppColors.isDark(sheetCtx)
                              ? AppColors.backgroundDark
                              : AppColors.cardNeutral,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: AppColors.borderOf(sheetCtx),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: AppColors.borderOf(sheetCtx),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Name cannot be empty';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Info Tiles (Email & User ID)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.isDark(sheetCtx)
                              ? AppColors.backgroundDark
                              : AppColors.cardNeutral,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.borderOf(sheetCtx),
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.email_outlined,
                                  size: 18,
                                  color: AppColors.textSecondaryOf(sheetCtx),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Email:',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textSecondaryOf(sheetCtx),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    user?.email ?? 'N/A',
                                    textAlign: TextAlign.end,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimaryOf(sheetCtx),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 18),
                            Row(
                              children: [
                                Icon(
                                  Icons.fingerprint_rounded,
                                  size: 18,
                                  color: AppColors.textSecondaryOf(sheetCtx),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'User ID:',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textSecondaryOf(sheetCtx),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    user?.id ?? 'N/A',
                                    textAlign: TextAlign.end,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontFamily: 'monospace',
                                      color: AppColors.textSecondaryOf(
                                        sheetCtx,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (errorMessage != null) ...[
                        Text(
                          errorMessage!,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFFD92D20),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ] else
                        const SizedBox(height: 6),

                      // Save Button
                      ElevatedButton(
                        onPressed: isSaving
                            ? null
                            : () async {
                                if (!formKey.currentState!.validate()) return;
                                final newName = nameController.text.trim();
                                setSheetState(() {
                                  isSaving = true;
                                  errorMessage = null;
                                });
                                try {
                                  await context
                                      .read<AuthCubit>()
                                      .updateDisplayName(newName);
                                  if (sheetCtx.mounted) {
                                    Navigator.of(sheetCtx).pop();
                                  }
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Display name updated successfully',
                                        ),
                                      ),
                                    );
                                  }
                                } on AppException catch (e) {
                                  if (sheetCtx.mounted) {
                                    setSheetState(() {
                                      isSaving = false;
                                      errorMessage = e.message;
                                    });
                                  }
                                } catch (_) {
                                  if (sheetCtx.mounted) {
                                    setSheetState(() {
                                      isSaving = false;
                                      errorMessage =
                                          'Failed to update display name.';
                                    });
                                  }
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Save Changes',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showChangePasswordSheet(BuildContext context) async {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    var isSaving = false;
    String? errorMessage;

    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        final keyboardPadding = MediaQuery.of(sheetCtx).viewInsets.bottom;

        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) => Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 12,
              bottom: keyboardPadding > 0 ? keyboardPadding + 16 : 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3F2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.lock_reset_rounded,
                        color: Color(0xFFD92D20),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Change Password',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimaryOf(sheetCtx),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Enter your current and new password',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondaryOf(sheetCtx),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 22),
                      color: AppColors.textSecondaryOf(sheetCtx),
                      onPressed: () => Navigator.of(sheetCtx).pop(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                Form(
                  key: formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: currentPasswordController,
                        obscureText: true,
                        style: TextStyle(
                          color: AppColors.textPrimaryOf(sheetCtx),
                        ),
                        decoration: InputDecoration(
                          labelText: 'Current Password',
                          filled: true,
                          fillColor: AppColors.isDark(sheetCtx)
                              ? AppColors.backgroundDark
                              : AppColors.cardNeutral,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: AppColors.borderOf(sheetCtx),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: AppColors.borderOf(sheetCtx),
                            ),
                          ),
                        ),
                        validator: (val) =>
                            (val == null || val.isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: newPasswordController,
                        obscureText: true,
                        style: TextStyle(
                          color: AppColors.textPrimaryOf(sheetCtx),
                        ),
                        decoration: InputDecoration(
                          labelText: 'New Password',
                          filled: true,
                          fillColor: AppColors.isDark(sheetCtx)
                              ? AppColors.backgroundDark
                              : AppColors.cardNeutral,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: AppColors.borderOf(sheetCtx),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: AppColors.borderOf(sheetCtx),
                            ),
                          ),
                        ),
                        validator: (val) => (val == null || val.length < 8)
                            ? 'Minimum 8 characters'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: confirmPasswordController,
                        obscureText: true,
                        style: TextStyle(
                          color: AppColors.textPrimaryOf(sheetCtx),
                        ),
                        decoration: InputDecoration(
                          labelText: 'Confirm New Password',
                          filled: true,
                          fillColor: AppColors.isDark(sheetCtx)
                              ? AppColors.backgroundDark
                              : AppColors.cardNeutral,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: AppColors.borderOf(sheetCtx),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: AppColors.borderOf(sheetCtx),
                            ),
                          ),
                        ),
                        validator: (val) => val != newPasswordController.text
                            ? 'Passwords do not match'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      if (errorMessage != null) ...[
                        Text(
                          errorMessage!,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFFD92D20),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ] else
                        const SizedBox(height: 6),
                      ElevatedButton(
                        onPressed: isSaving
                            ? null
                            : () async {
                                if (!formKey.currentState!.validate()) return;
                                setSheetState(() {
                                  isSaving = true;
                                  errorMessage = null;
                                });
                                try {
                                  await context
                                      .read<AuthCubit>()
                                      .changePassword(
                                        currentPassword:
                                            currentPasswordController.text,
                                        newPassword: newPasswordController.text,
                                        confirmPassword:
                                            confirmPasswordController.text,
                                      );
                                  if (sheetCtx.mounted) {
                                    Navigator.of(sheetCtx).pop();
                                  }
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Password updated successfully',
                                        ),
                                      ),
                                    );
                                  }
                                } on ValidationException catch (e) {
                                  final firstFieldError = e.fieldErrors.values
                                      .expand((list) => list)
                                      .firstOrNull;
                                  if (sheetCtx.mounted) {
                                    setSheetState(() {
                                      isSaving = false;
                                      errorMessage =
                                          firstFieldError ?? e.message;
                                    });
                                  }
                                } on AppException catch (e) {
                                  if (sheetCtx.mounted) {
                                    setSheetState(() {
                                      isSaving = false;
                                      errorMessage = e.message;
                                    });
                                  }
                                } catch (_) {
                                  if (sheetCtx.mounted) {
                                    setSheetState(() {
                                      isSaving = false;
                                      errorMessage =
                                          'Failed to update password.';
                                    });
                                  }
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Update Password',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    if (!AppMotion.isReduced(context)) {
      setState(() => _logoutIconOffsetX = 7.0);
      await Future<void>.delayed(const Duration(milliseconds: 140));
      if (!mounted) return;
      setState(() => _logoutIconOffsetX = 0.0);
    }
    if (!context.mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: EntranceMotion(
          duration: AppMotion.fast,
          initialScale: 0.92,
          scaleCurve: AppMotion.entranceScaleCurve,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.borderOf(sheetCtx),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFEE4E2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    color: Color(0xFFD92D20),
                    size: 28,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Log Out',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimaryOf(sheetCtx),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Are you sure you want to log out of TaskFlow?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondaryOf(sheetCtx),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(sheetCtx).pop(),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          foregroundColor: AppColors.textPrimaryOf(sheetCtx),
                          side: BorderSide(color: AppColors.borderOf(sheetCtx)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(sheetCtx).pop();
                          context.read<AuthCubit>().logout();
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          backgroundColor: const Color(0xFFD92D20),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Log Out',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showFAQSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.borderOf(sheetCtx),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.cardBlueOf(sheetCtx),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.help_outline_rounded,
                      color: Color(0xFF2563EB),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'FAQ & Support',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimaryOf(sheetCtx),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Frequently asked questions and help',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondaryOf(sheetCtx),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 22),
                    color: AppColors.textSecondaryOf(sheetCtx),
                    onPressed: () => Navigator.of(sheetCtx).pop(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.isDark(sheetCtx)
                      ? AppColors.backgroundDark
                      : AppColors.cardNeutral,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'What is TaskFlow?',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: AppColors.textPrimaryOf(sheetCtx),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'TaskFlow is your personal productivity manager. Create projects, set deadlines, and track your daily tasks effortlessly.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondaryOf(sheetCtx),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Need further help?',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: AppColors.textPrimaryOf(sheetCtx),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Contact our support team anytime at support@taskflow.app',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondaryOf(sheetCtx),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () => Navigator.of(sheetCtx).pop(),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          final user = authState is Authenticated ? authState.user : null;
          final displayName = ProfileHeader.resolveDisplayName(user);

          return CustomScrollView(
            key: const PageStorageKey<String>('profile_scroll'),
            slivers: [
              // Collapsing Purple Header with Shrinking Avatar
              SliverPersistentHeader(
                pinned: true,
                delegate: ProfileSliverHeaderDelegate(
                  displayName: displayName,
                  topPadding: topPadding,
                  canPop: canPop,
                  entranceAnimation: _headerEntranceController,
                ),
              ),
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    ProfileIdentitySection(displayName: displayName),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ACCOUNT Section (550ms + 50ms stagger)
                          EntranceMotion(
                            delay: const Duration(milliseconds: 550),
                            slideOffset: const Offset(0, 14),
                            child: const _SectionTitle('ACCOUNT'),
                          ),
                          const SizedBox(height: 8),
                          ProfileCardContainer(
                            children: [
                              EntranceMotion(
                                delay: const Duration(milliseconds: 600),
                                slideOffset: const Offset(0, 14),
                                child: ProfileMenuItem(
                                  icon: Icons.person_outline_rounded,
                                  title: 'Personal Data',
                                  onTap: () =>
                                      _showPersonalDataSheet(context, user),
                                ),
                              ),
                              const Divider(height: 1, indent: 64),
                              EntranceMotion(
                                delay: const Duration(milliseconds: 650),
                                slideOffset: const Offset(0, 14),
                                child: ProfileMenuItem(
                                  icon: Icons.email_outlined,
                                  title: user?.email ?? 'N/A',
                                  trailing: const SizedBox.shrink(),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // SETTINGS Section (continues 50ms stagger)
                          EntranceMotion(
                            delay: const Duration(milliseconds: 700),
                            slideOffset: const Offset(0, 14),
                            child: const _SectionTitle('SETTINGS'),
                          ),
                          const SizedBox(height: 8),
                          ProfileCardContainer(
                            children: [
                              EntranceMotion(
                                delay: const Duration(milliseconds: 750),
                                slideOffset: const Offset(0, 14),
                                child: ProfileMenuItem(
                                  icon: Icons.lock_reset_rounded,
                                  title: 'Change Password',
                                  onTap: () =>
                                      _showChangePasswordSheet(context),
                                ),
                              ),
                              const Divider(height: 1, indent: 64),
                              EntranceMotion(
                                delay: const Duration(milliseconds: 800),
                                slideOffset: const Offset(0, 14),
                                child: BlocBuilder<ThemeCubit, ThemeMode>(
                                  builder: (context, themeMode) {
                                    final isDark =
                                        themeMode == ThemeMode.dark ||
                                        (themeMode == ThemeMode.system &&
                                            MediaQuery.of(
                                                  context,
                                                ).platformBrightness ==
                                                Brightness.dark);

                                    return ProfileMenuItem(
                                      icon: isDark
                                          ? Icons.dark_mode_rounded
                                          : Icons.light_mode_rounded,
                                      leadingIcon: AnimatedSwitcher(
                                        duration: AppMotion.durationOf(
                                          context,
                                          const Duration(milliseconds: 350),
                                        ),
                                        switchInCurve:
                                            AppMotion.entranceScaleCurve,
                                        switchOutCurve: AppMotion.exitCurve,
                                        transitionBuilder: (child, animation) =>
                                            RotationTransition(
                                              turns: Tween<double>(
                                                begin: 0.75,
                                                end: 1.0,
                                              ).animate(animation),
                                              child: ScaleTransition(
                                                scale: animation,
                                                child: FadeTransition(
                                                  opacity: animation,
                                                  child: child,
                                                ),
                                              ),
                                            ),
                                        child: Icon(
                                          isDark
                                              ? Icons.dark_mode_rounded
                                              : Icons.light_mode_rounded,
                                          key: ValueKey<bool>(isDark),
                                          color: AppColors.primary,
                                          size: 20,
                                        ),
                                      ),
                                      title: 'Dark Mode',
                                      trailing: Switch.adaptive(
                                        value: isDark,
                                        activeTrackColor: AppColors.primary,
                                        onChanged: (_) {
                                          context
                                              .read<ThemeCubit>()
                                              .toggleTheme();
                                        },
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const Divider(height: 1, indent: 64),
                              EntranceMotion(
                                delay: const Duration(milliseconds: 850),
                                slideOffset: const Offset(0, 14),
                                child: ProfileMenuItem(
                                  icon: Icons.help_outline_rounded,
                                  title: 'FAQ and Help',
                                  onTap: () => _showFAQSheet(context),
                                ),
                              ),
                              const Divider(height: 1, indent: 64),
                              EntranceMotion(
                                delay: const Duration(milliseconds: 900),
                                slideOffset: const Offset(0, 14),
                                child: ProfileMenuItem(
                                  icon: Icons.logout_rounded,
                                  title: 'Logout',
                                  iconOffsetX: _logoutIconOffsetX,
                                  isDestructive: true,
                                  onTap: () => _confirmLogout(context),
                                ),
                              ),
                            ],
                          ),
                          // Extra bottom scroll padding so Logout clears the + FAB.
                          SizedBox(height: 112 + bottomPadding),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.textSecondaryOf(context),
        letterSpacing: 0.5,
      ),
    );
  }
}
