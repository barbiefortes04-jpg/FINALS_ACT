<template>
  <div class="register-container">
    <div class="register-card">
      <h1>Student Research Management System</h1>
      <h2>Register</h2>
      
      <div v-if="errorMessage" class="error-message">
        {{ errorMessage }}
      </div>

      <form @submit.prevent="handleRegister">
        <div class="form-group">
          <label for="name">Full Name</label>
          <input
            id="name"
            v-model="form.name"
            type="text"
            required
            placeholder="Enter your full name"
          />
        </div>

        <div class="form-group">
          <label for="email">Email</label>
          <input
            id="email"
            v-model="form.email"
            type="email"
            required
            placeholder="Enter your email"
          />
        </div>

        <div class="form-group">
          <label for="role">Role</label>
          <select id="role" v-model="form.role" required>
            <option value="student">Student</option>
            <option value="mentor">Mentor</option>
          </select>
        </div>

        <div v-if="form.role === 'student'" class="form-group">
          <label for="student_id">Student ID</label>
          <input
            id="student_id"
            v-model="form.student_id"
            type="text"
            placeholder="Enter your student ID"
          />
        </div>

        <div class="form-group">
          <label for="department">Department</label>
          <input
            id="department"
            v-model="form.department"
            type="text"
            placeholder="Enter your department"
          />
        </div>

        <div class="form-group">
          <label for="phone">Phone</label>
          <input
            id="phone"
            v-model="form.phone"
            type="tel"
            placeholder="Enter your phone number"
          />
        </div>

        <div class="form-group">
          <label for="password">Password</label>
          <input
            id="password"
            v-model="form.password"
            type="password"
            required
            placeholder="Enter your password (min 8 characters)"
          />
        </div>

        <div class="form-group">
          <label for="password_confirmation">Confirm Password</label>
          <input
            id="password_confirmation"
            v-model="form.password_confirmation"
            type="password"
            required
            placeholder="Confirm your password"
          />
        </div>

        <button type="submit" class="btn-primary" :disabled="loading">
          {{ loading ? 'Registering...' : 'Register' }}
        </button>
      </form>

      <p class="login-link">
        Already have an account? 
        <router-link to="/login">Login here</router-link>
      </p>
    </div>
  </div>
</template>

<script>
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

export default {
  name: 'Register',
  setup() {
    const router = useRouter()
    const authStore = useAuthStore()
    
    const form = ref({
      name: '',
      email: '',
      password: '',
      password_confirmation: '',
      role: 'student',
      student_id: '',
      department: '',
      phone: ''
    })
    
    const loading = ref(false)
    const errorMessage = ref('')

    const handleRegister = async () => {
      loading.value = true
      errorMessage.value = ''

      const result = await authStore.register(form.value)
      
      if (result.success) {
        router.push('/')
      } else {
        errorMessage.value = result.message
        if (result.errors) {
          const errorsList = Object.values(result.errors).flat()
          errorMessage.value = errorsList.join(', ')
        }
      }
      
      loading.value = false
    }

    return {
      form,
      loading,
      errorMessage,
      handleRegister
    }
  }
}
</script>

<style scoped>
.register-container {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: #f8f9fa;
  padding: 20px;
}

.register-card {
  background: white;
  padding: 48px;
  border-radius: 16px;
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.12);
  width: 100%;
  max-width: 500px;
  border-top: 4px solid #667eea;
}

h1 {
  font-size: 22px;
  color: #333;
  margin-bottom: 10px;
  text-align: center;
}

h2 {
  font-size: 28px;
  color: #667eea;
  margin-bottom: 30px;
  text-align: center;
}

.error-message {
  background: #fee;
  border: 1px solid #fcc;
  color: #c33;
  padding: 12px;
  border-radius: 5px;
  margin-bottom: 20px;
  font-size: 14px;
}

.form-group {
  margin-bottom: 20px;
}

label {
  display: block;
  margin-bottom: 8px;
  color: #555;
  font-weight: 500;
}

input, select {
  width: 100%;
  padding: 12px;
  border: 1px solid #ddd;
  border-radius: 5px;
  font-size: 14px;
}

input:focus, select:focus {
  outline: none;
  border-color: #667eea;
}

.btn-primary {
  width: 100%;
  padding: 12px;
  background: #667eea;
  color: white;
  border: none;
  border-radius: 5px;
  font-size: 16px;
  font-weight: 600;
  cursor: pointer;
  transition: background 0.3s;
  margin-top: 10px;
}

.btn-primary:hover {
  background: #5568d3;
}

.btn-primary:disabled {
  background: #ccc;
  cursor: not-allowed;
}

.login-link {
  text-align: center;
  margin-top: 20px;
  color: #666;
}

.login-link a {
  color: #667eea;
  text-decoration: none;
  font-weight: 600;
}
</style>
