-- Лабораторна робота 7 «Table production», Зборик Антон, ІН-42/2, варіант 1
-- Запити з консолі DataGrip (console_7) у порядку виконання.

-- Основне завдання (схема SCOTT)
-- Добуток без умови
SELECT * FROM emp, dept;
-- 1
SELECT e.ename as employee_name, d.loc as city FROM emp e, dept d WHERE e.deptno = d.deptno;

-- 2
SELECT e.ename as employee_name, e.sal as salary FROM emp e, dept d WHERE e.deptno = d.deptno AND loc = 'DALLAS';

-- 3
SELECT e.ename as employee_name, d.loc as city FROM emp e, dept d WHERE e.deptno = d.deptno AND loc NOT LIKE 'D%';

-- 4
SELECT e.ename as employee_name, e.sal as salary FROM emp e, emp t WHERE t.ename = 'TURNER' AND e.sal>t.sal;

-- 5
SELECT DISTINCT d.deptno as department_number, d.dname as department_name FROM emp e, dept d WHERE e.deptno = d.deptno;

-- 6
SELECT DISTINCT m.empno as manager_number, m.ename as manager_name FROM emp e, emp m WHERE e.mgr = m.empno;

-- 7
SELECT e.ename as employee_name, de.loc, m.ename as manager_name, dm.loc as manager_city
FROM emp e, emp m, dept de, dept dm
WHERE e.mgr = m.empno AND e.deptno = de.deptno AND m.deptno = dm.deptno AND de.loc != dm.loc;

-- 8
SELECT DISTINCT m.empno as manager_number, m.ename as manager_name, m.job as job_title FROM emp e, emp m WHERE e.mgr = m.empno AND m.job != 'MANAGER';

-- 9
SELECT DISTINCT
    e.ename as employee_name,
    e.sal + COALESCE(e.comm, 0) as employee_income,
    m.ename as manager_name,
    m.sal + COALESCE(m.comm, 0) as manager_income
FROM emp e, emp m WHERE e.mgr = m.empno AND e.sal + COALESCE(e.comm, 0)>m.sal + COALESCE(m.comm, 0);

-- 10
SELECT DISTINCT d.deptno as department_number, d.dname as department_name
FROM emp m, emp c, dept d
WHERE m.job = 'MANAGER' AND c.job = 'CLERK' AND m.deptno = d.deptno AND c.deptno = d.deptno;

-- 11
SELECT DISTINCT dm.loc as city
FROM emp m, emp c, dept dm, dept dc
WHERE m.job = 'MANAGER' AND c.job = 'CLERK' AND dm.loc = dc.loc AND m.deptno=dm.deptno AND c.deptno=dc.deptno;

-- 12
SELECT DISTINCT dm.loc as city
FROM emp m, emp n, dept dm, dept dn, emp sm, emp sn
WHERE m.job = 'MANAGER' AND n.job != 'MANAGER' AND dm.loc = dn.loc AND sm.mgr = m.empno AND sn.mgr = n.empno
  AND m.deptno=dm.deptno AND n.deptno=dn.deptno;

-- 13
SELECT DISTINCT m.job as job_title FROM emp e, emp m WHERE e.mgr = m.empno AND e.job = 'MANAGER';

-- 14
SELECT DISTINCT d.deptno as department_number, d.dname as department_name FROM emp e, emp m, dept d WHERE e.mgr = m.empno AND d.deptno=m.deptno;

-- 15
SELECT DISTINCT d.loc as city FROM emp e, emp m, dept d WHERE e.mgr = m.empno AND d.deptno=m.deptno;

-- 16
SELECT a.deptno as department_number, a.ename as first_employe, b.ename as second_employee
FROM emp a, emp b WHERE a.deptno = b.deptno AND a.empno < b.empno;

-- 17
SELECT da.loc as city, a.ename as first_employe, a.sal as first_salary, b.ename as second_employee, b.sal as second_salary
FROM emp a, emp b, dept da, dept db
WHERE a.deptno = da.deptno AND b.deptno = db.deptno AND da.loc = db.loc AND a.empno < b.empno AND ABS(a.sal - b.sal)<= GREATEST(a.sal, b.sal)*0.25;

-- 18 *
SELECT e.ename as employee_name, s.status as employee_status FROM emp e, statuses s WHERE e.empno = s.empno;

-- 18 **
SELECT e.ename as employee_name, e.comm as old_bonus, GREATEST(e.comm, e.sal * CASE s.status
WHEN 'Silver'
THEN 0.25
WHEN 'Gold'
THEN 0.5
WHEN 'Platinum'
THEN 1.0
END) as new_bonus, s.status as employee_status FROM emp e, statuses s WHERE e.empno = s.empno;

-- Варіант 1 (банк)
-- 1
SELECT DISTINCT a.account_id as account_number, a.iban as account_iban
    FROM accounts a, operations o
    WHERE (o.account_id = a.account_id AND o.op_type IN ('income', 'bonus') OR o.target_account_id = a.account_id)
      AND o.status_code = 'done' AND date_trunc('month', o.confirmed_at) = date_trunc('month', now());

-- 2 (завдання 3 без запиту, пояснення у звіті)
SELECT DISTINCT p.person_id as person_number, p.last_name as last_name, p.first_name as first_name
FROM persons p, operations o WHERE o.requested_by = p.person_id AND o.op_type = 'outcome'
                               AND o.status_code = 'done' AND date_trunc('month', o.confirmed_at) = date_trunc('month', now());

-- 4
SELECT DISTINCT e.employee_id as employee_number, p.last_name as last_name, p.first_name as first_name
    FROM persons p, employees e, clients c, accounts a, operations o
        WHERE e.person_id = p.person_id AND c.person_id = p.person_id
        AND a.client_id = c.client_id AND o.account_id = a.account_id AND o.confirmed_by = e.employee_id;

-- 5 (аналог: касир і UAH замість прибиральниці й CHF)
SELECT DISTINCT p.last_name as last_name, p.first_name as first_name, ps.name as position_name, a.currency as account_currency
    FROM persons p, employees e, positions ps, clients c, accounts a
    WHERE e.person_id = p.person_id AND c.person_id = p.person_id AND a.client_id = c.client_id
      AND e.position_id = ps.position_id AND ps.name = 'касир' AND a.currency = 'UAH';

-- 6
SELECT DISTINCT p.person_id as person_number, p.last_name as last_name, p.first_name as first_name
    FROM persons p, clients c, accounts a, company_members m, accounts f
    WHERE c.person_id = p.person_id AND a.client_id = c.client_id AND m.person_id = p.person_id AND f.company_id = m.company_id AND m.revoked_at IS NULL;

-- 7 (аналог: UAH замість CNY)
SELECT p.person_id as person_number, p.last_name as last_name, p.first_name as first_name
FROM persons p, clients c, accounts a
WHERE c.person_id = p.person_id AND a.client_id = c.client_id AND a.currency = 'UAH'
UNION
SELECT p.person_id, p.last_name , p.first_name
FROM persons p, company_members m, accounts f
WHERE m.person_id = p.person_id AND f.company_id = m.company_id AND m.revoked_at IS NULL AND f.currency = 'UAH';

-- 8, тестовий рядок (виконати один раз)
INSERT INTO company_members (company_id, person_id, role_in_company) VALUES (5, 8, 'бухгалтер');

-- 8
SELECT DISTINCT p.last_name as last_name, p.first_name as first_name, m.role_in_company as company_role, ps.name as position_name
FROM persons p, company_members m, employees e, positions ps
WHERE m.person_id = p.person_id AND e.person_id = p.person_id AND e.position_id = ps.position_id AND m.revoked_at IS NULL AND e.dismissal_date IS NULL;
