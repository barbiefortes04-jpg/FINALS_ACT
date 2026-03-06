import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../api_service.dart';
import '../theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<dynamic> _projects = [];
  List<dynamic> _successPapers = [];
  bool _loading = true;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        ApiService.instance.getProjects(),
        ApiService.instance.getSuccessPapers(),
      ]);
      if (!mounted) return;
      setState(() {
        _projects = results[0];
        _successPapers = results[1];
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Welcome header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [kPrimary, Color(0xFF764BA2)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome, ${user?['name'] ?? 'User'}!',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  auth.isTeacher ? 'Mentor Dashboard' : 'Student Dashboard',
                  style: const TextStyle(color: Colors.white70, fontSize: 15),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Stats cards
          _buildStatsRow(),
          const SizedBox(height: 24),

          // My Projects
          const Text(
            'My Projects',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: kTextPrimary,
            ),
          ),
          const SizedBox(height: 12),
          if (_projects.isEmpty)
            _emptyCard(
              'No projects yet',
              'Create your first research project to get started.',
            )
          else
            ..._projects.take(5).map(_buildProjectCard),

          const SizedBox(height: 32),

          // Success Paper Repository
          const Text(
            'Success Paper Repository',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: kTextPrimary,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search success papers...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _search = v),
          ),
          const SizedBox(height: 12),
          if (_filteredPapers.isEmpty)
            _emptyCard(
              'No papers found',
              'Published success papers will appear here.',
            )
          else
            ..._filteredPapers.map(_buildPaperCard),
        ],
      ),
    );
  }

  List<dynamic> get _filteredPapers {
    if (_search.isEmpty) return _successPapers;
    final q = _search.toLowerCase();
    return _successPapers.where((p) {
      final title = (p['title'] ?? '').toString().toLowerCase();
      final field = (p['research_field'] ?? '').toString().toLowerCase();
      return title.contains(q) || field.contains(q);
    }).toList();
  }

  Widget _buildStatsRow() {
    final total = _projects.length;
    final approved = _projects.where((p) => p['status'] == 'approved').length;
    final pending = _projects
        .where((p) => p['status'] == 'pending_review')
        .length;
    final inProgress = _projects
        .where((p) => p['status'] == 'in_progress')
        .length;

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _statCard('Total Projects', '$total', Icons.folder_outlined, kPrimary),
        _statCard(
          'Approved',
          '$approved',
          Icons.check_circle_outlined,
          kSuccess,
        ),
        _statCard('Pending', '$pending', Icons.hourglass_empty, kWarning),
        _statCard('In Progress', '$inProgress', Icons.edit_outlined, kInfo),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return SizedBox(
      width: 180,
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
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    label,
                    style: const TextStyle(fontSize: 12, color: kTextSecondary),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProjectCard(dynamic project) {
    final status = project['status'] ?? 'draft';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: kPrimary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.description_outlined, color: kPrimary),
        ),
        title: Text(
          project['title'] ?? 'Untitled',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          project['research_field'] ?? '',
          style: const TextStyle(fontSize: 13),
        ),
        trailing: Chip(
          label: Text(
            statusLabel(status),
            style: TextStyle(color: statusColor(status), fontSize: 12),
          ),
          backgroundColor: statusColor(status).withValues(alpha: 0.1),
          side: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildPaperCard(dynamic paper) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: kSuccess.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.emoji_events_outlined, color: kSuccess),
        ),
        title: Text(
          paper['title'] ?? '',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          paper['research_field'] ?? '',
          style: const TextStyle(fontSize: 13),
        ),
        trailing: Text(
          paper['year']?.toString() ?? '',
          style: const TextStyle(color: kTextSecondary),
        ),
      ),
    );
  }

  Widget _emptyCard(String title, String subtitle) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const Icon(Icons.inbox_outlined, size: 48, color: kTextSecondary),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: kTextPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(color: kTextSecondary, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
