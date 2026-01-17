<template>
  <div class="admin-dashboard-container">
    <div class="admin-header">
      <div>
        <h1>Admin Dashboard</h1>
        <p>Manage users, projects, and generate reports</p>
      </div>
    </div>

    <!-- Tab Navigation -->
    <div class="tabs">
      <button
        class="tab-btn"
        :class="{ active: activeTab === 'users' }"
        @click="activeTab = 'users'"
      >
        User Management
      </button>
      <button
        class="tab-btn"
        :class="{ active: activeTab === 'assignments' }"
        @click="activeTab = 'assignments'"
      >
        Project Assignment
      </button>
      <button
        class="tab-btn"
        :class="{ active: activeTab === 'archive' }"
        @click="activeTab = 'archive'"
      >
        Success Paper Archive
      </button>
      <button
        class="tab-btn"
        :class="{ active: activeTab === 'reports' }"
        @click="activeTab = 'reports'"
      >
        Reports
      </button>
    </div>

    <!-- Tab Content -->
    <div class="tab-content">
      <!-- User Management Tab -->
      <div v-if="activeTab === 'users'" class="tab-pane">
        <div class="section-header">
          <h2>User Management</h2>
          <button @click="showCreateUserModal = true" class="btn-primary">
            Create New User
          </button>
        </div>

        <!-- Users Tables: Teachers and Students separated -->
        <div class="split-table">
          <div class="table-container">
            <div class="table-heading">Teachers</div>
            <table class="users-table">
              <thead>
                <tr>
                  <th>Name</th>
                  <th>Email</th>
                  <th>Status</th>
                  <th>Actions</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="user in teacherUsers" :key="user.id">
                  <td>{{ user.name }}</td>
                  <td>{{ user.email }}</td>
                  <td>
                    <span class="status-badge" :class="user.status">
                      {{ user.status }}
                    </span>
                  </td>
                  <td>
                    <button @click="editUser(user)" class="btn-action">Edit</button>
                    <button @click="deleteUser(user.id)" class="btn-action btn-danger">Delete</button>
                  </td>
                </tr>
                <tr v-if="teacherUsers.length === 0">
                  <td colspan="4" class="empty-row">No teachers yet.</td>
                </tr>
              </tbody>
            </table>
          </div>

          <div class="table-container">
            <div class="table-heading">Students</div>
            <table class="users-table">
              <thead>
                <tr>
                  <th>Name</th>
                  <th>Email</th>
                  <th>Status</th>
                  <th>Actions</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="user in studentUsers" :key="user.id">
                  <td>{{ user.name }}</td>
                  <td>{{ user.email }}</td>
                  <td>
                    <span class="status-badge" :class="user.status">
                      {{ user.status }}
                    </span>
                  </td>
                  <td>
                    <button @click="editUser(user)" class="btn-action">Edit</button>
                    <button @click="deleteUser(user.id)" class="btn-action btn-danger">Delete</button>
                  </td>
                </tr>
                <tr v-if="studentUsers.length === 0">
                  <td colspan="4" class="empty-row">No students yet.</td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>

        <!-- Create/Edit User Modal -->
        <div v-if="showCreateUserModal" class="modal-overlay" @click.self="showCreateUserModal = false">
          <div class="modal">
            <h3>{{ editingUser ? 'Edit User' : 'Create New User' }}</h3>
            <form @submit.prevent="saveUser">
              <div class="form-group">
                <label>Name *</label>
                <input v-model="userForm.name" type="text" required />
              </div>
              <div class="form-group">
                <label>Email *</label>
                <input v-model="userForm.email" type="email" required />
              </div>
              <div class="form-group">
                <label>Role *</label>
                <select v-model="userForm.role" required>
                  <option value="student">Student</option>
                  <option value="teacher">Teacher</option>
                  <option value="admin">Admin</option>
                </select>
              </div>
              <div v-if="!editingUser" class="form-group">
                <label>Password *</label>
                <input v-model="userForm.password" type="password" required />
              </div>
              <div class="form-actions">
                <button type="submit" class="btn-primary">Save</button>
                <button type="button" @click="showCreateUserModal = false" class="btn-secondary">Cancel</button>
              </div>
            </form>
          </div>
        </div>
      </div>

      <!-- Project Assignment Tab -->
      <div v-if="activeTab === 'assignments'" class="tab-pane">
        <div class="section-header">
          <h2>Project Assignment</h2>
          <p>Assign students to teachers for their projects</p>
        </div>

        <div class="assignment-container">
          <div class="assignment-form">
            <h3>Assign Student to Teacher</h3>
            <form @submit.prevent="assignTeacher">
              <div class="form-group">
                <label>Select Project *</label>
                <select v-model="assignmentForm.project_id" required>
                  <option value="">Choose a project</option>
                  <option v-for="project in unassignedProjects" :key="project.id" :value="project.id">
                    {{ project.title }} ({{ project.student?.name }})
                  </option>
                </select>
              </div>
              <div class="form-group">
                <label>Select Teacher *</label>
                <select v-model="assignmentForm.teacher_id" required>
                  <option value="">Choose a teacher</option>
                  <option v-for="teacher in teachers" :key="teacher.id" :value="teacher.id">
                    {{ teacher.name }} ({{ teacher.email }})
                  </option>
                </select>
              </div>
              <button type="submit" class="btn-primary">Assign Teacher</button>
            </form>
          </div>

          <!-- Current Assignments -->
          <div class="assignments-list">
            <h3>Current Assignments</h3>
            <div v-if="projectAssignments.length === 0" class="empty-state">
              <p>No assignments yet</p>
            </div>
            <div v-else class="assignment-cards">
              <div v-for="assignment in projectAssignments" :key="assignment.project_id" class="assignment-card">
                <div class="assignment-header">
                  <h4>{{ assignment.project_title }}</h4>
                  <button @click="removeAssignment(assignment.project_id)" class="btn-small btn-danger">Remove</button>
                </div>
                <p><strong>Student:</strong> {{ assignment.student_name }}</p>
                <p><strong>Teacher:</strong> {{ assignment.teacher_name }}</p>
                <p><strong>Status:</strong> <span class="status-badge">{{ assignment.status }}</span></p>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Success Paper Archive Tab -->
      <div v-if="activeTab === 'archive'" class="tab-pane">
        <div class="section-header">
          <h2>Success Paper Archive</h2>
          <p>All approved final papers and project outcomes</p>
        </div>

        <!-- Filters -->
        <div class="filter-section">
          <div class="filter-group">
            <label>Status:</label>
            <select v-model="archiveFilters.status" @change="applyArchiveFilters">
              <option value="">All Status</option>
              <option value="completed">Final Paper Approved</option>
              <option value="pending_review">Pending Review</option>
              <option value="in_progress">In Progress</option>
            </select>
          </div>

          <div class="filter-group">
            <label>Teacher:</label>
            <select v-model="archiveFilters.teacher_id" @change="applyArchiveFilters">
              <option value="">All Teachers</option>
              <option v-for="teacher in teachers" :key="teacher.id" :value="teacher.id">
                {{ teacher.name }}
              </option>
            </select>
          </div>

          <div class="filter-group">
            <label>Search:</label>
            <input
              v-model="archiveFilters.search"
              type="text"
              placeholder="Search by title or student name"
              @input="applyArchiveFilters"
            />
          </div>

          <button @click="resetArchiveFilters" class="btn-secondary">Reset Filters</button>
        </div>

        <!-- Archive Table -->
        <div class="table-container">
          <table class="archive-table">
            <thead>
              <tr>
                <th>Project Title</th>
                <th>Student</th>
                <th>Teacher</th>
                <th>Grade</th>
                <th>Status</th>
                <th>Completed</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="project in filteredArchive" :key="project.id">
                <td>{{ project.title }}</td>
                <td>{{ project.student?.name }}</td>
                <td>{{ project.teacher?.name }}</td>
                <td>{{ project.grade || 'N/A' }}</td>
                <td>
                  <span class="status-badge" :class="project.status">
                    {{ formatStatus(project.status) }}
                  </span>
                </td>
                <td>{{ formatDate(project.completion_date) }}</td>
                <td>
                  <button
                    v-if="project.status === 'completed'"
                    @click="downloadPaper(project.id)"
                    class="btn-small btn-primary"
                  >
                    Download
                  </button>
                  <span v-else class="text-muted">N/A</span>
                </td>
              </tr>
            </tbody>
          </table>
          <div v-if="filteredArchive.length === 0" class="empty-state">
            <p>No projects match the selected filters</p>
          </div>
        </div>
      </div>

      <!-- Reports Tab -->
      <div v-if="activeTab === 'reports'" class="tab-pane">
        <div class="section-header">
          <h2>Reporting Tools</h2>
          <p>Generate and export department reports</p>
        </div>

        <div class="reports-container">
          <!-- Report Summary -->
          <div class="report-summary">
            <h3>Department Statistics</h3>
            <div class="stats-grid">
              <div class="stat-card">
                <h4>Total Students</h4>
                <p class="stat-value">{{ totalStudents }}</p>
              </div>
              <div class="stat-card">
                <h4>Total Projects</h4>
                <p class="stat-value">{{ totalProjects }}</p>
              </div>
              <div class="stat-card">
                <h4>Completed Projects</h4>
                <p class="stat-value">{{ completedProjects }}</p>
              </div>
              <div class="stat-card">
                <h4>Success Rate</h4>
                <p class="stat-value">{{ successRate }}%</p>
              </div>
            </div>
          </div>

          <!-- Export Options -->
          <div class="export-section">
            <h3>Export Reports</h3>
            <div class="export-buttons">
              <button @click="exportStudentProgress" class="btn-primary btn-large">
                Export Student Progress (Excel)
              </button>
              <button @click="exportCompletedProjects" class="btn-primary btn-large">
                Export Completed Projects (Excel)
              </button>
              <button @click="exportTeacherSummary" class="btn-primary btn-large">
                Export Teacher Summary (Excel)
              </button>
            </div>
          </div>

          <!-- Project Status Breakdown -->
          <div class="status-breakdown">
            <h3>Project Status Breakdown</h3>
            <div class="breakdown-grid">
              <div class="breakdown-item">
                <span class="status-label">Draft:</span>
                <span class="status-count">{{ statusCounts.draft }}</span>
              </div>
              <div class="breakdown-item">
                <span class="status-label">Pending Proposal:</span>
                <span class="status-count">{{ statusCounts.pending_proposal }}</span>
              </div>
              <div class="breakdown-item">
                <span class="status-label">In Progress:</span>
                <span class="status-count">{{ statusCounts.in_progress }}</span>
              </div>
              <div class="breakdown-item">
                <span class="status-label">Pending Review:</span>
                <span class="status-count">{{ statusCounts.pending_review }}</span>
              </div>
              <div class="breakdown-item">
                <span class="status-label">Completed:</span>
                <span class="status-count">{{ statusCounts.completed }}</span>
              </div>
            </div>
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
  name: 'AdminDashboard',
  setup() {
    const router = useRouter()
    const authStore = useAuthStore()

    // ADMIN-ONLY PROTECTION: Redirect non-admin users
    if (!authStore.isAdmin) {
      router.push('/')
      console.warn('Unauthorized: This page is for administrators only')
      return
    }

    // State
    const activeTab = ref('users')
    const users = ref([])
    const projects = ref([])
    const teachers = ref([])
    const loading = ref(true)

    // User Management
    const showCreateUserModal = ref(false)
    const editingUser = ref(null)
    const userForm = ref({ name: '', email: '', role: 'student', password: '' })

    // Project Assignment
    const assignmentForm = ref({ project_id: '', teacher_id: '' })
    const projectAssignments = ref([])

    const teacherUsers = computed(() => users.value.filter(u => u.role === 'teacher'))
    const studentUsers = computed(() => users.value.filter(u => u.role === 'student'))

    // Archive
    const archiveFilters = ref({ status: '', teacher_id: '', search: '' })
    const filteredArchive = ref([])

    // Computed
    const unassignedProjects = computed(() => {
      return projects.value.filter(p => !p.teacher_id)
    })

    const totalStudents = computed(() => {
      return users.value.filter(u => u.role === 'student').length
    })

    const totalProjects = computed(() => projects.value.length)

    const completedProjects = computed(() => {
      return projects.value.filter(p => p.status === 'completed').length
    })

    const successRate = computed(() => {
      if (totalProjects.value === 0) return 0
      return Math.round((completedProjects.value / totalProjects.value) * 100)
    })

    const statusCounts = computed(() => {
      const counts = {
        draft: 0,
        pending_proposal: 0,
        in_progress: 0,
        pending_review: 0,
        completed: 0
      }
      projects.value.forEach(p => {
        if (counts.hasOwnProperty(p.status)) {
          counts[p.status]++
        }
      })
      return counts
    })

    // Methods
    const fetchData = async () => {
      try {
        // Check if user is admin
        if (!authStore.isAdmin) {
          router.push('/dashboard')
          return
        }

        // Fetch users
        const usersRes = await api.get('/users')
        users.value = usersRes.data.data || []

        // Fetch projects
        const projectsRes = await api.get('/projects')
        projects.value = projectsRes.data.data?.data || projectsRes.data.data || []

        // Fetch teachers
        teachers.value = users.value.filter(u => u.role === 'teacher')

        // Load project assignments
        loadAssignments()
        applyArchiveFilters()
      } catch (error) {
        console.error('Error fetching data:', error)
      } finally {
        loading.value = false
      }
    }

    const saveUser = async () => {
      try {
        if (editingUser.value) {
          // Update user
          await api.put(`/users/${editingUser.value.id}`, userForm.value)
        } else {
          // Create user
          await api.post('/users', userForm.value)
        }
        showCreateUserModal.value = false
        editingUser.value = null
        userForm.value = { name: '', email: '', role: 'student', password: '' }
        await fetchData()
      } catch (error) {
        console.error('Error saving user:', error)
      }
    }

    const editUser = (user) => {
      editingUser.value = user
      userForm.value = { ...user }
      showCreateUserModal.value = true
    }

    const deleteUser = async (userId) => {
      if (confirm('Are you sure you want to delete this user?')) {
        try {
          await api.delete(`/users/${userId}`)
          await fetchData()
        } catch (error) {
          console.error('Error deleting user:', error)
        }
      }
    }

    const assignTeacher = async () => {
      try {
        await api.post(`/projects/${assignmentForm.value.project_id}/assign-teacher`, {
          teacher_id: assignmentForm.value.teacher_id
        })
        assignmentForm.value = { project_id: '', teacher_id: '' }
        await fetchData()
      } catch (error) {
        console.error('Error assigning teacher:', error)
      }
    }

    const loadAssignments = () => {
      projectAssignments.value = projects.value
        .filter(p => p.teacher_id)
        .map(p => ({
          project_id: p.id,
          project_title: p.title,
          student_name: p.student?.name,
          teacher_name: p.teacher?.name,
          status: p.status
        }))
    }

    const removeAssignment = async (projectId) => {
      if (confirm('Remove this teacher assignment?')) {
        try {
          await api.post(`/projects/${projectId}/assign-teacher`, { teacher_id: null })
          await fetchData()
        } catch (error) {
          console.error('Error removing assignment:', error)
        }
      }
    }

    const applyArchiveFilters = () => {
      let filtered = projects.value

      if (archiveFilters.value.status) {
        filtered = filtered.filter(p => p.status === archiveFilters.value.status)
      }

      if (archiveFilters.value.teacher_id) {
        filtered = filtered.filter(p => p.teacher_id === parseInt(archiveFilters.value.teacher_id))
      }

      if (archiveFilters.value.search) {
        const search = archiveFilters.value.search.toLowerCase()
        filtered = filtered.filter(p =>
          p.title.toLowerCase().includes(search) ||
          p.student?.name.toLowerCase().includes(search)
        )
      }

      filteredArchive.value = filtered
    }

    const resetArchiveFilters = () => {
      archiveFilters.value = { status: '', teacher_id: '', search: '' }
      applyArchiveFilters()
    }

    const downloadPaper = (projectId) => {
      // This would trigger download of the final paper
      window.open(`/api/projects/${projectId}/download-final-paper`, '_blank')
    }

    const exportStudentProgress = async () => {
      try {
        const response = await api.get('/admin/export/student-progress', { responseType: 'blob' })
        const url = window.URL.createObjectURL(new Blob([response.data]))
        const link = document.createElement('a')
        link.href = url
        link.setAttribute('download', 'student_progress.xlsx')
        document.body.appendChild(link)
        link.click()
      } catch (error) {
        console.error('Error exporting student progress:', error)
      }
    }

    const exportCompletedProjects = async () => {
      try {
        const response = await api.get('/admin/export/completed-projects', { responseType: 'blob' })
        const url = window.URL.createObjectURL(new Blob([response.data]))
        const link = document.createElement('a')
        link.href = url
        link.setAttribute('download', 'completed_projects.xlsx')
        document.body.appendChild(link)
        link.click()
      } catch (error) {
        console.error('Error exporting completed projects:', error)
      }
    }

    const exportTeacherSummary = async () => {
      try {
        const response = await api.get('/admin/export/teacher-summary', { responseType: 'blob' })
        const url = window.URL.createObjectURL(new Blob([response.data]))
        const link = document.createElement('a')
        link.href = url
        link.setAttribute('download', 'teacher_summary.xlsx')
        document.body.appendChild(link)
        link.click()
      } catch (error) {
        console.error('Error exporting teacher summary:', error)
      }
    }

    const formatRole = (role) => {
      const roles = { student: 'Student', teacher: 'Teacher', admin: 'Administrator' }
      return roles[role] || role
    }

    const formatStatus = (status) => {
      return status.replace(/_/g, ' ').replace(/\b\w/g, l => l.toUpperCase())
    }

    const formatDate = (date) => {
      if (!date) return 'N/A'
      return new Date(date).toLocaleDateString()
    }

    onMounted(() => {
      fetchData()
    })

    return {
      activeTab,
      users,
      teacherUsers,
      studentUsers,
      projects,
      teachers,
      loading,
      showCreateUserModal,
      editingUser,
      userForm,
      assignmentForm,
      projectAssignments,
      archiveFilters,
      filteredArchive,
      unassignedProjects,
      totalStudents,
      totalProjects,
      completedProjects,
      successRate,
      statusCounts,
      saveUser,
      editUser,
      deleteUser,
      assignTeacher,
      removeAssignment,
      applyArchiveFilters,
      resetArchiveFilters,
      downloadPaper,
      exportStudentProgress,
      exportCompletedProjects,
      exportTeacherSummary,
      formatRole,
      formatStatus,
      formatDate
    }
  }
}
</script>

<style scoped>
.admin-dashboard-container {
  max-width: 1400px;
  margin: 0 auto;
  padding: 20px;
}

.admin-header {
  margin-bottom: 40px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 40px;
  border-radius: 16px;
  color: white;
  box-shadow: 0 10px 40px rgba(102, 126, 234, 0.2);
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 3rem;
  flex-wrap: wrap;
}

.admin-header > div:first-child {
  flex: 1;
  min-width: 300px;
}

.admin-header h1 {
  color: white;
  margin: 0 0 10px 0;
}

.admin-header p {
  color: rgba(255, 255, 255, 0.9);
  margin: 0;
}

.admin-quick-links {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
  gap: 12px;
  flex: 1;
  min-width: 350px;
}

.quick-link {
  background: rgba(255, 255, 255, 0.95);
  color: #667eea;
  padding: 12px 16px;
  border-radius: 10px;
  text-decoration: none;
  font-weight: 600;
  font-size: 0.9rem;
  transition: all 0.3s ease;
  display: inline-block;
  box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
  border: 2px solid transparent;
  text-align: center;
}

.quick-link:hover {
  background: white;
  color: #5568d3;
  transform: translateY(-3px);
  box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
  border-color: #667eea;
}

.tabs {
  display: flex;
  gap: 15px;
  margin-bottom: 30px;
  border-bottom: 3px solid #e8e8e8;
  background: #f9f9f9;
  padding: 0 20px;
  border-radius: 12px 12px 0 0;
  flex-wrap: wrap;
}

.tab-btn {
  padding: 14px 28px;
  border: none;
  background: none;
  cursor: pointer;
  font-size: 15px;
  font-weight: 500;
  color: #666;
  border-bottom: 3px solid transparent;
  transition: all 0.3s ease;
  position: relative;
}

.tab-btn:hover {
  color: #333;
  background: rgba(102, 126, 234, 0.05);
}

.tab-btn.active {
  color: #667eea;
  border-bottom-color: #667eea;
  background: rgba(102, 126, 234, 0.08);
}

.tab-content {
  animation: fadeIn 0.3s;
}

@keyframes fadeIn {
  from { opacity: 0; }
  to { opacity: 1; }
}

.tab-pane {
  min-height: 400px;
}

.section-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 30px;
}

.section-header h2 {
  margin: 0;
  font-size: 24px;
  color: #333;
  border-left: 4px solid #667eea;
  padding-left: 12px;
}

.section-header p {
  margin: 5px 0 0 0;
  color: #666;
  font-size: 14px;
}

/* Tables */
.table-container {
  background: white;
  border-radius: 12px;
  overflow: hidden;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
  border: 1px solid #f0f0f0;
  transition: box-shadow 0.3s ease;
}

.table-container:hover {
  box-shadow: 0 8px 20px rgba(0, 0, 0, 0.12);
}

.users-table,
.archive-table {
  width: 100%;
  border-collapse: collapse;
}

.users-table th,
.archive-table th {
  background: linear-gradient(135deg, #f5f7fb 0%, #eef2fa 100%);
  padding: 16px 15px;
  text-align: left;
  font-weight: 700;
  color: #333;
  border-bottom: 2px solid #667eea;
}

.users-table td,
.archive-table td {
  padding: 14px 15px;
  border-bottom: 1px solid #f0f0f0;
}

.users-table tr:hover,
.archive-table tr:hover {
  background: #f9fafb;
  transition: background-color 0.2s ease;
}

.split-table {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(320px, 1fr));
  gap: 20px;
}

.table-heading {
  font-weight: 700;
  margin-bottom: 10px;
  color: #333;
}

.empty-row {
  text-align: center;
  color: #999;
  padding: 20px 0;
  font-style: italic;
}

.role-badge,
.status-badge {
  padding: 6px 12px;
  border-radius: 12px;
  font-size: 12px;
  font-weight: 600;
  display: inline-block;
}

.status-badge.active,
.role-badge.student {
  background: #d4edda;
  color: #155724;
}

.status-badge.inactive {
  background: #f8d7da;
  color: #721c24;
}

.role-badge.teacher {
  background: #d1ecf1;
  color: #0c5460;
}

.role-badge.admin {
  background: #fff3cd;
  color: #856404;
}

.status-badge.draft {
  background: #e0e0e0;
  color: #666;
}

.status-badge.completed {
  background: #d4edda;
  color: #155724;
}

.status-badge.pending_review {
  background: #fff3cd;
  color: #856404;
}

.status-badge.in_progress {
  background: #d1ecf1;
  color: #0c5460;
}

/* Forms */
.form-group {
  margin-bottom: 22px;
}

.form-group label {
  display: block;
  font-weight: 700;
  margin-bottom: 8px;
  color: #333;
  font-size: 14px;
}

.form-group input,
.form-group select {
  width: 100%;
  padding: 12px 14px;
  border: 2px solid #e8e8e8;
  border-radius: 8px;
  font-size: 14px;
  transition: all 0.3s ease;
  background: #fff;
}

.form-group input:focus,
.form-group select:focus {
  outline: none;
  border-color: #667eea;
  box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
}

/* Modal */
.modal-overlay {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.5);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 1000;
}

.modal {
  background: white;
  border-radius: 12px;
  padding: 30px;
  width: 90%;
  max-width: 500px;
  box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
}

.modal h3 {
  margin-top: 0;
  margin-bottom: 20px;
  font-size: 20px;
  color: #333;
  border-bottom: 2px solid #667eea;
  padding-bottom: 12px;
}

.form-actions {
  display: flex;
  gap: 12px;
  justify-content: flex-end;
  margin-top: 30px;
}

/* Assignment */
.assignment-container {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 30px;
}

.assignment-form {
  background: white;
  padding: 28px;
  border-radius: 12px;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
  border: 1px solid #f0f0f0;
}

.assignment-form h3 {
  margin-top: 0;
  margin-bottom: 24px;
  font-size: 18px;
  color: #333;
  border-bottom: 2px solid #667eea;
  padding-bottom: 12px;
}

.assignments-list h3 {
  margin-bottom: 20px;
  font-size: 18px;
  color: #333;
}

.assignment-cards {
  display: grid;
  gap: 15px;
}

.assignment-card {
  background: white;
  padding: 20px;
  border-radius: 10px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
  border-left: 4px solid #667eea;
  transition: all 0.3s ease;
}

.assignment-card:hover {
  box-shadow: 0 4px 15px rgba(0, 0, 0, 0.12);
  transform: translateX(4px);
}

.assignment-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 15px;
}

.assignment-header h4 {
  margin: 0;
  color: #333;
}

.assignment-card p {
  margin: 8px 0;
  font-size: 14px;
  color: #666;
}

/* Filters */
.filter-section {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
  gap: 15px;
  margin-bottom: 30px;
  background: white;
  padding: 24px;
  border-radius: 12px;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
  border: 1px solid #f0f0f0;
}

.filter-group label {
  display: block;
  font-weight: 700;
  margin-bottom: 8px;
  font-size: 13px;
  color: #333;
  text-transform: uppercase;
  letter-spacing: 0.5px;
}

.filter-group input,
.filter-group select {
  width: 100%;
  padding: 10px 12px;
  border: 2px solid #e8e8e8;
  border-radius: 6px;
  font-size: 14px;
  transition: all 0.3s ease;
}

.filter-group input:focus,
.filter-group select:focus {
  outline: none;
  border-color: #667eea;
  box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
}

/* Reports */
.reports-container {
  background: white;
  padding: 30px;
  border-radius: 12px;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
  border: 1px solid #f0f0f0;
}

.report-summary {
  margin-bottom: 40px;
}

.report-summary h3 {
  margin-top: 0;
  margin-bottom: 20px;
  font-size: 18px;
  color: #333;
}

.stats-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 20px;
  margin-bottom: 30px;
}

.stat-card {
  background: linear-gradient(135deg, #f5f7fb 0%, #eef2fa 100%);
  padding: 24px;
  border-radius: 12px;
  border: 1px solid #e8ebf5;
  text-align: center;
}

.stat-card h4 {
  margin: 0 0 10px 0;
  font-size: 13px;
  opacity: 0.8;
  color: #666;
  text-transform: uppercase;
  letter-spacing: 0.5px;
}

.stat-value {
  margin: 0;
  font-size: 32px;
  font-weight: 800;
  color: #667eea;
}
.stat-card h4 {
  margin: 0 0 10px 0;
  font-size: 14px;
  opacity: 0.9;
}

.stat-value {
  margin: 0;
  font-size: 32px;
  font-weight: 700;
}

.export-section {
  margin-bottom: 40px;
  padding: 25px;
  background: #f9f9f9;
  border-radius: 8px;
}

.export-section h3 {
  margin-top: 0;
  margin-bottom: 20px;
}

.export-buttons {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
  gap: 15px;
}

.btn-large {
  padding: 15px 20px;
  font-size: 14px;
}

.status-breakdown {
  padding: 25px;
  background: linear-gradient(135deg, #f5f7fb 0%, #eef2fa 100%);
  border-radius: 12px;
  border: 1px solid #e8ebf5;
}

.status-breakdown h3 {
  margin-top: 0;
  margin-bottom: 20px;
  font-size: 16px;
  color: #333;
}

.breakdown-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
  gap: 15px;
}

.breakdown-item {
  background: white;
  padding: 16px;
  border-radius: 10px;
  display: flex;
  justify-content: space-between;
  align-items: center;
  border-left: 4px solid #667eea;
  box-shadow: 0 2px 6px rgba(0, 0, 0, 0.05);
  transition: all 0.3s ease;
}

.breakdown-item:hover {
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
}

.status-label {
  font-weight: 700;
  color: #333;
  font-size: 14px;
}

.status-count {
  font-size: 24px;
  font-weight: 800;
  color: #667eea;
}

/* Buttons */
.btn-primary,
.btn-secondary,
.btn-danger {
  padding: 12px 24px;
  border: none;
  border-radius: 8px;
  cursor: pointer;
  font-weight: 700;
  transition: all 0.3s ease;
  display: inline-flex;
  align-items: center;
  gap: 6px;
  font-size: 14px;
}

.btn-primary {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  box-shadow: 0 4px 15px rgba(102, 126, 234, 0.3);
}

.btn-primary:hover {
  background: linear-gradient(135deg, #5568d3 0%, #6a3d8d 100%);
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(102, 126, 234, 0.4);
}

.btn-secondary {
  background: #f0f0f0;
  color: #333;
  border: 2px solid #e0e0e0;
}

.btn-secondary:hover {
  background: #e8e8e8;
  border-color: #667eea;
  color: #667eea;
}

.btn-danger {
  background: #fee;
  color: #c33;
  border: 2px solid #fcc;
}

.btn-danger:hover {
  background: #f5c6cb;
  border-color: #dc3545;
  color: #dc3545;
}

.btn-action {
  padding: 8px 14px;
  background: #667eea;
  color: white;
  border: none;
  border-radius: 6px;
  cursor: pointer;
  font-size: 12px;
  font-weight: 600;
  margin-right: 6px;
  transition: all 0.3s ease;
}

.btn-action:hover {
  background: #5568d3;
  transform: translateY(-1px);
  box-shadow: 0 2px 8px rgba(102, 126, 234, 0.3);
}

.btn-small {
  padding: 8px 14px;
  font-size: 13px;
}

/* Empty State */
.empty-state {
  text-align: center;
  padding: 60px 20px;
  color: #999;
}

.empty-state h3 {
  color: #666;
  font-size: 18px;
}

.text-muted {
  color: #999;
  font-size: 14px;
}

/* Responsive Design */
@media (max-width: 1200px) {
  .admin-header {
    gap: 2rem;
  }

  .admin-quick-links {
    min-width: 300px;
  }
}

@media (max-width: 1024px) {
  .assignment-container {
    grid-template-columns: 1fr;
  }

  .filter-section {
    grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  }

  .admin-header {
    flex-direction: column;
    text-align: center;
  }

  .admin-quick-links {
    min-width: auto;
    width: 100%;
  }
}

@media (max-width: 768px) {
  .admin-header {
    padding: 30px 20px;
  }

  .admin-header h1 {
    font-size: 22px;
  }

  .tabs {
    flex-wrap: wrap;
    padding: 0 10px;
  }

  .stats-grid,
  .export-buttons,
  .breakdown-grid {
    grid-template-columns: 1fr;
  }

  .table-container {
    overflow-x: auto;
  }

  .users-table,
  .archive-table {
    min-width: 600px;
    font-size: 13px;
  }

  .filter-section {
    grid-template-columns: 1fr;
  }

  .admin-quick-links {
    grid-template-columns: repeat(2, 1fr);
  }
}
</style>
