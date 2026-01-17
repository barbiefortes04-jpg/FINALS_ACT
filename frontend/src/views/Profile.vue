<template>
  <div class="profile-container">
    <div class="profile-header">
      <h1>My Profile</h1>
      <p>Update your profile information</p>
    </div>

    <div v-if="loading" class="loading-spinner">
      <p>Loading profile...</p>
    </div>

    <div v-else-if="user" class="profile-content">
      <!-- Profile Card -->
      <div class="profile-card">
        <div class="profile-picture-section">
          <div class="profile-picture">
            {{ user.name.charAt(0).toUpperCase() }}
          </div>
          <div class="profile-status">
            <span class="role-badge" :class="user.role">
              {{ formatRole(user.role) }}
            </span>
            <span class="status-badge active">Active</span>
          </div>
        </div>

        <div class="profile-summary">
          <h2>{{ user.name }}</h2>
          <p class="email">{{ user.email }}</p>
          <p class="member-since">Member since {{ formatDate(user.created_at) }}</p>
        </div>
      </div>

      <!-- Edit Form -->
      <div class="edit-section">
        <h3>Edit Profile</h3>

        <div v-if="successMessage" class="success-message">
          {{ successMessage }}
        </div>

        <div v-if="errorMessage" class="error-message">
          {{ errorMessage }}
        </div>

        <div class="form-grid">
          <div class="form-group">
            <label for="name">Full Name *</label>
            <input
              id="name"
              v-model="profileForm.name"
              type="text"
              placeholder="Your full name"
              required
            />
          </div>

          <div class="form-group">
            <label for="email">Email Address *</label>
            <input
              id="email"
              v-model="profileForm.email"
              type="email"
              placeholder="your@email.com"
              required
              disabled
            />
            <small>Email cannot be changed</small>
          </div>

          <div v-if="user.role === 'teacher'" class="form-group">
            <label for="specialization">Specialization</label>
            <input
              id="specialization"
              v-model="profileForm.specialization"
              type="text"
              placeholder="e.g., Machine Learning, Data Science"
            />
          </div>

          <div v-if="user.role === 'teacher'" class="form-group">
            <label for="department">Department</label>
            <input
              id="department"
              v-model="profileForm.department"
              type="text"
              placeholder="e.g., Computer Science"
            />
          </div>

          <div class="form-group full-width">
            <label for="bio">Biography</label>
            <textarea
              id="bio"
              v-model="profileForm.bio"
              placeholder="Tell us about yourself..."
              rows="4"
            ></textarea>
          </div>

          <div v-if="user.role === 'student'" class="form-group">
            <label for="student_id">Student ID</label>
            <input
              id="student_id"
              v-model="profileForm.student_id"
              type="text"
              placeholder="Your student ID"
            />
          </div>

          <div v-if="user.role === 'student'" class="form-group">
            <label for="program">Program</label>
            <input
              id="program"
              v-model="profileForm.program"
              type="text"
              placeholder="e.g., Bachelor of Science"
            />
          </div>

          <div class="form-group full-width">
            <label for="phone">Phone Number</label>
            <input
              id="phone"
              v-model="profileForm.phone"
              type="tel"
              placeholder="+1 (555) 123-4567"
            />
          </div>
        </div>

        <button
          @click="updateProfile"
          class="btn-update"
          :disabled="isSaving"
        >
          {{ isSaving ? 'Saving...' : 'Update Profile' }}
        </button>
      </div>

      <!-- Change Password Section -->
      <div class="password-section">
        <h3>Change Password</h3>

        <div class="form-grid">
          <div class="form-group full-width">
            <label for="current_password">Current Password *</label>
            <input
              id="current_password"
              v-model="passwordForm.current_password"
              type="password"
              placeholder="Enter your current password"
              required
            />
          </div>

          <div class="form-group full-width">
            <label for="new_password">New Password *</label>
            <input
              id="new_password"
              v-model="passwordForm.new_password"
              type="password"
              placeholder="Enter new password"
              required
            />
            <small>Minimum 8 characters</small>
          </div>

          <div class="form-group full-width">
            <label for="confirm_password">Confirm Password *</label>
            <input
              id="confirm_password"
              v-model="passwordForm.confirm_password"
              type="password"
              placeholder="Confirm new password"
              required
            />
          </div>
        </div>

        <button
          @click="changePassword"
          class="btn-update"
          :disabled="isChangingPassword"
        >
          {{ isChangingPassword ? 'Updating...' : 'Change Password' }}
        </button>
      </div>

      <!-- Account Info Section -->
      <div class="account-info-section">
        <h3>Account Information</h3>

        <div class="info-grid">
          <div class="info-item">
            <strong>Account Type</strong>
            <p>{{ formatRole(user.role) }}</p>
          </div>

          <div class="info-item">
            <strong>Email Status</strong>
            <p>Verified</p>
          </div>

          <div class="info-item">
            <strong>Member Since</strong>
            <p>{{ formatDateTime(user.created_at) }}</p>
          </div>

          <div class="info-item">
            <strong>Last Updated</strong>
            <p>{{ formatDateTime(user.updated_at) }}</p>
          </div>
        </div>
      </div>
    </div>

    <div v-else class="error-message">
      Unable to load profile. Please try again.
    </div>
  </div>
</template>

<script>
import { ref, reactive, onMounted } from 'vue'
import { useAuthStore } from '@/stores/auth'
import api from '@/api/axios'

export default {
  name: 'Profile',
  setup() {
    const authStore = useAuthStore()
    const user = ref(null)
    const loading = ref(true)
    const isSaving = ref(false)
    const isChangingPassword = ref(false)
    const successMessage = ref('')
    const errorMessage = ref('')

    const profileForm = reactive({
      name: '',
      email: '',
      bio: '',
      phone: '',
      specialization: '',
      department: '',
      student_id: '',
      program: ''
    })

    const passwordForm = reactive({
      current_password: '',
      new_password: '',
      confirm_password: ''
    })

    const fetchProfile = async () => {
      try {
        const response = await api.get('/user')
        if (response.data.success) {
          user.value = response.data.data
          // Populate form with current data
          Object.keys(profileForm).forEach(key => {
            if (user.value[key]) {
              profileForm[key] = user.value[key]
            }
          })
        }
      } catch (error) {
        console.error('Error fetching profile:', error)
        errorMessage.value = 'Failed to load profile'
      } finally {
        loading.value = false
      }
    }

    const updateProfile = async () => {
      successMessage.value = ''
      errorMessage.value = ''
      isSaving.value = true

      try {
        const response = await api.put('/profile', {
          name: profileForm.name,
          bio: profileForm.bio,
          phone: profileForm.phone,
          ...(user.value.role === 'teacher' && {
            specialization: profileForm.specialization,
            department: profileForm.department
          }),
          ...(user.value.role === 'student' && {
            student_id: profileForm.student_id,
            program: profileForm.program
          })
        })

        if (response.data.success) {
          user.value = response.data.data
          successMessage.value = 'Profile updated successfully!'
          // Update auth store
          authStore.user = user.value
        }
      } catch (error) {
        errorMessage.value = error.response?.data?.message || 'Failed to update profile'
      } finally {
        isSaving.value = false
      }
    }

    const changePassword = async () => {
      successMessage.value = ''
      errorMessage.value = ''

      if (passwordForm.new_password !== passwordForm.confirm_password) {
        errorMessage.value = 'New passwords do not match'
        return
      }

      if (passwordForm.new_password.length < 8) {
        errorMessage.value = 'Password must be at least 8 characters'
        return
      }

      isChangingPassword.value = true

      try {
        const response = await api.post('/change-password', {
          current_password: passwordForm.current_password,
          new_password: passwordForm.new_password,
          new_password_confirmation: passwordForm.confirm_password
        })

        if (response.data.success) {
          successMessage.value = 'Password changed successfully!'
          passwordForm.current_password = ''
          passwordForm.new_password = ''
          passwordForm.confirm_password = ''
        }
      } catch (error) {
        errorMessage.value = error.response?.data?.message || 'Failed to change password'
      } finally {
        isChangingPassword.value = false
      }
    }

    const formatRole = (role) => {
      return role.charAt(0).toUpperCase() + role.slice(1)
    }

    const formatDate = (date) => {
      return new Date(date).toLocaleDateString('en-US', {
        year: 'numeric',
        month: 'long',
        day: 'numeric'
      })
    }

    const formatDateTime = (dateTime) => {
      return new Date(dateTime).toLocaleString()
    }

    onMounted(() => {
      fetchProfile()
    })

    return {
      user,
      loading,
      isSaving,
      isChangingPassword,
      successMessage,
      errorMessage,
      profileForm,
      passwordForm,
      updateProfile,
      changePassword,
      formatRole,
      formatDate,
      formatDateTime
    }
  }
}
</script>

<style scoped>
.profile-container {
  max-width: 900px;
  margin: 0 auto;
}

.profile-header {
  margin-bottom: 30px;
}

.profile-header h1 {
  font-size: 28px;
  color: #333;
  margin-bottom: 5px;
}

.profile-header p {
  color: #666;
  font-size: 14px;
}

.loading-spinner {
  display: flex;
  justify-content: center;
  align-items: center;
  min-height: 400px;
  color: #999;
}

.profile-content {
  display: flex;
  flex-direction: column;
  gap: 30px;
}

.profile-card {
  background: #667eea;
  color: white;
  padding: 30px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  gap: 30px;
  box-shadow: 0 4px 20px rgba(102, 126, 234, 0.25);
  border-bottom: 4px solid #5568d3;
}

.profile-picture-section {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 15px;
}

.profile-picture {
  width: 100px;
  height: 100px;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.3);
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 40px;
  font-weight: bold;
  border: 3px solid white;
}

.profile-status {
  display: flex;
  gap: 10px;
  flex-direction: column;
}

.role-badge {
  padding: 8px 16px;
  border-radius: 20px;
  font-size: 13px;
  font-weight: 600;
  background: rgba(255, 255, 255, 0.3);
  border: 1px solid rgba(255, 255, 255, 0.5);
}

.role-badge.student {
  background: rgba(76, 175, 80, 0.3);
  border-color: rgba(76, 175, 80, 0.5);
}

.role-badge.teacher {
  background: rgba(33, 150, 243, 0.3);
  border-color: rgba(33, 150, 243, 0.5);
}

.role-badge.admin {
  background: rgba(244, 67, 54, 0.3);
  border-color: rgba(244, 67, 54, 0.5);
}

.status-badge {
  padding: 6px 12px;
  border-radius: 20px;
  font-size: 12px;
  font-weight: 600;
  background: rgba(76, 175, 80, 0.3);
  border: 1px solid rgba(76, 175, 80, 0.5);
}

.profile-summary {
  flex: 1;
}

.profile-summary h2 {
  font-size: 24px;
  margin-bottom: 5px;
}

.email {
  font-size: 15px;
  margin-bottom: 10px;
}

.member-since {
  font-size: 13px;
  opacity: 0.9;
}

/* Edit Section */
.edit-section,
.password-section,
.account-info-section {
  background: white;
  padding: 25px;
  border-radius: 8px;
  border: 1px solid #e0e0e0;
}

.edit-section h3,
.password-section h3,
.account-info-section h3 {
  font-size: 18px;
  color: #333;
  margin-bottom: 20px;
  font-weight: 600;
}

.success-message {
  background: #e8f5e9;
  border: 1px solid #c8e6c9;
  color: #2e7d32;
  padding: 15px;
  border-radius: 5px;
  margin-bottom: 20px;
  font-weight: 500;
}

.error-message {
  background: #ffebee;
  border: 1px solid #ffcdd2;
  color: #c62828;
  padding: 15px;
  border-radius: 5px;
  margin-bottom: 20px;
  font-weight: 500;
}

.form-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
  gap: 20px;
  margin-bottom: 20px;
}

.form-group {
  display: flex;
  flex-direction: column;
}

.form-group.full-width {
  grid-column: 1 / -1;
}

.form-group label {
  display: block;
  margin-bottom: 8px;
  font-weight: 600;
  color: #333;
  font-size: 14px;
}

.form-group input,
.form-group textarea {
  padding: 12px;
  border: 1px solid #ddd;
  border-radius: 5px;
  font-family: inherit;
  font-size: 14px;
  transition: all 0.3s;
}

.form-group input:focus,
.form-group textarea:focus {
  outline: none;
  border-color: #667eea;
  box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
}

.form-group input:disabled {
  background: #f5f5f5;
  cursor: not-allowed;
}

.form-group small {
  margin-top: 5px;
  color: #999;
  font-size: 12px;
}

.btn-update {
  background: #667eea;
  color: white;
  border: none;
  padding: 12px 30px;
  border-radius: 5px;
  font-size: 14px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.3s;
}

.btn-update:hover {
  background: #5568d3;
}

.btn-update:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

/* Account Info Section */
.info-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 20px;
}

.info-item {
  background: #f8f9fa;
  padding: 15px;
  border-radius: 5px;
  border-left: 4px solid #667eea;
}

.info-item strong {
  display: block;
  color: #667eea;
  font-size: 13px;
  margin-bottom: 8px;
  font-weight: 600;
}

.info-item p {
  color: #333;
  margin: 0;
  font-size: 14px;
}

@media (max-width: 768px) {
  .profile-card {
    flex-direction: column;
    gap: 20px;
    padding: 20px;
  }

  .profile-picture {
    width: 80px;
    height: 80px;
    font-size: 32px;
  }

  .form-grid {
    grid-template-columns: 1fr;
  }

  .profile-container {
    padding: 0 10px;
  }
}
</style>
