<template>
  <div class="dashboard">
    <!-- TEACHER VIEW -->
    <template v-if="authStore.isTeacher">
      <div class="welcome-section">
        <h2>Welcome, {{ authStore.user?.name }}! Here's an overview of your students.</h2>
      </div>

      <!-- Stats Grid -->
      <div class="stats-section">
        <div class="stat-card">
          <div class="stat-number">{{ totalStudents }}</div>
          <div class="stat-label">Total Students</div>
        </div>
        <div class="stat-card">
          <div class="stat-number">{{ pendingSubmissions }}</div>
          <div class="stat-label">Pending Reviews</div>
        </div>
        <div class="stat-card">
          <div class="stat-number">{{ approvedCount }}</div>
          <div class="stat-label">Approved Projects</div>
        </div>
        <div class="stat-card">
          <div class="stat-number">{{ completedCount }}</div>
          <div class="stat-label">Completed Projects</div>
        </div>
      </div>

      <!-- Tabs -->
      <div class="tabs-section">
        <div class="tabs">
          <button
            class="tab-btn"
            :class="{ active: activeMentorTab === 'students' }"
            @click="activeMentorTab = 'students'"
          >
            My Students
          </button>
          <button
            class="tab-btn"
            :class="{ active: activeMentorTab === 'pending' }"
            @click="activeMentorTab = 'pending'"
          >
            Pending Review ({{ pendingSubmissions }})
          </button>
          <button
            class="tab-btn"
            :class="{ active: activeMentorTab === 'recent' }"
            @click="activeMentorTab = 'recent'"
          >
            Recent Activities
          </button>
        </div>

        <!-- Loading State -->
        <div v-if="loading" class="loading-spinner">
          <p>Loading dashboard...</p>
        </div>

        <!-- Tab Content: Students -->
        <div v-else-if="activeMentorTab === 'students'" class="tab-content">
          <div v-if="students.length === 0" class="empty-state">
            <p>You don't have any assigned students yet.</p>
          </div>

          <div v-else class="students-grid">
            <div v-for="student in students" :key="student.id" class="student-card">
              <div class="student-header">
                <h3>{{ student.name }}</h3>
                <span class="student-email">AY {{ student.academicYear }}</span>
              </div>

              <div class="student-status-row">
                <span class="status-badge" :class="studentStatusClass(student)">
                  {{ studentStatusLabel(student) }}
                </span>
              </div>
            </div>
          </div>
        </div>

        <!-- Tab Content: Pending -->
        <div v-else-if="activeMentorTab === 'pending'" class="tab-content">
          <div v-if="pendingProjects.length === 0" class="empty-state">
            <p>No pending reviews at the moment.</p>
          </div>
          <div v-else class="pending-grid">
            <div v-for="project in pendingProjects" :key="project.id" class="pending-card">
              <h3>{{ project.title }}</h3>
              <p>Student: {{ project.studentName }}</p>
              <p>Awaiting: {{ project.awaitingAction }}</p>
              <router-link :to="`/projects/${project.id}`" class="btn-review">
                Review Project
              </router-link>
            </div>
          </div>
        </div>

        <!-- Tab Content: Recent Activities -->
        <div v-else-if="activeMentorTab === 'recent'" class="tab-content">
          <div v-if="recentActivities.length === 0" class="empty-state">
            <p>No recent activities.</p>
          </div>
          <div v-else class="activities-list">
            <div v-for="activity in recentActivities" :key="activity.id" class="activity-item">
              <p><strong>{{ activity.studentName }}</strong> {{ activity.action }}</p>
              <small>{{ formatDate(activity.timestamp) }}</small>
            </div>
          </div>
        </div>
      </div>
    </template>

    <!-- STUDENT VIEW -->
    <template v-else>
      <div class="welcome-section">
        <h2>Student Research Papers</h2>
        <p>
          Browse successful research papers from our institution and get inspired for your own research journey.
        </p>
      </div>

    <!-- Search and Filter Section -->
    <div class="search-filter-section">
      <div class="search-box">
        <input
          v-model="searchQuery"
          type="text"
          placeholder="Search by title, author, or keywords..."
          class="search-input"
        />
      </div>

      <div class="filters">
        <div class="filter-group">
          <label>Academic Year</label>
          <select v-model="selectedYear">
            <option value="">All Years</option>
            <option value="2026">2026</option>
            <option value="2025">2025</option>
            <option value="2024">2024</option>
          </select>
        </div>

        <div class="filter-group">
          <label>Research Focus</label>
          <select v-model="selectedStatus">
            <option value="">All Topics</option>
            <option value="machine-learning">Machine Learning</option>
            <option value="cloud-computing">Cloud Computing</option>
            <option value="blockchain">Blockchain</option>
            <option value="web-development">Web Development</option>
            <option value="cybersecurity">Cybersecurity</option>
            <option value="data-science">Data Science</option>
            <option value="iot">IoT</option>
            <option value="mobile-development">Mobile Development</option>
          </select>
        </div>

        <div class="filter-group">
          <label>Courses</label>
          <select v-model="selectedDepartment">
            <option value="">All Courses</option>
            <option value="engineering">ENGINEERING</option>
            <option value="alumni">ALUMNI</option>
            <option value="it">IT</option>
            <option value="cpe">CPE</option>
          </select>
        </div>

        <button @click="clearFilters" class="btn-clear">
          Clear Filters
        </button>
      </div>
    </div>

    <!-- Statistics -->
    <div class="stats-section">
      <div class="stat-card">
        <div class="stat-number">{{ papers.length }}</div>
        <div class="stat-label">Total Papers</div>
      </div>
      <div class="stat-card">
        <div class="stat-number">{{ approvedPapersCount }}</div>
        <div class="stat-label">Approved Papers</div>
      </div>
      <div class="stat-card">
        <div class="stat-number">{{ filteredPapers.length }}</div>
        <div class="stat-label">Matching Results</div>
      </div>
    </div>

    <!-- Results -->
    <div class="results-section">
      <div v-if="loading" class="loading">Loading research papers...</div>
      <div v-else-if="filteredPapers.length === 0" class="empty-state">
        <p>No papers found matching your criteria. Try adjusting your filters.</p>
      </div>

      <div v-else class="papers-grid">
        <div v-for="paper in filteredPapers" :key="paper.id" class="paper-card">
          <div class="paper-status">
            <span class="status-badge" :class="`status-${paper.status}`">
              {{ formatStatus(paper.status) }}
            </span>
            <span class="year-badge">{{ paper.academicYear }}</span>
          </div>

          <div class="paper-header">
            <h3 class="paper-title">{{ paper.title }}</h3>
          </div>

          <div class="paper-authors">
            <strong>{{ paper.studentName }}</strong>
            <span class="mentor-info">Mentor: {{ paper.mentorName }}</span>
          </div>

          <div class="paper-details">
            <div class="detail-row">
              <span class="label">Department:</span>
              <span class="value">{{ paper.department }}</span>
            </div>
            <div class="detail-row">
              <span class="label">Research Focus:</span>
              <span class="value">{{ paper.researchFocus }}</span>
            </div>
            <div class="detail-row">
              <span class="label">Completion Date:</span>
              <span class="value">{{ formatDate(paper.completionDate) }}</span>
            </div>
          </div>

          <div class="paper-abstract">
            <p>{{ paper.abstract }}</p>
          </div>

          <div class="paper-keywords">
            <strong>Keywords:</strong>
            <div class="keywords">
              <span v-for="keyword in paper.keywords" :key="keyword" class="keyword">
                {{ keyword }}
              </span>
            </div>
          </div>

          <div class="paper-actions">
            <button @click="viewPaperDetails(paper)" class="btn-view">
              View Details
            </button>
            <button @click="downloadPaper(paper)" class="btn-download">
              Download PDF
            </button>
          </div>
        </div>
      </div>
    </div>

    <!-- Paper Details Modal -->
    <div v-if="selectedPaper" class="modal-overlay" @click="selectedPaper = null">
      <div class="modal-content" @click.stop>
        <button class="modal-close" @click="selectedPaper = null">&times;</button>

        <div class="modal-header">
          <h2>{{ selectedPaper.title }}</h2>
          <span class="status-badge" :class="`status-${selectedPaper.status}`">
            {{ formatStatus(selectedPaper.status) }}
          </span>
        </div>

        <div class="modal-body">
          <section class="detail-section">
            <h4>Authors & Mentors</h4>
            <p><strong>Student:</strong> {{ selectedPaper.studentName }}</p>
            <p><strong>Mentor:</strong> {{ selectedPaper.mentorName }}</p>
            <p><strong>Academic Year:</strong> {{ selectedPaper.academicYear }}</p>
          </section>

          <section class="detail-section">
            <h4>Research Information</h4>
            <p><strong>Department:</strong> {{ selectedPaper.department }}</p>
            <p><strong>Research Focus:</strong> {{ selectedPaper.researchFocus }}</p>
            <p><strong>Status:</strong> {{ formatStatus(selectedPaper.status) }}</p>
          </section>

          <section class="detail-section">
            <h4>Abstract</h4>
            <p>{{ selectedPaper.abstract }}</p>
          </section>

          <section class="detail-section">
            <h4>Keywords</h4>
            <div class="keywords">
              <span v-for="keyword in selectedPaper.keywords" :key="keyword" class="keyword">
                {{ keyword }}
              </span>
            </div>
          </section>

          <section class="detail-section">
            <h4>Completion Details</h4>
            <p><strong>Date Completed:</strong> {{ formatDate(selectedPaper.completionDate) }}</p>
            <p><strong>Date Approved:</strong> {{ formatDate(selectedPaper.approvalDate) }}</p>
            <p><strong>Grade/Score:</strong> {{ selectedPaper.score }}</p>
          </section>

          <section class="detail-section">
            <h4>File Information</h4>
            <p><strong>File Name:</strong> {{ selectedPaper.fileName }}</p>
            <p><strong>File Size:</strong> {{ selectedPaper.fileSize }}</p>
            <p><strong>Format:</strong> PDF</p>
          </section>
        </div>

        <div class="modal-footer">
          <button @click="downloadPaper(selectedPaper)" class="btn-download">
            Download Full Paper
          </button>
          <button @click="selectedPaper = null" class="btn-close">
            Close
          </button>
        </div>
      </div>
    </div>
    </template>
  </div>
</template>

<script>
import { ref, computed, onMounted } from 'vue'
import { useAuthStore } from '@/stores/auth'
import api from '@/api/axios'

export default {
  name: 'Dashboard',
  setup() {
    const authStore = useAuthStore()

    // Mentor Dashboard Data
    const activeMentorTab = ref('students')
    const students = ref([])
    const pendingProjects = ref([])
    const recentActivities = ref([])
    const loading = ref(true)

    const totalStudents = computed(() => students.value.length)
    const pendingSubmissions = computed(() => 
      students.value.reduce((total, s) => 
        total + s.projects.filter(p => p.status === 'in_progress').length, 0
      )
    )
    const approvedCount = computed(() => 
      students.value.reduce((total, s) => 
        total + s.projects.filter(p => p.status === 'approved').length, 0
      )
    )
    const completedCount = computed(() => 
      students.value.reduce((total, s) => 
        total + s.projects.filter(p => p.status === 'completed').length, 0
      )
    )

    // Load mentor data
    const loadMentorData = async () => {
      try {
        // Mock data for mentor (multiple students)
        students.value = [
          {
            id: 1,
            name: 'Althea Ramos',
            email: 'althea.ramos@spup.edu.ph',
            academicYear: '2025',
            projects: [
              {
                id: 1,
                title: 'AI Ethics Research',
                status: 'in_progress',
                submissions: [
                  { created_at: '2025-09-15', status: 'pending' }
                ]
              }
            ]
          },
          {
            id: 2,
            name: 'Miguel Santos',
            email: 'miguel.santos@spup.edu.ph',
            academicYear: '2025',
            projects: [
              {
                id: 2,
                title: 'Cloud Security Framework',
                status: 'pending_review',
                submissions: [
                  { created_at: '2025-09-10', status: 'submitted' }
                ]
              }
            ]
          },
          {
            id: 3,
            name: 'Bianca Lopez',
            email: 'bianca.lopez@spup.edu.ph',
            academicYear: '2024',
            projects: [
              {
                id: 3,
                title: 'Smart Campus IoT',
                status: 'completed',
                submissions: [
                  { created_at: '2025-08-28', status: 'approved' }
                ]
              }
            ]
          }
        ]

        pendingProjects.value = [
          {
            id: 2,
            title: 'Cloud Security Framework',
            studentName: 'Miguel Santos',
            awaitingAction: 'Proposal Review'
          },
          {
            id: 1,
            title: 'AI Ethics Research',
            studentName: 'Althea Ramos',
            awaitingAction: 'Milestone Approval'
          }
        ]

        recentActivities.value = [
          {
            id: 1,
            studentName: 'Althea Ramos',
            action: 'submitted a new file',
            timestamp: new Date().toISOString()
          },
          {
            id: 2,
            studentName: 'Miguel Santos',
            action: 'requested feedback',
            timestamp: new Date(Date.now() - 3600 * 1000).toISOString()
          },
          {
            id: 3,
            studentName: 'Bianca Lopez',
            action: 'completed a milestone',
            timestamp: new Date(Date.now() - 3 * 3600 * 1000).toISOString()
          }
        ]
      } catch (error) {
        console.error('Error loading mentor data:', error)
      } finally {
        loading.value = false
      }
    }

    // Student Dashboard Data
    const searchQuery = ref('')
    const selectedYear = ref('')
    const selectedStatus = ref('')
    const selectedDepartment = ref('')
    const selectedPaper = ref(null)
    const papers = ref([])

    // Fetch papers from API
    const fetchPapers = async () => {
      try {
        const response = await api.get('/success-papers')
        if (response.data.success) {
          papers.value = response.data.data
        }
      } catch (error) {
        console.error('Error fetching success papers:', error)
      } finally {
        loading.value = false
      }
    }

    onMounted(() => {
      if (authStore.isTeacher) {
        loadMentorData()
      } else {
        fetchPapers()
      }
    })

    const approvedPapersCount = computed(() => {
      return papers.value.filter(p => p.status === 'final_approved').length
    })

    const filteredPapers = computed(() => {
      return papers.value.filter(paper => {
        const matchesSearch =
          paper.title.toLowerCase().includes(searchQuery.value.toLowerCase()) ||
          paper.studentName.toLowerCase().includes(searchQuery.value.toLowerCase()) ||
          paper.keywords.some(k => k.toLowerCase().includes(searchQuery.value.toLowerCase()))

        const matchesYear = !selectedYear.value || paper.academicYear == selectedYear.value
        const matchesStatus = !selectedStatus.value || paper.status === selectedStatus.value
        const matchesDepartment = !selectedDepartment.value || paper.department === selectedDepartment.value

        return matchesSearch && matchesYear && matchesStatus && matchesDepartment
      })
    })

    const formatStatus = (status) => {
      const statuses = {
        final_approved: 'Final Paper Approved',
        submitted: 'Submitted',
        draft: 'Draft'
      }
      return statuses[status] || status
    }

    const studentStatusLabel = (student) => {
      const status = student.projects?.[0]?.status
      const map = {
        in_progress: 'Ongoing',
        pending_review: 'Submitted',
        proposal_approved: 'Submitted',
        completed: 'Approved',
        draft: 'Ongoing'
      }
      return map[status] || (status ? formatStatus(status) : 'No Submission')
    }

    const studentStatusClass = (student) => {
      const status = student.projects?.[0]?.status
      const map = {
        in_progress: 'in_progress',
        pending_review: 'pending_review',
        proposal_approved: 'pending_review',
        completed: 'completed',
        draft: 'draft'
      }
      return map[status] || 'draft'
    }

    const formatDate = (date) => {
      return new Date(date).toLocaleDateString('en-PH', {
        year: 'numeric',
        month: 'long',
        day: 'numeric'
      })
    }

    const viewPaperDetails = (paper) => {
      selectedPaper.value = paper
    }

    const downloadPaper = (paper) => {
      alert(`Downloading: ${paper.fileName}`)
    }

    const clearFilters = () => {
      searchQuery.value = ''
      selectedYear.value = ''
      selectedStatus.value = ''
      selectedDepartment.value = ''
    }

    return {
      authStore,
      // Mentor
      activeMentorTab,
      students,
      pendingProjects,
      recentActivities,
      loading,
      totalStudents,
      pendingSubmissions,
      approvedCount,
      completedCount,
      formatStatus,
      formatDate,
      // Student
      searchQuery,
      selectedYear,
      selectedStatus,
      selectedDepartment,
      selectedPaper,
      papers,
      approvedPapersCount,
      filteredPapers,
      viewPaperDetails,
      downloadPaper,
      clearFilters,
      studentStatusLabel,
      studentStatusClass
    }
  }
}
</script>

<style scoped>
.dashboard {
  padding: 20px;
  max-width: 1400px;
  margin: 0 auto;
}

.welcome-section {
  background: #667eea;
  color: white;
  padding: 40px;
  border-radius: 12px;
  margin-bottom: 30px;
  box-shadow: 0 4px 20px rgba(102, 126, 234, 0.2);
  border-bottom: 3px solid #5568d3;
  text-align: center;
}

.welcome-section h2 {
  margin: 0 0 10px 0;
  font-size: 32px;
}

.welcome-section p {
  margin: 0;
  font-size: 16px;
  opacity: 0.9;
}

.search-filter-section {
  background: white;
  padding: 20px;
  border-radius: 8px;
  margin-bottom: 30px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

.search-box {
  margin-bottom: 20px;
}

.search-input {
  width: 100%;
  padding: 12px 16px;
  border: 1px solid #ddd;
  border-radius: 6px;
  font-size: 16px;
}

.search-input:focus {
  outline: none;
  border-color: #667eea;
  box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
}

.filters {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 15px;
  align-items: flex-end;
}

.filter-group {
  display: flex;
  flex-direction: column;
}

.filter-group label {
  font-weight: 600;
  color: #333;
  margin-bottom: 8px;
  font-size: 14px;
}

.filter-group select {
  padding: 10px;
  border: 1px solid #ddd;
  border-radius: 6px;
  font-size: 14px;
}

.filter-group select:focus {
  outline: none;
  border-color: #667eea;
  box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
}

.btn-clear {
  padding: 10px 20px;
  background: #e0e0e0;
  border: none;
  border-radius: 6px;
  cursor: pointer;
  font-weight: 600;
  color: #333;
  transition: all 0.2s;
}

.btn-clear:hover {
  background: #d0d0d0;
}

.stats-section {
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

.stat-number {
  font-size: 32px;
  font-weight: 700;
  margin-bottom: 8px;
}

.stat-label {
  font-size: 14px;
  opacity: 0.9;
}

.results-section {
  margin-bottom: 30px;
}

.loading {
  text-align: center;
  padding: 60px 20px;
  color: #999;
  background: white;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

.empty-state {
  text-align: center;
  padding: 60px 20px;
  color: #999;
  background: white;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

.papers-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(350px, 1fr));
  gap: 20px;
}

.paper-card {
  background: white;
  border: 1px solid #ddd;
  border-radius: 8px;
  padding: 20px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
  transition: all 0.3s;
  display: flex;
  flex-direction: column;
}

.paper-card:hover {
  box-shadow: 0 4px 16px rgba(102, 126, 234, 0.2);
  transform: translateY(-2px);
}

.paper-status {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 12px;
}

.status-badge {
  padding: 6px 12px;
  border-radius: 20px;
  font-size: 12px;
  font-weight: 600;
}

.status-final_approved {
  background: #d4edda;
  color: #155724;
}

.status-submitted {
  background: #fff3cd;
  color: #856404;
}

.status-draft {
  background: #d1ecf1;
  color: #0c5460;
}

.year-badge {
  background: #e7e7ff;
  color: #667eea;
  padding: 4px 10px;
  border-radius: 4px;
  font-size: 12px;
  font-weight: 600;
}

.paper-header {
  margin-bottom: 12px;
}

.paper-title {
  margin: 0;
  color: #333;
  font-size: 16px;
  line-height: 1.4;
}

.paper-authors {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 15px;
  padding: 10px;
  background: #f9f9f9;
  border-radius: 4px;
  font-size: 13px;
}

.mentor-info {
  color: #666;
  font-size: 12px;
}

.paper-details {
  margin-bottom: 15px;
  font-size: 13px;
}

.detail-row {
  display: flex;
  justify-content: space-between;
  margin-bottom: 6px;
  padding: 4px 0;
}

.detail-row .label {
  font-weight: 600;
  color: #666;
}

.detail-row .value {
  color: #333;
}

.paper-abstract {
  margin-bottom: 15px;
  padding: 12px;
  background: #f5f5f5;
  border-left: 3px solid #667eea;
  border-radius: 4px;
}

.paper-abstract p {
  margin: 0;
  font-size: 13px;
  line-height: 1.5;
  color: #666;
}

.paper-keywords {
  margin-bottom: 15px;
}

.paper-keywords strong {
  display: block;
  margin-bottom: 8px;
  color: #333;
  font-size: 12px;
}

.keywords {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
}

.keyword {
  display: inline-block;
  background: #e7e7ff;
  color: #667eea;
  padding: 4px 10px;
  border-radius: 16px;
  font-size: 11px;
  font-weight: 600;
}

.paper-actions {
  display: flex;
  gap: 10px;
  margin-top: auto;
}

.btn-view,
.btn-download,
.btn-close {
  flex: 1;
  padding: 10px;
  border: none;
  border-radius: 6px;
  cursor: pointer;
  font-weight: 600;
  font-size: 13px;
  transition: all 0.2s;
}

.btn-view {
  background: #667eea;
  color: white;
}

.btn-view:hover {
  background: #5568d3;
}

.btn-download {
  background: #667eea;
  color: white;
  box-shadow: 0 3px 12px rgba(102, 126, 234, 0.3);
  border-bottom: 2px solid #5568d3;
}

.btn-download:hover {
  background: #5568d3;
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(102, 126, 234, 0.4);
}

.btn-close {
  background: #e0e0e0;
  color: #333;
}

.btn-close:hover {
  background: #d0d0d0;
}

/* Modal Styles */
.modal-overlay {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.5);
  display: flex;
  justify-content: center;
  align-items: center;
  z-index: 1000;
  padding: 20px;
}

.modal-content {
  background: white;
  border-radius: 8px;
  max-width: 700px;
  width: 100%;
  max-height: 90vh;
  overflow-y: auto;
  box-shadow: 0 10px 40px rgba(0, 0, 0, 0.3);
  position: relative;
}

.modal-close {
  position: absolute;
  top: 15px;
  right: 15px;
  background: transparent;
  border: none;
  font-size: 28px;
  cursor: pointer;
  color: #999;
}

.modal-close:hover {
  color: #333;
}

.modal-header {
  padding: 25px;
  border-bottom: 1px solid #ddd;
  display: flex;
  justify-content: space-between;
  align-items: start;
  gap: 15px;
}

.modal-header h2 {
  margin: 0;
  color: #333;
  font-size: 20px;
}

.modal-body {
  padding: 25px;
}

.detail-section {
  margin-bottom: 25px;
}

.detail-section h4 {
  color: #667eea;
  font-size: 14px;
  font-weight: 700;
  margin: 0 0 12px 0;
  text-transform: uppercase;
  letter-spacing: 0.5px;
}

.detail-section p {
  margin: 6px 0;
  color: #666;
  font-size: 14px;
  line-height: 1.6;
}

.detail-section strong {
  color: #333;
}

.modal-footer {
  padding: 20px 25px;
  border-top: 1px solid #ddd;
  display: flex;
  gap: 10px;
  justify-content: flex-end;
}

/* Mentor Dashboard Styles */
.tabs-section {
  margin-top: 30px;
}

.tabs {
  display: flex;
  gap: 10px;
  margin-bottom: 20px;
  border-bottom: 2px solid #e0e0e0;
}

.tab-btn {
  padding: 12px 20px;
  background: transparent;
  border: none;
  border-bottom: 3px solid transparent;
  cursor: pointer;
  font-weight: 600;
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
  margin-top: 20px;
}

.students-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(400px, 1fr));
  gap: 20px;
}

.student-card {
  background: white;
  border: 1px solid #ddd;
  border-radius: 8px;
  padding: 20px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
  transition: all 0.3s;
}

.student-card:hover {
  box-shadow: 0 4px 16px rgba(102, 126, 234, 0.2);
  transform: translateY(-2px);
}

.student-header {
  margin-bottom: 15px;
}

.student-header h3 {
  margin: 0 0 5px 0;
  color: #333;
}

.student-email {
  color: #666;
  font-size: 14px;
}

.projects-list h4 {
  margin: 15px 0 10px 0;
  color: #667eea;
  font-size: 14px;
}

.project-item {
  padding: 12px;
  background: #f9f9f9;
  border-left: 3px solid #667eea;
  border-radius: 4px;
  margin-bottom: 10px;
}

.project-title {
  margin-bottom: 8px;
}

.project-title a {
  color: #667eea;
  text-decoration: none;
  font-weight: 600;
}

.project-title a:hover {
  text-decoration: underline;
}

.project-meta {
  display: flex;
  gap: 10px;
  font-size: 12px;
  margin-bottom: 8px;
}

.status-badge {
  padding: 4px 10px;
  border-radius: 12px;
  font-weight: 600;
}

.status-badge.in_progress {
  background: #fff3cd;
  color: #856404;
}

.status-badge.approved {
  background: #d4edda;
  color: #155724;
}

.status-badge.completed {
  background: #cfe2ff;
  color: #084298;
}

.submission-count {
  color: #666;
}

.latest-submission {
  font-size: 12px;
  color: #999;
}

.submission-status {
  margin-left: 8px;
  padding: 2px 6px;
  border-radius: 8px;
  background: #e0e0e0;
  color: #333;
}

.view-projects-link {
  margin-top: 15px;
  text-align: center;
}

.btn-view-projects {
  color: #667eea;
  text-decoration: none;
  font-weight: 600;
  font-size: 14px;
}

.btn-view-projects:hover {
  text-decoration: underline;
}

.btn-review {
  display: inline-block;
  background: #667eea;
  color: white;
  padding: 8px 16px;
  border-radius: 6px;
  text-decoration: none;
  font-weight: 600;
  font-size: 13px;
  transition: all 0.3s;
}

.btn-review:hover {
  background: #5568d3;
  transform: translateY(-2px);
}

.pending-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
  gap: 20px;
}

.pending-card {
  background: white;
  border: 1px solid #ffc107;
  border-radius: 8px;
  padding: 20px;
  box-shadow: 0 2px 8px rgba(255, 193, 7, 0.2);
}

.pending-card h3 {
  margin: 0 0 10px 0;
  color: #333;
}

.pending-card p {
  margin: 5px 0;
  color: #666;
}

.activities-list {
  display: flex;
  flex-direction: column;
  gap: 15px;
}

.activity-item {
  background: white;
  border-left: 4px solid #667eea;
  padding: 15px;
  border-radius: 4px;
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05);
}

.activity-item p {
  margin: 0 0 5px 0;
  color: #333;
}

.activity-item small {
  color: #999;
}

.no-projects {
  color: #999;
  font-style: italic;
  padding: 8px;
}

.loading-spinner {
  text-align: center;
  padding: 40px;
  color: #999;
}

@media (max-width: 768px) {
  .papers-grid {
    grid-template-columns: 1fr;
  }

  .filters {
    grid-template-columns: 1fr;
  }

  .paper-authors {
    flex-direction: column;
    align-items: flex-start;
    gap: 6px;
  }

  .students-grid {
    grid-template-columns: 1fr;
  }

  .tabs {
    flex-wrap: wrap;
  }

  .modal-content {
    max-height: 100vh;
  }
}
</style>
