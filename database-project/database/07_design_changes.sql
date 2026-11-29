-- BalanceBook 07 최종 설계 변경
-- 실행 위치: balancebook 데이터베이스, 01~06 실행 후 (관리자 계정으로 실행)
-- 시작 상태: 중간 보고서 기준 (테이블 10개, UNIQUE 5개, 인덱스 15개)
-- 완료 상태: UNIQUE 2개와 인덱스 1개 추가, 전표 검사 함수 1개, 역할 2개와 권한
-- 근거: 중간 보고서 6절 문제점 1~3, 6, 7과 최종 결정
--   Q1 사업자등록번호: 사업자끼리 중복 불가, 거래처는 같은 사업자 안에서 중복 불가(비어 있어도 됨)
--   Q4 서비스 운영자: 계정과목은 관리자 계정만 바꾸고, 서비스 계정은 조회만
--   D2 전표는 고치지 않고 역분개로 정정: 서비스 계정에는 전표, 분개, 변경 기록의 UPDATE, DELETE 권한을 주지 않는다
-- 01_schema.sql은 중간 보고서 기준으로 남겨 두고, 바뀐 설계는 이 파일에 모았다.

SELECT current_database();
SELECT current_user;

DO $$
BEGIN
    IF current_database() <> 'balancebook' THEN
        RAISE EXCEPTION '변경 중단: 현재 데이터베이스는 %입니다. balancebook에 연결하세요.', current_database();
    END IF;
    IF to_regclass('acct.journal_lines') IS NULL THEN
        RAISE EXCEPTION '변경 중단: acct 테이블이 없습니다. 01, 02를 먼저 실행하세요.';
    END IF;
    IF EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'uq_companies_business_no') THEN
        RAISE EXCEPTION '변경 중단: 07은 이미 실행되었습니다.';
    END IF;
END
$$;

-- 1. 규칙을 추가하기 전에 기존 데이터에 중복이 있는지 먼저 확인한다. 예상: 0 / 0
SELECT
    (SELECT COUNT(*) FROM (
        SELECT business_no FROM acct.companies
        GROUP BY business_no HAVING COUNT(*) > 1
    ) AS t) AS dup_company_business_no,
    (SELECT COUNT(*) FROM (
        SELECT company_id, business_no FROM acct.partners
        WHERE business_no IS NOT NULL
        GROUP BY company_id, business_no HAVING COUNT(*) > 1
    ) AS t) AS dup_partner_business_no;

BEGIN;

-- 2. 미확정 정책 Q1 결정: 사업자등록번호 UNIQUE
ALTER TABLE acct.companies
    ADD CONSTRAINT uq_companies_business_no
        UNIQUE (business_no);

-- 거래처는 같은 사업자 안에서만 중복을 막는다. 사업자등록번호가 비어 있는 거래처는 여러 곳이어도 된다.
ALTER TABLE acct.partners
    ADD CONSTRAINT uq_partners_company_business_no
        UNIQUE (company_id, business_no);

-- 3. Chapter 10에서 바로 적용하기로 한 인덱스 (전표 상세, 전표 목록 JOIN, 저장 검사가 모두 entry_id로 분개를 찾는다)
CREATE INDEX idx_journal_lines_entry_id
    ON acct.journal_lines (entry_id);

-- 4. 전표 한 장 검사 함수
--    중간 보고서의 COMMIT 전 검증은 테이블 전체 행 수를 기준으로 했다(문제점 3).
--    이제는 방금 저장한 전표 한 장만 검사하고, 저장, 역분개, 월 마감에서 같은 함수를 쓴다.
--    규칙에 맞으면 '통과'를 반환하고, 맞지 않으면 오류를 내서 트랜잭션이 COMMIT되지 않게 한다.
CREATE FUNCTION acct.check_entry(p_entry_id INTEGER)
RETURNS TEXT
LANGUAGE plpgsql
AS $$
DECLARE
    v_company_id INTEGER;
    v_entry_date DATE;
    v_reversal_of INTEGER;
BEGIN
    -- 전표가 0행 들어갔으면(마감된 달, 기간 없음) 번호가 비어 있다.
    IF p_entry_id IS NULL THEN
        RAISE EXCEPTION 'COMMIT 중단: 열린 마감 기간이 없어 전표가 저장되지 않았습니다.';
    END IF;
    SELECT company_id, entry_date, reversal_of_entry_id
    INTO v_company_id, v_entry_date, v_reversal_of
    FROM acct.journal_entries
    WHERE entry_id = p_entry_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'COMMIT 중단: 전표 %이(가) 없습니다.', p_entry_id;
    END IF;
    -- 규칙 1. 전표일자의 달이 열린 마감 기간이어야 한다.
    IF NOT EXISTS (
        SELECT 1
        FROM acct.fiscal_periods
        WHERE company_id = v_company_id
          AND year_month = to_char(v_entry_date, 'YYYY-MM')
          AND is_closed = false
    ) THEN
        RAISE EXCEPTION 'COMMIT 중단: 전표 %의 날짜가 열린 마감 기간에 있지 않습니다.', p_entry_id;
    END IF;
    -- 규칙 2. 분개가 2줄 이상이고 차변 합계와 대변 합계가 같아야 한다.
    IF (SELECT COUNT(*) FROM acct.journal_lines WHERE entry_id = p_entry_id) < 2
       OR (SELECT SUM(debit_amount) FROM acct.journal_lines WHERE entry_id = p_entry_id)
          <> (SELECT SUM(credit_amount) FROM acct.journal_lines WHERE entry_id = p_entry_id) THEN
        RAISE EXCEPTION 'COMMIT 중단: 전표 %의 분개가 2줄 미만이거나 차변과 대변 합계가 다릅니다.', p_entry_id;
    END IF;
    -- 규칙 3. 분개의 거래처는 전표를 쓴 사업자의 거래처여야 한다 (중간 보고서 문제점 1, G01).
    IF EXISTS (
        SELECT 1
        FROM acct.journal_lines AS jl
        JOIN acct.partners AS p
            ON p.partner_id = jl.partner_id
        WHERE jl.entry_id = p_entry_id
          AND p.company_id <> v_company_id
    ) THEN
        RAISE EXCEPTION 'COMMIT 중단: 전표 %에 다른 사업자의 거래처가 기록되어 있습니다.', p_entry_id;
    END IF;
    -- 규칙 4. 생성 기록이 있어야 한다.
    IF NOT EXISTS (
        SELECT 1
        FROM acct.entry_change_logs
        WHERE entry_id = p_entry_id
          AND action = '생성'
    ) THEN
        RAISE EXCEPTION 'COMMIT 중단: 전표 %의 생성 기록이 없습니다.', p_entry_id;
    END IF;
    -- 규칙 5. 역분개 전표라면 같은 사업자의 원래 전표와 차변, 대변이 정확히 반대여야 한다.
    IF v_reversal_of IS NOT NULL THEN
        IF NOT EXISTS (
            SELECT 1
            FROM acct.journal_entries
            WHERE entry_id = v_reversal_of
              AND company_id = v_company_id
        ) THEN
            RAISE EXCEPTION 'COMMIT 중단: 역분개 전표 %의 원래 전표가 같은 사업자의 전표가 아닙니다.', p_entry_id;
        END IF;
        IF EXISTS (
            (SELECT account_id, partner_id, debit_amount, credit_amount
             FROM acct.journal_lines WHERE entry_id = p_entry_id
             EXCEPT ALL
             SELECT account_id, partner_id, credit_amount, debit_amount
             FROM acct.journal_lines WHERE entry_id = v_reversal_of)
            UNION ALL
            (SELECT account_id, partner_id, credit_amount, debit_amount
             FROM acct.journal_lines WHERE entry_id = v_reversal_of
             EXCEPT ALL
             SELECT account_id, partner_id, debit_amount, credit_amount
             FROM acct.journal_lines WHERE entry_id = p_entry_id)
        ) THEN
            RAISE EXCEPTION 'COMMIT 중단: 역분개 전표 %의 분개가 원래 전표와 반대로 같지 않습니다.', p_entry_id;
        END IF;
    END IF;
    RETURN '통과';
END
$$;

-- 5. 역할 2개 (로그인하지 않는 역할. 관리자 연결에서 SET ROLE로 바꿔 쓴다)
--    bb_app: 서비스가 쓰는 계정. 전표는 넣고 볼 수만 있고 고치거나 지울 수 없다.
--    bb_reader: 조회 전용 계정. 분석과 AI 에이전트 시험에 쓴다.
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'bb_app') THEN
        CREATE ROLE bb_app NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'bb_reader') THEN
        CREATE ROLE bb_reader NOLOGIN;
    END IF;
END
$$;

-- 지금 연결한 관리자 계정이 두 역할로 바꿔 실행해 볼 수 있게 한다.
GRANT bb_app, bb_reader TO CURRENT_USER;

-- 6. 권한
GRANT USAGE ON SCHEMA acct TO bb_app, bb_reader;
GRANT SELECT ON ALL TABLES IN SCHEMA acct TO bb_app, bb_reader;

-- bb_app: 새 기록 입력
GRANT INSERT ON
    acct.companies, acct.users, acct.company_users,
    acct.partners, acct.fiscal_periods,
    acct.journal_entries, acct.journal_lines,
    acct.evidences, acct.entry_change_logs
TO bb_app;

-- bb_app: 거래처는 이름과 사업자등록번호만 고칠 수 있고, 쓰이지 않은 거래처만 지울 수 있다(FK RESTRICT).
GRANT UPDATE (name, business_no) ON acct.partners TO bb_app;
GRANT DELETE ON acct.partners TO bb_app;

-- bb_app: 월 마감은 마감 여부와 마감한 사용자 두 칸만 바꿀 수 있다.
GRANT UPDATE (is_closed, closed_by) ON acct.fiscal_periods TO bb_app;

GRANT EXECUTE ON FUNCTION acct.check_entry(INTEGER) TO bb_app;

-- 주지 않은 권한: 전표, 분개, 변경 기록, 증빙의 UPDATE, DELETE / 계정과목의 INSERT, UPDATE, DELETE

COMMIT;

-- 7. 확인 1: 추가한 제약조건과 인덱스. 예상: UNIQUE 2개, 인덱스 1개
SELECT conname AS name, 'UNIQUE' AS kind
FROM pg_constraint
WHERE conname IN ('uq_companies_business_no', 'uq_partners_company_business_no')
UNION ALL
SELECT indexname, 'INDEX'
FROM pg_indexes
WHERE schemaname = 'acct'
  AND indexname = 'idx_journal_lines_entry_id'
ORDER BY kind DESC, name;

-- 확인 2: 역할별 테이블 권한. bb_app의 UPDATE, DELETE는 partners(DELETE)뿐이고, 칸 단위 UPDATE는 확인 3에 나온다.
SELECT
    grantee,
    table_name,
    string_agg(privilege_type, ', ' ORDER BY privilege_type) AS privileges
FROM information_schema.table_privileges
WHERE table_schema = 'acct'
  AND grantee IN ('bb_app', 'bb_reader')
GROUP BY grantee, table_name
ORDER BY grantee, table_name;

-- 확인 3: 칸 단위 UPDATE 권한. 예상: partners(name, business_no), fiscal_periods(is_closed, closed_by)
SELECT grantee, table_name, column_name, privilege_type
FROM information_schema.column_privileges
WHERE table_schema = 'acct'
  AND grantee = 'bb_app'
  AND privilege_type = 'UPDATE'
ORDER BY table_name, column_name;
