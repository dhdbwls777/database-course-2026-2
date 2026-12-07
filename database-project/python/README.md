# Python 연동과 교차 검증

`balancebook_check.py`는 BalanceBook DB에 읽기 전용(`bb_reader`, `READ ONLY`)으로 접속해 다음을 한다.

1. `10_final_queries.sql`의 R01 시산표, R03 월별 손익, R04 보통예금 원장을 그대로 실행한다.
2. 분개 원본(`journal_lines`)만 가져와 같은 숫자를 pandas로 다시 계산한다.
3. 두 결과를 한 행씩 맞춰 보고 일치 여부를 출력한다.
4. 월별 수익·비용과 보통예금 일별 잔액 그래프를 `output/balancebook_chart.png`로 저장한다.

## 실행

```
pip install -r requirements.txt
python balancebook_check.py
```

`database/01`~`09`를 실행해 둔 상태여야 한다. 비밀번호는 실행할 때 입력하며 파일에 저장하지 않는다.

## ㈜대한 분개장 적재와 분개 테스트

`data/daehan_journal_2026.csv`는 감사 실무 연습용으로 Claude와 만든 가상의 엑셀 워크북에서 `DATA_분개장` 시트(가상 회사 ㈜대한, 2026년, 930줄)를 그대로 저장한 파일이다. 회사와 숫자는 모두 가상이다.

1. DBeaver에서 `database/14_daehan_setup.sql`을 관리자 계정으로 실행한다. 승인자 칸, 사업자, 사용자, 계정과목, 마감 기간, 분개 테스트용 VIEW를 만든다.
2. `python load_daehan.py`를 실행한다. CSV를 점검한 뒤 서비스 계정 `bb_app`으로 거래처 29곳과 전표 465장을 한 트랜잭션으로 넣고, 전표마다 `acct.check_entry`로 검사한다. 넣은 뒤 조회 전용 계정으로 다시 읽어 계정과목별로 CSV와 맞춰 본다.
3. DBeaver에서 `database/15_audit_queries.sql`을 실행한다. 조회 전용 계정으로 분개 테스트를 하고, 마지막 J10에서 워크북 정답과 한 번에 비교한다.

