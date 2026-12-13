-- Лабораторна робота 6 «DML», Зборик Антон, ІН-42/2, варіант 1
-- Запити з консолі DataGrip (console_6) у порядку виконання.
-- Перша версія запиту завдання 13 (з VALUES, помилка 22003) у консоль не збереглася, вона є у звіті.
-- Запити 172 і 179 навмисно падають: перевірка обмежень CK_operations_op_type і CK_operations_sign.

CREATE TABLE emp_zboryk AS SELECT * FROM emp where 1=2;

SELECT * FROM emp_zboryk;

SELECT table_name, constraint_name, constraint_type
FROM information_schema.table_constraints
WHERE table_name IN ('emp', 'emp_zboryk');

INSERT INTO emp_zboryk (empno, ename, job, mgr, hiredate, sal, comm, deptno)
VALUES (1337, 'ANTON ZBORYK', 'ANALYST', 7782, CURRENT_DATE, 2500, 1000, 10);

SELECT * FROM emp_zboryk;

TRUNCATE TABLE emp_zboryk;
TRUNCATE TABLE dept;

SELECT * FROM emp_zboryk;

INSERT INTO emp_zboryk SELECT * FROM emp;

SELECT * FROM emp_zboryk;

SELECT * FROM emp EXCEPT SELECT * FROM emp_zboryk;

INSERT INTO Emp VALUES (1337, 'ANTON ZBORYK', 'ANALYST', 7782, TO_DATE('2026-12-13', 'YYYY-MM-DD'), 2500, 1000, 10);

SELECT * FROM emp;

UPDATE emp_zboryk SET sal = sal + 200;
SELECT * FROM emp_zboryk;

UPDATE emp_zboryk SET sal = sal + 200, comm = COALESCE(comm, 0) + 100;
SELECT * FROM emp_zboryk;

UPDATE emp_zboryk SET sal = sal * 1.25, comm = GREATEST(comm, 3000-sal*1.25) WHERE (sal+comm)<3000;
SELECT * FROM emp_zboryk;

UPDATE emp_zboryk SET comm = 0;
SELECT * FROM emp_zboryk;

DELETE FROM emp_zboryk WHERE deptno = 10;
SELECT * FROM emp_zboryk;


CREATE TABLE TBL1(A integer, B integer DEFAULT 5);

Insert into tbl1 values (default, default);
Insert into tbl1 values (null, null);
Insert into tbl1(a) values (default);
Insert into tbl1(b) values (default);
Insert into tbl1(a) values (null);
Insert into tbl1(b) values (null);
Insert into tbl1 values ();
Insert into tbl1 default values;
SELECT * FROM tbl1;

DROP TABLE emp_zboryk;
CREATE TABLE emp_zboryk AS SELECT * FROM emp;
SELECT * FROM emp_zboryk;

ALTER TABLE emp_zboryk ADD COLUMN dname VARCHAR(14);
UPDATE emp_zboryk e SET dname = (SELECT dname FROM dept d WHERE e.deptno = d.deptno);
SELECT * FROM emp_zboryk;

DELETE FROM emp_zboryk WHERE deptno IN (SELECT deptno FROM dept WHERE loc = 'HONKONG');
SELECT * FROM emp_zboryk;

ALTER TABLE emp_zboryk ADD COLUMN email VARCHAR(40);
UPDATE emp_zboryk SET email = REPLACE(ename, ' ', '_');
SELECT * FROM emp_zboryk;

UPDATE emp_zboryk e
SET email = email || '@' || CASE
    WHEN (SELECT loc FROM dept d WHERE e.deptno = d.deptno) IN ('NEW_YORK', 'DALLAS', 'CHICAGO', 'BOSTON')
        THEN 'foo.com'
    ELSE 'bar.com'
    END;
SELECT * FROM emp_zboryk;

UPDATE emp_zboryk e
SET comm = COALESCE(comm, 0)+ sal*0.1
WHERE (SELECT loc FROM dept d WHERE e.deptno = d.deptno)
          != (SELECT loc FROM dept d WHERE (SELECT deptno FROM emp_zboryk m WHERE m.empno = e.mgr) = d.deptno);
SELECT * FROM emp_zboryk;

DROP TABLE emp_zboryk;
CREATE TABLE emp_zboryk AS SELECT * FROM emp;
create table statuses as
  select empno,
         case round(RANDOM()*5) -- 5, щоб було багато NULL після case
           when 1 then 'Silver'
           when 2 then 'Gold'
           when 3 then 'Platinum'
         end status
  from emp;
delete from statuses where status is null;
SELECT * FROM statuses;

UPDATE emp_zboryk e
SET comm = GREATEST(comm, sal * CASE (SELECT status FROM statuses s WHERE s.empno=e.empno)
    WHEN 'Silver'
        THEN 0.25
    WHEN 'Gold'
        THEN 0.5
    WHEN 'Platinum'
        THEN 1.0
    END);
SELECT * FROM emp_zboryk;

DROP TABLE emp_zboryk;
CREATE TABLE emp_zboryk AS SELECT * FROM emp;
MERGE INTO emp_zboryk e
USING statuses s
ON s.empno=e.empno
WHEN MATCHED THEN UPDATE SET comm = GREATEST(comm, sal * CASE status
    WHEN 'Silver'
        THEN 0.25
    WHEN 'Gold'
        THEN 0.5
    WHEN 'Platinum'
        THEN 1.0
    END);
SELECT * FROM emp_zboryk;

INSERT INTO dept VALUES (130, 'BUSINESS', 'UKRAINE');

CREATE SEQUENCE mysequence
INCREMENT 1
START 100;

INSERT INTO emp (empno, ename, job, mgr, hiredate, sal, comm, deptno)
SELECT nextval('mysequence'),
       LEFT(FIRST_NAME || ' ' || SECOND_NAME, 20),
       'BA',
       (SELECT empno FROM emp WHERE ename = 'KING'),
       CURRENT_DATE,
       salary,
       NULL,
       80
FROM villain_inc;
SELECT * FROM emp WHERE deptno = 80;

SELECT deptno FROM dept;
UPDATE dept SET deptno = 80 WHERE deptno = 130;
ALTER SEQUENCE mysequence RESTART WITH 100;


ALTER TABLE persons ADD COLUMN is_sanctioned BOOLEAN DEFAULT false NOT NULL;
ALTER TABLE accounts ADD COLUMN is_blocked BOOLEAN DEFAULT false NOT NULL;
UPDATE persons SET is_sanctioned = true WHERE person_id IN (2, 6);
UPDATE accounts SET is_blocked = true WHERE client_id IN (
SELECT client_id FROM clients WHERE person_id IN (SELECT person_id FROM persons WHERE is_sanctioned));
SELECT account_id, client_id, status_code, is_blocked FROM accounts ORDER BY account_id;

ALTER TABLE companies ADD COLUMN is_sanctioned BOOLEAN DEFAULT false NOT NULL;
UPDATE companies SET is_sanctioned = true WHERE company_id=2;
UPDATE persons SET is_sanctioned = true WHERE person_id IN (
SELECT person_id FROM company_members WHERE company_id IN (SELECT company_id FROM companies WHERE is_sanctioned));

UPDATE accounts SET is_blocked = true WHERE client_id IN (
SELECT client_id FROM clients WHERE person_id IN (SELECT person_id FROM persons WHERE is_sanctioned))
OR company_id IN (SELECT company_id FROM companies WHERE is_sanctioned);

SELECT account_id, client_id, status_code, is_blocked, company_id FROM accounts ORDER BY account_id;

ALTER TABLE operations ADD COLUMN op_type VARCHAR(10);
UPDATE operations SET op_type = CASE WHEN type_code = 'deposit' THEN 'income' ELSE 'outcome' END;
SELECT operation_id, type_code, op_type FROM operations ORDER BY operation_id;

ALTER TABLE operations ADD CONSTRAINT CK_operations_op_type CHECK (op_type IN ('income', 'outcome', 'bonus'));
ALTER TABLE operations ALTER COLUMN op_type SET NOT NULL;
UPDATE operations SET op_type = 'gift' WHERE operation_id = 1;

ALTER TABLE operations DROP CONSTRAINT CK_operations_amount;
UPDATE operations SET amount = -amount WHERE op_type = 'outcome';
ALTER TABLE operations ADD CONSTRAINT CK_operations_sign
    CHECK ((op_type = 'income' AND amount > 0) OR (op_type = 'outcome' AND amount < 0) OR (op_type = 'bonus' AND amount != 0));
SELECT * FROM operations;
UPDATE operations SET amount = 5 WHERE operation_id = 2;


INSERT INTO operation_types (type_code, name) VALUES ('bonus', 'Бонус');
INSERT INTO operations (account_id, type_code, op_type, amount, requested_by, confirmed_by, status_code, confirmed_at, note)
VALUES (1, 'bonus', 'bonus', 50, 7, 2, 'done', now(), 'test lab6');

MERGE INTO operations o USING accounts a
ON o.account_id = a.account_id AND o.op_type = 'bonus'
WHEN MATCHED THEN UPDATE SET amount = o.amount + 100
WHEN NOT MATCHED THEN INSERT (account_id, type_code, op_type, amount, requested_by, confirmed_by, status_code, confirmed_at, note)
VALUES (a.account_id, 'bonus', 'bonus', 100, 7, 2, 'done', now(), 'Бонус');

SELECT account_id, amount FROM operations WHERE op_type = 'bonus' ORDER BY account_id;

DELETE FROM operations WHERE op_type = 'bonus';
SELECT account_id, amount, op_type FROM operations;

INSERT INTO operations (account_id, type_code, op_type, amount, requested_by, confirmed_by, status_code, confirmed_at, note)
SELECT account_id, 'bonus', 'bonus', 300, 7, 2, 'done', now(), 'Бонус'
FROM accounts;

SELECT account_id, amount FROM operations WHERE op_type = 'bonus' ORDER BY account_id;

INSERT INTO accounts (iban, client_id, currency, balance, status_code) VALUES ('UA000000000000000000000000010', 5, 'UAH', 0, 'open');
MERGE INTO operations o USING accounts a
ON o.account_id = a.account_id AND o.op_type = 'bonus'
WHEN MATCHED THEN UPDATE SET amount = o.amount * 1.5
WHEN NOT MATCHED THEN INSERT (account_id, type_code, op_type, amount, requested_by, confirmed_by, status_code, confirmed_at, note)
VALUES (a.account_id, 'bonus', 'bonus', 400, 7, 2, 'done', now(), 'Бонус');