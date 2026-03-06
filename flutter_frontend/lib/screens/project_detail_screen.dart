import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../api_service.dart';
import '../theme.dart';

class ProjectDetailScreen extends StatefulWidget {
  final String projectId;
  const ProjectDetailScreen({super.key, required this.projectId});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen>
    with SingleTickerProviderStateMixin {
  Map<String, dynamic>? _project;
  bool _loading = true;
  late TabController _tabController;
  final _commentCtrl = TextEditingController();
  String _commentType = 'general';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadProject();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProject() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.instance.getProject(widget.projectId);
      if (mounted)
        setState(() {
          _project = data;
          _loading = false;
        });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_project == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: kTextSecondary),
            const SizedBox(height: 12),
            const Text('Project not found'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => context.go('/projects'),
              child: const Text('Back to Projects'),
            ),
          ],
        ),
      );
    }

    final p = _project!;
    final status = p['status'] ?? 'draft';
    final auth = context.watch<AuthProvider>();
    final isTeacher = auth.isTeacher || auth.isAdmin;

    return RefreshIndicator(
      onRefresh: _loadProject,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Header
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go('/projects'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  p['title'] ?? '',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: kTextPrimary,
                  ),
                ),
              ),
              Chip(
                label: Text(
                  statusLabel(status),
                  style: TextStyle(
                    color: statusColor(status),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                backgroundColor: statusColor(status).withValues(alpha: 0.1),
                side: BorderSide.none,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Info grid
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Wrap(
                spacing: 24,
                runSpacing: 16,
                children: [
                  _infoItem(
                    Icons.science_outlined,
                    'Research Field',
                    p['research_field'] ?? '-',
                  ),
                  _infoItem(
                    Icons.calendar_today,
                    'Deadline',
                    p['deadline'] ?? '-',
                  ),
                  _infoItem(
                    Icons.person_outlined,
                    'Student',
                    p['student_name'] ?? '-',
                  ),
                  if (p['mentor_name'] != null)
                    _infoItem(
                      Icons.school_outlined,
                      'Mentor',
                      p['mentor_name'],
                    ),
                  if (p['keywords'] != null)
                    _infoItem(Icons.label_outlined, 'Keywords', p['keywords']),
                ],
              ),
            ),
          ),
          if (p['description'] != null) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      p['description'],
                      style: const TextStyle(
                        color: kTextSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),

          // Mentor actions
          if (isTeacher) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Mentor Actions',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (status == 'pending_review') ...[
                          ElevatedButton.icon(
                            onPressed: () => _updateStatus('approved'),
                            icon: const Icon(Icons.check, size: 18),
                            label: const Text('Approve'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kSuccess,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _updateStatus('revision_needed'),
                            icon: const Icon(Icons.edit, size: 18),
                            label: const Text('Request Revision'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kWarning,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _updateStatus('rejected'),
                            icon: const Icon(Icons.close, size: 18),
                            label: const Text('Reject'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kDanger,
                            ),
                          ),
                        ],
                        if (status == 'approved')
                          ElevatedButton.icon(
                            onPressed: () => _updateStatus('completed'),
                            icon: const Icon(Icons.done_all, size: 18),
                            label: const Text('Mark Complete'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kSuccess,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Tabs
          TabBar(
            controller: _tabController,
            labelColor: kPrimary,
            unselectedLabelColor: kTextSecondary,
            tabs: const [
              Tab(text: 'Submissions'),
              Tab(text: 'Comments'),
              Tab(text: 'Activity'),
            ],
          ),
          SizedBox(
            height: 400,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildSubmissionsTab(p),
                _buildCommentsTab(p),
                _buildActivityTab(p),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoItem(IconData icon, String label, String value) {
    return SizedBox(
      width: 200,
      child: Row(
        children: [
          Icon(icon, size: 18, color: kTextSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: kTextSecondary),
                ),
                Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmissionsTab(Map<String, dynamic> p) {
    final submissions = (p['submissions'] as List?) ?? [];
    if (submissions.isEmpty) {
      return const Center(
        child: Text(
          'No submissions yet',
          style: TextStyle(color: kTextSecondary),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: submissions.length,
      itemBuilder: (ctx, i) {
        final s = submissions[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: const Icon(Icons.upload_file, color: kPrimary),
            title: Text(s['title'] ?? 'Submission ${i + 1}'),
            subtitle: Text(
              s['submitted_at'] ?? '',
              style: const TextStyle(fontSize: 12),
            ),
            trailing: Chip(
              label: Text(
                s['status'] ?? 'submitted',
                style: const TextStyle(fontSize: 11),
              ),
              backgroundColor: kPrimary.withValues(alpha: 0.1),
              side: BorderSide.none,
            ),
          ),
        );
      },
    );
  }

  Widget _buildCommentsTab(Map<String, dynamic> p) {
    final comments = (p['comments'] as List?) ?? [];
    return Column(
      children: [
        Expanded(
          child: comments.isEmpty
              ? const Center(
                  child: Text(
                    'No comments yet',
                    style: TextStyle(color: kTextSecondary),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemCount: comments.length,
                  itemBuilder: (ctx, i) {
                    final c = comments[i];
                    final type = c['type'] ?? 'general';
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: commentTypeColor(
                            type,
                          ).withValues(alpha: 0.15),
                          child: Icon(
                            Icons.comment,
                            color: commentTypeColor(type),
                            size: 18,
                          ),
                        ),
                        title: Text(
                          c['user_name'] ?? 'Unknown',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(c['content'] ?? ''),
                        trailing: Text(
                          type,
                          style: TextStyle(
                            fontSize: 11,
                            color: commentTypeColor(type),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
        // Comment input
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              DropdownButton<String>(
                value: _commentType,
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(value: 'general', child: Text('General')),
                  DropdownMenuItem(value: 'feedback', child: Text('Feedback')),
                  DropdownMenuItem(value: 'revision', child: Text('Revision')),
                ],
                onChanged: (v) => setState(() => _commentType = v!),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _commentCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Add a comment...',
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.send, color: kPrimary),
                onPressed: _postComment,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActivityTab(Map<String, dynamic> p) {
    final activities = (p['activity_log'] as List?) ?? [];
    if (activities.isEmpty) {
      return const Center(
        child: Text('No activity yet', style: TextStyle(color: kTextSecondary)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: activities.length,
      itemBuilder: (ctx, i) {
        final a = activities[i];
        return ListTile(
          leading: const CircleAvatar(
            backgroundColor: Color(0xFFE8EAF6),
            child: Icon(Icons.history, color: kPrimary, size: 18),
          ),
          title: Text(a['action'] ?? '', style: const TextStyle(fontSize: 14)),
          subtitle: Text(
            a['created_at'] ?? '',
            style: const TextStyle(fontSize: 12),
          ),
        );
      },
    );
  }

  Future<void> _updateStatus(String newStatus) async {
    try {
      await ApiService.instance.updateProjectStatus(
        widget.projectId,
        newStatus,
      );
      await _loadProject();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _postComment() async {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;
    try {
      await ApiService.instance.addComment(
        widget.projectId,
        text,
        type: _commentType,
      );
      _commentCtrl.clear();
      await _loadProject();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }
}
