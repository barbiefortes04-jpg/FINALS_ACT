<template>
  <div class="admin-settings-container">
    <div class="settings-header">
      <h1>System Configuration</h1>
      <p>Manage templates, milestones, and help resources</p>
    </div>

    <!-- Tab Navigation -->
    <div class="settings-tabs">
      <button
        class="tab-btn"
        :class="{ active: activeTab === 'templates' }"
        @click="activeTab = 'templates'"
      >
        Research Templates
      </button>
      <button
        class="tab-btn"
        :class="{ active: activeTab === 'milestones' }"
        @click="activeTab = 'milestones'"
      >
        Semester Milestones
      </button>
      <button
        class="tab-btn"
        :class="{ active: activeTab === 'faq' }"
        @click="activeTab = 'faq'"
      >
        Help/FAQ Editor
      </button>
    </div>

    <!-- Templates Section -->
    <div v-if="activeTab === 'templates'" class="tab-content">
      <div class="section-header">
        <h2>Research Templates</h2>
        <p>Upload and manage official research templates for students</p>
      </div>

      <!-- Upload Template -->
      <div class="upload-section">
        <div class="upload-form">
          <div class="form-group">
            <label>Template Name *</label>
            <input
              v-model="templateForm.name"
              type="text"
              placeholder="e.g., SITE_Proposal_Template_v3"
              required
            />
          </div>

          <div class="form-group">
            <label>Template Type *</label>
            <select v-model="templateForm.type" required>
              <option value="">Select type...</option>
              <option value="proposal">Proposal Template</option>
              <option value="literature_review">Literature Review Template</option>
              <option value="progress_report">Progress Report Template</option>
              <option value="final_paper">Final Paper Template</option>
              <option value="other">Other</option>
            </select>
          </div>

          <div class="form-group">
            <label>Description</label>
            <textarea
              v-model="templateForm.description"
              placeholder="Brief description of the template"
              rows="3"
            ></textarea>
          </div>

          <div class="form-group">
            <label>Upload File (.docx, .pdf) *</label>
            <input
              type="file"
              @change="onTemplateFileSelected"
              accept=".docx,.pdf"
              required
            />
            <span class="file-info" v-if="templateForm.fileName">
              Selected: {{ templateForm.fileName }}
            </span>
          </div>

          <button @click="uploadTemplate" class="btn-primary" :disabled="uploading">
            {{ uploading ? 'Uploading...' : 'Upload Template' }}
          </button>
        </div>

        <div v-if="uploadMessage" class="message" :class="uploadMessage.type">
          {{ uploadMessage.text }}
        </div>
      </div>

      <!-- Templates List -->
      <div class="templates-list">
        <h3>Uploaded Templates</h3>
        <div v-if="templates.length === 0" class="empty-state">
          <p>No templates uploaded yet. Upload your first template above.</p>
        </div>

        <div v-else class="template-cards">
          <div v-for="template in templates" :key="template.id" class="template-card">
            <div class="template-header">
              <h4>{{ template.name }}</h4>
              <span class="template-type">{{ formatType(template.type) }}</span>
            </div>
            <p class="template-desc">{{ template.description || 'No description' }}</p>
            <div class="template-footer">
              <span class="upload-date">Uploaded: {{ formatDate(template.uploadedAt) }}</span>
              <div class="template-actions">
                <button @click="downloadTemplate(template)" class="btn-sm btn-primary">
                  Download
                </button>
                <button @click="deleteTemplate(template.id)" class="btn-sm btn-danger">
                  Delete
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- Milestones Section -->
    <div v-if="activeTab === 'milestones'" class="tab-content">
      <div class="section-header">
        <h2>Semester Milestones</h2>
        <p>Define research deadlines and milestones for the current semester</p>
      </div>

      <!-- Milestone Form -->
      <div class="milestone-form-section">
        <div class="milestone-form">
          <div class="form-group">
            <label>Milestone Name *</label>
            <input
              v-model="milestoneForm.name"
              type="text"
              placeholder="e.g., Proposal Due"
              required
            />
          </div>

          <div class="form-group">
            <label>Description</label>
            <textarea
              v-model="milestoneForm.description"
              placeholder="Details about this milestone"
              rows="3"
            ></textarea>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label>Due Date *</label>
              <input v-model="milestoneForm.dueDate" type="date" required />
            </div>

            <div class="form-group">
              <label>Priority</label>
              <select v-model="milestoneForm.priority">
                <option value="normal">Normal</option>
                <option value="high">High</option>
                <option value="critical">Critical</option>
              </select>
            </div>
          </div>

          <button @click="addMilestone" class="btn-primary">
            Add Milestone
          </button>
        </div>

        <div v-if="milestoneMessage" class="message" :class="milestoneMessage.type">
          {{ milestoneMessage.text }}
        </div>
      </div>

      <!-- Milestones List -->
      <div class="milestones-list">
        <h3>Current Semester Milestones</h3>
        <div v-if="milestones.length === 0" class="empty-state">
          <p>No milestones set yet. Add your first milestone above.</p>
        </div>

        <div v-else class="milestones-timeline">
          <div v-for="milestone in sortedMilestones" :key="milestone.id" class="milestone-item">
            <div class="milestone-marker" :class="milestone.priority"></div>
            <div class="milestone-content">
              <div class="milestone-title">
                <h4>{{ milestone.name }}</h4>
                <span class="priority-badge" :class="milestone.priority">
                  {{ milestone.priority }}
                </span>
              </div>
              <p v-if="milestone.description" class="milestone-desc">
                {{ milestone.description }}
              </p>
              <div class="milestone-meta">
                <span class="due-date">
                  Due: <strong>{{ formatDate(milestone.dueDate) }}</strong>
                </span>
                <span class="days-remaining" :class="getDaysClass(milestone.dueDate)">
                  {{ getDaysRemaining(milestone.dueDate) }}
                </span>
              </div>
              <button @click="deleteMilestone(milestone.id)" class="btn-sm btn-danger">
                Delete
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- FAQ Editor Section -->
    <div v-if="activeTab === 'faq'" class="tab-content">
      <div class="section-header">
        <h2>Help/FAQ Editor</h2>
        <p>Create and manage support resources and training materials</p>
      </div>

      <!-- Add FAQ Form -->
      <div class="faq-form-section">
        <div class="faq-form">
          <div class="form-group">
            <label>Category *</label>
            <input
              v-model="faqForm.category"
              type="text"
              placeholder="e.g., General, Account, Projects"
              required
            />
          </div>

          <div class="form-group">
            <label>Question *</label>
            <input
              v-model="faqForm.question"
              type="text"
              placeholder="What is your question?"
              required
            />
          </div>

          <div class="form-group">
            <label>Answer *</label>
            <textarea
              v-model="faqForm.answer"
              placeholder="Provide a detailed answer"
              rows="5"
              required
            ></textarea>
          </div>

          <button @click="addFaq" class="btn-primary">
            Add FAQ
          </button>
        </div>

        <div v-if="faqMessage" class="message" :class="faqMessage.type">
          {{ faqMessage.text }}
        </div>
      </div>

      <!-- FAQs List -->
      <div class="faqs-list">
        <h3>Support Resources</h3>
        <div v-if="faqs.length === 0" class="empty-state">
          <p>No FAQs created yet. Add your first FAQ above.</p>
        </div>

        <div v-else class="faqs-by-category">
          <div v-for="category in uniqueCategories" :key="category" class="category-group">
            <h4>{{ category }}</h4>
            <div class="faq-items">
              <div v-for="faq in faqsByCategory(category)" :key="faq.id" class="faq-item">
                <div class="faq-question">
                  <strong>Q: {{ faq.question }}</strong>
                </div>
                <div class="faq-answer">
                  <strong>A: </strong>{{ faq.answer }}
                </div>
                <button @click="deleteFaq(faq.id)" class="btn-sm btn-danger">
                  Delete
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Training Materials -->
      <div class="training-materials-section">
        <h3>Training Materials</h3>
        <p>Upload PDF manuals and training guides for different user roles</p>

        <div class="training-form">
          <div class="form-group">
            <label>Role *</label>
            <select v-model="trainingForm.role" required>
              <option value="">Select role...</option>
              <option value="student">Student</option>
              <option value="teacher">Teacher</option>
              <option value="admin">Administrator</option>
            </select>
          </div>

          <div class="form-group">
            <label>Title *</label>
            <input v-model="trainingForm.title" type="text" placeholder="e.g., Student User Guide" required />
          </div>

          <div class="form-group">
            <label>Upload PDF *</label>
            <input
              type="file"
              @change="onTrainingFileSelected"
              accept=".pdf"
              required
            />
            <span class="file-info" v-if="trainingForm.fileName">
              Selected: {{ trainingForm.fileName }}
            </span>
          </div>

          <button @click="uploadTraining" class="btn-primary" :disabled="uploading">
            {{ uploading ? 'Uploading...' : 'Upload Training Material' }}
          </button>
        </div>

        <div v-if="trainingMessage" class="message" :class="trainingMessage.type">
          {{ trainingMessage.text }}
        </div>
      </div>

      <!-- Training Materials List -->
      <div class="training-list">
        <div v-if="trainingMaterials.length === 0" class="empty-state">
          <p>No training materials uploaded yet.</p>
        </div>

        <div v-else class="training-cards">
          <div v-for="material in trainingMaterials" :key="material.id" class="training-card">
            <div class="training-header">
              <h4>{{ material.title }}</h4>
              <span class="role-badge">{{ formatRole(material.role) }}</span>
            </div>
            <div class="training-actions">
              <button @click="downloadTraining(material)" class="btn-sm btn-primary">
                Download PDF
              </button>
              <button @click="deleteTraining(material.id)" class="btn-sm btn-danger">
                Delete
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import { ref, computed } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

export default {
  name: 'AdminSettings',
  setup() {
    const router = useRouter()
    const authStore = useAuthStore()

    // ADMIN-ONLY PROTECTION: Redirect non-admin users
    if (!authStore.isAdmin) {
      router.push('/')
      console.warn('Unauthorized: This page is for administrators only')
      return
    }

    const activeTab = ref('templates')

    // Templates
    const templates = ref([
      {
        id: 1,
        name: 'SITE_Proposal_Template_v3',
        type: 'proposal',
        description: 'Official proposal template for research projects',
        uploadedAt: '2026-01-10T10:00:00Z',
        fileName: 'SITE_Proposal_Template_v3.docx'
      }
    ])
    const templateForm = ref({
      name: '',
      type: '',
      description: '',
      fileName: ''
    })
    const uploading = ref(false)
    const uploadMessage = ref(null)

    // Milestones
    const milestones = ref([
      {
        id: 1,
        name: 'Proposal Submission',
        description: 'All students must submit their proposals',
        dueDate: '2026-02-15',
        priority: 'critical'
      },
      {
        id: 2,
        name: 'Progress Report',
        description: 'Mid-semester progress check',
        dueDate: '2026-04-01',
        priority: 'high'
      },
      {
        id: 3,
        name: 'Final Paper Due',
        description: 'Submit your completed research paper',
        dueDate: '2026-06-01',
        priority: 'critical'
      }
    ])
    const milestoneForm = ref({
      name: '',
      description: '',
      dueDate: '',
      priority: 'normal'
    })
    const milestoneMessage = ref(null)

    // FAQs
    const faqs = ref([])
    const faqForm = ref({
      category: '',
      question: '',
      answer: ''
    })
    const faqMessage = ref(null)

    // Training Materials
    const trainingMaterials = ref([])
    const trainingForm = ref({
      role: '',
      title: '',
      fileName: ''
    })
    const trainingMessage = ref(null)

    const sortedMilestones = computed(() => {
      return [...milestones.value].sort((a, b) => new Date(a.dueDate) - new Date(b.dueDate))
    })

    const uniqueCategories = computed(() => {
      return [...new Set(faqs.value.map(f => f.category))].sort()
    })

    const faqsByCategory = (category) => {
      return faqs.value.filter(f => f.category === category)
    }

    const formatType = (type) => {
      const types = {
        proposal: 'Proposal Template',
        literature_review: 'Literature Review',
        progress_report: 'Progress Report',
        final_paper: 'Final Paper',
        other: 'Other'
      }
      return types[type] || type
    }

    const formatRole = (role) => {
      const roles = { student: 'Student', teacher: 'Teacher', admin: 'Administrator' }
      return roles[role] || role
    }

    const formatDate = (date) => {
      return new Date(date).toLocaleDateString('en-PH', {
        year: 'numeric',
        month: 'short',
        day: 'numeric'
      })
    }

    const getDaysRemaining = (dueDate) => {
      const days = Math.ceil((new Date(dueDate) - new Date()) / (1000 * 60 * 60 * 24))
      if (days < 0) return `Overdue by ${Math.abs(days)} days`
      if (days === 0) return 'Due today'
      if (days === 1) return '1 day remaining'
      return `${days} days remaining`
    }

    const getDaysClass = (dueDate) => {
      const days = Math.ceil((new Date(dueDate) - new Date()) / (1000 * 60 * 60 * 24))
      if (days < 0) return 'overdue'
      if (days < 7) return 'urgent'
      return 'normal'
    }

    const onTemplateFileSelected = (e) => {
      const file = e.target.files[0]
      if (file) {
        templateForm.value.fileName = file.name
      }
    }

    const uploadTemplate = () => {
      if (!templateForm.value.name || !templateForm.value.type || !templateForm.value.fileName) {
        uploadMessage.value = { type: 'error', text: 'Please fill all required fields' }
        return
      }

      uploading.value = true
      setTimeout(() => {
        templates.value.push({
          id: Date.now(),
          ...templateForm.value,
          uploadedAt: new Date().toISOString()
        })
        uploadMessage.value = { type: 'success', text: 'Template uploaded successfully!' }
        templateForm.value = { name: '', type: '', description: '', fileName: '' }
        uploading.value = false
        setTimeout(() => (uploadMessage.value = null), 3000)
      }, 1000)
    }

    const downloadTemplate = (template) => {
      alert(`Downloading: ${template.fileName}`)
    }

    const deleteTemplate = (id) => {
      if (confirm('Delete this template?')) {
        templates.value = templates.value.filter(t => t.id !== id)
      }
    }

    const addMilestone = () => {
      if (!milestoneForm.value.name || !milestoneForm.value.dueDate) {
        milestoneMessage.value = { type: 'error', text: 'Please fill all required fields' }
        return
      }

      milestones.value.push({
        id: Date.now(),
        ...milestoneForm.value
      })
      milestoneMessage.value = { type: 'success', text: 'Milestone added successfully!' }
      milestoneForm.value = { name: '', description: '', dueDate: '', priority: 'normal' }
      setTimeout(() => (milestoneMessage.value = null), 3000)
    }

    const deleteMilestone = (id) => {
      if (confirm('Delete this milestone?')) {
        milestones.value = milestones.value.filter(m => m.id !== id)
      }
    }

    const addFaq = () => {
      if (!faqForm.value.category || !faqForm.value.question || !faqForm.value.answer) {
        faqMessage.value = { type: 'error', text: 'Please fill all required fields' }
        return
      }

      faqs.value.push({
        id: Date.now(),
        ...faqForm.value
      })
      faqMessage.value = { type: 'success', text: 'FAQ added successfully!' }
      faqForm.value = { category: '', question: '', answer: '' }
      setTimeout(() => (faqMessage.value = null), 3000)
    }

    const deleteFaq = (id) => {
      if (confirm('Delete this FAQ?')) {
        faqs.value = faqs.value.filter(f => f.id !== id)
      }
    }

    const onTrainingFileSelected = (e) => {
      const file = e.target.files[0]
      if (file) {
        trainingForm.value.fileName = file.name
      }
    }

    const uploadTraining = () => {
      if (!trainingForm.value.role || !trainingForm.value.title || !trainingForm.value.fileName) {
        trainingMessage.value = { type: 'error', text: 'Please fill all required fields' }
        return
      }

      uploading.value = true
      setTimeout(() => {
        trainingMaterials.value.push({
          id: Date.now(),
          role: trainingForm.value.role,
          title: trainingForm.value.title,
          fileName: trainingForm.value.fileName,
          uploadedAt: new Date().toISOString()
        })
        trainingMessage.value = { type: 'success', text: 'Training material uploaded successfully!' }
        trainingForm.value = { role: '', title: '', fileName: '' }
        uploading.value = false
        setTimeout(() => (trainingMessage.value = null), 3000)
      }, 1000)
    }

    const downloadTraining = (material) => {
      alert(`Downloading: ${material.fileName}`)
    }

    const deleteTraining = (id) => {
      if (confirm('Delete this training material?')) {
        trainingMaterials.value = trainingMaterials.value.filter(t => t.id !== id)
      }
    }

    return {
      activeTab,
      templates,
      templateForm,
      uploading,
      uploadMessage,
      milestones,
      sortedMilestones,
      milestoneForm,
      milestoneMessage,
      faqs,
      uniqueCategories,
      faqForm,
      faqMessage,
      faqsByCategory,
      trainingMaterials,
      trainingForm,
      trainingMessage,
      formatType,
      formatRole,
      formatDate,
      getDaysRemaining,
      getDaysClass,
      onTemplateFileSelected,
      uploadTemplate,
      downloadTemplate,
      deleteTemplate,
      addMilestone,
      deleteMilestone,
      addFaq,
      deleteFaq,
      onTrainingFileSelected,
      uploadTraining,
      downloadTraining,
      deleteTraining
    }
  }
}
</script>

<style scoped>
.admin-settings-container {
  padding: 20px;
  max-width: 1200px;
  margin: 0 auto;
}

.settings-header {
  margin-bottom: 30px;
}

.settings-header h1 {
  font-size: 28px;
  color: #333;
  margin: 0 0 10px 0;
}

.settings-header p {
  color: #666;
  margin: 0;
}

.settings-tabs {
  display: flex;
  gap: 10px;
  margin-bottom: 30px;
  border-bottom: 2px solid #e0e0e0;
}

.tab-btn {
  padding: 12px 24px;
  border: none;
  background: transparent;
  cursor: pointer;
  font-weight: 600;
  color: #666;
  border-bottom: 3px solid transparent;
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
  padding: 30px;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

.section-header {
  margin-bottom: 30px;
}

.section-header h2 {
  font-size: 22px;
  color: #333;
  margin: 0 0 10px 0;
}

.section-header p {
  color: #666;
  margin: 0;
}

.form-group {
  margin-bottom: 20px;
}

.form-group label {
  display: block;
  font-weight: 600;
  color: #333;
  margin-bottom: 8px;
}

.form-group input,
.form-group select,
.form-group textarea {
  width: 100%;
  padding: 10px;
  border: 1px solid #ddd;
  border-radius: 6px;
  font-size: 14px;
  font-family: inherit;
}

.form-group textarea {
  resize: vertical;
}

.form-group input:focus,
.form-group select:focus,
.form-group textarea:focus {
  outline: none;
  border-color: #667eea;
  box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
}

.form-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 20px;
}

.file-info {
  display: block;
  margin-top: 8px;
  font-size: 12px;
  color: #667eea;
  font-weight: 600;
}

.upload-section,
.milestone-form-section,
.faq-form-section,
.training-materials-section {
  margin-bottom: 40px;
  padding: 20px;
  background: #f9f9f9;
  border-radius: 8px;
}

.upload-form,
.milestone-form,
.faq-form,
.training-form {
  margin-bottom: 20px;
}

.message {
  padding: 15px;
  border-radius: 6px;
  margin-top: 20px;
  font-weight: 600;
}

.message.success {
  background: #d4edda;
  color: #155724;
  border-left: 4px solid #28a745;
}

.message.error {
  background: #f8d7da;
  color: #721c24;
  border-left: 4px solid #f5c6cb;
}

.btn-primary,
.btn-danger,
.btn-sm {
  padding: 10px 20px;
  border: none;
  border-radius: 6px;
  cursor: pointer;
  font-weight: 600;
  transition: all 0.2s;
}

.btn-primary {
  background: #667eea;
  color: white;
  box-shadow: 0 3px 12px rgba(102, 126, 234, 0.3);
  border-bottom: 2px solid #5568d3;
}

.btn-primary:hover {
  background: #5568d3;
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(102, 126, 234, 0.4);
}

.btn-primary:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.btn-danger {
  background: #dc3545;
  color: white;
  padding: 8px 16px;
  font-size: 13px;
}

.btn-danger:hover {
  background: #c82333;
}

.btn-sm {
  padding: 6px 12px;
  font-size: 12px;
}

.btn-sm.btn-primary {
  background: #667eea;
}

.btn-sm.btn-danger {
  background: #dc3545;
  color: white;
}

.empty-state {
  text-align: center;
  padding: 40px 20px;
  color: #999;
  background: white;
  border-radius: 8px;
}

.templates-list,
.milestones-list,
.faqs-list,
.training-list {
  margin-top: 40px;
}

.templates-list h3,
.milestones-list h3,
.faqs-list h3,
.training-list h3 {
  font-size: 18px;
  color: #333;
  margin-bottom: 20px;
}

.template-cards,
.training-cards {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
  gap: 20px;
}

.template-card,
.training-card {
  background: white;
  border: 1px solid #ddd;
  border-radius: 8px;
  padding: 20px;
  transition: all 0.3s;
}

.template-card:hover,
.training-card:hover {
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
  transform: translateY(-2px);
}

.template-header,
.training-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 10px;
}

.template-header h4,
.training-header h4 {
  margin: 0;
  color: #333;
}

.template-type,
.role-badge {
  background: #667eea;
  color: white;
  padding: 4px 12px;
  border-radius: 20px;
  font-size: 12px;
  font-weight: 600;
}

.template-desc {
  color: #666;
  margin: 0 0 15px 0;
  font-size: 14px;
}

.template-footer,
.training-actions {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding-top: 15px;
  border-top: 1px solid #eee;
}

.upload-date {
  color: #999;
  font-size: 12px;
}

.template-actions,
.training-actions {
  display: flex;
  gap: 10px;
}

.milestones-timeline {
  position: relative;
  padding-left: 40px;
}

.milestone-item {
  display: flex;
  margin-bottom: 30px;
  position: relative;
}

.milestone-marker {
  position: absolute;
  left: -35px;
  width: 16px;
  height: 16px;
  border-radius: 50%;
  top: 5px;
  border: 3px solid #667eea;
  background: white;
}

.milestone-marker.critical {
  background: #dc3545;
  border-color: #dc3545;
}

.milestone-marker.high {
  background: #ff9800;
  border-color: #ff9800;
}

.milestone-marker.normal {
  background: #667eea;
  border-color: #667eea;
}

.milestone-content {
  flex: 1;
  padding: 15px;
  background: white;
  border-radius: 6px;
  border-left: 2px solid #667eea;
}

.milestone-title {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 8px;
}

.milestone-title h4 {
  margin: 0;
  color: #333;
}

.priority-badge {
  padding: 4px 12px;
  border-radius: 20px;
  font-size: 12px;
  font-weight: 600;
  text-transform: uppercase;
}

.priority-badge.critical {
  background: #f8d7da;
  color: #721c24;
}

.priority-badge.high {
  background: #fff3cd;
  color: #856404;
}

.priority-badge.normal {
  background: #d1ecf1;
  color: #0c5460;
}

.milestone-desc {
  color: #666;
  margin: 0 0 10px 0;
  font-size: 14px;
}

.milestone-meta {
  display: flex;
  justify-content: space-between;
  align-items: center;
  color: #666;
  font-size: 13px;
  margin: 10px 0;
}

.due-date {
  font-weight: 600;
}

.days-remaining {
  padding: 4px 12px;
  border-radius: 4px;
  font-weight: 600;
}

.days-remaining.urgent {
  background: #ffe0b2;
  color: #e65100;
}

.days-remaining.overdue {
  background: #ffcdd2;
  color: #c62828;
}

.days-remaining.normal {
  background: #d1ecf1;
  color: #0c5460;
}

.faqs-by-category {
  margin-top: 20px;
}

.category-group {
  margin-bottom: 30px;
}

.category-group h4 {
  color: #667eea;
  font-size: 16px;
  margin: 0 0 15px 0;
  padding-bottom: 10px;
  border-bottom: 2px solid #667eea;
}

.faq-items {
  display: grid;
  gap: 15px;
}

.faq-item {
  background: white;
  border-left: 4px solid #667eea;
  padding: 15px;
  border-radius: 4px;
}

.faq-question {
  color: #333;
  margin-bottom: 10px;
}

.faq-answer {
  color: #666;
  font-size: 14px;
  line-height: 1.6;
  margin-bottom: 15px;
}

@media (max-width: 768px) {
  .form-row {
    grid-template-columns: 1fr;
  }

  .template-cards,
  .training-cards {
    grid-template-columns: 1fr;
  }

  .milestone-meta {
    flex-direction: column;
    gap: 10px;
  }
}
</style>
