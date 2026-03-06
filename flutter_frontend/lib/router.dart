import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/projects_screen.dart';
import 'screens/project_detail_screen.dart';
import 'screens/create_project_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/mentor_dashboard_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/user_management_screen.dart';
import 'screens/audit_log_screen.dart';
import 'screens/contact_messages_screen.dart';
import 'screens/contact_screen.dart';
import 'screens/help_screen.dart';
import 'screens/privacy_policy_screen.dart';
import 'screens/success_paper_repository_screen.dart';
import 'layouts/dashboard_layout.dart';

GoRouter createRouter(AuthProvider auth) {
  return GoRouter(
    refreshListenable: auth,
    initialLocation: '/',
    redirect: (context, state) {
      if (auth.loading) return null;
      final loggedIn = auth.isAuthenticated;
      final loggingIn = state.matchedLocation == '/login';
      final registering = state.matchedLocation == '/register';
      final publicRoutes = ['/help', '/privacy-policy', '/contact'];
      final isPublic = publicRoutes.contains(state.matchedLocation);

      if (!loggedIn && !loggingIn && !registering && !isPublic) return '/login';
      if (loggedIn && (loggingIn || registering)) {
        if (auth.isAdmin) return '/admin-dashboard';
        if (auth.isTeacher) return '/teacher-dashboard';
        return '/';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/help', builder: (_, __) => const HelpScreen()),
      GoRoute(
        path: '/privacy-policy',
        builder: (_, __) => const PrivacyPolicyScreen(),
      ),
      GoRoute(path: '/contact', builder: (_, __) => const ContactScreen()),
      ShellRoute(
        builder: (context, state, child) => DashboardLayout(child: child),
        routes: [
          GoRoute(path: '/', builder: (_, __) => const DashboardScreen()),
          GoRoute(
            path: '/projects',
            builder: (_, __) => const ProjectsScreen(),
          ),
          GoRoute(
            path: '/projects/create',
            builder: (_, __) => const CreateProjectScreen(),
          ),
          GoRoute(
            path: '/projects/:id',
            builder: (_, state) {
              final id = state.pathParameters['id']!;
              return ProjectDetailScreen(projectId: id);
            },
          ),
          GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
          GoRoute(
            path: '/teacher-dashboard',
            builder: (_, __) => const MentorDashboardScreen(),
          ),
          GoRoute(
            path: '/admin-dashboard',
            builder: (_, __) => const AdminDashboardScreen(),
          ),
          GoRoute(
            path: '/user-management',
            builder: (_, __) => const UserManagementScreen(),
          ),
          GoRoute(
            path: '/audit-logs',
            builder: (_, __) => const AuditLogScreen(),
          ),
          GoRoute(
            path: '/contact-messages',
            builder: (_, __) => const ContactMessagesScreen(),
          ),
          GoRoute(
            path: '/success-papers',
            builder: (_, __) => const SuccessPaperRepositoryScreen(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) =>
        Scaffold(body: Center(child: Text('Page not found: ${state.error}'))),
  );
}
