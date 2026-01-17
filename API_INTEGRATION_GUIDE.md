# API Integration Guide - Mentor Features

## Overview
This guide provides backend developers with all necessary information to integrate the frontend mentor features with a backend API.

---

## API Endpoints Required

### 1. Save Grading Rubric Grade
**Endpoint**: `POST /api/projects/:id/grade`

**Headers**:
```
Authorization: Bearer {jwt_token}
Content-Type: application/json
```

**Request Body**:
```json
{
  "scores": {
    "content_quality": 23,
    "originality": 20,
    "presentation": 18,
    "methodology": 15,
    "compliance": 8
  },
  "notes": {
    "content_quality": "Excellent research depth",
    "originality": "Good creative approach",
    "presentation": "Minor formatting issues",
    "methodology": "Sound research method",
    "compliance": "Missing one citation format"
  },
  "total_score": 84,
  "grade_letter": "B"
}
```

**Response**:
```json
{
  "success": true,
  "data": {
    "id": 1,
    "project_id": 1,
    "total_score": 84,
    "grade_letter": "B",
    "scores": {...},
    "notes": {...},
    "graded_by": 1,
    "graded_at": "2025-09-20T10:30:00Z"
  }
}
```

**Error Response**:
```json
{
  "success": false,
  "message": "Only assigned mentor can grade this project"
}
```

**Authorization**: Mentor/Admin only (must be assigned mentor)

---

### 2. Update Project Status
**Endpoint**: `POST /api/projects/:id/status`

**Headers**:
```
Authorization: Bearer {jwt_token}
Content-Type: application/json
```

**Request Body**:
```json
{
  "status": "revision_required",  // or: "proposal_approved", "completed"
  "notes": "Need more citations in chapter 2"
}
```

**Allowed Status Transitions**:
- `draft` → `pending_proposal`
- `pending_proposal` → `proposal_approved` or `revision_required`
- `proposal_approved` → `in_progress`
- `in_progress` → `pending_review` or `revision_required`
- `pending_review` → `completed` or `revision_required`

**Response**:
```json
{
  "success": true,
  "data": {
    "id": 1,
    "status": "revision_required",
    "updated_at": "2025-09-20T10:30:00Z"
  }
}
```

**Authorization**: Assigned mentor or admin

---

### 3. Get Mentor's Assigned Students
**Endpoint**: `GET /api/mentor/students`

**Headers**:
```
Authorization: Bearer {jwt_token}
```

**Query Parameters** (optional):
```
?page=1&limit=10&status=pending
```

**Response**:
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "name": "Juan dela Cruz",
      "email": "juan@example.com",
      "avatar_url": "...",
      "projects": [
        {
          "id": 1,
          "title": "AI Ethics Research",
          "status": "in_progress",
          "created_at": "2025-08-15T10:00:00Z",
          "submissions": [
            {
              "id": 1,
              "created_at": "2025-09-18T14:20:00Z",
              "status": "pending"
            }
          ]
        }
      ]
    }
  ],
  "pagination": {
    "page": 1,
    "limit": 10,
    "total": 25
  }
}
```

**Authorization**: Mentor/Admin only

---

### 4. Get Project Submissions
**Endpoint**: `GET /api/projects/:id/submissions`

**Headers**:
```
Authorization: Bearer {jwt_token}
```

**Response**:
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "project_id": 1,
      "version": 3,
      "file_name": "AI_Ethics_Research_v3.pdf",
      "file_size": 2048576,
      "file_url": "/files/submissions/1.pdf",
      "submission_type": "final_paper",
      "notes": "Final version with all revisions",
      "status": "pending",
      "created_at": "2025-09-18T14:20:00Z",
      "student_id": 1
    }
  ]
}
```

**Authorization**: Assigned mentor or admin

---

### 5. Download Submission File
**Endpoint**: `GET /api/submissions/:id/download`

**Headers**:
```
Authorization: Bearer {jwt_token}
```

**Response**: Binary file with headers:
```
Content-Type: application/pdf (or appropriate type)
Content-Disposition: attachment; filename="AI_Ethics_v3.pdf"
Content-Length: 2048576
```

**Authorization**: Assigned mentor or admin

---

### 6. Get Mentor Notifications
**Endpoint**: `GET /api/mentor/notifications`

**Headers**:
```
Authorization: Bearer {jwt_token}
```

**Query Parameters** (optional):
```
?limit=10&unread_only=true
```

**Response**:
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "mentor_id": 1,
      "type": "submission",
      "student_id": 1,
      "student_name": "Juan dela Cruz",
      "project_id": 1,
      "project_title": "AI Ethics Research",
      "message": "Submitted new file for AI Ethics Research",
      "is_read": false,
      "created_at": "2025-09-20T10:30:00Z",
      "submission_id": 1
    }
  ]
}
```

**Authorization**: Mentor/Admin only

---

### 7. Mark Notification as Read
**Endpoint**: `PUT /api/notifications/:id/read`

**Headers**:
```
Authorization: Bearer {jwt_token}
Content-Type: application/json
```

**Request Body**:
```json
{
  "is_read": true
}
```

**Response**:
```json
{
  "success": true,
  "data": {
    "id": 1,
    "is_read": true,
    "updated_at": "2025-09-20T10:35:00Z"
  }
}
```

---

## Database Schema Requirements

### Projects Table
Add/modify columns:
```sql
-- Add grading fields
ALTER TABLE projects ADD COLUMN total_score INT;
ALTER TABLE projects ADD COLUMN grade_letter VARCHAR(1);
ALTER TABLE projects ADD COLUMN rubric_scores JSON;

-- Existing important columns
- id (PRIMARY KEY)
- title
- description
- status (VARCHAR: draft, proposal_approved, in_progress, revision_required, completed, etc.)
- student_id (FOREIGN KEY → users)
- mentor_id (FOREIGN KEY → users)
- created_at
- updated_at
```

### Grades Table
Create new table:
```sql
CREATE TABLE grades (
  id INT PRIMARY KEY AUTO_INCREMENT,
  project_id INT NOT NULL FOREIGN KEY,
  mentor_id INT NOT NULL FOREIGN KEY,
  total_score INT NOT NULL,
  grade_letter VARCHAR(1) NOT NULL,
  scores JSON NOT NULL, -- {content_quality, originality, presentation, methodology, compliance}
  notes JSON NOT NULL,  -- {content_quality, originality, ...}
  created_at TIMESTAMP,
  updated_at TIMESTAMP,
  FOREIGN KEY (project_id) REFERENCES projects(id),
  FOREIGN KEY (mentor_id) REFERENCES users(id)
);
```

### Submissions Table
Ensure exists with:
```sql
- id (PRIMARY KEY)
- project_id (FOREIGN KEY)
- student_id (FOREIGN KEY)
- version INT
- file_name VARCHAR(255)
- file_size INT
- file_path VARCHAR(255)
- submission_type VARCHAR(50) -- proposal, chapter_1, chapter_2, draft, final_paper, etc.
- notes TEXT
- status VARCHAR(50) -- pending, approved, rejected
- created_at TIMESTAMP
```

### Notifications Table
Create new table:
```sql
CREATE TABLE notifications (
  id INT PRIMARY KEY AUTO_INCREMENT,
  mentor_id INT NOT NULL,
  student_id INT NOT NULL,
  project_id INT,
  submission_id INT,
  type VARCHAR(50), -- submission, approval, revision_request, etc.
  message TEXT NOT NULL,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP,
  FOREIGN KEY (mentor_id) REFERENCES users(id),
  FOREIGN KEY (student_id) REFERENCES users(id),
  FOREIGN KEY (project_id) REFERENCES projects(id),
  FOREIGN KEY (submission_id) REFERENCES submissions(id)
);
```

---

## Implementation Checklist

### Phase 1: Database Setup
- [ ] Add total_score, grade_letter, rubric_scores to projects table
- [ ] Create grades table
- [ ] Create notifications table
- [ ] Add indexes on frequently queried columns (mentor_id, student_id, project_id)

### Phase 2: API Endpoints
- [ ] POST /api/projects/:id/grade (save rubric)
- [ ] POST /api/projects/:id/status (update status)
- [ ] GET /api/mentor/students (list assigned students)
- [ ] GET /api/projects/:id/submissions (get submission files)
- [ ] GET /api/submissions/:id/download (download file)

### Phase 3: Notifications
- [ ] GET /api/mentor/notifications (get notification list)
- [ ] PUT /api/notifications/:id/read (mark as read)
- [ ] Create notifications on submission (trigger in submission endpoint)
- [ ] Create notifications on status changes

### Phase 4: Integration & Testing
- [ ] Test all endpoints with Postman/curl
- [ ] Test authorization checks (mentor-only access)
- [ ] Test file uploads/downloads
- [ ] Test notification creation
- [ ] Load test with multiple users

---

## Error Handling

### Common Errors to Handle

**401 Unauthorized**
```json
{
  "success": false,
  "message": "Unauthorized - Please log in"
}
```

**403 Forbidden**
```json
{
  "success": false,
  "message": "Only assigned mentor can grade this project"
}
```

**404 Not Found**
```json
{
  "success": false,
  "message": "Project not found"
}
```

**422 Validation Error**
```json
{
  "success": false,
  "errors": {
    "total_score": "Total score must be between 0 and 100",
    "grade_letter": "Invalid grade letter"
  }
}
```

---

## Frontend-Backend Communication Flow

### Grading Flow
1. Mentor enters rubric scores in ProjectDetail.vue
2. Frontend calculates total and grade letter
3. User clicks "Save Grade & Send to Student"
4. Frontend sends POST to `/api/projects/:id/grade`
5. Backend validates scores, saves to database, sends email
6. Frontend displays success/error message
7. Grade appears in student's project view

### Notification Flow
1. Student uploads file via submission endpoint
2. Backend creates notification for mentor
3. Next time mentor loads page or polls notifications:
   - Frontend calls GET `/api/mentor/notifications`
   - Displays bell icon with count
4. Mentor clicks bell to see dropdown
5. Clicking notification opens project detail
6. Mentor clicks to mark as read

### Status Update Flow
1. Mentor clicks "Request Revisions" button
2. System prompts for revision reason
3. Frontend sends POST to `/api/projects/:id/status`
4. Backend updates project status
5. Backend creates notification for student
6. Student receives email about revision request
7. Project status displays updated on all views

---

## Authentication & Authorization

### Required Checks
- All mentor endpoints require `Authorization: Bearer {token}`
- Token must decode to user with `role = 'mentor'` or `role = 'admin'`
- Mentor can only grade/update projects they are assigned to
- Mentor can only download submissions from their students' projects

### Implementation Example
```php
// Check authentication
if (!isset($headers['Authorization'])) {
    return error(401, 'Unauthorized');
}

// Check role
if ($user->role !== 'mentor' && $user->role !== 'admin') {
    return error(403, 'Only mentors can access this');
}

// Check project assignment
if ($project->mentor_id !== $user->id && $user->role !== 'admin') {
    return error(403, 'Not assigned to this project');
}
```

---

## Performance Considerations

### Optimization Tips
1. **Index important columns**:
   - `projects(mentor_id)`
   - `projects(student_id)`
   - `submissions(project_id)`
   - `notifications(mentor_id, is_read)`

2. **Cache frequently accessed data**:
   - Mentor's student list (cache for 5 min)
   - Project submissions (cache for 1 min)

3. **Pagination**:
   - All list endpoints support limit/offset
   - Use pagination for large result sets

4. **File handling**:
   - Store files outside web root for security
   - Use streaming downloads for large files

---

## Testing Scenarios

### Unit Tests Needed
- Score validation (0-max for each criterion)
- Grade letter calculation
- Status transition validation
- Permission checks

### Integration Tests Needed
- Grade saved correctly to database
- Notification created on status change
- Student can see grade from mentor
- Email sent to student on grade submission
- File download returns correct file

### Load Tests Needed
- 100 mentors grading simultaneously
- Large file downloads (50MB+)
- Notification list with 1000+ items

---

## Support & Debugging

### Common Issues

**Grade not saving?**
- Check JWT token validity
- Verify mentor_id matches project.mentor_id
- Check score validation (values between 0 and max)
- Review database transaction logs

**Notification not appearing?**
- Verify notification inserted to database
- Check is_read flag (should be false)
- Verify mentor_id matches current user
- Reload page to fetch latest

**File download failing?**
- Verify file_path exists on server
- Check file permissions (755 for directory, 644 for file)
- Verify file_size matches actual file

---

**Document Version**: 1.0
**Last Updated**: 2025-09-20
**Status**: Ready for Implementation
