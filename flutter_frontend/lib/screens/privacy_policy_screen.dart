import 'package:flutter/material.dart';
import '../theme.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Privacy Policy',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: kTextPrimary,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Data Privacy Act of 2012 (Republic Act No. 10173)',
          style: TextStyle(color: kTextSecondary),
        ),
        const SizedBox(height: 24),
        _section(
          '1. Introduction',
          'This Privacy Policy explains how the Student Research Management System collects, uses, and protects your personal information in accordance with the Data Privacy Act of 2012 (Republic Act No. 10173) of the Philippines.',
        ),
        _section(
          '2. Information We Collect',
          'We collect the following personal information:\n• Full name\n• Email address (@spup.edu.ph)\n• Student ID (for students)\n• Department\n• Phone number\n• Role (student, teacher, admin)\n• Research project data and submissions',
        ),
        _section(
          '3. Purpose of Data Collection',
          'Your personal information is collected and processed for the following purposes:\n• Account creation and authentication\n• Research project management and tracking\n• Communication between students and mentors\n• Academic record keeping\n• System administration and security',
        ),
        _section(
          '4. Legal Basis for Processing',
          'We process your personal data based on:\n• Your consent when creating an account\n• Legitimate educational interest of SPUP\n• Compliance with academic requirements',
        ),
        _section(
          '5. Data Storage and Security',
          'We implement appropriate technical and organizational measures to protect your personal data against unauthorized access, alteration, disclosure, or destruction. Data is stored securely and access is restricted to authorized personnel only.',
        ),
        _section(
          '6. Data Sharing',
          'Your personal information may be shared with:\n• Your assigned mentor/teacher\n• System administrators\n• Academic department heads (when required)\n\nWe do not sell or share your data with third parties for commercial purposes.',
        ),
        _section(
          '7. Data Retention',
          'Personal data is retained for the duration of your enrollment or employment at SPUP, plus a reasonable period thereafter for academic record-keeping purposes.',
        ),
        _section(
          '8. Your Rights',
          'Under the Data Privacy Act of 2012, you have the right to:\n• Be informed about data collection\n• Access your personal data\n• Object to data processing\n• Request correction of inaccurate data\n• Request erasure or blocking of data\n• File a complaint with the National Privacy Commission',
        ),
        _section(
          '9. Cookies and Tracking',
          'This system uses authentication tokens and local storage to maintain your session. No third-party tracking cookies are used.',
        ),
        _section(
          '10. Children\'s Privacy',
          'This system is designed for college-level students and educational staff. We do not knowingly collect personal information from minors under 18 without parental consent.',
        ),
        _section(
          '11. Changes to This Policy',
          'We may update this Privacy Policy from time to time. Users will be notified of significant changes through the system.',
        ),
        _section(
          '12. Contact Information',
          'For privacy concerns or data-related requests, contact the system administrator through the Contact page or email privacy@spup.edu.ph.',
        ),
        const SizedBox(height: 24),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: kPrimary),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'This privacy policy is compliant with the Data Privacy Act of 2012 (RA 10173) and its Implementing Rules and Regulations.',
                    style: TextStyle(fontSize: 13, color: kTextSecondary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _section(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: kPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                content,
                style: const TextStyle(color: kTextSecondary, height: 1.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
