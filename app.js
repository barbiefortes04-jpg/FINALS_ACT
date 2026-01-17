const API_BASE = 'http://localhost:8000/api';
let currentUser = null;
let currentProjectId = null;
let allHomeProjects = [];

// Initialize
document.addEventListener('DOMContentLoaded', () => {
    checkAuth();
    loadHomeProjects();
});

// Authentication
async function handleLogin(event) {
    event.preventDefault();
    const email = document.getElementById('email').value;
    const password = document.getElementById('password').value;
    const errorEl = document.getElementById('loginError');

    try {
        const response = await fetch(`${API_BASE}/login`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ email, password })
        });

        const data = await response.json();

        if (data.success) {
            localStorage.setItem('token', data.data.token);
            localStorage.setItem('user', JSON.stringify(data.data.user));
            currentUser = data.data.user;
            errorEl.textContent = '';
            showPage('dashboard');
            updateNavigation();
            loadDashboard();
        } else {
            errorEl.textContent = data.message || 'Login failed';
        }
    } catch (error) {
        errorEl.textContent = 'Connection error. Make sure the backend is running.';
        console.error('Login error:', error);
    }
}

function logout() {
    localStorage.removeItem('token');
    localStorage.removeItem('user');
    currentUser = null;
    showPage('home');
    updateNavigation();
    document.getElementById('loginForm').reset();
}

function checkAuth() {
    const token = localStorage.getItem('token');
    const user = localStorage.getItem('user');

    if (token && user) {
        currentUser = JSON.parse(user);
        updateNavigation();
    } else {
        showPage('home');
        updateNavigation();
    }
}

function updateNavigation() {
    const dashboardLink = document.getElementById('dashboardLink');
    const profileLink = document.getElementById('profileLink');
    const logoutBtn = document.getElementById('logoutBtn');
    const signInBtn = document.getElementById('signInBtn');
    const createProjectBtn = document.getElementById('createProjectBtn');
    const teacherQueueTab = document.getElementById('teacherQueueTab');

    if (currentUser) {
        dashboardLink.style.display = 'inline';
        profileLink.style.display = 'inline';
        logoutBtn.style.display = 'inline-block';
        signInBtn.style.display = 'none';
        document.getElementById('userName').textContent = currentUser.name;

        if (currentUser.role === 'student') {
            createProjectBtn.style.display = 'inline-block';
            teacherQueueTab.style.display = 'none';
        } else if (currentUser.role === 'teacher' || currentUser.role === 'admin') {
            createProjectBtn.style.display = 'none';
            teacherQueueTab.style.display = 'inline-block';
        }
    } else {
        dashboardLink.style.display = 'none';
        profileLink.style.display = 'none';
        logoutBtn.style.display = 'none';
        signInBtn.style.display = 'inline';
        createProjectBtn.style.display = 'none';
        teacherQueueTab.style.display = 'none';
    }
}

// Page Navigation
function showPage(pageName) {
    // Hide all pages
    document.querySelectorAll('.page').forEach(page => {
        page.classList.remove('active');
    });

    // Show selected page
    const page = document.getElementById(pageName);
    if (page) {
        page.classList.add('active');
    }

    // Load page-specific data
    if (pageName === 'dashboard') {
        loadDashboard();
    } else if (pageName === 'profile') {
        loadProfile();
    } else if (pageName === 'project-detail') {
        loadProjectDetail();
    } else if (pageName === 'home') {
        loadHomeProjects();
    }
}

// Tab Navigation
function showTab(tabName) {
    // Hide all tab contents
    document.querySelectorAll('.tab-content').forEach(tab => {
        tab.classList.remove('active');
    });

    // Remove active class from all tab buttons
    document.querySelectorAll('.tab-btn').forEach(btn => {
        btn.classList.remove('active');
    });

    // Show selected tab
    const tab = document.getElementById(tabName);
    if (tab) {
        tab.classList.add('active');
    }

    // Add active class to clicked button
    event.target.classList.add('active');

    // Load tab-specific data
    if (tabName === 'projects') {
        loadProjects();
    } else if (tabName === 'submissions') {
        loadSubmissions();
    } else if (tabName === 'teacher-queue') {
        loadTeacherQueue();
    }
}

// API Helper
async function apiCall(endpoint, method = 'GET', body = null) {
    const token = localStorage.getItem('token');
    const options = {
        method,
        headers: {
            'Content-Type': 'application/json',
            'Authorization': `Bearer ${token}`
        }
    };

    if (body) {
        options.body = JSON.stringify(body);
    }

    try {
        const response = await fetch(`${API_BASE}${endpoint}`, options);
        const data = await response.json();
        return data;
    } catch (error) {
        console.error('API Error:', error);
        return { success: false, message: 'API Error' };
    }
}

// Dashboard
async function loadDashboard() {
    loadProjects();
    loadSubmissions();
    if (currentUser.role === 'teacher') {
        loadTeacherQueue();
    }
}

// Load All Home Projects
async function loadHomeProjects() {
    const container = document.getElementById('allProjectsList');
    container.innerHTML = '<p class="loading">Loading projects...</p>';

    const data = await apiCall('/projects');

    if (data.success && data.data.data) {
        allHomeProjects = data.data.data;
        displayHomeProjects(allHomeProjects);
    } else {
        container.innerHTML = '<p class="loading">No projects found</p>';
    }
}

function displayHomeProjects(projects) {
    const container = document.getElementById('allProjectsList');

    if (projects.length === 0) {
        container.innerHTML = '<p class="loading">No projects found</p>';
        return;
    }

    container.innerHTML = projects.map(project => `
        <div class="project-card-large" onclick="currentProjectId=${project.id}; showPage('project-detail')">
            <h3>${project.title}</h3>
            
            <div class="student-info">
                <div class="student-avatar">${(project.student?.name || 'S').charAt(0).toUpperCase()}</div>
                <div class="student-details">
                    <h4>${project.student?.name || 'Unknown'}</h4>
                    <p>${project.research_field}</p>
                </div>
            </div>

            <p class="project-description">${project.description}</p>

            <div class="project-meta">
                <div class="meta-item">
                    <span class="meta-label">Teacher:</span>
                    <span class="meta-value">${project.teacher?.name || 'Not Assigned'}</span>
                </div>
                <div class="meta-item">
                    <span class="meta-label">Submissions:</span>
                    <span class="meta-value">${project.submissions?.length || 0}</span>
                </div>
                <div class="meta-item">
                    <span class="meta-label">Comments:</span>
                    <span class="meta-value">${project.comments?.length || 0}</span>
                </div>
            </div>

            <div class="project-status">
                <span class="status-badge ${project.status.replace('_', '-')}">${project.status}</span>
            </div>
        </div>
    `).join('');
}

function filterProjects() {
    const searchText = document.getElementById('searchInput').value.toLowerCase();
    const statusFilter = document.getElementById('filterStatus').value;
    const fieldFilter = document.getElementById('filterField').value;

    let filtered = allHomeProjects.filter(project => {
        const matchSearch = !searchText || 
            project.title.toLowerCase().includes(searchText) ||
            project.description.toLowerCase().includes(searchText) ||
            project.student?.name.toLowerCase().includes(searchText) ||
            project.research_field.toLowerCase().includes(searchText);

        const matchStatus = !statusFilter || project.status === statusFilter;
        const matchField = !fieldFilter || project.research_field === fieldFilter;

        return matchSearch && matchStatus && matchField;
    });

    displayHomeProjects(filtered);
}

async function loadProjects() {
    const container = document.getElementById('projectsList');
    container.innerHTML = '<p class="loading">Loading projects...</p>';

    const data = await apiCall('/projects');

    if (data.success && data.data.data) {
        const projects = data.data.data;

        if (projects.length === 0) {
            container.innerHTML = '<p class="loading">No projects yet. Create one to get started!</p>';
            return;
        }

        container.innerHTML = projects.map(project => `
            <div class="project-card" onclick="openProject(${project.id})">
                <h3>${project.title}</h3>
                <p>${project.description.substring(0, 100)}...</p>
                <p><strong>Field:</strong> ${project.research_field}</p>
                <p><strong>Status:</strong> <span class="badge status-${project.status}">${project.status}</span></p>
                <p><strong>Submissions:</strong> ${project.submissions?.length || 0}</p>
            </div>
        `).join('');
    } else {
        container.innerHTML = '<p class="error-msg">Failed to load projects</p>';
    }
}

async function loadSubmissions() {
    const container = document.getElementById('submissionsList');
    container.innerHTML = '<p class="loading">Loading submissions...</p>';

    const data = await apiCall('/projects');

    if (data.success && data.data.data) {
        const allSubmissions = [];
        data.data.data.forEach(project => {
            project.submissions?.forEach(submission => {
                submission.projectTitle = project.title;
                submission.projectId = project.id;
                allSubmissions.push(submission);
            });
        });

        if (allSubmissions.length === 0) {
            container.innerHTML = '<p class="loading">No submissions yet</p>';
            return;
        }

        container.innerHTML = allSubmissions.map(submission => `
            <div class="submission-item">
                <div class="submission-info">
                    <p><strong>${submission.projectTitle}</strong></p>
                    <p>Type: ${submission.submission_type} (v${submission.version})</p>
                    <p>File: ${submission.file_name}</p>
                    <p>Status: <span class="status-${submission.status}">${submission.status}</span></p>
                </div>
            </div>
        `).join('');
    } else {
        container.innerHTML = '<p class="error-msg">Failed to load submissions</p>';
    }
}

async function loadTeacherQueue() {
    const container = document.getElementById('teacherQueueList');
    container.innerHTML = '<p class="loading">Loading pending reviews...</p>';

    const data = await apiCall('/projects');

    if (data.success && data.data.data) {
        const projects = data.data.data.filter(p => p.teacher_id === currentUser.id);

        if (projects.length === 0) {
            container.innerHTML = '<p class="loading">No pending reviews</p>';
            return;
        }

        container.innerHTML = projects.map(project => `
            <div class="project-card" onclick="openProject(${project.id})">
                <h3>${project.title}</h3>
                <p><strong>Student:</strong> ${project.student?.name}</p>
                <p><strong>Submissions:</strong> ${project.submissions?.length || 0}</p>
                <p><strong>Comments:</strong> ${project.comments?.length || 0}</p>
                <p><strong>Status:</strong> <span class="badge status-${project.status}">${project.status}</span></p>
            </div>
        `).join('');
    } else {
        container.innerHTML = '<p class="error-msg">Failed to load pending reviews</p>';
    }
}

// Project Detail
function openProject(projectId) {
    currentProjectId = projectId;
    showPage('project-detail');
}

async function loadProjectDetail() {
    if (!currentProjectId) return;

    const data = await apiCall(`/projects/${currentProjectId}`);

    if (data.success) {
        const project = data.data;

        // Set project info
        document.getElementById('projectTitle').textContent = project.title;
        document.getElementById('projectStatus').textContent = project.status;
        document.getElementById('projectStatus').className = `badge status-${project.status}`;
        document.getElementById('projectDescription').textContent = project.description;
        document.getElementById('projectField').textContent = project.research_field;
        document.getElementById('projectStudent').textContent = project.student?.name || 'N/A';
        document.getElementById('projectTeacher').textContent = project.teacher?.name || 'Not assigned';

        // Show upload section for students on their own projects
        const uploadSection = document.getElementById('uploadSection');
        if (currentUser.role === 'student' && project.student_id === currentUser.id) {
            uploadSection.style.display = 'block';
        } else {
            uploadSection.style.display = 'none';
        }

        // Load submissions
        loadProjectSubmissions(project.submissions);

        // Load comments
        loadProjectComments(project.comments);
    }
}

function loadProjectSubmissions(submissions) {
    const container = document.getElementById('projectSubmissions');

    if (!submissions || submissions.length === 0) {
        container.innerHTML = '<p>No submissions yet</p>';
        return;
    }

    container.innerHTML = submissions.map(submission => `
        <div class="submission-item">
            <div class="submission-info">
                <p><strong>${submission.file_name}</strong></p>
                <p>Type: ${submission.submission_type} | Version: ${submission.version}</p>
                <p>Status: <span class="status-${submission.status}">${submission.status}</span></p>
                <p>${submission.notes}</p>
            </div>
        </div>
    `).join('');
}

function loadProjectComments(comments) {
    const container = document.getElementById('projectComments');

    if (!comments || comments.length === 0) {
        container.innerHTML = '<p>No comments yet</p>';
        return;
    }

    container.innerHTML = comments.map(comment => `
        <div class="comment-item">
            <div class="comment-header">
                <span class="comment-author">${comment.user?.name}</span>
                <span class="comment-date">${new Date(comment.created_at).toLocaleDateString()}</span>
            </div>
            <p class="comment-content">${comment.content}</p>
        </div>
    `).join('');
}

// Create Project
async function handleCreateProject(event) {
    event.preventDefault();

    const title = document.getElementById('newProjectTitle').value;
    const description = document.getElementById('newProjectDescription').value;
    const research_field = document.getElementById('newProjectField').value;
    const errorEl = document.getElementById('createProjectError');

    const data = await apiCall('/projects', 'POST', {
        title,
        description,
        research_field
    });

    if (data.success) {
        document.getElementById('newProjectTitle').value = '';
        document.getElementById('newProjectDescription').value = '';
        document.getElementById('newProjectField').value = '';
        showPage('dashboard');
        loadDashboard();
    } else {
        errorEl.textContent = data.message || 'Failed to create project';
    }
}

// Upload Submission
async function uploadSubmission() {
    const submissionType = document.getElementById('submissionType').value;
    const notes = document.getElementById('submissionNotes').value;

    const data = await apiCall(`/projects/${currentProjectId}/submissions`, 'POST', {
        submission_type: submissionType,
        notes
    });

    if (data.success) {
        document.getElementById('submissionNotes').value = '';
        loadProjectDetail();
        alert('Submission uploaded successfully!');
    } else {
        alert('Failed to upload submission');
    }
}

// Add Comment
async function addComment() {
    const content = document.getElementById('commentText').value;
    const commentType = document.getElementById('commentType').value;

    if (!content.trim()) {
        alert('Please enter a comment');
        return;
    }

    const data = await apiCall(`/projects/${currentProjectId}/comments`, 'POST', {
        content,
        comment_type: commentType
    });

    if (data.success) {
        document.getElementById('commentText').value = '';
        loadProjectDetail();
    } else {
        alert('Failed to add comment');
    }
}

// Profile
async function loadProfile() {
    const data = await apiCall('/user');

    if (data.success) {
        const user = data.data;
        document.getElementById('profileName').value = user.name;
        document.getElementById('profileEmail').value = user.email;
        document.getElementById('profileRole').value = user.role;
    }
}

async function changePassword() {
    const current = document.getElementById('currentPassword').value;
    const newPass = document.getElementById('newPassword').value;
    const confirm = document.getElementById('confirmPassword').value;
    const errorEl = document.getElementById('passwordError');
    const successEl = document.getElementById('passwordSuccess');

    errorEl.textContent = '';
    successEl.textContent = '';

    if (!current || !newPass || !confirm) {
        errorEl.textContent = 'All fields are required';
        return;
    }

    if (newPass !== confirm) {
        errorEl.textContent = 'Passwords do not match';
        return;
    }

    if (newPass.length < 6) {
        errorEl.textContent = 'Password must be at least 6 characters';
        return;
    }

    const data = await apiCall('/change-password', 'POST', {
        current_password: current,
        new_password: newPass
    });

    if (data.success) {
        successEl.textContent = 'Password changed successfully!';
        document.getElementById('currentPassword').value = '';
        document.getElementById('newPassword').value = '';
        document.getElementById('confirmPassword').value = '';
    } else {
        errorEl.textContent = data.message || 'Failed to change password';
    }
}
