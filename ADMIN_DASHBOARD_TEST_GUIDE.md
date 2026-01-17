# Phase 3 Admin Dashboard - Quick Test Guide

## Getting Started

### 1. Start the Backend Server
```bash
cd backend
node server.js
```
Expected output: Running API Server on http://localhost:8000

### 2. Start the Vue Frontend
```bash
cd frontend
npm run dev
```
Expected output: Local: http://localhost:3000

### 3. Login as Admin
- Navigate to http://localhost:3000
- Email: `admin@example.com`
- Password: `password`
- Click "Admin Dashboard" in sidebar

---

## Test Scenarios

### Test 1: User Management Tab

#### Create New User
1. Click "Admin Dashboard" in sidebar
2. Ensure "User Management" tab is active
3. Click "Create New User" button
4. Fill form:
   - Name: Test Student
   - Email: teststudent@example.com
   - Role: Student
   - Password: testpass123
5. Click "Save"
6. Verify user appears in table

#### Edit User
1. Find the user in table
2. Click "Edit" button
3. Update name to "Test Student Updated"
4. Click "Save"
5. Verify changes in table

#### Delete User
1. Find a user to delete
2. Click "Delete" button
3. Confirm in dialog
4. Verify user removed from table

---

### Test 2: Project Assignment Tab

#### Assign Mentor to Project
1. Click "Project Assignment" tab
2. In assignment form:
   - Select Project: "AI Ethics Research (Juan dela Cruz)"
   - Select Mentor: "Dr. Maria Smith"
3. Click "Assign Mentor"
4. Verify assignment appears in "Current Assignments" list
5. Check status shows "in_progress"

#### Remove Assignment
1. In assignments list, find the assignment
2. Click "Remove" button
3. Confirm in dialog
4. Verify assignment removed from list

---

### Test 3: Success Paper Archive Tab

#### View All Projects
1. Click "Success Paper Archive" tab
2. Table displays all projects with columns:
   - Project Title
   - Student
   - Mentor
   - Grade
   - Status
   - Completed
   - Actions

#### Filter by Status
1. Status dropdown: Select "Final Paper Approved"
2. Table shows only completed projects
3. Reset: Click "Reset Filters"

#### Filter by Mentor
1. Mentor dropdown: Select "Dr. Maria Smith"
2. Table shows only projects assigned to this mentor
3. Reset: Click "Reset Filters"

#### Search
1. Search box: Type "AI Ethics"
2. Table filters to matching projects
3. Clear search to reset

#### Combine Filters
1. Status: "Final Paper Approved"
2. Mentor: "Dr. Maria Smith"
3. Search: "AI"
4. Table shows matching projects (all three filters applied)
5. Reset all filters

#### Download Paper
1. Find a completed project
2. Click "Download" button
3. In real implementation, this downloads the final paper

---

### Test 4: Reports Tab

#### View Statistics
1. Click "Reports" tab
2. Statistics cards show:
   - Total Students: 1 (default)
   - Total Projects: 1 (default)
   - Completed Projects: 0 (by default)
   - Success Rate: 0%

After creating more users/projects:
3. Check statistics update correctly

#### View Status Breakdown
1. Breakdown shows count for each status:
   - Draft
   - Pending Proposal
   - In Progress
   - Pending Review
   - Completed

#### Export Buttons
1. Click "Export Student Progress (Excel)"
   - In real implementation: Downloads .xlsx file
   - Mock API: Returns JSON data

2. Click "Export Completed Projects (Excel)"
   - In real implementation: Downloads .xlsx file
   - Mock API: Returns JSON data

3. Click "Export Mentor Summary (Excel)"
   - In real implementation: Downloads .xlsx file
   - Mock API: Returns JSON data

---

### Test 5: Authorization & Access Control

#### Admin Access
1. Log in as admin@example.com
2. Access http://localhost:3000/admin-dashboard
3. Should load dashboard successfully
4. "Admin Dashboard" link visible in sidebar

#### Student Access
1. Logout (click logout)
2. Login as student1@example.com / password
3. Try to access http://localhost:3000/admin-dashboard
4. Should redirect to dashboard
5. "Admin Dashboard" link should NOT be visible in sidebar

#### Mentor Access
1. Logout
2. Create new mentor account via admin dashboard
3. Login as mentor
4. Try to access http://localhost:3000/admin-dashboard
5. Should redirect to dashboard
6. "Admin Dashboard" link should NOT be visible in sidebar

---

### Test 6: Form Validation

#### User Creation Validation
1. Click "Create New User"
2. Try to save without filling fields
3. Browser should show required field errors
4. Fill name, email, but not role
5. Try to save
6. Should show validation error
7. Fill all fields and save successfully

#### Email Uniqueness
1. Create user with email: newuser@example.com
2. Try to create another user with same email
3. Should show error: "Email already exists"

---

### Test 7: Navigation

#### Tab Switching
1. Click each tab:
   - User Management
   - Project Assignment
   - Success Paper Archive
   - Reports
2. Content should update smoothly

#### Modal Interactions
1. Click "Create New User"
2. Modal appears
3. Click "Cancel"
4. Modal closes without saving
5. Click "Create New User" again
6. Modal should be empty

#### Logout
1. Click logout link
2. Should redirect to login page
3. localStorage cleared
4. Can no longer access admin dashboard

---

## Expected Behavior Summary

| Feature | Expected Result |
|---------|-----------------|
| Create User | User appears in table with correct data |
| Edit User | User fields update in table |
| Delete User | User removed from table |
| Assign Mentor | Assignment appears in list |
| Remove Assignment | Assignment removed from list |
| Filter Status | Table shows only selected status |
| Filter Mentor | Table shows only selected mentor |
| Search | Real-time filtering by title/name |
| Statistics | Numbers update correctly |
| Export | Returns data (mock returns JSON) |
| Admin Access | Full access to all features |
| Student Access | Redirects away from admin panel |
| Mentor Access | Redirects away from admin panel |

---

## Common Issues & Solutions

### Issue: "Admin Dashboard" link not appearing
**Solution**: Ensure logged in with admin@example.com, check authStore.isAdmin returns true

### Issue: API requests failing with 403
**Solution**: Verify token is valid, user role is admin, use Bearer token format

### Issue: Tables showing no data
**Solution**: Check backend is running, API endpoints are responding, mock data loaded

### Issue: Filters not working
**Solution**: Check search term matches data, filters are being applied before display

---

## Sample Data for Testing

Use these credentials to test different roles:

**Admin**
```
Email: admin@example.com
Password: password
```

**Student**
```
Email: student1@example.com
Password: password
```

**Mentor**
```
Email: mentor1@example.com
Password: password
```

Create additional test users via the admin dashboard User Management tab.

---

## Verification Checklist

Before marking Phase 3 as complete:

- [ ] Admin Dashboard loads successfully with admin credentials
- [ ] All 4 tabs display and switch correctly
- [ ] User Management: Create/Edit/Delete work
- [ ] Project Assignment: Assign/Remove work
- [ ] Success Archive: All filters work correctly
- [ ] Search: Real-time filtering works
- [ ] Reports: Statistics display correctly
- [ ] Export buttons respond (mock data returns)
- [ ] Non-admin users cannot access admin dashboard
- [ ] Navigation works from admin dashboard
- [ ] No emoji characters in UI
- [ ] Responsive design works on mobile
- [ ] All forms have validation
- [ ] Logout works correctly

---

**Status**: Ready for testing
**Test Date**: [Date]
**Tester**: [Name]
**Result**: PASS / FAIL
