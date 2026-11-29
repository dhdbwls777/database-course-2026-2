-- BalanceBook 12 대량 데이터 인덱스 전후 비교
-- 실행 위치: balancebook 데이터베이스, 11_final_tests.sql 실행 후 (관리자 계정으로 실행)
-- 시작 상태: 전표 12장, 인덱스 idx_journal_lines_entry_id 있음(07)
-- 완료 상태: 대량 데이터는 ROLLBACK으로 모두 사라진다. 비교 결과에 따라 마지막에 인덱스 1개를 추가한다.
-- 근거: Chapter 10 답안 13~14번 (P10-Q01 전표 목록, P10-Q02 전표 상세, 운영 가정 사업자 100곳, 월 100장, 12개월)
--
-- 실행 방법: 파일 전체를 Alt + X로 한 번에 실행한다. 데이터를 넣는 데 몇 초 걸린다.
-- 한 트랜잭션 안에서 대량 데이터를 넣고 비교한 뒤 ROLLBACK하기 때문에 기준 데이터는 바뀌지 않는다.
-- 비교를 위해 트랜잭션 안에서 07의 인덱스를 잠시 지웠다가 다시 만든다. ROLLBACK하면 원래대로 돌아온다.

SELECT current_database();
SELECT version();  -- 실행 계획과 오류 코드는 버전마다 다를 수 있어서 버전을 같이 남긴다

BEGIN;

-- 1. 인덱스가 없는 상태로 만든다 (07에서 만든 인덱스를 이 트랜잭션 안에서만 지움)
DROP INDEX acct.idx_journal_lines_entry_id;

-- 2. 운영 가정 데이터: 사업자 100곳 x 전표 1,200장(1년) = 전표 120,000장, 분개 360,000줄
INSERT INTO acct.companies (name, business_no)
SELECT '대량시험 ' || lpad(g::TEXT, 3, '0'), 'BULK-' || lpad(g::TEXT, 3, '0')
FROM generate_series(1, 100) AS g;

INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
SELECT c.company_id, 1, DATE '2026-01-01' + (g % 365), '대량시험 매입'
FROM acct.companies AS c
CROSS JOIN generate_series(1, 1200) AS g
WHERE c.business_no LIKE 'BULK-%';

INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
SELECT je.entry_id, a.account_id, NULL, v.debit_amount, v.credit_amount
FROM acct.journal_entries AS je
JOIN acct.companies AS c
    ON c.company_id = je.company_id
CROSS JOIN (VALUES
    ('153', 10000, 0),
    ('135', 1000, 0),
    ('251', 0, 11000)
) AS v (account_code, debit_amount, credit_amount)
JOIN acct.accounts AS a
    ON a.code = v.account_code
WHERE c.business_no LIKE 'BULK-%';

-- 통계를 새로 모아 실행 계획이 대량 데이터를 반영하게 한다.
ANALYZE acct.companies;
ANALYZE acct.journal_entries;
ANALYZE acct.journal_lines;

-- 비교할 대상: 대량시험 사업자 50번과 그 사업자의 첫 전표. 번호를 임시 테이블에 적어 두고 아래 조회에서 쓴다.
CREATE TEMP TABLE bulk_target ON COMMIT DROP AS
SELECT
    c.company_id,
    (SELECT MIN(je.entry_id) FROM acct.journal_entries AS je WHERE je.company_id = c.company_id) AS entry_id
FROM acct.companies AS c
WHERE c.business_no = 'BULK-050';

ANALYZE bulk_target;

SELECT * FROM bulk_target;

-- 데이터 규모. 예상: 사업자 102, 전표 120,012, 분개 360,029
SELECT
    (SELECT COUNT(*) FROM acct.companies) AS companies,
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.journal_lines) AS lines;

-- 3. 결과를 비교하려고 인덱스 전 결과를 임시 테이블에 저장한다 (트랜잭션이 끝나면 사라짐)
CREATE TEMP TABLE q01_before ON COMMIT DROP AS
SELECT je.entry_id, je.entry_date, COUNT(jl.line_id) AS line_count,
       SUM(jl.debit_amount) AS debit_total, SUM(jl.credit_amount) AS credit_total
FROM acct.journal_entries AS je
LEFT JOIN acct.journal_lines AS jl
    ON jl.entry_id = je.entry_id
WHERE je.company_id = (SELECT company_id FROM bulk_target)
  AND je.entry_date BETWEEN DATE '2026-10-01' AND DATE '2026-10-31'
GROUP BY je.entry_id, je.entry_date;

CREATE TEMP TABLE q02_before ON COMMIT DROP AS
SELECT jl.line_id, a.code, jl.debit_amount, jl.credit_amount
FROM acct.journal_lines AS jl
JOIN acct.accounts AS a
    ON a.account_id = jl.account_id
WHERE jl.entry_id = (SELECT entry_id FROM bulk_target);

-- 4. 인덱스 전 실행 계획
-- Q01 전표 목록: 사업자 한 곳의 10월 전표와 전표별 차대 합계 (120,000장 중 약 100장, 0.08%)
-- 예상: journal_entries Seq Scan, journal_lines Seq Scan
EXPLAIN (ANALYZE, BUFFERS)
SELECT je.entry_id, je.entry_date, je.description,
       COUNT(jl.line_id) AS line_count,
       SUM(jl.debit_amount) AS debit_total,
       SUM(jl.credit_amount) AS credit_total
FROM acct.journal_entries AS je
LEFT JOIN acct.journal_lines AS jl
    ON jl.entry_id = je.entry_id
WHERE je.company_id = (SELECT company_id FROM bulk_target)
  AND je.entry_date BETWEEN DATE '2026-10-01' AND DATE '2026-10-31'
GROUP BY je.entry_id, je.entry_date, je.description
ORDER BY je.entry_date, je.entry_id;

-- Q02 전표 상세: 전표 한 장의 분개 3줄 (360,000줄 중 3줄)
-- 예상: journal_lines Seq Scan
EXPLAIN (ANALYZE, BUFFERS)
SELECT jl.line_id, a.code, a.name, jl.debit_amount, jl.credit_amount
FROM acct.journal_lines AS jl
JOIN acct.accounts AS a
    ON a.account_id = jl.account_id
WHERE jl.entry_id = (SELECT entry_id FROM bulk_target)
ORDER BY jl.line_id;

-- 5. 인덱스 2개를 만든다
--    idx_journal_lines_entry_id: 07에서 만든 것과 같다 (Q01의 JOIN, Q02의 WHERE)
--    idx_journal_entries_company_date: Chapter 10에서 보류한 후보 (Q01의 사업자와 기간 조건)
CREATE INDEX idx_journal_lines_entry_id
    ON acct.journal_lines (entry_id);
CREATE INDEX idx_journal_entries_company_date
    ON acct.journal_entries (company_id, entry_date);

ANALYZE acct.journal_entries;
ANALYZE acct.journal_lines;

-- 6. 인덱스 후 실행 계획
-- 예상: Q01 Index Scan 또는 Bitmap Index Scan(idx_journal_entries_company_date) + idx_journal_lines_entry_id
EXPLAIN (ANALYZE, BUFFERS)
SELECT je.entry_id, je.entry_date, je.description,
       COUNT(jl.line_id) AS line_count,
       SUM(jl.debit_amount) AS debit_total,
       SUM(jl.credit_amount) AS credit_total
FROM acct.journal_entries AS je
LEFT JOIN acct.journal_lines AS jl
    ON jl.entry_id = je.entry_id
WHERE je.company_id = (SELECT company_id FROM bulk_target)
  AND je.entry_date BETWEEN DATE '2026-10-01' AND DATE '2026-10-31'
GROUP BY je.entry_id, je.entry_date, je.description
ORDER BY je.entry_date, je.entry_id;

-- 예상: Q02 Index Scan 또는 Bitmap Index Scan(idx_journal_lines_entry_id)
EXPLAIN (ANALYZE, BUFFERS)
SELECT jl.line_id, a.code, a.name, jl.debit_amount, jl.credit_amount
FROM acct.journal_lines AS jl
JOIN acct.accounts AS a
    ON a.account_id = jl.account_id
WHERE jl.entry_id = (SELECT entry_id FROM bulk_target)
ORDER BY jl.line_id;

-- 7. 인덱스는 결과를 바꾸면 안 된다. 인덱스 전후 결과의 차이를 센다. 예상: 행 수 같음, 차이 0 / 0
SELECT
    (SELECT COUNT(*) FROM q01_before) AS q01_rows_before,
    (SELECT COUNT(*) FROM (
        SELECT je.entry_id, je.entry_date, COUNT(jl.line_id),
               SUM(jl.debit_amount), SUM(jl.credit_amount)
        FROM acct.journal_entries AS je
        LEFT JOIN acct.journal_lines AS jl ON jl.entry_id = je.entry_id
        WHERE je.company_id = (SELECT company_id FROM bulk_target)
          AND je.entry_date BETWEEN DATE '2026-10-01' AND DATE '2026-10-31'
        GROUP BY je.entry_id, je.entry_date
    ) AS t) AS q01_rows_after,
    (SELECT COUNT(*) FROM (
        (SELECT * FROM q01_before
         EXCEPT
         SELECT je.entry_id, je.entry_date, COUNT(jl.line_id),
                SUM(jl.debit_amount), SUM(jl.credit_amount)
         FROM acct.journal_entries AS je
         LEFT JOIN acct.journal_lines AS jl ON jl.entry_id = je.entry_id
         WHERE je.company_id = (SELECT company_id FROM bulk_target)
           AND je.entry_date BETWEEN DATE '2026-10-01' AND DATE '2026-10-31'
         GROUP BY je.entry_id, je.entry_date)
    ) AS t) AS q01_diff,
    (SELECT COUNT(*) FROM (
        (SELECT * FROM q02_before
         EXCEPT
         SELECT jl.line_id, a.code, jl.debit_amount, jl.credit_amount
         FROM acct.journal_lines AS jl
         JOIN acct.accounts AS a ON a.account_id = jl.account_id
         WHERE jl.entry_id = (SELECT entry_id FROM bulk_target))
    ) AS t) AS q02_diff;

-- 8. 인덱스 크기: 쓰기와 저장 비용도 함께 본다
SELECT
    indexrelname AS index_name,
    pg_size_pretty(pg_relation_size(indexrelid)) AS index_size
FROM pg_stat_user_indexes
WHERE schemaname = 'acct'
  AND indexrelname IN ('idx_journal_lines_entry_id', 'idx_journal_entries_company_date');

-- 9. 대량 데이터와 이 트랜잭션의 인덱스 변경을 모두 되돌린다.
ROLLBACK;

-- 10. 비교 결과에 따라 idx_journal_entries_company_date를 실제로 적용한다.
--     전표 목록은 사업자와 기간으로 찾는 화면이라 사업자가 늘수록 가장 자주, 가장 넓게 읽는 조회다.
CREATE INDEX IF NOT EXISTS idx_journal_entries_company_date
    ON acct.journal_entries (company_id, entry_date);

-- 최종 확인. 예상: 전표 12장, 사업자 2곳, 업무 인덱스 2개
SELECT
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.companies) AS companies,
    (SELECT string_agg(indexname, ', ' ORDER BY indexname) FROM pg_indexes
     WHERE schemaname = 'acct' AND indexname LIKE 'idx_%') AS business_indexes;
