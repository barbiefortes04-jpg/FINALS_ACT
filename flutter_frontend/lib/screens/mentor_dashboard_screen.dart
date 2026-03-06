import 'package:flutter/material.dart';
import '../api_service.dart';
import '../theme.dart';

class MentorDashboardScreen extends StatefulWidget {
  const MentorDashboardScreen({super.key});

  @override
  State<MentorDashboardScreen> createState() => _MentorDashboardScreenState();
}

class _MentorDashboardScreenState extends State<MentorDashboardScreen>
    with SingleTickerProviderStateMixin {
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

  List<dynamic> get _pendingReview =>
      _projects.where((p) => p['status'] == 'pending_review').toList();
  List<dynamic> get _allStudentProjects => _projects;

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Mentor Dashboard',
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
                'Total Projects',
                '${_projects.length}',
                Icons.folder_outlined,
                kPrimary,
              ),
              _statCard(
                'Pending Review',
                '${_pendingReview.length}',
                Icons.hourglass_empty,
                kWarning,
              ),
              _statCard(
                'Approved',
                '${_projects.where((p) => p['status'] == 'approved').length}',
                Icons.check_circle_outlined,
                kSuccess,
              ),
              _statCard(
                'Completed',
                '${_projects.where((p) => p['status'] == 'completed').length}',
                Icons.done_all,
                kInfo,
              ),
            ],
          ),
          const SizedBox(height: 24),

          TabBar(
            controller: _tabController,
            labelColor: kPrimary,
            unselectedLabelColor: kTextSecondary,
            tabs: const [
              Tab(text: 'My Students'),
              Tab(text: 'Pending Review'),
              Tab(text: 'Recent Activity'),
            ],
          ),
          SizedBox(
            height: 400,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildStudentsTab(),
                _buildPendingTab(),
                _buildActivityTab(),
              ],
            ),
          ),
        ],
      ),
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

  Widget _buildStudentsTab() {
    if (_allStudentProjects.isEmpty) {
      return const Center(
        child: Text(
          'No student projects assigned',
          style: TextStyle(color: kTextSecondary),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: _allStudentProjects.length,
      itemBuilder: (ctx, i) {
        final p = _allStudentProjects[i];
        final status = p['status'] ?? 'draft';
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: kPrimary.withValues(alpha: 0.1),
              child: Text(
                (p['student_name'] ?? 'S')[0].toUpperCase(),
                style: const TextStyle(
                  color: kPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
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

  Widget _buildPendingTab() {
    if (_pendingReview.isEmpty) {
      return const Center(
        child: Text(
          'No pending reviews',
          style: TextStyle(color: kTextSecondary),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: _pendingReview.length,
      itemBuilder: (ctx, i) {
        final p = _pendingReview[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: const Icon(Icons.rate_review_outlined, color: kWarning),
            title: Text(
              p['title'] ?? '',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              p['student_name'] ?? '',
              style: const TextStyle(fontSize: 13),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: kTextSecondary,
            ),
          ),
        );
      },
    );
  }

  Widget _buildActivityTab() {
    return const Center(
      child: Text(
        'Recent activity will appear here',
        style: TextStyle(color: kTextSecondary),
      ),
    );
  }
}
