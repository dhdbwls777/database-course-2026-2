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
