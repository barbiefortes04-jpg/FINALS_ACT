import { defineStore } from 'pinia'
import api from '@/api/axios'

export const useAuthStore = defineStore('auth', {
  state: () => ({
    user: JSON.parse(localStorage.getItem('user')) || null,
    token: localStorage.getItem('token') || null,
  }),

  getters: {
    isAuthenticated: (state) => !!state.token,
    isStudent: (state) => state.user?.role === 'student',
    isTeacher: (state) => state.user?.role === 'teacher',
    isAdmin: (state) => state.user?.role === 'admin',
  },

  actions: {
    async login(credentials) {
      try {
        const response = await api.post('/login', credentials)
        console.log('Login response:', response.data) // Debug log
        
        if (response.data.success) {
          this.user = response.data.data.user
          this.token = response.data.data.token
          localStorage.setItem('user', JSON.stringify(this.user))
          localStorage.setItem('token', this.token)
          console.log('User logged in:', this.user) // Debug log
          return { success: true }
        } else {
          return {
            success: false,
            message: response.data.message || 'Login failed'
          }
        }
      } catch (error) {
        console.error('Login error:', error) // Debug log
        return {
          success: false,
          message: error.response?.data?.message || error.message || 'Login failed'
        }
      }
    },

    async register(userData) {
      try {
        const response = await api.post('/register', userData)
        if (response.data.success) {
          this.user = response.data.data.user
          this.token = response.data.data.token
          localStorage.setItem('user', JSON.stringify(this.user))
          localStorage.setItem('token', this.token)
          return { success: true }
        }
      } catch (error) {
        return {
          success: false,
          message: error.response?.data?.message || 'Registration failed',
          errors: error.response?.data?.errors
        }
      }
    },

    async logout() {
      try {
        await api.post('/logout')
      } catch (error) {
        console.error('Logout error:', error)
      } finally {
        this.user = null
        this.token = null
        localStorage.removeItem('user')
        localStorage.removeItem('token')
      }
    },

    async fetchUser() {
      try {
        const response = await api.get('/user')
        if (response.data.success) {
          this.user = response.data.data
          localStorage.setItem('user', JSON.stringify(this.user))
        }
      } catch (error) {
        console.error('Fetch user error:', error)
      }
    }
  }
})
