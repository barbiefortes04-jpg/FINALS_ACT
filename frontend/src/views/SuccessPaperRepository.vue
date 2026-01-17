<template>
  <div class="success-paper-container">
    <div class="repository-header">
      <h1>Success Paper Repository</h1>
      <p>Browse and download approved research papers from our institution</p>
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
          <label>Status</label>
          <select v-model="selectedStatus">
            <option value="">All Status</option>
            <option value="final_approved">Final Paper Approved</option>
            <option value="draft">Draft</option>
            <option value="submitted">Submitted</option>
          </select>
        </div>

        <div class="filter-group">
          <label>Department/Program</label>
          <select v-model="selectedDepartment">
            <option value="">All Programs</option>
            <option value="site">School of SITE</option>
            <option value="engineering">Engineering</option>
            <option value="business">Business</option>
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
      <div v-if="filteredPapers.length === 0" class="empty-state">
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
  </div>
</template>

<script>
import { ref, computed, onMounted } from 'vue'
import { useAuthStore } from '@/stores/auth'
import api from '@/api/axios'

export default {
  name: 'SuccessPaperRepository',
  setup() {
    const authStore = useAuthStore()

    const searchQuery = ref('')
    const selectedYear = ref('')
    const selectedStatus = ref('')
    const selectedDepartment = ref('')
    const selectedPaper = ref(null)
    const papers = ref([])
    const loading = ref(true)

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
      fetchPapers()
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
      searchQuery,
      selectedYear,
      selectedStatus,
      selectedDepartment,
      selectedPaper,
      papers,
      approvedPapersCount,
      filteredPapers,
      formatStatus,
      formatDate,
      viewPaperDetails,
      downloadPaper,
      clearFilters
    }
  }
}
</script>

<style scoped>
.success-paper-container {
  padding: 20px;
  max-width: 1400px;
  margin: 0 auto;
}

.repository-header {
  margin-bottom: 30px;
}

.repository-header h1 {
  font-size: 32px;
  color: #333;
  margin: 0 0 10px 0;
}

.repository-header p {
  color: #666;
  margin: 0;
  font-size: 16px;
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

.btn-download:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(102, 126, 234, 0.4);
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

  .modal-content {
    max-height: 100vh;
  }
}
</style>
