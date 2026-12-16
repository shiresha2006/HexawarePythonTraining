
-- =========================================
-- 1. DATABASE RESET
-- =========================================

DROP DATABASE IF EXISTS sql_training;
CREATE DATABASE sql_training;
USE sql_training;


-- =========================================
-- 2. CREATE TABLES
-- =========================================

CREATE TABLE departments (
    dept_id INT PRIMARY KEY AUTO_INCREMENT,
    dept_name VARCHAR(50) NOT NULL
);

CREATE TABLE employees (
    emp_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) NOT NULL,
    age INT,
    salary DECIMAL(10,2),
    city VARCHAR(50),
    dept_id INT,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);


-- =========================================
-- 3. INSERT SAMPLE DATA
-- =========================================

INSERT INTO departments (dept_name) VALUES
('IT'),
('HR'),
('Finance'),
('Marketing');

INSERT INTO employees (name, age, salary, city, dept_id) VALUES
('Arun', 24, 30000, 'Chennai', 1),
('Priya', 25, 35000, 'Bangalore', 2),
('Karthik', 26, 40000, 'Hosur', 1),
('Divya', 23, 28000, 'Chennai', 3),
('Rahul', 27, 45000, 'Bangalore', 4),
('Meena', 24, 32000, 'Hosur', 2);


-- =========================================
-- 4. DDL COMMANDS
-- =========================================

CREATE TABLE emp_schema (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) NOT NULL,
    age INT,
    city VARCHAR(50) NOT NULL
);

ALTER TABLE emp_schema ADD email VARCHAR(100);

ALTER TABLE emp_schema MODIFY name VARCHAR(100);

ALTER TABLE emp_schema
ADD CONSTRAINT unique_email UNIQUE (email);

INSERT INTO emp_schema (name, age, city, email)
VALUES ('Demo', 25, 'Bangalore', 'demo@example.com');

CREATE INDEX idx_employee_name ON employees(name);

CREATE VIEW employee_view AS
SELECT emp_id, name, salary, city
FROM employees;


-- =========================================
-- 5. DML COMMANDS
-- =========================================

INSERT INTO employees (name, age, salary, city, dept_id)
VALUES ('Sanjay', 28, 50000, 'Chennai', 1);

UPDATE employees
SET salary = 38000
WHERE name = 'Priya';

DELETE FROM employees
WHERE name = 'Sanjay';


-- =========================================
-- 6. DQL / SELECT COMMANDS
-- =========================================

SELECT * FROM employees;

SELECT * FROM departments;

SELECT name, salary FROM employees;

SELECT * FROM employees
WHERE salary > 30000;

SELECT * FROM employees
ORDER BY salary DESC;

SELECT COUNT(*) AS total_employees FROM employees;

SELECT AVG(salary) AS average_salary FROM employees;

SELECT MAX(salary) AS highest_salary FROM employees;

SELECT MIN(salary) AS lowest_salary FROM employees;

SELECT city, COUNT(*) AS employee_count
FROM employees
GROUP BY city;

SELECT dept_id, COUNT(*) AS employee_count
FROM employees
GROUP BY dept_id
HAVING COUNT(*) > 1;


-- =========================================
-- 7. JOINS
-- =========================================

SELECT employees.name, departments.dept_name
FROM employees
INNER JOIN departments
ON employees.dept_id = departments.dept_id;

SELECT employees.name, departments.dept_name
FROM employees
LEFT JOIN departments
ON employees.dept_id = departments.dept_id;

SELECT employees.name, departments.dept_name
FROM employees
RIGHT JOIN departments
ON employees.dept_id = departments.dept_id;


-- =========================================
-- 8. SUBQUERIES AND CTE
-- =========================================

SELECT name, salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);

WITH high_salary AS (
    SELECT name, salary
    FROM employees
    WHERE salary > 35000
)
SELECT * FROM high_salary;


-- =========================================
-- 9. WINDOW FUNCTIONS
-- =========================================

SELECT
    name,
    salary,
    RANK() OVER (ORDER BY salary DESC) AS salary_rank
FROM employees;

SELECT
    name,
    salary,
    DENSE_RANK() OVER (ORDER BY salary DESC) AS dense_salary_rank
FROM employees;


-- =========================================
-- 10. TCL COMMANDS
-- =========================================

CREATE TABLE bank_accounts (
    account_id INT PRIMARY KEY,
    account_holder VARCHAR(50),
    balance DECIMAL(10,2)
);

INSERT INTO bank_accounts VALUES
(1, 'Arun', 10000),
(2, 'Priya', 15000);

START TRANSACTION;

UPDATE bank_accounts
SET balance = balance - 1000
WHERE account_id = 1;

UPDATE bank_accounts
SET balance = balance + 1000
WHERE account_id = 2;

COMMIT;

START TRANSACTION;

UPDATE bank_accounts
SET balance = balance - 500
WHERE account_id = 1;

ROLLBACK;

SELECT * FROM bank_accounts;


-- =========================================
-- 11. CRUD OPERATIONS
-- =========================================

-- CREATE
INSERT INTO employees (name, age, salary, city, dept_id)
VALUES ('Naveen', 25, 36000, 'Hosur', 1);

-- READ
SELECT * FROM employees;

-- UPDATE
UPDATE employees
SET city = 'Coimbatore'
WHERE name = 'Naveen';

-- DELETE
DELETE FROM employees
WHERE name = 'Naveen';


-- =========================================
-- 12. FINAL VERIFICATION
-- =========================================

SHOW TABLES;

SELECT * FROM employees;

SELECT * FROM departments;

SELECT * FROM emp_schema;

SELECT * FROM employee_view;

SELECT * FROM bank_accounts;
