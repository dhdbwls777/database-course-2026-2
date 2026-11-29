-- BalanceBook 06 제약조건 테스트 (거부되어야 하는 입력과 허용되어야 하는 입력)
-- 실행 위치: balancebook 데이터베이스, 03_validation.sql이 모두 통과한 뒤
-- 시작 상태: Seed 기준 데이터
-- 완료 상태: Seed 기준 데이터 그대로. 테스트 결과표 1개와 요약 1개를 조회함
-- 근거: Chapter 07 답안 11-3 요구사항(P07-MR)과 13번 완료 기준 6~8, Chapter 06 답안 10-3 무결성 규칙
-- 방식: 교수님 Chapter 15 템플릿의 06_negative_tests.sql과 같은 방식을 썼다.
--
-- 오류 코드(SQLSTATE)
--   23514 CHECK 위반 / 23505 UNIQUE 위반 / 23503 FK 위반 / 23502 NOT NULL 위반
--   23001 ON DELETE RESTRICT로 막힌 삭제 (PostgreSQL 18부터. 16, 17에서는 23503으로 나온다)
--
-- 실행 방법: 파일 전체를 한 번에 실행해도 중간에 멈추지 않는다.
--   테스트 SQL을 하나씩 실행하는 도우미 함수가 오류를 잡아 결과표에 적기 때문이다.
--   허용되어야 하는 입력은 저장을 확인한 뒤 바로 지워서 기준 데이터를 그대로 둔다.

SELECT current_database();

-- 1. 결과를 적을 임시 테이블 (이 연결이 끝나면 사라진다)
DROP TABLE IF EXISTS pg_temp.bb_test_results;
CREATE TEMP TABLE bb_test_results (
    test_id TEXT PRIMARY KEY,
    test_name TEXT NOT NULL,
    expected TEXT NOT NULL,
    expected_code TEXT,
    actual_code TEXT,
    expected_constraint TEXT,
    actual_constraint TEXT,
    result TEXT NOT NULL,
    message TEXT
);

-- 2. 테스트 SQL 한 개를 실행하고 결과를 적는 도우미 함수 (이 연결에서만 쓰는 임시 함수)
--    p_expected_code가 NULL이면 저장되어야 하는 입력이고, 값이 있으면 그 오류로 거부되어야 하는 입력이다.
CREATE OR REPLACE FUNCTION pg_temp.run_bb_test(
    p_id TEXT,
    p_name TEXT,
    p_expected_code TEXT,
    p_expected_constraint TEXT,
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
        EXECUTE p_statement;
        -- 저장에 성공한 경우: 확인용 행을 지운다.
        IF p_cleanup IS NOT NULL THEN
            EXECUTE p_cleanup;
        END IF;
        INSERT INTO pg_temp.bb_test_results VALUES (
            p_id, p_name,
            CASE WHEN p_expected_code IS NULL THEN '허용' ELSE '거부' END,
            p_expected_code, NULL, p_expected_constraint, NULL,
            CASE WHEN p_expected_code IS NULL THEN '통과' ELSE '확인 필요' END,
            '저장됨'
        );
    EXCEPTION WHEN OTHERS THEN
        -- 오류가 난 경우: 오류 코드와 제약조건 이름을 꺼내 기대와 비교한다.
        GET STACKED DIAGNOSTICS
            v_code = RETURNED_SQLSTATE,
            v_constraint = CONSTRAINT_NAME,
            v_message = MESSAGE_TEXT;
        INSERT INTO pg_temp.bb_test_results VALUES (
            p_id, p_name,
            CASE WHEN p_expected_code IS NULL THEN '허용' ELSE '거부' END,
            p_expected_code, v_code, p_expected_constraint, NULLIF(v_constraint, ''),
            CASE
                WHEN p_expected_code IS NOT NULL
                 AND v_code = p_expected_code
                 AND (p_expected_constraint IS NULL OR v_constraint = p_expected_constraint)
                    THEN '통과'
                ELSE '확인 필요'
            END,
            v_message
        );
    END;
END
$$;


-- 3. 거부되어야 하는 입력 19개

-- CHECK: 허용값과 한 행 안의 규칙
SELECT pg_temp.run_bb_test('N01', '계정 분류를 다섯 가지 외의 값으로 입력 (MR02)', '23514', 'chk_accounts_type',
    $sql$INSERT INTO acct.accounts (code, name, account_type) VALUES ('999', '테스트계정', '기타')$sql$);
SELECT pg_temp.run_bb_test('N02', '분개 한 줄에 차변과 대변 금액을 모두 입력 (MR05)', '23514', 'chk_journal_lines_one_side',
    $sql$INSERT INTO acct.journal_lines (entry_id, account_id, debit_amount, credit_amount) VALUES (1, 4, 1000, 1000)$sql$);
SELECT pg_temp.run_bb_test('N03', '분개 한 줄의 차변과 대변이 모두 0 (MR05)', '23514', 'chk_journal_lines_one_side',
    $sql$INSERT INTO acct.journal_lines (entry_id, account_id, debit_amount, credit_amount) VALUES (1, 4, 0, 0)$sql$);
SELECT pg_temp.run_bb_test('N04', '분개 금액을 음수로 입력 (MR05)', '23514', 'chk_journal_lines_one_side',
    $sql$INSERT INTO acct.journal_lines (entry_id, account_id, debit_amount, credit_amount) VALUES (1, 4, -1000, 0)$sql$);
SELECT pg_temp.run_bb_test('N05', '정해지지 않은 역할로 사용자를 연결 (MR10)', '23514', 'chk_company_users_role',
    $sql$INSERT INTO acct.company_users (company_id, user_id, role) VALUES (2, 1, '사장')$sql$);
SELECT pg_temp.run_bb_test('N06', '마감되었는데 마감한 사용자가 없는 기간 (MR12)', '23514', 'chk_fiscal_periods_closed_by',
    $sql$INSERT INTO acct.fiscal_periods (company_id, year_month, is_closed, closed_by) VALUES (1, '2026-12', true, NULL)$sql$);
SELECT pg_temp.run_bb_test('N07', '정해지지 않은 변경 종류로 변경 기록 입력 (MR14)', '23514', 'chk_entry_change_logs_action',
    $sql$INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at) VALUES (1, 1, '삭제', CURRENT_TIMESTAMP)$sql$);

-- UNIQUE: 중복되면 안 되는 값
SELECT pg_temp.run_bb_test('N08', '이미 있는 계정코드 103으로 계정 추가 (MD01)', '23505', 'uq_accounts_code',
    $sql$INSERT INTO acct.accounts (code, name, account_type) VALUES ('103', '보통예금2', '자산')$sql$);
SELECT pg_temp.run_bb_test('N09', '이미 있는 이메일로 사용자 추가 (MR09)', '23505', 'uq_users_email',
    $sql$INSERT INTO acct.users (email, name) VALUES ('gana@example.com', '김가나2')$sql$);
SELECT pg_temp.run_bb_test('N10', '같은 사용자를 같은 사업자에 두 번 연결 (MR10)', '23505', 'uq_company_users_company_user',
    $sql$INSERT INTO acct.company_users (company_id, user_id, role) VALUES (1, 1, '회계 담당자')$sql$);
SELECT pg_temp.run_bb_test('N11', '같은 사업자의 같은 달 마감 기간을 두 번 입력 (MR12)', '23505', 'uq_fiscal_periods_company_month',
    $sql$INSERT INTO acct.fiscal_periods (company_id, year_month, is_closed, closed_by) VALUES (1, '2026-10', false, NULL)$sql$);
SELECT pg_temp.run_bb_test('N12', '원래 전표 하나를 두 번 역분개 (MD02)', '23505', 'uq_journal_entries_reversal',
    $sql$INSERT INTO acct.journal_entries (company_id, created_by, reversal_of_entry_id, entry_date, description)
         VALUES (1, 1, 1, DATE '2026-11-10', '역분개 1'), (1, 1, 1, DATE '2026-11-10', '역분개 2')$sql$);

-- FK: 없는 대상을 가리키는 입력
SELECT pg_temp.run_bb_test('N13', '없는 사업자의 전표 입력 (MR04)', '23503', 'fk_journal_entries_company',
    $sql$INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description) VALUES (999, 1, DATE '2026-11-10', '없는 사업자')$sql$);
SELECT pg_temp.run_bb_test('N14', '없는 계정과목을 가리키는 분개 입력 (MR05)', '23503', 'fk_journal_lines_account',
    $sql$INSERT INTO acct.journal_lines (entry_id, account_id, debit_amount, credit_amount) VALUES (1, 999, 1000, 0)$sql$);
SELECT pg_temp.run_bb_test('N15', '없는 계정을 상위 계정으로 지정 (MR11)', '23503', 'fk_accounts_parent',
    $sql$INSERT INTO acct.accounts (parent_account_id, code, name, account_type) VALUES (999, '998', '테스트계정', '자산')$sql$);

-- FK ON DELETE RESTRICT: 쓰인 기록은 지울 수 없음
-- 2026-11-27 첫 실행(PostgreSQL 18.6)에서 N16~N18이 23503이 아니라 23001로 나와 기대 코드를 23001로 고쳤다.
SELECT pg_temp.run_bb_test('N16', '분개에 쓰인 계정과목(외상매입금) 삭제 (MD02)', '23001', 'fk_journal_lines_account',
    $sql$DELETE FROM acct.accounts WHERE account_id = 5$sql$);
SELECT pg_temp.run_bb_test('N17', '분개에 쓰인 거래처(가나로스터리) 삭제 (MD02)', '23001', 'fk_journal_lines_partner',
    $sql$DELETE FROM acct.partners WHERE partner_id = 1$sql$);
-- 전표 1에는 분개, 증빙, 변경 기록이 모두 있어 어느 FK가 먼저 걸리는지는 정하지 않고 오류 코드만 본다.
SELECT pg_temp.run_bb_test('N18', '분개가 있는 전표 삭제 (MD02)', '23001', NULL,
    $sql$DELETE FROM acct.journal_entries WHERE entry_id = 1$sql$);

-- NOT NULL: 반드시 있어야 하는 값
SELECT pg_temp.run_bb_test('N19', '사업자등록번호 없이 사업자 추가 (MR01)', '23502', NULL,
    $sql$INSERT INTO acct.companies (name, business_no) VALUES ('테스트사업자', NULL)$sql$);


-- 4. 허용되어야 하는 입력 6개 (저장된 것을 확인하고 바로 지운다)

SELECT pg_temp.run_bb_test('B01', '사업자등록번호가 없는 거래처 (MR03)', NULL, NULL,
    $sql$INSERT INTO acct.partners (company_id, name, business_no) VALUES (1, '테스트거래처', NULL)$sql$,
    $sql$DELETE FROM acct.partners WHERE name = '테스트거래처'$sql$);
SELECT pg_temp.run_bb_test('B02', '분개 금액 1원 (MR05 경계값)', NULL, NULL,
    $sql$INSERT INTO acct.journal_lines (entry_id, account_id, debit_amount, credit_amount) VALUES (4, 6, 1, 0)$sql$,
    $sql$DELETE FROM acct.journal_lines WHERE entry_id = 4 AND debit_amount = 1$sql$);
SELECT pg_temp.run_bb_test('B03', '상위 계정이 없는 새 계정 (MR11)', NULL, NULL,
    $sql$INSERT INTO acct.accounts (parent_account_id, code, name, account_type) VALUES (NULL, '901', '테스트수익', '수익')$sql$,
    $sql$DELETE FROM acct.accounts WHERE code = '901'$sql$);
SELECT pg_temp.run_bb_test('B04', '다른 사업자(다라학원)의 같은 달 마감 기간 (MR12)', NULL, NULL,
    $sql$INSERT INTO acct.fiscal_periods (company_id, year_month, is_closed, closed_by) VALUES (2, '2026-10', false, NULL)$sql$,
    $sql$DELETE FROM acct.fiscal_periods WHERE company_id = 2 AND year_month = '2026-10'$sql$);
SELECT pg_temp.run_bb_test('B05', '같은 사용자를 다른 사업자에 연결 (MR10)', NULL, NULL,
    $sql$INSERT INTO acct.company_users (company_id, user_id, role) VALUES (2, 1, '회계 담당자')$sql$,
    $sql$DELETE FROM acct.company_users WHERE company_id = 2 AND user_id = 1$sql$);
SELECT pg_temp.run_bb_test('B06', '금액이 음수인 증빙 (증빙 금액 CHECK 보류)', NULL, NULL,
    $sql$INSERT INTO acct.evidences (entry_id, evidence_type, issue_date, amount) VALUES (1, '수정세금계산서', DATE '2026-10-05', -33000)$sql$,
    $sql$DELETE FROM acct.evidences WHERE evidence_type = '수정세금계산서'$sql$);


-- 5. 아직 막지 못하는 입력 1개 (남은 문제를 확인하는 테스트, 저장된 것을 확인하고 바로 지운다)
--    분개의 거래처는 전표를 쓴 사업자의 거래처여야 하지만(P06-C05), 지금 FK는 거래처가 있는지만 본다.
SELECT pg_temp.run_bb_test('G01', '가나카페 전표에 다라학원 거래처를 기록 (P06-C05, 아직 못 막음)', NULL, NULL,
    $sql$WITH p AS (
             INSERT INTO acct.partners (company_id, name) VALUES (2, '다라문구') RETURNING partner_id
         )
         INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
         SELECT 4, 5, partner_id, 1, 0 FROM p$sql$,
    $sql$WITH d AS (
             DELETE FROM acct.journal_lines
             WHERE partner_id IN (SELECT partner_id FROM acct.partners WHERE name = '다라문구')
             RETURNING partner_id
         )
         DELETE FROM acct.partners WHERE partner_id IN (SELECT partner_id FROM d)$sql$);


-- 6. 결과표
SELECT
    test_id,
    test_name,
    expected,
    expected_code,
    actual_code,
    actual_constraint,
    result
FROM pg_temp.bb_test_results
ORDER BY
    CASE LEFT(test_id, 1) WHEN 'N' THEN 1 WHEN 'B' THEN 2 ELSE 3 END,
    test_id;

-- 7. 요약과 기준 데이터 확인
-- 예상: 전체 26, 통과 26, 확인 필요 0 / 기준 행 수 그대로
--       (accounts 6, partners 1, company_users 3, fiscal_periods 2, journal_entries 4, journal_lines 10, evidences 1, entry_change_logs 4)
SELECT
    (SELECT COUNT(*) FROM pg_temp.bb_test_results) AS total_tests,
    (SELECT COUNT(*) FROM pg_temp.bb_test_results WHERE result = '통과') AS passed,
    (SELECT COUNT(*) FROM pg_temp.bb_test_results WHERE result = '확인 필요') AS need_check,
    (SELECT COUNT(*) FROM acct.accounts) AS accounts,
    (SELECT COUNT(*) FROM acct.partners) AS partners,
    (SELECT COUNT(*) FROM acct.company_users) AS company_users,
    (SELECT COUNT(*) FROM acct.fiscal_periods) AS fiscal_periods,
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.journal_lines) AS lines,
    (SELECT COUNT(*) FROM acct.evidences) AS evidences,
    (SELECT COUNT(*) FROM acct.entry_change_logs) AS logs;
