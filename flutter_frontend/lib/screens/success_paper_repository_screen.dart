import 'package:flutter/material.dart';
import '../api_service.dart';
import '../theme.dart';

class SuccessPaperRepositoryScreen extends StatefulWidget {
  const SuccessPaperRepositoryScreen({super.key});

  @override
  State<SuccessPaperRepositoryScreen> createState() =>
      _SuccessPaperRepositoryScreenState();
}

class _SuccessPaperRepositoryScreenState
    extends State<SuccessPaperRepositoryScreen> {
  List<dynamic> _papers = [];
  bool _loading = true;
  String _search = '';
  String _fieldFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadPapers();
  }

  Future<void> _loadPapers() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.instance.getSuccessPapers();
      if (mounted)
        setState(() {
          _papers = data;
          _loading = false;
        });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<String> get _fields {
    final set = <String>{};
    for (final p in _papers) {
      if (p['research_field'] != null &&
          p['research_field'].toString().isNotEmpty) {
        set.add(p['research_field']);
      }
    }
    return set.toList()..sort();
  }

  List<dynamic> get _filtered {
    var list = _papers;
    if (_fieldFilter != 'all') {
      list = list.where((p) => p['research_field'] == _fieldFilter).toList();
    }
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((p) {
        final title = (p['title'] ?? '').toString().toLowerCase();
        final field = (p['research_field'] ?? '').toString().toLowerCase();
        final authors = (p['authors'] ?? '').toString().toLowerCase();
        return title.contains(q) || field.contains(q) || authors.contains(q);
      }).toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadPapers,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Success Paper Repository',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: kTextPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Browse approved and published research papers',
            style: TextStyle(color: kTextSecondary),
          ),
          const SizedBox(height: 20),

          TextField(
            decoration: const InputDecoration(
              hintText: 'Search papers by title, field, or author...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _search = v),
          ),
          const SizedBox(height: 12),

          if (_fields.isNotEmpty)
            Wrap(
              spacing: 8,
              children: [
                _filterChip('All Fields', 'all'),
                ..._fields.map((f) => _filterChip(f, f)),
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
                      Icons.library_books_outlined,
                      size: 48,
                      color: kTextSecondary,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'No papers found',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Published success papers will appear here.',
                      style: TextStyle(color: kTextSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
            )
          else
            ..._filtered.map(_paperCard),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    final selected = _fieldFilter == value;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _fieldFilter = value),
      selectedColor: kPrimary.withValues(alpha: 0.15),
      checkmarkColor: kPrimary,
    );
  }

  Widget _paperCard(dynamic paper) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: kSuccess.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.emoji_events,
                    color: kSuccess,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    paper['title'] ?? '',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (paper['description'] != null)
              Text(
                paper['description'],
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: kTextSecondary, fontSize: 13),
              ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                if (paper['research_field'] != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.science_outlined,
                        size: 14,
                        color: kTextSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        paper['research_field'],
                        style: const TextStyle(
                          fontSize: 12,
                          color: kTextSecondary,
                        ),
                      ),
                    ],
                  ),
                if (paper['authors'] != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.people_outlined,
                        size: 14,
                        color: kTextSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        paper['authors'],
                        style: const TextStyle(
                          fontSize: 12,
                          color: kTextSecondary,
                        ),
                      ),
                    ],
                  ),
                if (paper['year'] != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        size: 14,
                        color: kTextSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        paper['year'].toString(),
                        style: const TextStyle(
                          fontSize: 12,
                          color: kTextSecondary,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
