-- Migration: Add Admin Support to Existing Database
-- Run this on your existing database to add admin functionality
-- DO NOT run this if you're using schema_real.sql (it already includes these changes)

-- 1. Add 'admin' to user_type enum
ALTER TABLE users 
MODIFY COLUMN user_type ENUM('applicant', 'employer', 'admin') NOT NULL;

-- 2. Add 'dismissed' to application status enum
ALTER TABLE applications 
MODIFY COLUMN status ENUM('pending', 'reviewed', 'shortlisted', 'interview', 'rejected', 'accepted', 'withdrawn', 'dismissed') DEFAULT 'pending';

-- 3. Create default admin user (if not exists)
-- Password: admin123 (CHANGE THIS IN PRODUCTION!)
INSERT IGNORE INTO users (email, password, user_type, is_active, profile_completed) VALUES
('admin@jobfinder.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin', 1, 1);

-- Verify changes
SELECT '✅ Admin support migration completed!' AS Status;
SELECT 'User Types:' AS Info;
SHOW COLUMNS FROM users LIKE 'user_type';
SELECT 'Application Statuses:' AS Info;
SHOW COLUMNS FROM applications LIKE 'status';
SELECT 'Admin User:' AS Info;
SELECT id, email, user_type FROM users WHERE user_type = 'admin';

-- ========================================
-- REQUIRED: Add to config/config.php
-- ========================================
-- 
-- Copy this function to config/config.php after the requireEmployer() function:
-- 
-- function requireAdmin() {
--     requireLogin();
--     if (getUserType() !== 'admin') {
--         redirect('index.php');
--     }
-- }
--
-- ========================================
-- DEFAULT ADMIN CREDENTIALS:
-- Email: admin@jobfinder.com
-- Password: admin123
-- ========================================
