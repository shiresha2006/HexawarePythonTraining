-- SQL FUNDAMENTALS

-- Check server information
SELECT VERSION(), CURRENT_USER();

-- Create, inspect and select a database
CREATE DATABASE IF NOT EXISTS EmployeeDB;
SHOW DATABASES;
USE EmployeeDB;
SELECT DATABASE();

-- Inspect tables and metadata
SHOW TABLES;

-- Create the parent table
CREATE TABLE Department (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- Create the Employee table
CREATE TABLE Employee (
    eid INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    age INT NOT NULL CHECK (age BETWEEN 18 AND 65),
    salary DECIMAL(10,2) NOT NULL CHECK (salary >= 0),
    designation VARCHAR(50) NOT NULL,
    dept_id INT,
    manager_id INT,
    joining_date DATE NOT NULL,
    email VARCHAR(100) UNIQUE,
    FOREIGN KEY (dept_id) REFERENCES Department(dept_id),
    FOREIGN KEY (manager_id) REFERENCES Employee(eid)
) ENGINE=InnoDB;

-- Insert the sample dataset
INSERT INTO Department VALUES
(10,'Engineering'),
(20,'Quality Assurance'),
(30,'Operations'),
(40,'Finance');

INSERT INTO Employee
(eid,name,age,salary,designation,dept_id,manager_id,joining_date,email)
VALUES
(1,'Kiran',30,60000,'Manager',10,NULL,'2021-01-10','kiran@example.com'),
(2,'Arjun',35,75000,'Manager',30,NULL,'2020-03-15','arjun@example.com');

INSERT INTO Employee
(eid,name,age,salary,designation,dept_id,manager_id,joining_date,email)
VALUES
(3,'Rahul',25,35000,'Developer',10,1,'2023-06-01','rahul@example.com'),
(4,'Priya',28,45000,'Tester',20,1,'2022-08-12','priya@example.com'),
(5,'Sneha',24,30000,'Developer',10,1,'2024-01-08',NULL),
(6,'Meera',29,50000,'Analyst',NULL,2,'2022-11-05','meera@example.com');

-- Inspect Employee table structure
DESC Employee;
SHOW CREATE TABLE Employee;


-- CRUD / CREATE

-- Insert one new employee
START TRANSACTION;
INSERT INTO Employee
(name,age,salary,designation,dept_id,joining_date)
VALUES ('Anita',26,38000,'Tester',20,'2025-01-10');
SELECT LAST_INSERT_ID() AS new_id;
ROLLBACK;

-- Insert several employees at once
START TRANSACTION;
INSERT INTO Employee
(name,age,salary,designation,joining_date)
VALUES
('Varun',25,32000,'Developer','2025-02-01'),
('Neha',27,42000,'Tester','2025-02-02');
SELECT ROW_COUNT() AS inserted_rows;
ROLLBACK;

-- Insert a row from another table
CREATE TEMPORARY TABLE ManagerNames (name VARCHAR(100));
INSERT INTO ManagerNames (name)
SELECT name FROM Employee WHERE designation='Manager';
SELECT * FROM ManagerNames;
DROP TEMPORARY TABLE ManagerNames;


-- CRUD / READ

-- Read all rows and all columns
SELECT * FROM Employee ORDER BY eid;

-- Select only required columns
SELECT name, salary FROM Employee ORDER BY eid;

-- Read by primary key
SELECT * FROM Employee WHERE eid = 3;

-- Read by name
SELECT * FROM Employee WHERE name = 'Priya';

-- Rename output columns and calculate values
SELECT name AS employee_name,
       salary * 12 AS annual_salary
FROM Employee WHERE eid = 3;

-- Greater than and greater than or equal
SELECT name FROM Employee WHERE salary >= 45000;

-- AND: both conditions must be true
SELECT name FROM Employee
WHERE age > 25 AND salary > 40000;

-- OR and explicit parentheses
SELECT name FROM Employee
WHERE (designation='Manager' OR designation='Developer')
AND salary >= 35000;

-- NOT: reverse a predicate
SELECT name FROM Employee WHERE NOT designation='Manager';


-- FILTER RANGES, LISTS AND PATTERNS

-- BETWEEN: inclusive range
SELECT name, salary FROM Employee
WHERE salary BETWEEN 30000 AND 50000;

-- IN and NOT IN
SELECT name, designation FROM Employee
WHERE designation IN ('Manager','Tester');

-- LIKE with percent wildcard
SELECT name FROM Employee WHERE name LIKE 'S%';
SELECT name FROM Employee WHERE name LIKE '%a';
SELECT name FROM Employee WHERE name LIKE '%ra%';

-- LIKE with underscore wildcard
SELECT name FROM Employee WHERE name LIKE '_a%';

-- Combine filtering and date ranges
SELECT name, joining_date FROM Employee
WHERE joining_date >= '2022-01-01'
AND joining_date < '2023-01-01';


-- NULL AND SQL FUNCTIONS

-- Find missing values
SELECT name FROM Employee WHERE email IS NULL;
SELECT name FROM Employee WHERE dept_id IS NOT NULL;

-- COALESCE: replace NULL for display
SELECT name, COALESCE(email, 'Not provided') AS contact
FROM Employee WHERE eid = 5;

-- String functions
SELECT UPPER(name), CHAR_LENGTH(name),
       CONCAT(name, ' - ', designation) AS label
FROM Employee WHERE eid = 3;

-- Numeric and date functions
SELECT ROUND(salary * 1.075, 2) AS proposed_salary,
       YEAR(joining_date) AS joined_year
FROM Employee WHERE eid = 3;

SELECT CURRENT_DATE();


-- SORT, PAGINATE AND REMOVE DUPLICATES

-- Sort by one column
SELECT name, salary FROM Employee
ORDER BY salary DESC;

-- Sort by multiple columns
SELECT name, designation, salary FROM Employee
ORDER BY designation ASC, salary DESC, eid ASC;

-- Get the top three salaries
SELECT name, salary FROM Employee
ORDER BY salary DESC, eid ASC LIMIT 3;

-- Pagination with LIMIT and OFFSET
SELECT eid, name FROM Employee
ORDER BY eid LIMIT 2 OFFSET 2;

-- Unique values
SELECT DISTINCT designation FROM Employee
ORDER BY designation;


-- CRUD / UPDATE

-- Update one employee by ID
START TRANSACTION;
SELECT eid,name,salary FROM Employee WHERE eid=3;
UPDATE Employee SET salary=50000 WHERE eid=3;
SELECT eid,name,salary FROM Employee WHERE eid=3;
ROLLBACK;

-- Update multiple columns
START TRANSACTION;
UPDATE Employee
SET age=29, salary=55000, designation='Senior Tester'
WHERE eid=4;
SELECT * FROM Employee WHERE eid=4;
ROLLBACK;

-- Increase salary for a group
START TRANSACTION;
UPDATE Employee SET salary=salary+5000
WHERE eid IN (3,5);
SELECT name,salary FROM Employee
WHERE designation='Developer';
ROLLBACK;


-- CRUD / DELETE

-- Delete a single employee
START TRANSACTION;
SELECT * FROM Employee WHERE eid=5;
DELETE FROM Employee WHERE eid=5;
SELECT COUNT(*) FROM Employee;
ROLLBACK;

-- Delete by condition
START TRANSACTION;
SELECT eid,name FROM Employee WHERE salary < 40000;
DELETE FROM Employee WHERE eid IN (3,5);
SELECT COUNT(*) FROM Employee;
ROLLBACK;

-- Delete all records in a disposable table
CREATE TABLE Employee_DeleteLab (eid INT PRIMARY KEY);
INSERT INTO Employee_DeleteLab SELECT eid FROM Employee;
START TRANSACTION;
DELETE FROM Employee_DeleteLab WHERE eid IN (1,2,3,4,5,6);
SELECT COUNT(*) FROM Employee_DeleteLab;
ROLLBACK;
DROP TABLE Employee_DeleteLab;


-- DATABASE DEFINITION

-- Create, add and modify a column
CREATE TABLE Employee_Lab (
    eid INT PRIMARY KEY,
    name VARCHAR(50) NOT NULL
);
ALTER TABLE Employee_Lab ADD email VARCHAR(100);
ALTER TABLE Employee_Lab MODIFY name VARCHAR(150) NOT NULL;
DESC Employee_Lab;

-- Rename a column, drop a column, rename a table
ALTER TABLE Employee_Lab RENAME COLUMN name TO emp_name;
ALTER TABLE Employee_Lab DROP COLUMN email;
RENAME TABLE Employee_Lab TO EmployeeDetails_Lab;

-- TRUNCATE then DROP
TRUNCATE TABLE EmployeeDetails_Lab;
DROP TABLE EmployeeDetails_Lab;


-- REPORTING

-- Count, sum, average, minimum and maximum
SELECT COUNT(*) AS total,
       COUNT(email) AS email_count,
       SUM(salary) AS total_salary,
       AVG(salary) AS avg_salary,
       MIN(salary) AS min_salary,
       MAX(salary) AS max_salary
FROM Employee;

-- Count and total per designation
SELECT designation, COUNT(*) AS total,
       SUM(salary) AS salary_total
FROM Employee
GROUP BY designation
ORDER BY designation;

-- WHERE versus HAVING
SELECT designation, COUNT(*) AS total
FROM Employee
WHERE salary >= 30000
GROUP BY designation
HAVING COUNT(*) > 1;


-- RELATIONAL SQL

-- Check foreign-key metadata
SHOW CREATE TABLE Employee;

-- Identify employees without departments
SELECT eid,name FROM Employee WHERE dept_id IS NULL;

-- INNER JOIN: only matching rows
SELECT e.name, d.dept_name
FROM Employee e
INNER JOIN Department d
ON e.dept_id = d.dept_id
ORDER BY e.eid;

-- LEFT JOIN: keep every employee
SELECT e.name, d.dept_name
FROM Employee e
LEFT JOIN Department d
ON e.dept_id = d.dept_id
ORDER BY e.eid;

-- RIGHT JOIN: keep all departments
SELECT e.name, d.dept_name
FROM Employee e
RIGHT JOIN Department d
ON e.dept_id = d.dept_id
ORDER BY d.dept_id,e.eid;

-- SELF JOIN: employee and manager
SELECT e.name AS employee, m.name AS manager
FROM Employee e
LEFT JOIN Employee m
ON e.manager_id = m.eid
ORDER BY e.eid;

-- CROSS JOIN: every possible pair
SELECT COUNT(*) AS combinations
FROM Employee CROSS JOIN Department;

-- Emulate FULL OUTER JOIN
SELECT e.name,d.dept_name FROM Employee e
LEFT JOIN Department d ON e.dept_id=d.dept_id
UNION ALL
SELECT e.name,d.dept_name FROM Employee e
RIGHT JOIN Department d ON e.dept_id=d.dept_id
WHERE e.eid IS NULL;


-- SUBQUERIES AND EXISTS

-- Employees earning above average
SELECT name,salary FROM Employee
WHERE salary > (SELECT AVG(salary) FROM Employee);

-- Second-highest distinct salary
SELECT MAX(salary) AS second_highest FROM Employee
WHERE salary < (SELECT MAX(salary) FROM Employee);

-- IN with a subquery
SELECT name FROM Employee WHERE dept_id IN
(SELECT dept_id FROM Department
 WHERE dept_name IN ('Engineering','Operations'));

-- EXISTS: correlated subquery
SELECT dept_name FROM Department d
WHERE EXISTS (
    SELECT 1 FROM Employee e
    WHERE e.dept_id=d.dept_id
);

-- NOT EXISTS: find empty departments
SELECT dept_name FROM Department d
WHERE NOT EXISTS (
    SELECT 1 FROM Employee e
    WHERE e.dept_id=d.dept_id
);


-- SET OPERATIONS AND CASE

-- UNION: remove duplicate result rows
SELECT eid,name FROM Employee WHERE designation='Manager'
UNION
SELECT eid,name FROM Employee WHERE salary >= 60000;

-- UNION ALL: preserve duplicates
SELECT eid,name FROM Employee WHERE designation='Manager'
UNION ALL
SELECT eid,name FROM Employee WHERE salary >= 60000;

-- CASE: assign a salary category
SELECT name, salary,
CASE
    WHEN salary >= 60000 THEN 'High'
    WHEN salary >= 40000 THEN 'Medium'
    ELSE 'Entry'
END AS salary_band
FROM Employee ORDER BY eid;


-- TRANSACTIONS AND ACID

-- ROLLBACK: undo an uncommitted change
START TRANSACTION;
UPDATE Employee SET salary=salary+1000 WHERE eid=3;
ROLLBACK;
SELECT salary FROM Employee WHERE eid=3;

-- SAVEPOINT: partially undo a transaction
START TRANSACTION;
UPDATE Employee SET salary=36000 WHERE eid=3;
SAVEPOINT first_change;
UPDATE Employee SET salary=46000 WHERE eid=4;
ROLLBACK TO SAVEPOINT first_change;
SELECT eid,salary FROM Employee WHERE eid IN (3,4);
ROLLBACK;

-- COMMIT: permanently save changes (lab copy)
CREATE TABLE CommitLab (
    eid INT PRIMARY KEY,
    salary DECIMAL(10,2)
);
INSERT INTO CommitLab SELECT eid,salary FROM Employee;
START TRANSACTION;
UPDATE CommitLab SET salary=salary+1000 WHERE eid=3;
COMMIT;
DROP TABLE CommitLab;


-- INDEXES AND QUERY PERFORMANCE

-- Inspect current indexes
SHOW INDEX FROM Employee;

-- Create an index on salary
CREATE INDEX idx_employee_salary ON Employee(salary);
EXPLAIN
SELECT name,salary FROM Employee
WHERE salary >= 50000;

-- Composite index: combined columns
CREATE INDEX idx_employee_role_salary
ON Employee(designation,salary);

EXPLAIN
SELECT name FROM Employee
WHERE designation='Developer' AND salary>30000;

-- Remove practice indexes
DROP INDEX idx_employee_salary ON Employee;
DROP INDEX idx_employee_role_salary ON Employee;


-- VIEWS AND CTEs

-- Create and query a view
CREATE OR REPLACE VIEW EmployeeSummary AS
SELECT e.eid,e.name,e.salary,d.dept_name
FROM Employee e
LEFT JOIN Department d
ON e.dept_id=d.dept_id;

SELECT * FROM EmployeeSummary ORDER BY eid;

-- Filter the view
SELECT name,salary FROM EmployeeSummary
WHERE salary>=60000;

-- Use a common table expression
WITH HighSalary AS (
    SELECT name,salary FROM Employee WHERE salary>=50000
)
SELECT * FROM HighSalary ORDER BY salary DESC;

-- Remove the practice view
DROP VIEW EmployeeSummary;


-- WINDOW FUNCTIONS AND RANKING

-- Rank employees by salary
SELECT name,salary,
ROW_NUMBER() OVER(ORDER BY salary DESC,eid) AS row_num,
DENSE_RANK() OVER(ORDER BY salary DESC) AS salary_rank
FROM Employee ORDER BY salary DESC,eid;

-- Compare each salary with its group average
SELECT name,designation,salary,
AVG(salary) OVER(PARTITION BY designation) AS role_avg
FROM Employee ORDER BY eid;

-- Highest-paid employee per designation
WITH ranked AS (
    SELECT name,designation,salary,
    ROW_NUMBER() OVER(
        PARTITION BY designation
        ORDER BY salary DESC,eid
    ) AS rn
    FROM Employee
)
SELECT name,designation,salary
FROM ranked WHERE rn=1;


-- STORED PROCEDURES AND PARAMETERS

-- Create a reusable procedure
DELIMITER //

CREATE PROCEDURE GetAllEmployees()
BEGIN
    SELECT eid,name,salary FROM Employee ORDER BY eid;
END //

DELIMITER ;

CALL GetAllEmployees();

-- Procedure with an input parameter
DELIMITER //

CREATE PROCEDURE GetEmployeeById(IN p_eid INT)
BEGIN
    SELECT * FROM Employee WHERE eid=p_eid;
END //

DELIMITER ;

CALL GetEmployeeById(3);

-- Procedure with an output parameter
DELIMITER //

CREATE PROCEDURE GetEmployeeCount(OUT p_count INT)
BEGIN
    SELECT COUNT(*) INTO p_count FROM Employee;
END //

DELIMITER ;

CALL GetEmployeeCount(@total);
SELECT @total;

-- Cleanup stored procedures
DROP PROCEDURE GetAllEmployees;
DROP PROCEDURE GetEmployeeById;
DROP PROCEDURE GetEmployeeCount;


-- TRIGGERS AND AUDIT LOGGING

-- Create an audit table
CREATE TABLE SalaryAudit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    eid INT NOT NULL,
    old_salary DECIMAL(10,2),
    new_salary DECIMAL(10,2),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Create an AFTER UPDATE trigger
DELIMITER //

CREATE TRIGGER trg_salary_audit
AFTER UPDATE ON Employee FOR EACH ROW
BEGIN
    IF OLD.salary <> NEW.salary THEN
        INSERT INTO SalaryAudit(eid,old_salary,new_salary)
        VALUES(OLD.eid,OLD.salary,NEW.salary);
    END IF;
END //

DELIMITER ;

-- Test the trigger and clean up
START TRANSACTION;
UPDATE Employee SET salary=36000 WHERE eid=3;
SELECT eid,old_salary,new_salary FROM SalaryAudit;
ROLLBACK;
DROP TRIGGER trg_salary_audit;
DROP TABLE SalaryAudit;


-- PERMISSIONS AND ADMINISTRATION

-- Create a restricted practice user
CREATE USER 'employee_app'@'localhost'
IDENTIFIED BY 'REPLACE_WITH_STRONG_PASSWORD';

GRANT SELECT,INSERT,UPDATE,DELETE
ON EmployeeDB.Employee TO 'employee_app'@'localhost';

SHOW GRANTS FOR 'employee_app'@'localhost';

-- Revoke permission and clean up
REVOKE DELETE ON EmployeeDB.Employee
FROM 'employee_app'@'localhost';

DROP USER 'employee_app'@'localhost';