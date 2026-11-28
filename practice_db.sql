-- 1. Create database (adjust name as needed)
CREATE DATABASE IF NOT EXISTS task_db;
USE task_db;

-- 2. Create admin user with full privileges
CREATE USER IF NOT EXISTS 'admin_user'@'%' IDENTIFIED BY 'Admin@12345';
GRANT ALL PRIVILEGES ON *.* TO 'admin_user'@'%' WITH GRANT OPTION;

-- 3. Create read-only user with SELECT and SHOW VIEW privileges
CREATE USER IF NOT EXISTS 'readonly_user'@'%' IDENTIFIED BY 'Reader@12345';
GRANT SELECT, SHOW VIEW ON task_db.* TO 'readonly_user'@'%';

-- 4. Apply privilege changes
FLUSH PRIVILEGES;

-- 5. Verify users, host access, and granted privileges
SELECT User, Host, account_locked, password_expired
FROM mysql.user
WHERE User IN ('admin_user', 'readonly_user', 'root');

SHOW GRANTS FOR 'admin_user'@'%';
SHOW GRANTS FOR 'readonly_user'@'%';

-- 6. Sample table & test query to verify read/write behavior
CREATE TABLE IF NOT EXISTS health_check (
    id INT AUTO_INCREMENT PRIMARY KEY,
    status_msg VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO health_check (status_msg) VALUES ('MySQL setup verified');
SELECT id, status_msg, created_at FROM health_check;
