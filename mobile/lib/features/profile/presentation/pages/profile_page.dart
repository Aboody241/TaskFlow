import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/theme_cubit.dart';
import 'package:mobile/features/auth/domain/entities/user_entity.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_state.dart';
import 'package:mobile/features/profile/presentation/widgets/profile_card_container.dart';
import 'package:mobile/features/profile/presentation/widgets/profile_header.dart';
import 'package:mobile/features/profile/presentation/widgets/profile_menu_item.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _showPersonalDataDialog(
    BuildContext context,
    UserEntity? user,
  ) async {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Personal Data'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Name: ${user?.name ?? "N/A"}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text('Email: ${user?.email ?? "N/A"}'),
            const SizedBox(height: 8),
            Text('User ID: ${user?.id ?? "N/A"}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _showChangePasswordDialog(BuildContext context) async {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Change Password'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: currentPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Current Password',
                ),
                validator: (val) =>
                    (val == null || val.isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: newPasswordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'New Password'),
                validator: (val) => (val == null || val.length < 8)
                    ? 'Minimum 8 characters'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirm New Password',
                ),
                validator: (val) => val != newPasswordController.text
                    ? 'Passwords do not match'
                    : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(dialogCtx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Password updated successfully'),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: const Text('Log Out', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<AuthCubit>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          final user = authState is Authenticated ? authState.user : null;

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              // Purple Header with Avatar & Title
              ProfileHeader(user: user),
              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // CONTACT Section
                    const _SectionTitle('CONTACT'),
                    const SizedBox(height: 8),
                    ProfileCardContainer(
                      children: [
                        ProfileMenuItem(
                          icon: Icons.email_rounded,
                          title: user?.email ?? 'Tonald@gmail.com',
                          trailing: const SizedBox.shrink(),
                        ),
                        const Divider(height: 1, indent: 64),
                        const ProfileMenuItem(
                          icon: Icons.location_on_rounded,
                          title: 'Taman Anggrek',
                          trailing: SizedBox.shrink(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ACCOUNT Section
                    const _SectionTitle('ACCOUNT'),
                    const SizedBox(height: 8),
                    ProfileCardContainer(
                      children: [
                        ProfileMenuItem(
                          icon: Icons.person_rounded,
                          title: 'Personal Data',
                          onTap: () => _showPersonalDataDialog(context, user),
                        ),
                        const Divider(height: 1, indent: 64),
                        ProfileMenuItem(
                          icon: Icons.folder_rounded,
                          title: 'Office Assets',
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Office Assets is up to date'),
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1, indent: 64),
                        ProfileMenuItem(
                          icon: Icons.credit_card_rounded,
                          title: 'Payroll & Tax',
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Payroll & Tax records clear'),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // SETTINGS Section
                    const _SectionTitle('SETTINGS'),
                    const SizedBox(height: 8),
                    ProfileCardContainer(
                      children: [
                        ProfileMenuItem(
                          icon: Icons.lock_reset_rounded,
                          title: 'Change Password',
                          onTap: () => _showChangePasswordDialog(context),
                        ),
                        const Divider(height: 1, indent: 64),
                        BlocBuilder<ThemeCubit, ThemeMode>(
                          builder: (context, themeMode) {
                            final isDark =
                                themeMode == ThemeMode.dark ||
                                (themeMode == ThemeMode.system &&
                                    MediaQuery.of(context).platformBrightness ==
                                        Brightness.dark);

                            return ProfileMenuItem(
                              icon: isDark
                                  ? Icons.dark_mode_rounded
                                  : Icons.light_mode_rounded,
                              title: 'Dark Mode',
                              trailing: Switch.adaptive(
                                value: isDark,
                                activeTrackColor: AppColors.primary,
                                onChanged: (_) {
                                  context.read<ThemeCubit>().toggleTheme();
                                },
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1, indent: 64),
                        ProfileMenuItem(
                          icon: Icons.help_outline_rounded,
                          title: 'FAQ and Help',
                          onTap: () {
                            showDialog<void>(
                              context: context,
                              builder: (dialogCtx) => AlertDialog(
                                title: const Text('FAQ & Help'),
                                content: const Text(
                                  'TaskFlow helps you organize tasks, projects, and productivity goals.\n\nNeed support? Contact support@taskflow.app',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(dialogCtx).pop(),
                                    child: const Text('OK'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1, indent: 64),
                        ProfileMenuItem(
                          icon: Icons.logout_rounded,
                          title: 'Logout',
                          isDestructive: true,
                          onTap: () => _confirmLogout(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 36),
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
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.textSecondary,
        letterSpacing: 0.5,
      ),
    );
  }
}
