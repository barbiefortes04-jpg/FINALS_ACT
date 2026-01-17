<template>
  <div class="audit-log-container">
    <!-- Header -->
    <div class="audit-header">
      <div>
        <h1>Audit Log</h1>
        <p class="subtitle">System activity and DPA 2012 compliance tracking</p>
      </div>
      <button class="export-btn" @click="exportLogs" v-if="logs.length > 0">
        Export as CSV
      </button>
    </div>

    <!-- Filters -->
    <div class="filters-section">
      <div class="filter-group">
        <label>Filter by Action:</label>
        <select v-model="selectedAction">
          <option value="">All Actions</option>
          <option value="user_created">User Created</option>
          <option value="user_deleted">User Deleted</option>
          <option value="user_updated">User Updated</option>
          <option value="project_created">Project Created</option>
          <option value="project_assigned">Project Assigned</option>
          <option value="project_completed">Project Completed</option>
          <option value="submission_created">Submission Created</option>
          <option value="submission_approved">Submission Approved</option>
          <option value="submission_rejected">Submission Rejected</option>
          <option value="comment_added">Comment Added</option>
          <option value="contact_submitted">Contact Submitted</option>
          <option value="contact_responded">Contact Responded</option>
        </select>
      </div>

      <div class="filter-group">
        <label>Filter by Resource Type:</label>
        <select v-model="selectedResourceType">
          <option value="">All Resources</option>
          <option value="user">User</option>
          <option value="project">Project</option>
          <option value="submission">Submission</option>
          <option value="comment">Comment</option>
          <option value="contact">Contact</option>
        </select>
      </div>

      <div class="filter-group">
        <label>Search by User ID or Description:</label>
        <input 
          v-model="searchQuery" 
          type="text" 
          placeholder="Enter user ID or keyword..."
          class="search-input"
        />
      </div>

      <button class="clear-btn" @click="clearFilters" v-if="selectedAction || selectedResourceType || searchQuery">
        Clear Filters
      </button>
    </div>

    <!-- Stats -->
    <div class="stats-grid">
      <div class="stat-card">
        <div class="stat-label">Total Logs</div>
        <div class="stat-value">{{ totalLogs }}</div>
      </div>
      <div class="stat-card">
        <div class="stat-label">Filtered Results</div>
        <div class="stat-value">{{ filteredLogs.length }}</div>
      </div>
      <div class="stat-card">
        <div class="stat-label">Last Activity</div>
        <div class="stat-value" v-if="filteredLogs.length > 0">{{ formatTimeAgo(filteredLogs[0].timestamp) }}</div>
        <div class="stat-value" v-else>—</div>
      </div>
    </div>

    <!-- Loading State -->
    <div class="loading" v-if="loading">
      <p>Loading audit logs...</p>
    </div>

    <!-- Error State -->
    <div class="error-message" v-if="error">
      {{ error }}
      <button @click="loadLogs">Retry</button>
    </div>

    <!-- Empty State -->
    <div class="empty-state" v-if="!loading && !error && filteredLogs.length === 0">
      <p>No audit logs found matching your filters.</p>
    </div>

    <!-- Logs Table -->
    <div class="logs-table-wrapper" v-if="!loading && !error && filteredLogs.length > 0">
      <table class="logs-table">
        <thead>
          <tr>
            <th class="col-timestamp">Timestamp</th>
            <th class="col-action">Action</th>
            <th class="col-user">User</th>
            <th class="col-resource">Resource</th>
            <th class="col-description">Description</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="log in filteredLogs" :key="log.id" class="log-row">
            <td class="col-timestamp">
              <span class="timestamp-value">{{ formatDate(log.timestamp) }}</span>
              <span class="timestamp-relative">{{ formatTimeAgo(log.timestamp) }}</span>
            </td>
            <td class="col-action">
              <span class="action-badge" :class="`action-${log.action}`">
                {{ formatActionLabel(log.action) }}
              </span>
            </td>
            <td class="col-user">
              <span v-if="log.user_id">{{ log.user_id }}</span>
              <span v-else class="system-label">System</span>
            </td>
            <td class="col-resource">
              <span class="resource-type" :class="`resource-${log.resource_type}`">
                {{ formatResourceType(log.resource_type) }}
              </span>
              <span class="resource-id">{{ log.resource_id }}</span>
            </td>
            <td class="col-description">{{ log.description }}</td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- Pagination -->
    <div class="pagination" v-if="!loading && !error && filteredLogs.length > 0">
      <p>Showing {{ filteredLogs.length }} of {{ totalLogs }} audit logs</p>
      <div class="limit-selector">
        <label>Limit per page:</label>
        <select v-model.number="logLimit">
          <option :value="50">50</option>
          <option :value="100">100</option>
          <option :value="500">500</option>
          <option :value="1000">1000</option>
        </select>
      </div>
    </div>

    <!-- DPA 2012 Compliance Notice -->
    <div class="compliance-notice">
      <h3>Data Protection Act 2012 Compliance</h3>
      <p>This audit log is maintained to ensure compliance with the Data Protection Act 2012. All system activities are logged and retained for the purposes of security, auditing, and user accountability. For questions about your personal data, contact our Data Protection Officer at dpo@spup.edu.ph</p>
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

const logs = ref([]);
const loading = ref(false);
const error = ref('');
const selectedAction = ref('');
const selectedResourceType = ref('');
const searchQuery = ref('');
const logLimit = ref(100);
const totalLogs = ref(0);

const filteredLogs = computed(() => {
  let result = logs.value;

  if (selectedAction.value) {
    result = result.filter(log => log.action === selectedAction.value);
  }

  if (selectedResourceType.value) {
    result = result.filter(log => log.resource_type === selectedResourceType.value);
  }

  if (searchQuery.value) {
    const query = searchQuery.value.toLowerCase();
    result = result.filter(log => 
      (log.user_id && log.user_id.toLowerCase().includes(query)) ||
      log.description.toLowerCase().includes(query) ||
      log.resource_id.toLowerCase().includes(query)
    );
  }

  return result;
});

const loadLogs = async () => {
  loading.value = true;
  error.value = '';

  try {
    const response = await axios.get(`/api/admin/audit-logs?limit=${logLimit.value}`, {
      headers: {
        Authorization: `Bearer ${authStore.token}`
      }
    });

    if (response.data.success) {
      logs.value = response.data.data || [];
      totalLogs.value = response.data.total || 0;
    }
  } catch (err) {
    error.value = err.response?.data?.message || 'Failed to load audit logs';
    console.error('Error loading audit logs:', err);
  } finally {
    loading.value = false;
  }
};

const exportLogs = async () => {
  try {
    const response = await axios.get('/api/admin/audit-logs/export', {
      headers: {
        Authorization: `Bearer ${authStore.token}`
      },
      responseType: 'blob'
    });

    // Create download link
    const url = window.URL.createObjectURL(new Blob([response.data]));
    const link = document.createElement('a');
    link.href = url;
    link.setAttribute('download', `audit-logs-${new Date().toISOString().split('T')[0]}.csv`);
    document.body.appendChild(link);
    link.click();
    link.parentNode.removeChild(link);
    window.URL.revokeObjectURL(url);
  } catch (err) {
    error.value = 'Failed to export audit logs';
    console.error('Error exporting logs:', err);
  }
};

const clearFilters = () => {
  selectedAction.value = '';
  selectedResourceType.value = '';
  searchQuery.value = '';
};

const formatDate = (timestamp) => {
  const date = new Date(timestamp);
  return date.toLocaleString('en-PH', {
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit',
    second: '2-digit'
  });
};

const formatTimeAgo = (timestamp) => {
  const seconds = Math.floor((new Date() - new Date(timestamp)) / 1000);
  
  if (seconds < 60) return `${seconds}s ago`;
  if (seconds < 3600) return `${Math.floor(seconds / 60)}m ago`;
  if (seconds < 86400) return `${Math.floor(seconds / 3600)}h ago`;
  return `${Math.floor(seconds / 86400)}d ago`;
};

const formatActionLabel = (action) => {
  const labels = {
    'user_created': 'User Created',
    'user_deleted': 'User Deleted',
    'user_updated': 'User Updated',
    'project_created': 'Project Created',
    'project_assigned': 'Project Assigned',
    'project_completed': 'Project Completed',
    'submission_created': 'Submission Created',
    'submission_approved': 'Submission Approved',
    'submission_rejected': 'Submission Rejected',
    'comment_added': 'Comment Added',
    'contact_submitted': 'Contact Submitted',
    'contact_responded': 'Contact Responded'
  };
  return labels[action] || action;
};

const formatResourceType = (type) => {
  const types = {
    'user': 'User',
    'project': 'Project',
    'submission': 'Submission',
    'comment': 'Comment',
    'contact': 'Contact'
  };
  return types[type] || type;
};

onMounted(() => {
  loadLogs();
});
</script>

<style scoped>
.audit-log-container {
  min-height: 100vh;
  background: #f8f9fa;
  padding: 2rem;
}

.audit-header {
  background: white;
  padding: 2rem;
  border-radius: 8px;
  margin-bottom: 2rem;
  display: flex;
  justify-content: space-between;
  align-items: center;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

.audit-header h1 {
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

.export-btn {
  background: #667eea;
  color: white;
  border: none;
  padding: 0.75rem 1.5rem;
  border-radius: 8px;
  cursor: pointer;
  font-weight: 600;
  transition: all 0.3s;
  box-shadow: 0 3px 12px rgba(102, 126, 234, 0.3);
  border-bottom: 2px solid #5568d3;
}

.export-btn:hover {
  background: #5568d3;
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(102, 126, 234, 0.4);
}

.export-btn:hover {
  transform: translateY(-2px);
}

.filters-section {
  background: white;
  padding: 2rem;
  border-radius: 8px;
  margin-bottom: 2rem;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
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

.filter-group select,
.search-input {
  padding: 0.75rem;
  border: 1px solid #ddd;
  border-radius: 6px;
  font-size: 0.95rem;
  transition: border-color 0.2s;
}

.filter-group select:focus,
.search-input:focus {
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

.stats-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 1.5rem;
  margin-bottom: 2rem;
}

.stat-card {
  background: white;
  padding: 1.5rem;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
  border-left: 4px solid #667eea;
}

.stat-label {
  color: #666;
  font-size: 0.9rem;
  font-weight: 600;
  margin-bottom: 0.5rem;
}

.stat-value {
  font-size: 1.8rem;
  font-weight: 700;
  color: #1a1a1a;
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

.logs-table-wrapper {
  background: white;
  border-radius: 8px;
  overflow-x: auto;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
  margin-bottom: 2rem;
}

.logs-table {
  width: 100%;
  border-collapse: collapse;
  font-size: 0.9rem;
}

.logs-table thead {
  background: #f5f5f5;
  border-bottom: 2px solid #ddd;
}

.logs-table th {
  padding: 1rem;
  text-align: left;
  font-weight: 700;
  color: #333;
}

.logs-table td {
  padding: 1rem;
  border-bottom: 1px solid #eee;
}

.log-row:hover {
  background: #fafafa;
}

.col-timestamp {
  min-width: 200px;
}

.timestamp-value {
  display: block;
  color: #1a1a1a;
  font-weight: 600;
}

.timestamp-relative {
  display: block;
  color: #999;
  font-size: 0.85rem;
  margin-top: 0.25rem;
}

.col-action {
  min-width: 140px;
}

.action-badge {
  display: inline-block;
  padding: 0.4rem 0.8rem;
  border-radius: 4px;
  font-weight: 600;
  font-size: 0.85rem;
  white-space: nowrap;
}

.action-user_created { background: #e8f5e9; color: #2e7d32; }
.action-user_deleted { background: #ffebee; color: #c62828; }
.action-user_updated { background: #e3f2fd; color: #1565c0; }
.action-project_created { background: #e8f5e9; color: #2e7d32; }
.action-project_assigned { background: #f3e5f5; color: #6a1b9a; }
.action-project_completed { background: #e0f2f1; color: #00695c; }
.action-submission_created { background: #fff3e0; color: #e65100; }
.action-submission_approved { background: #e8f5e9; color: #2e7d32; }
.action-submission_rejected { background: #ffebee; color: #c62828; }
.action-comment_added { background: #e1f5fe; color: #01579b; }
.action-contact_submitted { background: #fce4ec; color: #880e4f; }
.action-contact_responded { background: #f1f8e9; color: #33691e; }

.col-user {
  min-width: 120px;
}

.system-label {
  color: #999;
  font-style: italic;
}

.col-resource {
  min-width: 180px;
}

.resource-type {
  display: inline-block;
  padding: 0.3rem 0.6rem;
  background: #f0f0f0;
  border-radius: 3px;
  font-weight: 600;
  font-size: 0.8rem;
  margin-right: 0.5rem;
}

.resource-user { background: #e3f2fd; color: #1565c0; }
.resource-project { background: #f3e5f5; color: #6a1b9a; }
.resource-submission { background: #fff3e0; color: #e65100; }
.resource-comment { background: #e1f5fe; color: #01579b; }
.resource-contact { background: #fce4ec; color: #880e4f; }

.resource-id {
  color: #999;
  font-size: 0.85rem;
}

.col-description {
  min-width: 250px;
  color: #666;
}

.pagination {
  background: white;
  padding: 1.5rem 2rem;
  border-radius: 8px;
  display: flex;
  justify-content: space-between;
  align-items: center;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
  margin-bottom: 2rem;
}

.limit-selector {
  display: flex;
  align-items: center;
  gap: 1rem;
}

.limit-selector label {
  font-weight: 600;
}

.limit-selector select {
  padding: 0.5rem;
  border: 1px solid #ddd;
  border-radius: 4px;
}

.compliance-notice {
  background: white;
  padding: 2rem;
  border-radius: 8px;
  border-left: 4px solid #4caf50;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

.compliance-notice h3 {
  margin: 0 0 1rem 0;
  color: #1a1a1a;
  font-size: 1.1rem;
}

.compliance-notice p {
  margin: 0;
  color: #666;
  line-height: 1.6;
}

@media (max-width: 768px) {
  .audit-log-container {
    padding: 1rem;
  }

  .audit-header {
    flex-direction: column;
    text-align: center;
    gap: 1rem;
  }

  .audit-header h1 {
    font-size: 1.5rem;
  }

  .filters-section {
    grid-template-columns: 1fr;
  }

  .logs-table {
    font-size: 0.8rem;
  }

  .logs-table th,
  .logs-table td {
    padding: 0.75rem 0.5rem;
  }

  .pagination {
    flex-direction: column;
    gap: 1rem;
  }
}
</style>
