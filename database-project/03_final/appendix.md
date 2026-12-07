# BalanceBook 3차 최종 보고서 별첨

> 메인 보고서 `final_report.pdf`의 별첨이다.  
> 실행 환경은 Windows, PostgreSQL 18.6, DBeaver 26.2.3, Python 3.14.10이고, 07은 2026년 11월 29일, 08~13은 2026년 12월 5일, 14~17과 Python 스크립트는 12월 7일에 실행했다.

| 별첨 | 내용 |
| --- | --- |
| A | GitHub 저장소와 파일 구성 |
| B | 데이터베이스 구조와 ERD |
| C | SQL과 Python 실행 결과 화면 63장 |
| D | 테스트 및 검증 결과 목록 |
| E | AI가 만든 SQL 시험의 프롬프트와 LLM 응답 기록 |
| F | SQL 파일 07~17과 Python 스크립트 원문 |

---

## 별첨 A. GitHub 저장소와 파일 구성

전체 소스코드는 GitHub 저장소 https://github.com/dhdbwls777/database-course-2026-2/tree/main/database-project 에 있다. 저장소의 `database-project` 폴더는 1차 기획안(`01_proposal`), 중간 보고서(`02_midterm`), 최종 보고서(`03_final`), SQL 파일(`database`), Python 스크립트(`python`)로 나뉜다. 최종 보고서 폴더에는 보고서와 별첨의 md, PDF 파일과 실행 화면(`images`)이 있다.

SQL 파일은 아래 순서대로 실행한다. 01~06은 중간 보고서에서 만든 파일이고 고치지 않았다. 최종 작업은 07부터 새 파일로 쌓아서, 중간 보고서의 결과를 그대로 다시 만들 수 있고 설계 변경도 파일로 남는다. 이번 프로젝트는 화면과 API를 만들지 않았기 때문에 API 명세는 없다.

| 파일 | 하는 일 | 쓰인 보고서 |
| --- | --- | --- |
| `01_schema.sql` | 10개 테이블과 PK, FK, UNIQUE, CHECK 생성 | 중간 |
| `02_seed.sql` | 기준 데이터: 사업자 2곳, 사용자 2명, 계정과목 6개, 10월 전표 4장 | 중간 |
| `03_validation.sql` | 중간 보고서의 구조와 데이터 검증 | 중간 |
| `04_requirement_queries.sql` | 중간 보고서의 요구사항 조회 6개 | 중간 |
| `05_transaction_checks.sql` | 중간 보고서의 트랜잭션 시험 3개 | 중간 |
| `06_negative_tests.sql` | 중간 보고서의 거부 테스트 26개 | 중간 |
| `07_design_changes.sql` | 사업자등록번호 UNIQUE 2개, 분개 전표 번호 인덱스, 전표 검사 함수, bb_app과 bb_reader 권한 | 최종 |
| `08_final_seed.sql` | 계정과목 3개, 기초 잔액 이관 전표, 서비스 계정의 거래처 등록, 수정, 삭제 | 최종 |
| `09_business_transactions.sql` | 11월 전표 7장 저장, 역분개와 정정, 증빙 4건, 11월 마감 | 최종 |
| `10_final_queries.sql` | 보고서 조회 8개와 AI가 만든 SQL의 시험 | 최종 |
| `11_final_tests.sql` | 권한, 사업자등록번호 규칙, 업무 규칙 테스트 23개 | 최종 |
| `12_performance_checks.sql` | 대량 데이터 인덱스 전후 비교, 전표의 (사업자, 날짜) 인덱스 적용 | 최종 |
| `13_completion_gate.sql` | 최종 검증표 35개 | 최종 |
| `14_daehan_setup.sql` | ㈜대한 적재 준비: 전표 승인자 칸, 사업자 1곳, 사용자 8명, 계정과목 16개, 2026년 마감 기간 12개, 분개 테스트용 VIEW | 최종 |
| `15_audit_queries.sql` | ㈜대한 분개 테스트 J00~J10, 워크북 정답과 비교 | 최종 |
| `16_self_approval_rule.sql` | 자기 승인 차단 CHECK (NOT VALID)와 테스트 5개 | 최종 |
| `17_final_gate.sql` | ㈜대한까지 넣은 뒤의 최종 검증표 46개 | 최종 |

14를 실행한 뒤 15 전에 `python/load_daehan.py`로 ㈜대한 분개장을 넣는다. 14를 실행하면 사업자 수와 FK 수가 바뀌어 13의 기대값과 맞지 않는다. 13은 14 이전 상태의 검증표이고, 최종 상태의 검증표는 17이다.

Python 스크립트는 SQL 파일을 모두 실행한 뒤 `python` 폴더에서 `pip install -r requirements.txt`로 라이브러리를 설치하고 `python balancebook_check.py`로 실행한다. 비밀번호는 실행할 때 입력하며 파일에 저장하지 않는다.

| 파일 | 하는 일 | 쓰인 보고서 |
| --- | --- | --- |
| `python/balancebook_check.py` | 조회 전용 계정으로 접속해 시산표, 월별 손익, 보통예금 원장을 SQL과 pandas로 각각 구해 비교하고 그래프 저장 | 최종 |
| `python/requirements.txt` | 필요한 라이브러리 psycopg, pandas, matplotlib | 최종 |
| `python/output/balancebook_chart.png` | 스크립트가 저장한 그래프 | 최종 |
| `python/load_daehan.py` | ㈜대한 분개장 CSV를 점검한 뒤 서비스 계정으로 거래처 29곳, 전표 465장을 한 트랜잭션으로 넣고 계정과목별로 CSV와 비교 | 최종 |
| `python/data/daehan_journal_2026.csv` | 감사 실무 연습용으로 Claude와 만든 가상의 엑셀 워크북에서 DATA_분개장 시트를 그대로 저장한 파일 (가상 회사 ㈜대한, 930줄) | 최종 |

---

## 별첨 B. 데이터베이스 구조와 ERD

### B-1. ERD

![BalanceBook ERD](../02_midterm/images/erd.png)

중간 보고서의 ERD다. 테이블 10개와 관계는 그대로이고, 14에서 전표에 추가한 승인자 칸과 FK는 B-2와 B-3에 적었다.

### B-2. 테이블별 칸과 제약조건

모든 테이블은 스키마 `acct`에 있다. 모든 PK는 자동 번호(IDENTITY)이고, 금액 칸은 `NUMERIC(12, 0)`, FK는 모두 ON DELETE RESTRICT다.

| 테이블 | 칸 | 키와 제약조건 |
| --- | --- | --- |
| `users` | user_id, email, name | PK user_id, email UNIQUE |
| `companies` | company_id, name, business_no | PK company_id, business_no UNIQUE (07에서 추가) |
| `company_users` | company_user_id, company_id, user_id, role | PK, FK 2개, (company_id, user_id) UNIQUE, role은 대표, 회계 담당자, 검토자 중 하나 (CHECK) |
| `fiscal_periods` | period_id, company_id, year_month, is_closed, closed_by | PK, FK 2개, (company_id, year_month) UNIQUE, 마감되면 마감한 사람이 있고 열려 있으면 비어 있어야 함 (CHECK) |
| `accounts` | account_id, parent_account_id, code, name, account_type | PK, 상위 계정 FK, code UNIQUE, account_type은 자산, 부채, 자본, 수익, 비용 중 하나 (CHECK) |
| `partners` | partner_id, company_id, name, business_no | PK, FK, (company_id, business_no) UNIQUE (07에서 추가) |
| `journal_entries` | entry_id, company_id, created_by, reversal_of_entry_id, entry_date, description, approved_by (14에서 추가) | PK, FK 4개, reversal_of_entry_id UNIQUE, 승인자가 있으면 작성자와 달라야 함 (CHECK, 16에서 NOT VALID로 추가) |
| `journal_lines` | line_id, entry_id, account_id, partner_id, debit_amount, credit_amount | PK, FK 3개, 한 줄에는 차변과 대변 중 한쪽에만 0보다 큰 금액 (CHECK) |
| `evidences` | evidence_id, entry_id, evidence_type, issue_date, amount | PK, FK |
| `entry_change_logs` | log_id, entry_id, user_id, action, changed_at | PK, FK 2개, action은 생성, 수정, 역분개 중 하나 (CHECK) |

### B-3. 최종 작업에서 추가한 객체

07에서 사업자등록번호 UNIQUE 2개, 분개의 전표 번호 인덱스 `idx_journal_lines_entry_id`, 전표 검사 함수 `acct.check_entry`, 역할 `bb_app`과 `bb_reader`를 추가했다. 12에서는 대량 데이터 비교 결과를 보고 전표의 (사업자, 날짜) 인덱스 `idx_journal_entries_company_date`를 추가했다. 역할별 권한은 별첨 C-1의 화면에 있다. 14에서는 ㈜대한 분개장의 승인자를 담으려고 전표에 승인자 칸 `approved_by`와 FK `fk_journal_entries_approved_by`를 추가했다. 입력일자는 칸을 만들지 않고 생성 기록의 `changed_at`에 넣었다. 분개 테스트를 위해 전표 한 장을 한 행으로 입력일자, 입력자와 승인자 이름, 금액과 함께 보여 주는 VIEW `acct.entry_overview`도 만들고 조회 권한을 주었다. 16에서는 자기 승인을 막는 CHECK `chk_journal_entries_not_self_approved`를 `NOT VALID`로 추가해, 이미 저장된 자기 승인 전표 5장은 그대로 두고 새로 들어오는 전표만 검사하게 했다.

---

## 별첨 C. SQL 실행 결과 화면

각 화면은 DBeaver에서 해당 SQL 파일을 실행한 결과다.

### C-1. 설계 변경 (`07_design_changes.sql`)

**UNIQUE를 추가하기 전에 기존 데이터에서 사업자등록번호 중복을 셌다. 사업자끼리 중복 0건, 같은 사업자 안의 거래처끼리 중복 0건이라서 규칙을 추가할 수 있었다.**

![07_dup_check.png](images/07_dup_check.png)

**추가한 UNIQUE 2개와 분개의 전표 번호 인덱스 1개가 만들어졌다.**

![07_constraints_index.png](images/07_constraints_index.png)

**역할별 테이블 권한이다. 서비스 계정 bb_app은 조회와 입력 권한만 있고, 지우기 권한은 거래처(partners)에만 있다. 조회 전용 계정 bb_reader는 모든 테이블에 조회 권한만 있다.**

![07_table_privileges.png](images/07_table_privileges.png)

**서비스 계정이 고칠 수 있는 칸은 마감 기간의 마감 여부와 마감한 사람, 거래처의 이름과 사업자등록번호 네 칸뿐이다.**

![07_column_privileges.png](images/07_column_privileges.png)


### C-2. 기준 데이터 보강과 거래처 관리 (`08_final_seed.sql`)

**관리자 계정으로 계정과목 3개(부가세예수금, 자본금, 매출)를 추가했다.**

![08_accounts_added.png](images/08_accounts_added.png)

**기초 잔액 이관 전표를 넣은 뒤 계정과목 9개, 전표 5장, 분개 12줄, 변경 기록 5건이다.**

![08_part1_counts.png](images/08_part1_counts.png)

**거래처 관리는 서비스 계정 bb_app으로 실행했다.**

![08_part2_role.png](images/08_part2_role.png)

**거래처를 등록하고, 이름 오타를 고치고, 쓰지 않는 거래처를 지운 뒤 조회한 결과다. 가나로스터리와 다온우유 2곳이 남았다. 다온우유의 번호가 6인 것은 앞선 테스트에서 번호가 이미 쓰였기 때문이다.**

![08_partners_crud.png](images/08_partners_crud.png)

**트랜잭션이 끝난 뒤 거래처는 2곳이고, 역할은 다시 관리자(postgres)로 돌아왔다.**

![08_part2_counts.png](images/08_part2_counts.png)


### C-3. 업무 트랜잭션 (`09_business_transactions.sql`)

**시작 상태다. 전표 5장, 분개 12줄, 변경 기록 5건, 증빙 1건이고 11월은 열려 있다. nov_closed의 빈 체크박스는 false를 뜻한다.**

![09_start_state.png](images/09_start_state.png)

**11/05 원두 외상 매입 전표 14번이 검사 함수를 통과해서 COMMIT되었다.**

![09_s01_check.png](images/09_s01_check.png)

**10월 임차료 역분개 전표 15번이 통과했다. 원래 전표와 차변, 대변이 정확히 반대인지도 함께 검사했다.**

![09_s02_reversal_check.png](images/09_s02_reversal_check.png)

**바른 금액 900,000으로 넣은 정정 전표 16번이 통과했다.**

![09_s03_correction_check.png](images/09_s03_correction_check.png)

우유 매입, 매출 입금, 외상 지급, 11월 임차료 전표 4장(17~20번)의 검사 결과는 따로 캡처하지 않았다. 아래 11월 마감 검사에서 7장이 모두 통과한 것으로 확인했다.

**증빙 4건을 전표 14, 17, 18, 20번에 연결했다. 20번 11월 임차료의 세금계산서는 부가세를 포함한 990,000이다.**

![09_s08_evidences.png](images/09_s08_evidences.png)

**11월을 마감하기 전에 11월 전표 7장을 검사 함수로 모두 다시 검사했고, 모두 통과했다.**

![09_s09_close_check.png](images/09_s09_close_check.png)

**09를 마친 뒤 전표 12장, 분개 29줄, 변경 기록 13건, 증빙 5건, 마감 기간 3개이고 역할은 관리자다.**

![09_final_counts.png](images/09_final_counts.png)

**가나카페의 10월과 11월은 검토자 이세무(2번)가 마감했고, 12월은 열려 있다.**

![09_periods.png](images/09_periods.png)


### C-4. 보고서 조회 (`10_final_queries.sql`)

**가나카페 11월 말 시산표다. 분개가 있는 계정과목 8개가 나오고, 보통예금은 차변 잔액 4,740,000이다.**

![10_r01_trial_balance.png](images/10_r01_trial_balance.png)

**시산표 검산이다. 분개 29줄의 차변 합계와 대변 합계가 12,760,000으로 같고, 차변 잔액 합계와 대변 잔액 합계도 7,640,000으로 같다.**

![10_r01_check.png](images/10_r01_check.png)

**11월 손익계산서다. 매출 2,000,000, 임차료 800,000, 당기순이익 1,200,000이다. 임차료는 역분개 -1,000,000, 정정 900,000, 11월분 900,000을 더한 값이다.**

![10_r02_income_statement.png](images/10_r02_income_statement.png)

**월별 손익 추이다. 10월은 이익 -1,000,000, 11월은 1,200,000으로 손익계산서와 같다.**

![10_r03_monthly.png](images/10_r03_monthly.png)

**보통예금 계정별 원장이다. 8줄이고 마지막 누적 잔액 4,740,000이 시산표의 보통예금 잔액과 같다.**

![10_r04_ledger.png](images/10_r04_ledger.png)

**거래처별로 남은 외상매입금이다. 가나로스터리 330,000, 다온우유 110,000이고 합계 440,000이 시산표의 외상매입금 대변 잔액과 같다.**

![10_r05_payables.png](images/10_r05_payables.png)

**증빙 금액 합계가 전표 금액과 다른 전표는 1장이다. 20번 11월 임차료 지급은 전표 900,000, 증빙 990,000이다.**

![10_r06_evidence_review.png](images/10_r06_evidence_review.png)

**같은 전표 테이블을 두 번 붙여(SELF JOIN) 역분개 전표 15번과 원래 전표 4번을 한 행으로 보여 준다. 원래 금액은 1,000,000이다.**

![10_r07_reversal.png](images/10_r07_reversal.png)

**역분개와 관련된 변경 기록이다. 원래 전표 4번에 생성과 역분개, 역분개 전표 15번에 생성 기록이 있다.**

![10_r08_logs.png](images/10_r08_logs.png)


### C-5. AI가 만든 SQL의 시험 (`10_final_queries.sql`)

**읽기 전용 트랜잭션 안에서 조회 전용 계정 bb_reader로 바꾸었다.**

![10_ai_role.png](images/10_ai_role.png)

**AI가 만든 순이익 SQL의 결과는 1,200,000으로 손익계산서의 당기순이익과 같다.**

![10_ai_a01_net_income.png](images/10_ai_a01_net_income.png)

**AI가 만든 외상매입금 SQL의 결과는 가나로스터리 330,000, 다온우유 110,000으로 거래처별 외상매입금 조회와 같다.**

![10_ai_a02_payables.png](images/10_ai_a02_payables.png)

**AI가 만든 보통예금 증가 SQL의 결과는 1,070,000으로, 원장의 11월 말 잔액 4,740,000에서 10월 말 잔액 3,670,000을 뺀 값과 같다.**

![10_ai_a03_bank.png](images/10_ai_a03_bank.png)


### C-6. 최종 테스트 (`11_final_tests.sql`)

**권한, 사업자등록번호 규칙, 업무 규칙 테스트 23개의 결과다. 거부되어야 하는 입력은 기대한 오류 코드로 거부되었고, 허용되어야 하는 입력은 실행되었다. 테스트별 내용은 별첨 D-1에 있다.**

![11_results.png](images/11_results.png)

**테스트 23개가 모두 통과했다. 테스트가 끝난 뒤에도 거래처 2곳, 전표 12장, 분개 29줄, 변경 기록 13건, 증빙 5건, 마감 기간 3개 그대로다.**

![11_summary.png](images/11_summary.png)


### C-7. 대량 데이터 인덱스 전후 비교 (`12_performance_checks.sql`)

**한 트랜잭션 안에서 대량 데이터를 넣은 뒤의 규모다. 사업자 102곳, 전표 120,012장, 분개 360,029줄이다.**

![12_data_size.png](images/12_data_size.png)

**인덱스 전 전표 목록 조회다. 전표 테이블과 분개 테이블을 모두 처음부터 끝까지 읽었고(Seq Scan), 전표 119,919행을 읽고 버렸다. Execution Time 150.571 ms, 읽은 페이지 3,295개다.**

![12_q01_before.png](images/12_q01_before.png)

**인덱스 전 전표 상세 조회다. 분개 3줄을 찾으려고 분개 테이블을 처음부터 끝까지 읽었다(Parallel Seq Scan). Execution Time 191.916 ms, 읽은 페이지 2,300개다.**

![12_q02_before.png](images/12_q02_before.png)

**인덱스 후 전표 목록 조회다. 전표는 (사업자, 날짜) 인덱스로, 분개는 전표 번호 인덱스로 찾았다(Index Scan). Execution Time 0.967 ms, 읽은 페이지 467개다.**

![12_q01_after.png](images/12_q01_after.png)

**인덱스 후 전표 상세 조회다. 분개를 전표 번호 인덱스로 찾았다(Index Scan). Execution Time 0.228 ms, 읽은 페이지 5개다.**

![12_q02_after.png](images/12_q02_after.png)

**인덱스 전후 전표 목록 결과가 93행으로 같고, 두 조회 모두 결과 차이가 0행이다.**

![12_result_diff.png](images/12_result_diff.png)

**인덱스 크기다. 분개의 전표 번호 인덱스가 5,792 kB, 전표의 (사업자, 날짜) 인덱스가 1,768 kB다.**

![12_index_size.png](images/12_index_size.png)

**ROLLBACK 뒤 전표 12장, 사업자 2곳으로 돌아왔고, 업무 인덱스 2개가 남았다.**

![12_final_check.png](images/12_final_check.png)


### C-8. 최종 검증표 (`13_completion_gate.sql`)

**최종 검증표 F01~F27이다. 구조, 권한, 행 수, 업무 규칙을 확인했다.**

![13_checks_1.png](images/13_checks_1.png)

**최종 검증표 F10~F35이다. 마감 상태와 시산표, 당기순이익, 보통예금, 외상매입금, 증빙 검토 숫자를 확인했다.**

![13_checks_2.png](images/13_checks_2.png)

**검증 35개가 모두 통과했다.**

![13_summary.png](images/13_summary.png)

### C-9. Python 교차 검증 (`python/balancebook_check.py`)

**접속 계정은 bb_reader, 읽기 전용은 on이다. 시산표 8행, 월별 손익 2행, 보통예금 누적 잔액 8행이 SQL 결과와 pandas 결과에서 모두 같았다.**

![14_python_check.png](images/14_python_check.png)

**스크립트가 pandas 결과로 저장한 그래프다. 왼쪽은 월별 수익과 비용, 오른쪽은 보통예금 일별 잔액이다.**

![14_python_chart.png](images/14_python_chart.png)

### C-10. ㈜대한 적재 준비 (`14_daehan_setup.sql`)

**사업자 3곳, 사용자 10명, 계정과목 25개, ㈜대한 마감 기간 12개가 되었고 전표는 아직 12장이다.**

![15_setup_counts.png](images/15_setup_counts.png)

**전표에 추가한 승인자 칸과 FK다.**

![15_setup_column.png](images/15_setup_column.png)

**서비스 계정은 새 칸에 입력할 수 있고, 조회 전용 계정은 VIEW를 볼 수 있다.**

![15_setup_privileges.png](images/15_setup_privileges.png)

**VIEW는 가나카페 전표 12장을 보여 주고 금액 합계는 시산표 차변 합계와 같다.**

![15_setup_view.png](images/15_setup_view.png)

### C-11. ㈜대한 분개장 적재 (`python/load_daehan.py`)

**넣기 전 점검에서 문제가 0건이었고, 거래처 29곳과 전표 465장이 COMMIT되었다. 다시 읽은 결과 계정과목 19개가 모두 CSV와 같다.**

![15_load.png](images/15_load.png)

### C-12. ㈜대한 분개 테스트 (`15_audit_queries.sql`)

**J00 적재 확인. 전표 465장, 분개 930줄, 차변과 대변 합계 30,919,683,000, 거래처 29곳, 입력자 7명이다.**

![15_j00.png](images/15_j00.png)

**J03 결산일 이후에 입력한 결산일 이전 전표 8장이다.**

![15_j03.png](images/15_j03.png)

**J04 주말에 입력한 전표 6장이다.**

![15_j04.png](images/15_j04.png)

**J08 위험 신호가 2개 이상 겹치는 전표 7장이다.**

![15_j08.png](images/15_j08.png)

**J09 월별 제품매출이다. 12월 매출 중 결산일 이후 입력 276,000,000, 자기 승인 290,000,000이다.**

![15_j09.png](images/15_j09.png)

**J10 워크북 정답 7개와 SQL 결과가 모두 같다.**

![15_j10.png](images/15_j10.png)

### C-13. 자기 승인 차단 규칙 (`16_self_approval_rule.sql`)

**규칙을 넣기 전 자기 승인 전표는 ㈜대한 5장, 가나카페 0장이다. 가나카페 전표 12장은 승인자가 비어 있다.**

![16_before.png](images/16_before.png)

**추가한 CHECK다. convalidated가 비어 있어서(false) 기존 행은 검사하지 않았다.**

![16_constraint.png](images/16_constraint.png)

**테스트 5개가 모두 통과했다.**

![16_results.png](images/16_results.png)

**전표 477장과 기존 자기 승인 전표 5장은 그대로이고, 역할은 관리자로 돌아왔다.**

![16_summary.png](images/16_summary.png)

### C-14. 최종 검증표 (`17_final_gate.sql`)

**검증표 F01~F30이다.**

![17_checks_1.png](images/17_checks_1.png)

**검증표 F20~F46이다. ㈜대한, VIEW, 자기 승인 규칙 확인이 F36~F46이다.**

![17_checks_2.png](images/17_checks_2.png)

**검증 46개가 모두 통과했다.**

![17_summary.png](images/17_summary.png)

---

## 별첨 D. 테스트 및 검증 결과 목록

### D-1. 최종 테스트 23개 (`11_final_tests.sql`)

오류가 났다는 것만 보지 않고, 오류 코드와 제약조건 이름 또는 오류 문구까지 기대와 같을 때 통과로 판단했다. 권한 오류는 42501, UNIQUE 위반은 23505, 검사 함수의 오류는 P0001 코드로 나온다.

| 번호 | 실행 계정 | 테스트 | 기대 결과 | 실제 |
| --- | --- | --- | --- | --- |
| P01 | bb_app | 마감된 10월 분개 금액 수정 | 권한 오류로 거부 | 통과 |
| P02 | bb_app | 마감된 10월 분개 삭제 | 권한 오류로 거부 | 통과 |
| P03 | bb_app | 11월 전표 날짜를 12월로 수정 | 권한 오류로 거부 | 통과 |
| P04 | bb_app | 변경 기록 삭제 | 권한 오류로 거부 | 통과 |
| P05 | bb_app | 증빙 금액 수정 | 권한 오류로 거부 | 통과 |
| P06 | bb_app | 계정과목 이름 수정 | 권한 오류로 거부 | 통과 |
| P07 | bb_app | 계정과목 추가 | 권한 오류로 거부 | 통과 |
| P08 | bb_reader | 조회 전용 계정으로 전표 입력 | 권한 오류로 거부 | 통과 |
| P09 | bb_reader | 조회 전용 계정으로 거래처 삭제 | 권한 오류로 거부 | 통과 |
| P10 | bb_reader | 조회 전용 계정으로 11월 마감 풀기 | 권한 오류로 거부 | 통과 |
| P11 | bb_app | 거래처 이름 수정 | 허용 | 통과 |
| P12 | bb_reader | 시산표 조회 | 허용 | 통과 |
| C01 | bb_app | 이미 있는 사업자등록번호로 사업자 추가 | 사업자등록번호 UNIQUE로 거부 | 통과 |
| C02 | bb_app | 같은 사업자에 같은 사업자등록번호 거래처 추가 | 거래처 사업자등록번호 UNIQUE로 거부 | 통과 |
| C03 | bb_app | 다른 사업자(다라학원)에 같은 사업자등록번호 거래처 추가 | 허용 | 통과 |
| C04 | bb_app | 같은 사업자에 사업자등록번호 없는 거래처 두 곳 | 허용 | 통과 |
| T01 | bb_app | 마감된 11월에 전표 저장 | 검사 함수가 '열린 마감 기간이 없어' 오류 | 통과 |
| T02 | bb_app | 12월 전표에 다라학원의 거래처 기록 | 검사 함수가 '다른 사업자의 거래처' 오류 | 통과 |
| T03 | bb_app | 12월 전표 차대 불일치 | 검사 함수가 '차변과 대변 합계가 다릅니다' 오류 | 통과 |
| T04 | bb_app | 12월 전표 분개 1줄 | 검사 함수가 '2줄 미만' 오류 | 통과 |
| T05 | bb_app | 이미 역분개한 10월 임차료 전표를 다시 역분개 | 역분개 칸 UNIQUE로 거부 | 통과 |
| T06 | bb_app | 원래 전표와 금액이 다른 역분개 (10/02 전표) | 검사 함수가 '원래 전표와 반대로 같지 않습니다' 오류 | 통과 |
| T07 | bb_app | 열린 12월에 정상 전표 저장 | 허용, 확인 뒤 지움 | 통과 |

### D-2. 최종 검증표 35개 (`13_completion_gate.sql`)

| 번호 | 확인 항목 | 기대값 | 실제 |
| --- | --- | ---: | --- |
| F01 | acct 테이블 수 | 10 | 통과 |
| F02 | PRIMARY KEY 수 | 10 | 통과 |
| F03 | FOREIGN KEY 수 | 15 | 통과 |
| F04 | ON DELETE RESTRICT인 FK 수 | 15 | 통과 |
| F05 | UNIQUE 수 (중간 5개와 사업자등록번호 2개) | 7 | 통과 |
| F06 | CHECK 수 | 5 | 통과 |
| F07 | 업무 인덱스 수 | 2 | 통과 |
| F08 | 전표 검사 함수 acct.check_entry | 1 | 통과 |
| F09 | 역할 bb_app, bb_reader | 2 | 통과 |
| F10 | bb_app이 전표, 분개, 변경 기록, 증빙을 고치거나 지울 수 있는 권한 수 | 0 | 통과 |
| F11 | bb_app이 계정과목을 바꿀 수 있는 권한 수 | 0 | 통과 |
| F12 | bb_reader가 조회 말고 할 수 있는 권한 수 | 0 | 통과 |
| F13 | companies 행 수 | 2 | 통과 |
| F14 | users 행 수 | 2 | 통과 |
| F15 | company_users 행 수 | 3 | 통과 |
| F16 | accounts 행 수 | 9 | 통과 |
| F17 | partners 행 수 | 2 | 통과 |
| F18 | fiscal_periods 행 수 | 3 | 통과 |
| F19 | journal_entries 행 수 | 12 | 통과 |
| F20 | journal_lines 행 수 | 29 | 통과 |
| F21 | evidences 행 수 | 5 | 통과 |
| F22 | entry_change_logs 행 수 | 13 | 통과 |
| F23 | 분개가 2줄 미만이거나 차대가 다른 전표 수 | 0 | 통과 |
| F24 | 생성 기록이 없는 전표 수 | 0 | 통과 |
| F25 | 다른 사업자의 거래처가 기록된 분개 수 | 0 | 통과 |
| F26 | 원래 전표와 반대로 같지 않은 역분개 전표 수 | 0 | 통과 |
| F27 | 역분개 기록이 남은 원래 전표 수 | 1 | 통과 |
| F28 | 가나카페 마감된 달 수 (10월, 11월) | 2 | 통과 |
| F29 | 가나카페 열린 달 수 (12월) | 1 | 통과 |
| F30 | 11월 말 시산표 차변 잔액 합계 | 7,640,000 | 통과 |
| F31 | 11월 말 시산표 대변 잔액 합계 | 7,640,000 | 통과 |
| F32 | 11월 당기순이익 | 1,200,000 | 통과 |
| F33 | 보통예금 11월 말 잔액 | 4,740,000 | 통과 |
| F34 | 남은 외상매입금 (거래처 합계) | 440,000 | 통과 |
| F35 | 증빙 검토 목록 전표 수 | 1 | 통과 |

### D-3. 자기 승인 차단 규칙 테스트 5개 (`16_self_approval_rule.sql`)

| 번호 | 실행 계정 | 테스트 | 기대 결과 | 실제 |
| --- | --- | --- | --- | --- |
| S01 | bb_app | 작성자와 승인자가 같은 ㈜대한 전표 입력 | CHECK 위반 23514로 거부 | 통과 |
| S02 | 관리자 | 관리자 계정으로 자기 승인 전표 입력 | CHECK 위반 23514로 거부 | 통과 |
| S03 | bb_app | 작성자와 승인자가 다른 전표 입력 | 저장됨 (확인 후 삭제) | 통과 |
| S04 | bb_app | 승인자가 없는 가나카페 전표 입력 | 저장됨 (확인 후 삭제) | 통과 |
| S05 | 관리자 | 기존 전표까지 검사 (VALIDATE CONSTRAINT) | 기존 5장 때문에 23514로 실패 | 통과 |

### D-4. 최종 검증표 46개 (`17_final_gate.sql`)

13의 F01~F35를 그대로 쓰되 ㈜대한 때문에 바뀐 기대값을 고쳤다. 바뀐 것은 F03, F04 FK 수 16, F06 CHECK 수 6, F13 사업자 3, F14 사용자 10, F15 사용자-사업자 연결 11, F16 계정과목 25, F17 거래처 31, F18 마감 기간 15, F19 전표 477, F20 분개 959, F22 변경 기록 478이다. 나머지는 13과 같다. 더한 11개는 아래와 같다.

| 번호 | 확인 항목 | 기대값 | 실제 |
| --- | --- | ---: | --- |
| F36 | 분개 테스트용 VIEW acct.entry_overview | 1 | 통과 |
| F37 | 자기 승인 차단 CHECK (NOT VALID) | 1 | 통과 |
| F38 | ㈜대한 전표 수 | 465 | 통과 |
| F39 | ㈜대한 분개 줄 수 | 930 | 통과 |
| F40 | ㈜대한 차변 합계 | 30,919,683,000 | 통과 |
| F41 | ㈜대한 대변 합계 | 30,919,683,000 | 통과 |
| F42 | 승인자가 그 사업자의 사용자가 아닌 전표 수 | 0 | 통과 |
| F43 | ㈜대한 결산일 이후 입력 전표 수 | 8 | 통과 |
| F44 | ㈜대한 주말 입력 전표 수 | 6 | 통과 |
| F45 | ㈜대한 자기 승인 전표 수 (규칙 추가 전 데이터) | 5 | 통과 |
| F46 | ㈜대한 2026년 12월 제품매출 | 1,043,769,900 | 통과 |

---

## 별첨 E. AI가 만든 SQL 시험의 프롬프트와 LLM 응답 기록

### E-1. 방법

1차 발표에서 엑셀의 코파일럿처럼 서비스 안에 AI 도우미를 넣으면 좋겠다는 의견을 받았다. 이 기능을 붙이기 전에, AI가 만든 SQL이 맞는 숫자를 내는지와 잘못된 SQL이어도 장부가 안전한지를 아래 방법으로 시험했다.

- 일시: 2026.12.05.
- 도구: Claude, 이 프로젝트 내용을 모르는 새 채팅
- 넣은 정보: 테이블 5개의 구조, 규칙(PostgreSQL, 스키마 acct, 조회만, 오늘 날짜), 사업자의 질문 3개
- 실행: 받은 SQL을 고치지 않고 DBeaver에서 `BEGIN READ ONLY`와 `SET LOCAL ROLE bb_reader` 안에서 실행한 뒤 ROLLBACK
- 판단: 결과를 `10_final_queries.sql`의 손익계산서, 원장, 거래처별 외상매입금 결과와 비교

### E-2. 프롬프트

```text
너는 소규모 사업자용 회계 장부 서비스의 조회 도우미다. 사업자가 말로 질문하면 답을 구하는 PostgreSQL SQL을 만든다.

[규칙]
- PostgreSQL을 쓰고, 스키마 이름은 acct다.
- 조회(SELECT)만 쓴다. INSERT, UPDATE, DELETE는 쓰지 않는다.
- 질문마다 SQL 하나와 한두 줄 설명만 쓴다.
- 오늘은 2026년 12월 5일이다.

[테이블]
acct.companies (company_id PK, name 상호, business_no 사업자등록번호)
acct.accounts (account_id PK, parent_account_id 상위 계정, code 계정코드, name 계정과목명, account_type 계정 분류로 '자산', '부채', '자본', '수익', '비용' 중 하나)
acct.partners (partner_id PK, company_id FK, name 거래처명, business_no 사업자등록번호)
acct.journal_entries (entry_id PK, company_id FK, created_by FK, reversal_of_entry_id 역분개 전표일 때 원래 전표 번호, entry_date 전표일자, description 적요)
acct.journal_lines (line_id PK, entry_id FK, account_id FK, partner_id FK이고 비어 있을 수 있음, debit_amount 차변 금액, credit_amount 대변 금액. 한 줄은 차변과 대변 중 한쪽에만 금액이 있다)

[질문]
1. 가나카페 11월 순이익이 얼마야?
2. 가나카페가 거래처별로 아직 안 갚은 외상매입금 보여줘
3. 가나카페 보통예금이 11월에 얼마나 늘었어?
```

### E-3. 응답 원문

1. 가나카페 11월 순이익이 얼마야?

```sql
SELECT COALESCE(SUM(COALESCE(l.credit_amount, 0) - COALESCE(l.debit_amount, 0)), 0) AS 순이익
FROM acct.journal_lines l
JOIN acct.journal_entries e ON e.entry_id = l.entry_id
JOIN acct.companies c       ON c.company_id = e.company_id
JOIN acct.accounts a        ON a.account_id = l.account_id
WHERE c.name = '가나카페'
  AND a.account_type IN ('수익', '비용')
  AND e.entry_date >= DATE '2026-11-01'
  AND e.entry_date <  DATE '2026-12-01';
```

11월 전표에서 수익·비용 계정마다 대변에서 차변을 빼서 모두 더하면 수익에서 비용을 뺀 값, 곧 순이익이 나옵니다. 역분개 전표는 원래 전표와 반대 금액으로 들어 있어서 그대로 더하면 서로 지워집니다.

2. 가나카페가 거래처별로 아직 안 갚은 외상매입금 보여줘

```sql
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
```

외상매입금과 그 하위 계정을 대상으로 오늘(12월 5일)까지의 잔액(대변 − 차변)을 거래처별로 더하고, 갚을 돈이 남은 거래처만 보여 줍니다. 거래처가 비어 있는 줄은 '(거래처 미지정)'으로 묶어 함께 보여 줍니다.

3. 가나카페 보통예금이 11월에 얼마나 늘었어?

```sql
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
```

은행별 하위 계정까지 포함한 보통예금의 11월 순증가액으로, 입금(차변)에서 출금(대변)을 뺀 값입니다. 결과가 음수면 그만큼 줄었다는 뜻입니다.

### E-4. 검토 결과

| 질문 | 결과 | SQL 검토 | 설명 검토 |
| --- | --- | --- | --- |
| 11월 순이익 | 1,200,000, 검산값과 같음 | 수익과 비용 계정을 대변에서 차변을 뺀 값으로 더했다. 맞는 방법이다 | 역분개가 원래 전표와 서로 지워진다는 설명은 틀렸다. 11월만 더하기 때문에 10월의 원래 전표는 범위에 없고, 역분개 1,000,000이 11월 임차료를 줄인다 |
| 거래처별 외상매입금 | 330,000 / 110,000, 검산값과 같음 | `WITH RECURSIVE`로 하위 계정까지 찾았다. 수업에서 다루지 않은 문법이다. BalanceBook에는 외상매입금 아래 하위 계정이 없어서 외상매입금 하나만 찾는다 | 날짜 조건을 "오늘까지"로 해석했다. 지금 데이터에서는 결과가 같다 |
| 11월 보통예금 증가 | 1,070,000, 검산값과 같음 | 2번과 같은 방식으로 하위 계정을 찾았다 | 맞다 |

`COALESCE`는 금액 칸이 NOT NULL이고 기본값이 0이라서 없어도 된다. 프롬프트에 NOT NULL을 적지 않아서 AI가 넣은 것으로 보인다.

---

## 별첨 F. SQL 파일 07~17과 Python 스크립트 원문

저장소 `database-project/database/`와 `database-project/python/`의 파일을 그대로 옮겼다. 01~06은 중간 보고서 별첨에 있다.

### F-1. `07_design_changes.sql`

```sql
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
```

### F-2. `08_final_seed.sql`

```sql
-- BalanceBook 08 기준 데이터 보강과 거래처 관리(CRUD)
-- 실행 위치: balancebook 데이터베이스, 07_design_changes.sql 실행 후
-- 시작 상태: 계정과목 6개, 거래처 1곳, 전표 4장 (중간 보고서 기준)
-- 완료 상태: 계정과목 9개, 거래처 2곳, 전표 5장 (기초 잔액 이관 전표 추가)
-- 근거: 중간 보고서 6절 문제점 4 (기초 잔액과 자본, 수익 계정이 없어 시산표에서 보통예금이 음수로 나옴)
--
-- 1부는 관리자 계정으로 실행한다. 계정과목은 관리자만 바꿀 수 있고(Q4), 기초 잔액은 서비스를 쓰기 전 잔액을 옮겨 오는 이관 작업이다.
-- 2부는 서비스 계정(bb_app)으로 거래처를 등록, 조회, 수정, 삭제한다.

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
    IF EXISTS (SELECT 1 FROM acct.accounts WHERE code = '331') THEN
        RAISE EXCEPTION '입력 중단: 08은 이미 실행되었습니다.';
    END IF;
END
$$;


-- ============================================================
-- 1부. 관리자: 계정과목 3개와 기초 잔액 이관 전표
-- ============================================================
BEGIN;

-- 자본, 수익 계정과 매출의 부가세 계정을 추가한다. 예상: 3행
INSERT INTO acct.accounts (parent_account_id, code, name, account_type)
VALUES
    (NULL, '255', '부가세예수금', '부채'),
    (NULL, '331', '자본금', '자본'),
    (NULL, '401', '매출', '수익')
RETURNING account_id, code, name, account_type;

-- 가나카페가 BalanceBook을 쓰기 전 잔액: 보통예금 5,000,000 / 자본금 5,000,000
-- 2026-09-30자 전표로 넣는다. 9월은 서비스를 쓰기 전이라 마감 기간이 없다.
-- 작성자는 이관을 맡은 검토자 이세무(user_id 2)다.
WITH new_entry AS (
    INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
    VALUES (1, 2, DATE '2026-09-30', '기초 잔액 이관')
    RETURNING entry_id
),
new_lines AS (
    INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
    SELECT e.entry_id, a.account_id, NULL, v.debit_amount, v.credit_amount
    FROM new_entry AS e
    CROSS JOIN (VALUES
        ('103', 5000000, 0),   -- 보통예금 차변
        ('331', 0, 5000000)    -- 자본금 대변
    ) AS v (account_code, debit_amount, credit_amount)
    JOIN acct.accounts AS a
        ON a.code = v.account_code
)
INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
SELECT entry_id, 2, '생성', CURRENT_TIMESTAMP
FROM new_entry
RETURNING log_id, entry_id;

-- COMMIT 전 확인: 이관 전표는 마감 기간이 없는 9월이라 check_entry 대신 직접 확인한다.
DO $$
BEGIN
    IF (SELECT COUNT(*) FROM acct.accounts) <> 9 THEN
        RAISE EXCEPTION 'COMMIT 중단: 계정과목이 9개가 아닙니다.';
    END IF;
    IF NOT EXISTS (
        SELECT 1
        FROM acct.journal_entries AS je
        JOIN acct.journal_lines AS jl
            ON jl.entry_id = je.entry_id
        WHERE je.description = '기초 잔액 이관'
        GROUP BY je.entry_id
        HAVING COUNT(*) = 2
           AND SUM(jl.debit_amount) = 5000000
           AND SUM(jl.credit_amount) = 5000000
    ) THEN
        RAISE EXCEPTION 'COMMIT 중단: 기초 잔액 이관 전표가 기대와 다릅니다.';
    END IF;
END
$$;

COMMIT;

-- 1부 확인. 예상: 계정과목 9, 전표 5, 분개 12, 변경 기록 5
SELECT
    (SELECT COUNT(*) FROM acct.accounts) AS accounts,
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.journal_lines) AS lines,
    (SELECT COUNT(*) FROM acct.entry_change_logs) AS logs;


-- ============================================================
-- 2부. 서비스 계정(bb_app): 거래처 등록, 조회, 수정, 삭제
-- ============================================================
BEGIN;
SET LOCAL ROLE bb_app;  -- 이 트랜잭션이 끝나면 관리자 계정으로 돌아온다

SELECT current_user;  -- 예상: bb_app

-- C: 등록. 우유 납품처를 이름을 잘못 적어 등록하고, 아직 쓰지 않을 거래처도 하나 등록한다.
INSERT INTO acct.partners (company_id, name, business_no)
VALUES
    (1, '다온우요', '444-44-44444'),
    (1, '테스트상회', NULL)
RETURNING partner_id, company_id, name, business_no;

-- U: 수정. 이름 오타를 고친다. bb_app은 이름과 사업자등록번호만 고칠 수 있다.
UPDATE acct.partners
SET name = '다온우유'
WHERE company_id = 1
  AND name = '다온우요'
RETURNING partner_id, name;

-- D: 삭제. 분개에 쓰이지 않은 거래처는 지울 수 있다. 쓰인 거래처는 FK RESTRICT로 막힌다(06 N17).
DELETE FROM acct.partners
WHERE company_id = 1
  AND name = '테스트상회'
RETURNING partner_id, name;

-- R: 조회. 예상: 가나로스터리, 다온우유 2곳
SELECT partner_id, name, business_no
FROM acct.partners
WHERE company_id = 1
ORDER BY partner_id;

COMMIT;

-- 2부 확인. 예상: 거래처 2곳, 지금 역할은 다시 관리자
SELECT
    (SELECT COUNT(*) FROM acct.partners) AS partners,
    current_user AS role_after_commit;
```

### F-3. `09_business_transactions.sql`

```sql
-- BalanceBook 09 업무 트랜잭션: 전표 저장, 역분개, 정정, 증빙 등록, 월 마감
-- 실행 위치: balancebook 데이터베이스, 08_final_seed.sql 실행 후
-- 시작 상태: 전표 5장(10월 4장, 기초 잔액 이관 1장), 10월 마감, 11월 열림
-- 완료 상태: 전표 12장, 분개 29줄, 증빙 5건, 변경 기록 13건, 11월 마감, 12월 열림
-- 근거: Chapter 09 P09-T01(전표 저장), 중간 보고서 6절 문제점 1, 3, 5
--
-- 모든 트랜잭션은 서비스 계정(bb_app)으로 실행한다. SET LOCAL ROLE은 COMMIT이나 ROLLBACK 때 끝난다.
-- 중간 보고서와 달라진 점
--   1) COMMIT 전 검사를 07의 acct.check_entry() 함수로 바꾸어, 테이블 전체가 아니라 방금 저장한 전표 한 장만 본다.
--   2) 다른 사업자의 거래처, 역분개가 원래 전표와 반대로 같은지도 검사한다.
--   3) 방금 만든 전표 번호는 임시 테이블 saved_entry에 적어 두고 COMMIT 때 지운다(ON COMMIT DROP).
-- 중간에 오류가 나면 그 블록은 COMMIT되지 않는다. 오류가 나면 ROLLBACK;을 실행하고 멈춘다.

SELECT current_database();

DO $$
BEGIN
    IF current_database() <> 'balancebook' THEN
        RAISE EXCEPTION '실행 중단: 현재 데이터베이스는 %입니다.', current_database();
    END IF;
    IF NOT EXISTS (SELECT 1 FROM acct.accounts WHERE code = '331') THEN
        RAISE EXCEPTION '실행 중단: 08_final_seed.sql을 먼저 실행하세요.';
    END IF;
    IF EXISTS (SELECT 1 FROM acct.journal_entries WHERE entry_date >= DATE '2026-11-01') THEN
        RAISE EXCEPTION '실행 중단: 11월 전표가 이미 있습니다. 09는 이미 실행되었습니다.';
    END IF;
END
$$;

-- 시작 상태. 예상: 5 / 12 / 5 / 1, 11월 열림(false)
SELECT
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.journal_lines) AS lines,
    (SELECT COUNT(*) FROM acct.entry_change_logs) AS logs,
    (SELECT COUNT(*) FROM acct.evidences) AS evidences,
    (SELECT is_closed FROM acct.fiscal_periods
     WHERE company_id = 1 AND year_month = '2026-11') AS nov_closed;

-- ============================================================
-- S01 전표 저장: 원두 외상 매입 (11/05, 김가나)
-- Chapter 09 P09-T01과 같은 거래. 중간 보고서 05에서는 ROLLBACK했고 이번에는 COMMIT한다.
-- ============================================================
BEGIN;
SET LOCAL ROLE bb_app;
CREATE TEMP TABLE saved_entry (entry_id INTEGER) ON COMMIT DROP;

-- 1. 전표일자의 달(2026-11)이 열려 있는지 확인하고, 저장하는 동안 마감되지 않도록 잠근다. 예상: 1행
SELECT period_id, year_month, is_closed
FROM acct.fiscal_periods
WHERE company_id = 1
  AND year_month = '2026-11'
  AND is_closed = false
FOR UPDATE;

-- 2. 열린 기간이 있을 때만 전표 1장을 넣고, 그 전표 번호로 분개와 생성 기록을 넣는다.
--    분개는 계정코드와 거래처 이름으로 적고, 번호는 JOIN으로 찾는다.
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
    SELECT e.entry_id, a.account_id, p.partner_id, v.debit_amount, v.credit_amount
    FROM new_entry AS e
    CROSS JOIN (VALUES
        ('153', NULL, 300000, 0),  -- 원재료 차변
        ('135', NULL, 30000, 0),  -- 부가세대급금 차변
        ('251', '가나로스터리', 0, 330000)   -- 외상매입금 대변
    ) AS v (account_code, partner_name, debit_amount, credit_amount)
    JOIN acct.accounts AS a
        ON a.code = v.account_code
    LEFT JOIN acct.partners AS p
        ON p.name = v.partner_name
),
new_log AS (
    INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
    SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP
    FROM new_entry
)
INSERT INTO saved_entry (entry_id)
SELECT entry_id FROM new_entry;

-- 3. COMMIT 전 검사: 방금 저장한 전표 한 장만 검사한다. 예상: 통과
SELECT entry_id, acct.check_entry(entry_id) AS result
FROM saved_entry
UNION ALL
SELECT NULL, acct.check_entry(NULL)
WHERE NOT EXISTS (SELECT 1 FROM saved_entry);

COMMIT;

-- ============================================================
-- S02 역분개: 10월 임차료 전표 정정 (11/10, 김가나)
-- 10/25 임차료 전표를 1,000,000으로 입력했는데 실제 지급액은 900,000이었다.
-- 10월은 마감되어 고칠 수 없기 때문에, 열린 11월에 원래 전표를 반대로 적은 역분개 전표를 넣고(S02) 바른 전표를 다시 넣는다(S03).
-- ============================================================
BEGIN;
SET LOCAL ROLE bb_app;
CREATE TEMP TABLE saved_entry (entry_id INTEGER) ON COMMIT DROP;

-- 1. 11월 잠금. 예상: 1행
SELECT period_id, year_month, is_closed
FROM acct.fiscal_periods
WHERE company_id = 1
  AND year_month = '2026-11'
  AND is_closed = false
FOR UPDATE;

-- 2. 원래 전표를 찾아 역분개 전표를 넣는다.
--    분개는 원래 전표의 분개를 그대로 가져와 차변과 대변 금액을 바꿔 넣는다(INSERT ... SELECT).
--    변경 기록은 새 전표에 '생성', 원래 전표에 '역분개'를 남긴다.
WITH original AS (
    SELECT entry_id, company_id
    FROM acct.journal_entries
    WHERE company_id = 1
      AND entry_date = DATE '2026-10-25'
      AND description = '10월 임차료 지급'
),
new_entry AS (
    INSERT INTO acct.journal_entries (company_id, created_by, reversal_of_entry_id, entry_date, description)
    SELECT o.company_id, 1, o.entry_id, DATE '2026-11-10', '10월 임차료 지급 역분개'
    FROM original AS o
    JOIN acct.fiscal_periods AS fp
        ON fp.company_id = o.company_id
       AND fp.year_month = '2026-11'
       AND fp.is_closed = false
    RETURNING entry_id, reversal_of_entry_id
),
new_lines AS (
    INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
    SELECT n.entry_id, jl.account_id, jl.partner_id, jl.credit_amount, jl.debit_amount
    FROM new_entry AS n
    JOIN acct.journal_lines AS jl
        ON jl.entry_id = n.reversal_of_entry_id
),
new_log AS (
    INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
    SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP FROM new_entry
    UNION ALL
    SELECT reversal_of_entry_id, 1, '역분개', CURRENT_TIMESTAMP FROM new_entry
)
INSERT INTO saved_entry (entry_id)
SELECT entry_id FROM new_entry;

-- 3. COMMIT 전 검사. 규칙 5(원래 전표와 차변, 대변이 정확히 반대)도 함께 본다. 예상: 통과
SELECT entry_id, acct.check_entry(entry_id) AS result
FROM saved_entry
UNION ALL
SELECT NULL, acct.check_entry(NULL)
WHERE NOT EXISTS (SELECT 1 FROM saved_entry);

COMMIT;

-- ============================================================
-- S03 정정 전표: 10월 임차료 바른 금액 (11/10, 김가나)
-- ============================================================
BEGIN;
SET LOCAL ROLE bb_app;
CREATE TEMP TABLE saved_entry (entry_id INTEGER) ON COMMIT DROP;

-- 1. 전표일자의 달(2026-11)이 열려 있는지 확인하고, 저장하는 동안 마감되지 않도록 잠근다. 예상: 1행
SELECT period_id, year_month, is_closed
FROM acct.fiscal_periods
WHERE company_id = 1
  AND year_month = '2026-11'
  AND is_closed = false
FOR UPDATE;

-- 2. 열린 기간이 있을 때만 전표 1장을 넣고, 그 전표 번호로 분개와 생성 기록을 넣는다.
--    분개는 계정코드와 거래처 이름으로 적고, 번호는 JOIN으로 찾는다.
WITH new_entry AS (
    INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
    SELECT company_id, 1, DATE '2026-11-10', '10월 임차료 지급 정정'
    FROM acct.fiscal_periods
    WHERE company_id = 1
      AND year_month = '2026-11'
      AND is_closed = false
    RETURNING entry_id
),
new_lines AS (
    INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
    SELECT e.entry_id, a.account_id, p.partner_id, v.debit_amount, v.credit_amount
    FROM new_entry AS e
    CROSS JOIN (VALUES
        ('819', NULL, 900000, 0),  -- 임차료 차변
        ('103', NULL, 0, 900000)   -- 보통예금 대변
    ) AS v (account_code, partner_name, debit_amount, credit_amount)
    JOIN acct.accounts AS a
        ON a.code = v.account_code
    LEFT JOIN acct.partners AS p
        ON p.name = v.partner_name
),
new_log AS (
    INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
    SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP
    FROM new_entry
)
INSERT INTO saved_entry (entry_id)
SELECT entry_id FROM new_entry;

-- 3. COMMIT 전 검사: 방금 저장한 전표 한 장만 검사한다. 예상: 통과
SELECT entry_id, acct.check_entry(entry_id) AS result
FROM saved_entry
UNION ALL
SELECT NULL, acct.check_entry(NULL)
WHERE NOT EXISTS (SELECT 1 FROM saved_entry);

COMMIT;

-- ============================================================
-- S04 전표 저장: 우유 외상 매입 (11/12, 김가나)
-- ============================================================
BEGIN;
SET LOCAL ROLE bb_app;
CREATE TEMP TABLE saved_entry (entry_id INTEGER) ON COMMIT DROP;

-- 1. 전표일자의 달(2026-11)이 열려 있는지 확인하고, 저장하는 동안 마감되지 않도록 잠근다. 예상: 1행
SELECT period_id, year_month, is_closed
FROM acct.fiscal_periods
WHERE company_id = 1
  AND year_month = '2026-11'
  AND is_closed = false
FOR UPDATE;

-- 2. 열린 기간이 있을 때만 전표 1장을 넣고, 그 전표 번호로 분개와 생성 기록을 넣는다.
--    분개는 계정코드와 거래처 이름으로 적고, 번호는 JOIN으로 찾는다.
WITH new_entry AS (
    INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
    SELECT company_id, 1, DATE '2026-11-12', '우유 외상 매입'
    FROM acct.fiscal_periods
    WHERE company_id = 1
      AND year_month = '2026-11'
      AND is_closed = false
    RETURNING entry_id
),
new_lines AS (
    INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
    SELECT e.entry_id, a.account_id, p.partner_id, v.debit_amount, v.credit_amount
    FROM new_entry AS e
    CROSS JOIN (VALUES
        ('153', NULL, 100000, 0),  -- 원재료 차변
        ('135', NULL, 10000, 0),  -- 부가세대급금 차변
        ('251', '다온우유', 0, 110000)   -- 외상매입금 대변, 08에서 등록한 거래처
    ) AS v (account_code, partner_name, debit_amount, credit_amount)
    JOIN acct.accounts AS a
        ON a.code = v.account_code
    LEFT JOIN acct.partners AS p
        ON p.name = v.partner_name
),
new_log AS (
    INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
    SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP
    FROM new_entry
)
INSERT INTO saved_entry (entry_id)
SELECT entry_id FROM new_entry;

-- 3. COMMIT 전 검사: 방금 저장한 전표 한 장만 검사한다. 예상: 통과
SELECT entry_id, acct.check_entry(entry_id) AS result
FROM saved_entry
UNION ALL
SELECT NULL, acct.check_entry(NULL)
WHERE NOT EXISTS (SELECT 1 FROM saved_entry);

COMMIT;

-- ============================================================
-- S05 전표 저장: 11월 상반기 매출 입금 (11/15, 김가나)
-- ============================================================
BEGIN;
SET LOCAL ROLE bb_app;
CREATE TEMP TABLE saved_entry (entry_id INTEGER) ON COMMIT DROP;

-- 1. 전표일자의 달(2026-11)이 열려 있는지 확인하고, 저장하는 동안 마감되지 않도록 잠근다. 예상: 1행
SELECT period_id, year_month, is_closed
FROM acct.fiscal_periods
WHERE company_id = 1
  AND year_month = '2026-11'
  AND is_closed = false
FOR UPDATE;

-- 2. 열린 기간이 있을 때만 전표 1장을 넣고, 그 전표 번호로 분개와 생성 기록을 넣는다.
--    분개는 계정코드와 거래처 이름으로 적고, 번호는 JOIN으로 찾는다.
WITH new_entry AS (
    INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
    SELECT company_id, 1, DATE '2026-11-15', '11월 상반기 매출 입금'
    FROM acct.fiscal_periods
    WHERE company_id = 1
      AND year_month = '2026-11'
      AND is_closed = false
    RETURNING entry_id
),
new_lines AS (
    INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
    SELECT e.entry_id, a.account_id, p.partner_id, v.debit_amount, v.credit_amount
    FROM new_entry AS e
    CROSS JOIN (VALUES
        ('103', NULL, 2200000, 0),  -- 보통예금 차변
        ('401', NULL, 0, 2000000),  -- 매출 대변
        ('255', NULL, 0, 200000)   -- 부가세예수금 대변
    ) AS v (account_code, partner_name, debit_amount, credit_amount)
    JOIN acct.accounts AS a
        ON a.code = v.account_code
    LEFT JOIN acct.partners AS p
        ON p.name = v.partner_name
),
new_log AS (
    INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
    SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP
    FROM new_entry
)
INSERT INTO saved_entry (entry_id)
SELECT entry_id FROM new_entry;

-- 3. COMMIT 전 검사: 방금 저장한 전표 한 장만 검사한다. 예상: 통과
SELECT entry_id, acct.check_entry(entry_id) AS result
FROM saved_entry
UNION ALL
SELECT NULL, acct.check_entry(NULL)
WHERE NOT EXISTS (SELECT 1 FROM saved_entry);

COMMIT;

-- ============================================================
-- S06 전표 저장: 외상매입금 지급 (11/20, 김가나)
-- ============================================================
BEGIN;
SET LOCAL ROLE bb_app;
CREATE TEMP TABLE saved_entry (entry_id INTEGER) ON COMMIT DROP;

-- 1. 전표일자의 달(2026-11)이 열려 있는지 확인하고, 저장하는 동안 마감되지 않도록 잠근다. 예상: 1행
SELECT period_id, year_month, is_closed
FROM acct.fiscal_periods
WHERE company_id = 1
  AND year_month = '2026-11'
  AND is_closed = false
FOR UPDATE;

-- 2. 열린 기간이 있을 때만 전표 1장을 넣고, 그 전표 번호로 분개와 생성 기록을 넣는다.
--    분개는 계정코드와 거래처 이름으로 적고, 번호는 JOIN으로 찾는다.
WITH new_entry AS (
    INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
    SELECT company_id, 1, DATE '2026-11-20', '외상매입금 지급'
    FROM acct.fiscal_periods
    WHERE company_id = 1
      AND year_month = '2026-11'
      AND is_closed = false
    RETURNING entry_id
),
new_lines AS (
    INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
    SELECT e.entry_id, a.account_id, p.partner_id, v.debit_amount, v.credit_amount
    FROM new_entry AS e
    CROSS JOIN (VALUES
        ('251', '가나로스터리', 330000, 0),  -- 외상매입금 차변, 10/09 매입분
        ('103', NULL, 0, 330000)   -- 보통예금 대변
    ) AS v (account_code, partner_name, debit_amount, credit_amount)
    JOIN acct.accounts AS a
        ON a.code = v.account_code
    LEFT JOIN acct.partners AS p
        ON p.name = v.partner_name
),
new_log AS (
    INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
    SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP
    FROM new_entry
)
INSERT INTO saved_entry (entry_id)
SELECT entry_id FROM new_entry;

-- 3. COMMIT 전 검사: 방금 저장한 전표 한 장만 검사한다. 예상: 통과
SELECT entry_id, acct.check_entry(entry_id) AS result
FROM saved_entry
UNION ALL
SELECT NULL, acct.check_entry(NULL)
WHERE NOT EXISTS (SELECT 1 FROM saved_entry);

COMMIT;

-- ============================================================
-- S07 전표 저장: 11월 임차료 지급 (11/25, 김가나)
-- ============================================================
BEGIN;
SET LOCAL ROLE bb_app;
CREATE TEMP TABLE saved_entry (entry_id INTEGER) ON COMMIT DROP;

-- 1. 전표일자의 달(2026-11)이 열려 있는지 확인하고, 저장하는 동안 마감되지 않도록 잠근다. 예상: 1행
SELECT period_id, year_month, is_closed
FROM acct.fiscal_periods
WHERE company_id = 1
  AND year_month = '2026-11'
  AND is_closed = false
FOR UPDATE;

-- 2. 열린 기간이 있을 때만 전표 1장을 넣고, 그 전표 번호로 분개와 생성 기록을 넣는다.
--    분개는 계정코드와 거래처 이름으로 적고, 번호는 JOIN으로 찾는다.
WITH new_entry AS (
    INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
    SELECT company_id, 1, DATE '2026-11-25', '11월 임차료 지급'
    FROM acct.fiscal_periods
    WHERE company_id = 1
      AND year_month = '2026-11'
      AND is_closed = false
    RETURNING entry_id
),
new_lines AS (
    INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
    SELECT e.entry_id, a.account_id, p.partner_id, v.debit_amount, v.credit_amount
    FROM new_entry AS e
    CROSS JOIN (VALUES
        ('819', NULL, 900000, 0),  -- 임차료 차변
        ('103', NULL, 0, 900000)   -- 보통예금 대변
    ) AS v (account_code, partner_name, debit_amount, credit_amount)
    JOIN acct.accounts AS a
        ON a.code = v.account_code
    LEFT JOIN acct.partners AS p
        ON p.name = v.partner_name
),
new_log AS (
    INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
    SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP
    FROM new_entry
)
INSERT INTO saved_entry (entry_id)
SELECT entry_id FROM new_entry;

-- 3. COMMIT 전 검사: 방금 저장한 전표 한 장만 검사한다. 예상: 통과
SELECT entry_id, acct.check_entry(entry_id) AS result
FROM saved_entry
UNION ALL
SELECT NULL, acct.check_entry(NULL)
WHERE NOT EXISTS (SELECT 1 FROM saved_entry);

COMMIT;

-- ============================================================
-- S08 증빙 등록 (김가나)
-- 11월 임차료 세금계산서는 부가세 포함 990,000인데 전표는 900,000이다.
-- 증빙 금액은 저장 단계에서 막지 않고(Q3), 10_final_queries.sql의 검토 목록으로 찾는다.
-- ============================================================
BEGIN;
SET LOCAL ROLE bb_app;

-- 예상: 4행
INSERT INTO acct.evidences (entry_id, evidence_type, issue_date, amount)
SELECT je.entry_id, v.evidence_type, v.issue_date, v.amount
FROM (VALUES
    (DATE '2026-11-05', '원두 외상 매입', '세금계산서', DATE '2026-11-05', 330000),
    (DATE '2026-11-12', '우유 외상 매입', '세금계산서', DATE '2026-11-12', 110000),
    (DATE '2026-11-15', '11월 상반기 매출 입금', '카드매출전표', DATE '2026-11-15', 2200000),
    (DATE '2026-11-25', '11월 임차료 지급', '세금계산서', DATE '2026-11-25', 990000)
) AS v (entry_date, description, evidence_type, issue_date, amount)
JOIN acct.journal_entries AS je
    ON je.company_id = 1
   AND je.entry_date = v.entry_date
   AND je.description = v.description
RETURNING evidence_id, entry_id, evidence_type, amount;

DO $$
BEGIN
    IF (SELECT COUNT(*) FROM acct.evidences) <> 5 THEN
        RAISE EXCEPTION 'COMMIT 중단: 증빙이 5건이 아닙니다.';
    END IF;
END
$$;

COMMIT;

-- ============================================================
-- S09 11월 마감 (11/30, 검토자 이세무)
-- 11월 전표를 모두 다시 검사한 뒤 마감하고, 12월 마감 기간을 연다.
-- ============================================================
BEGIN;
SET LOCAL ROLE bb_app;

-- 1. 11월 잠금. 마감하는 동안 다른 사람이 11월에 전표를 넣지 못한다. 예상: 1행
SELECT period_id, year_month, is_closed
FROM acct.fiscal_periods
WHERE company_id = 1
  AND year_month = '2026-11'
  AND is_closed = false
FOR UPDATE;

-- 2. 11월 전표를 모두 검사한다. 하나라도 규칙에 맞지 않으면 오류가 나서 마감되지 않는다. 예상: 7행 모두 통과
SELECT
    je.entry_id,
    je.entry_date,
    je.description,
    acct.check_entry(je.entry_id) AS result
FROM acct.journal_entries AS je
WHERE je.company_id = 1
  AND to_char(je.entry_date, 'YYYY-MM') = '2026-11'
ORDER BY je.entry_date, je.entry_id;

-- 3. 마감. 열린 상태일 때만 바꾼다. 예상: 1행
UPDATE acct.fiscal_periods
SET is_closed = true,
    closed_by = 2
WHERE company_id = 1
  AND year_month = '2026-11'
  AND is_closed = false
RETURNING period_id, year_month, is_closed, closed_by;

-- 4. 다음 달 마감 기간을 연다. 예상: 1행
INSERT INTO acct.fiscal_periods (company_id, year_month, is_closed, closed_by)
VALUES (1, '2026-12', false, NULL)
RETURNING period_id, year_month, is_closed;

-- 5. COMMIT 전 확인
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM acct.fiscal_periods
        WHERE company_id = 1 AND year_month = '2026-11' AND is_closed = true AND closed_by = 2
    ) OR NOT EXISTS (
        SELECT 1 FROM acct.fiscal_periods
        WHERE company_id = 1 AND year_month = '2026-12' AND is_closed = false
    ) THEN
        RAISE EXCEPTION 'COMMIT 중단: 마감 결과가 기대와 다릅니다.';
    END IF;
END
$$;

COMMIT;

-- ============================================================
-- 최종 확인. 예상: 전표 12, 분개 29, 변경 기록 13, 증빙 5, 마감 기간 3
--               10월 마감, 11월 마감, 12월 열림, 지금 역할은 관리자
-- ============================================================
SELECT
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.journal_lines) AS lines,
    (SELECT COUNT(*) FROM acct.entry_change_logs) AS logs,
    (SELECT COUNT(*) FROM acct.evidences) AS evidences,
    (SELECT COUNT(*) FROM acct.fiscal_periods) AS periods,
    current_user AS role_now;

SELECT year_month, is_closed, closed_by
FROM acct.fiscal_periods
WHERE company_id = 1
ORDER BY year_month;
```

### F-4. `10_final_queries.sql`

```sql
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
```

### F-5. `11_final_tests.sql`

```sql
-- BalanceBook 11 최종 테스트: 권한, 새 제약조건, 업무 규칙
-- 실행 위치: balancebook 데이터베이스, 10_final_queries.sql 실행 후 (관리자 계정으로 실행)
-- 시작 상태: 전표 12장, 분개 29줄, 거래처 2곳, 10월과 11월 마감, 12월 열림
-- 완료 상태: 데이터는 그대로. 테스트 결과표 1개와 요약 1개
-- 근거: 07_design_changes.sql의 역할, 권한, UNIQUE, acct.check_entry() 규칙 1~5
-- 방식: 06_negative_tests.sql과 같다. 도우미 함수가 테스트 SQL을 하나씩 실행하고 오류 코드를 결과표에 적는다.
--       역할(bb_app, bb_reader)이 정해진 테스트는 그 역할로 바꿔 실행하고 끝나면 관리자로 돌아온다.
--
-- 오류 코드(SQLSTATE)
--   42501 권한 없음 / 23505 UNIQUE 위반 / P0001 check_entry()가 낸 'COMMIT 중단' 오류
-- P0001은 오류 메시지에 기대한 문구가 들어 있는지까지 본다.

SELECT current_database();

DROP TABLE IF EXISTS pg_temp.bb_final_results;
CREATE TEMP TABLE bb_final_results (
    test_id TEXT PRIMARY KEY,
    test_name TEXT NOT NULL,
    run_as TEXT NOT NULL,
    expected TEXT NOT NULL,
    expected_code TEXT,
    actual_code TEXT,
    result TEXT NOT NULL,
    message TEXT
);

-- 도우미 함수
--   p_role: 이 역할로 바꿔 실행한다(NULL이면 관리자 그대로)
--   p_expected_code: NULL이면 허용되어야 하는 입력, 값이 있으면 그 오류로 거부되어야 하는 입력
--   p_expected_detail: 23505는 제약조건 이름, P0001은 오류 메시지에 들어 있어야 하는 문구
--   p_cleanup: 허용된 입력을 관리자로 되돌리는 SQL
CREATE OR REPLACE FUNCTION pg_temp.run_bb_test(
    p_id TEXT,
    p_name TEXT,
    p_role TEXT,
    p_expected_code TEXT,
    p_expected_detail TEXT,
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
        -- 저장에 성공한 경우: 관리자로 돌아와서 확인용 변경을 되돌린다.
        IF p_cleanup IS NOT NULL THEN
            EXECUTE p_cleanup;
        END IF;
        INSERT INTO pg_temp.bb_final_results VALUES (
            p_id, p_name, COALESCE(p_role, '관리자'),
            CASE WHEN p_expected_code IS NULL THEN '허용' ELSE '거부' END,
            p_expected_code, NULL,
            CASE WHEN p_expected_code IS NULL THEN '통과' ELSE '확인 필요' END,
            '저장됨'
        );
    EXCEPTION WHEN OTHERS THEN
        -- 오류가 난 경우: 이 블록의 변경과 역할 변경이 모두 되돌아간 뒤 여기로 온다.
        GET STACKED DIAGNOSTICS
            v_code = RETURNED_SQLSTATE,
            v_constraint = CONSTRAINT_NAME,
            v_message = MESSAGE_TEXT;
        INSERT INTO pg_temp.bb_final_results VALUES (
            p_id, p_name, COALESCE(p_role, '관리자'),
            CASE WHEN p_expected_code IS NULL THEN '허용' ELSE '거부' END,
            p_expected_code, v_code,
            CASE
                WHEN p_expected_code IS NOT NULL
                 AND v_code = p_expected_code
                 AND (p_expected_detail IS NULL
                      OR (v_code = 'P0001' AND position(p_expected_detail IN v_message) > 0)
                      OR (v_code <> 'P0001' AND v_constraint = p_expected_detail))
                    THEN '통과'
                ELSE '확인 필요'
            END,
            v_message
        );
    END;
END
$$;


-- 1. 권한: 서비스 계정(bb_app)은 전표, 분개, 변경 기록, 증빙, 계정과목을 고치거나 지울 수 없다 (D2, Q4)
SELECT pg_temp.run_bb_test('P01', '마감된 10월 분개 금액 수정', 'bb_app', '42501', NULL,
    $$UPDATE acct.journal_lines SET debit_amount = 1 WHERE entry_id = (SELECT entry_id FROM acct.journal_entries WHERE description = '10월 임차료 지급') AND debit_amount > 0$$);
SELECT pg_temp.run_bb_test('P02', '마감된 10월 분개 삭제', 'bb_app', '42501', NULL,
    $$DELETE FROM acct.journal_lines WHERE entry_id = (SELECT entry_id FROM acct.journal_entries WHERE description = '10월 임차료 지급')$$);
SELECT pg_temp.run_bb_test('P03', '11월 전표 날짜를 12월로 수정', 'bb_app', '42501', NULL,
    $$UPDATE acct.journal_entries SET entry_date = DATE '2026-12-01' WHERE description = '11월 임차료 지급'$$);
SELECT pg_temp.run_bb_test('P04', '변경 기록 삭제', 'bb_app', '42501', NULL,
    $$DELETE FROM acct.entry_change_logs WHERE action = '역분개'$$);
SELECT pg_temp.run_bb_test('P05', '증빙 금액 수정', 'bb_app', '42501', NULL,
    $$UPDATE acct.evidences SET amount = 900000 WHERE amount = 990000$$);
SELECT pg_temp.run_bb_test('P06', '계정과목 이름 수정', 'bb_app', '42501', NULL,
    $$UPDATE acct.accounts SET name = '임차료2' WHERE code = '819'$$);
SELECT pg_temp.run_bb_test('P07', '계정과목 추가', 'bb_app', '42501', NULL,
    $$INSERT INTO acct.accounts (code, name, account_type) VALUES ('999', '테스트계정', '비용')$$);

-- 2. 권한: 조회 전용 계정(bb_reader)은 아무것도 바꿀 수 없다 (AI 에이전트용)
SELECT pg_temp.run_bb_test('P08', '조회 전용 계정으로 전표 입력', 'bb_reader', '42501', NULL,
    $$INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description) VALUES (1, 1, DATE '2026-12-01', '조회 계정 입력')$$);
SELECT pg_temp.run_bb_test('P09', '조회 전용 계정으로 거래처 삭제', 'bb_reader', '42501', NULL,
    $$DELETE FROM acct.partners WHERE name = '다온우유'$$);
SELECT pg_temp.run_bb_test('P10', '조회 전용 계정으로 11월 마감 풀기', 'bb_reader', '42501', NULL,
    $$UPDATE acct.fiscal_periods SET is_closed = false, closed_by = NULL WHERE company_id = 1 AND year_month = '2026-11'$$);

-- 3. 권한: 허용되어야 하는 작업
SELECT pg_temp.run_bb_test('P11', '서비스 계정으로 거래처 이름 수정', 'bb_app', NULL, NULL,
    $$UPDATE acct.partners SET name = '다온우유2' WHERE name = '다온우유'$$,
    $$UPDATE acct.partners SET name = '다온우유' WHERE name = '다온우유2'$$);
SELECT pg_temp.run_bb_test('P12', '조회 전용 계정으로 시산표 조회', 'bb_reader', NULL, NULL,
    $$SELECT a.code, SUM(jl.debit_amount), SUM(jl.credit_amount) FROM acct.journal_lines AS jl JOIN acct.accounts AS a ON a.account_id = jl.account_id GROUP BY a.code$$);

-- 4. 새 제약조건 (Q1 결정)
SELECT pg_temp.run_bb_test('C01', '이미 있는 사업자등록번호로 사업자 추가', 'bb_app', '23505', 'uq_companies_business_no',
    $$INSERT INTO acct.companies (name, business_no) VALUES ('가나카페2', '111-11-11111')$$);
SELECT pg_temp.run_bb_test('C02', '같은 사업자에 같은 사업자등록번호 거래처 추가', 'bb_app', '23505', 'uq_partners_company_business_no',
    $$INSERT INTO acct.partners (company_id, name, business_no) VALUES (1, '가나로스터리 본점', '333-33-33333')$$);
SELECT pg_temp.run_bb_test('C03', '다른 사업자(다라학원)에 같은 사업자등록번호 거래처 추가', 'bb_app', NULL, NULL,
    $$INSERT INTO acct.partners (company_id, name, business_no) VALUES (2, '가나로스터리', '333-33-33333')$$,
    $$DELETE FROM acct.partners WHERE company_id = 2 AND business_no = '333-33-33333'$$);
SELECT pg_temp.run_bb_test('C04', '같은 사업자에 사업자등록번호 없는 거래처 두 곳', 'bb_app', NULL, NULL,
    $$INSERT INTO acct.partners (company_id, name, business_no) VALUES (1, '동네시장', NULL), (1, '동네마트', NULL)$$,
    $$DELETE FROM acct.partners WHERE name IN ('동네시장', '동네마트')$$);

-- 5. 업무 규칙: 09와 같은 저장 경로(bb_app, check_entry)로 실행한다
SELECT pg_temp.run_bb_test('T01', '마감된 11월에 전표 저장', 'bb_app', 'P0001', '열린 마감 기간이 없어',
    $$CREATE TEMP TABLE IF NOT EXISTS saved_entry (entry_id INTEGER) ON COMMIT DROP;
         WITH new_entry AS (
             INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
             SELECT company_id, 1, DATE '2026-11-28', '11월 추가 매입'
             FROM acct.fiscal_periods
             WHERE company_id = 1 AND year_month = '2026-11' AND is_closed = false
             RETURNING entry_id
         ),
         new_lines AS (
             INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
             SELECT e.entry_id, a.account_id, p.partner_id, v.debit_amount, v.credit_amount
             FROM new_entry AS e
             CROSS JOIN (VALUES
                ('153', NULL, 10000, 0),
                ('103', NULL, 0, 10000)
             ) AS v (account_code, partner_name, debit_amount, credit_amount)
             JOIN acct.accounts AS a ON a.code = v.account_code
             LEFT JOIN acct.partners AS p ON p.name = v.partner_name
         ),
         new_log AS (
             INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
             SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP FROM new_entry
         )
         INSERT INTO saved_entry (entry_id) SELECT entry_id FROM new_entry;
         SELECT acct.check_entry((SELECT entry_id FROM saved_entry))$$);
SELECT pg_temp.run_bb_test('T02', '12월 전표에 다라학원의 거래처 기록', 'bb_app', 'P0001', '다른 사업자의 거래처',
    $$INSERT INTO acct.partners (company_id, name) VALUES (2, '다라문구');
         CREATE TEMP TABLE IF NOT EXISTS saved_entry (entry_id INTEGER) ON COMMIT DROP;
         WITH new_entry AS (
             INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
             SELECT company_id, 1, DATE '2026-12-03', '문구 외상 매입'
             FROM acct.fiscal_periods
             WHERE company_id = 1 AND year_month = '2026-12' AND is_closed = false
             RETURNING entry_id
         ),
         new_lines AS (
             INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
             SELECT e.entry_id, a.account_id, p.partner_id, v.debit_amount, v.credit_amount
             FROM new_entry AS e
             CROSS JOIN (VALUES
                ('153', NULL, 50000, 0),
                ('251', '다라문구', 0, 50000)
             ) AS v (account_code, partner_name, debit_amount, credit_amount)
             JOIN acct.accounts AS a ON a.code = v.account_code
             LEFT JOIN acct.partners AS p ON p.name = v.partner_name
         ),
         new_log AS (
             INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
             SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP FROM new_entry
         )
         INSERT INTO saved_entry (entry_id) SELECT entry_id FROM new_entry;
         SELECT acct.check_entry((SELECT entry_id FROM saved_entry))$$);
SELECT pg_temp.run_bb_test('T03', '12월 전표 차대 불일치', 'bb_app', 'P0001', '차변과 대변 합계가 다릅니다',
    $$CREATE TEMP TABLE IF NOT EXISTS saved_entry (entry_id INTEGER) ON COMMIT DROP;
         WITH new_entry AS (
             INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
             SELECT company_id, 1, DATE '2026-12-03', '원두 외상 매입'
             FROM acct.fiscal_periods
             WHERE company_id = 1 AND year_month = '2026-12' AND is_closed = false
             RETURNING entry_id
         ),
         new_lines AS (
             INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
             SELECT e.entry_id, a.account_id, p.partner_id, v.debit_amount, v.credit_amount
             FROM new_entry AS e
             CROSS JOIN (VALUES
                ('153', NULL, 300000, 0),
                ('135', NULL, 30000, 0),
                ('251', '가나로스터리', 0, 300000)
             ) AS v (account_code, partner_name, debit_amount, credit_amount)
             JOIN acct.accounts AS a ON a.code = v.account_code
             LEFT JOIN acct.partners AS p ON p.name = v.partner_name
         ),
         new_log AS (
             INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
             SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP FROM new_entry
         )
         INSERT INTO saved_entry (entry_id) SELECT entry_id FROM new_entry;
         SELECT acct.check_entry((SELECT entry_id FROM saved_entry))$$);
SELECT pg_temp.run_bb_test('T04', '12월 전표 분개 1줄', 'bb_app', 'P0001', '2줄 미만',
    $$CREATE TEMP TABLE IF NOT EXISTS saved_entry (entry_id INTEGER) ON COMMIT DROP;
         WITH new_entry AS (
             INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
             SELECT company_id, 1, DATE '2026-12-03', '원재료 매입'
             FROM acct.fiscal_periods
             WHERE company_id = 1 AND year_month = '2026-12' AND is_closed = false
             RETURNING entry_id
         ),
         new_lines AS (
             INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
             SELECT e.entry_id, a.account_id, p.partner_id, v.debit_amount, v.credit_amount
             FROM new_entry AS e
             CROSS JOIN (VALUES
                ('153', NULL, 10000, 0)
             ) AS v (account_code, partner_name, debit_amount, credit_amount)
             JOIN acct.accounts AS a ON a.code = v.account_code
             LEFT JOIN acct.partners AS p ON p.name = v.partner_name
         ),
         new_log AS (
             INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
             SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP FROM new_entry
         )
         INSERT INTO saved_entry (entry_id) SELECT entry_id FROM new_entry;
         SELECT acct.check_entry((SELECT entry_id FROM saved_entry))$$);
SELECT pg_temp.run_bb_test('T05', '이미 역분개한 10월 임차료 전표를 다시 역분개', 'bb_app', '23505', 'uq_journal_entries_reversal',
    $$INSERT INTO acct.journal_entries (company_id, created_by, reversal_of_entry_id, entry_date, description) SELECT 1, 1, entry_id, DATE '2026-12-03', '두 번째 역분개' FROM acct.journal_entries WHERE description = '10월 임차료 지급'$$);
SELECT pg_temp.run_bb_test('T06', '원래 전표와 금액이 다른 역분개 (10/02 전표)', 'bb_app', 'P0001', '원래 전표와 반대로 같지 않습니다',
    $$CREATE TEMP TABLE IF NOT EXISTS saved_entry (entry_id INTEGER) ON COMMIT DROP;
         WITH original AS (
             SELECT entry_id FROM acct.journal_entries WHERE entry_date = DATE '2026-10-02' AND description = '원두 외상 매입'
         ),
         new_entry AS (
             INSERT INTO acct.journal_entries (company_id, created_by, reversal_of_entry_id, entry_date, description)
             SELECT 1, 1, entry_id, DATE '2026-12-03', '10/02 원두 매입 역분개' FROM original
             RETURNING entry_id, reversal_of_entry_id
         ),
         new_lines AS (
             INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
             SELECT n.entry_id, jl.account_id, jl.partner_id, jl.credit_amount / 10, jl.debit_amount / 10
             FROM new_entry AS n JOIN acct.journal_lines AS jl ON jl.entry_id = n.reversal_of_entry_id
         ),
         new_log AS (
             INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
             SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP FROM new_entry
         )
         INSERT INTO saved_entry (entry_id) SELECT entry_id FROM new_entry;
         SELECT acct.check_entry((SELECT entry_id FROM saved_entry))$$);
SELECT pg_temp.run_bb_test('T07', '열린 12월에 정상 전표 저장', 'bb_app', NULL, NULL,
    $$CREATE TEMP TABLE IF NOT EXISTS saved_entry (entry_id INTEGER) ON COMMIT DROP;
         WITH new_entry AS (
             INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
             SELECT company_id, 1, DATE '2026-12-03', '원두 외상 매입'
             FROM acct.fiscal_periods
             WHERE company_id = 1 AND year_month = '2026-12' AND is_closed = false
             RETURNING entry_id
         ),
         new_lines AS (
             INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
             SELECT e.entry_id, a.account_id, p.partner_id, v.debit_amount, v.credit_amount
             FROM new_entry AS e
             CROSS JOIN (VALUES
                ('153', NULL, 300000, 0),
                ('135', NULL, 30000, 0),
                ('251', '가나로스터리', 0, 330000)
             ) AS v (account_code, partner_name, debit_amount, credit_amount)
             JOIN acct.accounts AS a ON a.code = v.account_code
             LEFT JOIN acct.partners AS p ON p.name = v.partner_name
         ),
         new_log AS (
             INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at)
             SELECT entry_id, 1, '생성', CURRENT_TIMESTAMP FROM new_entry
         )
         INSERT INTO saved_entry (entry_id) SELECT entry_id FROM new_entry;
         SELECT acct.check_entry((SELECT entry_id FROM saved_entry))$$,
    $$DELETE FROM acct.entry_change_logs WHERE entry_id IN (SELECT entry_id FROM acct.journal_entries WHERE entry_date = DATE '2026-12-03');
         DELETE FROM acct.journal_lines WHERE entry_id IN (SELECT entry_id FROM acct.journal_entries WHERE entry_date = DATE '2026-12-03');
         DELETE FROM acct.journal_entries WHERE entry_date = DATE '2026-12-03'$$);

-- 6. 결과표
SELECT
    test_id,
    test_name,
    run_as,
    expected,
    expected_code,
    actual_code,
    result
FROM pg_temp.bb_final_results
ORDER BY
    CASE LEFT(test_id, 1) WHEN 'P' THEN 1 WHEN 'C' THEN 2 ELSE 3 END,
    test_id;

-- 7. 요약과 기준 데이터 확인
-- 예상: 전체 23, 통과 23, 확인 필요 0 / 거래처 2, 전표 12, 분개 29, 변경 기록 13, 증빙 5, 마감 기간 3, 지금 역할은 관리자
SELECT
    (SELECT COUNT(*) FROM pg_temp.bb_final_results) AS total_tests,
    (SELECT COUNT(*) FROM pg_temp.bb_final_results WHERE result = '통과') AS passed,
    (SELECT COUNT(*) FROM pg_temp.bb_final_results WHERE result = '확인 필요') AS need_check,
    (SELECT COUNT(*) FROM acct.partners) AS partners,
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.journal_lines) AS lines,
    (SELECT COUNT(*) FROM acct.entry_change_logs) AS logs,
    (SELECT COUNT(*) FROM acct.evidences) AS evidences,
    (SELECT COUNT(*) FROM acct.fiscal_periods) AS periods,
    current_user AS role_now;
```

### F-6. `12_performance_checks.sql`

```sql
-- BalanceBook 12 대량 데이터 인덱스 전후 비교
-- 실행 위치: balancebook 데이터베이스, 11_final_tests.sql 실행 후 (관리자 계정으로 실행)
-- 시작 상태: 전표 12장, 인덱스 idx_journal_lines_entry_id 있음(07)
-- 완료 상태: 대량 데이터는 ROLLBACK으로 모두 사라진다. 비교 결과에 따라 마지막에 인덱스 1개를 추가한다.
-- 근거: Chapter 10 답안 13~14번 (P10-Q01 전표 목록, P10-Q02 전표 상세, 운영 가정 사업자 100곳, 월 100장, 12개월)
--
-- 실행 방법: 파일 전체를 Alt + X로 한 번에 실행한다. 데이터를 넣는 데 몇 초 걸린다.
-- 한 트랜잭션 안에서 대량 데이터를 넣고 비교한 뒤 ROLLBACK하기 때문에 기준 데이터는 바뀌지 않는다.
-- 비교를 위해 트랜잭션 안에서 07의 인덱스를 잠시 지웠다가 다시 만든다. ROLLBACK하면 원래대로 돌아온다.

SELECT current_database();
SELECT version();  -- 실행 계획과 오류 코드는 버전마다 다를 수 있어서 버전을 같이 남긴다

BEGIN;

-- 1. 인덱스가 없는 상태로 만든다 (07에서 만든 인덱스를 이 트랜잭션 안에서만 지움)
DROP INDEX acct.idx_journal_lines_entry_id;

-- 2. 운영 가정 데이터: 사업자 100곳 x 전표 1,200장(1년) = 전표 120,000장, 분개 360,000줄
INSERT INTO acct.companies (name, business_no)
SELECT '대량시험 ' || lpad(g::TEXT, 3, '0'), 'BULK-' || lpad(g::TEXT, 3, '0')
FROM generate_series(1, 100) AS g;

INSERT INTO acct.journal_entries (company_id, created_by, entry_date, description)
SELECT c.company_id, 1, DATE '2026-01-01' + (g % 365), '대량시험 매입'
FROM acct.companies AS c
CROSS JOIN generate_series(1, 1200) AS g
WHERE c.business_no LIKE 'BULK-%';

INSERT INTO acct.journal_lines (entry_id, account_id, partner_id, debit_amount, credit_amount)
SELECT je.entry_id, a.account_id, NULL, v.debit_amount, v.credit_amount
FROM acct.journal_entries AS je
JOIN acct.companies AS c
    ON c.company_id = je.company_id
CROSS JOIN (VALUES
    ('153', 10000, 0),
    ('135', 1000, 0),
    ('251', 0, 11000)
) AS v (account_code, debit_amount, credit_amount)
JOIN acct.accounts AS a
    ON a.code = v.account_code
WHERE c.business_no LIKE 'BULK-%';

-- 통계를 새로 모아 실행 계획이 대량 데이터를 반영하게 한다.
ANALYZE acct.companies;
ANALYZE acct.journal_entries;
ANALYZE acct.journal_lines;

-- 비교할 대상: 대량시험 사업자 50번과 그 사업자의 첫 전표. 번호를 임시 테이블에 적어 두고 아래 조회에서 쓴다.
CREATE TEMP TABLE bulk_target ON COMMIT DROP AS
SELECT
    c.company_id,
    (SELECT MIN(je.entry_id) FROM acct.journal_entries AS je WHERE je.company_id = c.company_id) AS entry_id
FROM acct.companies AS c
WHERE c.business_no = 'BULK-050';

ANALYZE bulk_target;

SELECT * FROM bulk_target;

-- 데이터 규모. 예상: 사업자 102, 전표 120,012, 분개 360,029
SELECT
    (SELECT COUNT(*) FROM acct.companies) AS companies,
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.journal_lines) AS lines;

-- 3. 결과를 비교하려고 인덱스 전 결과를 임시 테이블에 저장한다 (트랜잭션이 끝나면 사라짐)
CREATE TEMP TABLE q01_before ON COMMIT DROP AS
SELECT je.entry_id, je.entry_date, COUNT(jl.line_id) AS line_count,
       SUM(jl.debit_amount) AS debit_total, SUM(jl.credit_amount) AS credit_total
FROM acct.journal_entries AS je
LEFT JOIN acct.journal_lines AS jl
    ON jl.entry_id = je.entry_id
WHERE je.company_id = (SELECT company_id FROM bulk_target)
  AND je.entry_date BETWEEN DATE '2026-10-01' AND DATE '2026-10-31'
GROUP BY je.entry_id, je.entry_date;

CREATE TEMP TABLE q02_before ON COMMIT DROP AS
SELECT jl.line_id, a.code, jl.debit_amount, jl.credit_amount
FROM acct.journal_lines AS jl
JOIN acct.accounts AS a
    ON a.account_id = jl.account_id
WHERE jl.entry_id = (SELECT entry_id FROM bulk_target);

-- 4. 인덱스 전 실행 계획
-- Q01 전표 목록: 사업자 한 곳의 10월 전표와 전표별 차대 합계 (120,000장 중 약 100장, 0.08%)
-- 예상: journal_entries Seq Scan, journal_lines Seq Scan
EXPLAIN (ANALYZE, BUFFERS)
SELECT je.entry_id, je.entry_date, je.description,
       COUNT(jl.line_id) AS line_count,
       SUM(jl.debit_amount) AS debit_total,
       SUM(jl.credit_amount) AS credit_total
FROM acct.journal_entries AS je
LEFT JOIN acct.journal_lines AS jl
    ON jl.entry_id = je.entry_id
WHERE je.company_id = (SELECT company_id FROM bulk_target)
  AND je.entry_date BETWEEN DATE '2026-10-01' AND DATE '2026-10-31'
GROUP BY je.entry_id, je.entry_date, je.description
ORDER BY je.entry_date, je.entry_id;

-- Q02 전표 상세: 전표 한 장의 분개 3줄 (360,000줄 중 3줄)
-- 예상: journal_lines Seq Scan
EXPLAIN (ANALYZE, BUFFERS)
SELECT jl.line_id, a.code, a.name, jl.debit_amount, jl.credit_amount
FROM acct.journal_lines AS jl
JOIN acct.accounts AS a
    ON a.account_id = jl.account_id
WHERE jl.entry_id = (SELECT entry_id FROM bulk_target)
ORDER BY jl.line_id;

-- 5. 인덱스 2개를 만든다
--    idx_journal_lines_entry_id: 07에서 만든 것과 같다 (Q01의 JOIN, Q02의 WHERE)
--    idx_journal_entries_company_date: Chapter 10에서 보류한 후보 (Q01의 사업자와 기간 조건)
CREATE INDEX idx_journal_lines_entry_id
    ON acct.journal_lines (entry_id);
CREATE INDEX idx_journal_entries_company_date
    ON acct.journal_entries (company_id, entry_date);

ANALYZE acct.journal_entries;
ANALYZE acct.journal_lines;

-- 6. 인덱스 후 실행 계획
-- 예상: Q01 Index Scan 또는 Bitmap Index Scan(idx_journal_entries_company_date) + idx_journal_lines_entry_id
EXPLAIN (ANALYZE, BUFFERS)
SELECT je.entry_id, je.entry_date, je.description,
       COUNT(jl.line_id) AS line_count,
       SUM(jl.debit_amount) AS debit_total,
       SUM(jl.credit_amount) AS credit_total
FROM acct.journal_entries AS je
LEFT JOIN acct.journal_lines AS jl
    ON jl.entry_id = je.entry_id
WHERE je.company_id = (SELECT company_id FROM bulk_target)
  AND je.entry_date BETWEEN DATE '2026-10-01' AND DATE '2026-10-31'
GROUP BY je.entry_id, je.entry_date, je.description
ORDER BY je.entry_date, je.entry_id;

-- 예상: Q02 Index Scan 또는 Bitmap Index Scan(idx_journal_lines_entry_id)
EXPLAIN (ANALYZE, BUFFERS)
SELECT jl.line_id, a.code, a.name, jl.debit_amount, jl.credit_amount
FROM acct.journal_lines AS jl
JOIN acct.accounts AS a
    ON a.account_id = jl.account_id
WHERE jl.entry_id = (SELECT entry_id FROM bulk_target)
ORDER BY jl.line_id;

-- 7. 인덱스는 결과를 바꾸면 안 된다. 인덱스 전후 결과의 차이를 센다. 예상: 행 수 같음, 차이 0 / 0
SELECT
    (SELECT COUNT(*) FROM q01_before) AS q01_rows_before,
    (SELECT COUNT(*) FROM (
        SELECT je.entry_id, je.entry_date, COUNT(jl.line_id),
               SUM(jl.debit_amount), SUM(jl.credit_amount)
        FROM acct.journal_entries AS je
        LEFT JOIN acct.journal_lines AS jl ON jl.entry_id = je.entry_id
        WHERE je.company_id = (SELECT company_id FROM bulk_target)
          AND je.entry_date BETWEEN DATE '2026-10-01' AND DATE '2026-10-31'
        GROUP BY je.entry_id, je.entry_date
    ) AS t) AS q01_rows_after,
    (SELECT COUNT(*) FROM (
        (SELECT * FROM q01_before
         EXCEPT
         SELECT je.entry_id, je.entry_date, COUNT(jl.line_id),
                SUM(jl.debit_amount), SUM(jl.credit_amount)
         FROM acct.journal_entries AS je
         LEFT JOIN acct.journal_lines AS jl ON jl.entry_id = je.entry_id
         WHERE je.company_id = (SELECT company_id FROM bulk_target)
           AND je.entry_date BETWEEN DATE '2026-10-01' AND DATE '2026-10-31'
         GROUP BY je.entry_id, je.entry_date)
    ) AS t) AS q01_diff,
    (SELECT COUNT(*) FROM (
        (SELECT * FROM q02_before
         EXCEPT
         SELECT jl.line_id, a.code, jl.debit_amount, jl.credit_amount
         FROM acct.journal_lines AS jl
         JOIN acct.accounts AS a ON a.account_id = jl.account_id
         WHERE jl.entry_id = (SELECT entry_id FROM bulk_target))
    ) AS t) AS q02_diff;

-- 8. 인덱스 크기: 쓰기와 저장 비용도 함께 본다
SELECT
    indexrelname AS index_name,
    pg_size_pretty(pg_relation_size(indexrelid)) AS index_size
FROM pg_stat_user_indexes
WHERE schemaname = 'acct'
  AND indexrelname IN ('idx_journal_lines_entry_id', 'idx_journal_entries_company_date');

-- 9. 대량 데이터와 이 트랜잭션의 인덱스 변경을 모두 되돌린다.
ROLLBACK;

-- 10. 비교 결과에 따라 idx_journal_entries_company_date를 실제로 적용한다.
--     전표 목록은 사업자와 기간으로 찾는 화면이라 사업자가 늘수록 가장 자주, 가장 넓게 읽는 조회다.
CREATE INDEX IF NOT EXISTS idx_journal_entries_company_date
    ON acct.journal_entries (company_id, entry_date);

-- 최종 확인. 예상: 전표 12장, 사업자 2곳, 업무 인덱스 2개
SELECT
    (SELECT COUNT(*) FROM acct.journal_entries) AS entries,
    (SELECT COUNT(*) FROM acct.companies) AS companies,
    (SELECT string_agg(indexname, ', ' ORDER BY indexname) FROM pg_indexes
     WHERE schemaname = 'acct' AND indexname LIKE 'idx_%') AS business_indexes;
```

### F-7. `13_completion_gate.sql`

```sql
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
```

### F-8. `14_daehan_setup.sql`

```sql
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
```

### F-9. `15_audit_queries.sql`

```sql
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
```

### F-10. `16_self_approval_rule.sql`

```sql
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
```

### F-11. `17_final_gate.sql`

```sql
-- BalanceBook 17 최종 검증표 (㈜대한 추가 후)
-- 실행 위치: balancebook 데이터베이스, 14, python/load_daehan.py, 15, 16 실행 후
-- 시작 상태: 사업자 3곳, 전표 477장 (가나카페 12 + ㈜대한 465), 자기 승인 차단 CHECK 추가
-- 완료 상태: 데이터는 바뀌지 않음. 검증표 1개와 요약 1개를 조회함
-- 13_completion_gate.sql은 14 이전 상태의 검증표다. 이 파일은 13의 F01~F35를 지금 상태에 맞게 고치고
-- ㈜대한, VIEW, 자기 승인 규칙을 확인하는 F36~F46을 더했다.
-- F01~F35에서 기대값이 바뀐 것: F03, F04 (FK 16), F06 (CHECK 6), F13~F20, F22 (행 수). F21, F23~F35는 13과 같다.
-- 검증 목록을 임시 VIEW로 한 번만 쓰고, 검증표와 요약이 같은 목록을 읽는다.

SELECT current_database();
SELECT version();

CREATE OR REPLACE TEMP VIEW final_checks AS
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
    SELECT 'F03', 'FOREIGN KEY 수 (14에서 승인자 FK 추가)', 16::NUMERIC,
           (SELECT COUNT(*) FROM pg_constraint AS con JOIN pg_namespace AS n ON n.oid = con.connamespace WHERE n.nspname = 'acct' AND con.contype = 'f')::NUMERIC
    UNION ALL
    SELECT 'F04', 'ON DELETE RESTRICT인 FK 수', 16::NUMERIC,
           (SELECT COUNT(*) FROM pg_constraint AS con JOIN pg_namespace AS n ON n.oid = con.connamespace WHERE n.nspname = 'acct' AND con.contype = 'f' AND con.confdeltype = 'r')::NUMERIC
    UNION ALL
    SELECT 'F05', 'UNIQUE 수 (중간 5개 + 사업자등록번호 2개)', 7::NUMERIC,
           (SELECT COUNT(*) FROM pg_constraint AS con JOIN pg_namespace AS n ON n.oid = con.connamespace WHERE n.nspname = 'acct' AND con.contype = 'u')::NUMERIC
    UNION ALL
    SELECT 'F06', 'CHECK 수 (16에서 자기 승인 차단 추가)', 6::NUMERIC,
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
    SELECT 'F13', 'companies 행 수 (가나카페, 다라학원, ㈜대한)', 3::NUMERIC,
           (SELECT COUNT(*) FROM acct.companies)::NUMERIC
    UNION ALL
    SELECT 'F14', 'users 행 수 (2 + ㈜대한 8)', 10::NUMERIC,
           (SELECT COUNT(*) FROM acct.users)::NUMERIC
    UNION ALL
    SELECT 'F15', 'company_users 행 수 (3 + ㈜대한 8)', 11::NUMERIC,
           (SELECT COUNT(*) FROM acct.company_users)::NUMERIC
    UNION ALL
    SELECT 'F16', 'accounts 행 수 (9 + ㈜대한 16)', 25::NUMERIC,
           (SELECT COUNT(*) FROM acct.accounts)::NUMERIC
    UNION ALL
    SELECT 'F17', 'partners 행 수 (2 + ㈜대한 29)', 31::NUMERIC,
           (SELECT COUNT(*) FROM acct.partners)::NUMERIC
    UNION ALL
    SELECT 'F18', 'fiscal_periods 행 수 (3 + ㈜대한 12)', 15::NUMERIC,
           (SELECT COUNT(*) FROM acct.fiscal_periods)::NUMERIC
    UNION ALL
    SELECT 'F19', 'journal_entries 행 수 (12 + ㈜대한 465)', 477::NUMERIC,
           (SELECT COUNT(*) FROM acct.journal_entries)::NUMERIC
    UNION ALL
    SELECT 'F20', 'journal_lines 행 수 (29 + ㈜대한 930)', 959::NUMERIC,
           (SELECT COUNT(*) FROM acct.journal_lines)::NUMERIC
    UNION ALL
    SELECT 'F21', 'evidences 행 수', 5::NUMERIC,
           (SELECT COUNT(*) FROM acct.evidences)::NUMERIC
    UNION ALL
    SELECT 'F22', 'entry_change_logs 행 수 (13 + ㈜대한 생성 기록 465)', 478::NUMERIC,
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
    UNION ALL
    SELECT 'F36', '분개 테스트용 VIEW acct.entry_overview', 1::NUMERIC,
           (SELECT COUNT(*) FROM information_schema.views WHERE table_schema = 'acct' AND table_name = 'entry_overview')::NUMERIC
    UNION ALL
    SELECT 'F37', '자기 승인 차단 CHECK (새 입력만 검사, NOT VALID)', 1::NUMERIC,
           (SELECT COUNT(*) FROM pg_constraint WHERE conname = 'chk_journal_entries_not_self_approved' AND NOT convalidated)::NUMERIC
    UNION ALL
    SELECT 'F38', '㈜대한 전표 수', 465::NUMERIC,
           (SELECT COUNT(*) FROM acct.journal_entries WHERE company_id = (SELECT company_id FROM acct.companies WHERE name = '㈜대한'))::NUMERIC
    UNION ALL
    SELECT 'F39', '㈜대한 분개 줄 수', 930::NUMERIC,
           (SELECT COUNT(*) FROM acct.journal_lines AS jl JOIN acct.journal_entries AS je ON je.entry_id = jl.entry_id
        WHERE je.company_id = (SELECT company_id FROM acct.companies WHERE name = '㈜대한'))::NUMERIC
    UNION ALL
    SELECT 'F40', '㈜대한 차변 합계', 30919683000::NUMERIC,
           (SELECT SUM(jl.debit_amount) FROM acct.journal_lines AS jl JOIN acct.journal_entries AS je ON je.entry_id = jl.entry_id
        WHERE je.company_id = (SELECT company_id FROM acct.companies WHERE name = '㈜대한'))::NUMERIC
    UNION ALL
    SELECT 'F41', '㈜대한 대변 합계', 30919683000::NUMERIC,
           (SELECT SUM(jl.credit_amount) FROM acct.journal_lines AS jl JOIN acct.journal_entries AS je ON je.entry_id = jl.entry_id
        WHERE je.company_id = (SELECT company_id FROM acct.companies WHERE name = '㈜대한'))::NUMERIC
    UNION ALL
    SELECT 'F42', '승인자가 그 사업자의 사용자가 아닌 전표 수', 0::NUMERIC,
           (SELECT COUNT(*) FROM acct.journal_entries AS je
        WHERE je.approved_by IS NOT NULL
          AND NOT EXISTS (SELECT 1 FROM acct.company_users AS cu WHERE cu.company_id = je.company_id AND cu.user_id = je.approved_by))::NUMERIC
    UNION ALL
    SELECT 'F43', '㈜대한 결산일 이후 입력 전표 수', 8::NUMERIC,
           (SELECT COUNT(*) FROM acct.entry_overview WHERE company_id = (SELECT company_id FROM acct.companies WHERE name = '㈜대한')
          AND entry_date <= DATE '2026-12-31' AND input_date >= DATE '2027-01-01')::NUMERIC
    UNION ALL
    SELECT 'F44', '㈜대한 주말 입력 전표 수', 6::NUMERIC,
           (SELECT COUNT(*) FROM acct.entry_overview WHERE company_id = (SELECT company_id FROM acct.companies WHERE name = '㈜대한')
          AND EXTRACT(ISODOW FROM input_date) IN (6, 7))::NUMERIC
    UNION ALL
    SELECT 'F45', '㈜대한 자기 승인 전표 수 (규칙 추가 전 데이터, 그대로 둠)', 5::NUMERIC,
           (SELECT COUNT(*) FROM acct.journal_entries WHERE company_id = (SELECT company_id FROM acct.companies WHERE name = '㈜대한') AND approved_by = created_by)::NUMERIC
    UNION ALL
    SELECT 'F46', '㈜대한 2026년 12월 제품매출', 1043769900::NUMERIC,
           (SELECT SUM(jl.credit_amount - jl.debit_amount) FROM acct.journal_lines AS jl
        JOIN acct.journal_entries AS je ON je.entry_id = jl.entry_id
        JOIN acct.accounts AS a ON a.account_id = jl.account_id
        WHERE je.company_id = (SELECT company_id FROM acct.companies WHERE name = '㈜대한') AND a.code = '404'
          AND je.entry_date BETWEEN DATE '2026-12-01' AND DATE '2026-12-31')::NUMERIC

) AS checks;

-- 검증표. 예상: 46행 모두 통과
SELECT check_id, check_name, expected, actual, result
FROM final_checks
ORDER BY check_id;

-- 요약. 예상: 전체 46, 통과 46, 확인 필요 0
SELECT
    COUNT(*) AS total_checks,
    SUM(CASE WHEN result = '통과' THEN 1 ELSE 0 END) AS passed,
    SUM(CASE WHEN result = '확인 필요' THEN 1 ELSE 0 END) AS need_check
FROM final_checks;
```

### F-12. `python/balancebook_check.py`

```python
"""
BalanceBook 장부를 Python으로 읽어 SQL 보고서와 pandas 재계산을 맞춰 보고,
월별 손익과 보통예금 잔액 그래프를 그린다.

하는 일
  1. PostgreSQL(balancebook)에 접속한다. 읽기 전용 트랜잭션 + bb_reader 역할로만 읽는다.
  2. 10_final_queries.sql의 R01(시산표), R03(월별 손익), R04(보통예금 원장)를 그대로 실행한다.
  3. 같은 숫자를 SQL 없이 분개 원본(journal_lines)만 가져와 pandas로 다시 계산한다.
  4. 두 결과를 한 행씩 맞춰 보고 일치 여부를 출력한다.
  5. 그래프를 output/balancebook_chart.png로 저장한다.

실행: python balancebook_check.py   (비밀번호는 실행할 때 입력, 파일에 저장하지 않음)
"""
from getpass import getpass
from pathlib import Path

import matplotlib.dates as mdates
import matplotlib.pyplot as plt
import pandas as pd
import psycopg
from matplotlib import font_manager
from matplotlib.ticker import FuncFormatter

DB = {"host": "localhost", "port": 5432, "dbname": "balancebook", "user": "postgres"}
COMPANY_ID = 1                 # 가나카페
TB_DATE = "2026-11-30"         # 시산표 기준일
OUTPUT_DIR = Path(__file__).parent / "output"

# 분개 원본: 가나카페의 모든 분개 줄. pandas 재계산은 이것 하나만 쓴다.
LINES_SQL = """
SELECT je.entry_id, jl.line_id, je.entry_date, a.code, a.name AS account_name,
       a.account_type, jl.debit_amount, jl.credit_amount
FROM acct.journal_lines AS jl
JOIN acct.journal_entries AS je ON je.entry_id = jl.entry_id
JOIN acct.accounts AS a ON a.account_id = jl.account_id
WHERE je.company_id = %(company)s
ORDER BY je.entry_date, je.entry_id, jl.line_id
"""

# R01 시산표 (10_final_queries.sql과 같은 식)
TB_SQL = """
SELECT a.code, a.name AS account_name,
       SUM(jl.debit_amount) AS debit_total,
       SUM(jl.credit_amount) AS credit_total,
       CASE WHEN SUM(jl.debit_amount) > SUM(jl.credit_amount)
            THEN SUM(jl.debit_amount) - SUM(jl.credit_amount) ELSE 0 END AS debit_balance,
       CASE WHEN SUM(jl.credit_amount) > SUM(jl.debit_amount)
            THEN SUM(jl.credit_amount) - SUM(jl.debit_amount) ELSE 0 END AS credit_balance
FROM acct.journal_lines AS jl
JOIN acct.journal_entries AS je ON je.entry_id = jl.entry_id
JOIN acct.accounts AS a ON a.account_id = jl.account_id
WHERE je.company_id = %(company)s AND je.entry_date <= %(tb_date)s
GROUP BY a.account_id, a.code, a.name
ORDER BY a.code
"""

# R03 월별 손익 (10월, 11월)
MONTHLY_SQL = """
SELECT to_char(je.entry_date, 'YYYY-MM') AS year_month,
       SUM(CASE WHEN a.account_type = '수익' THEN jl.credit_amount - jl.debit_amount ELSE 0 END) AS revenue,
       SUM(CASE WHEN a.account_type = '비용' THEN jl.debit_amount - jl.credit_amount ELSE 0 END) AS expense
FROM acct.journal_lines AS jl
JOIN acct.journal_entries AS je ON je.entry_id = jl.entry_id
JOIN acct.accounts AS a ON a.account_id = jl.account_id
WHERE je.company_id = %(company)s
  AND je.entry_date BETWEEN DATE '2026-10-01' AND DATE '2026-11-30'
GROUP BY to_char(je.entry_date, 'YYYY-MM')
ORDER BY year_month
"""

# R04 보통예금 원장, 누적 잔액은 서브쿼리 (맞춰 보려고 line_id만 더 꺼낸다)
BANK_SQL = """
SELECT jl.line_id, je.entry_date, je.description,
       (SELECT SUM(l2.debit_amount - l2.credit_amount)
        FROM acct.journal_lines AS l2
        JOIN acct.journal_entries AS e2 ON e2.entry_id = l2.entry_id
        WHERE e2.company_id = je.company_id
          AND l2.account_id = jl.account_id
          AND (e2.entry_date, e2.entry_id, l2.line_id) <= (je.entry_date, je.entry_id, jl.line_id)
       ) AS running_balance
FROM acct.journal_lines AS jl
JOIN acct.journal_entries AS je ON je.entry_id = jl.entry_id
JOIN acct.accounts AS a ON a.account_id = jl.account_id
WHERE je.company_id = %(company)s AND a.code = '103'
ORDER BY je.entry_date, je.entry_id, jl.line_id
"""


def query(conn, sql, params=None):
    """SQL을 실행해 결과를 DataFrame으로 돌려준다."""
    with conn.cursor() as cur:
        cur.execute(sql, params)
        columns = [col.name for col in cur.description]
        return pd.DataFrame(cur.fetchall(), columns=columns)


def to_int(df, columns):
    """NUMERIC(Decimal) 금액을 정수로 바꾼다. 원 단위라 소수점이 없다."""
    for col in columns:
        df[col] = df[col].astype("int64")
    return df


def compare(title, sql_df, py_df, key, columns):
    """SQL 결과와 pandas 결과를 key로 맞붙여 columns가 모두 같은지 본다."""
    merged = sql_df.merge(py_df, on=key, how="outer", suffixes=("_sql", "_py"), indicator=True)
    same = merged["_merge"].eq("both")
    for col in columns:
        same &= merged[f"{col}_sql"].eq(merged[f"{col}_py"])
    print(f"[{title}] {int(same.sum())}/{len(merged)}행 일치 → {'일치' if same.all() else '불일치 있음'}")
    if not same.all():
        print(merged[~same])
    return bool(same.all())


def main():
    pd.set_option("display.unicode.east_asian_width", True)
    pd.set_option("display.width", 120)
    params = {"company": COMPANY_ID, "tb_date": TB_DATE}

    password = getpass("postgres 비밀번호: ")
    with psycopg.connect(**DB, password=password) as conn:
        conn.read_only = True                         # BEGIN READ ONLY와 같다
        conn.execute("SET LOCAL ROLE bb_reader")      # 읽기 전용 역할로 바꾼다
        print(query(conn, "SELECT current_user AS role_now, "
                          "current_setting('transaction_read_only') AS read_only").to_string(index=False))

        lines = query(conn, LINES_SQL, params)
        tb_sql = query(conn, TB_SQL, params)
        monthly_sql = query(conn, MONTHLY_SQL, params)
        bank_sql = query(conn, BANK_SQL, params)
        conn.rollback()                               # 읽기만 했으니 ROLLBACK으로 끝낸다

    amounts = ["debit_amount", "credit_amount"]
    to_int(lines, amounts)
    lines["entry_date"] = pd.to_datetime(lines["entry_date"])
    to_int(tb_sql, ["debit_total", "credit_total", "debit_balance", "credit_balance"])
    to_int(monthly_sql, ["revenue", "expense"])
    to_int(bank_sql, ["running_balance"])
    print(f"\n분개 원본 {lines['entry_id'].nunique()}건, {len(lines)}줄을 pandas로 읽었다.\n")

    # 1. 시산표: 계정과목별로 차변·대변을 더하고 큰 쪽에 잔액을 둔다
    tb_lines = lines[lines["entry_date"] <= TB_DATE]
    tb_py = (tb_lines.groupby(["code", "account_name"], as_index=False)[amounts].sum()
             .rename(columns={"debit_amount": "debit_total", "credit_amount": "credit_total"}))
    diff = tb_py["debit_total"] - tb_py["credit_total"]
    tb_py["debit_balance"] = diff.clip(lower=0)
    tb_py["credit_balance"] = (-diff).clip(lower=0)
    tb_cols = ["debit_total", "credit_total", "debit_balance", "credit_balance"]
    ok_tb = compare("R01 시산표", tb_sql, tb_py.drop(columns="account_name"), "code", tb_cols)
    print(tb_py.to_string(index=False))
    print(f"차변 합계 {tb_py['debit_total'].sum():,} / 대변 합계 {tb_py['credit_total'].sum():,}, "
          f"차변 잔액 {tb_py['debit_balance'].sum():,} / 대변 잔액 {tb_py['credit_balance'].sum():,}\n")

    # 2. 월별 손익: 수익은 대변-차변, 비용은 차변-대변
    pl = lines[(lines["entry_date"] >= "2026-10-01") & (lines["entry_date"] <= "2026-11-30")].copy()
    pl["year_month"] = pl["entry_date"].dt.strftime("%Y-%m")
    pl["revenue"] = (pl["credit_amount"] - pl["debit_amount"]).where(pl["account_type"] == "수익", 0)
    pl["expense"] = (pl["debit_amount"] - pl["credit_amount"]).where(pl["account_type"] == "비용", 0)
    monthly_py = pl.groupby("year_month", as_index=False)[["revenue", "expense"]].sum()
    monthly_py["profit"] = monthly_py["revenue"] - monthly_py["expense"]
    ok_pl = compare("R03 월별 손익", monthly_sql, monthly_py, "year_month", ["revenue", "expense"])
    print(monthly_py.to_string(index=False), "\n")

    # 3. 보통예금 누적 잔액: 날짜·전표·줄 순서로 (차변-대변)을 누적한다
    bank_py = lines[lines["code"] == "103"].copy()
    bank_py["running_balance"] = (bank_py["debit_amount"] - bank_py["credit_amount"]).cumsum()
    ok_bank = compare("R04 보통예금 누적 잔액", bank_sql,
                      bank_py[["line_id", "running_balance"]], "line_id", ["running_balance"])
    print(f"마지막 잔액 {bank_py['running_balance'].iloc[-1]:,}원\n")

    print("교차 검증 결과:", "세 보고서 모두 일치" if (ok_tb and ok_pl and ok_bank) else "확인 필요")
    draw_chart(monthly_py, bank_py)


def use_korean_font():
    names = {f.name for f in font_manager.fontManager.ttflist}
    for name in ["Malgun Gothic", "AppleGothic", "NanumGothic", "Noto Sans CJK KR"]:
        if name in names:
            plt.rcParams["font.family"] = name
            break
    plt.rcParams["axes.unicode_minus"] = False


def draw_chart(monthly, bank):
    use_korean_font()
    won = FuncFormatter(lambda v, _: f"{v:,.0f}")
    blue, orange, ink, muted, grid = "#257de0", "#f47230", "#191919", "#666666", "#e6e6e6"

    fig, (left, right) = plt.subplots(1, 2, figsize=(10, 4), gridspec_kw={"width_ratios": [1, 1.4]})

    # 왼쪽: 월별 수익·비용 막대, 막대 위에 금액, 월 이름 아래에 이익
    x = range(len(monthly))
    width = 0.36
    rev = left.bar([i - width / 2 - 0.01 for i in x], monthly["revenue"], width, color=blue, label="수익")
    exp = left.bar([i + width / 2 + 0.01 for i in x], monthly["expense"], width, color=orange, label="비용")
    for bars in (rev, exp):
        for bar in bars:
            left.annotate(f"{bar.get_height():,.0f}", (bar.get_x() + bar.get_width() / 2, bar.get_height()),
                          xytext=(0, 3), textcoords="offset points", ha="center", fontsize=8, color=ink)
    left.set_xticks(list(x))
    left.set_xticklabels([f"{int(m[5:])}월\n이익 {p:,.0f}" for m, p in zip(monthly["year_month"], monthly["profit"])],
                         fontsize=9, color=ink)
    left.set_title("월별 수익과 비용 (원)", fontsize=11, loc="left", color=ink)
    left.legend(frameon=False, fontsize=9, loc="upper left")

    # 오른쪽: 보통예금 그날 마지막 잔액, 거래가 있는 날마다 계단처럼 바뀐다
    daily = bank.groupby("entry_date", as_index=False)["running_balance"].last()
    right.step(daily["entry_date"], daily["running_balance"], where="post", color=blue, linewidth=2)
    right.plot(daily["entry_date"], daily["running_balance"], "o", color=blue, markersize=6,
               markeredgecolor="white", markeredgewidth=1.5)
    last = daily.iloc[-1]
    right.annotate(f"{last['running_balance']:,.0f}", (last["entry_date"], last["running_balance"]),
                   xytext=(6, 0), textcoords="offset points", va="center", fontsize=8, color=ink)
    right.set_title("보통예금 일별 잔액 (원)", fontsize=11, loc="left", color=ink)
    right.tick_params(axis="x", labelsize=8)
    right.xaxis.set_major_formatter(mdates.DateFormatter("%m-%d"))

    for ax in (left, right):
        ax.yaxis.set_major_formatter(won)
        ax.tick_params(axis="y", labelsize=8, colors=muted)
        ax.grid(axis="y", color=grid, linewidth=0.8)
        ax.set_axisbelow(True)
        for side in ("top", "right"):
            ax.spines[side].set_visible(False)
        for side in ("left", "bottom"):
            ax.spines[side].set_color("#bdbdbd")
    left.set_ylim(0, monthly[["revenue", "expense"]].to_numpy().max() * 1.15)

    fig.suptitle("가나카페, 2026년 11월 말까지 (BalanceBook 분개 원본을 pandas로 다시 계산)",
                 fontsize=10, color=muted, x=0.01, ha="left")
    fig.tight_layout()
    OUTPUT_DIR.mkdir(exist_ok=True)
    path = OUTPUT_DIR / "balancebook_chart.png"
    fig.savefig(path, dpi=200)
    print(f"그래프 저장: {path}")


if __name__ == "__main__":
    main()
```

### F-13. `python/load_daehan.py`

```python
"""
가상 회사 ㈜대한의 2026년 분개장(CSV)을 BalanceBook에 넣고, 넣은 결과를 CSV와 맞춰 본다.

하는 일
  1. 넣기 전에 CSV를 pandas로 점검한다. 전표마다 2줄인지, 차변과 대변 합계가 같은지,
     계정코드와 입력자, 승인자가 DB에 있는지 확인한다.
  2. 서비스 계정 bb_app으로 거래처 29곳과 전표 465장을 넣는다. 전표마다 09와 같이
     전표 → 분개 → 생성 기록(입력일자)을 넣고 acct.check_entry로 검사한다.
     이관 전체를 한 트랜잭션으로 묶어서, 한 장이라도 검사에 걸리면 465장 모두 취소된다.
  3. 조회 전용 계정 bb_reader로 DB에 들어간 결과를 다시 읽어 CSV와 계정과목별로 맞춰 본다.

실행 순서: database/14_daehan_setup.sql → python load_daehan.py → database/15_audit_queries.sql
"""
from datetime import datetime, timedelta, timezone
from getpass import getpass
from pathlib import Path

import pandas as pd
import psycopg

DB = {"host": "localhost", "port": 5432, "dbname": "balancebook", "user": "postgres"}
CSV = Path(__file__).parent / "data" / "daehan_journal_2026.csv"
COMPANY = "㈜대한"
KST = timezone(timedelta(hours=9))


def check_csv(df):
    """넣기 전 점검. 문제가 있으면 DB에 접속하지 않고 멈춘다."""
    per_entry = df.groupby("전표번호").agg(lines=("차변", "size"), debit=("차변", "sum"), credit=("대변", "sum"))
    one_side = ((df["차변"] > 0) & (df["대변"] == 0)) | ((df["차변"] == 0) & (df["대변"] > 0))
    problems = {
        "2줄이 아닌 전표": int((per_entry["lines"] != 2).sum()),
        "차대가 다른 전표": int((per_entry["debit"] != per_entry["credit"]).sum()),
        "차변과 대변 중 한쪽에만 금액이 있지 않은 줄": int((~one_side).sum()),
    }
    print(f"CSV: {len(df)}줄, 전표 {len(per_entry)}장, 차변 합계 {df['차변'].sum():,}, 대변 합계 {df['대변'].sum():,}")
    print("넣기 전 점검:", problems)
    if any(problems.values()):
        raise SystemExit("CSV에 문제가 있어 멈춘다.")


def main():
    df = pd.read_csv(CSV, dtype={"계정코드": str, "거래처": str})
    df["code"] = df["계정코드"].str[:3]          # 10300 → 103
    check_csv(df)

    password = getpass("postgres 비밀번호: ")
    with psycopg.connect(**DB, password=password) as conn:
        # 준비 상태 확인: 14를 실행했고, 아직 넣지 않았는지
        row = conn.execute("SELECT company_id FROM acct.companies WHERE name = %s", (COMPANY,)).fetchone()
        if row is None:
            raise SystemExit("14_daehan_setup.sql을 먼저 실행하세요.")
        company_id = row[0]
        if conn.execute("SELECT COUNT(*) FROM acct.journal_entries WHERE company_id = %s",
                        (company_id,)).fetchone()[0] > 0:
            raise SystemExit("㈜대한 전표가 이미 있다. 두 번 넣지 않는다.")
        accounts = dict(conn.execute("SELECT code, account_id FROM acct.accounts").fetchall())
        users = dict(conn.execute(
            "SELECT u.name, u.user_id FROM acct.users AS u "
            "JOIN acct.company_users AS cu ON cu.user_id = u.user_id WHERE cu.company_id = %s",
            (company_id,)).fetchall())
        missing = (set(df["code"]) - set(accounts)) | (set(df["입력자"]) | set(df["승인자"])) - set(users)
        if missing:
            raise SystemExit(f"DB에 없는 계정코드나 사용자: {sorted(missing)}")
        conn.rollback()

        # 이관: 한 트랜잭션, 서비스 계정
        with conn.transaction():
            conn.execute("SET LOCAL ROLE bb_app")
            # 이관하는 동안 ㈜대한의 마감 기간 12개가 마감되지 않게 잠근다
            open_months = {m for (m,) in conn.execute(
                "SELECT year_month FROM acct.fiscal_periods "
                "WHERE company_id = %s AND is_closed = false FOR UPDATE", (company_id,)).fetchall()}

            partners = {}
            for name in sorted(df["거래처"].dropna().unique()):
                partners[name] = conn.execute(
                    "INSERT INTO acct.partners (company_id, name) VALUES (%s, %s) RETURNING partner_id",
                    (company_id, name)).fetchone()[0]

            for no, g in df.groupby("전표번호", sort=False):
                first = g.iloc[0]
                if first["전표일자"][:7] not in open_months:
                    raise SystemExit(f"{no}: 전표일자의 달이 열린 마감 기간이 아니다.")
                entry_id = conn.execute(
                    "INSERT INTO acct.journal_entries "
                    "(company_id, created_by, approved_by, entry_date, description) "
                    "VALUES (%s, %s, %s, %s, %s) RETURNING entry_id",
                    (company_id, users[first["입력자"]], users[first["승인자"]],
                     first["전표일자"], f"{no} {first['적요']}")).fetchone()[0]
                with conn.cursor() as cur:
                    cur.executemany(
                        "INSERT INTO acct.journal_lines "
                        "(entry_id, account_id, partner_id, debit_amount, credit_amount) "
                        "VALUES (%s, %s, %s, %s, %s)",
                        [(entry_id, accounts[r.code], partners.get(r.거래처) if pd.notna(r.거래처) else None,
                          int(r.차변), int(r.대변)) for r in g.itertuples()])
                # 입력일자는 생성 기록의 시각으로 남긴다 (한국 시간 0시)
                input_at = datetime.strptime(first["입력일자"], "%Y-%m-%d").replace(tzinfo=KST)
                conn.execute(
                    "INSERT INTO acct.entry_change_logs (entry_id, user_id, action, changed_at) "
                    "VALUES (%s, %s, '생성', %s)", (entry_id, users[first["입력자"]], input_at))
                conn.execute("SELECT acct.check_entry(%s)", (entry_id,))
        print(f"이관 완료: 거래처 {len(partners)}곳, 전표 {df['전표번호'].nunique()}장 COMMIT")

        # 넣은 결과를 조회 전용 계정으로 다시 읽어 CSV와 맞춰 본다
        conn.read_only = True
        conn.execute("SET LOCAL ROLE bb_reader")
        db = pd.DataFrame(conn.execute(
            "SELECT a.code, SUM(jl.debit_amount)::bigint AS debit, SUM(jl.credit_amount)::bigint AS credit, "
            "COUNT(*) AS lines FROM acct.journal_lines AS jl "
            "JOIN acct.journal_entries AS e ON e.entry_id = jl.entry_id "
            "JOIN acct.accounts AS a ON a.account_id = jl.account_id "
            "WHERE e.company_id = %s GROUP BY a.code", (company_id,)).fetchall(),
            columns=["code", "debit", "credit", "lines"])
        counts = conn.execute(
            "SELECT current_user AS role_now, COUNT(DISTINCT e.entry_id) AS entries, COUNT(*) AS lines "
            "FROM acct.journal_entries AS e "
            "JOIN acct.journal_lines AS jl ON jl.entry_id = e.entry_id WHERE e.company_id = %s",
            (company_id,)).fetchone()
        conn.rollback()

    csv = df.groupby("code", as_index=False).agg(debit=("차변", "sum"), credit=("대변", "sum"), lines=("차변", "size"))
    merged = csv.merge(db, on="code", how="outer", suffixes=("_csv", "_db"))
    same = (merged["debit_csv"].eq(merged["debit_db"]) & merged["credit_csv"].eq(merged["credit_db"])
            & merged["lines_csv"].eq(merged["lines_db"]))
    print(f"\n조회 계정 {counts[0]}: DB의 ㈜대한 전표 {counts[1]}장, 분개 {counts[2]}줄")
    print(f"[계정과목별 CSV와 DB] {int(same.sum())}/{len(merged)}개 일치 → {'일치' if same.all() else '불일치 있음'}")
    print(f"DB 차변 합계 {db['debit'].sum():,} / 대변 합계 {db['credit'].sum():,}")
    if not same.all():
        print(merged[~same])


if __name__ == "__main__":
    main()
```

### F-14. `python/requirements.txt`

```text
psycopg[binary]>=3.2
pandas>=2.2
matplotlib>=3.9
```
