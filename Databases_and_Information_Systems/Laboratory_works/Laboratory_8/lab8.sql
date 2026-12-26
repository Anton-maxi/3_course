-- Лабораторна робота 8 «Join», Зборик Антон, ІН-42/2, варіант 1
-- Запити з консолі DataGrip (console_8) у порядку виконання.

-- Основне завдання (схема SCOTT)
-- 1
SELECT e.ename as employee_name, d.loc as city
FROM emp e JOIN dept d ON e.deptno = d.deptno;

-- 2
SELECT e.ename as employee_name, d.loc as city
FROM emp e JOIN dept d ON e.deptno = d.deptno
WHERE d.loc LIKE '%O%';

-- 3 (NATURAL JOIN, JOIN ... ON, JOIN ... USING)
SELECT ename as employee_name, sal as salary, deptno as department_number
FROM emp NATURAL JOIN dept
WHERE loc = 'DALLAS';
SELECT e.ename as employee_name, e.sal as salary, e.deptno as department_number
FROM emp e JOIN dept d ON e.deptno = d.deptno
WHERE d.loc = 'DALLAS';
SELECT e.ename as employee_name, e.sal as salary, deptno as department_number
FROM emp e JOIN dept d USING (deptno)
WHERE d.loc = 'DALLAS';

-- 4
SELECT e.empno as employee_number, e.ename as employee_name, m.empno as manager_number, m.ename as manager_name
FROM emp e JOIN emp m ON e.mgr = m.empno;

-- 5 (LEFT JOIN, RIGHT JOIN)
SELECT e.empno as employee_number, e.ename as employee_name, m.empno as manager_number, m.ename as manager_name
FROM emp e LEFT JOIN emp m ON e.mgr = m.empno;
SELECT e.empno as employee_number, e.ename as employee_name, m.empno as manager_number, m.ename as manager_name
FROM emp m RIGHT JOIN emp e ON e.mgr = m.empno;

-- 6
SELECT d.deptno as department_number, d.dname as department_name
FROM dept d LEFT JOIN emp e ON e.deptno = d.deptno
WHERE e.empno IS NULL;

-- 7
SELECT m.empno as employee_number, m.ename as employee_name
FROM emp m LEFT JOIN emp e ON e.mgr = m.empno
WHERE e.empno IS NULL;

-- 8
CREATE TABLE numbers (n integer);
INSERT INTO numbers VALUES (1), (2), (3), (4), (5), (6), (7), (8), (9), (10);
SELECT LPAD(a.n::text, 2) || ' × ' || LPAD(b.n::text, 2) || ' = ' || LPAD((a.n * b.n)::text, 3) as "A×B"
FROM numbers a CROSS JOIN numbers b
ORDER BY a.n, b.n;
DROP TABLE numbers;

-- 9
SELECT e.ename as employee_name, de.loc as employee_city, m.ename as manager_name, dm.loc as manager_city
FROM emp e
JOIN emp m ON e.mgr = m.empno
JOIN dept de ON e.deptno = de.deptno
JOIN dept dm ON m.deptno = dm.deptno
WHERE de.loc != dm.loc;

-- 10
SELECT DISTINCT m.ename as manager_name, dm.loc as manager_city
FROM emp e
JOIN emp m ON e.mgr = m.empno
JOIN dept de ON e.deptno = de.deptno
JOIN dept dm ON m.deptno = dm.deptno
WHERE de.loc != dm.loc;

-- 11
SELECT DISTINCT d.deptno as department_number, d.dname as department_name
FROM dept d
JOIN emp m ON m.deptno = d.deptno AND m.job = 'MANAGER'
JOIN emp c ON c.deptno = d.deptno AND c.job = 'CLERK';

-- 12
SELECT DISTINCT d.deptno as department_number, d.dname as department_name
FROM dept d
JOIN emp m ON m.deptno = d.deptno AND m.job = 'MANAGER'
LEFT JOIN emp c ON c.deptno = d.deptno AND c.job = 'CLERK'
WHERE c.empno IS NULL;

-- 13
SELECT DISTINCT dm.loc as city
FROM emp m
JOIN dept dm ON m.deptno = dm.deptno
JOIN dept dc ON dc.loc = dm.loc
JOIN emp c ON c.deptno = dc.deptno
WHERE m.job = 'MANAGER' AND c.job = 'CLERK';

-- 14
SELECT DISTINCT d.deptno as department_number, d.dname as department_name
FROM dept d
JOIN emp m ON m.deptno = d.deptno
JOIN emp s ON s.mgr = m.empno
LEFT JOIN emp c ON c.deptno = d.deptno AND c.job = 'CLERK'
WHERE c.empno IS NULL;

-- 15
DELETE FROM salgrade;
INSERT INTO salgrade VALUES (1, 700, 1200), (2, 1201, 1400), (3, 1401, 2000), (4, 2001, 3000), (5, 3001, 9999);
SELECT * FROM salgrade;
SELECT e.ename || ' earns $' || TO_CHAR(e.sal, 'FM999990.00')
    || ' monthly but wants $' || TO_CHAR(e.sal * 1.103, 'FM999990.00')
    || CASE WHEN e.sal * 1.103 <= s.hisal THEN ' and got it!' ELSE '' END as salary_report
FROM emp e LEFT JOIN salgrade s ON e.sal BETWEEN s.minsal AND s.hisal;

-- Варіант 1, частина 1 «Межі»
CREATE TABLE job_salegrade (
    job VARCHAR(9) PRIMARY KEY,
    min_sal NUMERIC(7, 2) NOT NULL,
    max_sal NUMERIC(7, 2) NOT NULL
);
INSERT INTO job_salegrade VALUES ('MANAGER', 1000, 2000), ('SALESMAN', 1000, 5000), ('CLERK', 500, 1200), ('ANALYST', 2000, 5000);
SELECT * FROM job_salegrade;

-- 1
SELECT e.ename as employee_name, e.job as job_title, e.sal as salary, j.max_sal as max_salary
FROM emp e JOIN job_salegrade j ON e.job = j.job
WHERE e.sal > j.max_sal;

-- 2
SELECT e.ename as employee_name, e.job as job_title, e.sal as salary, j.min_sal as min_salary, j.max_sal as max_salary
FROM emp e JOIN job_salegrade j ON e.job = j.job
WHERE e.sal > j.max_sal OR e.sal < j.min_sal;

-- 3
CREATE VIEW empl_and_salegrade AS
SELECT e.empno, e.ename, e.job, e.sal, e.deptno, j.min_sal, j.max_sal
FROM emp e JOIN job_salegrade j ON e.job = j.job;
SELECT * FROM empl_and_salegrade;

-- 4
SELECT DISTINCT d.loc as city
FROM empl_and_salegrade v JOIN dept d ON v.deptno = d.deptno
WHERE v.sal > v.max_sal OR v.sal < v.min_sal;

-- 5
SELECT d.loc as city
FROM empl_and_salegrade v JOIN dept d ON v.deptno = d.deptno
EXCEPT
SELECT d.loc
FROM empl_and_salegrade v JOIN dept d ON v.deptno = d.deptno
WHERE v.sal > v.max_sal OR v.sal < v.min_sal;

-- Варіант 1, частина 2 (база банку)
-- Тестові дані
INSERT INTO clients (person_id) VALUES (9), (10);
INSERT INTO accounts (iban, client_id, currency, balance, status_code)
SELECT 'UA000000000000000000000000011', client_id, 'UAH', 0, 'open' FROM clients WHERE person_id = 1;
INSERT INTO accounts (iban, client_id, currency, balance, status_code)
SELECT 'UA000000000000000000000000012', client_id, 'UAH', 0, 'open' FROM clients WHERE person_id = 9;

SELECT c.client_id, p.last_name, a.account_id, a.iban
FROM clients c JOIN persons p ON c.person_id = p.person_id LEFT JOIN accounts a ON a.client_id = c.client_id
ORDER BY c.client_id, a.account_id;

-- 2
SELECT a.account_id as account_number, a.iban as account_iban
FROM accounts a
LEFT JOIN operations o
    ON (o.account_id = a.account_id AND o.op_type IN ('income', 'bonus') OR o.target_account_id = a.account_id)
    AND o.status_code = 'done' AND date_trunc('month', o.confirmed_at) = date_trunc('month', now())
WHERE o.operation_id IS NULL;

-- 3
SELECT DISTINCT a.account_id as account_number, a.iban as account_iban
FROM accounts a
JOIN operations i
    ON (i.account_id = a.account_id AND i.op_type IN ('income', 'bonus') OR i.target_account_id = a.account_id)
    AND i.status_code = 'done'
LEFT JOIN operations w
    ON w.account_id = a.account_id AND w.op_type = 'outcome' AND w.status_code = 'done'
WHERE w.operation_id IS NULL
ORDER BY a.account_id;

-- 4
SELECT c.client_id as client_number, p.last_name as last_name, p.first_name as first_name
FROM clients c JOIN persons p ON c.person_id = p.person_id
EXCEPT
SELECT c.client_id, p.last_name, p.first_name
FROM clients c
JOIN persons p ON c.person_id = p.person_id
JOIN accounts a ON a.client_id = c.client_id
JOIN operations o ON o.account_id = a.account_id OR o.target_account_id = a.account_id
WHERE o.status_code = 'done' AND o.confirmed_at >= now() - INTERVAL '6 months';

-- 11
SELECT e.employee_id as employee_number, p.last_name as last_name, p.first_name as first_name, e.dismissal_date as dismissal_date
FROM employees e
JOIN persons p ON e.person_id = p.person_id
LEFT JOIN operations o ON o.confirmed_by = e.employee_id
WHERE o.operation_id IS NULL;

-- 12
SELECT p.person_id as person_number, p.last_name as last_name, p.first_name as first_name
FROM persons p
LEFT JOIN clients c ON c.person_id = p.person_id
LEFT JOIN accounts a ON a.client_id = c.client_id
WHERE a.account_id IS NULL;
