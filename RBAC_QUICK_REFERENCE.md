# Role-Based Access Control - Quick Reference

**Status: ✅ ACTIVE**

---

## The Rule

**ADMIN** ← Admin Pages Only  
**MENTOR** ← Mentor Pages Only  
**STUDENT** ← Student Pages Only  

**NO CROSS-ROLE ACCESS**

---

## Who Can Access What

### Admin Pages (6 total)
```
✅ Admins CAN access:
   - /admin-dashboard
   - /admin/users
   - /admin/settings
   - /admin/success-papers
   - /admin/audit-logs
   - /admin/contact-messages

❌ Students CANNOT access (blocked)
❌ Mentors CANNOT access (blocked)
```

### Mentor Pages (1 total)
```
✅ Mentors CAN access:
   - /mentor-dashboard

❌ Students CANNOT access (blocked)
❌ Admins CANNOT access (blocked - NO override)
```

### Student Pages (1 total)
```
✅ Students CAN access:
   - /projects/create

❌ Mentors CANNOT access (blocked)
❌ Admins CANNOT access (blocked - NO override)
```

### Shared Pages (Everyone)
```
✅ All authenticated users CAN access:
   - /dashboard
   - /projects
   - /profile
   - /help
   - /privacy-policy
   - /contact
```

---

## How It Works

### Protection Layer 1: Router Guard
```javascript
// frontend/src/router/index.js
// Runs BEFORE component loads
if (to.meta.requiresAdmin && !authStore.isAdmin) {
  next('/') // Redirect to dashboard
}
```

### Protection Layer 2: Component Check
```vue
<!-- Each component checks in setup() -->
setup() {
  if (!authStore.isAdmin) {
    router.push('/') // Redirect
    return           // Exit early
  }
}
```

### Result
- ✅ If Layer 1 fails → Redirected
- ✅ If Layer 1 passes but Layer 2 fails → Component doesn't load
- ✅ Both layers must pass for access

---

## Testing Access

### As Admin
1. Login: `admin@example.com / password`
2. ✅ Can access `/admin-dashboard`
3. ✅ Can access `/admin/users`
4. ❌ Cannot access `/mentor-dashboard` (redirected)
5. ❌ Cannot access `/projects/create` (redirected)

### As Mentor
1. Login: `mentor@example.com / password`
2. ✅ Can access `/mentor-dashboard`
3. ❌ Cannot access `/admin-dashboard` (redirected)
4. ❌ Cannot access `/projects/create` (redirected)

### As Student
1. Login: `student@example.com / password`
2. ✅ Can access `/projects/create`
3. ❌ Cannot access `/admin-dashboard` (redirected)
4. ❌ Cannot access `/mentor-dashboard` (redirected)

---

## Console Warnings

If you try unauthorized access, you'll see warnings:
```
Access Denied: Admin access required
Access Denied: Mentor access required
Access Denied: Student access required
Unauthorized: This page is for administrators only
```

---

## Key Files

| File | What | Change |
|------|------|--------|
| `frontend/src/router/index.js` | Router guards | Strict RBAC checks |
| `frontend/src/stores/auth.js` | Auth state | isAdmin, isMentor, isStudent getters |
| `AdminDashboard.vue` | Admin page | Added component check |
| `UserManagement.vue` | Admin page | Added component check |
| `AdminSettings.vue` | Admin page | Added component check |
| `SuccessPaperRepository.vue` | Admin page | Added component check |
| `AdminAuditLog.vue` | Admin page | Added component check |
| `AdminContactMessages.vue` | Admin page | Added component check |
| `MentorDashboard.vue` | Mentor page | Added component check |
| `CreateProject.vue` | Student page | Added component check |

---

## No Admin Override

⚠️ **Important:** Admins CANNOT bypass mentor or student restrictions

```javascript
// Even if user is admin, they cannot access:
if (!authStore.isMentor) {
  // Admin blocked here too (unless also a mentor role)
  router.push('/')
}
```

---

## Security Notes

### ✅ Frontend Protection (What You See)
- Prevents accidental access
- Provides immediate feedback
- Improves user experience
- Blocked pages redirect to dashboard

### ⚠️ Backend Protection (Real Security)
- API must check user role
- Database queries must be scoped to user
- Never trust frontend checks alone
- Backend is the actual security boundary

### Combined
```
Frontend blocks unauthorized UI
     ↓
Backend blocks unauthorized API calls
     ↓
Database queries respect role permissions
```

---

## Quick Checklist

✅ Router guards check user role  
✅ Components verify role in setup()  
✅ UI conditionally renders based on role  
✅ Unauthorized access redirects to dashboard  
✅ Console warnings for debugging  
✅ No cross-role access possible  
✅ Admins cannot override student/mentor pages  

---

## If Something's Wrong

### Can't access your role's pages?
1. Check login - use correct credentials
2. Check browser console (F12) for errors
3. Check localStorage for user role
4. Clear browser cache and refresh
5. Restart frontend server

### Can access pages you shouldn't?
1. Check user role in localStorage (DevTools)
2. Logout and login again
3. Check router.beforeEach() guard
4. Check component setup() check exists
5. Restart frontend server

### Getting console warnings?
That's normal - they indicate unauthorized access attempts. Check your user role is correct.

---

## Reference URLs

- **Documentation:** `ROLE_BASED_ACCESS_CONTROL.md`
- **Implementation Details:** `RBAC_IMPLEMENTATION_SUMMARY.md`
- **Router Config:** `frontend/src/router/index.js`
- **Auth Store:** `frontend/src/stores/auth.js`

---

**Status: ACTIVE ✅**  
**Implementation: Complete**  
**Security: Strict RBAC Enforced**
