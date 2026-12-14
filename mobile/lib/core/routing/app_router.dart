import 'dart:async';
import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/routing/main_shell_page.dart';
import 'package:mobile/core/theme/app_motion.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_state.dart';
import 'package:mobile/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:mobile/features/auth/presentation/pages/login_page.dart';
import 'package:mobile/features/auth/presentation/pages/register_page.dart';
import 'package:mobile/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:mobile/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:mobile/features/profile/presentation/pages/profile_page.dart';
import 'package:mobile/features/projects/presentation/pages/projects_page.dart';
import 'package:mobile/features/tasks/presentation/pages/tasks_page.dart';

/// Route path definitions for the entire application.
class AppRoutes {
  const AppRoutes._();

  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String onboarding = '/onboarding';
  static const String dashboard = '/dashboard';
  static const String projects = '/projects';
  static const String tasks = '/tasks';
  static const String profile = '/profile';
}

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

/// Adapter to trigger GoRouter refresh on stream events.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

/// Preserves each shell branch's state while animating transitions between tabs
/// using Material [FadeThroughTransition].
class FadeThroughTabContainer extends StatefulWidget {
  const FadeThroughTabContainer({
    required this.currentIndex,
    required this.children,
    super.key,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  State<FadeThroughTabContainer> createState() =>
      _FadeThroughTabContainerState();
}

class _FadeThroughTabContainerState extends State<FadeThroughTabContainer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late int _activeIndex;
  int? _outgoingIndex;

  @override
  void initState() {
    super.initState();
    _activeIndex = widget.currentIndex;
    _controller =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 300),
          value: 1.0,
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed && _outgoingIndex != null) {
            setState(() => _outgoingIndex = null);
          }
        });
  }

  @override
  void didUpdateWidget(covariant FadeThroughTabContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex != _activeIndex) {
      if (AppMotion.isReduced(context)) {
        _outgoingIndex = null;
        _activeIndex = widget.currentIndex;
        _controller.value = 1.0;
      } else {
        _outgoingIndex = _activeIndex;
        _activeIndex = widget.currentIndex;
        _controller.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fillColor = Theme.of(context).scaffoldBackgroundColor;

    return Stack(
      fit: StackFit.expand,
      children: List<Widget>.generate(widget.children.length, (index) {
        final child = widget.children[index];
        final isActive = index == _activeIndex;
        final isOutgoing = index == _outgoingIndex;

        if (!isActive && !isOutgoing) {
          return Offstage(
            offstage: true,
            child: TickerMode(enabled: false, child: child),
          );
        }

        if (isOutgoing) {
          return IgnorePointer(
            child: FadeThroughTransition(
              animation: kAlwaysCompleteAnimation,
              secondaryAnimation: _controller,
              fillColor: fillColor,
              child: child,
            ),
          );
        }

        if (_outgoingIndex != null) {
          return FadeThroughTransition(
            animation: _controller,
            secondaryAnimation: kAlwaysDismissedAnimation,
            fillColor: fillColor,
            child: child,
          );
        }

        return child;
      }),
    );
  }
}

/// Creates the declarative router instance with authentication protection.
GoRouter createAppRouter({
  required AuthCubit authCubit,
  required AuthRepository authRepository,
  String initialLocation = AppRoutes.onboarding,
}) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLocation,
    refreshListenable: GoRouterRefreshStream(authCubit.stream),
    redirect: (context, state) {
      final authState = authCubit.state;
      final isAuthenticated = authState is Authenticated;
      final isInitialOrLoading =
          authState is AuthInitial || authState is AuthLoading;

      final location = state.matchedLocation;
      final isAuthRoute =
          location == AppRoutes.login ||
          location == AppRoutes.register ||
          location == AppRoutes.forgotPassword ||
          location == AppRoutes.onboarding;

      // If user is authenticated and attempts to visit login/register, send to dashboard
      if (isAuthenticated && isAuthRoute) {
        return AppRoutes.dashboard;
      }

      // If user is not authenticated and trying to access protected screen, send to login
      if (!isAuthenticated && !isInitialOrLoading && !isAuthRoute) {
        return AppRoutes.login;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          transitionDuration: AppMotion.durationOf(
            context,
            const Duration(milliseconds: 350),
          ),
          child: const LoginPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (AppMotion.isReduced(context)) return child;
            return SharedAxisTransition(
              animation: animation,
              secondaryAnimation: secondaryAnimation,
              transitionType: SharedAxisTransitionType.vertical,
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          transitionDuration: AppMotion.durationOf(
            context,
            const Duration(milliseconds: 350),
          ),
          child: const RegisterPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (AppMotion.isReduced(context)) return child;
            return SharedAxisTransition(
              animation: animation,
              secondaryAnimation: secondaryAnimation,
              transitionType: SharedAxisTransitionType.vertical,
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: 'forgotPassword',
        builder: (context, state) =>
            ForgotPasswordPage(authRepository: authRepository),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),
      StatefulShellRoute(
        builder: (context, state, navigationShell) =>
            MainShellPage(navigationShell: navigationShell),
        navigatorContainerBuilder: (context, navigationShell, children) =>
            FadeThroughTabContainer(
              currentIndex: navigationShell.currentIndex,
              children: children,
            ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                name: 'dashboard',
                builder: (context, state) => const DashboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                name: 'profile',
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.projects,
        name: 'projects',
        builder: (context, state) => const ProjectsPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.tasks,
        name: 'tasks',
        builder: (context, state) =>
            TasksPage(initialProjectId: state.uri.queryParameters['projectId']),
      ),
    ],
  );
}
