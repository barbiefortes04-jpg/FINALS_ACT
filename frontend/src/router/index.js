import { createRouter, createWebHistory } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

const routes = [
  {
    path: '/login',
    name: 'Login',
    component: () => import('@/views/Login.vue'),
    meta: { requiresGuest: true }
  },
  {
    path: '/register',
    name: 'Register',
    component: () => import('@/views/Register.vue'),
    meta: { requiresGuest: true }
  },
  {
    path: '/help',
    name: 'Help',
    component: () => import('@/views/Help.vue')
  },
  {
    path: '/privacy-policy',
    name: 'PrivacyPolicy',
    component: () => import('@/views/PrivacyPolicy.vue')
  },
  {
    path: '/contact',
    name: 'Contact',
    component: () => import('@/views/Contact.vue')
  },
  {
    path: '/',
    component: () => import('@/layouts/DashboardLayout.vue'),
    meta: { requiresAuth: true },
    children: [
      {
        path: '',
        name: 'Dashboard',
        component: () => import('@/views/Dashboard.vue')
      },
      {
        path: '/projects',
        name: 'Projects',
        component: () => import('@/views/Projects.vue')
      },
      {
        path: '/projects/:id',
        name: 'ProjectDetail',
        component: () => import('@/views/ProjectDetail.vue')
      },
      {
        path: '/projects/create',
        name: 'CreateProject',
        component: () => import('@/views/CreateProject.vue'),
        meta: { requiresStudent: true }
      },
      {
        path: '/profile',
        name: 'Profile',
        component: () => import('@/views/Profile.vue')
      },
      {
        path: '/teacher-dashboard',
        name: 'TeacherDashboard',
        component: () => import('@/views/MentorDashboard.vue'),
        meta: { requiresTeacher: true }
      },
      {
        path: '/admin-dashboard',
        name: 'AdminDashboard',
        component: () => import('@/views/AdminDashboard.vue'),
        meta: { requiresAdmin: true }
      },
      {
        path: '/user-management',
        name: 'UserManagement',
        component: () => import('@/views/UserManagement.vue'),
        meta: { requiresAdmin: true }
      },
      {
        path: '/admin-settings',
        name: 'AdminSettings',
        component: () => import('@/views/AdminSettings.vue'),
        meta: { requiresAdmin: true }
      },
      {
        path: '/success-papers',
        name: 'SuccessPaperRepository',
        component: () => import('@/views/SuccessPaperRepository.vue'),
        meta: { requiresAdmin: true }
      },
      {
        path: '/audit-logs',
        name: 'AdminAuditLog',
        component: () => import('@/views/AdminAuditLog.vue'),
        meta: { requiresAdmin: true }
      },
      {
        path: '/contact-messages',
        name: 'AdminContactMessages',
        component: () => import('@/views/AdminContactMessages.vue'),
        meta: { requiresAdmin: true }
      },
      {
        path: '/settings',
        name: 'Settings',
        component: () => import('@/views/Profile.vue')
      }
    ]
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

router.beforeEach((to, from, next) => {
  const authStore = useAuthStore()

  // User not authenticated
  if (to.meta.requiresAuth && !authStore.isAuthenticated) {
    next('/login')
    return
  }

  // User already authenticated trying to access guest pages
  if (to.meta.requiresGuest && authStore.isAuthenticated) {
    next('/')
    return
  }

  // ======= STRICT ROLE-BASED ACCESS CONTROL =======
  
  // ADMIN ONLY - Admins cannot access student or mentor pages
  if (to.meta.requiresAdmin) {
    if (!authStore.isAdmin) {
      console.warn('Access Denied: Admin access required')
      next('/')
      return
    }
  }

  // TEACHER ONLY - Teachers cannot access admin or student-specific pages
  if (to.meta.requiresTeacher) {
    if (!authStore.isTeacher) {
      console.warn('Access Denied: Teacher access required')
      next('/')
      return
    }
  }

  // STUDENT ONLY - Students cannot access admin or mentor pages
  if (to.meta.requiresStudent) {
    if (!authStore.isStudent) {
      console.warn('Access Denied: Student access required')
      next('/')
      return
    }
  }

  next()
})

export default router
