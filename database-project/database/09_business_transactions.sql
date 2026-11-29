-- BalanceBook 09 업무 트랜잭션: 전표 저장, 역분개, 정정, 증빙 등록, 월 마감
-- 실행 위치: balancebook 데이터베이스, 08_final_seed.sql 실행 후
-- 시작 상태: 전표 5장(10월 4장, 기초 잔액 이관 1장), 10월 마감, 11월 열림
-- 완료 상태: 전표 12장, 분개 29줄, 증빙 5건, 변경 기록 13건, 11월 마감, 12월 열림
-- 근거: Chapter 09 P09-T01(전표 저장), 중간 보고서 6절 문제점 1, 3, 5
--
-- 모든 트랜잭션은 서비스 계정(bb_app)으로 실행한다. SET LOCAL ROLE은 COMMIT이나 ROLLBACK 때 끝난다.
-- 중간 보고서와 달라진 점
--   1) COMMIT 전 검사를 07의 acct.check_entry() 함수로 바꾸어, 테이블 전체가 아니라 방금 저장한 전표 한 장만 본다.
--   2) 다른 사업자의 거래처, 역분개가 원래 전표와 반대로 같은지도 검사한다.
--   3) 방금 만든 전표 번호는 임시 테이블 saved_entry에 적어 두고 COMMIT 때 지운다(ON COMMIT DROP).
-- 중간에 오류가 나면 그 블록은 COMMIT되지 않는다. 오류가 나면 ROLLBACK;을 실행하고 멈춘다.

SELECT current_database();

DO $$
BEGIN
    IF current_database() <> 'balancebook' THEN
        RAISE EXCEPTION '실행 중단: 현재 데이터베이스는 %입니다.', current_database();
    END IF;
    IF NOT EXISTS (SELECT 1 FROM acct.accounts WHERE code = '331') THEN
        RAISE EXCEPTION '실행 중단: 08_final_seed.sql을 먼저 실행하세요.';
    END IF;
    IF EXISTS (SELECT 1 FROM acct.journal_entries WHERE entry_date >= DATE '2026-11-01') THEN
        RAISE EXCEPTION '실행 중단: 11월 전표가 이미 있습니다. 09는 이미 실행되었습니다.';
    END IF;
END
$$;

-- 시작 상태. 예상: 5 / 12 / 5 / 1, 11월 열림(false)
SELECT
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.journal_lines) AS lines,
    (SELECT COUNT(*) FROM acct.entry_change_logs) AS logs,
    (SELECT COUNT(*) FROM acct.evidences) AS evidences,
    (SELECT is_closed FROM acct.fiscal_periods
     WHERE company_id = 1 AND year_month = '2026-11') AS nov_closed;

-- ============================================================
-- S01 전표 저장: 원두 외상 매입 (11/05, 김가나)
-- Chapter 09 P09-T01과 같은 거래. 중간 보고서 05에서는 ROLLBACK했고 이번에는 COMMIT한다.
-- ============================================================
BEGIN;
SET LOCAL ROLE bb_app;
CREATE TEMP TABLE saved_entry (entry_id INTEGER) ON COMMIT DROP;

-- 1. 전표일자의 달(2026-11)이 열려 있는지 확인하고, 저장하는 동안 마감되지 않도록 잠근다. 예상: 1행
SELECT period_id, year_month, is_closed
FROM acct.fiscal_periods
WHERE company_id = 1
  AND year_month = '2026-11'
  AND is_closed = false
FOR UPDATE;

-- 2. 열린 기간이 있을 때만 전표 1장을 넣고, 그 전표 번호로 분개와 생성 기록을 넣는다.
--    분개는 계정코드와 거래처 이름으로 적고, 번호는 JOIN으로 찾는다.
WITH new_entry AS (
    INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
    SELECT company_id, 1, DATE '2026-11-05', '원두 외상 매입'
    FROM acct.fiscal_periods
    WHERE company_id = 1
      AND year_month = '2026-11'
      AND is_closed = false
    RETURNING entry_id
),
new_lines AS (
    INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
    SELECT e.entry_id, a.account_id, p.partner_id, v.debit_amount, v.credit_amount
    FROM new_entry AS e
    CROSS JOIN (VALUES
        ('153', NULL, 300000, 0),  -- 원재료 차변
        ('135', NULL, 30000, 0),  -- 부가세대급금 차변
        ('251', '가나로스터리', 0, 330000)   -- 외상매입금 대변
    ) AS v (account_code, partner_name, debit_amount, credit_amount)
    JOIN acct.accounts AS a
        ON a.code = v.account_code
    LEFT JOIN acct.partners AS p
        ON p.name = v.partner_name
),
new_log AS (
    INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
    SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP
    FROM new_entry
)
INSERT INTO saved_entry (entry_id)
SELECT entry_id FROM new_entry;

-- 3. COMMIT 전 검사: 방금 저장한 전표 한 장만 검사한다. 예상: 통과
SELECT entry_id, acct.check_entry(entry_id) AS result
FROM saved_entry
UNION ALL
SELECT NULL, acct.check_entry(NULL)
WHERE NOT EXISTS (SELECT 1 FROM saved_entry);

COMMIT;

-- ============================================================
-- S02 역분개: 10월 임차료 전표 정정 (11/10, 김가나)
-- 10/25 임차료 전표를 1,000,000으로 입력했는데 실제 지급액은 900,000이었다.
-- 10월은 마감되어 고칠 수 없기 때문에, 열린 11월에 원래 전표를 반대로 적은 역분개 전표를 넣고(S02) 바른 전표를 다시 넣는다(S03).
-- ============================================================
BEGIN;
SET LOCAL ROLE bb_app;
CREATE TEMP TABLE saved_entry (entry_id INTEGER) ON COMMIT DROP;

-- 1. 11월 잠금. 예상: 1행
SELECT period_id, year_month, is_closed
FROM acct.fiscal_periods
WHERE company_id = 1
  AND year_month = '2026-11'
  AND is_closed = false
FOR UPDATE;

-- 2. 원래 전표를 찾아 역분개 전표를 넣는다.
--    분개는 원래 전표의 분개를 그대로 가져와 차변과 대변 금액을 바꿔 넣는다(INSERT ... SELECT).
--    변경 기록은 새 전표에 '생성', 원래 전표에 '역분개'를 남긴다.
WITH original AS (
    SELECT entry_id, company_id
    FROM acct.journal_entries
    WHERE company_id = 1
      AND entry_date = DATE '2026-10-25'
      AND description = '10월 임차료 지급'
),
new_entry AS (
    INSERT INTO acct.journal_entries (company_id, created_by, reversal_of_entry_id, entry_date, description)
    SELECT o.company_id, 1, o.entry_id, DATE '2026-11-10', '10월 임차료 지급 역분개'
    FROM original AS o
    JOIN acct.fiscal_periods AS fp
        ON fp.company_id = o.company_id
       AND fp.year_month = '2026-11'
       AND fp.is_closed = false
    RETURNING entry_id, reversal_of_entry_id
),
new_lines AS (
    INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
    SELECT n.entry_id, jl.account_id, jl.partner_id, jl.credit_amount, jl.debit_amount
    FROM new_entry AS n
    JOIN acct.journal_lines AS jl
        ON jl.entry_id = n.reversal_of_entry_id
),
new_log AS (
    INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
    SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP FROM new_entry
    UNION ALL
    SELECT reversal_of_entry_id, 1, '역분개', CURRENT_TIMESTAMP FROM new_entry
)
INSERT INTO saved_entry (entry_id)
SELECT entry_id FROM new_entry;

-- 3. COMMIT 전 검사. 규칙 5(원래 전표와 차변, 대변이 정확히 반대)도 함께 본다. 예상: 통과
SELECT entry_id, acct.check_entry(entry_id) AS result
FROM saved_entry
UNION ALL
SELECT NULL, acct.check_entry(NULL)
WHERE NOT EXISTS (SELECT 1 FROM saved_entry);

COMMIT;

-- ============================================================
-- S03 정정 전표: 10월 임차료 바른 금액 (11/10, 김가나)
-- ============================================================
BEGIN;
SET LOCAL ROLE bb_app;
CREATE TEMP TABLE saved_entry (entry_id INTEGER) ON COMMIT DROP;

-- 1. 전표일자의 달(2026-11)이 열려 있는지 확인하고, 저장하는 동안 마감되지 않도록 잠근다. 예상: 1행
SELECT period_id, year_month, is_closed
FROM acct.fiscal_periods
WHERE company_id = 1
  AND year_month = '2026-11'
  AND is_closed = false
FOR UPDATE;

-- 2. 열린 기간이 있을 때만 전표 1장을 넣고, 그 전표 번호로 분개와 생성 기록을 넣는다.
--    분개는 계정코드와 거래처 이름으로 적고, 번호는 JOIN으로 찾는다.
WITH new_entry AS (
    INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
    SELECT company_id, 1, DATE '2026-11-10', '10월 임차료 지급 정정'
    FROM acct.fiscal_periods
    WHERE company_id = 1
      AND year_month = '2026-11'
      AND is_closed = false
    RETURNING entry_id
),
new_lines AS (
    INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
    SELECT e.entry_id, a.account_id, p.partner_id, v.debit_amount, v.credit_amount
    FROM new_entry AS e
    CROSS JOIN (VALUES
        ('819', NULL, 900000, 0),  -- 임차료 차변
        ('103', NULL, 0, 900000)   -- 보통예금 대변
    ) AS v (account_code, partner_name, debit_amount, credit_amount)
    JOIN acct.accounts AS a
        ON a.code = v.account_code
    LEFT JOIN acct.partners AS p
        ON p.name = v.partner_name
),
new_log AS (
    INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
    SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP
    FROM new_entry
)
INSERT INTO saved_entry (entry_id)
SELECT entry_id FROM new_entry;

-- 3. COMMIT 전 검사: 방금 저장한 전표 한 장만 검사한다. 예상: 통과
SELECT entry_id, acct.check_entry(entry_id) AS result
FROM saved_entry
UNION ALL
SELECT NULL, acct.check_entry(NULL)
WHERE NOT EXISTS (SELECT 1 FROM saved_entry);

COMMIT;

-- ============================================================
-- S04 전표 저장: 우유 외상 매입 (11/12, 김가나)
-- ============================================================
BEGIN;
SET LOCAL ROLE bb_app;
CREATE TEMP TABLE saved_entry (entry_id INTEGER) ON COMMIT DROP;

-- 1. 전표일자의 달(2026-11)이 열려 있는지 확인하고, 저장하는 동안 마감되지 않도록 잠근다. 예상: 1행
SELECT period_id, year_month, is_closed
FROM acct.fiscal_periods
WHERE company_id = 1
  AND year_month = '2026-11'
  AND is_closed = false
FOR UPDATE;

-- 2. 열린 기간이 있을 때만 전표 1장을 넣고, 그 전표 번호로 분개와 생성 기록을 넣는다.
--    분개는 계정코드와 거래처 이름으로 적고, 번호는 JOIN으로 찾는다.
WITH new_entry AS (
    INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
    SELECT company_id, 1, DATE '2026-11-12', '우유 외상 매입'
    FROM acct.fiscal_periods
    WHERE company_id = 1
      AND year_month = '2026-11'
      AND is_closed = false
    RETURNING entry_id
),
new_lines AS (
    INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
    SELECT e.entry_id, a.account_id, p.partner_id, v.debit_amount, v.credit_amount
    FROM new_entry AS e
    CROSS JOIN (VALUES
        ('153', NULL, 100000, 0),  -- 원재료 차변
        ('135', NULL, 10000, 0),  -- 부가세대급금 차변
        ('251', '다온우유', 0, 110000)   -- 외상매입금 대변, 08에서 등록한 거래처
    ) AS v (account_code, partner_name, debit_amount, credit_amount)
    JOIN acct.accounts AS a
        ON a.code = v.account_code
    LEFT JOIN acct.partners AS p
        ON p.name = v.partner_name
),
new_log AS (
    INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
    SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP
    FROM new_entry
)
INSERT INTO saved_entry (entry_id)
SELECT entry_id FROM new_entry;

-- 3. COMMIT 전 검사: 방금 저장한 전표 한 장만 검사한다. 예상: 통과
SELECT entry_id, acct.check_entry(entry_id) AS result
FROM saved_entry
UNION ALL
SELECT NULL, acct.check_entry(NULL)
WHERE NOT EXISTS (SELECT 1 FROM saved_entry);

COMMIT;

-- ============================================================
-- S05 전표 저장: 11월 상반기 매출 입금 (11/15, 김가나)
-- ============================================================
BEGIN;
SET LOCAL ROLE bb_app;
CREATE TEMP TABLE saved_entry (entry_id INTEGER) ON COMMIT DROP;

-- 1. 전표일자의 달(2026-11)이 열려 있는지 확인하고, 저장하는 동안 마감되지 않도록 잠근다. 예상: 1행
SELECT period_id, year_month, is_closed
FROM acct.fiscal_periods
WHERE company_id = 1
  AND year_month = '2026-11'
  AND is_closed = false
FOR UPDATE;

-- 2. 열린 기간이 있을 때만 전표 1장을 넣고, 그 전표 번호로 분개와 생성 기록을 넣는다.
--    분개는 계정코드와 거래처 이름으로 적고, 번호는 JOIN으로 찾는다.
WITH new_entry AS (
    INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
    SELECT company_id, 1, DATE '2026-11-15', '11월 상반기 매출 입금'
    FROM acct.fiscal_periods
    WHERE company_id = 1
      AND year_month = '2026-11'
      AND is_closed = false
    RETURNING entry_id
),
new_lines AS (
    INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
    SELECT e.entry_id, a.account_id, p.partner_id, v.debit_amount, v.credit_amount
    FROM new_entry AS e
    CROSS JOIN (VALUES
        ('103', NULL, 2200000, 0),  -- 보통예금 차변
        ('401', NULL, 0, 2000000),  -- 매출 대변
        ('255', NULL, 0, 200000)   -- 부가세예수금 대변
    ) AS v (account_code, partner_name, debit_amount, credit_amount)
    JOIN acct.accounts AS a
        ON a.code = v.account_code
    LEFT JOIN acct.partners AS p
        ON p.name = v.partner_name
),
new_log AS (
    INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
    SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP
    FROM new_entry
)
INSERT INTO saved_entry (entry_id)
SELECT entry_id FROM new_entry;

-- 3. COMMIT 전 검사: 방금 저장한 전표 한 장만 검사한다. 예상: 통과
SELECT entry_id, acct.check_entry(entry_id) AS result
FROM saved_entry
UNION ALL
SELECT NULL, acct.check_entry(NULL)
WHERE NOT EXISTS (SELECT 1 FROM saved_entry);

COMMIT;

-- ============================================================
-- S06 전표 저장: 외상매입금 지급 (11/20, 김가나)
-- ============================================================
BEGIN;
SET LOCAL ROLE bb_app;
CREATE TEMP TABLE saved_entry (entry_id INTEGER) ON COMMIT DROP;

-- 1. 전표일자의 달(2026-11)이 열려 있는지 확인하고, 저장하는 동안 마감되지 않도록 잠근다. 예상: 1행
SELECT period_id, year_month, is_closed
FROM acct.fiscal_periods
WHERE company_id = 1
  AND year_month = '2026-11'
  AND is_closed = false
FOR UPDATE;

-- 2. 열린 기간이 있을 때만 전표 1장을 넣고, 그 전표 번호로 분개와 생성 기록을 넣는다.
--    분개는 계정코드와 거래처 이름으로 적고, 번호는 JOIN으로 찾는다.
WITH new_entry AS (
    INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
    SELECT company_id, 1, DATE '2026-11-20', '외상매입금 지급'
    FROM acct.fiscal_periods
    WHERE company_id = 1
      AND year_month = '2026-11'
      AND is_closed = false
    RETURNING entry_id
),
new_lines AS (
    INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
    SELECT e.entry_id, a.account_id, p.partner_id, v.debit_amount, v.credit_amount
    FROM new_entry AS e
    CROSS JOIN (VALUES
        ('251', '가나로스터리', 330000, 0),  -- 외상매입금 차변, 10/09 매입분
        ('103', NULL, 0, 330000)   -- 보통예금 대변
    ) AS v (account_code, partner_name, debit_amount, credit_amount)
    JOIN acct.accounts AS a
        ON a.code = v.account_code
    LEFT JOIN acct.partners AS p
        ON p.name = v.partner_name
),
new_log AS (
    INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
    SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP
    FROM new_entry
)
INSERT INTO saved_entry (entry_id)
SELECT entry_id FROM new_entry;

-- 3. COMMIT 전 검사: 방금 저장한 전표 한 장만 검사한다. 예상: 통과
SELECT entry_id, acct.check_entry(entry_id) AS result
FROM saved_entry
UNION ALL
SELECT NULL, acct.check_entry(NULL)
WHERE NOT EXISTS (SELECT 1 FROM saved_entry);

COMMIT;

-- ============================================================
-- S07 전표 저장: 11월 임차료 지급 (11/25, 김가나)
-- ============================================================
BEGIN;
SET LOCAL ROLE bb_app;
CREATE TEMP TABLE saved_entry (entry_id INTEGER) ON COMMIT DROP;

-- 1. 전표일자의 달(2026-11)이 열려 있는지 확인하고, 저장하는 동안 마감되지 않도록 잠근다. 예상: 1행
SELECT period_id, year_month, is_closed
FROM acct.fiscal_periods
WHERE company_id = 1
  AND year_month = '2026-11'
  AND is_closed = false
FOR UPDATE;

-- 2. 열린 기간이 있을 때만 전표 1장을 넣고, 그 전표 번호로 분개와 생성 기록을 넣는다.
--    분개는 계정코드와 거래처 이름으로 적고, 번호는 JOIN으로 찾는다.
WITH new_entry AS (
    INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
    SELECT company_id, 1, DATE '2026-11-25', '11월 임차료 지급'
    FROM acct.fiscal_periods
    WHERE company_id = 1
      AND year_month = '2026-11'
      AND is_closed = false
    RETURNING entry_id
),
new_lines AS (
    INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
    SELECT e.entry_id, a.account_id, p.partner_id, v.debit_amount, v.credit_amount
    FROM new_entry AS e
    CROSS JOIN (VALUES
        ('819', NULL, 900000, 0),  -- 임차료 차변
        ('103', NULL, 0, 900000)   -- 보통예금 대변
    ) AS v (account_code, partner_name, debit_amount, credit_amount)
    JOIN acct.accounts AS a
        ON a.code = v.account_code
    LEFT JOIN acct.partners AS p
        ON p.name = v.partner_name
),
new_log AS (
    INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
    SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP
    FROM new_entry
)
INSERT INTO saved_entry (entry_id)
SELECT entry_id FROM new_entry;

-- 3. COMMIT 전 검사: 방금 저장한 전표 한 장만 검사한다. 예상: 통과
SELECT entry_id, acct.check_entry(entry_id) AS result
FROM saved_entry
UNION ALL
SELECT NULL, acct.check_entry(NULL)
WHERE NOT EXISTS (SELECT 1 FROM saved_entry);

COMMIT;

-- ============================================================
-- S08 증빙 등록 (김가나)
-- 11월 임차료 세금계산서는 부가세 포함 990,000인데 전표는 900,000이다.
-- 증빙 금액은 저장 단계에서 막지 않고(Q3), 10_final_queries.sql의 검토 목록으로 찾는다.
-- ============================================================
BEGIN;
SET LOCAL ROLE bb_app;

-- 예상: 4행
INSERT INTO acct.evidences (entry_id, evidence_type, issue_date, amount)
SELECT je.entry_id, v.evidence_type, v.issue_date, v.amount
FROM (VALUES
    (DATE '2026-11-05', '원두 외상 매입', '세금계산서', DATE '2026-11-05', 330000),
    (DATE '2026-11-12', '우유 외상 매입', '세금계산서', DATE '2026-11-12', 110000),
    (DATE '2026-11-15', '11월 상반기 매출 입금', '카드매출전표', DATE '2026-11-15', 2200000),
    (DATE '2026-11-25', '11월 임차료 지급', '세금계산서', DATE '2026-11-25', 990000)
) AS v (entry_date, description, evidence_type, issue_date, amount)
JOIN acct.journal_entries AS je
    ON je.company_id = 1
   AND je.entry_date = v.entry_date
   AND je.description = v.description
RETURNING evidence_id, entry_id, evidence_type, amount;

DO $$
BEGIN
    IF (SELECT COUNT(*) FROM acct.evidences) <> 5 THEN
        RAISE EXCEPTION 'COMMIT 중단: 증빙이 5건이 아닙니다.';
    END IF;
END
$$;

COMMIT;

-- ============================================================
-- S09 11월 마감 (11/30, 검토자 이세무)
-- 11월 전표를 모두 다시 검사한 뒤 마감하고, 12월 마감 기간을 연다.
-- ============================================================
BEGIN;
SET LOCAL ROLE bb_app;

-- 1. 11월 잠금. 마감하는 동안 다른 사람이 11월에 전표를 넣지 못한다. 예상: 1행
SELECT period_id, year_month, is_closed
FROM acct.fiscal_periods
WHERE company_id = 1
  AND year_month = '2026-11'
  AND is_closed = false
FOR UPDATE;

-- 2. 11월 전표를 모두 검사한다. 하나라도 규칙에 맞지 않으면 오류가 나서 마감되지 않는다. 예상: 7행 모두 통과
SELECT
    je.entry_id,
    je.entry_date,
    je.description,
    acct.check_entry(je.entry_id) AS result
FROM acct.journal_entries AS je
WHERE je.company_id = 1
  AND to_char(je.entry_date, 'YYYY-MM') = '2026-11'
ORDER BY je.entry_date, je.entry_id;

-- 3. 마감. 열린 상태일 때만 바꾼다. 예상: 1행
UPDATE acct.fiscal_periods
SET is_closed = true,
    closed_by = 2
WHERE company_id = 1
  AND year_month = '2026-11'
  AND is_closed = false
RETURNING period_id, year_month, is_closed, closed_by;

-- 4. 다음 달 마감 기간을 연다. 예상: 1행
INSERT INTO acct.fiscal_periods (company_id, year_month, is_closed, closed_by)
VALUES (1, '2026-12', false, NULL)
RETURNING period_id, year_month, is_closed;

-- 5. COMMIT 전 확인
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM acct.fiscal_periods
        WHERE company_id = 1 AND year_month = '2026-11' AND is_closed = true AND closed_by = 2
    ) OR NOT EXISTS (
        SELECT 1 FROM acct.fiscal_periods
        WHERE company_id = 1 AND year_month = '2026-12' AND is_closed = false
    ) THEN
        RAISE EXCEPTION 'COMMIT 중단: 마감 결과가 기대와 다릅니다.';
    END IF;
END
$$;

COMMIT;

-- ============================================================
-- 최종 확인. 예상: 전표 12, 분개 29, 변경 기록 13, 증빙 5, 마감 기간 3
--               10월 마감, 11월 마감, 12월 열림, 지금 역할은 관리자
-- ============================================================
SELECT
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.journal_lines) AS lines,
    (SELECT COUNT(*) FROM acct.entry_change_logs) AS logs,
    (SELECT COUNT(*) FROM acct.evidences) AS evidences,
    (SELECT COUNT(*) FROM acct.fiscal_periods) AS periods,
    current_user AS role_now;

SELECT year_month, is_closed, closed_by
FROM acct.fiscal_periods
WHERE company_id = 1
ORDER BY year_month;
