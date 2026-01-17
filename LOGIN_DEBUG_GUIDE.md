# Login Issue - Debugging & Fix Guide

## Issues Identified

1. **Router redirect after login** - Fixed to redirect based on role
2. **Auth store error handling** - Added better error handling and logging
3. **Demo credentials mismatch** - Fixed to match backend users
4. **Sidebar navigation** - Fixed to show correct links per role

## Files Modified

### 1. Login.vue
- Added try-catch for better error handling
- Added console logging for debugging
- Changed redirect to role-based:
  - Admin → `/admin-dashboard`
  - Mentor → `/mentor-dashboard`
  - Student → `/` (main dashboard)
- Fixed demo credentials display

### 2. auth.js (Auth Store)
- Added console.log for debugging
- Better error message handling
- Added explicit success/failure returns

### 3. DashboardLayout.vue
- Fixed sidebar navigation
- Removed admin from mentor dashboard link
- Now shows correct dashboards per role

## Testing Instructions

### Step 1: Clear Browser Data
```javascript
// Open browser console (F12) and run:
localStorage.clear()
sessionStorage.clear()
location.reload()
```

### Step 2: Check Backend is Running
Backend should be running on: http://localhost:8000

Test it:
```
Open: http://localhost:8000/api/login
Should see: Cannot GET /api/login (This is normal - POST only)
```

### Step 3: Check Frontend is Running
Frontend should be on: http://localhost:3001

### Step 4: Test Login

**Test with Admin:**
- Email: `admin@example.com`
- Password: `password`
- Expected: Redirect to `/admin-dashboard`

**Test with Mentor:**
- Email: `mentor1@example.com`
- Password: `password`
- Expected: Redirect to `/mentor-dashboard`

**Test with Student:**
- Email: `student1@example.com`
- Password: `password`
- Expected: Redirect to `/` (main dashboard)

### Step 5: Check Browser Console
Open DevTools (F12) → Console tab

You should see:
```
Login response: {success: true, message: "Login successful", data: {...}}
User logged in: {id: 1, name: "...", email: "...", role: "..."}
```

If you see errors, check:
1. Is backend running on port 8000?
2. Is there a CORS error?
3. Is the network request failing?

## Common Issues

### Issue 1: "Nothing happens after login"
**Cause:** Auth store not updating or router not redirecting

**Fix:**
1. Clear localStorage
2. Check browser console for errors
3. Verify backend is responding

### Issue 2: "Blank page after login"
**Cause:** Component failing to load or auth state not ready

**Fix:**
1. Check if DashboardLayout.vue has errors
2. Verify user role is correctly set
3. Check router guards aren't blocking

### Issue 3: "Login button does nothing"
**Cause:** Backend not running or API endpoint wrong

**Fix:**
1. Verify backend on port 8000
2. Check API URL in axios.js
3. Check network tab for failed requests

### Issue 4: "Redirects back to login"
**Cause:** Token not being saved or auth state not persisting

**Fix:**
1. Check localStorage has 'token' and 'user'
2. Verify token is valid JWT
3. Check axios interceptor is adding token to requests

## Verification Checklist

- [ ] Backend running on port 8000
- [ ] Frontend running on port 3001
- [ ] Browser console shows no errors
- [ ] localStorage has 'token' after login
- [ ] localStorage has 'user' with correct role
- [ ] Network tab shows successful /api/login POST
- [ ] User is redirected to correct dashboard
- [ ] Sidebar shows correct navigation links
- [ ] Page content loads after redirect

## Debug Commands

### Check if backend is responding:
```bash
# In terminal or PowerShell
curl http://localhost:8000/api/login -X POST -H "Content-Type: application/json" -d "{\"email\":\"admin@example.com\",\"password\":\"password\"}"
```

### Check localStorage in browser:
```javascript
// In browser console
console.log('Token:', localStorage.getItem('token'))
console.log('User:', JSON.parse(localStorage.getItem('user')))
```

### Check auth store state:
```javascript
// In browser console (if Vue DevTools installed)
$vm0.$store.state.auth
```

## Next Steps if Still Not Working

1. **Restart both servers**
   ```bash
   # Kill all node processes
   Get-Process -Name node | Stop-Process -Force
   
   # Restart backend
   cd c:\Users\Jherilyn\FINALS_ACT\backend
   node server.js
   
   # Restart frontend
   cd c:\Users\Jherilyn\FINALS_ACT\frontend
   npm run dev
   ```

2. **Check network connectivity**
   - Open DevTools → Network tab
   - Try login
   - Look for /api/login request
   - Check status code (should be 200)
   - Check response data

3. **Verify JWT token**
   - Copy token from localStorage
   - Go to https://jwt.io
   - Paste token
   - Verify payload has user data

4. **Test direct navigation**
   - After login, manually go to: http://localhost:3001/admin-dashboard
   - If this works, router redirect is the issue
   - If this doesn't work, auth state is the issue

## Contact for Support

If issue persists after following all steps:
1. Check browser console for exact error message
2. Check backend terminal for errors
3. Check frontend terminal for compilation errors
4. Provide screenshots of:
   - Browser console
   - Network tab
   - Backend terminal output
