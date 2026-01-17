<template>
  <div class="contact-messages-container">
    <!-- Header -->
    <div class="messages-header">
      <div>
        <h1>Contact Messages</h1>
        <p class="subtitle">User inquiries and support requests</p>
      </div>
      <div class="header-stats">
        <div class="stat">
          <span class="stat-label">Total</span>
          <span class="stat-value">{{ totalMessages }}</span>
        </div>
        <div class="stat">
          <span class="stat-label">Pending</span>
          <span class="stat-value pending">{{ pendingMessages }}</span>
        </div>
        <div class="stat">
          <span class="stat-label">Urgent</span>
          <span class="stat-value urgent">{{ urgentMessages }}</span>
        </div>
      </div>
    </div>

    <!-- Filters -->
    <div class="filters-section">
      <div class="filter-group">
        <label>Filter by Status:</label>
        <select v-model="selectedStatus">
          <option value="">All Statuses</option>
          <option value="pending">Pending</option>
          <option value="responded">Responded</option>
          <option value="resolved">Resolved</option>
        </select>
      </div>

      <div class="filter-group">
        <label>Filter by Priority:</label>
        <select v-model="selectedPriority">
          <option value="">All Priorities</option>
          <option value="normal">Normal</option>
          <option value="high">High</option>
          <option value="urgent">Urgent</option>
        </select>
      </div>

      <div class="filter-group">
        <label>Filter by Type:</label>
        <select v-model="selectedType">
          <option value="">All Types</option>
          <option value="bug_report">Bug Report</option>
          <option value="feature_request">Feature Request</option>
          <option value="general_support">General Support</option>
          <option value="account_issue">Account Issue</option>
          <option value="technical_help">Technical Help</option>
          <option value="privacy_concern">Privacy Concern</option>
        </select>
      </div>

      <button class="clear-btn" @click="clearFilters" v-if="selectedStatus || selectedPriority || selectedType">
        Clear Filters
      </button>
    </div>

    <!-- Loading State -->
    <div class="loading" v-if="loading">
      <p>Loading contact messages...</p>
    </div>

    <!-- Error State -->
    <div class="error-message" v-if="error">
      {{ error }}
      <button @click="loadMessages">Retry</button>
    </div>

    <!-- Empty State -->
    <div class="empty-state" v-if="!loading && !error && filteredMessages.length === 0">
      <p>No contact messages found matching your filters.</p>
    </div>

    <!-- Messages List -->
    <div class="messages-list" v-if="!loading && !error && filteredMessages.length > 0">
      <div 
        v-for="message in filteredMessages" 
        :key="message.id"
        class="message-card"
        :class="{
          'status-pending': message.status === 'pending',
          'status-responded': message.status === 'responded',
          'status-resolved': message.status === 'resolved',
          'priority-urgent': message.priority === 'urgent',
          'priority-high': message.priority === 'high'
        }"
      >
        <!-- Header -->
        <div class="message-header">
          <div class="header-left">
            <h3>{{ message.subject }}</h3>
            <div class="meta-tags">
              <span class="type-badge" :class="`type-${message.contact_type}`">
                {{ formatType(message.contact_type) }}
              </span>
              <span class="status-badge" :class="`status-${message.status}`">
                {{ formatStatus(message.status) }}
              </span>
              <span class="priority-badge" :class="`priority-${message.priority}`">
                {{ formatPriority(message.priority) }}
              </span>
              <span class="category-badge">{{ message.category }}</span>
            </div>
          </div>
          <div class="header-right">
            <span class="timestamp">{{ formatDate(message.created_at) }}</span>
          </div>
        </div>

        <!-- Body -->
        <div class="message-body">
          <p class="message-text">{{ message.message }}</p>
        </div>

        <!-- Contact Info -->
        <div class="contact-info">
          <div class="info-item">
            <span class="label">Email:</span>
            <a :href="`mailto:${message.email}`">{{ message.email }}</a>
          </div>
          <div class="info-item" v-if="message.phone">
            <span class="label">Phone:</span>
            <span>{{ message.phone }}</span>
          </div>
          <div class="info-item" v-if="message.want_followup">
            <span class="label">Follow-up:</span>
            <span>Requested</span>
          </div>
        </div>

        <!-- Response Section -->
        <div class="response-section" v-if="message.status === 'pending' && expandedMessage === message.id">
          <div class="response-form">
            <textarea 
              v-model="responseText[message.id]" 
              placeholder="Type your response here..."
              rows="4"
            ></textarea>
            <div class="form-actions">
              <select v-model="responseStatus[message.id]" class="status-select">
                <option value="responded">Mark as Responded</option>
                <option value="resolved">Mark as Resolved</option>
              </select>
              <button class="send-btn" @click="sendResponse(message.id)">Send Response</button>
              <button class="cancel-btn" @click="expandedMessage = null">Cancel</button>
            </div>
          </div>
        </div>

        <!-- Response Display -->
        <div class="response-display" v-if="message.response">
          <div class="response-label">Response:</div>
          <p>{{ message.response }}</p>
          <span class="response-date">{{ formatDate(message.responded_at) }}</span>
        </div>

        <!-- Action Buttons -->
        <div class="message-actions">
          <button 
            v-if="message.status === 'pending'"
            class="action-btn respond-btn"
            @click="toggleExpanded(message.id)"
          >
            {{ expandedMessage === message.id ? 'Hide' : 'Respond' }}
          </button>
          <button 
            v-if="message.status === 'responded'"
            class="action-btn resolve-btn"
            @click="markResolved(message.id)"
          >
            Mark as Resolved
          </button>
          <a :href="`mailto:${message.email}`" class="action-btn email-btn">
            Send Email
          </a>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue';
import { useAuthStore } from '../stores/auth';
import { useRouter } from 'vue-router';
import axios from 'axios';

const router = useRouter();
const authStore = useAuthStore();

// ADMIN-ONLY PROTECTION: Redirect non-admin users
if (!authStore.isAdmin) {
  router.push('/');
  console.warn('Unauthorized: This page is for administrators only');
}

const messages = ref([]);
const loading = ref(false);
const error = ref('');
const selectedStatus = ref('');
const selectedPriority = ref('');
const selectedType = ref('');
const expandedMessage = ref(null);
const responseText = ref({});
const responseStatus = ref({});

const totalMessages = computed(() => messages.value.length);

const pendingMessages = computed(() => 
  messages.value.filter(m => m.status === 'pending').length
);

const urgentMessages = computed(() => 
  messages.value.filter(m => m.priority === 'urgent').length
);

const filteredMessages = computed(() => {
  let result = messages.value;

  if (selectedStatus.value) {
    result = result.filter(m => m.status === selectedStatus.value);
  }

  if (selectedPriority.value) {
    result = result.filter(m => m.priority === selectedPriority.value);
  }

  if (selectedType.value) {
    result = result.filter(m => m.contact_type === selectedType.value);
  }

  // Sort by priority and date
  return result.sort((a, b) => {
    const priorityOrder = { urgent: 0, high: 1, normal: 2 };
    if (priorityOrder[a.priority] !== priorityOrder[b.priority]) {
      return priorityOrder[a.priority] - priorityOrder[b.priority];
    }
    return new Date(b.created_at) - new Date(a.created_at);
  });
});

const loadMessages = async () => {
  loading.value = true;
  error.value = '';

  try {
    const response = await axios.get('/api/admin/contact-messages', {
      headers: {
        Authorization: `Bearer ${authStore.token}`
      }
    });

    if (response.data.success) {
      messages.value = response.data.data || [];
    }
  } catch (err) {
    error.value = err.response?.data?.message || 'Failed to load contact messages';
    console.error('Error loading messages:', err);
  } finally {
    loading.value = false;
  }
};

const toggleExpanded = (messageId) => {
  if (expandedMessage.value === messageId) {
    expandedMessage.value = null;
  } else {
    expandedMessage.value = messageId;
    if (!responseStatus[messageId]) {
      responseStatus.value[messageId] = 'responded';
    }
  }
};

const sendResponse = async (messageId) => {
  if (!responseText.value[messageId]?.trim()) {
    alert('Please enter a response');
    return;
  }

  try {
    const response = await axios.put(
      `/api/admin/contact-messages/${messageId}`,
      {
        status: responseStatus.value[messageId],
        response: responseText.value[messageId]
      },
      {
        headers: {
          Authorization: `Bearer ${authStore.token}`
        }
      }
    );

    if (response.data.success) {
      // Update local message
      const messageIndex = messages.value.findIndex(m => m.id === messageId);
      if (messageIndex !== -1) {
        messages.value[messageIndex] = response.data.data;
      }

      // Clear form
      responseText.value[messageId] = '';
      expandedMessage.value = null;
      
      alert('Response sent successfully');
    }
  } catch (err) {
    error.value = err.response?.data?.message || 'Failed to send response';
  }
};

const markResolved = async (messageId) => {
  if (!confirm('Mark this message as resolved?')) return;

  try {
    const response = await axios.put(
      `/api/admin/contact-messages/${messageId}`,
      { status: 'resolved' },
      {
        headers: {
          Authorization: `Bearer ${authStore.token}`
        }
      }
    );

    if (response.data.success) {
      const messageIndex = messages.value.findIndex(m => m.id === messageId);
      if (messageIndex !== -1) {
        messages.value[messageIndex] = response.data.data;
      }
    }
  } catch (err) {
    error.value = err.response?.data?.message || 'Failed to update message';
  }
};

const clearFilters = () => {
  selectedStatus.value = '';
  selectedPriority.value = '';
  selectedType.value = '';
};

const formatDate = (timestamp) => {
  if (!timestamp) return '—';
  const date = new Date(timestamp);
  return date.toLocaleString('en-PH', {
    year: 'numeric',
    month: 'short',
    day: 'numeric',
    hour: '2-digit',
    minute: '2-digit'
  });
};

const formatType = (type) => {
  const types = {
    'bug_report': 'Bug Report',
    'feature_request': 'Feature Request',
    'general_support': 'General Support',
    'account_issue': 'Account Issue',
    'technical_help': 'Technical Help',
    'privacy_concern': 'Privacy Concern',
    'other': 'Other'
  };
  return types[type] || type;
};

const formatStatus = (status) => {
  const statuses = {
    'pending': 'Pending',
    'responded': 'Responded',
    'resolved': 'Resolved'
  };
  return statuses[status] || status;
};

const formatPriority = (priority) => {
  return priority.charAt(0).toUpperCase() + priority.slice(1);
};

onMounted(() => {
  loadMessages();
});
</script>

<style scoped>
.contact-messages-container {
  min-height: 100vh;
  background: #f8f9fa;
  padding: 2rem;
}

.messages-header {
  background: white;
  padding: 2rem;
  border-radius: 8px;
  margin-bottom: 2rem;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.messages-header h1 {
  margin: 0;
  color: #1a1a1a;
  font-size: 2rem;
  font-weight: 700;
}

.subtitle {
  margin: 0.5rem 0 0 0;
  color: #666;
  font-size: 0.95rem;
}

.header-stats {
  display: flex;
  gap: 2rem;
}

.stat {
  display: flex;
  flex-direction: column;
  align-items: center;
}

.stat-label {
  font-size: 0.85rem;
  color: #666;
  font-weight: 600;
  margin-bottom: 0.25rem;
}

.stat-value {
  font-size: 1.8rem;
  font-weight: 700;
  color: #1a1a1a;
}

.stat-value.pending {
  color: #ff9800;
}

.stat-value.urgent {
  color: #d32f2f;
}

.filters-section {
  background: white;
  padding: 1.5rem 2rem;
  border-radius: 8px;
  margin-bottom: 2rem;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 1rem;
  align-items: flex-end;
}

.filter-group {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.filter-group label {
  font-weight: 600;
  color: #333;
  font-size: 0.9rem;
}

.filter-group select {
  padding: 0.75rem;
  border: 1px solid #ddd;
  border-radius: 6px;
  font-size: 0.95rem;
}

.filter-group select:focus {
  outline: none;
  border-color: #667eea;
}

.clear-btn {
  background: #f0f0f0;
  color: #333;
  border: 1px solid #ddd;
  padding: 0.75rem 1.5rem;
  border-radius: 6px;
  cursor: pointer;
  font-weight: 600;
  transition: background 0.2s;
}

.clear-btn:hover {
  background: #e0e0e0;
}

.loading, .error-message, .empty-state {
  background: white;
  padding: 2rem;
  border-radius: 8px;
  text-align: center;
  margin-bottom: 2rem;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

.error-message {
  color: #d32f2f;
  border-left: 4px solid #d32f2f;
}

.error-message button {
  margin-top: 1rem;
  background: #d32f2f;
  color: white;
  border: none;
  padding: 0.5rem 1rem;
  border-radius: 4px;
  cursor: pointer;
}

.empty-state {
  color: #666;
}

.messages-list {
  display: grid;
  gap: 1.5rem;
}

.message-card {
  background: white;
  border-radius: 8px;
  overflow: hidden;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
  transition: transform 0.2s, box-shadow 0.2s;
  border-left: 4px solid #ddd;
}

.message-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
}

.message-card.priority-urgent {
  border-left-color: #d32f2f;
}

.message-card.priority-high {
  border-left-color: #ff9800;
}

.message-card.status-pending {
  background: white;
  border-left: 4px solid #fbc02d;
  box-shadow: 0 3px 12px rgba(251, 192, 45, 0.15);
}

.message-header {
  padding: 1.5rem;
  background: #fafafa;
  border-bottom: 1px solid #eee;
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
}

.header-left {
  flex: 1;
}

.message-header h3 {
  margin: 0 0 0.75rem 0;
  color: #1a1a1a;
  font-size: 1.1rem;
}

.meta-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 0.5rem;
}

.type-badge,
.status-badge,
.priority-badge,
.category-badge {
  display: inline-block;
  padding: 0.35rem 0.7rem;
  border-radius: 4px;
  font-size: 0.8rem;
  font-weight: 600;
  white-space: nowrap;
}

.type-bug_report { background: #ffebee; color: #c62828; }
.type-feature_request { background: #e8f5e9; color: #2e7d32; }
.type-general_support { background: #e3f2fd; color: #1565c0; }
.type-account_issue { background: #f3e5f5; color: #6a1b9a; }
.type-technical_help { background: #fff3e0; color: #e65100; }
.type-privacy_concern { background: #fce4ec; color: #880e4f; }

.status-pending { background: #fff9c4; color: #f57f17; }
.status-responded { background: #e1f5fe; color: #01579b; }
.status-resolved { background: #e8f5e9; color: #2e7d32; }

.priority-normal { background: #e0e0e0; color: #424242; }
.priority-high { background: #ffe0b2; color: #e65100; }
.priority-urgent { background: #ffcdd2; color: #c62828; }

.category-badge {
  background: #f0f0f0;
  color: #333;
}

.header-right {
  text-align: right;
}

.timestamp {
  display: block;
  color: #999;
  font-size: 0.85rem;
  font-weight: 600;
}

.message-body {
  padding: 1.5rem;
}

.message-text {
  margin: 0;
  color: #333;
  line-height: 1.6;
  white-space: pre-wrap;
  word-break: break-word;
}

.contact-info {
  padding: 1rem 1.5rem;
  background: #f9f9f9;
  border-top: 1px solid #eee;
  border-bottom: 1px solid #eee;
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 1rem;
}

.info-item {
  display: flex;
  gap: 0.5rem;
}

.label {
  font-weight: 600;
  color: #666;
  min-width: 70px;
}

.contact-info a {
  color: #667eea;
  text-decoration: none;
}

.contact-info a:hover {
  text-decoration: underline;
}

.response-section {
  padding: 1.5rem;
  background: #f5f7fa;
  border-top: 1px solid #eee;
}

.response-form {
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.response-form textarea {
  padding: 0.75rem;
  border: 1px solid #ddd;
  border-radius: 6px;
  font-family: inherit;
  font-size: 0.95rem;
  resize: vertical;
}

.response-form textarea:focus {
  outline: none;
  border-color: #667eea;
}

.form-actions {
  display: flex;
  gap: 1rem;
  align-items: center;
}

.status-select {
  padding: 0.75rem;
  border: 1px solid #ddd;
  border-radius: 6px;
  font-size: 0.95rem;
}

.send-btn,
.cancel-btn {
  padding: 0.75rem 1.5rem;
  border: none;
  border-radius: 6px;
  cursor: pointer;
  font-weight: 600;
  transition: background 0.2s;
}

.send-btn {
  background: #667eea;
  color: white;
  box-shadow: 0 3px 12px rgba(102, 126, 234, 0.3);
  border-bottom: 2px solid #5568d3;
}

.send-btn:hover {
  background: #5568d3;
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(102, 126, 234, 0.4);
}

.cancel-btn {
  background: #e0e0e0;
  color: #333;
}

.cancel-btn:hover {
  background: #d0d0d0;
}

.response-display {
  padding: 1.5rem;
  background: #f0f8ff;
  border-top: 1px solid #ddd;
  border-radius: 4px;
}

.response-label {
  font-weight: 700;
  color: #1a1a1a;
  margin-bottom: 0.75rem;
}

.response-display p {
  margin: 0 0 0.75rem 0;
  color: #333;
  line-height: 1.6;
  white-space: pre-wrap;
}

.response-date {
  display: block;
  color: #999;
  font-size: 0.85rem;
}

.message-actions {
  padding: 1rem 1.5rem;
  background: #fafafa;
  display: flex;
  gap: 1rem;
  flex-wrap: wrap;
  border-top: 1px solid #eee;
}

.action-btn {
  padding: 0.6rem 1.2rem;
  border: none;
  border-radius: 6px;
  cursor: pointer;
  font-weight: 600;
  font-size: 0.9rem;
  text-decoration: none;
  transition: background 0.2s;
  display: inline-block;
}

.respond-btn {
  background: #667eea;
  color: white;
}

.respond-btn:hover {
  background: #5568d3;
}

.resolve-btn {
  background: #4caf50;
  color: white;
}

.resolve-btn:hover {
  background: #45a049;
}

.email-btn {
  background: #2196f3;
  color: white;
}

.email-btn:hover {
  background: #0b7dda;
}

@media (max-width: 768px) {
  .contact-messages-container {
    padding: 1rem;
  }

  .messages-header {
    flex-direction: column;
    text-align: center;
    gap: 1rem;
  }

  .messages-header h1 {
    font-size: 1.5rem;
  }

  .header-stats {
    width: 100%;
    justify-content: space-around;
  }

  .filters-section {
    grid-template-columns: 1fr;
  }

  .message-header {
    flex-direction: column;
    gap: 1rem;
  }

  .contact-info {
    grid-template-columns: 1fr;
  }

  .message-actions {
    flex-direction: column;
  }

  .action-btn {
    width: 100%;
    text-align: center;
  }
}
</style>
