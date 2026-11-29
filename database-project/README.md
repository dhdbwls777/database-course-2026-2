# BalanceBook — 소규모 사업자용 복식부기 회계 관리 서비스

> 2026-2 데이터베이스 프로젝트: 간이 ERP 회계 모듈

거래를 복식부기 전표로 기록하고, 차변·대변 합계가 맞지 않는 전표는 제약조건과 트랜잭션으로 저장 단계에서 막으며, 시산표·손익계산서를 전표에서 SQL로 바로 산출하는 서비스다.

## 현재 진행 상태

| 단계 | 시기 | 상태 | 문서 |
| --- | --- | --- | --- |
| 1차 기획안 발표 | 10/10 | 완료 | [01_proposal/proposal.md](01_proposal/proposal.md) |
| 2차 중간 보고서 | 11/29(일) 자정 마감 | 작성 완료, 제출 전 | [02_midterm/midterm_report.md](02_midterm/midterm_report.md), [별첨](02_midterm/appendix.md) |
| 3차 최종 보고서 | 12/6(일) 자정 마감 | 예정 | — |
| 3차 최종 확인 | 12/9, 12/10, 12/12 중 개별 | 예정 | 최종 보고서 기준 질의응답 |

## 폴더 구조

```text
database-project/
├─ README.md               ← 진행 상태·변경 이력
├─ 01_proposal/            ← 1차 기획안
├─ 02_midterm/             ← 2차 중간 보고서, 별첨, 실행 화면(images/)
└─ database/               ← SQL 파일 (01부터 순서대로 실행)
   ├─ 01_schema.sql              acct 스키마와 테이블 10개, 제약조건
   ├─ 02_seed.sql                기준 데이터 (가나카페 10월 전표 4장, 다라학원)
   ├─ 03_validation.sql          구조, 행 수, 업무 규칙 검증표
   ├─ 04_requirement_queries.sql 주요 조회와 시산표
   ├─ 05_transaction_checks.sql  전표 저장 트랜잭션 정상, 실패 테스트
   ├─ 06_negative_tests.sql      거부되어야 하는 입력과 허용되어야 하는 입력
   │                             (01~06은 중간 보고서 기준. 아래 07~13은 3차 최종 작업)
   ├─ 07_design_changes.sql      사업자등록번호 UNIQUE, 인덱스, 전표 검사 함수, 역할과 권한
   ├─ 08_final_seed.sql          계정과목 추가, 기초 잔액 이관, 거래처 등록·수정·삭제
   ├─ 09_business_transactions.sql 11월 전표 저장, 역분개와 정정, 증빙, 11월 마감
   ├─ 10_final_queries.sql       시산표, 손익계산서, 원장, 증빙 검토, AI 에이전트 시험
   ├─ 11_final_tests.sql         권한, 새 제약조건, 업무 규칙 테스트
   ├─ 12_performance_checks.sql  대량 데이터 인덱스 전후 비교
   └─ 13_completion_gate.sql     최종 검증표
```

07을 실행하면 데이터가 최종 단계로 바뀌어 03_validation.sql의 기대값과 맞지 않는다. 최종 기준 검증은 13_completion_gate.sql이다.

## 실행 환경

Windows, PostgreSQL 18.6, DBeaver. 데이터베이스 `balancebook`, 스키마 `acct`.

## 변경 이력

| 날짜 | 단계 | 내용 |
| --- | --- | --- |
| 2026-10-10 | 1차 | 프로젝트명 및 주제 확정, 예상 테이블 11개, 관계 초안 |
| 2026-11-03 | Chapter 08 | Chapter 07 설계대로 `database/01_schema.sql`, `02_seed.sql` 작성. 계정 분류는 테이블 대신 CHECK로 두어 테이블 10개 |
| 2026-11-27 | 2차 | 검증·조회·트랜잭션·제약조건 테스트 SQL(03~06) 추가, 실행 결과로 중간 보고서와 별첨 작성. PostgreSQL 18에서 RESTRICT 삭제 오류 코드가 23001인 것을 확인해 06의 기대값 수정 |
