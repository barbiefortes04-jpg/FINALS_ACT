import 'package:flutter/material.dart';
import '../api_service.dart';
import '../theme.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  List<dynamic> _users = [];
  List<dynamic> _projects = [];
  bool _loading = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        ApiService.instance.getUsers(),
        ApiService.instance.getProjects(),
      ]);
      if (mounted) {
        setState(() {
          _users = results[0];
          _projects = results[1];
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    final students = _users.where((u) => u['role'] == 'student').length;
    final teachers = _users.where((u) => u['role'] == 'teacher').length;
    final admins = _users.where((u) => u['role'] == 'admin').length;

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Admin Dashboard',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: kTextPrimary,
            ),
          ),
          const SizedBox(height: 20),

          // Stats
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _statCard(
                'Total Users',
                '${_users.length}',
                Icons.people_outlined,
                kPrimary,
              ),
              _statCard('Students', '$students', Icons.school_outlined, kInfo),
              _statCard(
                'Teachers',
                '$teachers',
                Icons.person_outlined,
                kSuccess,
              ),
              _statCard(
                'Admins',
                '$admins',
                Icons.admin_panel_settings_outlined,
                kWarning,
              ),
              _statCard(
                'Projects',
                '${_projects.length}',
                Icons.folder_outlined,
                Color(0xFF764BA2),
              ),
            ],
          ),
          const SizedBox(height: 24),

          TabBar(
            controller: _tabController,
            labelColor: kPrimary,
            unselectedLabelColor: kTextSecondary,
            tabs: const [
              Tab(text: 'Users'),
              Tab(text: 'Projects'),
              Tab(text: 'System'),
            ],
          ),
          SizedBox(
            height: 500,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildUsersTab(),
                _buildProjectsTab(),
                _buildSystemTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return SizedBox(
      width: 170,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    label,
                    style: const TextStyle(fontSize: 11, color: kTextSecondary),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUsersTab() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: _users.length,
      itemBuilder: (ctx, i) {
        final u = _users[i];
        final role = u['role'] ?? 'student';
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: kPrimary.withValues(alpha: 0.1),
              child: Text(
                (u['name'] ?? 'U')[0].toUpperCase(),
                style: const TextStyle(
                  color: kPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              u['name'] ?? '',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              u['email'] ?? '',
              style: const TextStyle(fontSize: 13),
            ),
            trailing: Chip(
              label: Text(
                role.toUpperCase(),
                style: TextStyle(fontSize: 10, color: _roleColor(role)),
              ),
              backgroundColor: _roleColor(role).withValues(alpha: 0.1),
              side: BorderSide.none,
              padding: EdgeInsets.zero,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        );
      },
    );
  }

  Widget _buildProjectsTab() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: _projects.length,
      itemBuilder: (ctx, i) {
        final p = _projects[i];
        final status = p['status'] ?? 'draft';
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: const Icon(Icons.description_outlined, color: kPrimary),
            title: Text(
              p['title'] ?? '',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              p['student_name'] ?? '',
              style: const TextStyle(fontSize: 13),
            ),
            trailing: Chip(
              label: Text(
                statusLabel(status),
                style: TextStyle(color: statusColor(status), fontSize: 11),
              ),
              backgroundColor: statusColor(status).withValues(alpha: 0.1),
              side: BorderSide.none,
              padding: EdgeInsets.zero,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        );
      },
    );
  }

  Widget _buildSystemTab() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.storage_outlined, color: kPrimary),
              title: const Text('System Status'),
              subtitle: const Text('All services running'),
              trailing: Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: kSuccess,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.update_outlined, color: kInfo),
              title: const Text('Version'),
              subtitle: const Text('v1.0.0'),
            ),
          ),
        ],
      ),
    );
  }

  Color _roleColor(String role) {
    switch (role) {
      case 'admin':
        return kWarning;
      case 'teacher':
        return kSuccess;
      default:
        return kInfo;
    }
  }
}
