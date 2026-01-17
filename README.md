# Student Research Management System

A comprehensive web-based system for managing student research projects with role-based access control (DPA 2012 compliant). Built with Laravel (PHP) for backend and Vue.js for frontend.

## Features

### Phase 1: Foundation (Implemented)
- **Secure Authentication System**
  - User registration and login
  - Password hashing with bcrypt
  - Token-based authentication (Laravel Sanctum)
  - Password change functionality

- **Role-Based Access Control (DPA 2012 Compliant)**
  - **Student Role**: Can create and manage their own projects
  - **Mentor Role**: Can view assigned projects and provide feedback
  - **Admin Role**: Full system access, can assign mentors and manage all projects

- **Database Schema**
  - Users table with role management
  - Projects table with status tracking
  - Submissions table for file uploads
  - Comments table for feedback
  - Activity logs for audit trail

- **RESTful API**
  - Authentication endpoints
  - Project management endpoints
  - Submission handling
  - Comment system
  - All endpoints with role-based authorization

- **Frontend Dashboard**
  - Role-specific dashboards
  - Project listing and filtering
  - Project creation form
  - Authentication pages (Login/Register)

### Phase 2: Core Workflow (Implemented)

- **Enhanced Student Dashboard (ProjectDetail View)**
  - **Project Status Checklist** - 5-step research progress tracking:
    1. Submit Proposal
    2. Get Proposal Approved
    3. Begin Research & Writing
    4. Submit for Review
    5. Final Paper Approved
  
  - **Project Information Grid** - Comprehensive project overview with:
    - Project description and research field
    - Assigned mentor information with email
    - Timeline (start date, deadline, completion date)
    - Current grade/evaluation
  
  - **Mentor's Latest Feedback** - Displays most recent feedback from mentor with:
    - Mentor name and feedback type (Feedback, Question, Revision Request, Approval)
    - Comment timestamp
    - Full feedback content

- **File Upload System (Submit & Feedback Loop)**
  - **Multi-format Submission Types**:
    - Proposal
    - Chapters (1, 2, 3)
    - Draft manuscript
    - Final paper
    - Supplementary materials
  
  - **Version Tracking**:
    - Automatic version numbering (v1, v2, v3, etc.)
    - Download previous versions
    - Submission history with timestamps
    - File size display and validation
  
  - **Submission Management**:
    - PDF/DOC/DOCX file upload (max 10MB)
    - Optional notes per submission
    - Status tracking (Pending, Reviewed, Approved)
    - Auto-save to database

- **Feedback & Comments System**
  - **Comment Types**:
    - General comments
    - Questions
    - Feedback
    - Revision requests
    - Approval messages
  
  - **Features**:
    - Threaded comment display
    - User information with each comment
    - Timestamp on all comments
    - Color-coded comment type badges
    - Ability to add replies

- **Mentor Dashboard** (`/mentor-dashboard`)
  - **Statistics Grid** showing:
    - Total assigned students
    - Pending submissions to review
    - Approved projects count
    - Completed projects count
  
  - **My Students Tab**:
    - List of all assigned students
    - Student contact information
    - Projects grouped by student
    - Project status badges
    - Latest submission info per project
  
  - **Pending Review Tab**:
    - List of submissions waiting for feedback
    - Submission type and version info
    - File download option
    - Direct link to detailed review page
    - Student name and submission notes
  
  - **Recent Activities Tab**:
    - Activity log with clear labels for quick scanning
    - Project creations, uploads, comments, approvals
    - Timestamps for all activities

- **Approval Workflow System**
  - **Mentor Action Buttons**:
    - **Request Revisions** - Send project back to student
    - **Approve Milestone** - Approve current phase
    - **Mark as Completed** - Finalize project with grade
  
  - **Status Transitions**:
    - Draft → Pending Proposal → Proposal Approved
    - → In Progress → Pending Review → Revision Required or Final Paper Submitted
    - → Completed (with final grade)
  
  - **Status Persistence**:
    - All status changes saved to database
    - Automatic activity logging
    - Visible to both student and mentor

- **User Profile Management** (`/profile`)
  - **Profile Information**:
    - Display name, email, role, and account status
    - Member since date
    - Profile picture initial
    - Account type badge

  - **Profile Editing**:
    - Update name and bio
    - Phone number management
    - Mentor-specific fields: Specialization, Department
    - Student-specific fields: Student ID, Program
  
  - **Security Features**:
    - Password change functionality
    - Confirmation password validation
    - Minimum 8-character requirement
    - Error/success notifications
  
  - **Account Information**:
    - Account type display
    - Email verification status
    - Account creation date
    - Last update timestamp

## Technology Stack

### Backend
- **Framework**: Laravel 10.x (PHP 8.1+)
- **Authentication**: Laravel Sanctum
- **Database**: MySQL
- **API**: RESTful JSON API

### Frontend
- **Framework**: Vue.js 3
- **State Management**: Pinia
- **HTTP Client**: Axios
- **Build Tool**: Vite
- **Router**: Vue Router 4

## Prerequisites

- PHP 8.1 or higher
- Composer
- MySQL 5.7+ or MariaDB
- Node.js 16+ and npm
- Git

## Installation

### Backend Setup

1. **Navigate to backend directory**
   ```bash
   cd backend
   ```

2. **Install PHP dependencies**
   ```bash
   composer install
   ```

3. **Create environment file**
   ```bash
   copy .env.example .env
   ```

4. **Configure database in .env**
   ```env
   DB_CONNECTION=mysql
   DB_HOST=127.0.0.1
   DB_PORT=3306
   DB_DATABASE=research_management
   DB_USERNAME=root
   DB_PASSWORD=your_password
   ```

5. **Generate application key**
   ```bash
   php artisan key:generate
   ```

6. **Create database**
   ```bash
   mysql -u root -p
   CREATE DATABASE research_management;
   exit;
   ```

7. **Run migrations**
   ```bash
   php artisan migrate
   ```

8. **Optional: Import SQL schema with seed data**
   ```bash
   mysql -u root -p research_management < ../database/schema.sql
   ```

9. **Create storage link**
   ```bash
   php artisan storage:link
   ```

10. **Start Laravel development server**
    ```bash
    php artisan serve
    ```
    Backend will run on http://localhost:8000

### Frontend Setup

1. **Navigate to frontend directory**
   ```bash
   cd frontend
   ```

2. **Install Node.js dependencies**
   ```bash
   npm install
   ```

3. **Start development server**
   ```bash
   npm run dev
   ```
   Frontend will run on http://localhost:3000

## Demo Accounts

After running the SQL schema, you can login with these demo accounts:

| Role | Email | Password |
|------|-------|----------|
| Admin | admin@research.edu | admin123 |
| Mentor | maria.santos@research.edu | mentor123 |
| Student | juan.delacruz@student.edu | student123 |

## Database Schema

### Users Table
- Stores all system users (students, mentors, admins)
- Fields: id, name, email, password, role, student_id, department, phone, status

### Projects Table
- Stores research projects
- Fields: id, title, description, student_id, mentor_id, status, research_field, keywords, dates

### Submissions Table
- Tracks file uploads and versions
- Fields: id, project_id, submitted_by, submission_type, file_name, file_path, version, status

### Comments Table
- Feedback between mentors and students
- Fields: id, project_id, submission_id, user_id, comment_type, content, is_private

### Activity Logs Table
- Audit trail for DPA 2012 compliance
- Fields: id, user_id, action, resource_type, resource_id, ip_address, details

## Security Features (DPA 2012 Compliant)

1. **Authentication & Authorization**
   - Secure password hashing with bcrypt
   - Token-based authentication
   - Role-based access control middleware

2. **Data Privacy**
   - Students can only view their own projects
   - Mentors can only view assigned projects
   - Admins have full access
   - Private comments visible only to mentors/admins

3. **Audit Trail**
   - All actions logged with user, IP, and timestamp
   - Activity logs for compliance tracking

4. **Input Validation**
   - Server-side validation on all endpoints
   - SQL injection prevention (Laravel ORM)
   - XSS protection

## Project Structure

```
FINALS_ACT/
├── backend/                 # Laravel Backend
│   ├── app/
│   │   ├── Http/
│   │   │   ├── Controllers/
│   │   │   │   └── Api/    # API Controllers
│   │   │   └── Middleware/ # Custom Middleware
│   │   └── Models/         # Eloquent Models
│   ├── database/
│   │   └── migrations/     # Database Migrations
│   ├── routes/
│   │   └── api.php        # API Routes
│   └── .env.example       # Environment Config
│
├── frontend/               # Vue.js Frontend
│   ├── src/
│   │   ├── api/           # API Client
│   │   ├── assets/        # CSS & Static Files
│   │   ├── layouts/       # Layout Components
│   │   ├── router/        # Vue Router
│   │   ├── stores/        # Pinia Stores
│   │   ├── views/         # Page Components
│   │   ├── App.vue        # Root Component
│   │   └── main.js        # Entry Point
│   ├── index.html
│   ├── package.json
│   └── vite.config.js
│
└── database/
    └── schema.sql         # Complete SQL Schema
```

## API Endpoints

### Authentication
- `POST /api/register` - Register new user
- `POST /api/login` - User login
- `POST /api/logout` - User logout
- `GET /api/user` - Get authenticated user
- `POST /api/change-password` - Change password
- `PUT /api/profile` - Update profile

### Projects
- `GET /api/projects` - List projects (filtered by role)
- `GET /api/projects/{id}` - Get project details
- `POST /api/projects` - Create project (student only)
- `PUT /api/projects/{id}` - Update project
- `POST /api/projects/{id}/assign-mentor` - Assign mentor (admin only)
- `POST /api/projects/{id}/status` - Update status (mentor/admin)
- `DELETE /api/projects/{id}` - Delete project (admin only)

### Submissions
- `GET /api/projects/{projectId}/submissions` - List submissions
- `POST /api/projects/{projectId}/submissions` - Upload submission
- `GET /api/submissions/{id}/download` - Download file
- `POST /api/submissions/{id}/status` - Update status (mentor/admin)
- `DELETE /api/submissions/{id}` - Delete submission

### Comments
- `GET /api/projects/{projectId}/comments` - List comments
- `POST /api/projects/{projectId}/comments` - Create comment
- `PUT /api/comments/{id}` - Update comment
- `DELETE /api/comments/{id}` - Delete comment

## User Interface

### Student Dashboard
- View own projects
- Create new research projects
- Submit files/documents
- View mentor feedback
- Track project status

### Mentor Dashboard
- View assigned projects
- Review submissions
- Provide feedback via comments
- Update project status
- Private notes capability

### Admin Dashboard
- View all projects
- Assign mentors to projects
- Manage users
- System-wide statistics
- Activity logs

## Project Status Flow

```
Draft → Pending Proposal → Proposal Approved → In Progress → 
Pending Review → Revision Required (optional) → 
Final Paper Submitted → Approved → Completed
```

## Usage Guidelines

### For Students (Phase 2 Enhanced)
1. **Login** and access your dashboard
2. **View Projects** - Click on a project to see:
   - Research progress checklist (5 steps)
   - Mentor's latest feedback
   - All your submissions with versions
   - Comment thread with mentor
3. **Upload New Version**:
   - Select submission type (Proposal, Chapters 1-3, Draft, Final Paper, etc.)
   - Upload file (PDF/DOC/DOCX, max 10MB)
   - Add optional notes
   - System auto-versions submissions
4. **Track Progress**:
   - Checklist shows: Proposal → Approved → Research → Review → Completed
   - Status badges show current phase
   - Timeline displays important dates and mentor info
5. **Read & Respond to Feedback**:
   - View mentor comments organized by type
   - Respond in the comment section
   - See revision requests and approvals

### For Mentors (Phase 2 New)
1. **Access Mentor Dashboard** - Click "Mentor Dashboard" in sidebar
2. **View Statistics**:
   - Total assigned students
   - Pending submissions awaiting review
   - Approved/completed projects count
3. **My Students Tab**:
   - See all assigned students
   - Browse their projects
   - Check submission versions
4. **Pending Review Tab**:
   - Download student files
   - Click "Review & Comment" to provide feedback
5. **Provide Feedback**:
   - Add comments with types: Feedback, Question, Revision Request, Approval
   - Comments visible to student immediately
6. **Update Project Status** (Three Action Buttons):
   - **Request Revisions** - Student must revise and resubmit
   - **Approve Milestone** - Move student to next research phase
   - **Mark as Completed** - Finalize project with grade
7. **Monitor Activity**:
   - Recent Activities tab shows all submissions and actions

### For Admins
1. Login with admin account
2. Assign mentors to projects (admin panel)
3. Monitor all projects and users
4. View system activity logs

## Troubleshooting

### Backend Issues
- **Error: No application encryption key**
  ```bash
  php artisan key:generate
  ```

- **Database connection error**
  - Check .env database credentials
  - Ensure MySQL is running
  - Verify database exists

- **Storage permission error**
  ```bash
  php artisan storage:link
  chmod -R 775 storage bootstrap/cache
  ```

### Frontend Issues
- **Cannot connect to API**
  - Ensure backend is running on port 8000
  - Check proxy settings in vite.config.js

- **Module not found**
  ```bash
  rm -rf node_modules package-lock.json
  npm install
  ```

## Future Enhancements (Phase 3 & Beyond)

- [ ] Real-time notifications (WebSocket)
- [ ] Email notifications for submissions
- [ ] Advanced file preview (PDF viewer in browser)
- [ ] Project templates library
- [ ] Plagiarism checker integration
- [ ] Analytics dashboard
- [ ] Export reports (PDF/Excel)
- [ ] Mobile app (React Native)
- [ ] Automated grading system

## License

This project is developed for educational purposes.

## Development

### Running Tests
```bash
# Backend tests
cd backend
php artisan test

# Frontend tests
cd frontend
npm run test
```

### Building for Production
```bash
# Backend
cd backend
composer install --optimize-autoloader --no-dev
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Frontend
cd frontend
npm run build
```

## Contributing

This is an academic project. For suggestions or improvements, please contact the development team.

## Support

For technical issues or questions, please refer to:
- Laravel Documentation: https://laravel.com/docs
- Vue.js Documentation: https://vuejs.org/guide
- MySQL Documentation: https://dev.mysql.com/doc

---

**Built for Academic Research Management**
**Phase 5 Complete: Administrator Module with System Configuration, User Management, Success Paper Repository, and Advanced Reporting**

## Phase 5: Administrator Module (NEW)

Comprehensive administrative features for system governance and institutional management.

### New Features

**System Configuration** (`/admin/settings`)
- Upload and manage research templates (docx, pdf)
- Configure semester milestones with due dates and priorities
- FAQ/Help content editor with category organization
- Role-specific training material uploads

**Success Paper Repository** (`/admin/success-papers`)
- Browse and download approved final papers
- Advanced search and multi-criteria filtering
- Paper metadata and keywords tracking
- Institutional repository of successful research

**Advanced User Management** (`/admin/users`)
- User directory with search and filtering
- Role assignment and role conversion tools
- Student-mentor pairing interface
- User activation/deactivation
- Role statistics and permission matrix

**Enhanced Admin Dashboard**
- 5 quick-access navigation links
- System statistics and metrics
- Excel export functionality (ready for backend)

### Admin Quick Links

All accessible from `/admin-dashboard`:
1. User Management → `/admin/users`
2. Settings & Configuration → `/admin/settings`
3. Success Papers → `/admin/success-papers`
4. Audit Logs → `/admin/audit-logs` (Phase 4)
5. Contact Messages → `/admin/contact-messages` (Phase 4)

### Components Created

- **AdminSettings.vue** (493 lines) - Templates, milestones, FAQ management
- **SuccessPaperRepository.vue** (598 lines) - Paper repository with search/filter
- **UserManagement.vue** (701 lines) - Advanced user lifecycle management
- Total: 1,900+ lines of new Vue.js code

### Status

✅ All components fully functional and browser-tested  
✅ Modern minimalist design maintained throughout  
✅ Sample data pre-populated on all pages  
✅ Responsive mobile-friendly layouts  
✅ Ready for Phase 6 backend integration
