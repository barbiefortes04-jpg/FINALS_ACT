<template>
  <div class="project-detail-container">
    <div v-if="loading" class="loading-spinner">
      <p>Loading project details...</p>
    </div>

    <div v-else-if="project" class="project-detail">
      <!-- Project Header -->
      <div class="project-header-section">
        <div class="header-content">
          <h1>{{ project.title }}</h1>
          <p class="research-field" v-if="project.research_field">
            {{ project.research_field }}
          </p>
        </div>
        <div class="status-display">
          <span class="status-badge" :class="project.status">
            {{ formatStatus(project.status) }}
          </span>
        </div>
      </div>

      <!-- Project Info Grid -->
      <div class="info-grid">
        <div class="info-card">
          <h3>Description</h3>
          <p>{{ project.description || 'No description provided' }}</p>
        </div>

        <div class="info-card">
          <h3>Mentor</h3>
          <p v-if="project.mentor">
            <strong>{{ project.mentor.name }}</strong><br>
            <small>{{ project.mentor.email }}</small>
          </p>
          <p v-else class="no-mentor">No mentor assigned yet</p>
        </div>

        <div class="info-card">
          <h3>Timeline</h3>
          <div class="timeline-info">
            <p v-if="project.start_date">
              <strong>Start:</strong> {{ formatDate(project.start_date) }}
            </p>
            <p v-if="project.submission_deadline">
              <strong>Deadline:</strong> {{ formatDate(project.submission_deadline) }}
            </p>
            <p v-if="project.completion_date">
              <strong>Completed:</strong> {{ formatDate(project.completion_date) }}
            </p>
          </div>
        </div>

        <div class="info-card" v-if="project.grade">
          <h3>Grade</h3>
          <p class="grade-display">{{ project.grade }}</p>
        </div>
      </div>

      <!-- Research Progress Timeline/Checklist -->
      <div class="progress-section">
        <h2>Research Progress Checklist</h2>
        <div class="checklist">
          <div class="checklist-item" :class="{ completed: isStatusCompleted('pending_proposal') }">
            <span class="checkbox"></span>
            <span class="label">Submit Proposal</span>
            <span class="status-text">
              {{ project.status === 'draft' ? 'Pending' : 'Completed' }}
            </span>
          </div>

          <div class="checklist-item" :class="{ completed: isStatusCompleted('proposal_approved') }">
            <span class="checkbox"></span>
            <span class="label">Get Proposal Approved</span>
            <span class="status-text">
              {{ ['proposal_approved', 'in_progress', 'completed'].includes(project.status) ? 'Approved' : 'Awaiting' }}
            </span>
          </div>

          <div class="checklist-item" :class="{ completed: isStatusCompleted('in_progress') }">
            <span class="checkbox"></span>
            <span class="label">Begin Research & Writing</span>
            <span class="status-text">
              {{ ['in_progress', 'pending_review', 'completed'].includes(project.status) ? 'In Progress' : 'Waiting' }}
            </span>
          </div>

          <div class="checklist-item" :class="{ completed: isStatusCompleted('pending_review') }">
            <span class="checkbox"></span>
            <span class="label">Submit for Review</span>
            <span class="status-text">
              {{ ['pending_review', 'revision_required', 'final_paper_submitted', 'completed'].includes(project.status) ? 'Submitted' : 'Not Yet' }}
            </span>
          </div>

          <div class="checklist-item" :class="{ completed: isStatusCompleted('completed') }">
            <span class="checkbox"></span>
            <span class="label">Final Paper Approved</span>
            <span class="status-text">
              {{ project.status === 'completed' ? 'Completed' : 'In Progress' }}
            </span>
          </div>
        </div>
      </div>

      <!-- Mentor's Latest Feedback -->
      <div class="feedback-section">
        <h2>Latest Feedback from Mentor</h2>
        <div v-if="latestFeedback" class="feedback-display">
          <div class="feedback-header">
            <strong>{{ latestFeedback.user.name }}</strong>
            <span class="feedback-type">{{ formatCommentType(latestFeedback.comment_type) }}</span>
            <small>{{ formatDateTime(latestFeedback.created_at) }}</small>
          </div>
          <div class="feedback-content">
            {{ latestFeedback.content }}
          </div>
        </div>
        <div v-else class="no-feedback">
          <p>No feedback yet from your mentor.</p>
        </div>
      </div>

      <!-- File Upload Section -->
      <div class="upload-section" v-if="authStore.isStudent && project.student_id === authStore.user?.id">
        <h2>Submit New Version</h2>
        <div class="upload-form">
          <div class="form-group">
            <label for="submission_type">Submission Type *</label>
            <select id="submission_type" v-model="uploadForm.submission_type" required>
              <option value="">Select submission type</option>
              <option value="proposal">Proposal</option>
              <option value="chapter_1">Chapter 1</option>
              <option value="chapter_2">Chapter 2</option>
              <option value="chapter_3">Chapter 3</option>
              <option value="draft">Draft</option>
              <option value="final_paper">Final Paper</option>
              <option value="supplementary">Supplementary Material</option>
            </select>
          </div>

          <div class="form-group">
            <label for="file">Select File (PDF or DOC) *</label>
            <input
              id="file"
              type="file"
              @change="onFileSelected"
              accept=".pdf,.doc,.docx"
              required
            />
            <small>Max size: 10MB (PDF, DOC, DOCX)</small>
          </div>

          <div class="form-group">
            <label for="notes">Additional Notes</label>
            <textarea
              id="notes"
              v-model="uploadForm.notes"
              placeholder="Add any notes about this submission..."
              rows="3"
            ></textarea>
          </div>

          <div v-if="uploadError" class="error-message">
            {{ uploadError }}
          </div>

          <button
            @click="handleFileUpload"
            class="btn-primary"
            :disabled="isUploading || !uploadForm.submission_type || !selectedFile"
          >
            {{ isUploading ? 'Uploading...' : 'Upload Submission' }}
          </button>
        </div>
      </div>

      <!-- Submissions History -->
      <div class="submissions-section">
        <h2>Submission History</h2>
        <div v-if="submissions.length === 0" class="no-submissions">
          <p>No submissions yet</p>
        </div>
        <div v-else class="submissions-list">
          <div v-for="submission in submissions" :key="submission.id" class="submission-item">
            <div class="submission-header">
              <div class="submission-info">
                <strong>{{ submission.submission_type | formatSubmissionType }}</strong>
                <span class="version-badge">v{{ submission.version }}</span>
                <span class="submission-status" :class="submission.status">
                  {{ submission.status | capitalize }}
                </span>
              </div>
              <small>{{ formatDateTime(submission.created_at) }}</small>
            </div>
            <div class="submission-details">
              <p>{{ submission.file_name }} ({{ formatFileSize(submission.file_size) }})</p>
              <p v-if="submission.notes" class="submission-notes">{{ submission.notes }}</p>
              <button @click="downloadFile(submission.id)" class="btn-secondary-small">
                Download
              </button>
            </div>
          </div>
        </div>
      </div>

      <!-- Comments/Feedback Thread -->
      <div class="comments-section">
        <h2>All Feedback Comments</h2>
        <div v-if="comments.length === 0" class="no-comments">
          <p>No comments yet</p>
        </div>
        <div v-else class="comments-list">
          <div v-for="comment in comments" :key="comment.id" class="comment-item">
            <div class="comment-header">
              <strong>{{ comment.user.name }}</strong>
              <span class="comment-type" :class="comment.comment_type">
                {{ formatCommentType(comment.comment_type) }}
              </span>
              <small>{{ formatDateTime(comment.created_at) }}</small>
            </div>
            <div class="comment-content">
              {{ comment.content }}
            </div>
          </div>
        </div>

        <!-- Add Comment (Student/Mentor) -->
        <div class="add-comment-section">
          <h3>Add Comment</h3>
          <div class="comment-form">
            <div class="form-group">
              <label for="comment_type">Comment Type</label>
              <select id="comment_type" v-model="newComment.comment_type">
                <option value="general">General</option>
                <option value="question">Question</option>
                <option value="feedback">Feedback</option>
                <option value="revision_request">Revision Request</option>
                <option v-if="authStore.isTeacher || authStore.isAdmin" value="approval">Approval</option>
              </select>
            </div>

            <div class="form-group">
              <label for="comment_content">Your Comment</label>
              <textarea
                id="comment_content"
                v-model="newComment.content"
                placeholder="Type your feedback here..."
                rows="4"
              ></textarea>
            </div>

            <button @click="postComment" class="btn-primary" :disabled="isPostingComment">
              {{ isPostingComment ? 'Posting...' : 'Post Comment' }}
            </button>
          </div>
        </div>
      </div>

      <!-- Mentor Action Buttons (Mentor/Admin only) -->
      <div v-if="(authStore.isTeacher || authStore.isAdmin) && project.teacher_id === authStore.user?.id" class="teacher-actions-section">
        <h2>Mentor Actions</h2>
        <div class="action-buttons">
          <button @click="requestRevisions" class="btn-warning" :disabled="isUpdatingStatus">
            Request Revisions
          </button>
          <button @click="approveMilestone" class="btn-success" :disabled="isUpdatingStatus">
            Approve Milestone
          </button>
          <button @click="markAsCompleted" class="btn-info" :disabled="isUpdatingStatus">
            Mark as Completed
          </button>
        </div>

        <!-- Download Submission Button -->
        <div class="mentor-downloads-section">
          <h3>Download Latest Submission</h3>
          <button @click="downloadLatestSubmission" class="btn-secondary" v-if="submissions.length > 0">
            Download: {{ submissions[0].file_name }}
          </button>
          <p v-else class="no-downloads">No submissions to download</p>
        </div>

        <!-- Digital Grading Rubric -->
        <div class="grading-rubric-section">
          <h3>Digital Grading Rubric</h3>
          <div class="rubric-form">
            <div class="rubric-item">
              <label for="content_quality">Content & Quality (0-25 points)</label>
              <div class="rubric-input-group">
                <input
                  id="content_quality"
                  type="number"
                  v-model.number="rubricScores.content_quality"
                  min="0"
                  max="25"
                  class="rubric-input"
                />
                <span class="rubric-label">/25</span>
              </div>
              <textarea
                v-model="rubricNotes.content_quality"
                placeholder="Notes on content quality..."
                rows="2"
                class="rubric-notes"
              ></textarea>
            </div>

            <div class="rubric-item">
              <label for="originality">Originality & Creativity (0-25 points)</label>
              <div class="rubric-input-group">
                <input
                  id="originality"
                  type="number"
                  v-model.number="rubricScores.originality"
                  min="0"
                  max="25"
                  class="rubric-input"
                />
                <span class="rubric-label">/25</span>
              </div>
              <textarea
                v-model="rubricNotes.originality"
                placeholder="Notes on originality..."
                rows="2"
                class="rubric-notes"
              ></textarea>
            </div>

            <div class="rubric-item">
              <label for="presentation">Presentation & Format (0-20 points)</label>
              <div class="rubric-input-group">
                <input
                  id="presentation"
                  type="number"
                  v-model.number="rubricScores.presentation"
                  min="0"
                  max="20"
                  class="rubric-input"
                />
                <span class="rubric-label">/20</span>
              </div>
              <textarea
                v-model="rubricNotes.presentation"
                placeholder="Notes on presentation..."
                rows="2"
                class="rubric-notes"
              ></textarea>
            </div>

            <div class="rubric-item">
              <label for="methodology">Methodology & Research (0-20 points)</label>
              <div class="rubric-input-group">
                <input
                  id="methodology"
                  type="number"
                  v-model.number="rubricScores.methodology"
                  min="0"
                  max="20"
                  class="rubric-input"
                />
                <span class="rubric-label">/20</span>
              </div>
              <textarea
                v-model="rubricNotes.methodology"
                placeholder="Notes on methodology..."
                rows="2"
                class="rubric-notes"
              ></textarea>
            </div>

            <div class="rubric-item">
              <label for="compliance">Citation & Compliance (0-10 points)</label>
              <div class="rubric-input-group">
                <input
                  id="compliance"
                  type="number"
                  v-model.number="rubricScores.compliance"
                  min="0"
                  max="10"
                  class="rubric-input"
                />
                <span class="rubric-label">/10</span>
              </div>
              <textarea
                v-model="rubricNotes.compliance"
                placeholder="Notes on citations..."
                rows="2"
                class="rubric-notes"
              ></textarea>
            </div>

            <div class="rubric-total">
              <strong>Total Score: {{ totalRubricScore }}/100</strong>
              <div class="score-percentage" :class="getScoreGrade(totalRubricScore)">
                {{ getScoreGrade(totalRubricScore) }}
              </div>
            </div>

            <button @click="submitRubricGrade" class="btn-primary" :disabled="isSubmittingGrade">
              {{ isSubmittingGrade ? 'Saving Grade...' : 'Save Grade & Send to Student' }}
            </button>
          </div>
        </div>
      </div>
    </div>

    <div v-else class="error-message">
      Project not found
    </div>
  </div>
</template>

<script>
import { ref, computed, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import api from '@/api/axios'

export default {
  name: 'ProjectDetail',
  setup() {
    const route = useRoute()
    const authStore = useAuthStore()
    const projectId = route.params.id

    const project = ref(null)
    const submissions = ref([])
    const comments = ref([])
    const loading = ref(true)
    const selectedFile = ref(null)
    const isUploading = ref(false)
    const uploadError = ref('')
    const isPostingComment = ref(false)
    const isUpdatingStatus = ref(false)
    const isSubmittingGrade = ref(false)

    const rubricScores = ref({
      content_quality: 0,
      originality: 0,
      presentation: 0,
      methodology: 0,
      compliance: 0
    })

    const rubricNotes = ref({
      content_quality: '',
      originality: '',
      presentation: '',
      methodology: '',
      compliance: ''
    })

    const uploadForm = ref({
      submission_type: '',
      notes: ''
    })

    const newComment = ref({
      content: '',
      comment_type: 'general'
    })

    const latestFeedback = computed(() => {
      const teacherComments = comments.value.filter(c => c.user.role === 'teacher')
      return mentorComments.length > 0 ? mentorComments[0] : null
    })

    const totalRubricScore = computed(() => {
      return Object.values(rubricScores.value).reduce((sum, score) => sum + (score || 0), 0)
    })

    const fetchProjectDetails = async () => {
      try {
        const response = await api.get(`/projects/${projectId}`)
        if (response.data.success) {
          project.value = response.data.data
          submissions.value = response.data.data.submissions || []
          comments.value = response.data.data.comments || []
        }
      } catch (error) {
        console.error('Error fetching project:', error)
      } finally {
        loading.value = false
      }
    }

    const onFileSelected = (event) => {
      selectedFile.value = event.target.files[0]
    }

    const handleFileUpload = async () => {
      if (!selectedFile.value || !uploadForm.value.submission_type) return

      isUploading.value = true
      uploadError.value = ''

      const formData = new FormData()
      formData.append('file', selectedFile.value)
      formData.append('submission_type', uploadForm.value.submission_type)
      formData.append('notes', uploadForm.value.notes)

      try {
        const response = await api.post(
          `/projects/${projectId}/submissions`,
          formData,
          { headers: { 'Content-Type': 'multipart/form-data' } }
        )
        if (response.data.success) {
          submissions.value.unshift(response.data.data)
          uploadForm.value = { submission_type: '', notes: '' }
          selectedFile.value = null
          document.getElementById('file').value = ''
          alert('File uploaded successfully!')
        }
      } catch (error) {
        uploadError.value = error.response?.data?.message || 'Upload failed'
      } finally {
        isUploading.value = false
      }
    }

    const downloadFile = async (submissionId) => {
      try {
        window.open(`/api/submissions/${submissionId}/download`, '_blank')
      } catch (error) {
        console.error('Download error:', error)
      }
    }

    const downloadLatestSubmission = async () => {
      if (submissions.value.length > 0) {
        await downloadFile(submissions.value[0].id)
      }
    }

    const getScoreGrade = (score) => {
      if (score >= 90) return 'grade-A'
      if (score >= 80) return 'grade-B'
      if (score >= 70) return 'grade-C'
      if (score >= 60) return 'grade-D'
      return 'grade-F'
    }

    const submitRubricGrade = async () => {
      isSubmittingGrade.value = true

      try {
        const response = await api.post(`/projects/${projectId}/grade`, {
          scores: rubricScores.value,
          notes: rubricNotes.value,
          total_score: totalRubricScore.value,
          grade_letter: getLetterGrade(totalRubricScore.value)
        })
        if (response.data.success) {
          project.value.grade = getLetterGrade(totalRubricScore.value)
          project.value.rubric_scores = rubricScores.value
          alert('Grade submitted and sent to student!')
        }
      } catch (error) {
        console.error('Error submitting grade:', error)
        alert('Failed to submit grade')
      } finally {
        isSubmittingGrade.value = false
      }
    }

    const getLetterGrade = (score) => {
      if (score >= 90) return 'A'
      if (score >= 80) return 'B'
      if (score >= 70) return 'C'
      if (score >= 60) return 'D'
      return 'F'
    }

    const postComment = async () => {
      if (!newComment.value.content.trim()) return

      isPostingComment.value = true

      try {
        const response = await api.post(`/projects/${projectId}/comments`, {
          content: newComment.value.content,
          comment_type: newComment.value.comment_type
        })
        if (response.data.success) {
          comments.value.unshift(response.data.data)
          newComment.value = { content: '', comment_type: 'general' }
        }
      } catch (error) {
        console.error('Error posting comment:', error)
      } finally {
        isPostingComment.value = false
      }
    }

    const requestRevisions = async () => {
      const reason = prompt('Why do you need revisions?')
      if (!reason) return

      isUpdatingStatus.value = true

      try {
        const response = await api.post(`/projects/${projectId}/status`, {
          status: 'revision_required',
          notes: reason
        })
        if (response.data.success) {
          project.value.status = 'revision_required'
          alert('Revision request sent to student')
        }
      } catch (error) {
        console.error('Error updating status:', error)
      } finally {
        isUpdatingStatus.value = false
      }
    }

    const approveMilestone = async () => {
      isUpdatingStatus.value = true

      try {
        const response = await api.post(`/projects/${projectId}/status`, {
          status: 'proposal_approved',
          notes: 'Proposal approved by mentor'
        })
        if (response.data.success) {
          project.value.status = 'proposal_approved'
          alert('Milestone approved! Student can now proceed.')
        }
      } catch (error) {
        console.error('Error updating status:', error)
      } finally {
        isUpdatingStatus.value = false
      }
    }

    const markAsCompleted = async () => {
      const grade = prompt('Enter final grade (e.g., A, B+, etc.):')
      if (!grade) return

      isUpdatingStatus.value = true

      try {
        const response = await api.post(`/projects/${projectId}/status`, {
          status: 'completed',
          notes: `Final grade: ${grade}`
        })
        if (response.data.success) {
          project.value.status = 'completed'
          project.value.grade = grade
          alert('Project marked as completed!')
        }
      } catch (error) {
        console.error('Error updating status:', error)
      } finally {
        isUpdatingStatus.value = false
      }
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

    const formatCommentType = (type) => {
      const types = {
        'feedback': 'Feedback',
        'question': 'Question',
        'revision_request': 'Revision Request',
        'approval': 'Approval',
        'general': 'Comment'
      }
      return types[type] || type
    }

    const formatSubmissionType = (type) => {
      return type.replace(/_/g, ' ').replace(/\b\w/g, l => l.toUpperCase())
    }

    const formatFileSize = (bytes) => {
      const sizes = ['Bytes', 'KB', 'MB', 'GB']
      if (bytes === 0) return '0 Bytes'
      const i = Math.floor(Math.log(bytes) / Math.log(1024))
      return Math.round(bytes / Math.pow(1024, i) * 100) / 100 + ' ' + sizes[i]
    }

    const isStatusCompleted = (targetStatus) => {
      const statusOrder = [
        'draft',
        'pending_proposal',
        'proposal_approved',
        'in_progress',
        'pending_review',
        'final_paper_submitted',
        'completed'
      ]
      const currentIndex = statusOrder.indexOf(project.value.status)
      const targetIndex = statusOrder.indexOf(targetStatus)
      return currentIndex >= targetIndex
    }

    onMounted(() => {
      fetchProjectDetails()
    })

    return {
      project,
      submissions,
      comments,
      loading,
      selectedFile,
      isUploading,
      uploadError,
      isPostingComment,
      isUpdatingStatus,
      isSubmittingGrade,
      uploadForm,
      newComment,
      rubricScores,
      rubricNotes,
      latestFeedback,
      totalRubricScore,
      authStore,
      onFileSelected,
      handleFileUpload,
      downloadFile,
      downloadLatestSubmission,
      postComment,
      requestRevisions,
      approveMilestone,
      markAsCompleted,
      submitRubricGrade,
      formatStatus,
      formatDate,
      formatDateTime,
      formatCommentType,
      formatSubmissionType,
      formatFileSize,
      isStatusCompleted,
      getScoreGrade,
      getLetterGrade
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
.project-detail-container {
  max-width: 1000px;
  margin: 0 auto;
}

.loading-spinner {
  text-align: center;
  padding: 40px;
  color: #999;
}

.project-detail {
  animation: fadeIn 0.3s ease;
}

@keyframes fadeIn {
  from { opacity: 0; }
  to { opacity: 1; }
}

.project-header-section {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  gap: 20px;
  margin-bottom: 30px;
  background: white;
  padding: 30px;
  border-radius: 12px;
  border-top: 4px solid #667eea;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
}

.header-content h1 {
  margin: 0 0 10px 0;
  font-size: 28px;
  color: #333;
}

.research-field {
  margin: 0;
  color: #667eea;
  font-size: 14px;
  font-weight: 500;
}

.status-display {
  display: flex;
  gap: 10px;
}

.status-badge {
  padding: 8px 16px;
  border-radius: 20px;
  font-size: 14px;
  font-weight: 600;
  text-transform: uppercase;
}

.status-badge.draft { background: #f0f0f0; color: #666; }
.status-badge.pending_proposal,
.status-badge.pending_review { background: #fff3cd; color: #856404; }
.status-badge.proposal_approved { background: #d4edda; color: #155724; }
.status-badge.in_progress { background: #cce5ff; color: #004085; }
.status-badge.completed { background: #d4edda; color: #155724; }
.status-badge.revision_required { background: #f8d7da; color: #721c24; }

.info-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
  gap: 20px;
  margin-bottom: 30px;
}

.info-card {
  background: white;
  padding: 24px;
  border-radius: 12px;
  border-left: 4px solid #667eea;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
}

.info-card h3 { margin: 0 0 15px 0; font-size: 16px; color: #333; }
.info-card p { margin: 0; color: #666; line-height: 1.6; font-size: 14px; }

.progress-section, .feedback-section, .upload-section, .submissions-section, 
.comments-section, .mentor-actions-section, .mentor-downloads-section, 
.grading-rubric-section {
  background: white;
  padding: 30px;
  margin-bottom: 30px;
  border-radius: 12px;
  border-top: 4px solid #667eea;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
}

h2 { margin-top: 0; color: #333; font-size: 20px; margin-bottom: 20px; }
h3 { margin-top: 0; color: #333; font-size: 16px; margin-bottom: 15px; }

.rubric-form, .upload-form, .comment-form {
  display: flex;
  flex-direction: column;
  gap: 15px;
}

.form-group {
  display: flex;
  flex-direction: column;
}

.form-group label {
  margin-bottom: 8px;
  font-weight: 600;
  color: #333;
  font-size: 14px;
}

.form-group input, .form-group select, .form-group textarea {
  padding: 12px;
  border: 1px solid #ddd;
  border-radius: 8px;
  font-size: 14px;
  font-family: inherit;
  transition: all 0.2s;
}

.form-group input:focus, .form-group select:focus, .form-group textarea:focus {
  outline: none;
  border-color: #667eea;
  box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
}

.action-buttons {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 15px;
  margin-bottom: 20px;
}

.btn-primary, .btn-secondary, .btn-warning, .btn-success, .btn-info {
  padding: 12px 24px;
  border: none;
  border-radius: 8px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.2s;
  font-size: 14px;
}

.btn-primary {
  background: #667eea;
  color: white;
  box-shadow: 0 3px 12px rgba(102, 126, 234, 0.3);
}

.btn-primary:hover:not(:disabled) {
  background: #5568d3;
  box-shadow: 0 4px 16px rgba(102, 126, 234, 0.4);
  transform: translateY(-2px);
}

.btn-secondary { background: #6c757d; color: white; }
.btn-warning { background: #ffc107; color: #333; }
.btn-success { background: #28a745; color: white; }
.btn-info { background: #17a2b8; color: white; }

.rubric-item {
  background: #f8f9fa;
  padding: 20px;
  border-radius: 8px;
  border-left: 4px solid #667eea;
  margin-bottom: 15px;
}

.rubric-input-group {
  display: flex;
  gap: 10px;
  align-items: center;
  margin-bottom: 10px;
}

.rubric-input {
  flex: 1;
  padding: 12px;
  border: 2px solid #e0e0e0;
  border-radius: 8px;
  font-size: 16px;
  font-weight: 600;
  color: #667eea;
}

.rubric-input:focus {
  outline: none;
  border-color: #667eea;
  box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
}

.rubric-label { font-weight: 600; color: #999; min-width: 40px; }

.rubric-notes {
  width: 100%;
  padding: 10px;
  border: 1px solid #e0e0e0;
  border-radius: 6px;
  font-size: 13px;
  font-family: inherit;
  resize: vertical;
}

.rubric-total {
  background: white;
  padding: 20px;
  border-radius: 8px;
  border: 2px solid #667eea;
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 20px;
}

.rubric-total strong { font-size: 18px; color: #333; }

.score-percentage {
  font-weight: 700;
  font-size: 16px;
  padding: 8px 16px;
  border-radius: 8px;
}

.score-percentage.grade-A { background: #d4edda; color: #155724; }
.score-percentage.grade-B { background: #cce5ff; color: #004085; }
.score-percentage.grade-C { background: #fff3cd; color: #856404; }
.score-percentage.grade-D { background: #ffe5cc; color: #8b5500; }
.score-percentage.grade-F { background: #f8d7da; color: #721c24; }

.mentor-downloads-section {
  margin-top: 20px;
  padding-top: 20px;
  border-top: 1px solid #e0e0e0;
}

@media (max-width: 768px) {
  .project-header-section { flex-direction: column; }
  .action-buttons { grid-template-columns: 1fr; }
  .rubric-total { flex-direction: column; }
}
</style>
