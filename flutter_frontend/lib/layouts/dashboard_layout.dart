import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme.dart';

class DashboardLayout extends StatelessWidget {
  final Widget child;
  const DashboardLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final isWide = MediaQuery.of(context).size.width > 800;

    final drawer = _buildDrawer(context, auth, user);

    return Scaffold(
      appBar: isWide
          ? null
          : AppBar(
              title: const Text('Research System'),
              backgroundColor: kSidebar,
              foregroundColor: Colors.white,
            ),
      drawer: isWide ? null : drawer,
      body: Row(
        children: [
          if (isWide) SizedBox(width: 260, child: drawer),
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, AuthProvider auth, user) {
    final location = GoRouterState.of(context).matchedLocation;

    return Material(
      color: kSidebar,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [kPrimary, Color(0xFF764BA2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white24,
                    child: Text(
                      (user?['name'] ?? '').toString().isNotEmpty
                          ? user!['name'][0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user?['name'] ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    (user?['role'] ?? '').toString().toUpperCase(),
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _navItem(context, Icons.dashboard, 'Dashboard', '/', location),
                _navItem(
                  context,
                  Icons.folder,
                  'Projects',
                  '/projects',
                  location,
                ),
                if (auth.isStudent)
                  _navItem(
                    context,
                    Icons.add_circle_outline,
                    'New Project',
                    '/projects/create',
                    location,
                  ),
                if (auth.isTeacher)
                  _navItem(
                    context,
                    Icons.school,
                    'Mentor Dashboard',
                    '/teacher-dashboard',
                    location,
                  ),
                if (auth.isAdmin) ...[
                  _navItem(
                    context,
                    Icons.admin_panel_settings,
                    'Admin Dashboard',
                    '/admin-dashboard',
                    location,
                  ),
                  _navItem(
                    context,
                    Icons.people,
                    'User Management',
                    '/user-management',
                    location,
                  ),
                  _navItem(
                    context,
                    Icons.history,
                    'Audit Logs',
                    '/audit-logs',
                    location,
                  ),
                  _navItem(
                    context,
                    Icons.message,
                    'Contact Messages',
                    '/contact-messages',
                    location,
                  ),
                ],
                _navItem(
                  context,
                  Icons.person,
                  'Profile',
                  '/profile',
                  location,
                ),
                const Divider(color: Colors.white24),
                _navItem(
                  context,
                  Icons.help_outline,
                  'Help',
                  '/help',
                  location,
                ),
                _navItem(
                  context,
                  Icons.mail_outline,
                  'Contact',
                  '/contact',
                  location,
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: kDanger),
            title: const Text('Logout', style: TextStyle(color: kDanger)),
            onTap: () async {
              await auth.logout();
              if (context.mounted) context.go('/login');
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _navItem(
    BuildContext context,
    IconData icon,
    String label,
    String path,
    String current,
  ) {
    final isActive = current == path;
    return Container(
      decoration: BoxDecoration(
        color: isActive ? kSidebarActive : null,
        border: Border(
          left: BorderSide(
            color: isActive ? kPrimary : Colors.transparent,
            width: 3,
          ),
        ),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isActive ? kPrimary : Colors.white70,
          size: 20,
        ),
        title: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.white70,
            fontSize: 14,
          ),
        ),
        dense: true,
        onTap: () {
          if (MediaQuery.of(context).size.width <= 800)
            Navigator.of(context).pop();
          context.go(path);
        },
      ),
    );
  }
}
