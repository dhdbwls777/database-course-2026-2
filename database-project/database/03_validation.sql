-- BalanceBook 03 기준 상태 검증
-- 실행 위치: balancebook 데이터베이스, 01_schema.sql과 02_seed.sql 실행 후
-- 시작 상태: Seed 기준 데이터가 들어 있음
-- 완료 상태: 데이터는 바뀌지 않음. 검증표 1개와 인덱스 목록 1개를 조회함
-- 근거: Chapter 07 답안 13번의 완료 기준 1~5, Chapter 06 답안 10-3의 P06-C05
-- 조회만 하는 파일이라 BEGIN, COMMIT이 없습니다.

SELECT current_database();
SELECT current_user;

DO $$
BEGIN
    IF current_database() <> 'balancebook' THEN
        RAISE EXCEPTION
            '검증 중단: 현재 데이터베이스는 %입니다. balancebook에 연결하세요.',
            current_database();
    END IF;
END
$$;

-- 검증표: 기대값과 실제값이 같으면 '통과', 다르면 '확인 필요'
SELECT
    check_id,
    check_name,
    expected,
    actual,
    CASE WHEN expected = actual THEN '통과' ELSE '확인 필요' END AS result
FROM (
    -- 구조: 테이블과 제약조건 수 (01_schema.sql 기준)
    SELECT 'V01' AS check_id, 'acct 테이블 수' AS check_name, 10 AS expected,
           (SELECT COUNT(*)
            FROM information_schema.tables
            WHERE table_schema = 'acct'
              AND table_type = 'BASE TABLE') AS actual
    UNION ALL
    SELECT 'V02', 'PRIMARY KEY 수', 10,
           (SELECT COUNT(*)
            FROM pg_constraint AS con
            JOIN pg_namespace AS n ON n.oid = con.connamespace
            WHERE n.nspname = 'acct' AND con.contype = 'p')
    UNION ALL
    SELECT 'V03', 'FOREIGN KEY 수', 15,
           (SELECT COUNT(*)
            FROM pg_constraint AS con
            JOIN pg_namespace AS n ON n.oid = con.connamespace
            WHERE n.nspname = 'acct' AND con.contype = 'f')
    UNION ALL
    SELECT 'V04', 'ON DELETE RESTRICT인 FK 수', 15,
           (SELECT COUNT(*)
            FROM pg_constraint AS con
            JOIN pg_namespace AS n ON n.oid = con.connamespace
            WHERE n.nspname = 'acct' AND con.contype = 'f' AND con.confdeltype = 'r')
    UNION ALL
    SELECT 'V05', 'UNIQUE 수', 5,
           (SELECT COUNT(*)
            FROM pg_constraint AS con
            JOIN pg_namespace AS n ON n.oid = con.connamespace
            WHERE n.nspname = 'acct' AND con.contype = 'u')
    UNION ALL
    SELECT 'V06', 'CHECK 수', 5,
           (SELECT COUNT(*)
            FROM pg_constraint AS con
            JOIN pg_namespace AS n ON n.oid = con.connamespace
            WHERE n.nspname = 'acct' AND con.contype = 'c')

    -- 데이터: Seed 행 수 (02_seed.sql 기준)
    UNION ALL
    SELECT 'V07', 'companies 행 수', 2, (SELECT COUNT(*) FROM acct.companies)
    UNION ALL
    SELECT 'V08', 'users 행 수', 2, (SELECT COUNT(*) FROM acct.users)
    UNION ALL
    SELECT 'V09', 'company_users 행 수', 3, (SELECT COUNT(*) FROM acct.company_users)
    UNION ALL
    SELECT 'V10', 'accounts 행 수', 6, (SELECT COUNT(*) FROM acct.accounts)
    UNION ALL
    SELECT 'V11', 'partners 행 수', 1, (SELECT COUNT(*) FROM acct.partners)
    UNION ALL
    SELECT 'V12', 'fiscal_periods 행 수', 2, (SELECT COUNT(*) FROM acct.fiscal_periods)
    UNION ALL
    SELECT 'V13', 'journal_entries 행 수', 4, (SELECT COUNT(*) FROM acct.journal_entries)
    UNION ALL
    SELECT 'V14', 'journal_lines 행 수', 10, (SELECT COUNT(*) FROM acct.journal_lines)
    UNION ALL
    SELECT 'V15', 'evidences 행 수', 1, (SELECT COUNT(*) FROM acct.evidences)
    UNION ALL
    SELECT 'V16', 'entry_change_logs 행 수', 4, (SELECT COUNT(*) FROM acct.entry_change_logs)

    -- 업무 규칙: 제약조건으로 막지 못해 데이터를 직접 세어 확인하는 규칙
    UNION ALL
    SELECT 'V17', '분개가 2줄 미만인 전표 수', 0,
           (SELECT COUNT(*)
            FROM (
                SELECT je.entry_id
                FROM acct.journal_entries AS je
                LEFT JOIN acct.journal_lines AS jl
                    ON jl.entry_id = je.entry_id
                GROUP BY je.entry_id
                HAVING COUNT(jl.line_id) < 2
            ) AS t)
    UNION ALL
    SELECT 'V18', '차변 합계와 대변 합계가 다른 전표 수', 0,
           (SELECT COUNT(*)
            FROM (
                SELECT jl.entry_id
                FROM acct.journal_lines AS jl
                GROUP BY jl.entry_id
                HAVING SUM(jl.debit_amount) <> SUM(jl.credit_amount)
            ) AS t)
    UNION ALL
    SELECT 'V19', '생성 기록이 없는 전표 수', 0,
           (SELECT COUNT(*)
            FROM acct.journal_entries AS je
            WHERE NOT EXISTS (
                SELECT 1
                FROM acct.entry_change_logs AS l
                WHERE l.entry_id = je.entry_id
                  AND l.action = '생성'
            ))
    UNION ALL
    SELECT 'V20', '다른 사업자의 거래처가 기록된 분개 수', 0,
           (SELECT COUNT(*)
            FROM acct.journal_lines AS jl
            JOIN acct.journal_entries AS je
                ON je.entry_id = jl.entry_id
            JOIN acct.partners AS p
                ON p.partner_id = jl.partner_id
            WHERE p.company_id <> je.company_id)
    UNION ALL
    SELECT 'V21', '마감된 달에 들어 있는 전표 수 (10월 4장)', 4,
           (SELECT COUNT(*)
            FROM acct.journal_entries AS je
            JOIN acct.fiscal_periods AS fp
                ON fp.company_id = je.company_id
               AND fp.year_month = to_char(je.entry_date, 'YYYY-MM')
            WHERE fp.is_closed = true)
) AS checks
ORDER BY check_id;

-- 참고: 지금 있는 인덱스 목록
-- PRIMARY KEY 10개와 UNIQUE 5개가 만든 인덱스 15개가 기준이다.
-- Chapter 10에서 정한 idx_journal_lines_entry_id가 이미 있으면 16개로 보인다.
SELECT
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'acct'
ORDER BY tablename, indexname;
