import express from 'express';
import cors from 'cors';
import bodyParser from 'body-parser';
import jwt from 'jsonwebtoken';

const app = express();
const PORT = 8000;
const JWT_SECRET = 'your-secret-key-change-in-production';

// Middleware
app.use(cors({
  origin: ['http://localhost:3000', 'http://localhost:3001'],
  credentials: true,
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));
app.use(bodyParser.json());

// Mock database
const users = [
  {
    id: 1,
    name: 'Juan dela Cruz',
    email: 'student1@example.com',
    password: 'password',
    role: 'student'
  },
  {
    id: 2,
    name: 'Dr. Maria Smith',
    email: 'teacher1@example.com',
    password: 'password',
    role: 'teacher'
  },
  {
    id: 3,
    name: 'Admin User',
    email: 'admin@example.com',
    password: 'password',
    role: 'admin'
  }
];

const projects = [
  {
    id: 1,
    title: 'AI Ethics Research',
    description: 'Exploring ethical implications of AI in healthcare',
    research_field: 'Artificial Intelligence',
    student_id: 1,
    teacher_id: 2,
    status: 'in_progress',
    grade: null,
    start_date: '2025-09-01',
    submission_deadline: '2025-12-01',
    created_at: '2025-09-01T00:00:00Z',
    updated_at: '2025-09-01T00:00:00Z'
  }
];

const submissions = [
  {
    id: 1,
    project_id: 1,
    file_name: 'proposal.pdf',
    file_size: 1024000,
    submission_type: 'proposal',
    version: 1,
    status: 'approved',
    notes: 'Initial proposal submission',
    created_at: '2025-09-15T00:00:00Z'
  }
];

const comments = [
  {
    id: 1,
    project_id: 1,
    user_id: 2,
    content: 'Great proposal! Please add more references.',
    comment_type: 'feedback',
    created_at: '2025-09-20T00:00:00Z',
    user: {
      id: 2,
      name: 'Dr. Maria Smith',
      email: 'teacher1@example.com',
      role: 'teacher'
    }
  }
];

// Audit logs for DPA 2012 compliance
const auditLogs = [];

// Contact messages
const contactMessages = [];

// Helper function to log audit action
function logAuditAction(user_id, action, description, resource_type, resource_id) {
  const logEntry = {
    id: auditLogs.length + 1,
    user_id,
    action,
    description,
    resource_type,
    resource_id,
    timestamp: new Date().toISOString(),
    ip_address: '0.0.0.0'
  };
  auditLogs.push(logEntry);
  return logEntry;
}

// Helper function to find user
function findUser(email) {
  return users.find(u => u.email === email);
}

// Helper function to generate token
function generateToken(user) {
  return jwt.sign(
    { id: user.id, email: user.email, role: user.role },
    JWT_SECRET,
    { expiresIn: '24h' }
  );
}

// Middleware to verify token
function verifyToken(req, res, next) {
  const token = req.headers.authorization?.split(' ')[1];
  
  if (!token) {
    return res.status(401).json({
      success: false,
      message: 'No token provided'
    });
  }

  try {
    req.user = jwt.verify(token, JWT_SECRET);
    next();
  } catch (error) {
    return res.status(401).json({
      success: false,
      message: 'Invalid token'
    });
  }
}

// Routes

// Register
app.post('/api/register', (req, res) => {
  const { name, email, password, role } = req.body;

  if (!name || !email || !password || !role) {
    return res.status(400).json({
      success: false,
      message: 'All fields are required'
    });
  }

  if (findUser(email)) {
    return res.status(400).json({
      success: false,
      message: 'Email already exists'
    });
  }

  const newUser = {
    id: users.length + 1,
    name,
    email,
    password,
    role
  };

  users.push(newUser);

  res.status(201).json({
    success: true,
    message: 'User registered successfully',
    data: {
      id: newUser.id,
      name: newUser.name,
      email: newUser.email,
      role: newUser.role
    }
  });
});

// Login
app.post('/api/login', (req, res) => {
  const { email, password } = req.body;

  if (!email || !password) {
    return res.status(400).json({
      success: false,
      message: 'Email and password are required'
    });
  }

  const user = findUser(email);

  if (!user || user.password !== password) {
    return res.status(401).json({
      success: false,
      message: 'Invalid email or password'
    });
  }

  const token = generateToken(user);

  res.json({
    success: true,
    message: 'Login successful',
    data: {
      token,
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        role: user.role
      }
    }
  });
});

// Get user
app.get('/api/user', verifyToken, (req, res) => {
  const user = users.find(u => u.id === req.user.id);

  if (!user) {
    return res.status(404).json({
      success: false,
      message: 'User not found'
    });
  }

  res.json({
    success: true,
    data: {
      id: user.id,
      name: user.name,
      email: user.email,
      role: user.role,
      created_at: '2025-09-01T00:00:00Z',
      updated_at: '2025-09-01T00:00:00Z'
    }
  });
});

// Update profile
app.put('/api/profile', verifyToken, (req, res) => {
  const { name, bio, phone } = req.body;
  const user = users.find(u => u.id === req.user.id);

  if (!user) {
    return res.status(404).json({
      success: false,
      message: 'User not found'
    });
  }

  if (name) user.name = name;

  res.json({
    success: true,
    message: 'Profile updated',
    data: user
  });
});

// Change password
app.post('/api/change-password', verifyToken, (req, res) => {
  const { current_password, new_password } = req.body;
  const user = users.find(u => u.id === req.user.id);

  if (!user) {
    return res.status(404).json({
      success: false,
      message: 'User not found'
    });
  }

  if (user.password !== current_password) {
    return res.status(400).json({
      success: false,
      message: 'Current password is incorrect'
    });
  }

  user.password = new_password;

  res.json({
    success: true,
    message: 'Password changed successfully'
  });
});

// Get projects
app.get('/api/projects', verifyToken, (req, res) => {
  let userProjects = projects;

  if (req.user.role === 'student') {
    userProjects = projects.filter(p => p.student_id === req.user.id);
  } else if (req.user.role === 'teacher') {
    userProjects = projects.filter(p => p.teacher_id === req.user.id);
  }

  const enrichedProjects = userProjects.map(p => ({
    ...p,
    student: users.find(u => u.id === p.student_id),
    teacher: users.find(u => u.id === p.teacher_id),
    submissions: submissions.filter(s => s.project_id === p.id),
    comments: comments.filter(c => c.project_id === p.id)
  }));

  res.json({
    success: true,
    data: {
      data: enrichedProjects
    }
  });
});

// Get single project
app.get('/api/projects/:id', verifyToken, (req, res) => {
  const project = projects.find(p => p.id === parseInt(req.params.id));

  if (!project) {
    return res.status(404).json({
      success: false,
      message: 'Project not found'
    });
  }

  const enrichedProject = {
    ...project,
    student: users.find(u => u.id === project.student_id),
    teacher: users.find(u => u.id === project.teacher_id),
    submissions: submissions.filter(s => s.project_id === project.id),
    comments: comments.filter(c => c.project_id === project.id)
  };

  res.json({
    success: true,
    data: enrichedProject
  });
});

// Create project
app.post('/api/projects', verifyToken, (req, res) => {
  const { title, description, research_field } = req.body;

  const newProject = {
    id: projects.length + 1,
    title,
    description,
    research_field,
    student_id: req.user.id,
    teacher_id: null,
    status: 'draft',
    grade: null,
    start_date: new Date().toISOString().split('T')[0],
    submission_deadline: null,
    created_at: new Date().toISOString(),
    updated_at: new Date().toISOString()
  };

  projects.push(newProject);

  // Log audit action
  logAuditAction(req.user.id, 'project_created', `New project created: ${title}`, 'project', newProject.id);

  res.status(201).json({
    success: true,
    message: 'Project created',
    data: newProject
  });
});

// Upload submission
app.post('/api/projects/:projectId/submissions', verifyToken, (req, res) => {
  const { submission_type, notes } = req.body;
  const projectId = parseInt(req.params.projectId);

  const project = projects.find(p => p.id === projectId);
  if (!project) {
    return res.status(404).json({
      success: false,
      message: 'Project not found'
    });
  }

  const projectSubmissions = submissions.filter(s => s.project_id === projectId);
  const nextVersion = projectSubmissions.length + 1;

  const newSubmission = {
    id: submissions.length + 1,
    project_id: projectId,
    file_name: `${submission_type}_v${nextVersion}.pdf`,
    file_size: 1024000,
    submission_type,
    version: nextVersion,
    status: 'pending',
    notes,
    created_at: new Date().toISOString()
  };

  submissions.push(newSubmission);

  // Log audit action
  logAuditAction(req.user.id, 'submission_created', `New submission for project ${projectId}: v${nextVersion}`, 'submission', newSubmission.id);

  res.status(201).json({
    success: true,
    message: 'Submission uploaded',
    data: newSubmission
  });
});

// Add comment
app.post('/api/projects/:projectId/comments', verifyToken, (req, res) => {
  const { content, comment_type } = req.body;
  const projectId = parseInt(req.params.projectId);

  const project = projects.find(p => p.id === projectId);
  if (!project) {
    return res.status(404).json({
      success: false,
      message: 'Project not found'
    });
  }

  const user = users.find(u => u.id === req.user.id);
  const newComment = {
    id: comments.length + 1,
    project_id: projectId,
    user_id: req.user.id,
    content,
    comment_type: comment_type || 'general',
    created_at: new Date().toISOString(),
    user: {
      id: user.id,
      name: user.name,
      email: user.email,
      role: user.role
    }
  };

  comments.push(newComment);

  res.status(201).json({
    success: true,
    message: 'Comment added',
    data: newComment
  });
});

// Update project status
app.post('/api/projects/:id/status', verifyToken, (req, res) => {
  const { status, notes } = req.body;
  const project = projects.find(p => p.id === parseInt(req.params.id));

  if (!project) {
    return res.status(404).json({
      success: false,
      message: 'Project not found'
    });
  }

  const oldStatus = project.status;
  project.status = status;
  if (req.body.grade) project.grade = req.body.grade;
  project.updated_at = new Date().toISOString();

  // Log audit action
  logAuditAction(req.user.id, `project_${status}`, `Project status updated: ${oldStatus} -> ${status}`, 'project', project.id);

  res.json({
    success: true,
    message: 'Project status updated',
    data: project
  });
});

// Admin middleware
function verifyAdmin(req, res, next) {
  verifyToken(req, res, () => {
    const user = users.find(u => u.id === req.user.id);
    if (!user || user.role !== 'admin') {
      return res.status(403).json({
        success: false,
        message: 'Admin access required'
      });
    }
    next();
  });
}

// Admin routes - Get all users
app.get('/api/users', verifyAdmin, (req, res) => {
  const userList = users.map(u => ({
    id: u.id,
    name: u.name,
    email: u.email,
    role: u.role,
    status: 'active'
  }));

  res.json({
    success: true,
    data: userList
  });
});

// Admin - Create user
app.post('/api/users', verifyAdmin, (req, res) => {
  const { name, email, password, role } = req.body;

  if (!name || !email || !password || !role) {
    return res.status(400).json({
      success: false,
      message: 'All fields are required'
    });
  }

  if (findUser(email)) {
    return res.status(400).json({
      success: false,
      message: 'Email already exists'
    });
  }

  const newUser = {
    id: Math.max(...users.map(u => u.id), 0) + 1,
    name,
    email,
    password,
    role
  };

  users.push(newUser);

  // Log audit action
  logAuditAction(req.user.id, 'user_created', `New user created: ${name} (${role})`, 'user', newUser.id);

  res.status(201).json({
    success: true,
    message: 'User created successfully',
    data: {
      id: newUser.id,
      name: newUser.name,
      email: newUser.email,
      role: newUser.role
    }
  });
});

// Admin - Update user
app.put('/api/users/:id', verifyAdmin, (req, res) => {
  const { name, email, role } = req.body;
  const user = users.find(u => u.id === parseInt(req.params.id));

  if (!user) {
    return res.status(404).json({
      success: false,
      message: 'User not found'
    });
  }

  if (name) user.name = name;
  if (role) user.role = role;

  // Log audit action
  logAuditAction(req.user.id, 'user_updated', `User updated: ${user.name} (${user.role})`, 'user', user.id);

  res.json({
    success: true,
    message: 'User updated',
    data: {
      id: user.id,
      name: user.name,
      email: user.email,
      role: user.role
    }
  });
});

// Admin - Delete user
app.delete('/api/users/:id', verifyAdmin, (req, res) => {
  const userIndex = users.findIndex(u => u.id === parseInt(req.params.id));

  if (userIndex === -1) {
    return res.status(404).json({
      success: false,
      message: 'User not found'
    });
  }

  const deletedUser = users.splice(userIndex, 1)[0];

  // Log audit action
  logAuditAction(req.user.id, 'user_deleted', `User deleted: ${deletedUser.name}`, 'user', deletedUser.id);

  res.json({
    success: true,
    message: 'User deleted',
    data: { id: deletedUser.id }
  });
});

// Admin - Assign teacher to project
app.post('/api/projects/:projectId/assign-teacher', verifyAdmin, (req, res) => {
  const { teacher_id } = req.body;
  const projectId = parseInt(req.params.projectId);

  const project = projects.find(p => p.id === projectId);

  if (!project) {
    return res.status(404).json({
      success: false,
      message: 'Project not found'
    });
  }

  if (teacher_id) {
    const teacher = users.find(u => u.id === teacher_id && u.role === 'teacher');
    if (!teacher) {
      return res.status(400).json({
        success: false,
        message: 'Teacher not found'
      });
    }
    project.teacher_id = teacher_id;
    logAuditAction(req.user.id, 'project_assigned', `Teacher ${teacher.name} assigned to project ${projectId}`, 'project', projectId);
  } else {
    project.mentor_id = null;
    logAuditAction(req.user.id, 'project_assigned', `Mentor removed from project ${projectId}`, 'project', projectId);
  }

  res.json({
    success: true,
    message: 'Mentor assigned',
    data: project
  });
});

// Admin - Export student progress
app.get('/api/admin/export/student-progress', verifyAdmin, (req, res) => {
  const data = users
    .filter(u => u.role === 'student')
    .map(student => ({
      name: student.name,
      email: student.email,
      projects: projects.filter(p => p.student_id === student.id).length,
      completed: projects.filter(p => p.student_id === student.id && p.status === 'completed').length
    }));

  res.json({
    success: true,
    data,
    message: 'Export generated - in real implementation, this would return Excel file'
  });
});

// Admin - Export completed projects
app.get('/api/admin/export/completed-projects', verifyAdmin, (req, res) => {
  const data = projects
    .filter(p => p.status === 'completed')
    .map(p => ({
      title: p.title,
      student: users.find(u => u.id === p.student_id)?.name,
      mentor: users.find(u => u.id === p.mentor_id)?.name,
      grade: p.grade,
      completion_date: new Date().toISOString()
    }));

  res.json({
    success: true,
    data,
    message: 'Export generated - in real implementation, this would return Excel file'
  });
});

// Admin - Export mentor summary
app.get('/api/admin/export/mentor-summary', verifyAdmin, (req, res) => {
  const data = users
    .filter(u => u.role === 'teacher')
    .map(mentor => ({
      name: mentor.name,
      email: mentor.email,
      students_assigned: projects.filter(p => p.mentor_id === mentor.id).length,
      completed_projects: projects.filter(p => p.mentor_id === mentor.id && p.status === 'completed').length
    }));

  res.json({
    success: true,
    data,
    message: 'Export generated - in real implementation, this would return Excel file'
  });
});

// Phase 4: Contact Form API
app.post('/api/contact', (req, res) => {
  const { contact_type, subject, priority, category, message, email, phone, want_followup } = req.body;

  // Validate required fields
  if (!contact_type || !subject || !message || !email) {
    return res.status(400).json({
      success: false,
      message: 'Missing required fields'
    });
  }

  const contactSubmission = {
    id: `contact_${Date.now()}`,
    contact_type,
    subject,
    priority: priority || 'normal',
    category: category || 'general',
    message,
    email,
    phone: phone || null,
    want_followup: want_followup || false,
    status: 'pending',
    created_at: new Date().toISOString(),
    responded_at: null
  };

  contactMessages.push(contactSubmission);

  // Log audit action
  logAuditAction(null, 'contact_submitted', `New contact submission: ${contact_type}`, 'contact', contactSubmission.id);

  res.json({
    success: true,
    message: 'Thank you for contacting us. We will respond to your inquiry within 24 hours.',
    data: contactSubmission
  });
});

// Phase 4: Get Contact Messages (Admin only)
app.get('/api/admin/contact-messages', verifyAdmin, (req, res) => {
  const { status, priority } = req.query;

  let filtered = contactMessages;

  if (status) {
    filtered = filtered.filter(m => m.status === status);
  }

  if (priority) {
    filtered = filtered.filter(m => m.priority === priority);
  }

  res.json({
    success: true,
    data: filtered,
    total: filtered.length
  });
});

// Phase 4: Respond to Contact Message (Admin only)
app.put('/api/admin/contact-messages/:id', verifyAdmin, (req, res) => {
  const { id } = req.params;
  const { status, response } = req.body;

  const message = contactMessages.find(m => m.id === id);
  if (!message) {
    return res.status(404).json({
      success: false,
      message: 'Contact message not found'
    });
  }

  if (status) {
    message.status = status;
  }

  if (response) {
    message.response = response;
    message.responded_at = new Date().toISOString();
  }

  logAuditAction(req.user.id, 'contact_responded', `Responded to contact from ${message.email}`, 'contact', id);

  res.json({
    success: true,
    message: 'Contact message updated',
    data: message
  });
});

// Phase 4: Get Audit Logs (Admin only)
app.get('/api/admin/audit-logs', verifyAdmin, (req, res) => {
  const { action, user_id, resource_type, limit = 100 } = req.query;

  let filtered = auditLogs;

  if (action) {
    filtered = filtered.filter(log => log.action === action);
  }

  if (user_id) {
    filtered = filtered.filter(log => log.user_id === user_id);
  }

  if (resource_type) {
    filtered = filtered.filter(log => log.resource_type === resource_type);
  }

  // Sort by most recent first
  filtered = filtered.sort((a, b) => new Date(b.timestamp) - new Date(a.timestamp));

  // Limit results
  filtered = filtered.slice(0, parseInt(limit));

  res.json({
    success: true,
    data: filtered,
    total: auditLogs.length,
    filtered_count: filtered.length
  });
});

// Phase 4: Export Audit Logs (Admin only)
app.get('/api/admin/audit-logs/export', verifyAdmin, (req, res) => {
  const csv = auditLogs
    .sort((a, b) => new Date(b.timestamp) - new Date(a.timestamp))
    .map(log => [
      log.id,
      log.timestamp,
      log.action,
      log.user_id || 'system',
      log.resource_type,
      log.resource_id,
      log.description
    ])
    .join('\n');

  res.set('Content-Type', 'text/csv');
  res.set('Content-Disposition', 'attachment; filename="audit-logs.csv"');
  res.send(['id,timestamp,action,user_id,resource_type,resource_id,description', csv].join('\n'));
});

// Get Success Papers Repository (All authenticated users)
app.get('/api/success-papers', verifyToken, (req, res) => {
  // Sample successful research papers data
  const successPapers = [
    {
      id: 1,
      title: 'Machine Learning Applications in Student Performance Prediction',
      studentName: 'Maria Santos',
      mentorName: 'Dr. Juan Dela Cruz',
      department: 'School of SITE',
      researchFocus: 'Artificial Intelligence',
      academicYear: 2026,
      status: 'final_approved',
      abstract: 'This paper presents a comprehensive study of machine learning algorithms applied to predict student academic performance. The research implements various supervised learning models and evaluates their effectiveness.',
      keywords: ['Machine Learning', 'Education', 'Prediction', 'Neural Networks', 'Data Mining'],
      completionDate: '2026-01-15',
      approvalDate: '2026-01-18',
      score: '95/100',
      fileName: 'ML_Student_Performance_MSantos.pdf',
      fileSize: '4.2 MB',
      downloadUrl: '/downloads/papers/ml-student-performance.pdf'
    },
    {
      id: 2,
      title: 'Cloud Computing Architecture for Academic Institutions',
      studentName: 'John Reyes',
      mentorName: 'Dr. Maria Garcia',
      department: 'School of SITE',
      researchFocus: 'Cloud Computing',
      academicYear: 2025,
      status: 'final_approved',
      abstract: 'An innovative approach to designing scalable cloud infrastructure specifically tailored for educational institutions, focusing on cost optimization and security.',
      keywords: ['Cloud Computing', 'AWS', 'Infrastructure', 'Security', 'Education'],
      completionDate: '2025-12-10',
      approvalDate: '2025-12-15',
      score: '92/100',
      fileName: 'Cloud_Architecture_JReyes.pdf',
      fileSize: '3.8 MB',
      downloadUrl: '/downloads/papers/cloud-architecture.pdf'
    },
    {
      id: 3,
      title: 'Blockchain Technology in Supply Chain Management',
      studentName: 'Ana Lim',
      mentorName: 'Dr. Roberto Tan',
      department: 'Engineering',
      researchFocus: 'Blockchain',
      academicYear: 2025,
      status: 'final_approved',
      abstract: 'This research explores the application of blockchain technology to improve transparency and efficiency in supply chain operations.',
      keywords: ['Blockchain', 'Supply Chain', 'Distributed Systems', 'Cryptocurrency'],
      completionDate: '2025-11-20',
      approvalDate: '2025-11-25',
      score: '90/100',
      fileName: 'Blockchain_Supply_Chain_ALim.pdf',
      fileSize: '5.1 MB',
      downloadUrl: '/downloads/papers/blockchain-supply-chain.pdf'
    }
  ];

  res.json({
    success: true,
    data: successPapers,
    total: successPapers.length
  });
});

// Logout
app.post('/api/logout', verifyToken, (req, res) => {
  res.json({
    success: true,
    message: 'Logout successful'
  });
});

// Start server
app.listen(PORT, () => {
  console.log(`Running API Server on http://localhost:${PORT}`);
});
