# Phase 2 Quick Start Guide

## Start the System (5 minutes)

### Prerequisites
- PHP 8.1+ installed
- Node.js 16+ installed
- MySQL running (XAMPP or standalone)
- Database imported (from Phase 1)

### Step 1: Start Backend (Terminal 1)
```bash
cd backend
php artisan serve --port=8000
```
Backend running on http://localhost:8000

### Step 2: Start Frontend (Terminal 2)
```bash
cd frontend
npm install    # First time only
npm run dev
```
Frontend running on http://localhost:3000

### Step 3: Open Browser
```
Navigate to: http://localhost:3000
```

---

## Test Scenarios (5-10 minutes each)

### Test 1: Student File Upload

**Login as Student**:
- Email: `student1@example.com`
- Password: `password`

**Actions**:
1. Click "Projects" in sidebar - "My Projects"
2. Click first project - "Project Detail"
3. Scroll down to "Submit New Version"
4. Select "Proposal" from dropdown
5. Choose a PDF/DOC file from your computer
6. Add notes (optional)
7. Click "Upload Submission"
8. File appears in "Submission History"
9. Verify version number shows "v1"

**Expected Result**: File uploads successfully with version tracking

---

### Test 2: Mentor Feedback

**Still logged in as Student**:
1. Stay on project detail page
2. Scroll down to "All Feedback Comments"
3. In "Add Comment" section:
   - Select "Feedback" from dropdown
   - Type: "This is my first submission"
   - Click "Post Comment"
4. Comment appears in the list

**Switch to Mentor**:
1. Click profile icon - Logout
2. Login as mentor: `mentor1@example.com` | `password`
3. Click "Mentor Dashboard" in sidebar
4. View statistics (should show student's comment)
5. Click "Pending Review" tab
6. Find student's submission
7. Click "Review & Comment" button
8. Scroll to "All Feedback Comments" section
9. Add comment:
   - Type: "Excellent first draft! Minor edits needed."
   - Select type: "Feedback"
   - Click "Post Comment"
10. Comment appears with "Feedback" badge

**Switch back to Student**:
1. Logout - Login as student again
2. Open project
3. See mentor's comment appear
4. See "Latest Feedback from Mentor" at top

**Expected Result**: Comments flow between student and mentor in real-time

---

### Test 3: Approval Workflow

**Logged in as Mentor**:
1. Go to project detail page (student's project)
2. Scroll to bottom - "Mentor Actions"
3. Click "Approve Milestone" button
4. Button shows loading state
5. Page updates with new status
6. See success message

**Check the Checklist**:
1. Scroll up to "Research Progress Checklist"
2. First item "Submit Proposal" should now show "Completed"
3. Second item should show "Awaiting"

**Switch back to Student**:
1. Logout → Login as student
2. Open project
3. ✅ See checklist updated
4. ✅ See new status badge
5. See "✅ Approved" next to milestone

**Expected Result**: Status changes propagate to both users and checklist updates

---

### Test 4: Request Revisions

**Logged in as Mentor** (or switch to mentor):
1. On project detail page
2. Scroll to "🎯 Mentor Actions"
3. Click "🔄 Request Revisions"
4. Type revision reason: "Please add more examples"
5. Click OK
6. ✅ Status changes to "revision_required"
7. ✅ Comment posted automatically

**Switch to Student**:
1. Logout → Login as student
2. Open project
3. ✅ See "🔄 Revision Request" comment
4. ✅ See status changed
5. Upload new version to resubmit

**Expected Result**: Revision workflow enables back-and-forth iteration

---

### Test 5: Mark as Completed

**Logged in as Mentor**:
1. On project detail (after approvals)
2. Scroll to "🎯 Mentor Actions"
3. Click "🏁 Mark as Completed"
4. Enter grade when prompted: "A+"
5. ✅ Project status → "completed"
6. ✅ Status badge updates

**Switch to Student**:
1. Logout → Login as student
2. Open project
3. ✅ See complete checklist (all 5 steps ✓)
4. ✅ See grade displayed: "A+"
5. ✅ See "🏁 Completed" status

**Expected Result**: Project lifecycle from submission to completion

---

### Test 6: Mentor Dashboard Overview

**Logged in as Mentor**:
1. Click "👨‍🏫 Mentor Dashboard" in sidebar
2. ✅ See statistics grid (4 cards):
   - Total Students count
   - Pending Reviews count
   - Approved count
   - Completed count
3. Click "👥 My Students" tab
4. ✅ See all assigned students listed
5. ✅ See their projects with status badges
6. Click "⏳ Pending Review" tab
7. ✅ See submissions awaiting review
8. Download button works for each file
9. Click "📝 Recent Activities" tab
10. ✅ See activity log with timestamps

**Expected Result**: Mentor has complete overview of students and tasks

---

### Test 7: File Versioning

**Logged in as Student**:
1. Open project detail
2. Upload file "proposal_v1.pdf"
3. ✅ Shows "v1" in history
4. Upload another file "proposal_v2.pdf"
5. ✅ Shows "v2" in history
6. Upload again: "proposal_v3.pdf"
7. ✅ Shows "v3" in history
8. Click download on any version
9. ✅ Correct file downloads

**Expected Result**: Automatic version tracking works across multiple uploads

---

### Test 8: Profile Management

**Logged in as any user**:
1. Click "👤 Profile" in sidebar
2. ✅ See profile card with avatar
3. Click "Edit Profile" section
4. Update name: Add "PhD" to name
5. Update bio: "Love research and teaching"
6. Click "💾 Update Profile"
7. ✅ Success message appears
8. ✅ Changes saved
9. Scroll down to "🔐 Change Password"
10. Enter current password: "password"
11. New password: "NewPass123!"
12. Confirm: "NewPass123!"
13. Click "🔄 Change Password"
14. ✅ Success message
15. Logout
16. Login with old password → ❌ Fails
17. Login with new password → ✅ Works

**Expected Result**: Profile and security features work correctly

---

### Test 9: Role-Based Access Control

**Test Student Restrictions**:
1. Login as student
2. Try to access `/mentor-dashboard`
3. ✅ Redirects to dashboard (denied)
4. Try to click mentor nav item → Not visible

**Test Mentor Privileges**:
1. Login as mentor
2. ✅ Can see "👨‍🏫 Mentor Dashboard" in sidebar
3. ✅ Can access `/mentor-dashboard`
4. Can see all students' projects
5. Can download files

**Test Admin Access**:
1. Login as admin
2. ✅ Can see mentor dashboard
3. ✅ Can access all features

**Expected Result**: Each role sees and can access appropriate features

---

### Test 10: Responsive Design (Mobile)

**Using Browser DevTools**:
1. Open project detail on desktop (F12)
2. Click responsive design mode (Ctrl+Shift+M)
3. Set to "iPhone 12" or similar
4. ✅ Layout adapts to mobile
5. Checklist stacks vertically
6. Buttons resize appropriately
7. Forms are touch-friendly
8. Navigation remains accessible

**Expected Result**: Works well on mobile devices

---

## ✅ Success Criteria

All tests pass when:
- ✅ Files upload with automatic versioning
- ✅ Comments flow between users
- ✅ Status updates work for mentors
- ✅ Checklist tracks progress (5 steps)
- ✅ Revision workflow enables back-and-forth
- ✅ Projects mark complete with grades
- ✅ Mentor dashboard shows all stats
- ✅ Profile updates work
- ✅ Password changes work
- ✅ Role-based access enforced
- ✅ Mobile responsive
- ✅ No console errors

---

## 🐛 Troubleshooting

### "Cannot connect to API"
- ✅ Backend running on port 8000?
- ✅ Check `frontend/vite.config.js` proxy settings
- ✅ CORS enabled in backend?

### "File upload fails"
- ✅ File under 10MB?
- ✅ Format PDF/DOC/DOCX?
- ✅ Backend storage writable?
- Try: `chmod -R 775 backend/storage`

### "Button click does nothing"
- ✅ Open console (F12) check for errors
- ✅ Network tab - see API response
- ✅ Try page refresh
- ✅ Check user role permissions

### "Status not updating"
- ✅ Are you logged in as mentor?
- ✅ Are you viewing your own assigned project?
- ✅ Check browser console for errors
- ✅ Try logout/login again

### "Can't see other students' comments"
- ✅ Comments are per-project
- ✅ Only visible to student, mentor, admin
- ✅ Check if logged in as correct user

---

## 📊 Expected Data Structure

### After Full Workflow
```
Project: AI Ethics Research
├── Status: completed
├── Student: Juan dela Cruz
├── Mentor: Dr. Smith
├── Grade: A+
├── Submissions:
│   ├── proposal.pdf (v1) - pending
│   ├── proposal_v2.pdf (v2) - approved
│   ├── chapter1.docx (v1) - approved
│   ├── final_paper.pdf (v1) - approved
├── Comments: (8 total)
│   ├── Student: "Initial submission"
│   ├── Mentor: "Add more examples"
│   ├── Student: "Updated version"
│   ├── Mentor: "Looks good!"
└── Checklist:
    ✓ Submit Proposal
    ✓ Get Approved
    ✓ Begin Research
    ✓ Submit Review
    ✓ Final Approval
```

---

## 🎯 Next Steps

After testing:
1. Review the code in each component
2. Check database entries (submissions, comments, activity_logs)
3. Test with multiple students/mentors
4. Verify database consistency
5. Plan Phase 3 features

---

**Ready to Test? Start with Backend! 🚀**

```bash
# Terminal 1
cd backend && php artisan serve --port=8000

# Terminal 2
cd frontend && npm run dev

# Browser
http://localhost:3000
```

**Login**: student1@example.com / password
**Or**: mentor1@example.com / password

**Enjoy the workflow! 🎓**
