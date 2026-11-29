-- BalanceBook 05 전표 저장 트랜잭션 테스트
-- 실행 위치: balancebook 데이터베이스, 03_validation.sql이 모두 통과한 뒤
-- 시작 상태: Seed 기준 (전표 4장, 분개 10줄, 생성 기록 4건, 가나카페 10월 마감, 11월 열림)
-- 완료 상태: 시작 상태와 같음. 세 테스트 모두 마지막에 ROLLBACK한다.
-- 근거: Chapter 09 답안 12번 P09-T01(전표 저장)과 12-3 실패 시나리오, Chapter 07 결정 P07-MD03
--
-- T01 정상: 열린 11월에 차대가 맞는 전표를 저장하면 COMMIT 전 검증을 통과한다.
-- T02 실패: 대변을 300,000으로 잘못 넣으면 COMMIT 전 검증에서 오류가 난다.
-- T03 실패: 마감된 10월에 넣으려 하면 아무 행도 들어가지 않고 COMMIT 전 검증에서 오류가 난다.
--
-- 테스트이기 때문에 정상 경로도 COMMIT 대신 ROLLBACK해서 Seed 기준 데이터를 그대로 둔다.
-- T02, T03은 COMMIT 전 검증(DO 블록)에서 일부러 오류가 나야 한다.
-- 오류가 나면 그 블록의 나머지는 실행되지 않으므로, 아래 ROLLBACK부터 따로 실행한다.
-- ROLLBACK해도 IDENTITY 번호는 되돌아가지 않아서, 다시 실행하면 새 전표 번호가 6, 7처럼 늘어난다.

SELECT current_database();

-- 시작 상태 확인: 4 / 10 / 4, 11월은 열림(false)
SELECT
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.journal_lines) AS lines,
    (SELECT COUNT(*) FROM acct.entry_change_logs) AS logs,
    (SELECT is_closed FROM acct.fiscal_periods
     WHERE company_id = 1 AND year_month = '2026-11') AS nov_closed;


-- ============================================================
-- T01 정상: 가나카페 2026-11-05 원두 외상 매입 전표 저장
-- ============================================================
BEGIN;

-- 1. 11월이 열려 있는지 확인하고, 저장하는 동안 마감되지 않도록 그 마감 기간 행을 잠근다.
--    예상: 1행 (2026-11, false)
SELECT period_id, year_month, is_closed
FROM acct.fiscal_periods
WHERE company_id = 1
  AND year_month = '2026-11'
  AND is_closed = false
FOR UPDATE;

-- 2. 전표 1장, 분개 3줄, 생성 기록 1건
--    전표는 열린 마감 기간이 있을 때만 들어가고, 분개와 생성 기록은 방금 만든 전표 번호에만 연결한다.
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
    SELECT entry_id, 4, NULL::INTEGER, 300000, 0 FROM new_entry  -- 원재료 차변
    UNION ALL
    SELECT entry_id, 3, NULL, 30000, 0 FROM new_entry            -- 부가세대급금 차변
    UNION ALL
    SELECT entry_id, 5, 1, 0, 330000 FROM new_entry              -- 외상매입금 대변, 가나로스터리
    RETURNING line_id
)
INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP
FROM new_entry
RETURNING log_id, entry_id;

-- 3. COMMIT 전 검증: 하나라도 어긋나면 오류를 낸다.
DO $$
BEGIN
    -- 기대 영향 행 수: Seed 기준 전표 4, 분개 10, 생성 기록 4에서 1, 3, 1씩 늘어야 한다.
    IF (SELECT COUNT(*) FROM acct.journal_entries) <> 5
       OR (SELECT COUNT(*) FROM acct.journal_lines) <> 13
       OR (SELECT COUNT(*) FROM acct.entry_change_logs) <> 5 THEN
        RAISE EXCEPTION 'COMMIT 중단: 전표, 분개, 생성 기록의 행 수가 기대와 다릅니다.';
    END IF;
    -- 분개가 0줄인 전표도 걸러지도록 LEFT JOIN으로 센다.
    IF EXISTS (
        SELECT 1
        FROM acct.journal_entries AS je
        LEFT JOIN acct.journal_lines AS jl
            ON jl.entry_id = je.entry_id
        WHERE je.company_id = 1
        GROUP BY je.entry_id
        HAVING COUNT(jl.line_id) < 2
            OR SUM(jl.debit_amount) <> SUM(jl.credit_amount)
    ) THEN
        RAISE EXCEPTION 'COMMIT 중단: 분개가 2줄 미만이거나 차변과 대변 합계가 다른 전표가 있습니다.';
    END IF;
    IF EXISTS (
        SELECT 1
        FROM acct.journal_entries AS je
        LEFT JOIN acct.entry_change_logs AS l
            ON l.entry_id = je.entry_id
           AND l.action = '생성'
        WHERE je.company_id = 1
        GROUP BY je.entry_id
        HAVING COUNT(l.log_id) = 0
    ) THEN
        RAISE EXCEPTION 'COMMIT 중단: 생성 기록이 없는 전표가 있습니다.';
    END IF;
END
$$;

-- 4. 트랜잭션 안에서 본 상태. 예상: 5 / 13 / 5, 새 전표 3줄 330,000 / 330,000
SELECT
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.journal_lines) AS lines,
    (SELECT COUNT(*) FROM acct.entry_change_logs) AS logs;

SELECT
    je.entry_id,
    je.entry_date,
    je.description,
    COUNT(jl.line_id) AS line_count,
    SUM(jl.debit_amount) AS debit_total,
    SUM(jl.credit_amount) AS credit_total
FROM acct.journal_entries AS je
JOIN acct.journal_lines AS jl
    ON jl.entry_id = je.entry_id
WHERE je.entry_date = DATE '2026-11-05'
GROUP BY je.entry_id, je.entry_date, je.description;

-- 5. 실제 서비스라면 여기서 COMMIT한다. 테스트이기 때문에 ROLLBACK한다.
ROLLBACK;

-- T01 후 확인. 예상: 4 / 10 / 4, 11월 전표 0장
SELECT
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.journal_lines) AS lines,
    (SELECT COUNT(*) FROM acct.entry_change_logs) AS logs,
    (SELECT COUNT(*) FROM acct.journal_entries
     WHERE entry_date >= DATE '2026-11-01') AS nov_entries;


-- ============================================================
-- T02 실패: 외상매입금 대변을 300,000으로 잘못 입력 (차변 330,000, 대변 300,000)
-- 예상: 분개 3줄은 오류 없이 들어가고, COMMIT 전 검증에서
--       'COMMIT 중단: 분개가 2줄 미만이거나 차변과 대변 합계가 다른 전표가 있습니다.' 오류가 난다.
-- ============================================================
BEGIN;

SELECT period_id, year_month, is_closed
FROM acct.fiscal_periods
WHERE company_id = 1
  AND year_month = '2026-11'
  AND is_closed = false
FOR UPDATE;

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
    SELECT entry_id, 4, NULL::INTEGER, 300000, 0 FROM new_entry  -- 원재료 차변
    UNION ALL
    SELECT entry_id, 3, NULL, 30000, 0 FROM new_entry            -- 부가세대급금 차변
    UNION ALL
    SELECT entry_id, 5, 1, 0, 300000 FROM new_entry              -- 외상매입금 대변을 300,000으로 잘못 입력
    RETURNING line_id
)
INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP
FROM new_entry
RETURNING log_id, entry_id;

DO $$
BEGIN
    IF (SELECT COUNT(*) FROM acct.journal_entries) <> 5
       OR (SELECT COUNT(*) FROM acct.journal_lines) <> 13
       OR (SELECT COUNT(*) FROM acct.entry_change_logs) <> 5 THEN
        RAISE EXCEPTION 'COMMIT 중단: 전표, 분개, 생성 기록의 행 수가 기대와 다릅니다.';
    END IF;
    IF EXISTS (
        SELECT 1
        FROM acct.journal_entries AS je
        LEFT JOIN acct.journal_lines AS jl
            ON jl.entry_id = je.entry_id
        WHERE je.company_id = 1
        GROUP BY je.entry_id
        HAVING COUNT(jl.line_id) < 2
            OR SUM(jl.debit_amount) <> SUM(jl.credit_amount)
    ) THEN
        RAISE EXCEPTION 'COMMIT 중단: 분개가 2줄 미만이거나 차변과 대변 합계가 다른 전표가 있습니다.';
    END IF;
    IF EXISTS (
        SELECT 1
        FROM acct.journal_entries AS je
        LEFT JOIN acct.entry_change_logs AS l
            ON l.entry_id = je.entry_id
           AND l.action = '생성'
        WHERE je.company_id = 1
        GROUP BY je.entry_id
        HAVING COUNT(l.log_id) = 0
    ) THEN
        RAISE EXCEPTION 'COMMIT 중단: 생성 기록이 없는 전표가 있습니다.';
    END IF;
END
$$;

-- 위 DO 블록에서 오류가 나면 여기부터 따로 실행한다.
ROLLBACK;

-- T02 후 확인. 예상: 4 / 10 / 4, 11월 전표 0장
SELECT
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.journal_lines) AS lines,
    (SELECT COUNT(*) FROM acct.entry_change_logs) AS logs,
    (SELECT COUNT(*) FROM acct.journal_entries
     WHERE entry_date >= DATE '2026-11-01') AS nov_entries;


-- ============================================================
-- T03 실패: 이미 마감된 10월(2026-10-28)에 전표를 넣으려 함
-- 예상: 마감 기간 잠금 조회가 0행이고, 전표, 분개, 생성 기록이 모두 0행 들어간다.
--       COMMIT 전 검증에서 'COMMIT 중단: 전표, 분개, 생성 기록의 행 수가 기대와 다릅니다.' 오류가 난다.
-- ============================================================
BEGIN;

-- 예상: 0행 (10월은 is_closed = true)
SELECT period_id, year_month, is_closed
FROM acct.fiscal_periods
WHERE company_id = 1
  AND year_month = '2026-10'
  AND is_closed = false
FOR UPDATE;

-- 예상: 0행 (전표가 들어가지 않아서 분개와 생성 기록도 0행)
WITH new_entry AS (
    INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
    SELECT company_id, 1, DATE '2026-10-28', '원두 외상 매입'
    FROM acct.fiscal_periods
    WHERE company_id = 1
      AND year_month = '2026-10'
      AND is_closed = false
    RETURNING entry_id
),
new_lines AS (
    INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
    SELECT entry_id, 4, NULL::INTEGER, 300000, 0 FROM new_entry  -- 원재료 차변
    UNION ALL
    SELECT entry_id, 3, NULL, 30000, 0 FROM new_entry            -- 부가세대급금 차변
    UNION ALL
    SELECT entry_id, 5, 1, 0, 330000 FROM new_entry              -- 외상매입금 대변, 가나로스터리
    RETURNING line_id
)
INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP
FROM new_entry
RETURNING log_id, entry_id;

DO $$
BEGIN
    IF (SELECT COUNT(*) FROM acct.journal_entries) <> 5
       OR (SELECT COUNT(*) FROM acct.journal_lines) <> 13
       OR (SELECT COUNT(*) FROM acct.entry_change_logs) <> 5 THEN
        RAISE EXCEPTION 'COMMIT 중단: 전표, 분개, 생성 기록의 행 수가 기대와 다릅니다.';
    END IF;
    IF EXISTS (
        SELECT 1
        FROM acct.journal_entries AS je
        LEFT JOIN acct.journal_lines AS jl
            ON jl.entry_id = je.entry_id
        WHERE je.company_id = 1
        GROUP BY je.entry_id
        HAVING COUNT(jl.line_id) < 2
            OR SUM(jl.debit_amount) <> SUM(jl.credit_amount)
    ) THEN
        RAISE EXCEPTION 'COMMIT 중단: 분개가 2줄 미만이거나 차변과 대변 합계가 다른 전표가 있습니다.';
    END IF;
    IF EXISTS (
        SELECT 1
        FROM acct.journal_entries AS je
        LEFT JOIN acct.entry_change_logs AS l
            ON l.entry_id = je.entry_id
           AND l.action = '생성'
        WHERE je.company_id = 1
        GROUP BY je.entry_id
        HAVING COUNT(l.log_id) = 0
    ) THEN
        RAISE EXCEPTION 'COMMIT 중단: 생성 기록이 없는 전표가 있습니다.';
    END IF;
END
$$;

-- 위 DO 블록에서 오류가 나면 여기부터 따로 실행한다.
ROLLBACK;


-- ============================================================
-- 최종 확인: 세 테스트 후에도 Seed 기준 상태 그대로인가?
-- 예상: 4 / 10 / 4, 11월 전표 0장, 10월 마감(true), 11월 열림(false)
-- ============================================================
SELECT
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.journal_lines) AS lines,
    (SELECT COUNT(*) FROM acct.entry_change_logs) AS logs,
    (SELECT COUNT(*) FROM acct.journal_entries
     WHERE entry_date >= DATE '2026-11-01') AS nov_entries,
    (SELECT is_closed FROM acct.fiscal_periods
     WHERE company_id = 1 AND year_month = '2026-10') AS oct_closed,
    (SELECT is_closed FROM acct.fiscal_periods
     WHERE company_id = 1 AND year_month = '2026-11') AS nov_closed;
