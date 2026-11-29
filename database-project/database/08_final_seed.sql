-- BalanceBook 08 기준 데이터 보강과 거래처 관리(CRUD)
-- 실행 위치: balancebook 데이터베이스, 07_design_changes.sql 실행 후
-- 시작 상태: 계정과목 6개, 거래처 1곳, 전표 4장 (중간 보고서 기준)
-- 완료 상태: 계정과목 9개, 거래처 2곳, 전표 5장 (기초 잔액 이관 전표 추가)
-- 근거: 중간 보고서 6절 문제점 4 (기초 잔액과 자본, 수익 계정이 없어 시산표에서 보통예금이 음수로 나옴)
--
-- 1부는 관리자 계정으로 실행한다. 계정과목은 관리자만 바꿀 수 있고(Q4), 기초 잔액은 서비스를 쓰기 전 잔액을 옮겨 오는 이관 작업이다.
-- 2부는 서비스 계정(bb_app)으로 거래처를 등록, 조회, 수정, 삭제한다.

SELECT current_database();
SELECT current_user;

DO $$
BEGIN
    IF current_database() <> 'balancebook' THEN
        RAISE EXCEPTION '입력 중단: 현재 데이터베이스는 %입니다.', current_database();
    END IF;
    IF to_regproc('acct.check_entry') IS NULL THEN
        RAISE EXCEPTION '입력 중단: 07_design_changes.sql을 먼저 실행하세요.';
    END IF;
    IF EXISTS (SELECT 1 FROM acct.accounts WHERE code = '331') THEN
        RAISE EXCEPTION '입력 중단: 08은 이미 실행되었습니다.';
    END IF;
END
$$;


-- ============================================================
-- 1부. 관리자: 계정과목 3개와 기초 잔액 이관 전표
-- ============================================================
BEGIN;

-- 자본, 수익 계정과 매출의 부가세 계정을 추가한다. 예상: 3행
INSERT INTO acct.accounts (parent_account_id, code, name, account_type)
VALUES
    (NULL, '255', '부가세예수금', '부채'),
    (NULL, '331', '자본금', '자본'),
    (NULL, '401', '매출', '수익')
RETURNING account_id, code, name, account_type;

-- 가나카페가 BalanceBook을 쓰기 전 잔액: 보통예금 5,000,000 / 자본금 5,000,000
-- 2026-09-30자 전표로 넣는다. 9월은 서비스를 쓰기 전이라 마감 기간이 없다.
-- 작성자는 이관을 맡은 검토자 이세무(user_id 2)다.
WITH new_entry AS (
    INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
    VALUES (1, 2, DATE '2026-09-30', '기초 잔액 이관')
    RETURNING entry_id
),
new_lines AS (
    INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
    SELECT e.entry_id, a.account_id, NULL, v.debit_amount, v.credit_amount
    FROM new_entry AS e
    CROSS JOIN (VALUES
        ('103', 5000000, 0),   -- 보통예금 차변
        ('331', 0, 5000000)    -- 자본금 대변
    ) AS v (account_code, debit_amount, credit_amount)
    JOIN acct.accounts AS a
        ON a.code = v.account_code
)
INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
SELECT entry_id, 2, '생성', CURRENT_TIMESTAMP
FROM new_entry
RETURNING log_id, entry_id;

-- COMMIT 전 확인: 이관 전표는 마감 기간이 없는 9월이라 check_entry 대신 직접 확인한다.
DO $$
BEGIN
    IF (SELECT COUNT(*) FROM acct.accounts) <> 9 THEN
        RAISE EXCEPTION 'COMMIT 중단: 계정과목이 9개가 아닙니다.';
    END IF;
    IF NOT EXISTS (
        SELECT 1
        FROM acct.journal_entries AS je
        JOIN acct.journal_lines AS jl
            ON jl.entry_id = je.entry_id
        WHERE je.description = '기초 잔액 이관'
        GROUP BY je.entry_id
        HAVING COUNT(*) = 2
           AND SUM(jl.debit_amount) = 5000000
           AND SUM(jl.credit_amount) = 5000000
    ) THEN
        RAISE EXCEPTION 'COMMIT 중단: 기초 잔액 이관 전표가 기대와 다릅니다.';
    END IF;
END
$$;

COMMIT;

-- 1부 확인. 예상: 계정과목 9, 전표 5, 분개 12, 변경 기록 5
SELECT
    (SELECT COUNT(*) FROM acct.accounts) AS accounts,
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.journal_lines) AS lines,
    (SELECT COUNT(*) FROM acct.entry_change_logs) AS logs;


-- ============================================================
-- 2부. 서비스 계정(bb_app): 거래처 등록, 조회, 수정, 삭제
-- ============================================================
BEGIN;
SET LOCAL ROLE bb_app;  -- 이 트랜잭션이 끝나면 관리자 계정으로 돌아온다

SELECT current_user;  -- 예상: bb_app

-- C: 등록. 우유 납품처를 이름을 잘못 적어 등록하고, 아직 쓰지 않을 거래처도 하나 등록한다.
INSERT INTO acct.partners (company_id, name, business_no)
VALUES
    (1, '다온우요', '444-44-44444'),
    (1, '테스트상회', NULL)
RETURNING partner_id, company_id, name, business_no;

-- U: 수정. 이름 오타를 고친다. bb_app은 이름과 사업자등록번호만 고칠 수 있다.
UPDATE acct.partners
SET name = '다온우유'
WHERE company_id = 1
  AND name = '다온우요'
RETURNING partner_id, name;

-- D: 삭제. 분개에 쓰이지 않은 거래처는 지울 수 있다. 쓰인 거래처는 FK RESTRICT로 막힌다(06 N17).
DELETE FROM acct.partners
WHERE company_id = 1
  AND name = '테스트상회'
RETURNING partner_id, name;

-- R: 조회. 예상: 가나로스터리, 다온우유 2곳
SELECT partner_id, name, business_no
FROM acct.partners
WHERE company_id = 1
ORDER BY partner_id;

COMMIT;

-- 2부 확인. 예상: 거래처 2곳, 지금 역할은 다시 관리자
SELECT
    (SELECT COUNT(*) FROM acct.partners) AS partners,
    current_user AS role_after_commit;
