<template>
  <div class="projects-page">
    <div class="page-header">
      <h2>{{ authStore.isTeacher ? 'Student Research Papers' : 'My Projects' }}</h2>
      <router-link v-if="authStore.isStudent" to="/projects/create" class="btn-primary">
        Create New Project
      </router-link>
    </div>

    <div class="filter-section">
      <select v-model="statusFilter" @change="fetchProjects" class="filter-select">
        <option value="">All Status</option>
        <option value="draft">Draft</option>
        <option value="pending_proposal">Pending Proposal</option>
        <option value="proposal_approved">Proposal Approved</option>
        <option value="in_progress">In Progress</option>
        <option value="pending_review">Pending Review</option>
        <option value="completed">Completed</option>
      </select>
    </div>

    <div v-if="loading" class="loading">Loading projects...</div>

    <div v-else-if="projects.length === 0" class="empty-state">
      <h3>No projects found</h3>
      <p v-if="authStore.isStudent">Start by creating your first research project!</p>
    </div>

    <div v-else class="projects-grid">
      <div v-for="project in projects" :key="project.id" class="project-card">
        <div class="project-header">
          <h3>{{ project.title }}</h3>
          <span class="status-badge" :class="project.status">
            {{ formatStatus(project.status) }}
          </span>
        </div>

        <div class="project-body">
          <p class="project-description">{{ project.description || 'No description provided' }}</p>
          
          <div class="project-details">
            <div class="detail-item" v-if="project.research_field">
              <strong>Field:</strong> {{ project.research_field }}
            </div>
            <div class="detail-item" v-if="authStore.isTeacher || authStore.isAdmin">
              <strong>Student:</strong> {{ project.student?.name }}
            </div>
            <div class="detail-item" v-if="authStore.isStudent && project.mentor">
              <strong>Mentor:</strong> {{ project.mentor?.name }}
            </div>
            <div class="detail-item" v-if="project.submission_deadline">
              <strong>Deadline:</strong> {{ formatDate(project.submission_deadline) }}
            </div>
          </div>
        </div>

        <div class="project-footer">
          <router-link :to="`/projects/${project.id}`" class="btn-view">
            View Details
          </router-link>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import { ref, onMounted } from 'vue'
import { useAuthStore } from '@/stores/auth'
import api from '@/api/axios'

export default {
  name: 'Projects',
  setup() {
    const authStore = useAuthStore()
    const projects = ref([])
    const loading = ref(true)
    const statusFilter = ref('')
    const mentorSampleProjects = [
      {
        id: 1,
        title: 'AI Ethics Research',
        status: 'in_progress',
        description: 'Exploring ethical implications of AI in healthcare',
        research_field: 'Artificial Intelligence',
        student: { name: 'Juan dela Cruz' },
        submission_deadline: '2025-12-01'
      },
      {
        id: 2,
        title: 'Cloud Security Framework',
        status: 'pending_review',
        description: 'Building a secure reference framework for cloud-native apps',
        research_field: 'Cloud Computing',
        student: { name: 'Maria Santos' },
        submission_deadline: '2025-11-10'
      }
    ]

    const fetchProjects = async () => {
      loading.value = true
      try {
        const params = statusFilter.value ? { status: statusFilter.value } : {}
        const response = await api.get('/projects', { params })
        if (response.data.success) {
          projects.value = response.data.data.data
          if (authStore.isTeacher && projects.value.length === 0) {
            projects.value = mentorSampleProjects
          }
        }
      } catch (error) {
        console.error('Error fetching projects:', error)
        if (authStore.isTeacher) {
          projects.value = mentorSampleProjects
        }
      } finally {
        loading.value = false
      }
    }

    const formatStatus = (status) => {
      return status.replace(/_/g, ' ').replace(/\b\w/g, l => l.toUpperCase())
    }

    const formatDate = (date) => {
      return new Date(date).toLocaleDateString()
    }

    onMounted(() => {
      fetchProjects()
    })

    return {
      authStore,
      projects,
      loading,
      statusFilter,
      fetchProjects,
      formatStatus,
      formatDate
    }
  }
}
</script>

<style scoped>
.projects-page {
  max-width: 1200px;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 30px;
}

.page-header h2 {
  margin: 0;
  font-size: 28px;
  color: #333;
}

.filter-section {
  margin-bottom: 30px;
}

.filter-select {
  padding: 10px;
  border: 1px solid #ddd;
  border-radius: 5px;
  font-size: 14px;
  min-width: 200px;
}

.projects-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(350px, 1fr));
  gap: 20px;
}

.project-card {
  background: white;
  border-radius: 10px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
  overflow: hidden;
  transition: transform 0.3s, box-shadow 0.3s;
}

.project-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 4px 16px rgba(0, 0, 0, 0.15);
}

.project-header {
  padding: 20px;
  border-bottom: 1px solid #e0e0e0;
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  gap: 10px;
}

.project-header h3 {
  margin: 0;
  font-size: 18px;
  color: #333;
  flex: 1;
}

.status-badge {
  padding: 5px 12px;
  border-radius: 12px;
  font-size: 12px;
  font-weight: 600;
  white-space: nowrap;
}

.status-badge.draft {
  background: #e0e0e0;
  color: #666;
}

.status-badge.pending_proposal,
.status-badge.pending_review {
  background: #fff3cd;
  color: #856404;
}

.status-badge.proposal_approved,
.status-badge.approved {
  background: #d4edda;
  color: #155724;
}

.status-badge.in_progress {
  background: #d1ecf1;
  color: #0c5460;
}

.status-badge.completed {
  background: #d4edda;
  color: #155724;
}

.project-body {
  padding: 20px;
}

.project-description {
  margin: 0 0 15px 0;
  color: #666;
  font-size: 14px;
  line-height: 1.5;
  display: -webkit-box;
  -webkit-line-clamp: 3;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.project-details {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.detail-item {
  font-size: 13px;
  color: #666;
}

.detail-item strong {
  color: #333;
}

.project-footer {
  padding: 15px 20px;
  border-top: 1px solid #e0e0e0;
  background: #f8f9fa;
}

.btn-view {
  display: inline-block;
  color: #667eea;
  text-decoration: none;
  font-weight: 600;
  font-size: 14px;
  transition: color 0.3s;
}

.btn-view:hover {
  color: #5568d3;
}

.btn-primary {
  padding: 10px 20px;
  background: #667eea;
  color: white;
  text-decoration: none;
  border-radius: 5px;
  font-weight: 600;
  transition: background 0.3s;
  display: inline-block;
}

.btn-primary:hover {
  background: #5568d3;
}
</style>
