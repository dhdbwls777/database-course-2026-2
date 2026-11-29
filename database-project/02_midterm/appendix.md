# BalanceBook 2차 중간 보고서 별첨

> 메인 보고서: `midterm_report.md`  
> 실행 환경: Windows, PostgreSQL 18.6, DBeaver 26.2.3 / 실행일: 2026.11.27.

| 별첨 | 내용 |
| --- | --- |
| A | 실행 화면: ERD 원본, 03~06 실행 결과 |
| B | SQL 파일 6개 원문 |
| C | 설계 근거 문서 |

---

## 별첨 A. 실행 화면

### A-1. ERD 원본

**BalanceBook ERD. 테이블 10개, FK 15개.**

![BalanceBook ERD. 테이블 10개, FK 15개.](images/erd.png)

### A-2. 기준 상태 검증 (`03_validation.sql`)

**구조와 기준 데이터를 확인한 21개 항목이 모두 통과했다. 항목별 내용은 아래 표와 같고, 실제 값이 모두 기대값과 같았다.**

![구조와 기준 데이터를 확인한 21개 항목이 모두 통과했다. 항목별 내용은 아래 표와 같고, 실제 값이 모두 기대값과 같았다.](images/cropped/03_validation.png)

| 구분 | 확인 내용 | 기대값 |
| --- | --- | ---: |
| 구조 | acct 스키마의 테이블 수 | 10 |
| 구조 | PK 수 | 10 |
| 구조 | FK 수 | 15 |
| 구조 | ON DELETE RESTRICT인 FK 수 | 15 |
| 구조 | UNIQUE 수 | 5 |
| 구조 | CHECK 수 | 5 |
| 기준 데이터 | companies 행 수 | 2 |
| 기준 데이터 | users 행 수 | 2 |
| 기준 데이터 | company_users 행 수 | 3 |
| 기준 데이터 | accounts 행 수 | 6 |
| 기준 데이터 | partners 행 수 | 1 |
| 기준 데이터 | fiscal_periods 행 수 | 2 |
| 기준 데이터 | journal_entries 행 수 | 4 |
| 기준 데이터 | journal_lines 행 수 | 10 |
| 기준 데이터 | evidences 행 수 | 1 |
| 기준 데이터 | entry_change_logs 행 수 | 4 |
| 업무 규칙 | 분개가 2줄 미만인 전표 수 | 0 |
| 업무 규칙 | 차변 합계와 대변 합계가 다른 전표 수 | 0 |
| 업무 규칙 | 생성 기록이 없는 전표 수 | 0 |
| 업무 규칙 | 다른 사업자의 거래처가 기록된 분개 수 | 0 |
| 업무 규칙 | 마감된 10월에 들어 있는 전표 수 | 4 |

**현재 인덱스는 15개다. PK 10개와 UNIQUE 5개를 만들 때 자동으로 생긴 것뿐이고, 분개를 전표 번호로 찾는 인덱스는 아직 없다.**

![현재 인덱스는 15개다. PK 10개와 UNIQUE 5개를 만들 때 자동으로 생긴 것뿐이고, 분개를 전표 번호로 찾는 인덱스는 아직 없다.](images/cropped/03_indexes.png)

### A-3. 주요 조회 (`04_requirement_queries.sql`)

**10월 전표마다 차변 합계와 대변 합계를 구했다. 전표 4장 모두 두 합계가 같다.**

![10월 전표마다 차변 합계와 대변 합계를 구했다. 전표 4장 모두 두 합계가 같다.](images/cropped/04_q01_entry_balance.png)

**거래처별로 남은 외상매입금을 구했다. 가나로스터리에 330,000이 남아 있다.**

![거래처별로 남은 외상매입금을 구했다. 가나로스터리에 330,000이 남아 있다.](images/cropped/04_q02_payable.png)

**사업자별 전표 수와 분개 수를 구했다. 전표가 없는 다라학원도 빠지지 않고 0으로 나온다.**

![사업자별 전표 수와 분개 수를 구했다. 전표가 없는 다라학원도 빠지지 않고 0으로 나온다.](images/cropped/04_q03_company_counts.png)

**원두 외상 매입 전표 한 장의 분개 상세다. 분개 3줄이 나오고, 외상매입금 줄에만 거래처가 적혀 있다.**

![원두 외상 매입 전표 한 장의 분개 상세다. 분개 3줄이 나오고, 외상매입금 줄에만 거래처가 적혀 있다.](images/cropped/04_q04_entry_detail.png)

**가나카페의 10월 말 시산표다. 기초 잔액이 없어서 보통예금이 대변 잔액 1,330,000, 즉 음수로 나온다.**

![가나카페의 10월 말 시산표다. 기초 잔액이 없어서 보통예금이 대변 잔액 1,330,000, 즉 음수로 나온다.](images/cropped/04_q05_trial_balance.png)

**시산표 검산이다. 분개 10줄의 차변 합계와 대변 합계가 1,990,000으로 같고, 차변 잔액 합계와 대변 잔액 합계도 1,660,000으로 같다.**

![시산표 검산이다. 분개 10줄의 차변 합계와 대변 합계가 1,990,000으로 같고, 차변 잔액 합계와 대변 잔액 합계도 1,660,000으로 같다.](images/cropped/04_q05_check.png)

**증빙이 없는 전표를 찾았다. 전표 4장 중 증빙이 있는 1장을 뺀 3장이 나온다.**

![증빙이 없는 전표를 찾았다. 전표 4장 중 증빙이 있는 1장을 뺀 3장이 나온다.](images/cropped/04_q06_no_evidence.png)

### A-4. 전표 저장 트랜잭션 (`05_transaction_checks.sql`)

**테스트 전 상태다. 전표 4장, 분개 10줄, 생성 기록 4건이 있고 11월은 아직 마감되지 않았다.**

![테스트 전 상태다. 전표 4장, 분개 10줄, 생성 기록 4건이 있고 11월은 아직 마감되지 않았다.](images/cropped/05_t01_start.png)

**정상 저장 테스트. 11월 마감 기간 행을 잠그는 조회가 1행을 반환했다. 11월이 열려 있어서 전표를 넣을 수 있다는 뜻이다.**

![정상 저장 테스트. 11월 마감 기간 행을 잠그는 조회가 1행을 반환했다. 11월이 열려 있어서 전표를 넣을 수 있다는 뜻이다.](images/cropped/05_t01_lock.png)

**정상 저장 테스트. 입력 직후 새 전표 번호 5와 생성 기록 번호 5가 반환되었다.**

![정상 저장 테스트. 입력 직후 새 전표 번호 5와 생성 기록 번호 5가 반환되었다.](images/cropped/05_t01_insert_returning.png)

**정상 저장 테스트. 트랜잭션 안에서 다시 세면 전표 5장, 분개 13줄, 생성 기록 5건이다. 전표 1장, 분개 3줄, 생성 기록 1건이 늘었다.**

![정상 저장 테스트. 트랜잭션 안에서 다시 세면 전표 5장, 분개 13줄, 생성 기록 5건이다. 전표 1장, 분개 3줄, 생성 기록 1건이 늘었다.](images/cropped/05_t01_inside_counts.png)

**정상 저장 테스트. 새 전표는 11월 5일 날짜에 분개 3줄이고, 차변 합계와 대변 합계가 모두 330,000이다.**

![정상 저장 테스트. 새 전표는 11월 5일 날짜에 분개 3줄이고, 차변 합계와 대변 합계가 모두 330,000이다.](images/cropped/05_t01_new_entry.png)

**정상 저장 테스트. 테스트라서 ROLLBACK했고, 다시 세면 전표 4장, 분개 10줄, 생성 기록 4건으로 돌아왔다. 11월 전표는 0장이다.**

![정상 저장 테스트. 테스트라서 ROLLBACK했고, 다시 세면 전표 4장, 분개 10줄, 생성 기록 4건으로 돌아왔다. 11월 전표는 0장이다.](images/cropped/05_t01_after_rollback.png)

**대변 금액 오류 테스트. 외상매입금 대변을 300,000으로 잘못 넣었는데도 오류 없이 들어가 전표 번호 6이 반환되었다. 앞 테스트를 ROLLBACK해도 자동 번호는 되돌아가지 않아서 5가 아니라 6이다.**

![대변 금액 오류 테스트. 외상매입금 대변을 300,000으로 잘못 넣었는데도 오류 없이 들어가 전표 번호 6이 반환되었다. 앞 테스트를 ROLLBACK해도 자동 번호는 되돌아가지 않아서 5가 아니라 6이다.](images/cropped/05_t02_insert_returning.png)

**대변 금액 오류 테스트. COMMIT 전 검증에서 차변과 대변 합계가 다른 전표가 있다는 오류가 나서 저장되지 않았다.**

![대변 금액 오류 테스트. COMMIT 전 검증에서 차변과 대변 합계가 다른 전표가 있다는 오류가 나서 저장되지 않았다.](images/cropped/05_t02_error.png)

**대변 금액 오류 테스트. ROLLBACK한 뒤 다시 세면 전표 4장, 분개 10줄, 생성 기록 4건으로 처음과 같다. 11월 전표는 0장이다.**

![대변 금액 오류 테스트. ROLLBACK한 뒤 다시 세면 전표 4장, 분개 10줄, 생성 기록 4건으로 처음과 같다. 11월 전표는 0장이다.](images/cropped/05_t02_after_rollback.png)

**마감된 달 입력 테스트. 이미 마감된 10월에서 열린 마감 기간 행을 잠그는 조회가 0행을 반환했다. 열린 기간이 없다는 뜻이다.**

![마감된 달 입력 테스트. 이미 마감된 10월에서 열린 마감 기간 행을 잠그는 조회가 0행을 반환했다. 열린 기간이 없다는 뜻이다.](images/cropped/05_t03_lock_zero.png)

**마감된 달 입력 테스트. 열린 기간이 없어서 전표, 분개, 생성 기록이 하나도 들어가지 않았고, 반환된 행도 0행이다.**

![마감된 달 입력 테스트. 열린 기간이 없어서 전표, 분개, 생성 기록이 하나도 들어가지 않았고, 반환된 행도 0행이다.](images/cropped/05_t03_insert_zero.png)

**마감된 달 입력 테스트. COMMIT 전 검증에서 들어간 행 수가 기대와 다르다는 오류가 나서 COMMIT하지 않았다.**

![마감된 달 입력 테스트. COMMIT 전 검증에서 들어간 행 수가 기대와 다르다는 오류가 나서 COMMIT하지 않았다.](images/cropped/05_t03_error.png)

**세 테스트를 마친 뒤 상태다. 전표 4장, 분개 10줄, 생성 기록 4건, 11월 전표 0장으로 처음과 같고, 10월은 마감, 11월은 열림 그대로다.**

![세 테스트를 마친 뒤 상태다. 전표 4장, 분개 10줄, 생성 기록 4건, 11월 전표 0장으로 처음과 같고, 10월은 마감, 11월은 열림 그대로다.](images/cropped/05_final_check.png)

### A-5. 제약조건 테스트 (`06_negative_tests.sql`)

**제약조건 테스트 26개의 결과다. 거부되어야 하는 입력 19개는 기대한 제약조건으로 거부되었고, 저장되어야 하는 입력 6개는 저장되었다. 아직 막지 못하는 입력 1개는 저장되는 것을 확인했다.**

![제약조건 테스트 26개의 결과다. 거부되어야 하는 입력 19개는 기대한 제약조건으로 거부되었고, 저장되어야 하는 입력 6개는 저장되었다. 아직 막지 못하는 입력 1개는 저장되는 것을 확인했다.](images/cropped/06_results.png)

**테스트 요약이다. 26개 모두 기대와 일치했고, 확인이 필요한 항목은 0개다. 테스트가 끝난 뒤 테이블별 기준 데이터 행 수도 그대로다.**

![테스트 요약이다. 26개 모두 기대와 일치했고, 확인이 필요한 항목은 0개다. 테스트가 끝난 뒤 테이블별 기준 데이터 행 수도 그대로다.](images/cropped/06_summary.png)

---

## 별첨 B. SQL 파일 원문

저장소 `database-project/database/`의 파일을 그대로 옮겼다. 01부터 06까지 순서대로 실행한다.

| 파일 | 저장소 링크 |
| --- | --- |
| `01_schema.sql` | https://github.com/dhdbwls777/database-course-2026-2/blob/main/database-project/database/01_schema.sql |
| `02_seed.sql` | https://github.com/dhdbwls777/database-course-2026-2/blob/main/database-project/database/02_seed.sql |
| `03_validation.sql` | https://github.com/dhdbwls777/database-course-2026-2/blob/main/database-project/database/03_validation.sql |
| `04_requirement_queries.sql` | https://github.com/dhdbwls777/database-course-2026-2/blob/main/database-project/database/04_requirement_queries.sql |
| `05_transaction_checks.sql` | https://github.com/dhdbwls777/database-course-2026-2/blob/main/database-project/database/05_transaction_checks.sql |
| `06_negative_tests.sql` | https://github.com/dhdbwls777/database-course-2026-2/blob/main/database-project/database/06_negative_tests.sql |

### B-1. `01_schema.sql`

```sql
-- BalanceBook 01 스키마와 테이블 생성
-- 실행 위치: balancebook 데이터베이스
-- 시작 상태: acct 스키마가 없음
-- 완료 상태: acct 스키마와 테이블 10개 생성, 모두 0행
-- 근거: Chapter 07 답안 11~12번의 요구사항(P07-MR), 프로젝트 결정(P07-MD), ERD
-- 전체 생성을 하나의 트랜잭션으로 실행합니다.

SELECT current_database();
SELECT current_user;

BEGIN;

DO $$
BEGIN
    IF current_database() <> 'balancebook' THEN
        RAISE EXCEPTION
            '생성 중단: 현재 데이터베이스는 %입니다. balancebook에 연결하세요.',
            current_database();
    END IF;

    IF to_regnamespace('acct') IS NOT NULL THEN
        RAISE EXCEPTION
            '생성 중단: acct 스키마가 이미 있습니다.';
    END IF;
END
$$;

CREATE SCHEMA acct;

-- P07-MR09: 사용자는 이메일과 이름을 가지며, 이메일은 사용자마다 다르다.
CREATE TABLE acct.users (
    user_id INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    email VARCHAR(100) NOT NULL,
    name VARCHAR(50) NOT NULL,

    CONSTRAINT uq_users_email
        UNIQUE (email)
);

-- P07-MR01: 사업자는 상호와 사업자등록번호를 가진다.
-- 사업자등록번호 중복 금지는 미확정 질문(P07-MQ01)이라 UNIQUE를 두지 않았다.
CREATE TABLE acct.companies (
    company_id INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    business_no VARCHAR(20) NOT NULL
);

-- P07-MR10: 사용자와 사업자는 N:M이고, 사업자마다 역할을 하나 맡는다.
CREATE TABLE acct.company_users (
    company_user_id INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    company_id INTEGER NOT NULL,
    user_id INTEGER NOT NULL,
    role VARCHAR(20) NOT NULL,

    CONSTRAINT fk_company_users_company
        FOREIGN KEY (company_id)
        REFERENCES acct.companies (company_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_company_users_user
        FOREIGN KEY (user_id)
        REFERENCES acct.users (user_id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_company_users_company_user
        UNIQUE (company_id, user_id),

    CONSTRAINT chk_company_users_role
        CHECK (role IN ('대표', '회계 담당자', '검토자'))
);

-- P07-MR12: 같은 사업자의 같은 달 마감 기간은 하나뿐이고, 마감된 기간에는 마감한 사용자가 있다.
CREATE TABLE acct.fiscal_periods (
    period_id INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    company_id INTEGER NOT NULL,
    year_month CHAR(7) NOT NULL,
    is_closed BOOLEAN NOT NULL DEFAULT false,
    closed_by INTEGER,

    CONSTRAINT fk_fiscal_periods_company
        FOREIGN KEY (company_id)
        REFERENCES acct.companies (company_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_fiscal_periods_closed_by
        FOREIGN KEY (closed_by)
        REFERENCES acct.users (user_id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_fiscal_periods_company_month
        UNIQUE (company_id, year_month),

    CONSTRAINT chk_fiscal_periods_closed_by
        CHECK (
            (is_closed = true AND closed_by IS NOT NULL)
            OR (is_closed = false AND closed_by IS NULL)
        )
);

-- P07-MR02·MR11, P07-MD01·MD04: 모든 사업자가 함께 쓰는 표준 계정과목.
-- 계정코드는 중복될 수 없고, 계정 분류는 다섯 가지 중 하나다. 상위 계정은 비어 있어도 된다.
CREATE TABLE acct.accounts (
    account_id INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    parent_account_id INTEGER,
    code VARCHAR(10) NOT NULL,
    name VARCHAR(50) NOT NULL,
    account_type VARCHAR(10) NOT NULL,

    CONSTRAINT fk_accounts_parent
        FOREIGN KEY (parent_account_id)
        REFERENCES acct.accounts (account_id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_accounts_code
        UNIQUE (code),

    CONSTRAINT chk_accounts_type
        CHECK (account_type IN ('자산', '부채', '자본', '수익', '비용'))
);

-- P07-MR03: 거래처는 한 사업자에 속하고, 사업자등록번호는 비어 있어도 된다.
CREATE TABLE acct.partners (
    partner_id INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    company_id INTEGER NOT NULL,
    name VARCHAR(100) NOT NULL,
    business_no VARCHAR(20),

    CONSTRAINT fk_partners_company
        FOREIGN KEY (company_id)
        REFERENCES acct.companies (company_id)
        ON DELETE RESTRICT
);

-- P07-MR04·MR13, P07-MD02: 전표는 한 사업자에 속하고 작성자를 가진다.
-- 역분개 전표는 원래 전표를 가리키고, 원래 전표 하나는 한 번만 역분개할 수 있다.
CREATE TABLE acct.journal_entries (
    entry_id INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    company_id INTEGER NOT NULL,
    created_by INTEGER NOT NULL,
    reversal_of_entry_id INTEGER,
    entry_date DATE NOT NULL,
    description VARCHAR(200) NOT NULL,

    CONSTRAINT fk_journal_entries_company
        FOREIGN KEY (company_id)
        REFERENCES acct.companies (company_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_journal_entries_created_by
        FOREIGN KEY (created_by)
        REFERENCES acct.users (user_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_journal_entries_reversal
        FOREIGN KEY (reversal_of_entry_id)
        REFERENCES acct.journal_entries (entry_id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_journal_entries_reversal
        UNIQUE (reversal_of_entry_id)
);

-- P07-MR05·MR06, P07-MD02: 분개 한 줄은 전표 하나와 계정과목 하나를 가리키고,
-- 차변 또는 대변 중 한쪽에만 0보다 큰 금액이 있다. 거래처는 비어 있어도 된다.
-- 전표 한 장의 차변 합계 = 대변 합계(P07-MR08)는 여러 행에 걸친 규칙이라 여기서 막지 않고,
-- 전표를 저장하는 트랜잭션에서 확인한다(P07-MD03).
CREATE TABLE acct.journal_lines (
    line_id INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    entry_id INTEGER NOT NULL,
    account_id INTEGER NOT NULL,
    partner_id INTEGER,
    debit_amount NUMERIC(12, 0) NOT NULL DEFAULT 0,
    credit_amount NUMERIC(12, 0) NOT NULL DEFAULT 0,

    CONSTRAINT fk_journal_lines_entry
        FOREIGN KEY (entry_id)
        REFERENCES acct.journal_entries (entry_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_journal_lines_account
        FOREIGN KEY (account_id)
        REFERENCES acct.accounts (account_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_journal_lines_partner
        FOREIGN KEY (partner_id)
        REFERENCES acct.partners (partner_id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_journal_lines_one_side
        CHECK (
            (debit_amount > 0 AND credit_amount = 0)
            OR (debit_amount = 0 AND credit_amount > 0)
        )
);

-- P07-MR07: 전표에는 증빙을 0개 이상 연결하고, 증빙은 종류, 발행일, 금액을 가진다.
-- 증빙 금액 CHECK는 수정세금계산서처럼 음수가 있을 수 있어 보류했다.
CREATE TABLE acct.evidences (
    evidence_id INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    entry_id INTEGER NOT NULL,
    evidence_type VARCHAR(30) NOT NULL,
    issue_date DATE NOT NULL,
    amount NUMERIC(12, 0) NOT NULL,

    CONSTRAINT fk_evidences_entry
        FOREIGN KEY (entry_id)
        REFERENCES acct.journal_entries (entry_id)
        ON DELETE RESTRICT
);

-- P07-MR14: 전표를 생성, 수정, 역분개할 때마다 누가 언제 했는지 남긴다.
CREATE TABLE acct.entry_change_logs (
    log_id INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    entry_id INTEGER NOT NULL,
    user_id INTEGER NOT NULL,
    action VARCHAR(10) NOT NULL,
    changed_at TIMESTAMPTZ NOT NULL,

    CONSTRAINT fk_entry_change_logs_entry
        FOREIGN KEY (entry_id)
        REFERENCES acct.journal_entries (entry_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_entry_change_logs_user
        FOREIGN KEY (user_id)
        REFERENCES acct.users (user_id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_entry_change_logs_action
        CHECK (action IN ('생성', '수정', '역분개'))
);

COMMIT;

-- 확인: acct 스키마의 테이블 10개
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'acct'
ORDER BY table_name;
```

### B-2. `02_seed.sql`

```sql
-- BalanceBook 02 기준 데이터(Seed) 입력
-- 실행 위치: balancebook 데이터베이스, 01_schema.sql 실행 후
-- 시작 상태: acct 테이블 10개 모두 0행
-- 완료 상태: Chapter 07 완료 기준 2번의 행 수
--   companies 2 / users 2 / company_users 3 / accounts 6 / partners 1
--   fiscal_periods 2 / journal_entries 4 / journal_lines 10 / evidences 1 / entry_change_logs 4
-- 근거: Chapter 05 답안 16번 시나리오(가나카페 사건 1~4, 전표가 없는 다라학원)
-- 전체 입력을 하나의 트랜잭션으로 실행합니다.

SELECT current_database();
SELECT current_user;

BEGIN;

DO $$
BEGIN
    IF current_database() <> 'balancebook' THEN
        RAISE EXCEPTION
            '입력 중단: 현재 데이터베이스는 %입니다. balancebook에 연결하세요.',
            current_database();
    END IF;

    IF to_regclass('acct.journal_lines') IS NULL THEN
        RAISE EXCEPTION
            '입력 중단: acct 테이블이 없습니다. 01_schema.sql을 먼저 실행하세요.';
    END IF;
END
$$;

-- 사업자 2곳: 다라학원은 가입만 하고 아직 전표가 없다.
INSERT INTO acct.companies (company_id, name, business_no)
VALUES
    (1, '가나카페', '111-11-11111'),
    (2, '다라학원', '222-22-22222');

-- 사용자 2명: 김가나는 가나카페 대표, 이세무는 두 사업자를 맡은 세무대리인
INSERT INTO acct.users (user_id, email, name)
VALUES
    (1, 'gana@example.com', '김가나'),
    (2, 'semu@example.com', '이세무');

-- 사용자-사업자 연결 3건: 이세무 한 명이 두 사업자를 맡고, 가나카페에는 사용자가 두 명이다.
INSERT INTO acct.company_users (company_user_id, company_id, user_id, role)
VALUES
    (1, 1, 1, '대표'),
    (2, 1, 2, '검토자'),
    (3, 2, 2, '검토자');

-- 표준 계정과목 6개: 유동자산 아래에 보통예금, 부가세대급금, 원재료가 있다.
INSERT INTO acct.accounts (account_id, parent_account_id, code, name, account_type)
VALUES
    (1, NULL, '100', '유동자산', '자산'),
    (2, 1, '103', '보통예금', '자산'),
    (3, 1, '135', '부가세대급금', '자산'),
    (4, 1, '153', '원재료', '자산'),
    (5, NULL, '251', '외상매입금', '부채'),
    (6, NULL, '819', '임차료', '비용');

-- 거래처 1곳: 가나카페가 등록한 가나로스터리
INSERT INTO acct.partners (partner_id, company_id, name, business_no)
VALUES
    (1, 1, '가나로스터리', '333-33-33333');

-- 마감 기간 2개: 가나카페 10월은 이세무가 마감했고, 11월은 열려 있다.
-- 10월 전표 4장은 마감된 달의 전표이므로, 고칠 일이 생기면 11월에 역분개 전표로 정정한다.
INSERT INTO acct.fiscal_periods (period_id, company_id, year_month, is_closed, closed_by)
VALUES
    (1, 1, '2026-10', true, 2),
    (2, 1, '2026-11', false, NULL);

-- 전표 4장: 가나카페 사건 1~4, 작성자는 김가나
INSERT INTO acct.journal_entries (entry_id, company_id, created_by, reversal_of_entry_id, entry_date, description)
VALUES
    (1, 1, 1, NULL, '2026-10-02', '원두 외상 매입'),
    (2, 1, 1, NULL, '2026-10-09', '원두 외상 매입'),
    (3, 1, 1, NULL, '2026-10-20', '외상매입금 지급'),
    (4, 1, 1, NULL, '2026-10-25', '10월 임차료 지급');

-- 분개 10줄: 거래처는 외상매입금 줄에만 기록한다.
INSERT INTO acct.journal_lines (line_id, entry_id, account_id, partner_id, debit_amount, credit_amount)
VALUES
    -- 사건 1: 원재료 300,000 + 부가세대급금 30,000 / 외상매입금 330,000
    (1, 1, 4, NULL, 300000, 0),
    (2, 1, 3, NULL, 30000, 0),
    (3, 1, 5, 1, 0, 330000),
    -- 사건 2: 사건 1과 같은 거래를 한 번 더
    (4, 2, 4, NULL, 300000, 0),
    (5, 2, 3, NULL, 30000, 0),
    (6, 2, 5, 1, 0, 330000),
    -- 사건 3: 외상매입금 330,000 / 보통예금 330,000
    (7, 3, 5, 1, 330000, 0),
    (8, 3, 2, NULL, 0, 330000),
    -- 사건 4: 임차료 1,000,000 / 보통예금 1,000,000
    (9, 4, 6, NULL, 1000000, 0),
    (10, 4, 2, NULL, 0, 1000000);

-- 증빙 1건: 사건 1의 세금계산서
INSERT INTO acct.evidences (evidence_id, entry_id, evidence_type, issue_date, amount)
VALUES
    (1, 1, '세금계산서', '2026-10-02', 330000);

-- 변경 기록 4건: 전표마다 생성 기록 하나
INSERT INTO acct.entry_change_logs (log_id, entry_id, user_id, action, changed_at)
VALUES
    (1, 1, 1, '생성', '2026-10-02 10:00:00+09'),
    (2, 2, 1, '생성', '2026-10-09 10:00:00+09'),
    (3, 3, 1, '생성', '2026-10-20 10:00:00+09'),
    (4, 4, 1, '생성', '2026-10-25 10:00:00+09');

-- 번호를 직접 넣었으므로, 다음에 자동으로 붙을 번호를 그 다음 번호부터 시작하게 한다.
ALTER TABLE acct.companies ALTER COLUMN company_id RESTART WITH 3;
ALTER TABLE acct.users ALTER COLUMN user_id RESTART WITH 3;
ALTER TABLE acct.company_users ALTER COLUMN company_user_id RESTART WITH 4;
ALTER TABLE acct.accounts ALTER COLUMN account_id RESTART WITH 7;
ALTER TABLE acct.partners ALTER COLUMN partner_id RESTART WITH 2;
ALTER TABLE acct.fiscal_periods ALTER COLUMN period_id RESTART WITH 3;
ALTER TABLE acct.journal_entries ALTER COLUMN entry_id RESTART WITH 5;
ALTER TABLE acct.journal_lines ALTER COLUMN line_id RESTART WITH 11;
ALTER TABLE acct.evidences ALTER COLUMN evidence_id RESTART WITH 2;
ALTER TABLE acct.entry_change_logs ALTER COLUMN log_id RESTART WITH 5;

COMMIT;

-- 확인: 테이블별 실제 행 수와 기대 행 수
SELECT 'companies' AS table_name, COUNT(*) AS row_count, 2 AS expected FROM acct.companies
UNION ALL
SELECT 'users', COUNT(*), 2 FROM acct.users
UNION ALL
SELECT 'company_users', COUNT(*), 3 FROM acct.company_users
UNION ALL
SELECT 'accounts', COUNT(*), 6 FROM acct.accounts
UNION ALL
SELECT 'partners', COUNT(*), 1 FROM acct.partners
UNION ALL
SELECT 'fiscal_periods', COUNT(*), 2 FROM acct.fiscal_periods
UNION ALL
SELECT 'journal_entries', COUNT(*), 4 FROM acct.journal_entries
UNION ALL
SELECT 'journal_lines', COUNT(*), 10 FROM acct.journal_lines
UNION ALL
SELECT 'evidences', COUNT(*), 1 FROM acct.evidences
UNION ALL
SELECT 'entry_change_logs', COUNT(*), 4 FROM acct.entry_change_logs;
```

### B-3. `03_validation.sql`

```sql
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
```

### B-4. `04_requirement_queries.sql`

```sql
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
```

### B-5. `05_transaction_checks.sql`

```sql
-- BalanceBook 05 전표 저장 트랜잭션 테스트
-- 실행 위치: balancebook 데이터베이스, 03_validation.sql이 모두 통과한 뒤
-- 시작 상태: Seed 기준 (전표 4장, 분개 10줄, 생성 기록 4건, 가나카페 10월 마감, 11월 열림)
-- 완료 상태: 시작 상태와 같음. 세 테스트 모두 마지막에 ROLLBACK한다.
-- 근거: Chapter 09 답안 12번 P09-T01(전표 저장)과 12-3 실패 시나리오, Chapter 07 결정 P07-MD03
--
-- T01 정상: 열린 11월에 차대가 맞는 전표를 저장하면 COMMIT 전 검증을 통과한다.
-- T02 실패: 대변을 300,000으로 잘못 넣으면 COMMIT 전 검증에서 오류가 난다.
-- T03 실패: 마감된 10월에 넣으려 하면 아무 행도 들어가지 않고 COMMIT 전 검증에서 오류가 난다.
--
-- 테스트이기 때문에 정상 경로도 COMMIT 대신 ROLLBACK해서 Seed 기준 데이터를 그대로 둔다.
-- T02, T03은 COMMIT 전 검증(DO 블록)에서 일부러 오류가 나야 한다.
-- 오류가 나면 그 블록의 나머지는 실행되지 않으므로, 아래 ROLLBACK부터 따로 실행한다.
-- ROLLBACK해도 IDENTITY 번호는 되돌아가지 않아서, 다시 실행하면 새 전표 번호가 6, 7처럼 늘어난다.

SELECT current_database();

-- 시작 상태 확인: 4 / 10 / 4, 11월은 열림(false)
SELECT
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.journal_lines) AS lines,
    (SELECT COUNT(*) FROM acct.entry_change_logs) AS logs,
    (SELECT is_closed FROM acct.fiscal_periods
     WHERE company_id = 1 AND year_month = '2026-11') AS nov_closed;


-- ============================================================
-- T01 정상: 가나카페 2026-11-05 원두 외상 매입 전표 저장
-- ============================================================
BEGIN;

-- 1. 11월이 열려 있는지 확인하고, 저장하는 동안 마감되지 않도록 그 마감 기간 행을 잠근다.
--    예상: 1행 (2026-11, false)
SELECT period_id, year_month, is_closed
FROM acct.fiscal_periods
WHERE company_id = 1
  AND year_month = '2026-11'
  AND is_closed = false
FOR UPDATE;

-- 2. 전표 1장, 분개 3줄, 생성 기록 1건
--    전표는 열린 마감 기간이 있을 때만 들어가고, 분개와 생성 기록은 방금 만든 전표 번호에만 연결한다.
WITH new_entry AS (
    INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
    SELECT company_id, 1, DATE '2026-11-05', '원두 외상 매입'
    FROM acct.fiscal_periods
    WHERE company_id = 1
      AND year_month = '2026-11'
      AND is_closed = false
    RETURNING entry_id
),
new_lines AS (
    INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
    SELECT entry_id, 4, NULL::INTEGER, 300000, 0 FROM new_entry  -- 원재료 차변
    UNION ALL
    SELECT entry_id, 3, NULL, 30000, 0 FROM new_entry            -- 부가세대급금 차변
    UNION ALL
    SELECT entry_id, 5, 1, 0, 330000 FROM new_entry              -- 외상매입금 대변, 가나로스터리
    RETURNING line_id
)
INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP
FROM new_entry
RETURNING log_id, entry_id;

-- 3. COMMIT 전 검증: 하나라도 어긋나면 오류를 낸다.
DO $$
BEGIN
    -- 기대 영향 행 수: Seed 기준 전표 4, 분개 10, 생성 기록 4에서 1, 3, 1씩 늘어야 한다.
    IF (SELECT COUNT(*) FROM acct.journal_entries) <> 5
       OR (SELECT COUNT(*) FROM acct.journal_lines) <> 13
       OR (SELECT COUNT(*) FROM acct.entry_change_logs) <> 5 THEN
        RAISE EXCEPTION 'COMMIT 중단: 전표, 분개, 생성 기록의 행 수가 기대와 다릅니다.';
    END IF;
    -- 분개가 0줄인 전표도 걸러지도록 LEFT JOIN으로 센다.
    IF EXISTS (
        SELECT 1
        FROM acct.journal_entries AS je
        LEFT JOIN acct.journal_lines AS jl
            ON jl.entry_id = je.entry_id
        WHERE je.company_id = 1
        GROUP BY je.entry_id
        HAVING COUNT(jl.line_id) < 2
            OR SUM(jl.debit_amount) <> SUM(jl.credit_amount)
    ) THEN
        RAISE EXCEPTION 'COMMIT 중단: 분개가 2줄 미만이거나 차변과 대변 합계가 다른 전표가 있습니다.';
    END IF;
    IF EXISTS (
        SELECT 1
        FROM acct.journal_entries AS je
        LEFT JOIN acct.entry_change_logs AS l
            ON l.entry_id = je.entry_id
           AND l.action = '생성'
        WHERE je.company_id = 1
        GROUP BY je.entry_id
        HAVING COUNT(l.log_id) = 0
    ) THEN
        RAISE EXCEPTION 'COMMIT 중단: 생성 기록이 없는 전표가 있습니다.';
    END IF;
END
$$;

-- 4. 트랜잭션 안에서 본 상태. 예상: 5 / 13 / 5, 새 전표 3줄 330,000 / 330,000
SELECT
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.journal_lines) AS lines,
    (SELECT COUNT(*) FROM acct.entry_change_logs) AS logs;

SELECT
    je.entry_id,
    je.entry_date,
    je.description,
    COUNT(jl.line_id) AS line_count,
    SUM(jl.debit_amount) AS debit_total,
    SUM(jl.credit_amount) AS credit_total
FROM acct.journal_entries AS je
JOIN acct.journal_lines AS jl
    ON jl.entry_id = je.entry_id
WHERE je.entry_date = DATE '2026-11-05'
GROUP BY je.entry_id, je.entry_date, je.description;

-- 5. 실제 서비스라면 여기서 COMMIT한다. 테스트이기 때문에 ROLLBACK한다.
ROLLBACK;

-- T01 후 확인. 예상: 4 / 10 / 4, 11월 전표 0장
SELECT
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.journal_lines) AS lines,
    (SELECT COUNT(*) FROM acct.entry_change_logs) AS logs,
    (SELECT COUNT(*) FROM acct.journal_entries
     WHERE entry_date >= DATE '2026-11-01') AS nov_entries;


-- ============================================================
-- T02 실패: 외상매입금 대변을 300,000으로 잘못 입력 (차변 330,000, 대변 300,000)
-- 예상: 분개 3줄은 오류 없이 들어가고, COMMIT 전 검증에서
--       'COMMIT 중단: 분개가 2줄 미만이거나 차변과 대변 합계가 다른 전표가 있습니다.' 오류가 난다.
-- ============================================================
BEGIN;

SELECT period_id, year_month, is_closed
FROM acct.fiscal_periods
WHERE company_id = 1
  AND year_month = '2026-11'
  AND is_closed = false
FOR UPDATE;

WITH new_entry AS (
    INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
    SELECT company_id, 1, DATE '2026-11-05', '원두 외상 매입'
    FROM acct.fiscal_periods
    WHERE company_id = 1
      AND year_month = '2026-11'
      AND is_closed = false
    RETURNING entry_id
),
new_lines AS (
    INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
    SELECT entry_id, 4, NULL::INTEGER, 300000, 0 FROM new_entry  -- 원재료 차변
    UNION ALL
    SELECT entry_id, 3, NULL, 30000, 0 FROM new_entry            -- 부가세대급금 차변
    UNION ALL
    SELECT entry_id, 5, 1, 0, 300000 FROM new_entry              -- 외상매입금 대변을 300,000으로 잘못 입력
    RETURNING line_id
)
INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP
FROM new_entry
RETURNING log_id, entry_id;

DO $$
BEGIN
    IF (SELECT COUNT(*) FROM acct.journal_entries) <> 5
       OR (SELECT COUNT(*) FROM acct.journal_lines) <> 13
       OR (SELECT COUNT(*) FROM acct.entry_change_logs) <> 5 THEN
        RAISE EXCEPTION 'COMMIT 중단: 전표, 분개, 생성 기록의 행 수가 기대와 다릅니다.';
    END IF;
    IF EXISTS (
        SELECT 1
        FROM acct.journal_entries AS je
        LEFT JOIN acct.journal_lines AS jl
            ON jl.entry_id = je.entry_id
        WHERE je.company_id = 1
        GROUP BY je.entry_id
        HAVING COUNT(jl.line_id) < 2
            OR SUM(jl.debit_amount) <> SUM(jl.credit_amount)
    ) THEN
        RAISE EXCEPTION 'COMMIT 중단: 분개가 2줄 미만이거나 차변과 대변 합계가 다른 전표가 있습니다.';
    END IF;
    IF EXISTS (
        SELECT 1
        FROM acct.journal_entries AS je
        LEFT JOIN acct.entry_change_logs AS l
            ON l.entry_id = je.entry_id
           AND l.action = '생성'
        WHERE je.company_id = 1
        GROUP BY je.entry_id
        HAVING COUNT(l.log_id) = 0
    ) THEN
        RAISE EXCEPTION 'COMMIT 중단: 생성 기록이 없는 전표가 있습니다.';
    END IF;
END
$$;

-- 위 DO 블록에서 오류가 나면 여기부터 따로 실행한다.
ROLLBACK;

-- T02 후 확인. 예상: 4 / 10 / 4, 11월 전표 0장
SELECT
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.journal_lines) AS lines,
    (SELECT COUNT(*) FROM acct.entry_change_logs) AS logs,
    (SELECT COUNT(*) FROM acct.journal_entries
     WHERE entry_date >= DATE '2026-11-01') AS nov_entries;


-- ============================================================
-- T03 실패: 이미 마감된 10월(2026-10-28)에 전표를 넣으려 함
-- 예상: 마감 기간 잠금 조회가 0행이고, 전표, 분개, 생성 기록이 모두 0행 들어간다.
--       COMMIT 전 검증에서 'COMMIT 중단: 전표, 분개, 생성 기록의 행 수가 기대와 다릅니다.' 오류가 난다.
-- ============================================================
BEGIN;

-- 예상: 0행 (10월은 is_closed = true)
SELECT period_id, year_month, is_closed
FROM acct.fiscal_periods
WHERE company_id = 1
  AND year_month = '2026-10'
  AND is_closed = false
FOR UPDATE;

-- 예상: 0행 (전표가 들어가지 않아서 분개와 생성 기록도 0행)
WITH new_entry AS (
    INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
    SELECT company_id, 1, DATE '2026-10-28', '원두 외상 매입'
    FROM acct.fiscal_periods
    WHERE company_id = 1
      AND year_month = '2026-10'
      AND is_closed = false
    RETURNING entry_id
),
new_lines AS (
    INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
    SELECT entry_id, 4, NULL::INTEGER, 300000, 0 FROM new_entry  -- 원재료 차변
    UNION ALL
    SELECT entry_id, 3, NULL, 30000, 0 FROM new_entry            -- 부가세대급금 차변
    UNION ALL
    SELECT entry_id, 5, 1, 0, 330000 FROM new_entry              -- 외상매입금 대변, 가나로스터리
    RETURNING line_id
)
INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP
FROM new_entry
RETURNING log_id, entry_id;

DO $$
BEGIN
    IF (SELECT COUNT(*) FROM acct.journal_entries) <> 5
       OR (SELECT COUNT(*) FROM acct.journal_lines) <> 13
       OR (SELECT COUNT(*) FROM acct.entry_change_logs) <> 5 THEN
        RAISE EXCEPTION 'COMMIT 중단: 전표, 분개, 생성 기록의 행 수가 기대와 다릅니다.';
    END IF;
    IF EXISTS (
        SELECT 1
        FROM acct.journal_entries AS je
        LEFT JOIN acct.journal_lines AS jl
            ON jl.entry_id = je.entry_id
        WHERE je.company_id = 1
        GROUP BY je.entry_id
        HAVING COUNT(jl.line_id) < 2
            OR SUM(jl.debit_amount) <> SUM(jl.credit_amount)
    ) THEN
        RAISE EXCEPTION 'COMMIT 중단: 분개가 2줄 미만이거나 차변과 대변 합계가 다른 전표가 있습니다.';
    END IF;
    IF EXISTS (
        SELECT 1
        FROM acct.journal_entries AS je
        LEFT JOIN acct.entry_change_logs AS l
            ON l.entry_id = je.entry_id
           AND l.action = '생성'
        WHERE je.company_id = 1
        GROUP BY je.entry_id
        HAVING COUNT(l.log_id) = 0
    ) THEN
        RAISE EXCEPTION 'COMMIT 중단: 생성 기록이 없는 전표가 있습니다.';
    END IF;
END
$$;

-- 위 DO 블록에서 오류가 나면 여기부터 따로 실행한다.
ROLLBACK;


-- ============================================================
-- 최종 확인: 세 테스트 후에도 Seed 기준 상태 그대로인가?
-- 예상: 4 / 10 / 4, 11월 전표 0장, 10월 마감(true), 11월 열림(false)
-- ============================================================
SELECT
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.journal_lines) AS lines,
    (SELECT COUNT(*) FROM acct.entry_change_logs) AS logs,
    (SELECT COUNT(*) FROM acct.journal_entries
     WHERE entry_date >= DATE '2026-11-01') AS nov_entries,
    (SELECT is_closed FROM acct.fiscal_periods
     WHERE company_id = 1 AND year_month = '2026-10') AS oct_closed,
    (SELECT is_closed FROM acct.fiscal_periods
     WHERE company_id = 1 AND year_month = '2026-11') AS nov_closed;
```

### B-6. `06_negative_tests.sql`

```sql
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
```

---

## 별첨 C. 설계 근거 문서

| 문서 | 내용 | 링크 |
| --- | --- | --- |
| 1차 기획안 | 주제, 해결할 문제, 예상 테이블과 관계 | https://github.com/dhdbwls777/database-course-2026-2/blob/main/database-project/01_proposal/proposal.md |
| Chapter 06 답안 10~11번 | 정규화 판단, 무결성 규칙 후보 7개 | https://github.com/dhdbwls777/database-course-2026-2/blob/main/assignments/chapter06/chapter06_answer.md |
| Chapter 07 답안 11~14번 | 요구사항 14개, 프로젝트 결정 4개, 미확정 질문 4개, ERD, 완료 기준 | https://github.com/dhdbwls777/database-course-2026-2/blob/main/assignments/chapter07/chapter07_answer.md |
| Chapter 08 답안 12~13번 | 업무 질문 3개와 검산 | https://github.com/dhdbwls777/database-course-2026-2/blob/main/assignments/chapter08/chapter08_answer.md |
| Chapter 09 답안 12~13번 | 전표 저장 트랜잭션 설계, 실패 시나리오 | https://github.com/dhdbwls777/database-course-2026-2/blob/main/assignments/chapter09/chapter09_answer.md |
| Chapter 10 답안 13~14번 | 조회 패턴과 인덱스 후보, 적용과 보류 판단 | https://github.com/dhdbwls777/database-course-2026-2/blob/main/assignments/chapter10/chapter10_answer.md |
