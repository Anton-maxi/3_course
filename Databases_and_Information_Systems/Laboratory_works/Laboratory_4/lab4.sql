-- Лабораторна робота 4 «Single-row functions», варіант 1

-- 1
SELECT ename, sal, ROUND(sal* 1.123456) as "New Salary" FROM emp;

-- 2
SELECT TRUNC(55.52,2), TRUNC(55.52), TRUNC(55.52,-1), ROUND(55.52,2), ROUND(55.52), ROUND(55.52,-1);

-- 3
SELECT ename as "Employee Name", LENGTH(ename) as "Name Length" FROM emp WHERE SUBSTR(ename, 1, 1) IN ('J', 'A', 'M');

-- 4
SELECT dname as "Department" FROM dept WHERE SUBSTR(dname, 4,1) = 'E';

-- 5
SELECT * FROM dept;

SELECT SPLIT_PART(loc, '_', 1) as "First Word" FROM dept WHERE POSITION('_' IN LOWER(loc))>0;

-- 6
SELECT loc as "City" FROM dept WHERE POSITION('a' IN LOWER(loc))>0;

-- 7
SELECT (ename ||' '|| REPEAT('*', TRUNC(sal/250)::int)) as "NAME_AND_SALARIES" FROM emp;

-- 8
SELECT CONCAT(ename, ' earns $', TO_CHAR(sal, 'FM99999990.00'), ' monthly but wants $', TO_CHAR(sal*3.001, 'FM9999999990.00'))
    as "Report"
FROM emp;

-- 9
SELECT TO_CHAR(Now(), 'DD.MM.YYYY HH24:MI') as "Current Date Time";

-- 10
SELECT ename as "Employee Name", TO_CHAR(hiredate, 'FMDay') as "Hire Day" FROM emp;

-- 11
SELECT ename as "Employee", COALESCE(sal, 0)+COALESCE(comm, 0) as "Income" FROM emp;

-- 12
SELECT ename as "Employee", COALESCE(comm::text, 'No bonuses') as "Bonus" FROM emp;

-- 13
SELECT ename as "Employee Name", COALESCE(comm::text, mgr::text, 'No value') as "Bonus or Manager" FROM emp;

-- 14
SELECT ename as "Employee Name", CASE job
    WHEN 'PRESIDENT' THEN 'A'
    WHEN 'MANAGER' THEN 'B'
    WHEN 'SALESMAN' THEN 'C'
    ELSE '0'
END as "Access Level"
FROM emp;

-- 15 (дата модульного контролю орієнтовна)
SELECT TRUNC(EXTRACT(EPOCH FROM TIMESTAMP '2026-12-15 10:00' - Now())/60) as "Minutes Left";

-- 16
SELECT ename as "Employee", COALESCE(sal, 0)+COALESCE(comm, 0) as "Income",
       LENGTH(TRUNC(COALESCE(sal, 0)+COALESCE(comm, 0))::text) as "Digits"
FROM emp;

-- 17 (тестові дані)
SELECT * FROM dept;

INSERT INTO dept (deptno, dname, loc) VALUES (110, 'IT HELP DESK', 'BOSTON');
INSERT INTO dept (deptno, dname, loc) VALUES (120, 'LEGAL TEAM', 'DALLAS');

SELECT * FROM dept;

SELECT deptno as "Dept No", SPLIT_PART(dname, ' ', 2) as "Second Word" FROM dept WHERE POSITION(' ' IN LOWER(dname))>0;

-- 18, варіант 1
SELECT ename as "Employee Name",
       job as "Job"
FROM emp
ORDER BY CASE
    WHEN job ='PRESIDENT' THEN 1
    WHEN job ='MANAGER' THEN 2
    ELSE 3
END;

-- 18, варіант 2
SELECT ename as "Employee Name",
       job as "Job"
FROM emp
ORDER BY CASE
    WHEN job ='PRESIDENT' THEN 1
    WHEN job ='MANAGER' THEN 2
    WHEN job ='SALESMAN' THEN 3
    WHEN job ='CLERK' THEN 4
    WHEN job ='ANALYST' THEN 5
    ELSE 6
END;

-- 19
SELECT ename as "Employee Name",
       CASE
    WHEN job ='PRESIDENT' OR job ='MANAGER' THEN sal
    ELSE COALESCE(sal, 0)+COALESCE(comm, 0)
END as "Earnings"
FROM emp;

-- 20
SELECT ename as "Employee Name", LENGTH(ename) as "Name Length" FROM emp WHERE ename ~ '^[JAM]';

-- 21
SELECT SUBSTR(ename, 1,1)||REGEXP_REPLACE(SUBSTR(ename, 2), '[A-Z]', '*', 'g') as "Hidden Name",
       COALESCE(sal, 0)+COALESCE(comm, 0) as "Income"
FROM emp;

-- Варіант 1: дані до змін
SELECT * FROM operations;
SELECT person_id, last_name, first_name, passport_series, passport_number FROM persons;
SELECT * FROM accounts;

-- Варіант 1: тестові дані
INSERT INTO operations (account_id, type_code, amount, requested_by, confirmed_by, status_code, created_at, confirmed_at, note) VALUES
(1, 'deposit', 10000.00, 1, 1, 'done', NOW() - INTERVAL '2 days', NOW() - INTERVAL '2 days', 'test lab4'),
(4, 'deposit', 2500.50, 1, 2, 'done', NOW() - INTERVAL '5 days', NOW() - INTERVAL '5 days', 'test lab4'),
(2, 'deposit', 300.00, 2, 3, 'done', NOW() - INTERVAL '10 days', NOW() - INTERVAL '10 days', 'test lab4');

UPDATE persons SET passport_series = 'КЖ', passport_number = '100003' WHERE person_id = 3;
UPDATE persons SET passport_series = 'КИ', passport_number = '100005' WHERE person_id = 5;
UPDATE persons SET passport_series = 'КК', passport_number = '100008' WHERE person_id = 8;
UPDATE persons SET passport_series = 'КЛ', passport_number = '100010' WHERE person_id = 10;

SELECT operation_id, account_id, type_code, amount, status_code, created_at FROM operations;
SELECT person_id, last_name, passport_series, passport_number FROM persons;

-- В1
SELECT account_id as "Account",
       TO_CHAR(amount,'FM9999999999990.00') ||' UAH' as "Amount",
       TO_CHAR(created_at, 'DD.MM.YYYY HH24:MI') as "Date Time"
FROM operations
WHERE created_at >= Now() - INTERVAL '7 days' AND type_code = 'deposit' AND status_code = 'done';

-- В2
SELECT CONCAT(first_name, ' ', last_name) as "Full Name",
       CONCAT(passport_series, ' ', REPEAT('*', LENGTH(passport_number)-1), RIGHT(passport_number, 1)) as "Passport"
FROM persons;

-- В3
SELECT iban as "Account Number",
       CASE
           WHEN client_id is NOT NULL THEN 'individual'
           WHEN company_id is NOT NULL THEN 'legal entity'
END as "Account Type"
FROM accounts;
