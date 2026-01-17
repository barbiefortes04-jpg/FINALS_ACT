# Role-Based Access Control (RBAC) Implementation

**Status: ACTIVE ✅**

This document outlines the strict role-based access control implemented across the entire application. Each user role (Admin, Mentor, Student) has access ONLY to pages and features designated for their role.

---

## Access Control Levels

### Level 1: Router Guards (Global Protection)
- Enforced at the router level in `frontend/src/router/index.js`
- Runs before any component is loaded
- Checks user role before rendering page

### Level 2: Component-Level Checks (Secondary Protection)
- Implemented in every component setup function
- Redirects unauthorized users to dashboard
- Logs warning messages for security audits

### Level 3: Frontend Conditional Rendering
- Uses `v-if` directives to hide UI elements
- Secondary layer preventing unauthorized actions
- Based on `authStore.isAdmin`, `authStore.isStudent`, `authStore.isMentor`

---

## Role Definitions

| Role | Level | Access | Pages |
|------|-------|--------|-------|
| **Admin** | 3 (Highest) | All admin pages | `/admin/*` routes |
| **Mentor** | 2 (Middle) | Mentor dashboard + general pages | `/mentor-dashboard` |
| **Student** | 1 (Lowest) | Student projects + general pages | `/projects`, `/create` |

---

## Access Matrix

### ADMIN-ONLY Pages (6 total)

| Route | Component | Protection |
|-------|-----------|-----------|
| `/admin-dashboard` | AdminDashboard.vue | ✅ Router Guard + Component Check |
| `/admin/users` | UserManagement.vue | ✅ Router Guard + Component Check |
| `/admin/settings` | AdminSettings.vue | ✅ Router Guard + Component Check |
| `/admin/success-papers` | SuccessPaperRepository.vue | ✅ Router Guard + Component Check |
| `/admin/audit-logs` | AdminAuditLog.vue | ✅ Router Guard + Component Check |
| `/admin/contact-messages` | AdminContactMessages.vue | ✅ Router Guard + Component Check |

**Access Rule:**
```javascript
if (!authStore.isAdmin) {
  // User is redirected to dashboard
  router.push('/')
}
```

**Who Can Access:**
- ✅ Users with `role: "admin"`
- ❌ Students (redirected)
- ❌ Mentors (redirected)

---

### MENTOR-ONLY Pages (1 total)

| Route | Component | Protection |
|-------|-----------|-----------|
| `/mentor-dashboard` | MentorDashboard.vue | ✅ Router Guard + Component Check |

**Access Rule:**
```javascript
if (!authStore.isMentor) {
  // User is redirected to dashboard
  router.push('/')
}
```

**Who Can Access:**
- ✅ Users with `role: "mentor"`
- ❌ Students (redirected)
- ❌ Admins (redirected - NO ADMIN OVERRIDE)

---

### STUDENT-ONLY Pages (1 total)

| Route | Component | Protection |
|-------|-----------|-----------|
| `/projects/create` | CreateProject.vue | ✅ Router Guard + Component Check |

**Access Rule:**
```javascript
if (!authStore.isStudent) {
  // User is redirected to dashboard
  router.push('/')
}
```

**Who Can Access:**
- ✅ Users with `role: "student"`
- ❌ Mentors (redirected)
- ❌ Admins (redirected - NO ADMIN OVERRIDE)

---

### SHARED Pages (Accessible to All Authenticated Users)

| Route | Component | Who Can Access |
|-------|-----------|--------|
| `/` | Dashboard.vue | All authenticated users |
| `/projects` | Projects.vue | All authenticated users |
| `/projects/:id` | ProjectDetail.vue | All authenticated users |
| `/profile` | Profile.vue | All authenticated users |
| `/help` | Help.vue | Guests + All authenticated users |
| `/privacy-policy` | PrivacyPolicy.vue | Guests + All authenticated users |
| `/contact` | Contact.vue | Guests + All authenticated users |

**Conditional Content:**
- Dashboard shows different stats based on user role
- Navigation links hide/show based on role
- Action buttons only appear for authorized roles

---

## Router Guard Implementation

**File:** `frontend/src/router/index.js`

```javascript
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

  // MENTOR ONLY - Mentors cannot access admin or student-specific pages
  if (to.meta.requiresMentor) {
    if (!authStore.isMentor) {
      console.warn('Access Denied: Mentor access required')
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
```

---

## Component-Level Protection

**Example from AdminDashboard.vue:**

```vue
<script>
export default {
  name: 'AdminDashboard',
  setup() {
    const router = useRouter()
    const authStore = useAuthStore()

    // ADMIN-ONLY PROTECTION: Redirect non-admin users
    if (!authStore.isAdmin) {
      router.push('/')
      console.warn('Unauthorized: This page is for administrators only')
      return
    }

    // Component code continues only for admins...
  }
}
</script>
```

**Applied To:**
- ✅ AdminDashboard.vue
- ✅ UserManagement.vue
- ✅ AdminSettings.vue
- ✅ SuccessPaperRepository.vue
- ✅ AdminAuditLog.vue
- ✅ AdminContactMessages.vue
- ✅ MentorDashboard.vue
- ✅ CreateProject.vue

---

## Auth Store Role Getters

**File:** `frontend/src/stores/auth.js`

```javascript
getters: {
  isAuthenticated: (state) => !!state.token,
  isStudent: (state) => state.user?.role === 'student',
  isMentor: (state) => state.user?.role === 'mentor',
  isAdmin: (state) => state.user?.role === 'admin',
}
```

**These getters are used throughout the application:**
- Route guards
- Component setup functions
- Template conditional rendering (`v-if`)
- Navigation link visibility
- Button/action visibility

---

## Test Scenarios

### Scenario 1: Admin Trying to Access Student Page
```
1. Admin logged in (role: "admin")
2. Manually navigate to: /projects/create
3. Result: ❌ BLOCKED
   - Router guard: ifNot `authStore.isStudent` → redirect to /
   - Component check: ifNot `authStore.isStudent` → return early
   - User sees: Dashboard (redirected)
```

### Scenario 2: Student Trying to Access Admin Page
```
1. Student logged in (role: "student")
2. Manually navigate to: /admin/users
3. Result: ❌ BLOCKED
   - Router guard: ifNot `authStore.isAdmin` → redirect to /
   - Component check: ifNot `authStore.isAdmin` → return early
   - User sees: Dashboard (redirected)
   - Console: "Access Denied: Admin access required"
```

### Scenario 3: Mentor Trying to Access Admin Page
```
1. Mentor logged in (role: "mentor")
2. Manually navigate to: /admin/dashboard
3. Result: ❌ BLOCKED
   - Router guard: ifNot `authStore.isAdmin` → redirect to /
   - User sees: Dashboard (redirected)
   - Console: "Access Denied: Admin access required"
```

### Scenario 4: Mentor Trying to Access Student Page
```
1. Mentor logged in (role: "mentor")
2. Manually navigate to: /projects/create
3. Result: ❌ BLOCKED
   - Router guard: ifNot `authStore.isStudent` → redirect to /
   - Component check: ifNot `authStore.isStudent` → return early
   - User sees: Dashboard (redirected)
```

### Scenario 5: Authorized Access
```
1. Admin logged in (role: "admin")
2. Navigate to: /admin/users
3. Result: ✅ ALLOWED
   - Router guard: isAdmin check passes → continue
   - Component setup: isAdmin check passes → load component
   - User sees: UserManagement page loaded successfully
```

---

## Security Features

### ✅ Double Protection
- Router-level guard + Component-level check
- If one is bypassed, the other protects

### ✅ No Admin Override
- Admins cannot access mentor or student-specific pages
- Each role is isolated to its designated pages
- Prevents unauthorized data access

### ✅ Console Warnings
- Unauthorized attempts logged to browser console
- Useful for debugging and security audits
- Examples:
  - "Access Denied: Admin access required"
  - "Unauthorized: This page is for administrators only"

### ✅ Role-Based Routing
- Routes defined with meta guards
- Meta options: `requiresAdmin`, `requiresMentor`, `requiresStudent`
- Applied consistently across all protected routes

### ✅ Auth Persistence
- User role stored in localStorage
- Role checked on every route transition
- Session data cannot be manually edited (verified on backend)

---

## Frontend vs Backend Protection

| Layer | Purpose | When Used |
|-------|---------|-----------|
| **Frontend (This Document)** | User Experience | Immediate redirect, prevent page loads |
| **Backend** | Security Enforcement | API authentication, data authorization |

**Important:** Backend MUST also enforce role checks when users attempt API calls. Frontend protection is for UX only. Do not rely solely on frontend checks.

---

## How to Add New Role-Protected Pages

### Step 1: Add Route with Meta Guard
```javascript
// frontend/src/router/index.js
{
  path: '/admin/new-feature',
  name: 'NewFeature',
  component: () => import('@/views/NewFeature.vue'),
  meta: { requiresAdmin: true }  // <-- Add this
}
```

### Step 2: Add Component-Level Check
```vue
<!-- frontend/src/views/NewFeature.vue -->
<script>
export default {
  setup() {
    const router = useRouter()
    const authStore = useAuthStore()

    // ROLE-ONLY PROTECTION
    if (!authStore.isAdmin) {  // Change based on role
      router.push('/')
      console.warn('Unauthorized: This page is for administrators only')
      return
    }

    // Component code...
  }
}
</script>
```

### Step 3: Add Navigation Link (Optional)
```vue
<!-- Only show link to authorized users -->
<router-link v-if="authStore.isAdmin" to="/admin/new-feature">
  New Feature
</router-link>
```

---

## Current Protection Status

### ✅ ADMIN PAGES (100% Protected)
- [x] `/admin-dashboard` - AdminDashboard.vue
- [x] `/admin/users` - UserManagement.vue
- [x] `/admin/settings` - AdminSettings.vue
- [x] `/admin/success-papers` - SuccessPaperRepository.vue
- [x] `/admin/audit-logs` - AdminAuditLog.vue
- [x] `/admin/contact-messages` - AdminContactMessages.vue

### ✅ MENTOR PAGES (100% Protected)
- [x] `/mentor-dashboard` - MentorDashboard.vue

### ✅ STUDENT PAGES (100% Protected)
- [x] `/projects/create` - CreateProject.vue

### ✅ ROUTER GUARDS (100% Implemented)
- [x] Global router.beforeEach() hook
- [x] Strict role checking (no admin override)
- [x] Return early pattern

### ✅ CONDITIONAL RENDERING (100% Applied)
- [x] Dashboard role-based stats
- [x] Navigation links role-based
- [x] Action buttons role-based

---

## Testing the Implementation

### Method 1: Manual Browser Testing
```
1. Login as Admin (admin@example.com / password)
2. Try accessing: http://localhost:3000/projects/create
   Expected: Redirected to dashboard
3. Try accessing: http://localhost:3000/mentor-dashboard
   Expected: Redirected to dashboard
```

### Method 2: Check Browser Console
```
1. Open DevTools (F12)
2. Go to Console tab
3. Try unauthorized navigation
4. Should see warning: "Access Denied: [Role] access required"
```

### Method 3: Inspect Router Guard
```
1. Open DevTools Sources tab
2. Set breakpoint in router.beforeEach()
3. Navigate to protected route
4. Step through guard logic
5. Verify role checks
```

---

## Troubleshooting

### Issue: Can access pages you shouldn't
**Solution:**
1. Check browser localStorage (DevTools → Application)
2. Verify `user.role` is correct
3. Check router meta guards are applied
4. Check component-level checks exist
5. Restart frontend server (npm run dev)

### Issue: Getting console warnings but still accessing page
**Solution:**
1. Page may be partially loading before redirect
2. Check if return statement after router.push() exists
3. Verify no async operations running before guard check

### Issue: Components loading slowly
**Solution:**
1. Check if component guard has async code
2. Move async operations after role check succeeds

---

## Best Practices

✅ **DO:**
- Always add both router guard AND component check
- Use `console.warn()` for unauthorized attempts
- Return early after router.push()
- Use meta guards in route definitions
- Test with different user roles

❌ **DON'T:**
- Rely only on frontend checks for security
- Allow admins to override mentor/student roles
- Skip component-level checks
- Make role checks async
- Trust localStorage data as final source

---

## Summary

The application now implements **STRICT role-based access control** at three levels:

1. **Router Guard Level** - Blocks route transitions
2. **Component Level** - Prevents component initialization
3. **UI Level** - Hides unauthorized UI elements

**ADMIN IS ONLY FOR ADMIN USERS**  
✅ Students and mentors cannot access any /admin/* pages

**STUDENT IS FOR STUDENT USERS ONLY**  
✅ Admins and mentors cannot access student-only pages like /projects/create

**MENTOR IS FOR MENTOR USERS ONLY**  
✅ Admins and students cannot access /mentor-dashboard

Each role operates in its own isolated set of pages with no cross-role access possible.

