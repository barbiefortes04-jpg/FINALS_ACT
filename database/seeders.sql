-- Student Research Management System - Database Seeders
-- Demo data for testing and demonstration
-- Date: January 17, 2026

USE research_management;

-- Clear existing data (for re-seeding)
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE comments;
TRUNCATE TABLE submissions;
TRUNCATE TABLE projects;
TRUNCATE TABLE activity_logs;
TRUNCATE TABLE users;
SET FOREIGN_KEY_CHECKS = 1;

-- ============================================
-- SEED USERS
-- ============================================
-- Password for all users: 'password' (hashed with bcrypt)
-- In production, use proper password hashing

INSERT INTO users (id, name, email, password, role, student_id, department, phone, status, created_at, updated_at, last_login_at) VALUES
-- Admin User
(1, 'Admin User', 'admin@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin', NULL, 'Administration', '+63-912-345-6789', 'active', '2025-08-01 08:00:00', '2025-08-01 08:00:00', '2026-01-17 10:30:00'),

-- Teachers
(2, 'Dr. Maria Smith', 'teacher1@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'teacher', NULL, 'Computer Science', '+63-912-345-6780', 'active', '2025-08-01 09:00:00', '2025-08-01 09:00:00', '2026-01-16 14:20:00'),
(3, 'Prof. John Reyes', 'teacher2@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'teacher', NULL, 'Information Technology', '+63-912-345-6781', 'active', '2025-08-01 09:00:00', '2025-08-01 09:00:00', '2026-01-15 16:45:00'),

-- Students
(4, 'Juan dela Cruz', 'student1@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'student', '2021-12345', 'Computer Science', '+63-912-345-6782', 'active', '2025-09-01 10:00:00', '2025-09-01 10:00:00', '2026-01-17 09:15:00'),
(5, 'Maria Santos', 'student2@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'student', '2021-12346', 'Information Technology', '+63-912-345-6783', 'active', '2025-09-01 10:00:00', '2025-09-01 10:00:00', '2026-01-17 08:45:00'),
(6, 'Jose Reyes', 'student3@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'student', '2021-12347', 'Computer Science', '+63-912-345-6784', 'active', '2025-09-01 10:00:00', '2025-09-01 10:00:00', '2026-01-16 15:30:00'),
(7, 'Ana Garcia', 'student4@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'student', '2021-12348', 'Computer Science', '+63-912-345-6785', 'active', '2025-09-01 10:00:00', '2025-09-01 10:00:00', '2026-01-15 11:20:00'),
(8, 'Pedro Mendoza', 'student5@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'student', '2021-12349', 'Information Technology', '+63-912-345-6786', 'active', '2025-09-01 10:00:00', '2025-09-01 10:00:00', '2026-01-14 13:50:00');

-- ============================================
-- SEED PROJECTS
-- ============================================
INSERT INTO projects (id, title, description, student_id, teacher_id, status, grade, research_field, start_date, submission_deadline, created_at, updated_at) VALUES
-- Project 1: In Progress
(1, 'AI Ethics in Healthcare Systems', 'Exploring ethical implications and frameworks for implementing artificial intelligence in healthcare decision-making processes', 4, 2, 'in_progress', NULL, 'Artificial Intelligence', '2025-09-01', '2026-02-15', '2025-09-01 11:00:00', '2026-01-10 14:30:00'),

-- Project 2: Proposal Approved
(2, 'Cloud Computing Security Architecture', 'Analysis of security vulnerabilities and best practices in cloud computing infrastructure for enterprise applications', 5, 2, 'proposal_approved', NULL, 'Cloud Computing', '2025-09-15', '2026-03-01', '2025-09-15 10:00:00', '2025-11-20 09:15:00'),

-- Project 3: Pending Review
(3, 'Blockchain Technology in Supply Chain Management', 'Implementation study of blockchain technology for improving transparency and traceability in supply chain operations', 6, 3, 'pending_review', NULL, 'Blockchain', '2025-10-01', '2026-03-15', '2025-10-01 14:00:00', '2026-01-05 16:45:00'),

-- Project 4: Draft (No Mentor Assigned)
(4, 'Machine Learning for Predictive Maintenance', 'Development of predictive maintenance models using machine learning algorithms for industrial equipment', 7, NULL, 'draft', NULL, 'Machine Learning', '2025-10-15', NULL, '2025-10-15 09:30:00', '2025-10-15 09:30:00'),

-- Project 5: Completed
(5, 'Cybersecurity Threat Detection using Deep Learning', 'Research on implementing deep learning models for real-time cybersecurity threat detection and prevention', 8, 3, 'completed', 95.00, 'Cybersecurity', '2025-08-01', '2025-12-15', '2025-08-01 08:00:00', '2025-12-20 11:00:00');

-- ============================================
-- SEED SUBMISSIONS
-- ============================================
INSERT INTO submissions (id, project_id, submitted_by, file_name, file_path, file_size, submission_type, version, status, notes, feedback, created_at, updated_at) VALUES
-- Submissions for Project 1 (AI Ethics)
(1, 1, 4, 'ai_ethics_proposal.pdf', '/uploads/projects/1/ai_ethics_proposal_v1.pdf', 1024000, 'proposal', 1, 'approved', 'Initial project proposal with research objectives', 'Well-structured proposal. Please expand on methodology section.', '2025-09-15 14:00:00', '2025-09-20 10:30:00'),
(2, 1, 4, 'chapter1_introduction.docx', '/uploads/projects/1/chapter1_v1.docx', 512000, 'chapter_1', 1, 'reviewed', 'Chapter 1: Introduction and Background', 'Good introduction. Add more recent literature references.', '2025-10-20 16:00:00', '2025-10-25 11:15:00'),
(3, 1, 4, 'chapter1_introduction_revised.docx', '/uploads/projects/1/chapter1_v2.docx', 528000, 'chapter_1', 2, 'approved', 'Revised Chapter 1 with additional references', 'Excellent revision. Approved to proceed.', '2025-11-05 09:00:00', '2025-11-08 14:20:00'),

-- Submissions for Project 2 (Cloud Security)
(4, 2, 5, 'cloud_security_proposal.pdf', '/uploads/projects/2/proposal_v1.pdf', 896000, 'proposal', 1, 'approved', 'Research proposal on cloud security architecture', 'Comprehensive proposal. Approved.', '2025-10-01 10:00:00', '2025-10-10 15:00:00'),
(5, 2, 5, 'literature_review.docx', '/uploads/projects/2/literature_v1.docx', 720000, 'chapter_2', 1, 'pending', 'Chapter 2: Literature Review', NULL, '2025-11-15 13:00:00', '2025-11-15 13:00:00'),

-- Submissions for Project 3 (Blockchain)
(6, 3, 6, 'blockchain_proposal.pdf', '/uploads/projects/3/proposal_v1.pdf', 1150000, 'proposal', 1, 'approved', 'Blockchain implementation proposal', 'Innovative approach. Proceed with implementation.', '2025-10-15 11:00:00', '2025-10-22 09:30:00'),
(7, 3, 6, 'methodology_chapter.docx', '/uploads/projects/3/methodology_v1.docx', 640000, 'chapter_3', 1, 'reviewed', 'Chapter 3: Research Methodology', 'Methodology needs more detail on data collection.', '2025-11-20 14:00:00', '2025-11-25 16:45:00'),
(8, 3, 6, 'draft_manuscript.docx', '/uploads/projects/3/draft_full.docx', 2100000, 'draft', 1, 'pending', 'Complete draft manuscript for review', NULL, '2026-01-05 10:00:00', '2026-01-05 10:00:00'),

-- Submissions for Project 5 (Completed)
(9, 5, 8, 'cybersecurity_proposal.pdf', '/uploads/projects/5/proposal_v1.pdf', 980000, 'proposal', 1, 'approved', 'Initial proposal', 'Excellent proposal.', '2025-08-15 09:00:00', '2025-08-20 10:00:00'),
(10, 5, 8, 'final_paper.pdf', '/uploads/projects/5/final_v1.pdf', 3200000, 'final_paper', 1, 'approved', 'Final research paper', 'Outstanding work. Grade: 95/100', '2025-12-10 15:00:00', '2025-12-15 11:00:00');

-- ============================================
-- SEED COMMENTS
-- ============================================
INSERT INTO comments (id, project_id, user_id, comment_type, content, created_at, updated_at) VALUES
-- Comments for Project 1 (AI Ethics)
(1, 1, 2, 'feedback', 'Your proposal shows strong understanding of AI ethics. Please expand on the methodology section, specifically how you plan to collect and analyze case studies.', '2025-09-20 10:30:00', '2025-09-20 10:30:00'),
(2, 1, 4, 'general', 'Thank you for the feedback! I will work on expanding the methodology section and submit the revised version by next week.', '2025-09-20 14:00:00', '2025-09-20 14:00:00'),
(3, 1, 2, 'feedback', 'Good progress on Chapter 1. Consider adding more recent literature from 2024-2025. The introduction is well-written and clearly outlines the problem.', '2025-10-25 11:15:00', '2025-10-25 11:15:00'),
(4, 1, 2, 'approval', 'Excellent revision of Chapter 1! The additional references strengthen your literature review significantly. You may proceed to Chapter 2.', '2025-11-08 14:20:00', '2025-11-08 14:20:00'),

-- Comments for Project 2 (Cloud Security)
(5, 2, 2, 'approval', 'Comprehensive and well-researched proposal. Your security framework approach is sound. Approved to proceed with implementation.', '2025-10-10 15:00:00', '2025-10-10 15:00:00'),
(6, 2, 5, 'question', 'For the literature review, should I focus more on recent vulnerabilities discovered in 2024-2025, or should I provide a comprehensive historical overview?', '2025-11-16 09:00:00', '2025-11-16 09:00:00'),
(7, 2, 2, 'feedback', 'Focus on recent vulnerabilities but provide context with historical overview. Aim for 60% recent (2023-2025) and 40% foundational literature.', '2025-11-16 14:30:00', '2025-11-16 14:30:00'),

-- Comments for Project 3 (Blockchain)
(8, 3, 3, 'feedback', 'Innovative approach to applying blockchain in supply chain. Your proposal demonstrates strong technical understanding. Proceed with the implementation phase.', '2025-10-22 09:30:00', '2025-10-22 09:30:00'),
(9, 3, 3, 'revision_request', 'The methodology chapter needs more detail on your data collection process. Specifically: 1) Sample size, 2) Data sources, 3) Analysis techniques. Please revise and resubmit.', '2025-11-25 16:45:00', '2025-11-25 16:45:00'),
(10, 3, 6, 'general', 'I have completed the draft manuscript incorporating all previous feedback. Ready for your review when you have time.', '2026-01-05 10:15:00', '2026-01-05 10:15:00'),

-- Comments for Project 5 (Completed)
(11, 5, 3, 'approval', 'Excellent proposal with clear objectives and well-defined methodology. Approved.', '2025-08-20 10:00:00', '2025-08-20 10:00:00'),
(12, 5, 3, 'approval', 'Outstanding final paper! Your implementation of deep learning for threat detection is impressive. The results section is particularly strong. Grade: 95/100. Congratulations!', '2025-12-15 11:00:00', '2025-12-15 11:00:00'),
(13, 5, 8, 'general', 'Thank you so much for your guidance throughout this research project! Your feedback was invaluable.', '2025-12-15 14:00:00', '2025-12-15 14:00:00');

-- ============================================
-- SEED ACTIVITY LOGS (Audit Trail)
-- ============================================
INSERT INTO activity_logs (id, user_id, action, description, resource_type, resource_id, created_at) VALUES
(1, 1, 'user_login', 'Admin logged in', 'user', 1, '2026-01-17 10:30:00'),
(2, 2, 'user_login', 'Teacher logged in', 'user', 2, '2026-01-16 14:20:00'),
(3, 4, 'project_created', 'Created project: AI Ethics in Healthcare Systems', 'project', 1, '2025-09-01 11:00:00'),
(4, 4, 'submission_uploaded', 'Uploaded proposal v1', 'submission', 1, '2025-09-15 14:00:00'),
(5, 2, 'submission_reviewed', 'Reviewed and approved proposal', 'submission', 1, '2025-09-20 10:30:00'),
(6, 2, 'comment_added', 'Added feedback comment', 'comment', 1, '2025-09-20 10:30:00'),
(7, 5, 'project_created', 'Created project: Cloud Computing Security Architecture', 'project', 2, '2025-09-15 10:00:00'),
(8, 1, 'mentor_assigned', 'Assigned Dr. Maria Smith to Cloud Security project', 'project', 2, '2025-09-16 09:00:00'),
(9, 6, 'submission_uploaded', 'Uploaded draft manuscript', 'submission', 8, '2026-01-05 10:00:00'),
(10, 8, 'submission_uploaded', 'Uploaded final paper', 'submission', 10, '2025-12-10 15:00:00'),
(11, 3, 'submission_reviewed', 'Approved final paper with grade 95', 'submission', 10, '2025-12-15 11:00:00'),
(12, 1, 'project_archived', 'Archived completed project', 'project', 5, '2025-12-20 11:00:00');

-- ============================================
-- Verification Queries
-- ============================================
-- Uncomment to verify seeded data:

-- SELECT COUNT(*) as total_users, 
--        SUM(CASE WHEN role='admin' THEN 1 ELSE 0 END) as admins,
--        SUM(CASE WHEN role='teacher' THEN 1 ELSE 0 END) as teachers,
--        SUM(CASE WHEN role='student' THEN 1 ELSE 0 END) as students
-- FROM users;

-- SELECT COUNT(*) as total_projects,
--        SUM(CASE WHEN status='completed' THEN 1 ELSE 0 END) as completed,
--        SUM(CASE WHEN status='in_progress' THEN 1 ELSE 0 END) as in_progress
-- FROM projects;

-- SELECT COUNT(*) as total_submissions FROM submissions;
-- SELECT COUNT(*) as total_comments FROM comments;
-- SELECT COUNT(*) as total_logs FROM activity_logs;

COMMIT;
