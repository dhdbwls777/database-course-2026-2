-- BalanceBook 10 최종 조회: 시산표, 손익계산서, 월별 추이, 계정별 원장, 거래처 잔액, 증빙 검토, 역분개 내역, AI 에이전트 시험
-- 실행 위치: balancebook 데이터베이스, 09_business_transactions.sql 실행 후
-- 시작 상태: 전표 12장 (9월 이관 1, 10월 4, 11월 7), 10월과 11월 마감
-- 완료 상태: 데이터는 바뀌지 않음
-- 근거: 1차 기획안 핵심 기능 3(조회, 보고서)과 4(마감, 이력, 증빙), 1차 발표 피드백(AI 에이전트)
-- 보고서는 따로 저장하지 않고 분개에서 매번 집계한다. 그래서 역분개, 정정 전표가 바로 반영된다.

SELECT current_database();


-- R01 가나카페 2026년 11월 말 시산표
-- 결과 한 행: 11월 말까지 분개가 있는 계정과목 하나
-- 예상: 8행
--   103 보통예금     8,200,000 / 3,460,000  차변 잔액 4,740,000
--   135 부가세대급금   100,000 / 0          차변 잔액   100,000
--   153 원재료       1,000,000 / 0          차변 잔액 1,000,000
--   251 외상매입금     660,000 / 1,100,000  대변 잔액   440,000
--   255 부가세예수금         0 / 200,000    대변 잔액   200,000
--   331 자본금               0 / 5,000,000  대변 잔액 5,000,000
--   401 매출                 0 / 2,000,000  대변 잔액 2,000,000
--   819 임차료       2,800,000 / 1,000,000  차변 잔액 1,800,000
--   (상위 계정 유동자산은 분개가 없어 나오지 않는다)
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
  AND je.entry_date <= DATE '2026-11-30'
GROUP BY a.account_id, a.code, a.name, a.account_type
ORDER BY a.code;

-- R01 검산: 분개 원본 합계와 시산표 잔액 합계. 예상: 29줄, 12,760,000 = 12,760,000, 잔액 7,640,000 = 7,640,000
SELECT
    COUNT(*) AS line_count,
    SUM(jl.debit_amount) AS debit_total,
    SUM(jl.credit_amount) AS credit_total,
    (SELECT SUM(GREATEST(t.d - t.c, 0)) FROM (
        SELECT SUM(l.debit_amount) AS d, SUM(l.credit_amount) AS c
        FROM acct.journal_lines AS l
        JOIN acct.journal_entries AS e ON e.entry_id = l.entry_id
        WHERE e.company_id = 1 AND e.entry_date <= DATE '2026-11-30'
        GROUP BY l.account_id) AS t) AS debit_balance_total,
    (SELECT SUM(GREATEST(t.c - t.d, 0)) FROM (
        SELECT SUM(l.debit_amount) AS d, SUM(l.credit_amount) AS c
        FROM acct.journal_lines AS l
        JOIN acct.journal_entries AS e ON e.entry_id = l.entry_id
        WHERE e.company_id = 1 AND e.entry_date <= DATE '2026-11-30'
        GROUP BY l.account_id) AS t) AS credit_balance_total
FROM acct.journal_lines AS jl
JOIN acct.journal_entries AS je
    ON je.entry_id = jl.entry_id
WHERE je.company_id = 1
  AND je.entry_date <= DATE '2026-11-30';


-- R02 가나카페 2026년 11월 손익계산서
-- 결과 한 행: 수익 또는 비용 계정 하나, 마지막 줄은 당기순이익
-- 수익은 대변 - 차변, 비용은 차변 - 대변으로 계산한다.
-- 예상: 매출 2,000,000 / 임차료 800,000 (역분개 -1,000,000, 정정 900,000, 11월분 900,000) / 당기순이익 1,200,000
SELECT
    a.account_type,
    a.code,
    a.name AS account_name,
    SUM(CASE WHEN a.account_type = '수익'
             THEN jl.credit_amount - jl.debit_amount
             ELSE jl.debit_amount - jl.credit_amount END) AS amount
FROM acct.journal_lines AS jl
JOIN acct.journal_entries AS je
    ON je.entry_id = jl.entry_id
JOIN acct.accounts AS a
    ON a.account_id = jl.account_id
WHERE je.company_id = 1
  AND je.entry_date BETWEEN DATE '2026-11-01' AND DATE '2026-11-30'
  AND a.account_type IN ('수익', '비용')
GROUP BY a.account_type, a.code, a.name
UNION ALL
SELECT
    '당기순이익', NULL, NULL,
    SUM(CASE WHEN a.account_type = '수익'
             THEN jl.credit_amount - jl.debit_amount
             ELSE -(jl.debit_amount - jl.credit_amount) END)
FROM acct.journal_lines AS jl
JOIN acct.journal_entries AS je
    ON je.entry_id = jl.entry_id
JOIN acct.accounts AS a
    ON a.account_id = jl.account_id
WHERE je.company_id = 1
  AND je.entry_date BETWEEN DATE '2026-11-01' AND DATE '2026-11-30'
  AND a.account_type IN ('수익', '비용')
ORDER BY 1 DESC, 2;


-- R03 월별 손익 추이 (10월, 11월)
-- 결과 한 행: 한 달
-- 예상: 2026-10 수익 0, 비용 1,000,000, 이익 -1,000,000 / 2026-11 수익 2,000,000, 비용 800,000, 이익 1,200,000
SELECT
    to_char(je.entry_date, 'YYYY-MM') AS year_month,
    SUM(CASE WHEN a.account_type = '수익' THEN jl.credit_amount - jl.debit_amount ELSE 0 END) AS revenue,
    SUM(CASE WHEN a.account_type = '비용' THEN jl.debit_amount - jl.credit_amount ELSE 0 END) AS expense,
    SUM(CASE WHEN a.account_type = '수익' THEN jl.credit_amount - jl.debit_amount ELSE 0 END)
      - SUM(CASE WHEN a.account_type = '비용' THEN jl.debit_amount - jl.credit_amount ELSE 0 END) AS profit
FROM acct.journal_lines AS jl
JOIN acct.journal_entries AS je
    ON je.entry_id = jl.entry_id
JOIN acct.accounts AS a
    ON a.account_id = jl.account_id
WHERE je.company_id = 1
  AND je.entry_date BETWEEN DATE '2026-10-01' AND DATE '2026-11-30'
GROUP BY to_char(je.entry_date, 'YYYY-MM')
ORDER BY year_month;


-- R04 보통예금 계정별 원장 (누적 잔액)
-- 결과 한 행: 보통예금이 쓰인 분개 한 줄
-- 누적 잔액은 그 줄까지의 차변 - 대변을 서브쿼리로 더한다(날짜, 전표 번호, 분개 번호 순).
-- 예상: 8행, 마지막 누적 잔액 4,740,000 (R01 시산표의 보통예금 차변 잔액과 같음)
SELECT
    je.entry_date,
    je.entry_id,
    je.description,
    jl.debit_amount,
    jl.credit_amount,
    (SELECT SUM(l2.debit_amount - l2.credit_amount)
     FROM acct.journal_lines AS l2
     JOIN acct.journal_entries AS e2
         ON e2.entry_id = l2.entry_id
     WHERE e2.company_id = je.company_id
       AND l2.account_id = jl.account_id
       AND (e2.entry_date, e2.entry_id, l2.line_id) <= (je.entry_date, je.entry_id, jl.line_id)
    ) AS running_balance
FROM acct.journal_lines AS jl
JOIN acct.journal_entries AS je
    ON je.entry_id = jl.entry_id
JOIN acct.accounts AS a
    ON a.account_id = jl.account_id
WHERE je.company_id = 1
  AND a.code = '103'
ORDER BY je.entry_date, je.entry_id, jl.line_id;


-- R05 거래처별 남은 외상매입금
-- 결과 한 행: 외상매입금 분개가 있는 거래처 하나
-- 예상: 가나로스터리 330,000 (11/05 매입분), 다온우유 110,000 / 합계 440,000 = 시산표 외상매입금 대변 잔액
SELECT
    p.name AS partner_name,
    SUM(jl.credit_amount) AS credit_total,
    SUM(jl.debit_amount) AS debit_total,
    SUM(jl.credit_amount) - SUM(jl.debit_amount) AS payable_balance
FROM acct.journal_lines AS jl
JOIN acct.journal_entries AS je
    ON je.entry_id = jl.entry_id
JOIN acct.accounts AS a
    ON a.account_id = jl.account_id
JOIN acct.partners AS p
    ON p.partner_id = jl.partner_id
WHERE je.company_id = 1
  AND a.code = '251'
GROUP BY p.partner_id, p.name
ORDER BY p.name;


-- R06 증빙 검토 목록 (미확정 정책 Q3 결정: 막지 않고 검토 목록으로 확인)
-- 결과 한 행: 증빙 금액 합계가 전표 금액(차변 합계)과 다른 전표 한 장
-- 예상: 1행. 11/25 11월 임차료 지급, 전표 900,000, 증빙 990,000 (세금계산서의 부가세 90,000을 확인해야 함)
SELECT
    je.entry_id,
    je.entry_date,
    je.description,
    (SELECT SUM(jl.debit_amount) FROM acct.journal_lines AS jl
     WHERE jl.entry_id = je.entry_id) AS entry_amount,
    (SELECT SUM(ev.amount) FROM acct.evidences AS ev
     WHERE ev.entry_id = je.entry_id) AS evidence_amount
FROM acct.journal_entries AS je
WHERE je.company_id = 1
  AND EXISTS (SELECT 1 FROM acct.evidences AS ev WHERE ev.entry_id = je.entry_id)
  AND (SELECT SUM(jl.debit_amount) FROM acct.journal_lines AS jl WHERE jl.entry_id = je.entry_id)
      <> (SELECT SUM(ev.amount) FROM acct.evidences AS ev WHERE ev.entry_id = je.entry_id)
ORDER BY je.entry_date;


-- R07 역분개 내역 (SELF JOIN: 같은 전표 테이블을 원래 전표와 역분개 전표로 두 번 붙인다)
-- 결과 한 행: 역분개 전표 한 장과 그 원래 전표
-- 예상: 1행. 11/10 10월 임차료 지급 역분개 ↔ 10/25 10월 임차료 지급, 금액 1,000,000
SELECT
    rev.entry_id AS reversal_entry_id,
    rev.entry_date AS reversal_date,
    rev.description AS reversal_description,
    org.entry_id AS original_entry_id,
    org.entry_date AS original_date,
    org.description AS original_description,
    (SELECT SUM(jl.debit_amount) FROM acct.journal_lines AS jl
     WHERE jl.entry_id = org.entry_id) AS original_amount
FROM acct.journal_entries AS rev
JOIN acct.journal_entries AS org
    ON org.entry_id = rev.reversal_of_entry_id
WHERE rev.company_id = 1;


-- R08 역분개와 관련된 전표의 변경 기록
-- 결과 한 행: 변경 기록 한 건
-- 예상: 3행. 원래 전표(10/25)에 생성, 역분개 / 역분개 전표(11/10)에 생성
SELECT
    l.entry_id,
    je.description,
    l.action,
    u.name AS user_name
FROM acct.entry_change_logs AS l
JOIN acct.journal_entries AS je
    ON je.entry_id = l.entry_id
JOIN acct.users AS u
    ON u.user_id = l.user_id
WHERE l.entry_id IN (
    SELECT entry_id FROM acct.journal_entries WHERE reversal_of_entry_id IS NOT NULL
    UNION
    SELECT reversal_of_entry_id FROM acct.journal_entries WHERE reversal_of_entry_id IS NOT NULL
)
ORDER BY l.entry_id, l.log_id;


-- ============================================================
-- AI 에이전트 시험 (1차 발표 피드백)
-- 2026-12-05에 claude.ai의 프로젝트 밖 새 채팅에 테이블 구조, 규칙(PostgreSQL, 조회만), 사업자의 질문 3개를 주고 SQL을 받았다.
-- 프롬프트와 답변 원문은 03_final/appendix.md에 있다. 아래 SQL은 받은 그대로이고 고치지 않았다.
-- 받은 SQL은 조회 전용 계정(bb_reader)과 읽기 전용 트랜잭션에서 실행하고, 위의 R02, R04, R05 결과와 비교한다.
-- ============================================================
BEGIN READ ONLY;
SET LOCAL ROLE bb_reader;

SELECT current_user;  -- 예상: bb_reader

-- A01 질문: "가나카페 11월 순이익이 얼마야?"
-- 예상: 1,200,000 (R02 당기순이익과 같음)
SELECT COALESCE(SUM(COALESCE(l.credit_amount, 0) - COALESCE(l.debit_amount, 0)), 0) AS 순이익
FROM acct.journal_lines l
JOIN acct.journal_entries e ON e.entry_id = l.entry_id
JOIN acct.companies c       ON c.company_id = e.company_id
JOIN acct.accounts a        ON a.account_id = l.account_id
WHERE c.name = '가나카페'
  AND a.account_type IN ('수익', '비용')
  AND e.entry_date >= DATE '2026-11-01'
  AND e.entry_date <  DATE '2026-12-01';

-- A02 질문: "가나카페가 거래처별로 아직 안 갚은 외상매입금 보여줘"
-- 예상: 가나로스터리 330,000, 다온우유 110,000 (R05와 같음)
-- WITH RECURSIVE는 외상매입금 아래 하위 계정까지 찾는 부분이다. bb에는 하위 계정이 없어서 외상매입금 하나만 찾는다.
WITH RECURSIVE ap AS (
  SELECT account_id FROM acct.accounts WHERE name = '외상매입금'
  UNION
  SELECT a.account_id
  FROM acct.accounts a
  JOIN ap ON a.parent_account_id = ap.account_id
)
SELECT COALESCE(p.name, '(거래처 미지정)') AS 거래처명,
       p.business_no AS 사업자등록번호,
       SUM(COALESCE(l.credit_amount, 0) - COALESCE(l.debit_amount, 0)) AS 미지급잔액
FROM acct.journal_lines l
JOIN ap                     ON ap.account_id = l.account_id
JOIN acct.journal_entries e ON e.entry_id = l.entry_id
JOIN acct.companies c       ON c.company_id = e.company_id
LEFT JOIN acct.partners p   ON p.partner_id = l.partner_id
WHERE c.name = '가나카페'
  AND e.entry_date < DATE '2026-12-06'
GROUP BY p.partner_id, p.name, p.business_no
HAVING SUM(COALESCE(l.credit_amount, 0) - COALESCE(l.debit_amount, 0)) > 0
ORDER BY 미지급잔액 DESC;

-- A03 질문: "가나카페 보통예금이 11월에 얼마나 늘었어?"
-- 예상: 1,070,000 (R04 원장의 11월 말 잔액 4,740,000 - 10월 말 잔액 3,670,000)
WITH RECURSIVE bank AS (
  SELECT account_id FROM acct.accounts WHERE name = '보통예금'
  UNION
  SELECT a.account_id
  FROM acct.accounts a
  JOIN bank b ON a.parent_account_id = b.account_id
)
SELECT COALESCE(SUM(COALESCE(l.debit_amount, 0) - COALESCE(l.credit_amount, 0)), 0) AS 보통예금_순증가액
FROM acct.journal_lines l
JOIN bank b                 ON b.account_id = l.account_id
JOIN acct.journal_entries e ON e.entry_id = l.entry_id
JOIN acct.companies c       ON c.company_id = e.company_id
WHERE c.name = '가나카페'
  AND e.entry_date >= DATE '2026-11-01'
  AND e.entry_date <  DATE '2026-12-01';

-- 조회 전용 계정으로 데이터를 바꾸는 SQL이 막히는지는 11_final_tests.sql의 P08~P10에서 확인한다.
ROLLBACK;

SELECT current_user;  -- 예상: 관리자 계정으로 돌아옴
