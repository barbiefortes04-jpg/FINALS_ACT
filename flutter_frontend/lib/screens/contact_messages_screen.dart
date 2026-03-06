import 'package:flutter/material.dart';
import '../api_service.dart';
import '../theme.dart';

class ContactMessagesScreen extends StatefulWidget {
  const ContactMessagesScreen({super.key});

  @override
  State<ContactMessagesScreen> createState() => _ContactMessagesScreenState();
}

class _ContactMessagesScreenState extends State<ContactMessagesScreen> {
  List<dynamic> _messages = [];
  bool _loading = true;
  String _statusFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.instance.getContactMessages();
      if (mounted)
        setState(() {
          _messages = data;
          _loading = false;
        });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<dynamic> get _filtered {
    if (_statusFilter == 'all') return _messages;
    return _messages.where((m) => m['status'] == _statusFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadMessages,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Contact Messages',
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
                'Total',
                '${_messages.length}',
                Icons.mail_outlined,
                kPrimary,
              ),
              _statCard(
                'Pending',
                '${_messages.where((m) => m['status'] == 'pending').length}',
                Icons.hourglass_empty,
                kWarning,
              ),
              _statCard(
                'Resolved',
                '${_messages.where((m) => m['status'] == 'resolved').length}',
                Icons.check_circle_outlined,
                kSuccess,
              ),
            ],
          ),
          const SizedBox(height: 16),

          Wrap(
            spacing: 8,
            children: [
              _filterChip('All', 'all'),
              _filterChip('Pending', 'pending'),
              _filterChip('In Progress', 'in_progress'),
              _filterChip('Resolved', 'resolved'),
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
            const Card(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Center(
                  child: Text(
                    'No messages found',
                    style: TextStyle(color: kTextSecondary),
                  ),
                ),
              ),
            )
          else
            ..._filtered.map(_messageCard),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return SizedBox(
      width: 160,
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

  Widget _messageCard(dynamic msg) {
    final status = msg['status'] ?? 'pending';
    final priority = msg['priority'] ?? 'normal';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    msg['subject'] ?? 'No Subject',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
                _priorityChip(priority),
                const SizedBox(width: 8),
                _statusChip(status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              msg['message'] ?? '',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: kTextSecondary, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.person_outlined,
                  size: 14,
                  color: kTextSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  msg['name'] ?? '',
                  style: const TextStyle(fontSize: 12, color: kTextSecondary),
                ),
                const SizedBox(width: 12),
                const Icon(
                  Icons.email_outlined,
                  size: 14,
                  color: kTextSecondary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    msg['email'] ?? '',
                    style: const TextStyle(fontSize: 12, color: kTextSecondary),
                  ),
                ),
                if (status != 'resolved')
                  TextButton(
                    onPressed: () => _showReplyDialog(msg),
                    child: const Text('Reply', style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _priorityChip(String priority) {
    Color color;
    switch (priority) {
      case 'high':
        color = kDanger;
        break;
      case 'medium':
        color = kWarning;
        break;
      default:
        color = kTextSecondary;
    }
    return Chip(
      label: Text(
        priority.toUpperCase(),
        style: TextStyle(fontSize: 10, color: color),
      ),
      backgroundColor: color.withValues(alpha: 0.1),
      side: BorderSide.none,
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  Widget _statusChip(String status) {
    Color color;
    switch (status) {
      case 'resolved':
        color = kSuccess;
        break;
      case 'in_progress':
        color = kInfo;
        break;
      default:
        color = kWarning;
    }
    return Chip(
      label: Text(
        status.replaceAll('_', ' ').toUpperCase(),
        style: TextStyle(fontSize: 10, color: color),
      ),
      backgroundColor: color.withValues(alpha: 0.1),
      side: BorderSide.none,
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  void _showReplyDialog(dynamic msg) {
    final reply = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Reply to ${msg['name']}'),
        content: TextField(
          controller: reply,
          decoration: const InputDecoration(
            labelText: 'Your response',
            alignLabelWithHint: true,
          ),
          maxLines: 4,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (reply.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              try {
                await ApiService.instance.updateContactMessage(
                  msg['id'].toString(),
                  {'status': 'resolved', 'response': reply.text.trim()},
                );
                await _loadMessages();
                if (mounted)
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('Reply sent!')));
              } catch (e) {
                if (mounted)
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Error: $e')));
              }
            },
            child: const Text('Send Reply'),
          ),
        ],
      ),
    );
  }
}
