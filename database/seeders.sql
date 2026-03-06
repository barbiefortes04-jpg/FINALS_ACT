-- Student Research Management System - Database Seeders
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
-- Add your users here

-- ============================================
-- SEED PROJECTS
-- ============================================
-- Add your projects here

-- ============================================
-- SEED SUBMISSIONS
-- ============================================
-- Add your submissions here

-- ============================================
-- SEED COMMENTS
-- ============================================
-- Add your comments here

-- ============================================
-- SEED ACTIVITY LOGS (Audit Trail)
-- ============================================
-- Add your activity logs here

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
