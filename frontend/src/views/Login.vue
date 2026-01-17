<template>
  <div class="login-container">
    <div class="login-card">
      <h1>Student Research Management System</h1>
      <h2>Login</h2>
      
      <div v-if="errorMessage" class="error-message">
        {{ errorMessage }}
      </div>

      <form @submit.prevent="handleLogin">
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
          <label for="password">Password</label>
          <input
            id="password"
            v-model="form.password"
            type="password"
            required
            placeholder="Enter your password"
          />
        </div>

        <button type="submit" class="btn-primary" :disabled="loading">
          {{ loading ? 'Logging in...' : 'Login' }}
        </button>
      </form>

      <p class="register-link">
        Don't have an account? 
        <router-link to="/register">Register here</router-link>
      </p>

      <div class="demo-accounts">
        <h3>Demo Accounts:</h3>
        <p><strong>Admin:</strong> admin@example.com / password</p>
        <p><strong>Mentor:</strong> teacher1@example.com / password</p>
        <p><strong>Student:</strong> student1@example.com / password</p>
      </div>
    </div>
  </div>
</template>

<script>
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

export default {
  name: 'Login',
  setup() {
    const router = useRouter()
    const authStore = useAuthStore()
    
    const form = ref({
      email: '',
      password: ''
    })
    
    const loading = ref(false)
    const errorMessage = ref('')

    const handleLogin = async () => {
      loading.value = true
      errorMessage.value = ''

      try {
        const result = await authStore.login(form.value)
        
        if (result.success) {
          // Small delay to ensure state is updated
          await new Promise(resolve => setTimeout(resolve, 100))
          
          // Redirect based on role
          const user = authStore.user
          if (user?.role === 'admin') {
            router.push('/admin-dashboard')
          } else if (user?.role === 'teacher') {
            router.push('/teacher-dashboard')
          } else {
            router.push('/')
          }
        } else {
          errorMessage.value = result.message || 'Login failed. Please try again.'
        }
      } catch (error) {
        console.error('Login error:', error)
        errorMessage.value = 'An unexpected error occurred. Please try again.'
      } finally {
        loading.value = false
      }
    }

    return {
      form,
      loading,
      errorMessage,
      handleLogin
    }
  }
}
</script>

<style scoped>
.login-container {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: #f8f9fa;
  padding: 20px;
}

.login-card {
  background: white;
  padding: 48px;
  border-radius: 16px;
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.12);
  width: 100%;
  max-width: 450px;
  border-top: 4px solid #667eea;
}

h1 {
  font-size: 24px;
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

input {
  width: 100%;
  padding: 12px;
  border: 1px solid #ddd;
  border-radius: 5px;
  font-size: 14px;
}

input:focus {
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
}

.btn-primary:hover {
  background: #5568d3;
}

.btn-primary:disabled {
  background: #ccc;
  cursor: not-allowed;
}

.register-link {
  text-align: center;
  margin-top: 20px;
  color: #666;
}

.register-link a {
  color: #667eea;
  text-decoration: none;
  font-weight: 600;
}

.demo-accounts {
  margin-top: 30px;
  padding: 20px;
  background: #f8f9fa;
  border-radius: 5px;
  font-size: 13px;
}

.demo-accounts h3 {
  margin-bottom: 10px;
  color: #555;
  font-size: 14px;
}

.demo-accounts p {
  margin: 5px 0;
  color: #666;
}
</style>
