import 'package:flutter/material.dart';
import '../theme.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  String _category = 'all';

  static const _faqs = [
    {
      'category': 'getting-started',
      'question': 'How do I create a new project?',
      'answer':
          'Navigate to the Projects page and click "New Project". Fill in the project title, description, research field, keywords, and deadline, then click "Create Project".',
    },
    {
      'category': 'getting-started',
      'question': 'How do I submit my research for review?',
      'answer':
          'Open your project detail page and use the Submissions tab to upload your latest work. Your mentor will be notified automatically.',
    },
    {
      'category': 'projects',
      'question': 'What do the project statuses mean?',
      'answer':
          'Draft: Initial stage, still being prepared.\nIn Progress: Actively being worked on.\nPending Review: Submitted for mentor review.\nApproved: Accepted by mentor.\nRevision Needed: Mentor requested changes.\nCompleted: Project finished and finalized.',
    },
    {
      'category': 'projects',
      'question': 'How do I track my project progress?',
      'answer':
          'Your Dashboard shows an overview of all your projects and their current statuses. Click on any project to see detailed progress, comments, and submissions.',
    },
    {
      'category': 'account',
      'question': 'How do I change my password?',
      'answer':
          'Go to your Profile page, scroll down to the "Change Password" section, enter your current password and new password, then click "Update Password".',
    },
    {
      'category': 'account',
      'question': 'What email domain should I use?',
      'answer':
          'All accounts must use the @spup.edu.ph email domain for registration and login.',
    },
    {
      'category': 'mentors',
      'question': 'How does the mentor review process work?',
      'answer':
          'Mentors can view assigned student projects, review submissions, provide feedback through comments, and update project status (approve, request revision, or reject).',
    },
    {
      'category': 'mentors',
      'question': 'How do I provide feedback on a student\'s work?',
      'answer':
          'Open the project detail page, go to the Comments tab, select the comment type (General, Feedback, or Revision), write your comment, and click Send.',
    },
  ];

  List<Map<String, String>> get _filteredFaqs {
    if (_category == 'all') return _faqs;
    return _faqs.where((faq) => faq['category'] == _category).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Help & FAQ',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: kTextPrimary,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Find answers to common questions',
          style: TextStyle(color: kTextSecondary),
        ),
        const SizedBox(height: 20),

        // Getting Started guide
        Card(
          color: kPrimary.withValues(alpha: 0.05),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.rocket_launch, color: kPrimary),
                    const SizedBox(width: 8),
                    const Text(
                      'Getting Started',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: kPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _step('1', 'Create an account using your @spup.edu.ph email'),
                _step(
                  '2',
                  'Navigate to Projects and create your research project',
                ),
                _step('3', 'Submit your work for mentor review'),
                _step(
                  '4',
                  'Track feedback and revisions in the project detail page',
                ),
                _step('5', 'Complete your project after final approval'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Category filter
        Wrap(
          spacing: 8,
          children: [
            _filterChip('All', 'all'),
            _filterChip('Getting Started', 'getting-started'),
            _filterChip('Projects', 'projects'),
            _filterChip('Account', 'account'),
            _filterChip('Mentors', 'mentors'),
          ],
        ),
        const SizedBox(height: 16),

        // FAQ list
        ..._filteredFaqs.map(
          (faq) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ExpansionTile(
              leading: const Icon(Icons.help_outline, color: kPrimary),
              title: Text(
                faq['question']!,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Text(
                    faq['answer']!,
                    style: const TextStyle(color: kTextSecondary, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _step(String num, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: kPrimary,
            child: Text(
              num,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    final selected = _category == value;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _category = value),
      selectedColor: kPrimary.withValues(alpha: 0.15),
      checkmarkColor: kPrimary,
    );
  }
}
