-- JobFinder Database Schema - FINAL VERSION
-- This is the complete schema matching the actual running system
-- Includes: Admin users, Dismissed status, Notifications, All features

DROP DATABASE IF EXISTS jobfinder;
CREATE DATABASE jobfinder CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE jobfinder;

-- Users table (shared for applicants, employers, and admins)
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    user_type ENUM('applicant', 'employer', 'admin') NOT NULL,
    is_active TINYINT(1) DEFAULT 1,
    profile_completed TINYINT(1) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_user_type (user_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Applicant profiles
CREATE TABLE applicant_profiles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNIQUE NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    location VARCHAR(255),
    bio TEXT,
    experience_level ENUM('entry', 'intermediate', 'senior', 'expert') DEFAULT 'entry',
    expected_salary_min DECIMAL(10,2),
    expected_salary_max DECIMAL(10,2),
    resume_path VARCHAR(255),
    profile_image VARCHAR(255),
    availability ENUM('immediate', 'two_weeks', 'one_month', 'flexible') DEFAULT 'flexible',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_experience (experience_level),
    INDEX idx_location (location)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Employer profiles
CREATE TABLE employer_profiles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNIQUE NOT NULL,
    company_name VARCHAR(255) NOT NULL,
    company_description TEXT,
    company_website VARCHAR(255),
    company_size ENUM('1-10', '11-50', '51-200', '201-500', '501+') DEFAULT '1-10',
    industry VARCHAR(100),
    location VARCHAR(255),
    contact_person VARCHAR(100),
    phone VARCHAR(20),
    logo_path VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_company_name (company_name),
    INDEX idx_industry (industry)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Skills master table
CREATE TABLE skills (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL,
    category VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_name (name),
    INDEX idx_category (category)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Applicant skills (many-to-many relationship)
CREATE TABLE applicant_skills (
    id INT AUTO_INCREMENT PRIMARY KEY,
    applicant_id INT NOT NULL,
    skill_id INT NOT NULL,
    proficiency_level ENUM('beginner', 'intermediate', 'advanced', 'expert') DEFAULT 'intermediate',
    years_of_experience DECIMAL(3,1),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (applicant_id) REFERENCES applicant_profiles(id) ON DELETE CASCADE,
    FOREIGN KEY (skill_id) REFERENCES skills(id) ON DELETE CASCADE,
    UNIQUE KEY unique_applicant_skill (applicant_id, skill_id),
    INDEX idx_applicant (applicant_id),
    INDEX idx_skill (skill_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Job categories
CREATE TABLE categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,
    icon VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Jobs posted by employers
CREATE TABLE jobs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    employer_id INT NOT NULL,
    category_id INT,
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    requirements TEXT,
    responsibilities TEXT,
    experience_level ENUM('entry', 'intermediate', 'senior', 'expert') NOT NULL,
    employment_type ENUM('full-time', 'part-time', 'contract', 'freelance', 'internship') DEFAULT 'full-time',
    location VARCHAR(255),
    remote_option ENUM('on-site', 'remote', 'hybrid') DEFAULT 'on-site',
    salary_min DECIMAL(10,2),
    salary_max DECIMAL(10,2),
    salary_currency VARCHAR(10) DEFAULT 'USD',
    benefits TEXT,
    application_deadline DATE,
    positions_available INT DEFAULT 1,
    status ENUM('draft', 'active', 'closed', 'filled') DEFAULT 'active',
    views_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (employer_id) REFERENCES employer_profiles(id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL,
    INDEX idx_employer (employer_id),
    INDEX idx_category (category_id),
    INDEX idx_status (status),
    INDEX idx_experience (experience_level),
    INDEX idx_location (location),
    INDEX idx_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Job required skills (many-to-many relationship)
CREATE TABLE job_skills (
    id INT AUTO_INCREMENT PRIMARY KEY,
    job_id INT NOT NULL,
    skill_id INT NOT NULL,
    is_required TINYINT(1) DEFAULT 1,
    minimum_proficiency ENUM('beginner', 'intermediate', 'advanced', 'expert') DEFAULT 'intermediate',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (job_id) REFERENCES jobs(id) ON DELETE CASCADE,
    FOREIGN KEY (skill_id) REFERENCES skills(id) ON DELETE CASCADE,
    UNIQUE KEY unique_job_skill (job_id, skill_id),
    INDEX idx_job (job_id),
    INDEX idx_skill (skill_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Job applications (INCLUDES DISMISSED STATUS)
CREATE TABLE applications (
    id INT AUTO_INCREMENT PRIMARY KEY,
    job_id INT NOT NULL,
    applicant_id INT NOT NULL,
    cover_letter TEXT,
    resume_path VARCHAR(255),
    status ENUM('pending', 'reviewed', 'shortlisted', 'interview', 'rejected', 'accepted', 'withdrawn', 'dismissed') DEFAULT 'pending',
    applied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    notes TEXT,
    FOREIGN KEY (job_id) REFERENCES jobs(id) ON DELETE CASCADE,
    FOREIGN KEY (applicant_id) REFERENCES applicant_profiles(id) ON DELETE CASCADE,
    UNIQUE KEY unique_application (job_id, applicant_id),
    INDEX idx_job (job_id),
    INDEX idx_applicant (applicant_id),
    INDEX idx_status (status),
    INDEX idx_applied (applied_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Saved jobs (bookmarks)
CREATE TABLE saved_jobs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    applicant_id INT NOT NULL,
    job_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (applicant_id) REFERENCES applicant_profiles(id) ON DELETE CASCADE,
    FOREIGN KEY (job_id) REFERENCES jobs(id) ON DELETE CASCADE,
    UNIQUE KEY unique_saved_job (applicant_id, job_id),
    INDEX idx_applicant (applicant_id),
    INDEX idx_job (job_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Notifications
CREATE TABLE notifications (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    type VARCHAR(50) NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    link VARCHAR(255),
    is_read TINYINT(1) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user (user_id),
    INDEX idx_read (is_read),
    INDEX idx_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Education records
CREATE TABLE education (
    id INT AUTO_INCREMENT PRIMARY KEY,
    applicant_id INT NOT NULL,
    institution VARCHAR(255) NOT NULL,
    degree VARCHAR(100) NOT NULL,
    field_of_study VARCHAR(100),
    start_date DATE,
    end_date DATE,
    is_current TINYINT(1) DEFAULT 0,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (applicant_id) REFERENCES applicant_profiles(id) ON DELETE CASCADE,
    INDEX idx_applicant (applicant_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Work experience
CREATE TABLE work_experience (
    id INT AUTO_INCREMENT PRIMARY KEY,
    applicant_id INT NOT NULL,
    company_name VARCHAR(255) NOT NULL,
    position VARCHAR(100) NOT NULL,
    location VARCHAR(255),
    start_date DATE,
    end_date DATE,
    is_current TINYINT(1) DEFAULT 0,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (applicant_id) REFERENCES applicant_profiles(id) ON DELETE CASCADE,
    INDEX idx_applicant (applicant_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- INSERT DEFAULT DATA
-- ========================================

-- Insert default categories with icons
INSERT INTO categories (name, description, icon) VALUES
('Technology', 'IT, Software Development, and Technology related jobs', 'laptop-code'),
('Healthcare', 'Medical, Nursing, and Healthcare services', 'heartbeat'),
('Finance', 'Banking, Accounting, and Financial services', 'dollar-sign'),
('Marketing', 'Digital Marketing, Content, and Advertising', 'bullhorn'),
('Sales', 'Sales, Business Development, and Customer Relations', 'chart-line'),
('Education', 'Teaching, Training, and Education services', 'graduation-cap'),
('Engineering', 'Mechanical, Civil, Electrical Engineering', 'cogs'),
('Design', 'Graphic Design, UI/UX, Creative roles', 'palette'),
('Human Resources', 'HR, Recruitment, and Talent Management', 'users'),
('Customer Service', 'Support, Service, and Customer Success', 'headset'),
('Administration', 'Office Administration and Management', 'briefcase'),
('Legal', 'Law, Compliance, and Legal services', 'balance-scale');

-- Insert common skills
INSERT INTO skills (name, category) VALUES
-- Programming Languages
('JavaScript', 'Programming'),
('Python', 'Programming'),
('Java', 'Programming'),
('PHP', 'Programming'),
('C++', 'Programming'),
('C#', 'Programming'),
('Ruby', 'Programming'),
('Go', 'Programming'),
('Swift', 'Programming'),
('Kotlin', 'Programming'),

-- Web Development
('HTML', 'Web Development'),
('CSS', 'Web Development'),
('React', 'Web Development'),
('Vue.js', 'Web Development'),
('Angular', 'Web Development'),
('Node.js', 'Web Development'),
('Laravel', 'Web Development'),
('Django', 'Web Development'),
('Flask', 'Web Development'),
('WordPress', 'Web Development'),

-- Database
('MySQL', 'Database'),
('PostgreSQL', 'Database'),
('MongoDB', 'Database'),
('Oracle', 'Database'),
('SQL Server', 'Database'),
('Redis', 'Database'),

-- Cloud & DevOps
('AWS', 'Cloud'),
('Azure', 'Cloud'),
('Google Cloud', 'Cloud'),
('Docker', 'DevOps'),
('Kubernetes', 'DevOps'),
('Jenkins', 'DevOps'),
('Git', 'DevOps'),

-- Design
('Adobe Photoshop', 'Design'),
('Adobe Illustrator', 'Design'),
('Figma', 'Design'),
('Sketch', 'Design'),
('UI/UX Design', 'Design'),

-- Marketing
('SEO', 'Marketing'),
('Social Media Marketing', 'Marketing'),
('Content Marketing', 'Marketing'),
('Google Analytics', 'Marketing'),
('Email Marketing', 'Marketing'),

-- Business
('Project Management', 'Business'),
('Agile', 'Business'),
('Scrum', 'Business'),
('Communication', 'Business'),
('Leadership', 'Business'),
('Problem Solving', 'Business'),
('Time Management', 'Business'),

-- Data & Analytics
('Data Analysis', 'Data'),
('Machine Learning', 'Data'),
('Data Visualization', 'Data'),
('Excel', 'Data'),
('Power BI', 'Data'),
('Tableau', 'Data');

-- Create default admin user
-- Password: admin123 (Please change this in production!)
INSERT INTO users (email, password, user_type, is_active, profile_completed) VALUES
('admin@jobfinder.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin', 1, 1);

-- ========================================
-- NOTES FOR DEVELOPERS
-- ========================================
-- 
-- APPLICATION STATUS FLOW:
-- pending -> reviewed -> shortlisted -> interview -> accepted/rejected
-- accepted (by employer) -> applicant accepts offer -> withdraws other applications
-- withdrawn: When applicant finds another job
-- dismissed: When employer archives withdrawn/completed applications
--
-- USER TYPES:
-- applicant: Job seekers
-- employer: Companies posting jobs
-- admin: System administrators
--
-- REQUIRED CONFIG.PHP FUNCTION:
-- Add this function to config/config.php:
--
-- function requireAdmin() {
--     requireLogin();
--     if (getUserType() !== 'admin') {
--         redirect('index.php');
--     }
-- }
--
-- DEFAULT CREDENTIALS:
-- Admin: admin@jobfinder.com / admin123
-- Test users: Use password 'test123' for all sample users
--
-- FEATURES IMPLEMENTED:
-- ✅ Smart job matching based on skills
-- ✅ Real-time notifications
-- ✅ Application workflow management
-- ✅ Salary expectation matching
-- ✅ Hired employees management
-- ✅ Employee dismissal for re-application
-- ✅ Offer acceptance system
-- ✅ Multi-offer review capability
-- ✅ Admin panel (basic)
