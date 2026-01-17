<template>
  <div class="teacher-dashboard-container">
    <div class="dashboard-header">
      <h1>Teacher Dashboard</h1>
      <p>Welcome, {{ authStore.user?.name }}! Here's an overview of your students.</p>
    </div>

    <!-- Stats Grid -->
    <div class="stats-grid">
      <div class="stat-card">
        <h3>{{ totalStudents }}</h3>
        <p>Total Students</p>
      </div>
      <div class="stat-card">
        <h3>{{ pendingSubmissions }}</h3>
        <p>Pending Reviews</p>
      </div>
      <div class="stat-card">
        <h3>{{ approvedCount }}</h3>
        <p>Approved Projects</p>
      </div>
      <div class="stat-card">
        <h3>{{ completedCount }}</h3>
        <p>Completed Projects</p>
      </div>
    </div>

    <!-- Tabs -->
    <div class="tabs">
      <button
        class="tab-btn"
        :class="{ active: activeTab === 'students' }"
        @click="activeTab = 'students'"
      >
        My Students
      </button>
      <button
        class="tab-btn"
        :class="{ active: activeTab === 'pending' }"
        @click="activeTab = 'pending'"
      >
        Pending Review ({{ pendingSubmissions }})
      </button>
      <button
        class="tab-btn"
        :class="{ active: activeTab === 'recent' }"
        @click="activeTab = 'recent'"
      >
        Recent Activities
      </button>
    </div>

    <!-- Loading State -->
    <div v-if="loading" class="loading-spinner">
      <p>Loading dashboard...</p>
    </div>

    <!-- Tab Content: Students -->
    <div v-else-if="activeTab === 'students'" class="tab-content">
      <div v-if="students.length === 0" class="empty-state">
        <p>You don't have any assigned students yet.</p>
      </div>

      <div v-else class="students-grid">
        <div v-for="student in students" :key="student.id" class="student-card">
          <div class="student-header">
            <h3>{{ student.name }}</h3>
            <span class="student-email">{{ student.email }}</span>
          </div>

          <div class="projects-list">
            <h4>Projects ({{ student.projects.length }})</h4>
            <div v-if="student.projects.length === 0" class="no-projects">
              <small>No projects yet</small>
            </div>

            <div v-for="project in student.projects" :key="project.id" class="project-item">
              <div class="project-title">
                <router-link :to="`/projects/${project.id}`">
                  {{ project.title }}
                </router-link>
              </div>
              <div class="project-meta">
                <span class="status-badge" :class="project.status">
                  {{ formatStatus(project.status) }}
                </span>
                <span class="submission-count">
                  {{ project.submissions.length }} submissions
                </span>
              </div>

              <div v-if="project.submissions.length > 0" class="latest-submission">
                <small>
                  Latest: {{ formatDate(project.submissions[0].created_at) }}
                  <span class="submission-status" :class="project.submissions[0].status">
                    {{ project.submissions[0].status | capitalize }}
                  </span>
                </small>
              </div>
            </div>
          </div>

          <button
            @click="goToStudentProjects(student.id)"
            class="btn-small"
          >
            View All Projects →
          </button>
        </div>
      </div>
    </div>

    <!-- Tab Content: Pending Reviews -->
    <div v-else-if="activeTab === 'pending'" class="tab-content">
      <div v-if="pendingReviews.length === 0" class="empty-state">
        <p>No pending submissions to review.</p>
      </div>

      <div v-else class="pending-list">
        <div v-for="item in pendingReviews" :key="item.submission.id" class="pending-item">
          <div class="pending-header">
            <h4>{{ item.project.title }}</h4>
            <span class="student-name">By: {{ item.student.name }}</span>
          </div>

          <div class="pending-details">
            <div class="detail-row">
              <strong>Submission Type:</strong>
              <span>{{ item.submission.submission_type | formatSubmissionType }}</span>
            </div>
            <div class="detail-row">
              <strong>File:</strong>
              <span>{{ item.submission.file_name }}</span>
            </div>
            <div class="detail-row">
              <strong>Version:</strong>
              <span>v{{ item.submission.version }}</span>
            </div>
            <div class="detail-row">
              <strong>Submitted:</strong>
              <span>{{ formatDateTime(item.submission.created_at) }}</span>
            </div>
            <div v-if="item.submission.notes" class="detail-row">
              <strong>Notes:</strong>
              <span>{{ item.submission.notes }}</span>
            </div>
          </div>

          <div class="pending-actions">
            <button
              @click="downloadSubmission(item.submission.id)"
              class="btn-download"
            >
              Download
            </button>
            <router-link
              :to="`/projects/${item.project.id}`"
              class="btn-review"
            >
              Review & Comment
            </router-link>
          </div>
        </div>
      </div>
    </div>

    <!-- Tab Content: Recent Activities -->
    <div v-else-if="activeTab === 'recent'" class="tab-content">
      <div v-if="recentActivities.length === 0" class="empty-state">
        <p>No recent activities.</p>
      </div>

      <div v-else class="activities-list">
        <div v-for="activity in recentActivities" :key="activity.id" class="activity-item">
          <div class="activity-icon">
            {{ getActivityIcon(activity.action) }}
          </div>
          <div class="activity-content">
            <p class="activity-text">{{ formatActivity(activity) }}</p>
            <small class="activity-time">{{ formatDateTime(activity.created_at) }}</small>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import api from '@/api/axios'

export default {
  name: 'TeacherDashboard',
  setup() {
    const router = useRouter()
    const authStore = useAuthStore()

    // TEACHER-ONLY PROTECTION: Redirect non-teacher users and admins
    if (!authStore.isTeacher) {
      router.push('/')
      console.warn('Unauthorized: This page is for teachers only')
      return
    }

    const students = ref([])
    const projects = ref([])
    const submissions = ref([])
    const activities = ref([])
    const loading = ref(true)
    const activeTab = ref('students')

    const totalStudents = computed(() => students.value.length)

    const pendingSubmissions = computed(() => {
      return submissions.value.filter(s => s.status === 'pending').length
    })

    const approvedCount = computed(() => {
      return projects.value.filter(p => p.status === 'proposal_approved').length
    })

    const completedCount = computed(() => {
      return projects.value.filter(p => p.status === 'completed').length
    })

    const pendingReviews = computed(() => {
      return submissions.value
        .filter(s => s.status === 'pending')
        .map(submission => {
          const project = projects.value.find(p => p.id === submission.project_id)
          const student = students.value.find(st => st.id === project?.student_id)
          return { submission, project, student }
        })
        .filter(item => item.project && item.student)
    })

    const recentActivities = computed(() => {
      return activities.value.slice(0, 20)
    })

    const fetchDashboardData = async () => {
      try {
        // Fetch all assigned projects
        const projectsRes = await api.get('/projects')
        projects.value = projectsRes.data.data.data || projectsRes.data.data
        
        // Extract unique students
        const studentMap = new Map()
        projects.value.forEach(project => {
          if (project.student && !studentMap.has(project.student.id)) {
            studentMap.set(project.student.id, {
              ...project.student,
              projects: []
            })
          }
          if (project.student) {
            const student = studentMap.get(project.student.id)
            student.projects.push(project)
          }
        })
        students.value = Array.from(studentMap.values())

        // Fetch submissions
        projects.value.forEach(project => {
          if (project.submissions) {
            submissions.value.push(...project.submissions.map(s => ({
              ...s,
              project_id: project.id
            })))
          }
        })

      } catch (error) {
        console.error('Error fetching dashboard data:', error)
      } finally {
        loading.value = false
      }
    }

    const downloadSubmission = (submissionId) => {
      window.open(`/api/submissions/${submissionId}/download`, '_blank')
    }

    const goToStudentProjects = (studentId) => {
      router.push(`/student/${studentId}/projects`)
    }

    const formatStatus = (status) => {
      return status.replace(/_/g, ' ').replace(/\b\w/g, l => l.toUpperCase())
    }

    const formatDate = (date) => {
      return new Date(date).toLocaleDateString()
    }

    const formatDateTime = (dateTime) => {
      return new Date(dateTime).toLocaleString()
    }

    const getActivityIcon = (action) => {
      const icons = {
        'project_created': '[NEW]',
        'submission_uploaded': '[UPLOAD]',
        'comment_added': '[COMMENT]',
        'project_status_updated': '[DONE]',
        'mentor_assigned': '[TEACHER]',
        'default': '[INFO]'
      }
      return icons[action] || icons.default
    }

    const formatActivity = (activity) => {
      const actions = {
        'project_created': 'New project created',
        'submission_uploaded': 'New submission uploaded',
        'comment_added': 'New comment posted',
        'project_status_updated': 'Project status updated',
        'mentor_assigned': 'Teacher assigned',
      }
      return (actions[activity.action] || activity.action) + ' in ' + (activity.description || '')
    }

    onMounted(() => {
      if (!authStore.isTeacher && !authStore.isAdmin) {
        router.push('/dashboard')
        return
      }
      fetchDashboardData()
    })

    return {
      students,
      projects,
      submissions,
      activities,
      loading,
      activeTab,
      totalStudents,
      pendingSubmissions,
      approvedCount,
      completedCount,
      pendingReviews,
      recentActivities,
      authStore,
      downloadSubmission,
      goToStudentProjects,
      formatStatus,
      formatDate,
      formatDateTime,
      getActivityIcon,
      formatActivity
    }
  },
  filters: {
    formatSubmissionType(type) {
      return type.replace(/_/g, ' ').replace(/\b\w/g, l => l.toUpperCase())
    },
    capitalize(str) {
      return str.charAt(0).toUpperCase() + str.slice(1)
    }
  }
}
</script>

<style scoped>
.teacher-dashboard-container {
  max-width: 1200px;
  margin: 0 auto;
  padding: 20px;
}

.dashboard-header {
  margin-bottom: 30px;
}

.dashboard-header h1 {
  font-size: 28px;
  color: #333;
  margin-bottom: 5px;
}

.dashboard-header p {
  color: #666;
  font-size: 14px;
}

.stats-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 20px;
  margin-bottom: 30px;
}

.stat-card {
  background: #667eea;
  color: white;
  padding: 20px;
  border-radius: 12px;
  text-align: center;
  box-shadow: 0 4px 16px rgba(102, 126, 234, 0.25);
  border-bottom: 3px solid #5568d3;
  transition: transform 0.3s, box-shadow 0.3s;
}

.stat-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 8px 24px rgba(102, 126, 234, 0.35);
}

.stat-card h3 {
  font-size: 32px;
  font-weight: bold;
  margin-bottom: 5px;
}

.stat-card p {
  font-size: 14px;
  opacity: 0.9;
}

.tabs {
  display: flex;
  gap: 10px;
  margin-bottom: 20px;
  border-bottom: 2px solid #e0e0e0;
  flex-wrap: wrap;
}

.tab-btn {
  padding: 12px 20px;
  background: none;
  border: none;
  border-bottom: 3px solid transparent;
  cursor: pointer;
  font-weight: 500;
  color: #666;
  transition: all 0.3s;
}

.tab-btn.active {
  color: #667eea;
  border-bottom-color: #667eea;
}

.tab-btn:hover {
  color: #667eea;
}

.tab-content {
  background: white;
  padding: 20px;
  border-radius: 8px;
  min-height: 400px;
}

.loading-spinner {
  display: flex;
  justify-content: center;
  align-items: center;
  min-height: 400px;
  color: #999;
}

.empty-state {
  text-align: center;
  padding: 60px 20px;
  color: #999;
}

.students-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(350px, 1fr));
  gap: 20px;
}

.student-card {
  background: #f8f9fa;
  border: 2px solid #e0e0e0;
  border-radius: 8px;
  padding: 20px;
  transition: all 0.3s;
}

.student-card:hover {
  border-color: #667eea;
  box-shadow: 0 4px 12px rgba(102, 126, 234, 0.1);
}

.student-header {
  margin-bottom: 15px;
  border-bottom: 2px solid #e0e0e0;
  padding-bottom: 15px;
}

.student-header h3 {
  color: #333;
  margin-bottom: 5px;
}

.student-email {
  color: #666;
  font-size: 13px;
}

.projects-list h4 {
  font-size: 14px;
  color: #667eea;
  margin-bottom: 10px;
  font-weight: 600;
}

.no-projects {
  color: #999;
  font-style: italic;
  padding: 10px;
  background: white;
  border-radius: 5px;
}

.project-item {
  background: white;
  padding: 10px;
  border-radius: 5px;
  margin-bottom: 10px;
  border-left: 3px solid #667eea;
}

.project-title {
  margin-bottom: 5px;
}

.project-title a {
  color: #667eea;
  text-decoration: none;
  font-weight: 500;
  transition: all 0.3s;
}

.project-title a:hover {
  text-decoration: underline;
}

.project-meta {
  display: flex;
  gap: 10px;
  align-items: center;
  margin-bottom: 5px;
  flex-wrap: wrap;
}

.status-badge {
  padding: 4px 10px;
  border-radius: 20px;
  font-size: 11px;
  font-weight: 600;
  color: white;
  background: #667eea;
}

.submission-count {
  font-size: 12px;
  color: #666;
}

.latest-submission {
  margin-top: 8px;
  padding-top: 8px;
  border-top: 1px solid #e0e0e0;
}

.latest-submission small {
  color: #999;
  display: flex;
  align-items: center;
  gap: 5px;
}

.submission-status {
  display: inline-block;
  padding: 2px 8px;
  border-radius: 12px;
  font-size: 10px;
  font-weight: 600;
  color: white;
}

.submission-status.pending {
  background: #ff9800;
}

.submission-status.reviewed {
  background: #2196f3;
}

.submission-status.approved {
  background: #4caf50;
}

.btn-small {
  display: block;
  width: 100%;
  margin-top: 15px;
  padding: 10px;
  background: #667eea;
  color: white;
  border: none;
  border-radius: 5px;
  cursor: pointer;
  transition: all 0.3s;
  font-size: 13px;
  font-weight: 600;
}

.btn-small:hover {
  background: #5568d3;
}

.pending-list {
  display: flex;
  flex-direction: column;
  gap: 15px;
}

.pending-item {
  background: #e3f2fd;
  border: 2px solid #bbdefb;
  border-radius: 8px;
  padding: 20px;
  border-left: 4px solid #1976d2;
}

.pending-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 15px;
  flex-wrap: wrap;
  gap: 10px;
}

.pending-header h4 {
  color: #333;
  margin: 0;
}

.student-name {
  font-size: 12px;
  color: #666;
  background: white;
  padding: 4px 10px;
  border-radius: 20px;
}

.pending-details {
  background: white;
  padding: 15px;
  border-radius: 5px;
  margin-bottom: 15px;
}

.detail-row {
  display: flex;
  gap: 10px;
  margin-bottom: 8px;
  font-size: 14px;
}

.detail-row strong {
  color: #667eea;
  min-width: 100px;
}

.detail-row span {
  color: #333;
  flex: 1;
}

.pending-actions {
  display: flex;
  gap: 10px;
  flex-wrap: wrap;
}

.btn-download,
.btn-review {
  padding: 10px 15px;
  border: none;
  border-radius: 5px;
  cursor: pointer;
  font-weight: 600;
  text-decoration: none;
  display: inline-block;
  transition: all 0.3s;
  font-size: 13px;
}

.btn-download {
  background: #4caf50;
  color: white;
}

.btn-download:hover {
  background: #45a049;
}

.btn-review {
  background: #667eea;
  color: white;
}

.btn-review:hover {
  background: #5568d3;
}

.activities-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.activity-item {
  display: flex;
  gap: 15px;
  padding: 15px;
  background: #f8f9fa;
  border-radius: 8px;
  border-left: 4px solid #667eea;
}

.activity-icon {
  font-size: 24px;
  flex-shrink: 0;
}

.activity-content {
  flex: 1;
}

.activity-text {
  margin: 0 0 5px 0;
  color: #333;
  font-weight: 500;
}

.activity-time {
  color: #999;
  font-size: 12px;
}

@media (max-width: 768px) {
  .students-grid {
    grid-template-columns: 1fr;
  }

  .pending-header {
    flex-direction: column;
    align-items: flex-start;
  }

  .tabs {
    justify-content: center;
  }

  .tab-btn {
    font-size: 13px;
    padding: 10px 15px;
  }
}
</style>
