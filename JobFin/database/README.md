# JobFinder Database Schema Files

## 📁 Files Overview

### **schema_real.sql** ⭐ **RECOMMENDED FOR NEW INSTALLATIONS**
The complete, final database schema that includes ALL features implemented in the system.

**Includes:**
- ✅ Admin user type (`applicant`, `employer`, `admin`)
- ✅ Dismissed application status (for hired employees management)
- ✅ All tables: users, profiles, jobs, applications, skills, notifications, etc.
- ✅ Default admin user (admin@jobfinder.com / admin123)
- ✅ Pre-populated categories with icons
- ✅ Pre-populated skills library
- ✅ All indexes and foreign keys
- ✅ Documentation and notes

**Use this if:**
- 🆕 You're setting up a fresh installation
- 🔄 You're rebuilding the database from scratch
- ✅ You want all features enabled from the start

---

### **schema.sql** (Original)
The original base schema without admin support and dismissed status.

**Missing:**
- ❌ No `admin` user type
- ❌ No `dismissed` application status
- ❌ Older category icons format

**Use this if:**
- You want the base system only
- You'll add features manually later

---

### **add_admin_support.sql** 🔧 **MIGRATION FOR EXISTING DATABASES**
Migration script to upgrade an existing database to support admin features.

**What it does:**
- Adds `admin` to user_type enum
- Adds `dismissed` to application status enum
- Creates default admin user
- Shows verification queries

**Use this if:**
- You already have a running database with data
- You started with `schema.sql`
- You want to keep your existing data

---

### **add_withdrawn_status.sql**
Adds only the `withdrawn` status to applications (older migration).

---

### **create_notifications.sql**
Creates only the notifications table (older migration).

---

### **sample_data.sql**
Sample test data for development and testing.

---

## 🚀 Quick Start Guide

### Option 1: New Installation (Recommended)
```bash
# In phpMyAdmin or MySQL command line:
mysql -u root -p < schema_real.sql
```

Then update your `config/database.php` if needed.

**Default Admin Login:**
- Email: `admin@jobfinder.com`
- Password: `admin123` ⚠️ **Change this immediately!**

---

### Option 2: Upgrade Existing Database
```bash
# If you already have data and want to add admin support:
mysql -u root -p jobfinder < add_admin_support.sql
```

⚠️ **IMPORTANT:** The `requireAdmin()` function has already been added to `config/config.php`

---

## 📊 Database Structure

### Tables Created:
1. **users** - All user accounts (applicant, employer, admin)
2. **applicant_profiles** - Job seeker profiles
3. **employer_profiles** - Company profiles
4. **skills** - Master skills list
5. **applicant_skills** - Skills per applicant
6. **categories** - Job categories
7. **jobs** - Job postings
8. **job_skills** - Required skills per job
9. **applications** - Job applications
10. **saved_jobs** - Bookmarked jobs
11. **notifications** - User notifications
12. **education** - Applicant education history
13. **work_experience** - Applicant work history

---

## 🔒 Important Security Notes

1. **Change Default Admin Password**
   ```sql
   UPDATE users 
   SET password = '$2y$10$YOUR_NEW_HASH_HERE' 
   WHERE email = 'admin@jobfinder.com';
   ```
   Or use PHP:
   ```php
   password_hash('your_new_password', PASSWORD_DEFAULT)
   ```

2. **Review User Permissions**
   - Admin users have full system access
   - Limit admin accounts to trusted personnel only

3. **Database Backups**
   - Always backup before running migrations
   - Test migrations on development first

---

## 🎯 Feature Status

### ✅ Implemented Features:
- Smart job matching (skills-based)
- Real-time notifications
- Application workflow (pending → reviewed → interview → accepted)
- Offer acceptance system
- Multi-offer review capability
- Hired employees management
- Employee dismissal (for re-application)
- Salary expectation matching
- Saved jobs/bookmarks
- Admin panel (basic structure)

### 📝 Application Status Flow:
```
pending → reviewed → shortlisted → interview → accepted/rejected

Special statuses:
- withdrawn: Applicant found another job
- dismissed: Employer archived the application
```

---

## 🆘 Troubleshooting

### "Table already exists" error?
Drop the database first:
```sql
DROP DATABASE IF EXISTS jobfinder;
```

### "Foreign key constraint fails"?
Make sure you're running the complete schema file, not partial statements.

### Admin login not working?
1. Check user_type is 'admin' in users table
2. Verify `requireAdmin()` function exists in `config/config.php` ✅ (Already added!)
3. Test with: admin@jobfinder.com / admin123

### Dismissed status not working?
Make sure you ran either:
- `schema_real.sql` (includes it)
- OR `add_admin_support.sql` (adds it)

---

## 📞 Need Help?

Check the documentation files in the root directory:
- `NOTIFICATION_SYSTEM_GUIDE.txt`
- `COMPLETE_NOTIFICATION_FLOW.txt`
- `SUPER_ADMIN_SYSTEM.txt`

---

**Last Updated:** November 9, 2025  
**Schema Version:** 2.0 (Final)
