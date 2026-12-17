-- Setup

-- Create the database and tables
CREATE DATABASE subquery_demo;
USE subquery_demo;

CREATE TABLE department (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50)
);

CREATE TABLE employee (
    id INT PRIMARY KEY,
    name VARCHAR(50),
    salary INT,
    dept_id INT,
    FOREIGN KEY (dept_id) REFERENCES department (dept_id)
);

-- Insert sample data
INSERT INTO department VALUES
    (101, 'IT'),
    (102, 'HR'),
    (103, 'Finance'),
    (104, 'Sales');

INSERT INTO employee VALUES
    (1, 'Rahul', 30000, 101),
    (2, 'Priya', 50000, 102),
    (3, 'Ravi', 40000, 101),
    (4, 'Sneha', 60000, 103),
    (5, 'Kiran', 20000, 102);

-- Verify the data
SELECT * FROM employee;
SELECT * FROM department;


-- Example: highest salary
SELECT * FROM employee
WHERE salary = (
    SELECT MAX(salary) FROM employee
);


-- Single-row subquery

-- Example: above-average salary
SELECT name, salary FROM employee
WHERE salary > (
    SELECT AVG(salary) FROM employee
);

-- Example: lowest salary
SELECT * FROM employee
WHERE salary = (
    SELECT MIN(salary) FROM employee
);


-- Multi-row subquery

-- IN: match a value in the list
SELECT name, dept_id FROM employee
WHERE dept_id IN (
    SELECT dept_id FROM department
    WHERE dept_name IN ('IT', 'HR')
);

-- NOT IN: exclude values from the list
SELECT name FROM employee
WHERE dept_id NOT IN (
    SELECT dept_id FROM department
    WHERE dept_name = 'IT'
);


-- Existence checks

-- Example: departments with employees
SELECT d.dept_name FROM department d
WHERE EXISTS (
    SELECT 1 FROM employee e
    WHERE e.dept_id = d.dept_id
);

-- Example: departments without employees
SELECT d.dept_name FROM department d
WHERE NOT EXISTS (
    SELECT 1 FROM employee e
    WHERE e.dept_id = d.dept_id
);


-- Quantified comparisons

-- ANY: earn more than any IT employee
SELECT name, salary FROM employee
WHERE salary > ANY (
    SELECT salary FROM employee
    WHERE dept_id = 101
);

-- ALL: earn more than all IT employees
SELECT name, salary FROM employee
WHERE salary > ALL (
    SELECT salary FROM employee
    WHERE dept_id = 101
);


-- Nested subqueries

-- Example: above the IT average salary
SELECT name, salary FROM employee
WHERE salary > (
    SELECT AVG(salary) FROM employee
    WHERE dept_id = (
        SELECT dept_id FROM department
        WHERE dept_name = 'IT'
    )
);

-- Test each query separately
SELECT dept_id FROM department
WHERE dept_name = 'IT';

SELECT AVG(salary) FROM employee
WHERE dept_id = 101;


-- Correct: use IN for a list of department IDs
SELECT * FROM employee
WHERE dept_id IN (
    SELECT dept_id FROM department
    WHERE dept_name IN ('IT', 'HR')
);


-- Practice solutions

-- 1. Find the employee with the lowest salary.
SELECT * FROM employee
WHERE salary = (SELECT MIN(salary) FROM employee);

-- 2. Find employees below the average salary.
SELECT name FROM employee
WHERE salary < (SELECT AVG(salary) FROM employee);

-- 3. Find employees earning more than Rahul.
SELECT name FROM employee
WHERE salary > (SELECT salary FROM employee WHERE id = 1);

-- 4. Find employees working in HR.
SELECT name FROM employee
WHERE dept_id = (
    SELECT dept_id FROM department WHERE dept_name = 'HR'
);

-- 5. Find employees in IT or Finance.
SELECT name FROM employee
WHERE dept_id IN (
    SELECT dept_id FROM department
    WHERE dept_name IN ('IT', 'Finance')
);

-- 6. Find departments without employees.
SELECT d.dept_name FROM department d
WHERE NOT EXISTS (
    SELECT 1 FROM employee e WHERE e.dept_id = d.dept_id
);

-- 7. Find employees earning more than any HR employee.
SELECT name FROM employee
WHERE salary > ANY (
    SELECT salary FROM employee WHERE dept_id = 102
);

-- 8. Find employees earning more than all HR employees.
SELECT name FROM employee
WHERE salary > ALL (
    SELECT salary FROM employee WHERE dept_id = 102
);

-- 9. Find the second-highest distinct salary.
SELECT MAX(salary) FROM employee
WHERE salary < (SELECT MAX(salary) FROM employee);

-- 10. Find employees with the same salary as Ravi.
SELECT name FROM employee
WHERE salary = (SELECT salary FROM employee WHERE id = 3);

-- 11. Find employees with the highest salary.
SELECT name FROM employee
WHERE salary = (SELECT MAX(salary) FROM employee);

-- 12. Find employees at or above average salary.
SELECT name FROM employee
WHERE salary >= (SELECT AVG(salary) FROM employee);

-- 13. Find employees outside the IT department.
SELECT name FROM employee
WHERE dept_id NOT IN (
    SELECT dept_id FROM department WHERE dept_name = 'IT'
);

-- 14. Find departments that have employees.
SELECT d.dept_name FROM department d
WHERE EXISTS (
    SELECT 1 FROM employee e WHERE e.dept_id = d.dept_id
);

-- 15. Find employees earning less than any IT employee.
SELECT name FROM employee
WHERE salary < ANY (
    SELECT salary FROM employee WHERE dept_id = 101
);

-- 16. Find employees earning less than all IT employees.
SELECT name FROM employee
WHERE salary < ALL (
    SELECT salary FROM employee WHERE dept_id = 101
);

-- 17. Find employees above the average IT salary.
SELECT name FROM employee
WHERE salary > (
    SELECT AVG(salary) FROM employee WHERE dept_id = (
        SELECT dept_id FROM department WHERE dept_name = 'IT'
    )
);

-- 18. Find employees in the same department as Priya.
SELECT name FROM employee
WHERE dept_id = (
    SELECT dept_id FROM employee WHERE id = 2
);

-- 19. Find departments with no employees using NOT IN.
SELECT dept_name FROM department
WHERE dept_id NOT IN (
    SELECT dept_id FROM employee WHERE dept_id IS NOT NULL
);

-- 20. Find employees above their own department average.
SELECT e.name FROM employee e
WHERE e.salary > (
    SELECT AVG(x.salary) FROM employee x
    WHERE x.dept_id = e.dept_id
);