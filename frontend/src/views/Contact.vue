<template>
  <div class="contact-container">
    <div class="contact-header">
      <h1>Contact Support</h1>
      <p>Report issues, request features, or get help from our support team</p>
    </div>

    <div class="contact-content">
      <!-- Success Message -->
      <div v-if="showSuccess" class="success-message">
        <p>Your message has been sent successfully! Our support team will review it shortly.</p>
        <button @click="resetForm" class="btn-secondary">Send Another Message</button>
      </div>

      <!-- Contact Form -->
      <div v-if="!showSuccess" class="contact-form-wrapper">
        <form @submit.prevent="submitContact" class="contact-form">
          <!-- Contact Type -->
          <div class="form-group">
            <label for="contact-type">Contact Type *</label>
            <select v-model="form.contact_type" id="contact-type" required>
              <option value="">Select type...</option>
              <option value="bug_report">Bug Report</option>
              <option value="feature_request">Feature Request</option>
              <option value="general_support">General Support</option>
              <option value="account_issue">Account Issue</option>
              <option value="technical_help">Technical Help</option>
              <option value="privacy_concern">Privacy Concern</option>
              <option value="other">Other</option>
            </select>
          </div>

          <!-- Subject -->
          <div class="form-group">
            <label for="subject">Subject *</label>
            <input
              v-model="form.subject"
              id="subject"
              type="text"
              placeholder="Brief description of your issue"
              required
            />
          </div>

          <!-- Priority -->
          <div class="form-group">
            <label for="priority">Priority</label>
            <select v-model="form.priority" id="priority">
              <option value="normal">Normal</option>
              <option value="high">High</option>
              <option value="urgent">Urgent</option>
            </select>
          </div>

          <!-- Category -->
          <div class="form-group">
            <label for="category">Category</label>
            <select v-model="form.category" id="category">
              <option value="">General</option>
              <option value="account">Account & Login</option>
              <option value="projects">Projects</option>
              <option value="submissions">Submissions</option>
              <option value="feedback">Feedback & Comments</option>
              <option value="archive">Archive & Reports</option>
              <option value="technical">Technical Issues</option>
            </select>
          </div>

          <!-- Message -->
          <div class="form-group">
            <label for="message">Message *</label>
            <textarea
              v-model="form.message"
              id="message"
              placeholder="Please provide detailed information about your issue or request"
              rows="6"
              required
            ></textarea>
          </div>

          <!-- Email -->
          <div class="form-group">
            <label for="email">Email Address *</label>
            <input
              v-model="form.email"
              id="email"
              type="email"
              :placeholder="userEmail || 'your@email.com'"
              required
            />
          </div>

          <!-- Phone (Optional) -->
          <div class="form-group">
            <label for="phone">Phone Number (Optional)</label>
            <input
              v-model="form.phone"
              id="phone"
              type="tel"
              placeholder="Your phone number"
            />
          </div>

          <!-- Checkbox for follow-up -->
          <div class="form-group checkbox">
            <input
              v-model="form.want_followup"
              id="followup"
              type="checkbox"
            />
            <label for="followup">I would like the support team to follow up with me</label>
          </div>

          <!-- Submit Button -->
          <div class="form-actions">
            <button type="submit" class="btn-primary btn-large" :disabled="isSubmitting">
              {{ isSubmitting ? 'Sending...' : 'Send Message' }}
            </button>
            <router-link to="/dashboard" class="btn-secondary">Back to Papers</router-link>
          </div>

          <!-- Error Message -->
          <div v-if="errorMessage" class="error-message">
            {{ errorMessage }}
          </div>
        </form>

        <!-- Quick Links Sidebar -->
        <div class="quick-links">
          <h3>Need Quick Help?</h3>
          <ul>
            <li><router-link to="/help">View FAQ</router-link></li>
            <li><router-link to="/help">Getting Started Guide</router-link></li>
            <li><router-link to="/privacy-policy">Privacy Policy</router-link></li>
          </ul>

          <h3>Contact Information</h3>
          <div class="contact-info">
            <p><strong>Email:</strong> support@spup.edu.ph</p>
            <p><strong>Response Time:</strong> Within 24-48 hours</p>
            <p><strong>Hours:</strong> Monday - Friday, 9 AM - 5 PM</p>
          </div>

          <h3>For Emergencies</h3>
          <p>If you're experiencing a critical system issue, contact your administrator immediately.</p>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import { ref } from 'vue'
import { useAuthStore } from '@/stores/auth'
import api from '@/api/axios'

export default {
  name: 'Contact',
  setup() {
    const authStore = useAuthStore()
    const showSuccess = ref(false)
    const isSubmitting = ref(false)
    const errorMessage = ref('')

    const form = ref({
      contact_type: '',
      subject: '',
      priority: 'normal',
      category: '',
      message: '',
      email: authStore.user?.email || '',
      phone: '',
      want_followup: true
    })

    const userEmail = ref(authStore.user?.email || '')

    const submitContact = async () => {
      if (!form.value.subject || !form.value.message || !form.value.email) {
        errorMessage.value = 'Please fill in all required fields'
        return
      }

      isSubmitting.value = true
      errorMessage.value = ''

      try {
        await api.post('/contact', {
          ...form.value,
          submitted_at: new Date().toISOString()
        })
        showSuccess.value = true
      } catch (error) {
        errorMessage.value = error.response?.data?.message || 'Failed to send message. Please try again.'
      } finally {
        isSubmitting.value = false
      }
    }

    const resetForm = () => {
      form.value = {
        contact_type: '',
        subject: '',
        priority: 'normal',
        category: '',
        message: '',
        email: authStore.user?.email || '',
        phone: '',
        want_followup: true
      }
      showSuccess.value = false
      errorMessage.value = ''
    }

    return {
      form,
      userEmail,
      showSuccess,
      isSubmitting,
      errorMessage,
      submitContact,
      resetForm
    }
  }
}
</script>

<style scoped>
.contact-container {
  max-width: 1000px;
  margin: 0 auto;
  padding: 20px;
}

.contact-header {
  text-align: center;
  margin-bottom: 40px;
}

.contact-header h1 {
  font-size: 32px;
  color: #333;
  margin: 0 0 10px 0;
}

.contact-header p {
  font-size: 16px;
  color: #666;
  margin: 0;
}

.contact-content {
  display: grid;
  grid-template-columns: 1fr 300px;
  gap: 30px;
}

.success-message {
  background: #d4edda;
  border-left: 4px solid #28a745;
  color: #155724;
  padding: 20px;
  border-radius: 6px;
  text-align: center;
}

.success-message p {
  margin: 0 0 15px 0;
  font-size: 16px;
}

.contact-form-wrapper {
  display: contents;
}

.contact-form {
  background: white;
  padding: 30px;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

.form-group {
  margin-bottom: 20px;
}

.form-group label {
  display: block;
  font-weight: 600;
  margin-bottom: 8px;
  color: #333;
  font-size: 14px;
}

.form-group input,
.form-group select,
.form-group textarea {
  width: 100%;
  padding: 10px 12px;
  border: 1px solid #ddd;
  border-radius: 5px;
  font-size: 14px;
  font-family: inherit;
}

.form-group input:focus,
.form-group select:focus,
.form-group textarea:focus {
  outline: none;
  border-color: #667eea;
  box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
}

.form-group textarea {
  resize: vertical;
}

.form-group.checkbox {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-top: 15px;
}

.form-group.checkbox input {
  width: auto;
  margin: 0;
}

.form-group.checkbox label {
  margin: 0;
  font-weight: 500;
}

.form-actions {
  display: flex;
  gap: 10px;
  margin-top: 25px;
}

.btn-primary,
.btn-secondary {
  padding: 12px 24px;
  border: none;
  border-radius: 5px;
  cursor: pointer;
  font-weight: 600;
  font-size: 14px;
  transition: all 0.3s;
  text-decoration: none;
  display: inline-block;
  text-align: center;
}

.btn-primary {
  background: #667eea;
  color: white;
}

.btn-primary:hover:not(:disabled) {
  background: #5568d3;
}

.btn-primary:disabled {
  background: #999;
  cursor: not-allowed;
}

.btn-secondary {
  background: #e0e0e0;
  color: #333;
}

.btn-secondary:hover {
  background: #d0d0d0;
}

.btn-large {
  padding: 14px 32px;
  font-size: 15px;
}

.error-message {
  background: #f8d7da;
  border-left: 4px solid #f5c6cb;
  color: #721c24;
  padding: 15px;
  border-radius: 5px;
  margin-top: 15px;
  font-size: 14px;
}

.quick-links {
  background: white;
  padding: 25px;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
  height: fit-content;
}

.quick-links h3 {
  font-size: 15px;
  color: #333;
  margin: 0 0 15px 0;
  padding-bottom: 10px;
  border-bottom: 2px solid #f0f0f0;
}

.quick-links ul {
  list-style: none;
  padding: 0;
  margin: 0 0 25px 0;
}

.quick-links li {
  margin: 10px 0;
}

.quick-links a {
  color: #667eea;
  text-decoration: none;
  font-size: 14px;
  transition: color 0.3s;
}

.quick-links a:hover {
  color: #5568d3;
  text-decoration: underline;
}

.contact-info {
  font-size: 13px;
  color: #666;
}

.contact-info p {
  margin: 8px 0;
  line-height: 1.5;
}

.contact-info strong {
  color: #333;
}

@media (max-width: 768px) {
  .contact-container {
    padding: 15px;
  }

  .contact-header h1 {
    font-size: 24px;
  }

  .contact-content {
    grid-template-columns: 1fr;
  }

  .quick-links {
    order: -1;
  }

  .form-actions {
    flex-direction: column;
  }

  .btn-primary,
  .btn-secondary {
    width: 100%;
  }
}
</style>
