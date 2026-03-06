import 'package:flutter/material.dart';
import '../api_service.dart';
import '../theme.dart';

class AuditLogScreen extends StatefulWidget {
  const AuditLogScreen({super.key});

  @override
  State<AuditLogScreen> createState() => _AuditLogScreenState();
}

class _AuditLogScreenState extends State<AuditLogScreen> {
  List<dynamic> _logs = [];
  bool _loading = true;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.instance.getAuditLogs();
      if (mounted)
        setState(() {
          _logs = data;
          _loading = false;
        });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<dynamic> get _filtered {
    if (_search.isEmpty) return _logs;
    final q = _search.toLowerCase();
    return _logs.where((l) {
      final action = (l['action'] ?? '').toString().toLowerCase();
      final user = (l['user_name'] ?? '').toString().toLowerCase();
      return action.contains(q) || user.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadLogs,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Audit Log',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: kTextPrimary,
            ),
          ),
          const SizedBox(height: 16),

          // Stats
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _statCard(
                'Total Entries',
                '${_logs.length}',
                Icons.list_alt,
                kPrimary,
              ),
              _statCard('Today', '${_todayCount}', Icons.today, kInfo),
            ],
          ),
          const SizedBox(height: 16),

          TextField(
            decoration: const InputDecoration(
              hintText: 'Search logs...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _search = v),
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
            const Card(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Center(
                  child: Text(
                    'No audit logs found',
                    style: TextStyle(color: kTextSecondary),
                  ),
                ),
              ),
            )
          else
            ..._filtered.map(_logCard),
        ],
      ),
    );
  }

  int get _todayCount {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return _logs
        .where((l) => (l['created_at'] ?? '').toString().startsWith(today))
        .length;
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

  Widget _logCard(dynamic log) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE8EAF6),
          child: Icon(
            _actionIcon(log['action'] ?? ''),
            color: kPrimary,
            size: 20,
          ),
        ),
        title: Text(
          log['action'] ?? '',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (log['user_name'] != null)
              Text(
                'by ${log['user_name']}',
                style: const TextStyle(fontSize: 12),
              ),
            Text(
              log['created_at'] ?? '',
              style: const TextStyle(fontSize: 11, color: kTextSecondary),
            ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  IconData _actionIcon(String action) {
    final a = action.toLowerCase();
    if (a.contains('login')) return Icons.login;
    if (a.contains('create')) return Icons.add_circle_outline;
    if (a.contains('update') || a.contains('edit')) return Icons.edit;
    if (a.contains('delete')) return Icons.delete_outline;
    if (a.contains('approve')) return Icons.check_circle_outline;
    return Icons.history;
  }
}
