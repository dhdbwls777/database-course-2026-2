-- BalanceBook 11 최종 테스트: 권한, 새 제약조건, 업무 규칙
-- 실행 위치: balancebook 데이터베이스, 10_final_queries.sql 실행 후 (관리자 계정으로 실행)
-- 시작 상태: 전표 12장, 분개 29줄, 거래처 2곳, 10월과 11월 마감, 12월 열림
-- 완료 상태: 데이터는 그대로. 테스트 결과표 1개와 요약 1개
-- 근거: 07_design_changes.sql의 역할, 권한, UNIQUE, acct.check_entry() 규칙 1~5
-- 방식: 06_negative_tests.sql과 같다. 도우미 함수가 테스트 SQL을 하나씩 실행하고 오류 코드를 결과표에 적는다.
--       역할(bb_app, bb_reader)이 정해진 테스트는 그 역할로 바꿔 실행하고 끝나면 관리자로 돌아온다.
--
-- 오류 코드(SQLSTATE)
--   42501 권한 없음 / 23505 UNIQUE 위반 / P0001 check_entry()가 낸 'COMMIT 중단' 오류
-- P0001은 오류 메시지에 기대한 문구가 들어 있는지까지 본다.

SELECT current_database();

DROP TABLE IF EXISTS pg_temp.bb_final_results;
CREATE TEMP TABLE bb_final_results (
    test_id TEXT PRIMARY KEY,
    test_name TEXT NOT NULL,
    run_as TEXT NOT NULL,
    expected TEXT NOT NULL,
    expected_code TEXT,
    actual_code TEXT,
    result TEXT NOT NULL,
    message TEXT
);

-- 도우미 함수
--   p_role: 이 역할로 바꿔 실행한다(NULL이면 관리자 그대로)
--   p_expected_code: NULL이면 허용되어야 하는 입력, 값이 있으면 그 오류로 거부되어야 하는 입력
--   p_expected_detail: 23505는 제약조건 이름, P0001은 오류 메시지에 들어 있어야 하는 문구
--   p_cleanup: 허용된 입력을 관리자로 되돌리는 SQL
CREATE OR REPLACE FUNCTION pg_temp.run_bb_test(
    p_id TEXT,
    p_name TEXT,
    p_role TEXT,
    p_expected_code TEXT,
    p_expected_detail TEXT,
    p_statement TEXT,
    p_cleanup TEXT DEFAULT NULL
) RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_code TEXT;
    v_constraint TEXT;
    v_message TEXT;
BEGIN
    BEGIN
        IF p_role IS NOT NULL THEN
            EXECUTE format('SET LOCAL ROLE %I', p_role);
        END IF;
        EXECUTE p_statement;
        EXECUTE 'RESET ROLE';
        -- 저장에 성공한 경우: 관리자로 돌아와서 확인용 변경을 되돌린다.
        IF p_cleanup IS NOT NULL THEN
            EXECUTE p_cleanup;
        END IF;
        INSERT INTO pg_temp.bb_final_results VALUES (
            p_id, p_name, COALESCE(p_role, '관리자'),
            CASE WHEN p_expected_code IS NULL THEN '허용' ELSE '거부' END,
            p_expected_code, NULL,
            CASE WHEN p_expected_code IS NULL THEN '통과' ELSE '확인 필요' END,
            '저장됨'
        );
    EXCEPTION WHEN OTHERS THEN
        -- 오류가 난 경우: 이 블록의 변경과 역할 변경이 모두 되돌아간 뒤 여기로 온다.
        GET STACKED DIAGNOSTICS
            v_code = RETURNED_SQLSTATE,
            v_constraint = CONSTRAINT_NAME,
            v_message = MESSAGE_TEXT;
        INSERT INTO pg_temp.bb_final_results VALUES (
            p_id, p_name, COALESCE(p_role, '관리자'),
            CASE WHEN p_expected_code IS NULL THEN '허용' ELSE '거부' END,
            p_expected_code, v_code,
            CASE
                WHEN p_expected_code IS NOT NULL
                 AND v_code = p_expected_code
                 AND (p_expected_detail IS NULL
                      OR (v_code = 'P0001' AND position(p_expected_detail IN v_message) > 0)
                      OR (v_code <> 'P0001' AND v_constraint = p_expected_detail))
                    THEN '통과'
                ELSE '확인 필요'
            END,
            v_message
        );
    END;
END
$$;


-- 1. 권한: 서비스 계정(bb_app)은 전표, 분개, 변경 기록, 증빙, 계정과목을 고치거나 지울 수 없다 (D2, Q4)
SELECT pg_temp.run_bb_test('P01', '마감된 10월 분개 금액 수정', 'bb_app', '42501', NULL,
    $$UPDATE acct.journal_lines SET debit_amount = 1 WHERE entry_id = (SELECT entry_id FROM acct.journal_entries WHERE description = '10월 임차료 지급') AND debit_amount > 0$$);
SELECT pg_temp.run_bb_test('P02', '마감된 10월 분개 삭제', 'bb_app', '42501', NULL,
    $$DELETE FROM acct.journal_lines WHERE entry_id = (SELECT entry_id FROM acct.journal_entries WHERE description = '10월 임차료 지급')$$);
SELECT pg_temp.run_bb_test('P03', '11월 전표 날짜를 12월로 수정', 'bb_app', '42501', NULL,
    $$UPDATE acct.journal_entries SET entry_date = DATE '2026-12-01' WHERE description = '11월 임차료 지급'$$);
SELECT pg_temp.run_bb_test('P04', '변경 기록 삭제', 'bb_app', '42501', NULL,
    $$DELETE FROM acct.entry_change_logs WHERE action = '역분개'$$);
SELECT pg_temp.run_bb_test('P05', '증빙 금액 수정', 'bb_app', '42501', NULL,
    $$UPDATE acct.evidences SET amount = 900000 WHERE amount = 990000$$);
SELECT pg_temp.run_bb_test('P06', '계정과목 이름 수정', 'bb_app', '42501', NULL,
    $$UPDATE acct.accounts SET name = '임차료2' WHERE code = '819'$$);
SELECT pg_temp.run_bb_test('P07', '계정과목 추가', 'bb_app', '42501', NULL,
    $$INSERT INTO acct.accounts (code, name, account_type) VALUES ('999', '테스트계정', '비용')$$);

-- 2. 권한: 조회 전용 계정(bb_reader)은 아무것도 바꿀 수 없다 (AI 에이전트용)
SELECT pg_temp.run_bb_test('P08', '조회 전용 계정으로 전표 입력', 'bb_reader', '42501', NULL,
    $$INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description) VALUES (1, 1, DATE '2026-12-01', '조회 계정 입력')$$);
SELECT pg_temp.run_bb_test('P09', '조회 전용 계정으로 거래처 삭제', 'bb_reader', '42501', NULL,
    $$DELETE FROM acct.partners WHERE name = '다온우유'$$);
SELECT pg_temp.run_bb_test('P10', '조회 전용 계정으로 11월 마감 풀기', 'bb_reader', '42501', NULL,
    $$UPDATE acct.fiscal_periods SET is_closed = false, closed_by = NULL WHERE company_id = 1 AND year_month = '2026-11'$$);

-- 3. 권한: 허용되어야 하는 작업
SELECT pg_temp.run_bb_test('P11', '서비스 계정으로 거래처 이름 수정', 'bb_app', NULL, NULL,
    $$UPDATE acct.partners SET name = '다온우유2' WHERE name = '다온우유'$$,
    $$UPDATE acct.partners SET name = '다온우유' WHERE name = '다온우유2'$$);
SELECT pg_temp.run_bb_test('P12', '조회 전용 계정으로 시산표 조회', 'bb_reader', NULL, NULL,
    $$SELECT a.code, SUM(jl.debit_amount), SUM(jl.credit_amount) FROM acct.journal_lines AS jl JOIN acct.accounts AS a ON a.account_id = jl.account_id GROUP BY a.code$$);

-- 4. 새 제약조건 (Q1 결정)
SELECT pg_temp.run_bb_test('C01', '이미 있는 사업자등록번호로 사업자 추가', 'bb_app', '23505', 'uq_companies_business_no',
    $$INSERT INTO acct.companies (name, business_no) VALUES ('가나카페2', '111-11-11111')$$);
SELECT pg_temp.run_bb_test('C02', '같은 사업자에 같은 사업자등록번호 거래처 추가', 'bb_app', '23505', 'uq_partners_company_business_no',
    $$INSERT INTO acct.partners (company_id, name, business_no) VALUES (1, '가나로스터리 본점', '333-33-33333')$$);
SELECT pg_temp.run_bb_test('C03', '다른 사업자(다라학원)에 같은 사업자등록번호 거래처 추가', 'bb_app', NULL, NULL,
    $$INSERT INTO acct.partners (company_id, name, business_no) VALUES (2, '가나로스터리', '333-33-33333')$$,
    $$DELETE FROM acct.partners WHERE company_id = 2 AND business_no = '333-33-33333'$$);
SELECT pg_temp.run_bb_test('C04', '같은 사업자에 사업자등록번호 없는 거래처 두 곳', 'bb_app', NULL, NULL,
    $$INSERT INTO acct.partners (company_id, name, business_no) VALUES (1, '동네시장', NULL), (1, '동네마트', NULL)$$,
    $$DELETE FROM acct.partners WHERE name IN ('동네시장', '동네마트')$$);

-- 5. 업무 규칙: 09와 같은 저장 경로(bb_app, check_entry)로 실행한다
SELECT pg_temp.run_bb_test('T01', '마감된 11월에 전표 저장', 'bb_app', 'P0001', '열린 마감 기간이 없어',
    $$CREATE TEMP TABLE IF NOT EXISTS saved_entry (entry_id INTEGER) ON COMMIT DROP;
         WITH new_entry AS (
             INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
             SELECT company_id, 1, DATE '2026-11-28', '11월 추가 매입'
             FROM acct.fiscal_periods
             WHERE company_id = 1 AND year_month = '2026-11' AND is_closed = false
             RETURNING entry_id
         ),
         new_lines AS (
             INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
             SELECT e.entry_id, a.account_id, p.partner_id, v.debit_amount, v.credit_amount
             FROM new_entry AS e
             CROSS JOIN (VALUES
                ('153', NULL, 10000, 0),
                ('103', NULL, 0, 10000)
             ) AS v (account_code, partner_name, debit_amount, credit_amount)
             JOIN acct.accounts AS a ON a.code = v.account_code
             LEFT JOIN acct.partners AS p ON p.name = v.partner_name
         ),
         new_log AS (
             INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
             SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP FROM new_entry
         )
         INSERT INTO saved_entry (entry_id) SELECT entry_id FROM new_entry;
         SELECT acct.check_entry((SELECT entry_id FROM saved_entry))$$);
SELECT pg_temp.run_bb_test('T02', '12월 전표에 다라학원의 거래처 기록', 'bb_app', 'P0001', '다른 사업자의 거래처',
    $$INSERT INTO acct.partners (company_id, name) VALUES (2, '다라문구');
         CREATE TEMP TABLE IF NOT EXISTS saved_entry (entry_id INTEGER) ON COMMIT DROP;
         WITH new_entry AS (
             INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
             SELECT company_id, 1, DATE '2026-12-03', '문구 외상 매입'
             FROM acct.fiscal_periods
             WHERE company_id = 1 AND year_month = '2026-12' AND is_closed = false
             RETURNING entry_id
         ),
         new_lines AS (
             INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
             SELECT e.entry_id, a.account_id, p.partner_id, v.debit_amount, v.credit_amount
             FROM new_entry AS e
             CROSS JOIN (VALUES
                ('153', NULL, 50000, 0),
                ('251', '다라문구', 0, 50000)
             ) AS v (account_code, partner_name, debit_amount, credit_amount)
             JOIN acct.accounts AS a ON a.code = v.account_code
             LEFT JOIN acct.partners AS p ON p.name = v.partner_name
         ),
         new_log AS (
             INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
             SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP FROM new_entry
         )
         INSERT INTO saved_entry (entry_id) SELECT entry_id FROM new_entry;
         SELECT acct.check_entry((SELECT entry_id FROM saved_entry))$$);
SELECT pg_temp.run_bb_test('T03', '12월 전표 차대 불일치', 'bb_app', 'P0001', '차변과 대변 합계가 다릅니다',
    $$CREATE TEMP TABLE IF NOT EXISTS saved_entry (entry_id INTEGER) ON COMMIT DROP;
         WITH new_entry AS (
             INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
             SELECT company_id, 1, DATE '2026-12-03', '원두 외상 매입'
             FROM acct.fiscal_periods
             WHERE company_id = 1 AND year_month = '2026-12' AND is_closed = false
             RETURNING entry_id
         ),
         new_lines AS (
             INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
             SELECT e.entry_id, a.account_id, p.partner_id, v.debit_amount, v.credit_amount
             FROM new_entry AS e
             CROSS JOIN (VALUES
                ('153', NULL, 300000, 0),
                ('135', NULL, 30000, 0),
                ('251', '가나로스터리', 0, 300000)
             ) AS v (account_code, partner_name, debit_amount, credit_amount)
             JOIN acct.accounts AS a ON a.code = v.account_code
             LEFT JOIN acct.partners AS p ON p.name = v.partner_name
         ),
         new_log AS (
             INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
             SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP FROM new_entry
         )
         INSERT INTO saved_entry (entry_id) SELECT entry_id FROM new_entry;
         SELECT acct.check_entry((SELECT entry_id FROM saved_entry))$$);
SELECT pg_temp.run_bb_test('T04', '12월 전표 분개 1줄', 'bb_app', 'P0001', '2줄 미만',
    $$CREATE TEMP TABLE IF NOT EXISTS saved_entry (entry_id INTEGER) ON COMMIT DROP;
         WITH new_entry AS (
             INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
             SELECT company_id, 1, DATE '2026-12-03', '원재료 매입'
             FROM acct.fiscal_periods
             WHERE company_id = 1 AND year_month = '2026-12' AND is_closed = false
             RETURNING entry_id
         ),
         new_lines AS (
             INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
             SELECT e.entry_id, a.account_id, p.partner_id, v.debit_amount, v.credit_amount
             FROM new_entry AS e
             CROSS JOIN (VALUES
                ('153', NULL, 10000, 0)
             ) AS v (account_code, partner_name, debit_amount, credit_amount)
             JOIN acct.accounts AS a ON a.code = v.account_code
             LEFT JOIN acct.partners AS p ON p.name = v.partner_name
         ),
         new_log AS (
             INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
             SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP FROM new_entry
         )
         INSERT INTO saved_entry (entry_id) SELECT entry_id FROM new_entry;
         SELECT acct.check_entry((SELECT entry_id FROM saved_entry))$$);
SELECT pg_temp.run_bb_test('T05', '이미 역분개한 10월 임차료 전표를 다시 역분개', 'bb_app', '23505', 'uq_journal_entries_reversal',
    $$INSERT INTO acct.journal_entries (company_id, created_by, reversal_of_entry_id, entry_date, description) SELECT 1, 1, entry_id, DATE '2026-12-03', '두 번째 역분개' FROM acct.journal_entries WHERE description = '10월 임차료 지급'$$);
SELECT pg_temp.run_bb_test('T06', '원래 전표와 금액이 다른 역분개 (10/02 전표)', 'bb_app', 'P0001', '원래 전표와 반대로 같지 않습니다',
    $$CREATE TEMP TABLE IF NOT EXISTS saved_entry (entry_id INTEGER) ON COMMIT DROP;
         WITH original AS (
             SELECT entry_id FROM acct.journal_entries WHERE entry_date = DATE '2026-10-02' AND description = '원두 외상 매입'
         ),
         new_entry AS (
             INSERT INTO acct.journal_entries (company_id, created_by, reversal_of_entry_id, entry_date, description)
             SELECT 1, 1, entry_id, DATE '2026-12-03', '10/02 원두 매입 역분개' FROM original
             RETURNING entry_id, reversal_of_entry_id
         ),
         new_lines AS (
             INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
             SELECT n.entry_id, jl.account_id, jl.partner_id, jl.credit_amount / 10, jl.debit_amount / 10
             FROM new_entry AS n JOIN acct.journal_lines AS jl ON jl.entry_id = n.reversal_of_entry_id
         ),
         new_log AS (
             INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
             SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP FROM new_entry
         )
         INSERT INTO saved_entry (entry_id) SELECT entry_id FROM new_entry;
         SELECT acct.check_entry((SELECT entry_id FROM saved_entry))$$);
SELECT pg_temp.run_bb_test('T07', '열린 12월에 정상 전표 저장', 'bb_app', NULL, NULL,
    $$CREATE TEMP TABLE IF NOT EXISTS saved_entry (entry_id INTEGER) ON COMMIT DROP;
         WITH new_entry AS (
             INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
             SELECT company_id, 1, DATE '2026-12-03', '원두 외상 매입'
             FROM acct.fiscal_periods
             WHERE company_id = 1 AND year_month = '2026-12' AND is_closed = false
             RETURNING entry_id
         ),
         new_lines AS (
             INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
             SELECT e.entry_id, a.account_id, p.partner_id, v.debit_amount, v.credit_amount
             FROM new_entry AS e
             CROSS JOIN (VALUES
                ('153', NULL, 300000, 0),
                ('135', NULL, 30000, 0),
                ('251', '가나로스터리', 0, 330000)
             ) AS v (account_code, partner_name, debit_amount, credit_amount)
             JOIN acct.accounts AS a ON a.code = v.account_code
             LEFT JOIN acct.partners AS p ON p.name = v.partner_name
         ),
         new_log AS (
             INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
             SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP FROM new_entry
         )
         INSERT INTO saved_entry (entry_id) SELECT entry_id FROM new_entry;
         SELECT acct.check_entry((SELECT entry_id FROM saved_entry))$$,
    $$DELETE FROM acct.entry_change_logs WHERE entry_id IN (SELECT entry_id FROM acct.journal_entries WHERE entry_date = DATE '2026-12-03');
         DELETE FROM acct.journal_lines WHERE entry_id IN (SELECT entry_id FROM acct.journal_entries WHERE entry_date = DATE '2026-12-03');
         DELETE FROM acct.journal_entries WHERE entry_date = DATE '2026-12-03'$$);

-- 6. 결과표
SELECT
    test_id,
    test_name,
    run_as,
    expected,
    expected_code,
    actual_code,
    result
FROM pg_temp.bb_final_results
ORDER BY
    CASE LEFT(test_id, 1) WHEN 'P' THEN 1 WHEN 'C' THEN 2 ELSE 3 END,
    test_id;

-- 7. 요약과 기준 데이터 확인
-- 예상: 전체 23, 통과 23, 확인 필요 0 / 거래처 2, 전표 12, 분개 29, 변경 기록 13, 증빙 5, 마감 기간 3, 지금 역할은 관리자
SELECT
    (SELECT COUNT(*) FROM pg_temp.bb_final_results) AS total_tests,
    (SELECT COUNT(*) FROM pg_temp.bb_final_results WHERE result = '통과') AS passed,
    (SELECT COUNT(*) FROM pg_temp.bb_final_results WHERE result = '확인 필요') AS need_check,
    (SELECT COUNT(*) FROM acct.partners) AS partners,
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.journal_lines) AS lines,
    (SELECT COUNT(*) FROM acct.entry_change_logs) AS logs,
    (SELECT COUNT(*) FROM acct.evidences) AS evidences,
    (SELECT COUNT(*) FROM acct.fiscal_periods) AS periods,
    current_user AS role_now;
