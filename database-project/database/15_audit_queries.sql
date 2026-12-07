-- BalanceBook 15 ㈜대한 분개 테스트 (감사인이 눈여겨보는 전표 찾기)
-- 실행 위치: balancebook 데이터베이스, 14_daehan_setup.sql과 python/load_daehan.py 실행 후
-- 실행 계정: 조회 전용 계정 bb_reader, 읽기 전용 트랜잭션. 끝에서 ROLLBACK하기 때문에 데이터는 바뀌지 않는다.
-- 시작 상태 = 완료 상태: ㈜대한 전표 465장, 분개 930줄
--
-- 기대값: J01~J06은 같은 분개장을 담은 엑셀 워크북의 06_필터 과제 정답(CHK 시트)이다.
--         엑셀 정답은 '행 수'(분개 줄 수)로 적혀 있어서 SQL도 분개 줄 수로 센다. 전표 1장 = 2줄이다.
--         J07~J09는 넣기 전에 pandas로 CSV에서 계산한 값이다.

BEGIN READ ONLY;
SET LOCAL ROLE bb_reader;

SELECT current_user AS role_now, current_setting('transaction_read_only') AS read_only;  -- 예상: bb_reader, on


-- J00 적재 확인. 예상: 전표 465, 분개 930, 차변 합계 = 대변 합계 = 30,919,683,000, 거래처 29, 입력자 7
SELECT
    COUNT(DISTINCT e.entry_id) AS entries,
    COUNT(*) AS lines,
    SUM(jl.debit_amount) AS debit_total,
    SUM(jl.credit_amount) AS credit_total,
    (SELECT COUNT(*) FROM acct.partners AS p WHERE p.company_id = e.company_id) AS partners,
    COUNT(DISTINCT e.created_by) AS input_users
FROM acct.journal_entries AS e
JOIN acct.journal_lines AS jl
    ON jl.entry_id = e.entry_id
WHERE e.company_id = (SELECT company_id FROM acct.companies WHERE name = '㈜대한')
GROUP BY e.company_id;


-- J01 큰 금액 출금: 보통예금 대변 5천만 원 이상 (워크북 6-1)
-- 예상: 76줄, 대변 합계 8,780,252,300
SELECT COUNT(*) AS lines, SUM(jl.credit_amount) AS credit_total
FROM acct.journal_lines AS jl
JOIN acct.journal_entries AS e
    ON e.entry_id = jl.entry_id
JOIN acct.accounts AS a
    ON a.account_id = jl.account_id
WHERE e.company_id = (SELECT company_id FROM acct.companies WHERE name = '㈜대한')
  AND a.code = '103'
  AND jl.credit_amount >= 50000000;


-- J02 적요에 '조정'이 들어간 분개 (워크북 6-2). 정상 거래 흐름 밖의 수정 분개
-- 예상: 14줄, 전표 7장
SELECT
    COUNT(*) AS lines,
    COUNT(DISTINCT o.entry_id) AS entries
FROM acct.entry_overview AS o
JOIN acct.journal_lines AS jl
    ON jl.entry_id = o.entry_id
WHERE o.company_id = (SELECT company_id FROM acct.companies WHERE name = '㈜대한')
  AND o.description LIKE '%조정%';


-- J03 결산일 이후에 입력한 결산일 이전 전표 (워크북 6-3). 결산 숫자를 맞추려는 사후 수정
-- 예상: 16줄, 전표 8장. 모두 12/31자 전표이고 2027-01-04 ~ 2027-01-13에 입력
SELECT
    o.description,
    o.entry_date,
    o.input_date,
    o.created_by_name,
    o.approved_by_name,
    o.amount,
    (SELECT COUNT(*) FROM acct.journal_lines AS jl WHERE jl.entry_id = o.entry_id) AS lines
FROM acct.entry_overview AS o
WHERE o.company_id = (SELECT company_id FROM acct.companies WHERE name = '㈜대한')
  AND o.entry_date <= DATE '2026-12-31'
  AND o.input_date >= DATE '2027-01-01'
ORDER BY o.input_date;


-- J04 주말에 입력한 전표 (워크북 6-4). 통제가 약한 시간대의 입력
-- ISODOW는 월요일 1 ~ 일요일 7이다.
-- 예상: 전표 6장 (12줄). 토요일 2장, 일요일 4장
SELECT
    o.description,
    o.entry_date,
    o.input_date,
    CASE EXTRACT(ISODOW FROM o.input_date) WHEN 6 THEN '토' ELSE '일' END AS input_weekday,
    o.created_by_name,
    o.amount
FROM acct.entry_overview AS o
WHERE o.company_id = (SELECT company_id FROM acct.companies WHERE name = '㈜대한')
  AND EXTRACT(ISODOW FROM o.input_date) IN (6, 7)
ORDER BY o.input_date;


-- J05 입력자와 승인자가 같은 분개 또는 1억 원 이상이면서 1천만 원 단위로 딱 떨어지는 차변 (워크북 6-5)
-- 앞의 것은 승인 통제(직무 분리) 우회, 뒤의 것은 추정하거나 임의로 정한 금액일 수 있다.
-- 예상: 14줄 (자기 승인 10줄, 큰 끝자리 0 금액 5줄, 둘 다인 줄 1줄)
SELECT
    COUNT(*) AS lines,
    SUM(CASE WHEN o.created_by_name = o.approved_by_name THEN 1 ELSE 0 END) AS self_approved_lines,
    SUM(CASE WHEN jl.debit_amount >= 100000000 AND jl.debit_amount % 10000000 = 0 THEN 1 ELSE 0 END) AS round_amount_lines
FROM acct.entry_overview AS o
JOIN acct.journal_lines AS jl
    ON jl.entry_id = o.entry_id
WHERE o.company_id = (SELECT company_id FROM acct.companies WHERE name = '㈜대한')
  AND (o.created_by_name = o.approved_by_name
       OR (jl.debit_amount >= 100000000 AND jl.debit_amount % 10000000 = 0));


-- J06 입력자 목록 (워크북 6-6). 사람 이름이 아닌 공용 계정이 있는지 본다.
-- 예상: 7명. 김회계 179장, 박영업 124장, 최구매 81장, 이재무 70장, 정결산 7장, 관리자 2장, 오부장 2장
SELECT o.created_by_name, COUNT(*) AS entries
FROM acct.entry_overview AS o
WHERE o.company_id = (SELECT company_id FROM acct.companies WHERE name = '㈜대한')
GROUP BY o.created_by_name
ORDER BY entries DESC, o.created_by_name;


-- J07 전표일자보다 7일 넘게 늦게 입력한 전표
-- 예상: 4장, 가장 늦은 입력은 13일 뒤 (12/31자 12월 매출 추가 계상, 2027-01-13 입력)
SELECT
    o.description,
    o.entry_date,
    o.input_date,
    o.input_date - o.entry_date AS days_late,
    o.created_by_name,
    o.amount
FROM acct.entry_overview AS o
WHERE o.company_id = (SELECT company_id FROM acct.companies WHERE name = '㈜대한')
  AND o.input_date - o.entry_date > 7
ORDER BY days_late DESC;


-- J08 위험 신호가 2개 이상 겹치는 전표
-- 신호 6개: 결산일 이후 입력, 주말 입력, 자기 승인, 1억 이상 1천만 단위 금액, 적요 '조정', 관리자 계정 입력
-- 예상: 7장. 12월 매출 추가 계상(관리자, 결산일 이후, 자기 승인)이 3개로 가장 많다.
--       신호가 1개 이상인 전표는 25장이다(둘째 SELECT).
WITH flags AS (
    SELECT
        o.*,
        (o.input_date >= DATE '2027-01-01')::int AS after_close,
        (EXTRACT(ISODOW FROM o.input_date) IN (6, 7))::int AS weekend,
        (o.created_by_name = o.approved_by_name)::int AS self_approved,
        (o.amount >= 100000000 AND o.amount % 10000000 = 0)::int AS round_amount,
        (o.description LIKE '%조정%')::int AS adjustment,
        (o.created_by_name = '관리자')::int AS admin_account
    FROM acct.entry_overview AS o
    WHERE o.company_id = (SELECT company_id FROM acct.companies WHERE name = '㈜대한')
)
SELECT
    description, entry_date, input_date, created_by_name, approved_by_name, amount,
    after_close + weekend + self_approved + round_amount + adjustment + admin_account AS signals,
    after_close, weekend, self_approved, round_amount, adjustment, admin_account
FROM flags
WHERE after_close + weekend + self_approved + round_amount + adjustment + admin_account >= 2
ORDER BY signals DESC, entry_date, description;

SELECT COUNT(*) AS entries_with_any_signal
FROM acct.entry_overview AS o
WHERE o.company_id = (SELECT company_id FROM acct.companies WHERE name = '㈜대한')
  AND (o.input_date >= DATE '2027-01-01'
       OR EXTRACT(ISODOW FROM o.input_date) IN (6, 7)
       OR o.created_by_name = o.approved_by_name
       OR (o.amount >= 100000000 AND o.amount % 10000000 = 0)
       OR o.description LIKE '%조정%'
       OR o.created_by_name = '관리자');


-- J09 월별 제품매출과 그중 결산일 이후 입력 또는 자기 승인으로 들어온 매출
-- 매출은 대변 - 차변. 예상: 12행, 12월이 1,043,769,900으로 가장 크다.
--       12월 매출 중 결산일 이후 입력 276,000,000, 자기 승인 290,000,000이고, 90,000,000은 둘 다 해당한다.
--       둘 중 하나라도 해당하는 12월 매출은 476,000,000으로 12월 매출의 약 46%다.
SELECT
    to_char(o.entry_date, 'YYYY-MM') AS year_month,
    SUM(jl.credit_amount - jl.debit_amount) AS net_sales,
    SUM(CASE WHEN o.input_date >= DATE '2027-01-01' THEN jl.credit_amount - jl.debit_amount ELSE 0 END) AS after_close_sales,
    SUM(CASE WHEN o.created_by_name = o.approved_by_name THEN jl.credit_amount - jl.debit_amount ELSE 0 END) AS self_approved_sales
FROM acct.entry_overview AS o
JOIN acct.journal_lines AS jl
    ON jl.entry_id = o.entry_id
JOIN acct.accounts AS a
    ON a.account_id = jl.account_id
WHERE o.company_id = (SELECT company_id FROM acct.companies WHERE name = '㈜대한')
  AND a.code = '404'
GROUP BY to_char(o.entry_date, 'YYYY-MM')
ORDER BY year_month;

-- J09 연간 합계. 예상: 6,816,780,500
SELECT SUM(jl.credit_amount - jl.debit_amount) AS net_sales_2026
FROM acct.journal_lines AS jl
JOIN acct.journal_entries AS e
    ON e.entry_id = jl.entry_id
JOIN acct.accounts AS a
    ON a.account_id = jl.account_id
WHERE e.company_id = (SELECT company_id FROM acct.companies WHERE name = '㈜대한')
  AND a.code = '404';


-- J10 엑셀 워크북 정답(CHK 시트)과 한 번에 비교. 예상: 7개 모두 일치
WITH daehan_lines AS (
    SELECT o.*, jl.debit_amount, jl.credit_amount, a.code
    FROM acct.entry_overview AS o
    JOIN acct.journal_lines AS jl
        ON jl.entry_id = o.entry_id
    JOIN acct.accounts AS a
        ON a.account_id = jl.account_id
    WHERE o.company_id = (SELECT company_id FROM acct.companies WHERE name = '㈜대한')
),
results (task, excel_answer, sql_result) AS (
    SELECT '6-1 보통예금 대변 5천만 원 이상 행 수', 76, COUNT(*)
    FROM daehan_lines WHERE code = '103' AND credit_amount >= 50000000
    UNION ALL
    SELECT '6-1 그 행들의 대변 합계', 8780252300, SUM(credit_amount)
    FROM daehan_lines WHERE code = '103' AND credit_amount >= 50000000
    UNION ALL
    SELECT '6-2 적요에 조정이 들어간 행 수', 14, COUNT(*)
    FROM daehan_lines WHERE description LIKE '%조정%'
    UNION ALL
    SELECT '6-3 결산일 이후 입력 행 수', 16, COUNT(*)
    FROM daehan_lines WHERE entry_date <= DATE '2026-12-31' AND input_date >= DATE '2027-01-01'
    UNION ALL
    SELECT '6-4 주말 입력 행 수', 12, COUNT(*)
    FROM daehan_lines WHERE EXTRACT(ISODOW FROM input_date) IN (6, 7)
    UNION ALL
    SELECT '6-5 자기 승인 또는 큰 끝자리 0 금액 행 수', 14, COUNT(*)
    FROM daehan_lines
    WHERE created_by_name = approved_by_name
       OR (debit_amount >= 100000000 AND debit_amount % 10000000 = 0)
    UNION ALL
    SELECT '6-6 입력자 수', 7, COUNT(DISTINCT created_by_name)
    FROM daehan_lines
)
SELECT
    task,
    excel_answer,
    sql_result,
    CASE WHEN excel_answer = sql_result THEN '일치' ELSE '확인 필요' END AS result
FROM results;

ROLLBACK;
