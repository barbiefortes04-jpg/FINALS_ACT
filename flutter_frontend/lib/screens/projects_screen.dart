import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../api_service.dart';
import '../theme.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  List<dynamic> _projects = [];
  bool _loading = true;
  String _statusFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.instance.getProjects();
      if (mounted)
        setState(() {
          _projects = data;
          _loading = false;
        });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<dynamic> get _filtered {
    if (_statusFilter == 'all') return _projects;
    return _projects.where((p) => p['status'] == _statusFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isStudent = auth.user?['role'] == 'student';

    return RefreshIndicator(
      onRefresh: _loadProjects,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Projects',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: kTextPrimary,
                  ),
                ),
              ),
              if (isStudent)
                ElevatedButton.icon(
                  onPressed: () => context.go('/projects/create'),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('New Project'),
                ),
            ],
          ),
          const SizedBox(height: 16),
          // Status filter chips
          Wrap(
            spacing: 8,
            children: [
              _filterChip('All', 'all'),
              _filterChip('Draft', 'draft'),
              _filterChip('In Progress', 'in_progress'),
              _filterChip('Pending Review', 'pending_review'),
              _filterChip('Approved', 'approved'),
              _filterChip('Completed', 'completed'),
            ],
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_filtered.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    const Icon(
                      Icons.folder_open_outlined,
                      size: 48,
                      color: kTextSecondary,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'No projects found',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Create a new project to get started.',
                      style: TextStyle(color: kTextSecondary, fontSize: 13),
                    ),
                    if (isStudent) ...[
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => context.go('/projects/create'),
                        child: const Text('Create Project'),
                      ),
                    ],
                  ],
                ),
              ),
            )
          else
            ..._filtered.map((p) => _projectCard(p)),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    final selected = _statusFilter == value;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _statusFilter = value),
      selectedColor: kPrimary.withValues(alpha: 0.15),
      checkmarkColor: kPrimary,
    );
  }

  Widget _projectCard(dynamic project) {
    final status = project['status'] ?? 'draft';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.go('/projects/${project['id']}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      project['title'] ?? 'Untitled',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: kTextPrimary,
                      ),
                    ),
                  ),
                  Chip(
                    label: Text(
                      statusLabel(status),
                      style: TextStyle(
                        color: statusColor(status),
                        fontSize: 12,
                      ),
                    ),
                    backgroundColor: statusColor(status).withValues(alpha: 0.1),
                    side: BorderSide.none,
                    padding: EdgeInsets.zero,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ],
              ),
              if (project['description'] != null) ...[
                const SizedBox(height: 8),
                Text(
                  project['description'],
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: kTextSecondary, fontSize: 13),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  if (project['research_field'] != null) ...[
                    const Icon(
                      Icons.science_outlined,
                      size: 14,
                      color: kTextSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      project['research_field'],
                      style: const TextStyle(
                        color: kTextSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                  if (project['deadline'] != null) ...[
                    const Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: kTextSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      project['deadline'],
                      style: const TextStyle(
                        color: kTextSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
