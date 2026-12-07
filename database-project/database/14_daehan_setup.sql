-- BalanceBook 14 외부 회계 데이터 적재 준비 (가상 회사 ㈜대한 2026년 분개장)
-- 실행 위치: balancebook 데이터베이스, 13_completion_gate.sql까지 실행 후
-- 실행 계정: 관리자(postgres). 칸 추가와 계정과목 추가는 관리자만 할 수 있다(Q4).
-- 시작 상태: 사업자 2곳, 사용자 2명, 계정과목 9개, 전표 12장
-- 완료 상태: 사업자 3곳, 사용자 10명, 계정과목 25개, ㈜대한의 2026년 마감 기간 12개, VIEW 1개, 전표는 그대로 12장
-- 다음 순서: python/load_daehan.py로 분개장 465장을 넣고, 15_audit_queries.sql로 분개 테스트를 한다.
--
-- 자료: 감사 실무 엑셀 자습 워크북의 DATA_분개장 시트(가상 회사 ㈜대한, 2026년, 930줄)를
--       python/data/daehan_journal_2026.csv로 그대로 저장했다. 회사와 숫자는 모두 가상이다.
-- 바꾸는 것: 분개장에 있는 승인자를 담을 칸 journal_entries.approved_by를 추가한다.
--           입력일자는 칸을 추가하지 않고 생성 기록(entry_change_logs)의 changed_at에 넣는다.
-- 주의: 14를 실행하면 사업자 수와 FK 수가 바뀌어 13_completion_gate.sql의 기대값과 맞지 않는다.
--       13은 14를 실행하기 전 상태의 최종 검증표다.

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
    IF NOT EXISTS (SELECT 1 FROM acct.fiscal_periods WHERE company_id = 1 AND year_month = '2026-11' AND is_closed) THEN
        RAISE EXCEPTION '입력 중단: 09_business_transactions.sql을 먼저 실행하세요.';
    END IF;
    IF EXISTS (SELECT 1 FROM acct.companies WHERE name = '㈜대한') THEN
        RAISE EXCEPTION '입력 중단: 14는 이미 실행되었습니다.';
    END IF;
END
$$;

BEGIN;

-- 1. 승인자 칸. 가나카페 전표에는 승인 단계가 없었기 때문에 비워 둘 수 있게 한다.
ALTER TABLE acct.journal_entries
    ADD COLUMN approved_by INTEGER;

ALTER TABLE acct.journal_entries
    ADD CONSTRAINT fk_journal_entries_approved_by
        FOREIGN KEY (approved_by)
        REFERENCES acct.users (user_id)
        ON DELETE RESTRICT;

-- 2. 사업자 1곳, 사용자 8명, 사용자-사업자 연결 8건
--    분개장의 입력자 7명과 승인자 한팀장. '관리자'는 사람 이름이 아닌 공용 계정이지만 분개장에 있는 그대로 넣는다.
--    승인을 하는 한팀장, 오부장은 검토자, 나머지는 회계 담당자다. 예상: 8행
WITH new_company AS (
    INSERT INTO acct.companies (name, business_no)
    VALUES ('㈜대한', '555-55-55555')
    RETURNING company_id
),
new_users AS (
    INSERT INTO acct.users (email, name)
    VALUES
        ('daehan.kim@example.com', '김회계'),
        ('daehan.park@example.com', '박영업'),
        ('daehan.choi@example.com', '최구매'),
        ('daehan.lee@example.com', '이재무'),
        ('daehan.jung@example.com', '정결산'),
        ('daehan.oh@example.com', '오부장'),
        ('daehan.han@example.com', '한팀장'),
        ('daehan.admin@example.com', '관리자')
    RETURNING user_id, name
)
INSERT INTO acct.company_users (company_id, user_id, role)
SELECT
    c.company_id,
    u.user_id,
    CASE WHEN u.name IN ('한팀장', '오부장') THEN '검토자' ELSE '회계 담당자' END
FROM new_company AS c
CROSS JOIN new_users AS u
RETURNING company_id, user_id, role;

-- 3. 계정과목 16개. 분개장의 5자리 계정코드 앞 3자리를 BalanceBook의 코드로 쓴다.
--    10300 보통예금, 15300 원재료, 25100 외상매입금은 이미 있는 103, 153, 251을 그대로 쓴다. 예상: 16행
INSERT INTO acct.accounts (parent_account_id, code, name, account_type)
VALUES
    ((SELECT account_id FROM acct.accounts WHERE code = '100'), '108', '외상매출금', '자산'),
    ((SELECT account_id FROM acct.accounts WHERE code = '100'), '109', '대손충당금', '자산'),
    ((SELECT account_id FROM acct.accounts WHERE code = '100'), '150', '제품', '자산'),
    (NULL, '207', '감가상각누계액(기계장치)', '자산'),
    (NULL, '253', '미지급금', '부채'),
    (NULL, '260', '단기차입금', '부채'),
    (NULL, '404', '제품매출', '수익'),
    (NULL, '455', '제품매출원가', '비용'),
    (NULL, '802', '직원급여', '비용'),
    (NULL, '818', '감가상각비', '비용'),
    (NULL, '824', '운반비', '비용'),
    (NULL, '831', '지급수수료', '비용'),
    (NULL, '833', '광고선전비', '비용'),
    (NULL, '835', '대손상각비', '비용'),
    (NULL, '931', '이자비용', '비용'),
    (NULL, '935', '외화환산손실', '비용')
RETURNING account_id, code, name, account_type;

-- 4. ㈜대한의 2026년 1월~12월 마감 기간. 모두 열린 상태로 만든다. 예상: 12행
INSERT INTO acct.fiscal_periods (company_id, year_month)
SELECT c.company_id, to_char(m, 'YYYY-MM')
FROM acct.companies AS c
CROSS JOIN generate_series(DATE '2026-01-01', DATE '2026-12-01', INTERVAL '1 month') AS m
WHERE c.name = '㈜대한'
RETURNING company_id, year_month, is_closed;

-- 5. 분개 테스트용 VIEW. 전표 한 장을 한 행으로, 입력일자, 입력자와 승인자 이름, 금액을 함께 보여 준다.
--    입력일자는 생성 기록의 시각을 한국 시간 날짜로 바꾼 값이고, 금액은 차변 합계다.
CREATE VIEW acct.entry_overview AS
SELECT
    e.entry_id,
    e.company_id,
    e.entry_date,
    (l.changed_at AT TIME ZONE 'Asia/Seoul')::date AS input_date,
    cu.name AS created_by_name,
    au.name AS approved_by_name,
    e.description,
    t.amount
FROM acct.journal_entries AS e
JOIN acct.users AS cu
    ON cu.user_id = e.created_by
LEFT JOIN acct.users AS au
    ON au.user_id = e.approved_by
JOIN acct.entry_change_logs AS l
    ON l.entry_id = e.entry_id
   AND l.action = '생성'
JOIN (
    SELECT entry_id, SUM(debit_amount) AS amount
    FROM acct.journal_lines
    GROUP BY entry_id
) AS t
    ON t.entry_id = e.entry_id;

GRANT SELECT ON acct.entry_overview TO bb_app, bb_reader;

COMMIT;


-- 확인 1. 예상: 사업자 3, 사용자 10, 계정과목 25, ㈜대한 마감 기간 12, ㈜대한 전표 0, 전체 전표 12
SELECT
    (SELECT COUNT(*) FROM acct.companies) AS companies,
    (SELECT COUNT(*) FROM acct.users) AS users,
    (SELECT COUNT(*) FROM acct.accounts) AS accounts,
    (SELECT COUNT(*) FROM acct.fiscal_periods AS f
     JOIN acct.companies AS c ON c.company_id = f.company_id
     WHERE c.name = '㈜대한') AS daehan_periods,
    (SELECT COUNT(*) FROM acct.journal_entries AS e
     JOIN acct.companies AS c ON c.company_id = e.company_id
     WHERE c.name = '㈜대한') AS daehan_entries,
    (SELECT COUNT(*) FROM acct.journal_entries) AS all_entries;

-- 확인 2. 추가한 칸과 FK. 예상: approved_by integer, 비워 둘 수 있음(YES) / fk_journal_entries_approved_by
SELECT c.column_name, c.data_type, c.is_nullable, k.constraint_name
FROM information_schema.columns AS c
LEFT JOIN information_schema.key_column_usage AS k
    ON k.table_schema = c.table_schema
   AND k.table_name = c.table_name
   AND k.column_name = c.column_name
WHERE c.table_schema = 'acct'
  AND c.table_name = 'journal_entries'
  AND c.column_name = 'approved_by';

-- 확인 3. 서비스 계정이 새 칸에도 입력할 수 있는지, 조회 전용 계정이 VIEW를 볼 수 있는지. 표 전체에 준 INSERT 권한은 새 칸에도 적용된다.
-- 예상: true, true
SELECT
    has_column_privilege('bb_app', 'acct.journal_entries', 'approved_by', 'INSERT') AS bb_app_can_insert_approver,
    has_table_privilege('bb_reader', 'acct.entry_overview', 'SELECT') AS bb_reader_can_read_view;

-- 확인 4. VIEW는 가나카페 전표 12장을 한 행씩 보여 준다. 예상: 12행, 금액 합계 12,760,000 (R01 시산표의 차변 합계와 같음)
SELECT COUNT(*) AS entries, SUM(amount) AS amount_total
FROM acct.entry_overview
WHERE company_id = 1;
