
-- DATABASE SETUP

DROP DATABASE IF EXISTS ConstraintsTrainingDB;
CREATE DATABASE ConstraintsTrainingDB;
USE ConstraintsTrainingDB;

SELECT VERSION() AS mysql_version;
SELECT @@SESSION.sql_mode AS sql_mode;
SELECT @@SESSION.foreign_key_checks AS fk_enabled;
SELECT DATABASE() AS active_database;


-- BASIC CONSTRAINT TABLE

CREATE TABLE TrialLab (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

DESC TrialLab;
SHOW CREATE TABLE TrialLab;


-- PRIMARY KEY

CREATE TABLE PrimaryKeyLab (
    eid INT PRIMARY KEY,
    name VARCHAR(100)
) ENGINE=InnoDB;

INSERT INTO PrimaryKeyLab VALUES
(1, 'Rahul'),
(2, 'Priya');

SELECT * FROM PrimaryKeyLab ORDER BY eid;

SELECT * FROM PrimaryKeyLab WHERE eid = 1;

UPDATE PrimaryKeyLab
SET name = 'Rahul Kumar'
WHERE eid = 1;

SELECT * FROM PrimaryKeyLab WHERE eid = 1;


-- UNIQUE CONSTRAINT

CREATE TABLE UniqueLab (
    eid INT PRIMARY KEY,
    employee_code VARCHAR(10) NOT NULL,
    email VARCHAR(100),
    UNIQUE KEY uq_ul_code (employee_code),
    UNIQUE KEY uq_ul_email (email)
) ENGINE=InnoDB;

INSERT INTO UniqueLab VALUES
(1, 'E001', 'rahul@lab.test'),
(2, 'E002', 'priya@lab.test');

INSERT INTO UniqueLab VALUES
(5, 'E005', NULL),
(6, 'E006', NULL);

SELECT * FROM UniqueLab ORDER BY eid;


-- NOT NULL CONSTRAINT

CREATE TABLE NotNullLab (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    salary DECIMAL(10,2) NOT NULL,
    phone VARCHAR(20) NULL
) ENGINE=InnoDB;

INSERT INTO NotNullLab VALUES
(1, 'Rahul', 35000, NULL);

INSERT INTO NotNullLab VALUES
(4, '', 0, NULL);

SELECT * FROM NotNullLab ORDER BY id;


-- CHECK CONSTRAINT

CREATE TABLE CheckLab (
    eid INT PRIMARY KEY,
    age INT NOT NULL,
    salary DECIMAL(10,2) NOT NULL,
    CONSTRAINT ck_cl_age CHECK (age BETWEEN 18 AND 65),
    CONSTRAINT ck_cl_salary CHECK (salary >= 25000)
) ENGINE=InnoDB;

INSERT INTO CheckLab VALUES
(1, 25, 35000);

SELECT * FROM CheckLab;


-- CHECK WITH NULLABLE VALUE

CREATE TABLE CheckNullLab (
    id INT PRIMARY KEY,
    age INT CHECK (age >= 18)
) ENGINE=InnoDB;

INSERT INTO CheckNullLab VALUES
(1, NULL);

SELECT * FROM CheckNullLab;


-- DEFAULT CONSTRAINT

CREATE TABLE DefaultLab (
    eid INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    designation VARCHAR(30) NOT NULL DEFAULT 'Trainee',
    salary DECIMAL(10,2) NOT NULL DEFAULT 25000.00,
    city VARCHAR(50) DEFAULT 'Bengaluru'
) ENGINE=InnoDB;

INSERT INTO DefaultLab (eid, name)
VALUES (1, 'Rahul');

INSERT INTO DefaultLab
(eid, name, designation, salary, city)
VALUES
(2, 'Priya', DEFAULT, 45000, NULL);

UPDATE DefaultLab
SET salary = DEFAULT
WHERE eid = 2;

SELECT * FROM DefaultLab ORDER BY eid;


-- AUTO_INCREMENT

CREATE TABLE AutoIdLab (
    eid INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

INSERT INTO AutoIdLab (name) VALUES
('Rahul'),
('Priya');

SELECT * FROM AutoIdLab ORDER BY eid;

SELECT LAST_INSERT_ID() AS first_generated_id;

DELETE FROM AutoIdLab
WHERE eid = 2;

INSERT INTO AutoIdLab (name)
VALUES ('Sneha');

SELECT * FROM AutoIdLab ORDER BY eid;


-- FOREIGN KEY WITH RESTRICT

CREATE TABLE DeptRestrict (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE EmpRestrict (
    eid INT PRIMARY KEY,
    name VARCHAR(100),
    dept_id INT,
    CONSTRAINT fk_er_dept
        FOREIGN KEY (dept_id)
        REFERENCES DeptRestrict(dept_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT
) ENGINE=InnoDB;

INSERT INTO DeptRestrict VALUES
(10, 'Engineering'),
(20, 'QA');

INSERT INTO EmpRestrict VALUES
(1, 'Rahul', 10),
(2, 'Priya', 20),
(3, 'Meera', NULL);

SELECT * FROM DeptRestrict;
SELECT * FROM EmpRestrict;

START TRANSACTION;

UPDATE EmpRestrict
SET dept_id = 20
WHERE eid = 1;

DELETE FROM DeptRestrict
WHERE dept_id = 10;

ROLLBACK;

SELECT * FROM DeptRestrict;
SELECT * FROM EmpRestrict;


-- FOREIGN KEY WITH CASCADE

CREATE TABLE DeptCascade (
    dept_id INT PRIMARY KEY
) ENGINE=InnoDB;

CREATE TABLE EmpCascade (
    eid INT PRIMARY KEY,
    dept_id INT NOT NULL,
    CONSTRAINT fk_ec_dept
        FOREIGN KEY (dept_id)
        REFERENCES DeptCascade(dept_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

INSERT INTO DeptCascade VALUES
(10),
(20);

INSERT INTO EmpCascade VALUES
(1, 10),
(2, 10),
(3, 20);

START TRANSACTION;

UPDATE DeptCascade
SET dept_id = 30
WHERE dept_id = 10;

SELECT * FROM EmpCascade ORDER BY eid;

DELETE FROM DeptCascade
WHERE dept_id = 30;

SELECT * FROM EmpCascade ORDER BY eid;

ROLLBACK;

SELECT * FROM DeptCascade;
SELECT * FROM EmpCascade;


-- FOREIGN KEY WITH SET NULL

CREATE TABLE DeptNull (
    dept_id INT PRIMARY KEY
) ENGINE=InnoDB;

CREATE TABLE EmpNull (
    eid INT PRIMARY KEY,
    dept_id INT NULL,
    CONSTRAINT fk_en_dept
        FOREIGN KEY (dept_id)
        REFERENCES DeptNull(dept_id)
        ON DELETE SET NULL
        ON UPDATE SET NULL
) ENGINE=InnoDB;

INSERT INTO DeptNull VALUES
(10),
(20);

INSERT INTO EmpNull VALUES
(1, 10),
(2, 10),
(3, 20);

START TRANSACTION;

DELETE FROM DeptNull
WHERE dept_id = 10;

SELECT * FROM EmpNull ORDER BY eid;

ROLLBACK;

SELECT * FROM DeptNull;
SELECT * FROM EmpNull;


-- COMPOSITE PRIMARY KEY

CREATE TABLE EnrollmentLab (
    student_id INT,
    course_id INT,
    enrolled_date DATE NOT NULL,
    PRIMARY KEY (student_id, course_id)
) ENGINE=InnoDB;

INSERT INTO EnrollmentLab VALUES
(1, 101, '2026-01-10'),
(1, 102, '2026-01-10'),
(2, 101, '2026-01-11');

SELECT * FROM EnrollmentLab;


-- COMPOSITE UNIQUE KEY

CREATE TABLE BookingLab (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    room_no INT NOT NULL,
    booking_date DATE NOT NULL,
    UNIQUE KEY uq_bl_room_date (room_no, booking_date)
) ENGINE=InnoDB;

INSERT INTO BookingLab (room_no, booking_date) VALUES
(101, '2026-01-10'),
(101, '2026-01-11');

SELECT * FROM BookingLab;


-- EMPLOYEE MANAGEMENT TABLES

CREATE TABLE Department (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL,
    UNIQUE KEY uq_dept_name (dept_name)
) ENGINE=InnoDB;

CREATE TABLE Employee (
    eid INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL,
    age INT NOT NULL,
    salary DECIMAL(10,2) NOT NULL DEFAULT 25000.00,
    designation VARCHAR(50) NOT NULL DEFAULT 'Trainee',
    dept_id INT NULL,
    UNIQUE KEY uq_emp_email (email),
    CONSTRAINT ck_emp_name
        CHECK (CHAR_LENGTH(TRIM(name)) > 0),
    CONSTRAINT ck_emp_age
        CHECK (age BETWEEN 18 AND 65),
    CONSTRAINT ck_emp_salary
        CHECK (salary >= 25000),
    CONSTRAINT fk_emp_department
        FOREIGN KEY (dept_id)
        REFERENCES Department(dept_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;


-- INSERT DEPARTMENT DATA

INSERT INTO Department VALUES
(10, 'Engineering'),
(20, 'QA'),
(30, 'Operations'),
(40, 'Finance');


-- INSERT EMPLOYEE DATA

INSERT INTO Employee
(name, email, age, salary, designation, dept_id)
VALUES
('Rahul', 'rahul@lab.test', 25, 35000, 'Developer', 10),
('Priya', 'priya@lab.test', 28, 45000, 'Tester', 20),
('Kiran', 'kiran@lab.test', 30, 60000, 'Manager', 10);

INSERT INTO Employee
(name, email, age, dept_id)
VALUES
('Sneha', 'sneha@lab.test', 24, NULL);

SELECT eid, name, age, salary, designation, dept_id
FROM Employee
ORDER BY eid;


-- DISPLAY EMPLOYEE AND DEPARTMENT DETAILS

SELECT
    e.name,
    e.designation,
    d.dept_name
FROM Employee e
LEFT JOIN Department d
ON e.dept_id = d.dept_id
ORDER BY e.eid;


-- ALTER TABLE TO ADD CONSTRAINTS

CREATE TABLE AlterLab (
    id INT NOT NULL,
    name VARCHAR(80),
    email VARCHAR(120),
    age INT,
    salary DECIMAL(10,2)
) ENGINE=InnoDB;

INSERT INTO AlterLab VALUES
(1, 'Rahul', 'r@lab.test', 25, 35000);

ALTER TABLE AlterLab
ADD PRIMARY KEY (id);

ALTER TABLE AlterLab
ADD UNIQUE INDEX uq_al_email (email);

ALTER TABLE AlterLab
ADD CONSTRAINT ck_al_age CHECK (age >= 18);

ALTER TABLE AlterLab
MODIFY name VARCHAR(80) NOT NULL;

ALTER TABLE AlterLab
ALTER COLUMN salary SET DEFAULT 25000;

SHOW CREATE TABLE AlterLab;


-- ALTER TABLE TO REMOVE CONSTRAINTS

ALTER TABLE AlterLab
DROP INDEX uq_al_email;

ALTER TABLE AlterLab
DROP CHECK ck_al_age;

ALTER TABLE AlterLab
MODIFY name VARCHAR(80) NULL;

ALTER TABLE AlterLab
ALTER COLUMN salary DROP DEFAULT;

ALTER TABLE AlterLab
DROP PRIMARY KEY;

SHOW CREATE TABLE AlterLab;


-- DROP AND RE-ADD FOREIGN KEY

ALTER TABLE EmpRestrict
DROP FOREIGN KEY fk_er_dept;

ALTER TABLE EmpRestrict
ADD CONSTRAINT fk_er_dept
FOREIGN KEY (dept_id)
REFERENCES DeptRestrict(dept_id)
ON DELETE RESTRICT
ON UPDATE RESTRICT;


-- INSPECT TABLE STRUCTURE

DESC Employee;

SHOW CREATE TABLE Employee;

SHOW INDEX FROM Employee;


-- INSPECT TABLE CONSTRAINTS

SELECT
    constraint_name,
    constraint_type
FROM information_schema.table_constraints
WHERE table_schema = DATABASE()
AND table_name = 'Employee';

SELECT
    constraint_name,
    column_name,
    referenced_table_name,
    referenced_column_name
FROM information_schema.key_column_usage
WHERE table_schema = DATABASE()
AND table_name = 'Employee';


-- DATA QUALITY CHECKS

SELECT
    email,
    COUNT(*) AS total
FROM Employee
GROUP BY email
HAVING COUNT(*) > 1;

SELECT *
FROM Employee
WHERE name IS NULL OR age < 18;

SELECT
    e.eid,
    e.dept_id
FROM Employee e
LEFT JOIN Department d
ON e.dept_id = d.dept_id
WHERE e.dept_id IS NOT NULL
AND d.dept_id IS NULL;


-- FINAL VERIFICATION

SHOW TABLES;

SELECT * FROM Employee;
SELECT * FROM Department;
SELECT * FROM PrimaryKeyLab;
SELECT * FROM UniqueLab;
SELECT * FROM NotNullLab;
SELECT * FROM CheckLab;
SELECT * FROM CheckNullLab;
SELECT * FROM DefaultLab;
SELECT * FROM AutoIdLab;
SELECT * FROM DeptRestrict;
SELECT * FROM EmpRestrict;
SELECT * FROM DeptCascade;
SELECT * FROM EmpCascade;
SELECT * FROM DeptNull;
SELECT * FROM EmpNull;
SELECT * FROM EnrollmentLab;
SELECT * FROM BookingLab;
SELECT * FROM AlterLab;
