<template>
  <div class="user-management-container">
    <div class="management-header">
      <h1>User Management</h1>
      <p>Manage system users, roles, and permissions</p>
      <button @click="showCreateUserModal = true" class="btn-primary">
        Create New User
      </button>
    </div>

    <!-- Users Tables: Teachers and Students separated -->
    <div class="split-table">
      <div class="table-container">
        <div class="table-heading">Teachers</div>
        <table class="users-table">
          <thead>
            <tr>
              <th>Name</th>
              <th>Email</th>
              <th>Status</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="user in teacherUsers" :key="user.id">
              <td>{{ user.name }}</td>
              <td>{{ user.email }}</td>
              <td>
                <span class="status-badge" :class="user.status">
                  {{ user.status }}
                </span>
              </td>
              <td>
                <button @click="editUser(user)" class="btn-action">Edit</button>
                <button @click="deleteUser(user.id)" class="btn-action btn-danger">Delete</button>
              </td>
            </tr>
            <tr v-if="teacherUsers.length === 0">
              <td colspan="4" class="empty-row">No teachers yet.</td>
            </tr>
          </tbody>
        </table>
      </div>

      <div class="table-container">
        <div class="table-heading">Students</div>
        <table class="users-table">
          <thead>
            <tr>
              <th>Name</th>
              <th>Email</th>
              <th>Status</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="user in studentUsers" :key="user.id">
              <td>{{ user.name }}</td>
              <td>{{ user.email }}</td>
              <td>
                <span class="status-badge" :class="user.status">
                  {{ user.status }}
                </span>
              </td>
              <td>
                <button @click="editUser(user)" class="btn-action">Edit</button>
                <button @click="deleteUser(user.id)" class="btn-action btn-danger">Delete</button>
              </td>
            </tr>
            <tr v-if="studentUsers.length === 0">
              <td colspan="4" class="empty-row">No students yet.</td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <!-- Create/Edit User Modal -->
    <div v-if="showCreateUserModal" class="modal-overlay" @click.self="showCreateUserModal = false">
      <div class="modal">
        <h3>{{ editingUser ? 'Edit User' : 'Create New User' }}</h3>
        <form @submit.prevent="saveUser">
          <div class="form-group">
            <label>Name *</label>
            <input v-model="userForm.name" type="text" required />
          </div>
          <div class="form-group">
            <label>Email *</label>
            <input v-model="userForm.email" type="email" required />
          </div>
          <div class="form-group">
            <label>Role *</label>
            <select v-model="userForm.role" required>
              <option value="student">Student</option>
              <option value="teacher">Teacher</option>
              <option value="admin">Admin</option>
            </select>
          </div>
          <div v-if="!editingUser" class="form-group">
            <label>Password *</label>
            <input v-model="userForm.password" type="password" required />
          </div>
          <div class="form-actions">
            <button type="submit" class="btn-primary">Save</button>
            <button type="button" @click="showCreateUserModal = false" class="btn-secondary">Cancel</button>
          </div>
        </form>
      </div>
    </div>
  </div>
</template>

<script>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import api from '@/api/axios'

export default {
  name: 'UserManagement',
  setup() {
    const router = useRouter()
    const authStore = useAuthStore()

    // ADMIN-ONLY PROTECTION
    if (!authStore.isAdmin) {
      router.push('/')
      return
    }

    const users = ref([])
    const showCreateUserModal = ref(false)
    const editingUser = ref(null)
    const userForm = ref({ name: '', email: '', role: 'student', password: '' })

    const teacherUsers = computed(() => users.value.filter(u => u.role === 'teacher'))
    const studentUsers = computed(() => users.value.filter(u => u.role === 'student'))

    const fetchUsers = async () => {
      try {
        const res = await api.get('/users')
        users.value = res.data.data || []
      } catch (error) {
        console.error('Error fetching users:', error)
      }
    }

    const saveUser = async () => {
      try {
        if (editingUser.value) {
          await api.put(`/users/${editingUser.value.id}`, userForm.value)
        } else {
          await api.post('/users', userForm.value)
        }
        showCreateUserModal.value = false
        editingUser.value = null
        userForm.value = { name: '', email: '', role: 'student', password: '' }
        await fetchUsers()
      } catch (error) {
        console.error('Error saving user:', error)
      }
    }

    const editUser = (user) => {
      editingUser.value = user
      userForm.value = { ...user }
      showCreateUserModal.value = true
    }

    const deleteUser = async (userId) => {
      if (confirm('Are you sure you want to delete this user?')) {
        try {
          await api.delete(`/users/${userId}`)
          await fetchUsers()
        } catch (error) {
          console.error('Error deleting user:', error)
        }
      }
    }

    onMounted(() => {
      fetchUsers()
    })

    return {
      users,
      teacherUsers,
      studentUsers,
      showCreateUserModal,
      editingUser,
      userForm,
      saveUser,
      editUser,
      deleteUser
    }
  }
}
</script>

<style scoped>
.user-management-container {
  max-width: 1400px;
  margin: 0 auto;
  padding: 20px;
}

.management-header {
  margin-bottom: 40px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 40px;
  border-radius: 16px;
  color: white;
  box-shadow: 0 10px 40px rgba(102, 126, 234, 0.2);
  display: flex;
  justify-content: space-between;
  align-items: center;
  flex-wrap: wrap;
}

.management-header h1 {
  color: white;
  margin: 0 0 10px 0;
  font-size: 28px;
}

.management-header p {
  color: rgba(255, 255, 255, 0.9);
  margin: 0;
  font-size: 16px;
}

.split-table {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(320px, 1fr));
  gap: 20px;
}

.table-container {
  background: white;
  border-radius: 12px;
  overflow: hidden;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
  border: 1px solid #f0f0f0;
}

.table-heading {
  font-weight: 700;
  padding: 15px;
  background: linear-gradient(135deg, #f5f7fb 0%, #eef2fa 100%);
  color: #333;
  border-bottom: 2px solid #667eea;
}

.users-table {
  width: 100%;
  border-collapse: collapse;
}

.users-table th {
  background: #f5f5f5;
  padding: 16px 15px;
  text-align: left;
  font-weight: 700;
  color: #333;
  border-bottom: 2px solid #e8e8e8;
}

.users-table td {
  padding: 14px 15px;
  border-bottom: 1px solid #f0f0f0;
}

.users-table tr:hover {
  background: #f9fafb;
}

.empty-row {
  text-align: center;
  color: #999;
  padding: 20px 0;
  font-style: italic;
}

.status-badge {
  padding: 6px 12px;
  border-radius: 12px;
  font-size: 12px;
  font-weight: 600;
  display: inline-block;
}

.status-badge.active {
  background: #d4edda;
  color: #155724;
}

.status-badge.inactive {
  background: #f8d7da;
  color: #721c24;
}

.btn-action {
  padding: 8px 14px;
  background: #667eea;
  color: white;
  border: none;
  border-radius: 6px;
  cursor: pointer;
  font-size: 12px;
  font-weight: 600;
  margin-right: 6px;
}

.btn-action:hover {
  background: #5568d3;
}

.btn-action.btn-danger {
  background: #fee;
  color: #c33;
}

.btn-action.btn-danger:hover {
  background: #dc3545;
  color: white;
}

.btn-primary {
  padding: 12px 24px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  border: none;
  border-radius: 8px;
  cursor: pointer;
  font-weight: 700;
  box-shadow: 0 4px 15px rgba(102, 126, 234, 0.3);
}

.btn-primary:hover {
  background: linear-gradient(135deg, #5568d3 0%, #6a3d8d 100%);
  transform: translateY(-2px);
}

.btn-secondary {
  padding: 12px 24px;
  background: #f0f0f0;
  color: #333;
  border: 2px solid #e0e0e0;
  border-radius: 8px;
  cursor: pointer;
  font-weight: 700;
}

.btn-secondary:hover {
  background: #e8e8e8;
  border-color: #667eea;
}

.modal-overlay {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.5);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 1000;
}

.modal {
  background: white;
  border-radius: 12px;
  padding: 30px;
  width: 90%;
  max-width: 500px;
  box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
}

.modal h3 {
  margin-top: 0;
  margin-bottom: 20px;
  font-size: 20px;
  color: #333;
  border-bottom: 2px solid #667eea;
  padding-bottom: 12px;
}

.form-group {
  margin-bottom: 22px;
}

.form-group label {
  display: block;
  font-weight: 700;
  margin-bottom: 8px;
  color: #333;
  font-size: 14px;
}

.form-group input,
.form-group select {
  width: 100%;
  padding: 12px 14px;
  border: 2px solid #e8e8e8;
  border-radius: 8px;
  font-size: 14px;
}

.form-group input:focus,
.form-group select:focus {
  outline: none;
  border-color: #667eea;
  box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
}

.form-actions {
  display: flex;
  gap: 12px;
  justify-content: flex-end;
  margin-top: 30px;
}
</style>
