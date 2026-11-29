-- BalanceBook 13 최종 완료 게이트
-- 실행 위치: balancebook 데이터베이스, 07~12 실행 후
-- 시작 상태: 최종 데이터 (전표 12장, 11월 마감, 12월 열림)
-- 완료 상태: 데이터는 바뀌지 않음. 검증표 1개와 요약 1개를 조회함
-- 근거: 최종 보고서의 요구사항, 결정, 테스트 결과에 적은 숫자
-- 03_validation.sql(중간 보고서 기준)은 07 이후 숫자가 바뀌어 더 이상 쓰지 않고, 이 파일이 최종 기준이다.
-- 조회만 하는 파일이라 BEGIN, COMMIT이 없습니다.

SELECT current_database();
SELECT version();

-- 검증표: 기대값과 실제값이 같으면 '통과', 다르면 '확인 필요'
SELECT
    check_id,
    check_name,
    expected,
    actual,
    CASE WHEN expected = actual THEN '통과' ELSE '확인 필요' END AS result
FROM (
    SELECT 'F01' AS check_id, 'acct 테이블 수' AS check_name, 10::NUMERIC AS expected,
           (SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'acct' AND table_type = 'BASE TABLE')::NUMERIC AS actual
    UNION ALL
    SELECT 'F02', 'PRIMARY KEY 수', 10::NUMERIC,
           (SELECT COUNT(*) FROM pg_constraint AS con JOIN pg_namespace AS n ON n.oid = con.connamespace WHERE n.nspname = 'acct' AND con.contype = 'p')::NUMERIC
    UNION ALL
    SELECT 'F03', 'FOREIGN KEY 수', 15::NUMERIC,
           (SELECT COUNT(*) FROM pg_constraint AS con JOIN pg_namespace AS n ON n.oid = con.connamespace WHERE n.nspname = 'acct' AND con.contype = 'f')::NUMERIC
    UNION ALL
    SELECT 'F04', 'ON DELETE RESTRICT인 FK 수', 15::NUMERIC,
           (SELECT COUNT(*) FROM pg_constraint AS con JOIN pg_namespace AS n ON n.oid = con.connamespace WHERE n.nspname = 'acct' AND con.contype = 'f' AND con.confdeltype = 'r')::NUMERIC
    UNION ALL
    SELECT 'F05', 'UNIQUE 수 (중간 5개 + 사업자등록번호 2개)', 7::NUMERIC,
           (SELECT COUNT(*) FROM pg_constraint AS con JOIN pg_namespace AS n ON n.oid = con.connamespace WHERE n.nspname = 'acct' AND con.contype = 'u')::NUMERIC
    UNION ALL
    SELECT 'F06', 'CHECK 수', 5::NUMERIC,
           (SELECT COUNT(*) FROM pg_constraint AS con JOIN pg_namespace AS n ON n.oid = con.connamespace WHERE n.nspname = 'acct' AND con.contype = 'c')::NUMERIC
    UNION ALL
    SELECT 'F07', '업무 인덱스 수 (idx_)', 2::NUMERIC,
           (SELECT COUNT(*) FROM pg_indexes WHERE schemaname = 'acct' AND indexname IN ('idx_journal_lines_entry_id', 'idx_journal_entries_company_date'))::NUMERIC
    UNION ALL
    SELECT 'F08', '전표 검사 함수 acct.check_entry', 1::NUMERIC,
           (SELECT COUNT(*) FROM pg_proc AS p JOIN pg_namespace AS n ON n.oid = p.pronamespace WHERE n.nspname = 'acct' AND p.proname = 'check_entry')::NUMERIC
    UNION ALL
    SELECT 'F09', '역할 bb_app, bb_reader', 2::NUMERIC,
           (SELECT COUNT(*) FROM pg_roles WHERE rolname IN ('bb_app', 'bb_reader'))::NUMERIC
    UNION ALL
    SELECT 'F10', 'bb_app이 전표, 분개, 변경 기록, 증빙을 고치거나 지울 수 있는 권한 수', 0::NUMERIC,
           (SELECT COUNT(*) FROM (VALUES ('acct.journal_entries'), ('acct.journal_lines'), ('acct.entry_change_logs'), ('acct.evidences')) AS t (tbl)
        CROSS JOIN (VALUES ('UPDATE'), ('DELETE')) AS pr (priv)
        WHERE CASE pr.priv WHEN 'UPDATE' THEN has_any_column_privilege('bb_app', t.tbl, 'UPDATE')
                           ELSE has_table_privilege('bb_app', t.tbl, 'DELETE') END)::NUMERIC
    UNION ALL
    SELECT 'F11', 'bb_app이 계정과목을 바꿀 수 있는 권한 수', 0::NUMERIC,
           (SELECT COUNT(*) FROM (VALUES ('INSERT'), ('UPDATE'), ('DELETE')) AS pr (priv)
        WHERE CASE pr.priv WHEN 'DELETE' THEN has_table_privilege('bb_app', 'acct.accounts', 'DELETE')
                           ELSE has_any_column_privilege('bb_app', 'acct.accounts', pr.priv) END)::NUMERIC
    UNION ALL
    SELECT 'F12', 'bb_reader가 조회 말고 할 수 있는 권한 수', 0::NUMERIC,
           (SELECT COUNT(*) FROM information_schema.tables AS t
        CROSS JOIN (VALUES ('INSERT'), ('UPDATE'), ('DELETE')) AS pr (priv)
        WHERE t.table_schema = 'acct' AND t.table_type = 'BASE TABLE'
          AND CASE pr.priv WHEN 'DELETE' THEN has_table_privilege('bb_reader', 'acct.' || t.table_name, 'DELETE')
                           ELSE has_any_column_privilege('bb_reader', 'acct.' || t.table_name, pr.priv) END)::NUMERIC
    UNION ALL
    SELECT 'F13', 'companies 행 수', 2::NUMERIC,
           (SELECT COUNT(*) FROM acct.companies)::NUMERIC
    UNION ALL
    SELECT 'F14', 'users 행 수', 2::NUMERIC,
           (SELECT COUNT(*) FROM acct.users)::NUMERIC
    UNION ALL
    SELECT 'F15', 'company_users 행 수', 3::NUMERIC,
           (SELECT COUNT(*) FROM acct.company_users)::NUMERIC
    UNION ALL
    SELECT 'F16', 'accounts 행 수', 9::NUMERIC,
           (SELECT COUNT(*) FROM acct.accounts)::NUMERIC
    UNION ALL
    SELECT 'F17', 'partners 행 수', 2::NUMERIC,
           (SELECT COUNT(*) FROM acct.partners)::NUMERIC
    UNION ALL
    SELECT 'F18', 'fiscal_periods 행 수', 3::NUMERIC,
           (SELECT COUNT(*) FROM acct.fiscal_periods)::NUMERIC
    UNION ALL
    SELECT 'F19', 'journal_entries 행 수', 12::NUMERIC,
           (SELECT COUNT(*) FROM acct.journal_entries)::NUMERIC
    UNION ALL
    SELECT 'F20', 'journal_lines 행 수', 29::NUMERIC,
           (SELECT COUNT(*) FROM acct.journal_lines)::NUMERIC
    UNION ALL
    SELECT 'F21', 'evidences 행 수', 5::NUMERIC,
           (SELECT COUNT(*) FROM acct.evidences)::NUMERIC
    UNION ALL
    SELECT 'F22', 'entry_change_logs 행 수', 13::NUMERIC,
           (SELECT COUNT(*) FROM acct.entry_change_logs)::NUMERIC
    UNION ALL
    SELECT 'F23', '분개가 2줄 미만이거나 차대가 다른 전표 수', 0::NUMERIC,
           (SELECT COUNT(*) FROM (
        SELECT je.entry_id FROM acct.journal_entries AS je
        LEFT JOIN acct.journal_lines AS jl ON jl.entry_id = je.entry_id
        GROUP BY je.entry_id
        HAVING COUNT(jl.line_id) < 2 OR SUM(jl.debit_amount) <> SUM(jl.credit_amount)) AS t)::NUMERIC
    UNION ALL
    SELECT 'F24', '생성 기록이 없는 전표 수', 0::NUMERIC,
           (SELECT COUNT(*) FROM acct.journal_entries AS je
        WHERE NOT EXISTS (SELECT 1 FROM acct.entry_change_logs AS l WHERE l.entry_id = je.entry_id AND l.action = '생성'))::NUMERIC
    UNION ALL
    SELECT 'F25', '다른 사업자의 거래처가 기록된 분개 수', 0::NUMERIC,
           (SELECT COUNT(*) FROM acct.journal_lines AS jl
        JOIN acct.journal_entries AS je ON je.entry_id = jl.entry_id
        JOIN acct.partners AS p ON p.partner_id = jl.partner_id
        WHERE p.company_id <> je.company_id)::NUMERIC
    UNION ALL
    SELECT 'F26', '원래 전표와 반대로 같지 않은 역분개 전표 수', 0::NUMERIC,
           (SELECT COUNT(*) FROM acct.journal_entries AS r
        WHERE r.reversal_of_entry_id IS NOT NULL
          AND EXISTS (
              (SELECT account_id, partner_id, debit_amount, credit_amount FROM acct.journal_lines WHERE entry_id = r.entry_id
               EXCEPT ALL
               SELECT account_id, partner_id, credit_amount, debit_amount FROM acct.journal_lines WHERE entry_id = r.reversal_of_entry_id)
              UNION ALL
              (SELECT account_id, partner_id, credit_amount, debit_amount FROM acct.journal_lines WHERE entry_id = r.reversal_of_entry_id
               EXCEPT ALL
               SELECT account_id, partner_id, debit_amount, credit_amount FROM acct.journal_lines WHERE entry_id = r.entry_id)))::NUMERIC
    UNION ALL
    SELECT 'F27', '역분개 기록이 남은 원래 전표 수', 1::NUMERIC,
           (SELECT COUNT(*) FROM acct.entry_change_logs WHERE action = '역분개')::NUMERIC
    UNION ALL
    SELECT 'F28', '가나카페 마감된 달 수 (10월, 11월)', 2::NUMERIC,
           (SELECT COUNT(*) FROM acct.fiscal_periods WHERE company_id = 1 AND is_closed = true)::NUMERIC
    UNION ALL
    SELECT 'F29', '가나카페 열린 달 수 (12월)', 1::NUMERIC,
           (SELECT COUNT(*) FROM acct.fiscal_periods WHERE company_id = 1 AND is_closed = false)::NUMERIC
    UNION ALL
    SELECT 'F30', '11월 말 시산표 차변 잔액 합계', 7640000::NUMERIC,
           (SELECT SUM(GREATEST(t.d - t.c, 0)) FROM (SELECT SUM(jl.debit_amount) AS d, SUM(jl.credit_amount) AS c
            FROM acct.journal_lines AS jl JOIN acct.journal_entries AS je ON je.entry_id = jl.entry_id
            WHERE je.company_id = 1 AND je.entry_date <= DATE '2026-11-30'
            GROUP BY jl.account_id) AS t)::NUMERIC
    UNION ALL
    SELECT 'F31', '11월 말 시산표 대변 잔액 합계', 7640000::NUMERIC,
           (SELECT SUM(GREATEST(t.c - t.d, 0)) FROM (SELECT SUM(jl.debit_amount) AS d, SUM(jl.credit_amount) AS c
            FROM acct.journal_lines AS jl JOIN acct.journal_entries AS je ON je.entry_id = jl.entry_id
            WHERE je.company_id = 1 AND je.entry_date <= DATE '2026-11-30'
            GROUP BY jl.account_id) AS t)::NUMERIC
    UNION ALL
    SELECT 'F32', '11월 당기순이익', 1200000::NUMERIC,
           (SELECT SUM(CASE WHEN a.account_type = '수익' THEN jl.credit_amount - jl.debit_amount
                      ELSE -(jl.debit_amount - jl.credit_amount) END)
        FROM acct.journal_lines AS jl
        JOIN acct.journal_entries AS je ON je.entry_id = jl.entry_id
        JOIN acct.accounts AS a ON a.account_id = jl.account_id
        WHERE je.company_id = 1 AND je.entry_date BETWEEN DATE '2026-11-01' AND DATE '2026-11-30'
          AND a.account_type IN ('수익', '비용'))::NUMERIC
    UNION ALL
    SELECT 'F33', '보통예금 11월 말 잔액', 4740000::NUMERIC,
           (SELECT SUM(jl.debit_amount - jl.credit_amount)
        FROM acct.journal_lines AS jl
        JOIN acct.journal_entries AS je ON je.entry_id = jl.entry_id
        JOIN acct.accounts AS a ON a.account_id = jl.account_id
        WHERE je.company_id = 1 AND a.code = '103' AND je.entry_date <= DATE '2026-11-30')::NUMERIC
    UNION ALL
    SELECT 'F34', '남은 외상매입금 (거래처 합계)', 440000::NUMERIC,
           (SELECT SUM(jl.credit_amount - jl.debit_amount)
        FROM acct.journal_lines AS jl
        JOIN acct.journal_entries AS je ON je.entry_id = jl.entry_id
        JOIN acct.accounts AS a ON a.account_id = jl.account_id
        WHERE je.company_id = 1 AND a.code = '251' AND jl.partner_id IS NOT NULL)::NUMERIC
    UNION ALL
    SELECT 'F35', '증빙 검토 목록 전표 수 (금액이 다른 증빙)', 1::NUMERIC,
           (SELECT COUNT(*) FROM acct.journal_entries AS je
        WHERE EXISTS (SELECT 1 FROM acct.evidences AS ev WHERE ev.entry_id = je.entry_id)
          AND (SELECT SUM(jl.debit_amount) FROM acct.journal_lines AS jl WHERE jl.entry_id = je.entry_id)
              <> (SELECT SUM(ev.amount) FROM acct.evidences AS ev WHERE ev.entry_id = je.entry_id))::NUMERIC
) AS checks
ORDER BY check_id;

-- 요약. 예상: 전체 35, 통과 35, 확인 필요 0
SELECT
    COUNT(*) AS total_checks,
    COUNT(*) FILTER (WHERE expected = actual) AS passed,
    COUNT(*) FILTER (WHERE expected IS DISTINCT FROM actual) AS need_check
FROM (
    SELECT 'F01' AS check_id, 'acct 테이블 수' AS check_name, 10::NUMERIC AS expected,
           (SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'acct' AND table_type = 'BASE TABLE')::NUMERIC AS actual
    UNION ALL
    SELECT 'F02', 'PRIMARY KEY 수', 10::NUMERIC,
           (SELECT COUNT(*) FROM pg_constraint AS con JOIN pg_namespace AS n ON n.oid = con.connamespace WHERE n.nspname = 'acct' AND con.contype = 'p')::NUMERIC
    UNION ALL
    SELECT 'F03', 'FOREIGN KEY 수', 15::NUMERIC,
           (SELECT COUNT(*) FROM pg_constraint AS con JOIN pg_namespace AS n ON n.oid = con.connamespace WHERE n.nspname = 'acct' AND con.contype = 'f')::NUMERIC
    UNION ALL
    SELECT 'F04', 'ON DELETE RESTRICT인 FK 수', 15::NUMERIC,
           (SELECT COUNT(*) FROM pg_constraint AS con JOIN pg_namespace AS n ON n.oid = con.connamespace WHERE n.nspname = 'acct' AND con.contype = 'f' AND con.confdeltype = 'r')::NUMERIC
    UNION ALL
    SELECT 'F05', 'UNIQUE 수 (중간 5개 + 사업자등록번호 2개)', 7::NUMERIC,
           (SELECT COUNT(*) FROM pg_constraint AS con JOIN pg_namespace AS n ON n.oid = con.connamespace WHERE n.nspname = 'acct' AND con.contype = 'u')::NUMERIC
    UNION ALL
    SELECT 'F06', 'CHECK 수', 5::NUMERIC,
           (SELECT COUNT(*) FROM pg_constraint AS con JOIN pg_namespace AS n ON n.oid = con.connamespace WHERE n.nspname = 'acct' AND con.contype = 'c')::NUMERIC
    UNION ALL
    SELECT 'F07', '업무 인덱스 수 (idx_)', 2::NUMERIC,
           (SELECT COUNT(*) FROM pg_indexes WHERE schemaname = 'acct' AND indexname IN ('idx_journal_lines_entry_id', 'idx_journal_entries_company_date'))::NUMERIC
    UNION ALL
    SELECT 'F08', '전표 검사 함수 acct.check_entry', 1::NUMERIC,
           (SELECT COUNT(*) FROM pg_proc AS p JOIN pg_namespace AS n ON n.oid = p.pronamespace WHERE n.nspname = 'acct' AND p.proname = 'check_entry')::NUMERIC
    UNION ALL
    SELECT 'F09', '역할 bb_app, bb_reader', 2::NUMERIC,
           (SELECT COUNT(*) FROM pg_roles WHERE rolname IN ('bb_app', 'bb_reader'))::NUMERIC
    UNION ALL
    SELECT 'F10', 'bb_app이 전표, 분개, 변경 기록, 증빙을 고치거나 지울 수 있는 권한 수', 0::NUMERIC,
           (SELECT COUNT(*) FROM (VALUES ('acct.journal_entries'), ('acct.journal_lines'), ('acct.entry_change_logs'), ('acct.evidences')) AS t (tbl)
        CROSS JOIN (VALUES ('UPDATE'), ('DELETE')) AS pr (priv)
        WHERE CASE pr.priv WHEN 'UPDATE' THEN has_any_column_privilege('bb_app', t.tbl, 'UPDATE')
                           ELSE has_table_privilege('bb_app', t.tbl, 'DELETE') END)::NUMERIC
    UNION ALL
    SELECT 'F11', 'bb_app이 계정과목을 바꿀 수 있는 권한 수', 0::NUMERIC,
           (SELECT COUNT(*) FROM (VALUES ('INSERT'), ('UPDATE'), ('DELETE')) AS pr (priv)
        WHERE CASE pr.priv WHEN 'DELETE' THEN has_table_privilege('bb_app', 'acct.accounts', 'DELETE')
                           ELSE has_any_column_privilege('bb_app', 'acct.accounts', pr.priv) END)::NUMERIC
    UNION ALL
    SELECT 'F12', 'bb_reader가 조회 말고 할 수 있는 권한 수', 0::NUMERIC,
           (SELECT COUNT(*) FROM information_schema.tables AS t
        CROSS JOIN (VALUES ('INSERT'), ('UPDATE'), ('DELETE')) AS pr (priv)
        WHERE t.table_schema = 'acct' AND t.table_type = 'BASE TABLE'
          AND CASE pr.priv WHEN 'DELETE' THEN has_table_privilege('bb_reader', 'acct.' || t.table_name, 'DELETE')
                           ELSE has_any_column_privilege('bb_reader', 'acct.' || t.table_name, pr.priv) END)::NUMERIC
    UNION ALL
    SELECT 'F13', 'companies 행 수', 2::NUMERIC,
           (SELECT COUNT(*) FROM acct.companies)::NUMERIC
    UNION ALL
    SELECT 'F14', 'users 행 수', 2::NUMERIC,
           (SELECT COUNT(*) FROM acct.users)::NUMERIC
    UNION ALL
    SELECT 'F15', 'company_users 행 수', 3::NUMERIC,
           (SELECT COUNT(*) FROM acct.company_users)::NUMERIC
    UNION ALL
    SELECT 'F16', 'accounts 행 수', 9::NUMERIC,
           (SELECT COUNT(*) FROM acct.accounts)::NUMERIC
    UNION ALL
    SELECT 'F17', 'partners 행 수', 2::NUMERIC,
           (SELECT COUNT(*) FROM acct.partners)::NUMERIC
    UNION ALL
    SELECT 'F18', 'fiscal_periods 행 수', 3::NUMERIC,
           (SELECT COUNT(*) FROM acct.fiscal_periods)::NUMERIC
    UNION ALL
    SELECT 'F19', 'journal_entries 행 수', 12::NUMERIC,
           (SELECT COUNT(*) FROM acct.journal_entries)::NUMERIC
    UNION ALL
    SELECT 'F20', 'journal_lines 행 수', 29::NUMERIC,
           (SELECT COUNT(*) FROM acct.journal_lines)::NUMERIC
    UNION ALL
    SELECT 'F21', 'evidences 행 수', 5::NUMERIC,
           (SELECT COUNT(*) FROM acct.evidences)::NUMERIC
    UNION ALL
    SELECT 'F22', 'entry_change_logs 행 수', 13::NUMERIC,
           (SELECT COUNT(*) FROM acct.entry_change_logs)::NUMERIC
    UNION ALL
    SELECT 'F23', '분개가 2줄 미만이거나 차대가 다른 전표 수', 0::NUMERIC,
           (SELECT COUNT(*) FROM (
        SELECT je.entry_id FROM acct.journal_entries AS je
        LEFT JOIN acct.journal_lines AS jl ON jl.entry_id = je.entry_id
        GROUP BY je.entry_id
        HAVING COUNT(jl.line_id) < 2 OR SUM(jl.debit_amount) <> SUM(jl.credit_amount)) AS t)::NUMERIC
    UNION ALL
    SELECT 'F24', '생성 기록이 없는 전표 수', 0::NUMERIC,
           (SELECT COUNT(*) FROM acct.journal_entries AS je
        WHERE NOT EXISTS (SELECT 1 FROM acct.entry_change_logs AS l WHERE l.entry_id = je.entry_id AND l.action = '생성'))::NUMERIC
    UNION ALL
    SELECT 'F25', '다른 사업자의 거래처가 기록된 분개 수', 0::NUMERIC,
           (SELECT COUNT(*) FROM acct.journal_lines AS jl
        JOIN acct.journal_entries AS je ON je.entry_id = jl.entry_id
        JOIN acct.partners AS p ON p.partner_id = jl.partner_id
        WHERE p.company_id <> je.company_id)::NUMERIC
    UNION ALL
    SELECT 'F26', '원래 전표와 반대로 같지 않은 역분개 전표 수', 0::NUMERIC,
           (SELECT COUNT(*) FROM acct.journal_entries AS r
        WHERE r.reversal_of_entry_id IS NOT NULL
          AND EXISTS (
              (SELECT account_id, partner_id, debit_amount, credit_amount FROM acct.journal_lines WHERE entry_id = r.entry_id
               EXCEPT ALL
               SELECT account_id, partner_id, credit_amount, debit_amount FROM acct.journal_lines WHERE entry_id = r.reversal_of_entry_id)
              UNION ALL
              (SELECT account_id, partner_id, credit_amount, debit_amount FROM acct.journal_lines WHERE entry_id = r.reversal_of_entry_id
               EXCEPT ALL
               SELECT account_id, partner_id, debit_amount, credit_amount FROM acct.journal_lines WHERE entry_id = r.entry_id)))::NUMERIC
    UNION ALL
    SELECT 'F27', '역분개 기록이 남은 원래 전표 수', 1::NUMERIC,
           (SELECT COUNT(*) FROM acct.entry_change_logs WHERE action = '역분개')::NUMERIC
    UNION ALL
    SELECT 'F28', '가나카페 마감된 달 수 (10월, 11월)', 2::NUMERIC,
           (SELECT COUNT(*) FROM acct.fiscal_periods WHERE company_id = 1 AND is_closed = true)::NUMERIC
    UNION ALL
    SELECT 'F29', '가나카페 열린 달 수 (12월)', 1::NUMERIC,
           (SELECT COUNT(*) FROM acct.fiscal_periods WHERE company_id = 1 AND is_closed = false)::NUMERIC
    UNION ALL
    SELECT 'F30', '11월 말 시산표 차변 잔액 합계', 7640000::NUMERIC,
           (SELECT SUM(GREATEST(t.d - t.c, 0)) FROM (SELECT SUM(jl.debit_amount) AS d, SUM(jl.credit_amount) AS c
            FROM acct.journal_lines AS jl JOIN acct.journal_entries AS je ON je.entry_id = jl.entry_id
            WHERE je.company_id = 1 AND je.entry_date <= DATE '2026-11-30'
            GROUP BY jl.account_id) AS t)::NUMERIC
    UNION ALL
    SELECT 'F31', '11월 말 시산표 대변 잔액 합계', 7640000::NUMERIC,
           (SELECT SUM(GREATEST(t.c - t.d, 0)) FROM (SELECT SUM(jl.debit_amount) AS d, SUM(jl.credit_amount) AS c
            FROM acct.journal_lines AS jl JOIN acct.journal_entries AS je ON je.entry_id = jl.entry_id
            WHERE je.company_id = 1 AND je.entry_date <= DATE '2026-11-30'
            GROUP BY jl.account_id) AS t)::NUMERIC
    UNION ALL
    SELECT 'F32', '11월 당기순이익', 1200000::NUMERIC,
           (SELECT SUM(CASE WHEN a.account_type = '수익' THEN jl.credit_amount - jl.debit_amount
                      ELSE -(jl.debit_amount - jl.credit_amount) END)
        FROM acct.journal_lines AS jl
        JOIN acct.journal_entries AS je ON je.entry_id = jl.entry_id
        JOIN acct.accounts AS a ON a.account_id = jl.account_id
        WHERE je.company_id = 1 AND je.entry_date BETWEEN DATE '2026-11-01' AND DATE '2026-11-30'
          AND a.account_type IN ('수익', '비용'))::NUMERIC
    UNION ALL
    SELECT 'F33', '보통예금 11월 말 잔액', 4740000::NUMERIC,
           (SELECT SUM(jl.debit_amount - jl.credit_amount)
        FROM acct.journal_lines AS jl
        JOIN acct.journal_entries AS je ON je.entry_id = jl.entry_id
        JOIN acct.accounts AS a ON a.account_id = jl.account_id
        WHERE je.company_id = 1 AND a.code = '103' AND je.entry_date <= DATE '2026-11-30')::NUMERIC
    UNION ALL
    SELECT 'F34', '남은 외상매입금 (거래처 합계)', 440000::NUMERIC,
           (SELECT SUM(jl.credit_amount - jl.debit_amount)
        FROM acct.journal_lines AS jl
        JOIN acct.journal_entries AS je ON je.entry_id = jl.entry_id
        JOIN acct.accounts AS a ON a.account_id = jl.account_id
        WHERE je.company_id = 1 AND a.code = '251' AND jl.partner_id IS NOT NULL)::NUMERIC
    UNION ALL
    SELECT 'F35', '증빙 검토 목록 전표 수 (금액이 다른 증빙)', 1::NUMERIC,
           (SELECT COUNT(*) FROM acct.journal_entries AS je
        WHERE EXISTS (SELECT 1 FROM acct.evidences AS ev WHERE ev.entry_id = je.entry_id)
          AND (SELECT SUM(jl.debit_amount) FROM acct.journal_lines AS jl WHERE jl.entry_id = je.entry_id)
              <> (SELECT SUM(ev.amount) FROM acct.evidences AS ev WHERE ev.entry_id = je.entry_id))::NUMERIC
) AS checks;
