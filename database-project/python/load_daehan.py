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
