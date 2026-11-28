MySQL Server Setup on Linux VM

Guide for installing MySQL Server on a Linux virtual machine, configuring administrative and read-only users, and verifying client connectivity.

Prerequisites

A running Linux VM (Ubuntu/Debian or RHEL/Rocky/AlmaLinux) with sudo privileges

Outbound network access to package repositories

Basic familiarity with terminal commands and SQL statements

Task Implementation Steps

1. Install MySQL Server via Package Manager

Update package metadata and install the MySQL server package for your distribution.

Ubuntu / Debian (apt)

sudo apt update
sudo apt install -y mysql-server


RHEL / CentOS / Rocky / AlmaLinux (dnf / yum)

sudo dnf install -y mysql-server


(Optional) Run the security hardening script to set root authentication policies and remove default test artifacts:

sudo mysql_secure_installation


2. Start MySQL Service and Enable at Boot

Start the MySQL daemon and enable it so it starts automatically after a VM reboot.

sudo systemctl start mysql
sudo systemctl enable mysql


(Note: On some RHEL-based distributions, the service unit name is mysqld instead of mysql.)

Check the service status:

sudo systemctl status mysql --no-pager


3. Create Admin and Read-Only Users with Appropriate Privileges

Connect locally as the MySQL root user:

sudo mysql


Run the following SQL statements to create an admin user and a read-only user (replace placeholders with strong passwords and restrict hosts as needed, such as 'localhost' or a specific subnet '10.0.%'):

-- Create administrative user
CREATE USER 'db_admin'@'%' IDENTIFIED BY 'StrongAdminPassword!123';
GRANT ALL PRIVILEGES ON *.* TO 'db_admin'@'%' WITH GRANT OPTION;

-- Create read-only user (scoped to a specific database or *.* as required)
CREATE USER 'db_reader'@'%' IDENTIFIED BY 'StrongReaderPassword!123';
GRANT SELECT, SHOW VIEW ON *.* TO 'db_reader'@'%';

-- Apply privilege changes
FLUSH PRIVILEGES;
EXIT;


(If remote access from outside the VM is required, update bind-address in /etc/mysql/mysql.conf.d/mysqld.cnf or /etc/my.cnf.d/mysqld.cnf, restart the service, and open port 3306 in your VM firewall/security group.)

4. Test Connections Using mysql Client

Verify connectivity and permissions for both accounts using the mysql CLI client.

Test Admin Connection & Write/DDL Capability

mysql -u db_admin -p -h 127.0.0.1 -e "SELECT CURRENT_USER(); SHOW DATABASES;"


Test Read-Only Connection & Privilege Enforcement

mysql -u db_reader -p -h 127.0.0.1 -e "SELECT CURRENT_USER(); SHOW DATABASES;"


Confirm that write operations are rejected for the read-only user:

mysql -u db_reader -p -h 127.0.0.1 -e "CREATE DATABASE test_perm_check;"


Expected result for the read-only check: ERROR 1044 (42000): Access denied for user 'db_reader'@'%' to database 'test_perm_check'.

Verification Checklist

[ ] mysql-server is installed and mysql --version returns the expected release

[ ] systemctl is-active mysql and systemctl is-enabled mysql both report active/enabled

[ ] Admin user connects and can run administrative/data queries

[ ] Read-only user connects, reads permitted data, and is blocked from write/DDL changes
