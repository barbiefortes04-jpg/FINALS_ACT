<template>
  <div class="create-project">
    <h2>Create New Research Project</h2>

    <div v-if="errorMessage" class="error-message">
      {{ errorMessage }}
    </div>

    <div v-if="successMessage" class="success-message">
      {{ successMessage }}
    </div>

    <form @submit.prevent="handleSubmit" class="project-form">
      <div class="form-group">
        <label for="title">Project Title *</label>
        <input
          id="title"
          v-model="form.title"
          type="text"
          required
          placeholder="Enter your research project title"
          maxlength="500"
        />
      </div>

      <div class="form-group">
        <label for="description">Description</label>
        <textarea
          id="description"
          v-model="form.description"
          rows="5"
          placeholder="Describe your research project"
        ></textarea>
      </div>

      <div class="form-group">
        <label for="research_field">Research Field</label>
        <input
          id="research_field"
          v-model="form.research_field"
          type="text"
          placeholder="e.g., Computer Science, Engineering, etc."
        />
      </div>

      <div class="form-group">
        <label for="keywords">Keywords</label>
        <input
          id="keywords"
          v-model="form.keywords"
          type="text"
          placeholder="Comma-separated keywords"
        />
        <small>Separate keywords with commas (e.g., Machine Learning, AI, Data Science)</small>
      </div>

      <div class="form-group">
        <label for="submission_deadline">Submission Deadline</label>
        <input
          id="submission_deadline"
          v-model="form.submission_deadline"
          type="date"
        />
      </div>

      <div class="form-actions">
        <button type="submit" class="btn-primary" :disabled="loading">
          {{ loading ? 'Creating...' : 'Create Project' }}
        </button>
        <router-link to="/projects" class="btn-secondary">
          Cancel
        </router-link>
      </div>
    </form>
  </div>
</template>

<script>
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import api from '@/api/axios'

export default {
  name: 'CreateProject',
  setup() {
    const router = useRouter()
    const authStore = useAuthStore()

    // STUDENT-ONLY PROTECTION: Redirect non-student users
    if (!authStore.isStudent) {
      router.push('/')
      console.warn('Unauthorized: This page is for students only')
      return
    }
    
    const form = ref({
      title: '',
      description: '',
      research_field: '',
      keywords: '',
      submission_deadline: ''
    })
    
    const loading = ref(false)
    const errorMessage = ref('')
    const successMessage = ref('')

    const handleSubmit = async () => {
      loading.value = true
      errorMessage.value = ''
      successMessage.value = ''

      try {
        const response = await api.post('/projects', form.value)
        if (response.data.success) {
          successMessage.value = 'Project created successfully!'
          setTimeout(() => {
            router.push('/projects')
          }, 1500)
        }
      } catch (error) {
        errorMessage.value = error.response?.data?.message || 'Failed to create project'
        if (error.response?.data?.errors) {
          const errorsList = Object.values(error.response.data.errors).flat()
          errorMessage.value = errorsList.join(', ')
        }
      } finally {
        loading.value = false
      }
    }

    return {
      form,
      loading,
      errorMessage,
      successMessage,
      handleSubmit
    }
  }
}
</script>

<style scoped>
.create-project {
  max-width: 800px;
  background: white;
  padding: 40px;
  border-radius: 10px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

.create-project h2 {
  margin: 0 0 30px 0;
  font-size: 24px;
  color: #333;
}

.project-form {
  display: flex;
  flex-direction: column;
  gap: 20px;
}

.form-group {
  display: flex;
  flex-direction: column;
}

.form-group label {
  margin-bottom: 8px;
  font-weight: 600;
  color: #333;
}

.form-group input,
.form-group textarea,
.form-group select {
  padding: 12px;
  border: 1px solid #ddd;
  border-radius: 5px;
  font-size: 14px;
  font-family: inherit;
}

.form-group input:focus,
.form-group textarea:focus {
  outline: none;
  border-color: #667eea;
}

.form-group small {
  margin-top: 5px;
  font-size: 12px;
  color: #666;
}

.form-actions {
  display: flex;
  gap: 15px;
  margin-top: 10px;
}

.btn-primary,
.btn-secondary {
  padding: 12px 24px;
  border: none;
  border-radius: 5px;
  font-size: 16px;
  font-weight: 600;
  cursor: pointer;
  text-decoration: none;
  display: inline-block;
  text-align: center;
  transition: all 0.3s;
}

.btn-primary {
  background: #667eea;
  color: white;
}

.btn-primary:hover {
  background: #5568d3;
}

.btn-primary:disabled {
  background: #ccc;
  cursor: not-allowed;
}

.btn-secondary {
  background: #6c757d;
  color: white;
}

.btn-secondary:hover {
  background: #5a6268;
}

.error-message {
  background: #fee;
  border: 1px solid #fcc;
  color: #c33;
  padding: 12px;
  border-radius: 5px;
  margin-bottom: 20px;
}

.success-message {
  background: #efe;
  border: 1px solid #cfc;
  color: #3c3;
  padding: 12px;
  border-radius: 5px;
  margin-bottom: 20px;
}
</style>
