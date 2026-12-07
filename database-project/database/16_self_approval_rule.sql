-- BalanceBook 16 자기 승인 차단 규칙 (CHECK)
-- 실행 위치: balancebook 데이터베이스, 15_audit_queries.sql 실행 후 (관리자 계정으로 실행)
-- 시작 상태: ㈜대한 전표 465장 중 작성자와 승인자가 같은 전표 5장
-- 완료 상태: 제약조건 1개 추가. 데이터는 그대로이고 테스트 결과표 1개와 요약 1개를 조회한다.
-- 근거: 15의 분개 테스트에서 자기 승인 전표 5장을 찾았다. 작성자가 스스로 승인하면 승인 통제(직무 분리)가 없는 것과 같다.
--
-- 규칙: 승인자가 있으면 작성자와 달라야 한다. 승인자가 비어 있는 전표(가나카페처럼 승인 단계가 없는 전표)는 검사하지 않는다.
-- NOT VALID: 이미 저장된 자기 승인 전표 5장은 고치지 않고 그대로 두고, 앞으로 들어오는 전표만 검사한다.
--            회계 기록은 고치지 않는다는 원칙과 맞고, 기존 5장은 분개 테스트로 찾아 검토하는 대상으로 남긴다.
-- 권한과 다른 점: 권한은 역할마다 다르지만 CHECK는 관리자를 포함한 모든 계정에 똑같이 적용된다.
--
-- 오류 코드(SQLSTATE): 23514 CHECK 위반

SELECT current_database();
SELECT current_user;

DO $$
BEGIN
    IF to_regclass('acct.entry_overview') IS NULL THEN
        RAISE EXCEPTION '실행 중단: 14_daehan_setup.sql을 먼저 실행하세요.';
    END IF;
    IF (SELECT COUNT(*) FROM acct.journal_entries AS e JOIN acct.companies AS c ON c.company_id = e.company_id
        WHERE c.name = '㈜대한') <> 465 THEN
        RAISE EXCEPTION '실행 중단: python/load_daehan.py로 ㈜대한 전표 465장을 먼저 넣으세요.';
    END IF;
    IF EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chk_journal_entries_not_self_approved') THEN
        RAISE EXCEPTION '실행 중단: 16은 이미 실행되었습니다.';
    END IF;
END
$$;

-- 확인 1. 규칙을 넣기 전 자기 승인 전표 수. 예상: ㈜대한 5장, 가나카페 0장(승인자가 비어 있음)
SELECT
    c.name AS company,
    SUM(CASE WHEN e.approved_by = e.created_by THEN 1 ELSE 0 END) AS self_approved_entries,
    SUM(CASE WHEN e.approved_by IS NULL THEN 1 ELSE 0 END) AS no_approver_entries
FROM acct.journal_entries AS e
JOIN acct.companies AS c
    ON c.company_id = e.company_id
GROUP BY c.name
ORDER BY c.name;

BEGIN;

ALTER TABLE acct.journal_entries
    ADD CONSTRAINT chk_journal_entries_not_self_approved
        CHECK (approved_by IS NULL OR approved_by <> created_by)
        NOT VALID;

COMMIT;

-- 확인 2. 추가한 제약조건. 예상: 1행, convalidated = false (기존 행은 검사하지 않음)
SELECT conname, convalidated, pg_get_constraintdef(oid) AS definition
FROM pg_constraint
WHERE conname = 'chk_journal_entries_not_self_approved';


-- 테스트. 11_final_tests.sql과 같은 방식으로, 도우미 함수가 SQL을 하나씩 실행하고 오류 코드를 결과표에 적는다.
DROP TABLE IF EXISTS pg_temp.bb_rule_results;
CREATE TEMP TABLE bb_rule_results (
    test_id TEXT PRIMARY KEY,
    test_name TEXT NOT NULL,
    run_as TEXT NOT NULL,
    expected TEXT NOT NULL,
    expected_code TEXT,
    actual_code TEXT,
    result TEXT NOT NULL,
    message TEXT
);

CREATE OR REPLACE FUNCTION pg_temp.run_rule_test(
    p_id TEXT,
    p_name TEXT,
    p_role TEXT,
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
        IF p_role IS NOT NULL THEN
            EXECUTE format('SET LOCAL ROLE %I', p_role);
        END IF;
        EXECUTE p_statement;
        EXECUTE 'RESET ROLE';
        IF p_cleanup IS NOT NULL THEN
            EXECUTE p_cleanup;
        END IF;
        INSERT INTO pg_temp.bb_rule_results VALUES (
            p_id, p_name, COALESCE(p_role, '관리자'),
            CASE WHEN p_expected_code IS NULL THEN '허용' ELSE '거부' END,
            p_expected_code, NULL,
            CASE WHEN p_expected_code IS NULL THEN '통과' ELSE '확인 필요' END,
            '저장됨'
        );
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS
            v_code = RETURNED_SQLSTATE,
            v_constraint = CONSTRAINT_NAME,
            v_message = MESSAGE_TEXT;
        INSERT INTO pg_temp.bb_rule_results VALUES (
            p_id, p_name, COALESCE(p_role, '관리자'),
            CASE WHEN p_expected_code IS NULL THEN '허용' ELSE '거부' END,
            p_expected_code, v_code,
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

-- S01 서비스 계정이 작성자와 승인자가 같은 ㈜대한 전표를 넣으면 거부된다
SELECT pg_temp.run_rule_test('S01', '서비스 계정으로 자기 승인 전표 입력', 'bb_app', '23514', 'chk_journal_entries_not_self_approved',
    $$INSERT INTO acct.journal_entries (company_id, created_by, approved_by, entry_date, description)
      SELECT c.company_id, u.user_id, u.user_id, DATE '2026-12-15', '시험: 자기 승인'
      FROM acct.companies AS c CROSS JOIN acct.users AS u
      WHERE c.name = '㈜대한' AND u.name = '박영업'$$);

-- S02 관리자 계정도 자기 승인 전표는 넣을 수 없다. 권한과 달리 CHECK는 모든 계정에 적용된다
SELECT pg_temp.run_rule_test('S02', '관리자 계정으로 자기 승인 전표 입력', NULL, '23514', 'chk_journal_entries_not_self_approved',
    $$INSERT INTO acct.journal_entries (company_id, created_by, approved_by, entry_date, description)
      SELECT c.company_id, u.user_id, u.user_id, DATE '2026-12-15', '시험: 관리자 자기 승인'
      FROM acct.companies AS c CROSS JOIN acct.users AS u
      WHERE c.name = '㈜대한' AND u.name = '관리자'$$);

-- S03 작성자와 승인자가 다르면 저장된다 (확인 후 관리자로 지운다)
SELECT pg_temp.run_rule_test('S03', '서비스 계정으로 다른 사람이 승인한 전표 입력', 'bb_app', NULL, NULL,
    $$INSERT INTO acct.journal_entries (company_id, created_by, approved_by, entry_date, description)
      SELECT c.company_id, w.user_id, a.user_id, DATE '2026-12-15', '시험: 다른 승인자'
      FROM acct.companies AS c CROSS JOIN acct.users AS w CROSS JOIN acct.users AS a
      WHERE c.name = '㈜대한' AND w.name = '박영업' AND a.name = '한팀장'$$,
    $$DELETE FROM acct.journal_entries WHERE description = '시험: 다른 승인자'$$);

-- S04 승인자가 비어 있는 전표는 검사하지 않고 저장된다. 가나카페처럼 승인 단계가 없는 사업자 (확인 후 지운다)
SELECT pg_temp.run_rule_test('S04', '서비스 계정으로 승인자 없는 전표 입력', 'bb_app', NULL, NULL,
    $$INSERT INTO acct.journal_entries (company_id, created_by, approved_by, entry_date, description)
      VALUES (1, 2, NULL, DATE '2026-12-15', '시험: 승인자 없음')$$,
    $$DELETE FROM acct.journal_entries WHERE description = '시험: 승인자 없음'$$);

-- S05 기존 행까지 검사하는 VALIDATE는 실패한다. 이미 저장된 자기 승인 전표 5장 때문이다
SELECT pg_temp.run_rule_test('S05', '기존 전표까지 검사 (VALIDATE CONSTRAINT)', NULL, '23514', 'chk_journal_entries_not_self_approved',
    $$ALTER TABLE acct.journal_entries VALIDATE CONSTRAINT chk_journal_entries_not_self_approved$$);

-- 결과표. 예상: 5개 모두 통과
SELECT test_id, test_name, run_as, expected, expected_code, actual_code, result
FROM pg_temp.bb_rule_results
ORDER BY test_id;

-- 요약과 데이터 확인
-- 예상: 전체 5, 통과 5, 확인 필요 0 / 전표 477장 (가나카페 12 + ㈜대한 465), ㈜대한 자기 승인 전표 5장 그대로, 지금 역할은 관리자
SELECT
    (SELECT COUNT(*) FROM pg_temp.bb_rule_results) AS total_tests,
    (SELECT COUNT(*) FROM pg_temp.bb_rule_results WHERE result = '통과') AS passed,
    (SELECT COUNT(*) FROM pg_temp.bb_rule_results WHERE result = '확인 필요') AS need_check,
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.journal_entries WHERE approved_by = created_by) AS self_approved_entries,
    current_user AS role_now;
