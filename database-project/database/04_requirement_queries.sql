-- BalanceBook 04 주요 조회
-- 실행 위치: balancebook 데이터베이스, 03_validation.sql이 모두 통과한 뒤
-- 시작 상태: Seed 기준 데이터 (가나카페 10월 전표 4장, 분개 10줄)
-- 완료 상태: 데이터는 바뀌지 않음. 조회 결과 7개
-- 근거: Chapter 08 답안 12번(Q01~Q03), Chapter 10 답안 13번(Q04), 1차 기획안 핵심 기능 3·4(Q05, Q06)
-- 조회만 하는 파일이라 BEGIN, COMMIT이 없습니다.

SELECT current_database();

-- Q01 가나카페의 2026년 10월 전표마다 차변 합계와 대변 합계가 같은가? (Chapter 08 P08-Q01)
-- 결과 한 행: 전표 한 장
-- 예상: 4행. 3줄 330,000/330,000, 3줄 330,000/330,000, 2줄 330,000/330,000, 2줄 1,000,000/1,000,000
SELECT
    je.entry_id,
    je.entry_date,
    je.description,
    COUNT(jl.line_id) AS line_count,
    COALESCE(SUM(jl.debit_amount), 0) AS debit_total,
    COALESCE(SUM(jl.credit_amount), 0) AS credit_total
FROM acct.journal_entries AS je
LEFT JOIN acct.journal_lines AS jl
    ON je.entry_id = jl.entry_id
WHERE je.company_id = 1
  AND je.entry_date BETWEEN DATE '2026-10-01' AND DATE '2026-10-31'
GROUP BY je.entry_id, je.entry_date, je.description
ORDER BY je.entry_date, je.entry_id;

-- Q02 가나카페가 거래처별로 아직 갚지 않은 외상매입금은 얼마인가? (Chapter 08 P08-Q02)
-- 결과 한 행: 외상매입금 분개가 있는 거래처 하나
-- 예상: 1행. 가나로스터리 3줄, 대변 660,000, 차변 330,000, 잔액 330,000
SELECT
    p.partner_id,
    p.name AS partner_name,
    COUNT(jl.line_id) AS line_count,
    SUM(jl.credit_amount) AS credit_total,
    SUM(jl.debit_amount) AS debit_total,
    SUM(jl.credit_amount) - SUM(jl.debit_amount) AS payable_balance
FROM acct.journal_lines AS jl
JOIN acct.accounts AS a
    ON jl.account_id = a.account_id
JOIN acct.partners AS p
    ON jl.partner_id = p.partner_id
WHERE p.company_id = 1
  AND a.name = '외상매입금'
GROUP BY p.partner_id, p.name
ORDER BY p.partner_id;

-- Q03 사업자마다 전표는 몇 장이고 분개는 몇 줄인가? 전표가 없는 사업자도 0으로 보여 준다. (Chapter 08 P08-Q03)
-- 결과 한 행: 사업자 한 곳
-- 예상: 2행. 가나카페 4장 10줄, 다라학원 0장 0줄
SELECT
    c.company_id,
    c.name AS company_name,
    COUNT(DISTINCT je.entry_id) AS entry_count,
    COUNT(jl.line_id) AS line_count
FROM acct.companies AS c
LEFT JOIN acct.journal_entries AS je
    ON c.company_id = je.company_id
LEFT JOIN acct.journal_lines AS jl
    ON je.entry_id = jl.entry_id
GROUP BY c.company_id, c.name
ORDER BY c.company_id;

-- Q04 전표 한 장의 분개를 계정과목명, 거래처명과 함께 본다. (Chapter 10 P10-Q02, 전표 상세 화면)
-- 결과 한 행: 분개 한 줄
-- 예상: 3행. 원재료 차변 300,000, 부가세대급금 차변 30,000, 외상매입금(가나로스터리) 대변 330,000
SELECT
    jl.line_id,
    a.code,
    a.name AS account_name,
    p.name AS partner_name,
    jl.debit_amount,
    jl.credit_amount
FROM acct.journal_lines AS jl
JOIN acct.accounts AS a
    ON a.account_id = jl.account_id
LEFT JOIN acct.partners AS p
    ON p.partner_id = jl.partner_id
WHERE jl.entry_id = 1
ORDER BY jl.line_id;

-- Q05 가나카페의 2026년 10월 말 시산표 (1차 기획안 핵심 기능 3)
-- 결과 한 행: 10월 말까지 분개가 있는 계정과목 하나
-- 차변 합계가 크면 차이를 차변 잔액에, 대변 합계가 크면 차이를 대변 잔액에 적는다.
-- 분개가 없는 상위 계정(유동자산)은 나오지 않는다.
-- 예상: 5행
--   103 보통예금     차변 0          대변 1,330,000  대변 잔액 1,330,000
--   135 부가세대급금 차변 60,000     대변 0          차변 잔액 60,000
--   153 원재료       차변 600,000    대변 0          차변 잔액 600,000
--   251 외상매입금   차변 330,000    대변 660,000    대변 잔액 330,000
--   819 임차료       차변 1,000,000  대변 0          차변 잔액 1,000,000
SELECT
    a.code,
    a.name AS account_name,
    a.account_type,
    SUM(jl.debit_amount) AS debit_total,
    SUM(jl.credit_amount) AS credit_total,
    CASE
        WHEN SUM(jl.debit_amount) > SUM(jl.credit_amount)
            THEN SUM(jl.debit_amount) - SUM(jl.credit_amount)
        ELSE 0
    END AS debit_balance,
    CASE
        WHEN SUM(jl.credit_amount) > SUM(jl.debit_amount)
            THEN SUM(jl.credit_amount) - SUM(jl.debit_amount)
        ELSE 0
    END AS credit_balance
FROM acct.journal_lines AS jl
JOIN acct.journal_entries AS je
    ON je.entry_id = jl.entry_id
JOIN acct.accounts AS a
    ON a.account_id = jl.account_id
WHERE je.company_id = 1
  AND je.entry_date <= DATE '2026-10-31'
GROUP BY a.account_id, a.code, a.name, a.account_type
ORDER BY a.code;

-- Q05 검산: 시산표의 합계를 분개 원본에서 따로 구해 비교한다.
-- 예상: 분개 10줄, 차변 합계 1,990,000 = 대변 합계 1,990,000
--       시산표 차변 잔액 합계 1,660,000 = 대변 잔액 합계 1,660,000
SELECT
    (SELECT COUNT(*)
     FROM acct.journal_lines AS jl
     JOIN acct.journal_entries AS je ON je.entry_id = jl.entry_id
     WHERE je.company_id = 1 AND je.entry_date <= DATE '2026-10-31') AS line_count,
    (SELECT SUM(jl.debit_amount)
     FROM acct.journal_lines AS jl
     JOIN acct.journal_entries AS je ON je.entry_id = jl.entry_id
     WHERE je.company_id = 1 AND je.entry_date <= DATE '2026-10-31') AS debit_total,
    (SELECT SUM(jl.credit_amount)
     FROM acct.journal_lines AS jl
     JOIN acct.journal_entries AS je ON je.entry_id = jl.entry_id
     WHERE je.company_id = 1 AND je.entry_date <= DATE '2026-10-31') AS credit_total,
    SUM(tb.debit_balance) AS debit_balance_total,
    SUM(tb.credit_balance) AS credit_balance_total
FROM (
    SELECT
        CASE
            WHEN SUM(jl.debit_amount) > SUM(jl.credit_amount)
                THEN SUM(jl.debit_amount) - SUM(jl.credit_amount)
            ELSE 0
        END AS debit_balance,
        CASE
            WHEN SUM(jl.credit_amount) > SUM(jl.debit_amount)
                THEN SUM(jl.credit_amount) - SUM(jl.debit_amount)
            ELSE 0
        END AS credit_balance
    FROM acct.journal_lines AS jl
    JOIN acct.journal_entries AS je
        ON je.entry_id = jl.entry_id
    WHERE je.company_id = 1
      AND je.entry_date <= DATE '2026-10-31'
    GROUP BY jl.account_id
) AS tb;

-- Q06 가나카페 전표 중 증빙이 하나도 연결되지 않은 전표 (1차 기획안 핵심 기능 4)
-- 결과 한 행: 증빙이 없는 전표 한 장
-- 예상: 3행. 10월 9일 원두 외상 매입, 10월 20일 외상매입금 지급, 10월 25일 10월 임차료 지급
SELECT
    je.entry_id,
    je.entry_date,
    je.description
FROM acct.journal_entries AS je
LEFT JOIN acct.evidences AS ev
    ON ev.entry_id = je.entry_id
WHERE je.company_id = 1
  AND ev.evidence_id IS NULL
ORDER BY je.entry_date, je.entry_id;
