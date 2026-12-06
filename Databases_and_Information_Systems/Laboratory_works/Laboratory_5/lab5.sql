-- Лабораторна робота 5 «Sub-Query», Зборик Антон, ІН-42/2, варіант 1
-- union.sql: таблиця стартапу (завдання 17)
CREATE TABLE Villain_INC(
  FIRST_NAME varchar(50),
  SECOND_NAME varchar(50),
  SALARY numeric(10,2)
);
insert into Villain_INC values ('Le', 'Chiffre', 10000);
insert into Villain_INC values ('Buonaparte', 'Ignace Gallia', 10000);
insert into Villain_INC values ('Hugo', 'von der Drache', 7000);
insert into Villain_INC values ('Jack', 'Spang', 8000);
insert into Villain_INC values ('Seraffimo', 'Spang', 3000);
insert into Villain_INC values ('Rosa','Klebb', 4000);
insert into Villain_INC values ('Auric','Goldfinger', 5000);
insert into Villain_INC values ('Colonel', 'von Hammerstein', 3000);
insert into Villain_INC values ('Hector', 'Gonzales',2000);
insert into Villain_INC values ('Aristotle', 'Kristatos',3000);
insert into Villain_INC values ('Milton', 'Krest', 5200);
insert into Villain_INC values ('Emilio', 'Largo', 0);

SELECT * FROM villain_inc;

-- 1. Підлеглі KING
SELECT ename as "Subordinate of King" FROM emp WHERE mgr = (SELECT empno FROM emp WHERE ename = 'KING');

-- 2. Колеги SMITH
SELECT ename as "Colleague of Smith" FROM emp WHERE deptno = (SELECT deptno FROM emp WHERE ename = 'SMITH') AND ename != 'SMITH';

-- 3. Найняті після SMITH до його відділу
SELECT ename as "Hired After Smith", hiredate as "Hire Date"
FROM emp
WHERE deptno = (SELECT deptno FROM emp WHERE ename = 'SMITH')
  AND ename != 'SMITH'
  AND hiredate > (SELECT hiredate FROM emp WHERE ename = 'SMITH' );

-- 4. Керівники, у яких ВСІ підлеглі отримують більше 2500
SELECT ename as "Manager"
FROM emp WHERE empno IN (SELECT mgr FROM emp)
           AND empno NOT IN (SELECT mgr FROM emp WHERE sal <= 2500 AND mgr IS NOT NULL);

-- 4. Перевірка: підлеглі JACKIE CHAN
SELECT ename as "Subordinate of JACKIE CHAN", sal as "Salary" FROM emp WHERE mgr = (SELECT empno FROM emp WHERE ename = 'JACKIE CHAN');

-- 5. Найняті після службовців відділу 30
SELECT ename as "Employee", hiredate as "Hire Date"
FROM emp
WHERE hiredate > ALL(SELECT hiredate FROM emp WHERE deptno = 30 AND hiredate IS NOT NULL);

-- 6. Зарплата більша, ніж у будь-якого клерка
SELECT empno as "Emp No", ename as "Employee", job as "Job", sal as "Salary"
FROM emp WHERE sal > ANY(SELECT sal FROM emp WHERE job = 'CLERK' AND sal IS NOT NULL);

-- 7. Співробітники з DALLAS
SELECT ename as "Employee", sal as "Salary" FROM emp WHERE deptno IN (SELECT deptno FROM dept WHERE loc = 'DALLAS');

-- 8. Працівник і його менеджер
SELECT empno as "Emp No", ename as "Employee", mgr as "Mgr No", (SELECT ename FROM emp m WHERE m.empno = e.mgr) as "Manager"
FROM emp e;

-- 9. Працівник і місто
SELECT ename as "Employee", (SELECT loc FROM dept d WHERE d.deptno = e.deptno) as "City" FROM emp e;

-- 10.1
SELECT ename, deptno, sal FROM emp WHERE deptno = 10;

-- 10.2
SELECT * FROM (SELECT ename, deptno, sal FROM emp WHERE deptno = 10) t WHERE sal > 1500;

-- 10.3
CREATE VIEW emp_dept10 AS SELECT ename, deptno, sal FROM emp WHERE deptno = 10;

-- 10.4
SELECT * FROM emp_dept10 WHERE sal > 1500;

-- 10.5
DROP VIEW emp_dept10;

-- 11. Відділи без клерків
SELECT deptno as "Dept No" FROM dept EXCEPT SELECT deptno FROM emp WHERE job = 'CLERK';

-- 12. Відділи без співробітників
SELECT deptno as "Dept No" FROM dept EXCEPT SELECT deptno FROM emp;

-- 13. Посади у відділах 10, 30, 20 у вказаному порядку
SELECT DISTINCT deptno as "Dept No", job as "Job"
FROM emp
WHERE deptno = 10
UNION ALL
SELECT DISTINCT deptno, job
FROM emp
WHERE deptno = 30
UNION ALL
SELECT DISTINCT deptno, job
FROM emp
WHERE deptno = 20;

-- 14. Відділ 10 та зарплата понад 1500
SELECT ename as "Employee", empno as "Emp No"
FROM emp
WHERE deptno = 10
UNION
SELECT ename, empno FROM emp WHERE sal > 1500
ORDER BY "Employee" DESC;

-- 15. Етап 1: друге і третє місця за рівнем зарплати
(SELECT DISTINCT sal
FROM emp WHERE deptno = 20 ORDER BY sal DESC LIMIT 3)
EXCEPT
(SELECT DISTINCT sal as "Salary"
FROM emp WHERE deptno = 20 ORDER BY sal DESC LIMIT 1);

-- 15. Етап 2: співробітники відділу 20 на 2-му і 3-му місці
SELECT ename as "Employee", deptno as "Dept No", sal as "Salary"
FROM emp
WHERE deptno = 20
  AND sal IN ((SELECT DISTINCT sal
FROM emp WHERE deptno = 20 ORDER BY sal DESC LIMIT 3)
EXCEPT
(SELECT DISTINCT sal
FROM emp WHERE deptno = 20 ORDER BY sal DESC LIMIT 1));

-- 16. Наступний доповідач (після JONES і після WARD)
SELECT ename as "Next Speaker" FROM ((SELECT ename, 1 as p FROM emp WHERE ename > 'JONES' ORDER BY ename LIMIT 1)
UNION
(SELECT ename, 2 as p FROM emp ORDER BY ename LIMIT 1) ORDER BY p LIMIT 1) t;

SELECT ename as "Next Speaker" FROM ((SELECT ename, 1 as p FROM emp WHERE ename > 'WARD' ORDER BY ename LIMIT 1)
UNION
(SELECT ename, 2 as p FROM emp ORDER BY ename LIMIT 1) ORDER BY p LIMIT 1) t;

-- 17. Наші співробітники та стартап
SELECT empno as "No", ename as "Full Name", sal as "Salary", comm as "Bonus" FROM emp
UNION ALL
SELECT NULL, first_name || ' ' || second_name, SALARY, NULL FROM villain_inc;

-- 18. Керівник, але не MANAGER
SELECT ename as "Boss", job as "Job" FROM emp WHERE empno IN (SELECT mgr FROM emp) AND job != 'MANAGER';

-- 19. Начальник, усі підлеглі якого в тому ж відділі
SELECT ename as "Boss", deptno as "Dept No"
FROM emp
WHERE empno IN (SELECT mgr FROM emp)
  AND empno NOT IN (SELECT e.mgr
                    FROM emp e
                    WHERE e.mgr IS NOT NULL
                      AND e.deptno IS DISTINCT FROM (SELECT b.deptno FROM emp b WHERE b.empno = e.mgr));

-- 20. Керівник працює в іншому місті
SELECT ename as "Employee",
       (SELECT loc FROM dept d WHERE e.deptno = d.deptno) as "City",
       (SELECT loc FROM dept d WHERE (SELECT b.deptno FROM emp b WHERE b.empno = e.mgr) = d.deptno) as "Manager City"
FROM emp e
WHERE (SELECT loc FROM dept d WHERE e.deptno = d.deptno) !=
      (SELECT loc FROM dept d WHERE (SELECT b.deptno FROM emp b WHERE b.empno = e.mgr) = d.deptno);

-- 21. Найбільша зарплата у відділі без MAX
SELECT deptno as "Dept No",
       (SELECT ename FROM emp e WHERE e.deptno = d.deptno ORDER BY sal DESC NULLS LAST, ename LIMIT 1) as "Top Earner"
FROM dept d;

-- Варіант 1: тестові дані
INSERT INTO accounts (iban, client_id, company_id, currency, balance, status_code, opened_at, closed_at) VALUES
('UA000000000000000000000000008', 1, NULL, 'UAH', 3000.00, 'open', '2020-01-15', NULL),
('UA000000000000000000000000009', 6, NULL, 'UAH', 1200.00, 'open', '2024-02-01', NULL);

SELECT * FROM accounts;

INSERT INTO operations (account_id, target_account_id, type_code, amount, requested_by, confirmed_by, status_code, created_at, confirmed_at, note) VALUES
(1, NULL, 'deposit', 700.00, 1, 2, 'done', NOW() - INTERVAL '2 days', NOW() - INTERVAL '2 days', 'test lab5'),
(4, 5, 'transfer', 3000.00, 1, 3, 'done', NOW() - INTERVAL '1 day', NOW() - INTERVAL '1 day', 'test lab5'),
(2, NULL, 'withdrawal', 100.00, 2, 2, 'done', NOW() - INTERVAL '1 day', NOW() - INTERVAL '1 day', 'test lab5'),
(7, NULL, 'deposit', 400.00, 4, NULL, 'pending', NOW() - INTERVAL '3 hours', NULL, 'test lab5'),
(9, NULL, 'deposit', 1000.00, 6, 1, 'done', NOW() - INTERVAL '3 days', NOW() - INTERVAL '3 days', 'test lab5'),
(9, NULL, 'withdrawal', 200.00, 6, 2, 'done', NOW() - INTERVAL '2 days', NOW() - INTERVAL '2 days', 'test lab5');

SELECT operation_id, account_id, target_account_id, type_code, amount, status_code, confirmed_by, created_at FROM operations;

-- Варіант 1, завдання 1: рахунки без надходжень цього місяця
SELECT account_id as "Account", iban as "IBAN"
FROM accounts
WHERE account_id NOT IN (
    (SELECT account_id
     FROM operations
     WHERE type_code = 'deposit' AND status_code = 'done' AND confirmed_at >= DATE_TRUNC('month', NOW()))
    UNION
    (SELECT target_account_id
     FROM operations
     WHERE type_code = 'transfer' AND status_code = 'done' AND confirmed_at >= DATE_TRUNC('month', NOW())));

-- Варіант 1, завдання 2: клієнт і співробітник одночасно
SELECT person_id as "Person", last_name as "Last Name", first_name as "First Name", address as "Address"
FROM persons
WHERE person_id IN (SELECT person_id FROM clients INTERSECT SELECT person_id FROM employees);

-- Варіант 1, завдання 3: «Скрудж»
SELECT account_id as "Account", iban as "IBAN" FROM accounts WHERE account_id IN (
    (SELECT account_id
     FROM operations
     WHERE type_code = 'deposit' AND status_code = 'done')
    UNION
    (SELECT target_account_id
     FROM operations
     WHERE type_code = 'transfer' AND status_code = 'done'))
AND
account_id NOT IN (SELECT account_id FROM operations WHERE status_code = 'done' AND type_code IN ('withdrawal', 'transfer'));

-- Варіант 1, завдання 4: проміжні кроки
SELECT account_id FROM operations WHERE status_code = 'done' AND confirmed_at >= NOW() - INTERVAL '6 months'
UNION
SELECT target_account_id FROM operations
                         WHERE status_code = 'done' AND confirmed_at >= NOW() - INTERVAL '6 months' AND target_account_id IS NOT NULL;

SELECT client_id
FROM accounts
WHERE account_id IN
      (SELECT account_id FROM operations WHERE status_code = 'done' AND confirmed_at >= NOW() - INTERVAL '6 months'
UNION
SELECT target_account_id
FROM operations
WHERE status_code = 'done' AND confirmed_at >= NOW() - INTERVAL '6 months' AND target_account_id IS NOT NULL)
  AND client_id IS NOT NULL;

-- Варіант 1, завдання 4: клієнти без операцій за пів року
SELECT client_id as "Client",
       (SELECT last_name FROM persons p WHERE p.person_id = c.person_id) as "Last Name",
       (SELECT first_name FROM persons p WHERE p.person_id = c.person_id) as "First Name"
FROM clients c
WHERE client_id NOT IN
(
SELECT client_id
FROM accounts
WHERE account_id IN
      (SELECT account_id FROM operations WHERE status_code = 'done' AND confirmed_at >= NOW() - INTERVAL '6 months'
UNION
SELECT target_account_id
FROM operations
WHERE status_code = 'done' AND confirmed_at >= NOW() - INTERVAL '6 months' AND target_account_id IS NOT NULL)
  AND client_id IS NOT NULL
    );

-- Варіант 1, завдання 5: перевірка операцій самому собі
SELECT employee_id as "Employee",
       (SELECT last_name FROM persons p WHERE p.person_id = e.person_id) as "Last Name",
       (SELECT first_name FROM persons p WHERE p.person_id = e.person_id) as "First Name"
FROM employees e
WHERE employee_id IN
      (SELECT confirmed_by
       FROM operations o
       WHERE
           (SELECT person_id
            FROM clients c
            WHERE
                c.client_id = (SELECT client_id
                               FROM accounts a
                               WHERE a.account_id = o.account_id)) = (SELECT person_id
                                                                      FROM employees e2
                                                                      WHERE e2.employee_id = o.confirmed_by));

