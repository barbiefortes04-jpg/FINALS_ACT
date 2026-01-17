<template>
  <div class="dashboard-layout">
    <nav class="sidebar">
      <div class="sidebar-header">
        <h2>Research System</h2>
        <p class="user-role">{{ userRole }}</p>
      </div>
      
      <ul class="nav-menu">
        <li>
          <router-link to="/" exact-active-class="active">
            Papers
          </router-link>
        </li>
        <li v-if="authStore.isTeacher">
          <router-link to="/projects" active-class="active">
            Research Papers
          </router-link>
        </li>
        <li v-if="authStore.isTeacher">
          <router-link to="/teacher-dashboard" active-class="active">
            Mentor Dashboard
          </router-link>
        </li>
        <li v-if="authStore.isStudent">
          <router-link to="/projects" active-class="active">
            Projects
          </router-link>
        </li>
        <li v-if="authStore.isStudent">
          <router-link to="/projects/create" active-class="active">
            New Project
          </router-link>
        </li>
        <li v-if="authStore.isAdmin">
          <router-link to="/admin-dashboard" active-class="active">
            Admin Dashboard
          </router-link>
        </li>
        <li>
          <router-link to="/profile" active-class="active">
            Profile
          </router-link>
        </li>
        <li v-if="authStore.isAdmin">
          <a href="#" @click.prevent="toggleSettings" class="settings-toggle" :class="{ active: showSettings }">
            Settings
            <span class="arrow" :class="{ expanded: showSettings }">▶</span>
          </a>
          <ul v-if="showSettings" class="sub-menu">
            <li v-if="authStore.isAdmin">
              <router-link to="/user-management" active-class="active">
                User Management
              </router-link>
            </li>
            <li v-if="authStore.isAdmin">
              <router-link to="/admin-settings" active-class="active">
                Settings & Configuration
              </router-link>
            </li>
            <li v-if="authStore.isAdmin">
              <router-link to="/audit-logs" active-class="active">
                Audit Logs
              </router-link>
            </li>
            <li v-if="authStore.isAdmin">
              <router-link to="/contact-messages" active-class="active">
                Contact Messages
              </router-link>
            </li>
          </ul>
        </li>
        <li>
          <a href="#" @click.prevent="handleLogout" class="logout-link">
            Logout
          </a>
        </li>
      </ul>
    </nav>

    <main class="main-content">
      <div class="top-bar">
        <h1>{{ pageTitle }}</h1>
        <div class="top-bar-right">
          <!-- Notification Bell -->
          <div v-if="authStore.isTeacher" class="notification-bell">
            <button class="bell-btn" @click="showNotifications = !showNotifications">
              <span class="bell-icon">🔔</span>
              <span v-if="unreadNotifications > 0" class="notification-badge">
                {{ unreadNotifications }}
              </span>
            </button>
            <div v-if="showNotifications" class="notification-dropdown">
              <div class="notification-header">
                <h4>Notifications</h4>
                <button @click="showNotifications = false" class="close-btn">×</button>
              </div>
              <div v-if="notifications.length === 0" class="empty-notifications">
                <p>No new notifications</p>
              </div>
              <div v-else class="notifications-list">
                <div v-for="notif in notifications" :key="notif.id" class="notification-item">
                  <p><strong>{{ notif.studentName }}</strong></p>
                  <p>{{ notif.message }}</p>
                  <small>{{ formatTime(notif.timestamp) }}</small>
                </div>
              </div>
            </div>
          </div>
          
          <div class="user-info">
            <span>{{ authStore.user?.name }}</span>
          </div>
        </div>
      </div>
      
      <div class="content-wrapper">
        <router-view />
      </div>
    </main>
  </div>
</template>

<script>
import { ref, computed } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

export default {
  name: 'DashboardLayout',
  setup() {
    const router = useRouter()
    const route = useRoute()
    const authStore = useAuthStore()

    const userRole = computed(() => {
      const role = authStore.user?.role
      return role ? role.charAt(0).toUpperCase() + role.slice(1) : ''
    })

    const pageTitle = computed(() => {
      const titles = {
        'Dashboard': 'Papers',
        'Projects': authStore.isTeacher ? 'Student Research Papers' : 'My Projects',
        'ProjectDetail': 'Project Details',
        'CreateProject': 'Create New Project',
        'Profile': 'My Profile'
      }
      return titles[route.name] || 'Papers'
    })

    const handleLogout = async () => {
      await authStore.logout()
      router.push('/login')
    }

    // Settings menu toggle
    const showSettings = ref(false)
    const toggleSettings = () => {
      showSettings.value = !showSettings.value
    }

    // Notification system
    const showNotifications = ref(false)
    const notifications = ref([
      { id: 1, studentName: 'Juan dela Cruz', message: 'Submitted new file for AI Ethics Research', timestamp: new Date(Date.now() - 3600000) },
      { id: 2, studentName: 'Maria Santos', message: 'Submitted new file for Cloud Computing Project', timestamp: new Date(Date.now() - 7200000) },
      { id: 3, studentName: 'Jose Reyes', message: 'Submitted new file for Blockchain Research', timestamp: new Date(Date.now() - 86400000) }
    ])
    const unreadNotifications = computed(() => notifications.value.length)

    const formatTime = (date) => {
      const hours = Math.floor((Date.now() - date.getTime()) / 3600000)
      if (hours < 1) return 'Just now'
      if (hours < 24) return `${hours}h ago`
      return `${Math.floor(hours / 24)}d ago`
    }

    return {
      authStore,
      userRole,
      pageTitle,
      handleLogout,
      showSettings,
      toggleSettings,
      showNotifications,
      notifications,
      unreadNotifications,
      formatTime
    }
  }
}
</script>

<style scoped>
.dashboard-layout {
  display: flex;
  min-height: 100vh;
}

.sidebar {
  width: 260px;
  background: #2c3e50;
  color: white;
  padding: 0;
  position: fixed;
  height: 100vh;
  overflow-y: auto;
}

.sidebar-header {
  padding: 30px 20px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}

.sidebar-header h2 {
  margin: 0;
  font-size: 20px;
}

.user-role {
  margin: 10px 0 0 0;
  font-size: 14px;
  color: #95a5a6;
}

.nav-menu {
  list-style: none;
  padding: 20px 0;
}

.nav-menu li {
  margin: 0;
}

.nav-menu a {
  display: block;
  padding: 15px 20px;
  color: #ecf0f1;
  text-decoration: none;
  transition: all 0.3s;
}

.nav-menu a:hover {
  background: rgba(255, 255, 255, 0.1);
  padding-left: 30px;
}

.nav-menu a.active {
  background: #34495e;
  border-left: 4px solid #667eea;
}

.settings-toggle {
  display: flex !important;
  justify-content: space-between;
  align-items: center;
  cursor: pointer;
}

.settings-toggle.active {
  background: rgba(255, 255, 255, 0.05);
}

.arrow {
  font-size: 10px;
  transition: transform 0.3s ease;
  display: inline-block;
}

.arrow.expanded {
  transform: rotate(90deg);
}

.sub-menu {
  list-style: none;
  padding: 0;
  margin: 0;
  background: rgba(0, 0, 0, 0.2);
  animation: slideDown 0.3s ease;
}

@keyframes slideDown {
  from {
    opacity: 0;
    max-height: 0;
  }
  to {
    opacity: 1;
    max-height: 500px;
  }
}

.sub-menu li {
  margin: 0;
}

.sub-menu a {
  padding: 12px 20px 12px 40px !important;
  font-size: 14px;
  color: #bdc3c7 !important;
}

.sub-menu a:hover {
  background: rgba(255, 255, 255, 0.15) !important;
  padding-left: 45px !important;
  color: white !important;
}

.sub-menu a.active {
  background: rgba(102, 126, 234, 0.2) !important;
  border-left: 4px solid #667eea;
  color: white !important;
}

.logout-link {
  color: #e74c3c !important;
}

.main-content {
  margin-left: 260px;
  flex: 1;
  display: flex;
  flex-direction: column;
}

.top-bar {
  background: white;
  padding: 20px 30px;
  border-bottom: 1px solid #e0e0e0;
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.top-bar h1 {
  margin: 0;
  font-size: 24px;
  color: #333;
}

.top-bar-right {
  display: flex;
  align-items: center;
  gap: 30px;
}

.notification-bell {
  position: relative;
}

.bell-btn {
  background: none;
  border: none;
  font-size: 24px;
  cursor: pointer;
  position: relative;
  transition: transform 0.2s;
  padding: 8px 12px;
}

.bell-btn:hover {
  transform: scale(1.1);
}

.bell-icon {
  display: inline-block;
  filter: grayscale(100%);
  color: #333;
}

.notification-badge {
  position: absolute;
  top: -8px;
  right: -8px;
  background: #e74c3c;
  color: white;
  border-radius: 50%;
  width: 20px;
  height: 20px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 12px;
  font-weight: bold;
}

.notification-dropdown {
  position: absolute;
  top: 50px;
  right: 0;
  background: white;
  border: 1px solid #e0e0e0;
  border-radius: 12px;
  width: 320px;
  max-height: 400px;
  box-shadow: 0 8px 24px rgba(0, 0, 0, 0.12);
  z-index: 1000;
  overflow-y: auto;
}

.notification-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 15px 20px;
  border-bottom: 1px solid #e0e0e0;
}

.notification-header h4 {
  margin: 0;
  font-size: 16px;
  color: #333;
}

.close-btn {
  background: none;
  border: none;
  font-size: 24px;
  cursor: pointer;
  color: #999;
}

.notifications-list {
  max-height: 350px;
  overflow-y: auto;
}

.notification-item {
  padding: 15px 20px;
  border-bottom: 1px solid #f0f0f0;
  cursor: pointer;
  transition: background 0.2s;
}

.notification-item:hover {
  background: #f8f9fa;
}

.notification-item p {
  margin: 0;
  color: #333;
  font-size: 14px;
  line-height: 1.4;
}

.notification-item strong {
  color: #667eea;
}

.notification-item small {
  display: block;
  margin-top: 8px;
  color: #999;
  font-size: 12px;
}

.empty-notifications {
  padding: 40px 20px;
  text-align: center;
  color: #999;
}

.user-info {
  display: flex;
  align-items: center;
  gap: 10px;
}

.content-wrapper {
  padding: 30px;
  flex: 1;
}
</style>
