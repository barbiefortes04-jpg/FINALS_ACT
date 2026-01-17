<template>
  <div class="privacy-container">
    <div class="privacy-header">
      <h1>Privacy Policy</h1>
      <p>Effective Date: January 2026</p>
    </div>

    <div class="privacy-content">
      <!-- Introduction -->
      <section class="policy-section">
        <h2>1. Introduction</h2>
        <p>
          The Student Research Management System ("System") is committed to protecting your privacy and ensuring you have a positive experience on our platform. This Privacy Policy explains how we collect, use, disclose, and safeguard your information in accordance with the Data Protection Act (DPA) 2012.
        </p>
      </section>

      <!-- Data Collection -->
      <section class="policy-section">
        <h2>2. Information We Collect</h2>
        <p>We collect the following types of information:</p>
        <ul class="policy-list">
          <li>
            <strong>Account Information:</strong> Name, email address, password, phone number, and role (Student, Teacher, Administrator)
          </li>
          <li>
            <strong>Project Information:</strong> Project titles, descriptions, research fields, and submission details
          </li>
          <li>
            <strong>Submission Data:</strong> Uploaded documents, version history, and file metadata
          </li>
          <li>
            <strong>Communication Data:</strong> Comments, feedback, and messages between users
          </li>
          <li>
            <strong>Activity Logs:</strong> System usage patterns, login times, and actions performed
          </li>
          <li>
            <strong>Technical Data:</strong> IP address, browser type, device type, and operating system
          </li>
        </ul>
      </section>

      <!-- Data Usage -->
      <section class="policy-section">
        <h2>3. How We Use Your Information</h2>
        <p>We use collected information for the following purposes:</p>
        <ul class="policy-list">
          <li>To provide and maintain the System's functionality</li>
          <li>To authenticate users and prevent unauthorized access</li>
          <li>To facilitate communication between students and mentors</li>
          <li>To track project progress and maintain audit logs</li>
          <li>To generate system reports and analytics</li>
          <li>To comply with legal and regulatory requirements</li>
          <li>To improve system security and performance</li>
          <li>To investigate and resolve technical issues</li>
        </ul>
      </section>

      <!-- Data Protection -->
      <section class="policy-section">
        <h2>4. Data Protection & Security</h2>
        <p>
          We implement appropriate technical and organizational measures to protect your information against unauthorized access, alteration, disclosure, or destruction, including:
        </p>
        <ul class="policy-list">
          <li>Encryption of data in transit (HTTPS/TLS)</li>
          <li>Secure authentication using JWT tokens</li>
          <li>Role-based access control</li>
          <li>Regular security audits and updates</li>
          <li>Restricted access to personal data on a need-to-know basis</li>
          <li>Comprehensive audit logging of all system activities</li>
        </ul>
      </section>

      <!-- Data Retention -->
      <section class="policy-section">
        <h2>5. Data Retention</h2>
        <p>
          We retain your information for as long as necessary to provide our services and fulfill the purposes outlined in this policy. Specifically:
        </p>
        <ul class="policy-list">
          <li>Account information is retained while your account is active</li>
          <li>Project and submission data is retained for archival purposes (minimum 5 years)</li>
          <li>Audit logs are retained for compliance purposes (minimum 7 years)</li>
          <li>Upon account deletion, personal data is removed within 30 days</li>
        </ul>
      </section>

      <!-- User Rights -->
      <section class="policy-section">
        <h2>6. Your Rights (DPA 2012 Compliance)</h2>
        <p>Under the Data Protection Act 2012, you have the right to:</p>
        <ul class="policy-list">
          <li>Access your personal data and request a copy</li>
          <li>Correct inaccurate or incomplete information</li>
          <li>Request deletion of your data (right to be forgotten)</li>
          <li>Restrict processing of your information</li>
          <li>Request data portability in machine-readable format</li>
          <li>Withdraw consent for data processing</li>
          <li>Lodge a complaint with the data protection authority</li>
        </ul>
        <p>
          To exercise these rights, contact us at the email address provided below.
        </p>
      </section>

      <!-- Data Sharing -->
      <section class="policy-section">
        <h2>7. Data Sharing</h2>
        <p>
          We do not sell, trade, or share your personal information with third parties except:
        </p>
        <ul class="policy-list">
          <li>With administrators who need access to system data</li>
          <li>With mentors who are assigned to review your projects</li>
          <li>When required by law or legal process</li>
          <li>To protect the rights, privacy, or safety of our users</li>
        </ul>
      </section>

      <!-- Cookies -->
      <section class="policy-section">
        <h2>8. Cookies & Tracking</h2>
        <p>
          We use browser storage (localStorage) to store your authentication tokens and session information. This allows us to keep you logged in and remember your preferences. You can clear this data from your browser settings at any time.
        </p>
      </section>

      <!-- Children's Privacy -->
      <section class="policy-section">
        <h2>9. Children's Privacy</h2>
        <p>
          This System is intended for use by students, faculty, and administrators at our institution. We do not knowingly collect information from children under 18 without parental consent. If we become aware of such collection, we will take immediate steps to delete such information.
        </p>
      </section>

      <!-- Third-Party Services -->
      <section class="policy-section">
        <h2>10. Third-Party Services</h2>
        <p>
          Our System may link to or integrate with third-party services. We are not responsible for the privacy practices of these services. Please review their privacy policies separately.
        </p>
      </section>

      <!-- Policy Changes -->
      <section class="policy-section">
        <h2>11. Changes to This Privacy Policy</h2>
        <p>
          We may update this Privacy Policy from time to time. We will notify you of significant changes via email or through the System. Your continued use of the System constitutes your acceptance of the updated policy.
        </p>
      </section>

      <!-- Contact -->
      <section class="policy-section contact-section">
        <h2>12. Contact Us</h2>
        <p>
          If you have questions about this Privacy Policy or our privacy practices, please contact us:
        </p>
        <div class="contact-info">
          <p><strong>Email:</strong> privacy@spup.edu.ph</p>
          <p><strong>Address:</strong> Sistema ng Pang-araw-araw Pangangailangan University (SPUP)</p>
          <p><strong>Data Protection Officer:</strong> dpo@spup.edu.ph</p>
        </div>
        <router-link to="/contact" class="btn-link">Contact Support</router-link>
      </section>

      <!-- Compliance Notice -->
      <section class="policy-section compliance-notice">
        <h3>DPA 2012 Compliance Notice</h3>
        <p>
          This System complies with the Data Protection Act 2012 and its implementing rules and regulations. We are committed to protecting your personal data and respecting your privacy rights.
        </p>
      </section>
    </div>
  </div>
</template>

<script>
export default {
  name: 'PrivacyPolicy'
}
</script>

<style scoped>
.privacy-container {
  max-width: 900px;
  margin: 0 auto;
  padding: 20px;
}

.privacy-header {
  text-align: center;
  margin-bottom: 40px;
}

.privacy-header h1 {
  font-size: 32px;
  color: #333;
  margin: 0 0 10px 0;
}

.privacy-header p {
  font-size: 14px;
  color: #999;
  margin: 0;
}

.privacy-content {
  background: white;
  padding: 30px;
  border-radius: 8px;
  line-height: 1.8;
}

.policy-section {
  margin-bottom: 35px;
}

.policy-section h2 {
  font-size: 20px;
  color: #333;
  margin: 0 0 15px 0;
  padding-bottom: 10px;
  border-bottom: 2px solid #f0f0f0;
}

.policy-section h3 {
  font-size: 16px;
  color: #333;
  margin: 0 0 10px 0;
}

.policy-section p {
  color: #666;
  margin: 0 0 15px 0;
  font-size: 15px;
}

.policy-list {
  list-style: none;
  padding: 0;
  margin: 15px 0;
}

.policy-list li {
  padding: 10px 0 10px 25px;
  color: #666;
  font-size: 15px;
  position: relative;
  margin: 0;
}

.policy-list li:before {
  content: '';
  position: absolute;
  left: 0;
  top: 16px;
  width: 6px;
  height: 6px;
  background: #667eea;
  border-radius: 50%;
}

.contact-info {
  background: #f9f9f9;
  padding: 20px;
  border-radius: 6px;
  margin: 20px 0;
}

.contact-info p {
  margin: 10px 0;
  color: #333;
}

.compliance-notice {
  background: white;
  padding: 20px;
  border-left: 4px solid #667eea;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
  border-top: 1px solid #e0e0e0;
}

.compliance-notice p {
  color: #667eea;
  font-weight: 500;
}

.btn-link {
  display: inline-block;
  padding: 10px 20px;
  background: #667eea;
  color: white;
  text-decoration: none;
  border-radius: 5px;
  font-weight: 600;
  font-size: 14px;
  transition: background 0.3s;
  margin-top: 15px;
}

.btn-link:hover {
  background: #5568d3;
}

@media (max-width: 768px) {
  .privacy-container {
    padding: 15px;
  }

  .privacy-header h1 {
    font-size: 24px;
  }

  .privacy-content {
    padding: 20px;
  }

  .policy-section h2 {
    font-size: 18px;
  }

  .policy-list li {
    font-size: 14px;
  }
}
</style>
