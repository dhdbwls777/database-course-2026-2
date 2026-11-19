# Chapter 10 확장 실습 답안

> **과제:** 실행 계획으로 인덱스 효과 검증하기  
> **사용 방법:** 이 파일을 내려받아 본인의 GitHub 저장소에 `chapter10_answer.md`라는 이름으로 저장한 뒤 실습하면서 바로 작성합니다.  
> **제출 방법:** LMS에는 파일을 직접 업로드하지 않고, **본인 GitHub 저장소의 `chapter10_answer.md` 파일 URL**을 제출합니다.

---

## 제출 전 주의

이 파일과 캡처 화면에는 실제 비밀번호, 전체 DB 접속 URL, API Key, 개인정보를 기록하지 않습니다.

```text
GitHub 계정 또는 별칭: 유진
과제 작성일: 2026.11.19
사용한 AI 도구: Claude
```

---

# 1. PostgreSQL 버전과 시작 환경 확인

다음을 실행합니다.

```sql
SELECT version();
SELECT current_database();
SELECT current_user;
SELECT current_schema();
SHOW search_path;
```

| 확인 항목 | 실제 결과 | 의미 |
| --- | --- | --- |
| PostgreSQL 버전 | PostgreSQL 18.6 on x86_64-windows, compiled by msvc-19.44.35228, 64-bit | 실습 서버가 Windows 64비트용 PostgreSQL 18.6이다. |
| `current_database()` | ai_database_book | 지금 연결된 데이터베이스다. |
| `current_user` | postgres | 지금 SQL을 실행하는 계정이다. |
| `current_schema()` | public | 스키마 이름을 생략했을 때 쓰는 기본 스키마다. |
| `search_path` | public, "$user" | 스키마 이름을 생략했을 때 public, 그다음 계정 이름과 같은 스키마 순서로 테이블을 찾는다. |

### PostgreSQL 버전을 기록해야 하는 이유

```text
실행 계획은 PostgreSQL 버전마다 쓸 수 있는 탐색 방법과 비용 계산이 달라서, 같은 SQL과 데이터라도 버전에 따라 달라질 수 있다. 이 장의 기준은 PostgreSQL 16이지만 내 서버는 18.6이고, 18부터는 B-tree Skip Scan이 추가되었다. 실제로 내 결과는 rows=1.00처럼 소수점까지 나오고 Index Searches 줄이 붙어있다. 버전을 기록해 두어야 결과 차이가 실수 때문인지 버전 때문인지 구분할 수 있고, 다른 사람도 같은 조건에서 다시 확인할 수 있다.
```

> 이 장의 자동 검증 기준은 PostgreSQL 16입니다. PostgreSQL 18 이상에서는 B-tree Skip Scan 등으로 동일 SQL의 실행 계획이 달라질 수 있습니다.

---

# 2. Chapter 07·08 기준 상태 확인

Chapter 10은 기존 `course_project`를 변경하지 않습니다.

확인 기준:

```text
students = 3
instructors = 2
courses = 3
enrollments = 5

전체 recorded_amount = 590000
활성 = 3건 / 340000
취소 제외 = 4건 / 440000
```

```text
1001 = 완료 / 100000
1004 = 취소 / 150000
1005 = 신청 / 120000
```

### 실제 확인 결과

```text
students: 3
instructors: 2
courses: 3
enrollments: 5
전체 recorded_amount: 590000
활성 신청 건수/금액: 3 / 340000
취소 제외 건수/금액: 4 / 440000
기준 신청 1001 / 1004 / 1005: 1001 = 완료 / 100000, 1004 = 취소 / 150000, 1005 = 신청 / 120000

모두 확인 기준과 같다.
```

### 성능 실험을 기존 `course_project`에 대량 데이터를 넣지 않고 별도 스키마에서 하는 이유

```text
성능 실험에는 학생 1만 명, 신청 10만 건 같은 대량 데이터가 필요하다. 이것을 course_project에 넣으면 3/2/3/5 행 수와 590000 같은 기준값이 바뀌어 이후 장의 검증이 틀어진다. 그래서 같은 구조의 테이블을 performance_lab에 따로 만들어 실험하고, course_project는 읽기만 했다. 실험이 꼬이면 performance_lab만 지우고 다시 만들 수 있다.
```

---

# 3. `performance_lab` 생성과 대량 데이터 확인

다음 파일을 순서대로 실행합니다.

```text
code/chapter10/01_performance_lab_schema.sql
code/chapter10/02_performance_lab_seed.sql
```

## 3-1. 생성 후 행 수

| 테이블 | 기대 행 수 | 실제 행 수 | 일치? |
| --- | ---: | ---: | --- |
| `performance_lab.students` | 10003 | 10003 | 일치 |
| `performance_lab.instructors` | 2 | 2 | 일치 |
| `performance_lab.courses` | 2003 | 2003 | 일치 |
| `performance_lab.enrollments` | 100005 | 100005 | 일치 |

## 3-2. 데이터 분포 확인

| 조건 | 기대 행 수 | 실제 행 수 | 대략적 비율 |
| --- | ---: | ---: | ---: |
| `performance5000@example.com` | 1 | 1 | 약 0.010% (학생 10003명 중) |
| `student_id = 5000` | 10 | 10 | 약 0.010% |
| `course_id = 1500` | 50 | 50 | 약 0.050% |
| `course_id = 1500 AND status='수강중'` | 15 | 15 | 약 0.015% |
| 전체 `status='수강중'` | 30001 | 30001 | 약 30.0% |

### 선택도가 낮은 조건과 많은 행을 반환하는 조건은 인덱스 판단에서 어떻게 다르게 볼 수 있나요?

```text
선택도가 낮은 조건은 전체 중 적은 행만 반환한다. student_id = 5000은 10행(약 0.010%), course_id = 1500 AND 수강중은 15행(약 0.015%)이라서 인덱스로 위치를 찾아 몇 페이지만 읽으면 되기 때문에 인덱스 후보가 된다.
반대로 status = '수강중'은 30001행(약 30%)을 반환하고, 그 행들이 테이블 전체에 흩어져 있다. 인덱스로 찾아가도 거의 모든 페이지를 읽게 되기 때문에 처음부터 순서대로 읽는 Seq Scan이 더 나을 수 있다.
그렇지만 비율은 판단의 단서일 뿐이기 때문에 실제 계획과 Buffers로 확인해야 한다. 지금은 인덱스가 없기 때문에 10행을 찾는 조회도, 30001행을 찾는 조회도 똑같이 736페이지를 모두 읽었다.
```

### 증거 화면

권장 경로:

```text
assignments/chapter10/images/step03_data_scale.png
```

![performance_lab 행 수와 조건별 반환 행 수](./images/step03_data_scale.png)

---

# 4. 인덱스 생성 전 기준 계획 기록

다음 파일을 실행합니다.

```text
code/chapter10/03_baseline_explain.sql
```

> **중요:** `04_create_candidate_indexes.sql`을 먼저 실행하지 않습니다. 기준 계획을 잃으면 같은 조건의 전후 비교가 어려워집니다.

```text
03 파일을 실행해 통과 메시지(Chapter 10 baseline explain validation passed)를 확인한 뒤, Query A, B, C의 EXPLAIN을 하나씩 다시 실행해 기록했다. 이때 인덱스는 자동 인덱스 6개뿐이었다. Buffers가 모두 hit이고 read가 없어, 데이터가 메모리에 올라온 상태에서 측정되었다.
```

최소 3개 SQL의 실행 계획을 기록합니다.

## Query A

```text
업무 질문: 강의 제목을 정확히 입력해 강의 하나를 찾는다. (강의 검색 화면)
WHERE / JOIN / ORDER BY / LIMIT: WHERE title = '성능 테스트 강의 00500' / JOIN 없음 / ORDER BY 없음 / LIMIT 없음
예상 반환 행 수: 1
실제 반환 행 수: 1
```

```sql
-- 대상 SQL
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, title, level, price
FROM performance_lab.courses
WHERE title = '성능 테스트 강의 00500';
```

| 관찰 항목 | 기록 |
| --- | --- |
| 주요 Scan/계획 노드 | Seq Scan on courses |
| estimated rows | 1 |
| actual rows | 1 (rows=1.00) |
| Filter | ((title)::text = '성능 테스트 강의 00500'::text), Rows Removed by Filter: 2002 |
| Index Cond | 없음 |
| Buffers hit/read | shared hit=34 / read 없음 |
| Planning Time | 0.125 ms |
| Execution Time | 0.462 ms |

## Query B

```text
업무 질문: 학생 한 명(5000번)의 신청 목록을 학생 이름, 강의 제목과 함께 본다. (내 수강 내역 화면)
WHERE / JOIN / ORDER BY / LIMIT: WHERE e.student_id = 5000 / students(s.id = e.student_id), courses(c.id = e.course_id) JOIN / ORDER BY 없음 / LIMIT 없음
예상 반환 행 수: 10
실제 반환 행 수: 10
```

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    e.id,
    s.name AS student_name,
    c.title AS course_title,
    e.status,
    e.recorded_amount
FROM performance_lab.enrollments AS e
JOIN performance_lab.students AS s ON s.id = e.student_id
JOIN performance_lab.courses AS c ON c.id = e.course_id
WHERE e.student_id = 5000;
```

| 관찰 항목 | 기록 |
| --- | --- |
| 주요 Scan/계획 노드 | Nested Loop. enrollments는 Seq Scan, students와 courses는 PK Index Scan |
| estimated rows | 10 |
| actual rows | 10 (rows=10.00) |
| Filter | enrollments에 (student_id = 5000), Rows Removed by Filter: 99995 |
| Index Cond | enrollments에는 없음 (students와 courses는 PK로 찾음) |
| Buffers hit/read | 전체 shared hit=769 (enrollments 736) / read 없음 |
| Execution Time | 14.899 ms (Planning Time 0.618 ms) |

## Query C

```text
업무 질문: 강의 하나(1500번)에서 지금 수강중인 신청만 본다. (강사가 보는 수강생 목록)
WHERE / JOIN / ORDER BY / LIMIT: WHERE course_id = 1500 AND status = '수강중' / JOIN 없음 / ORDER BY 없음 / LIMIT 없음
예상 반환 행 수: 15
실제 반환 행 수: 15
```

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, student_id, course_id, status, recorded_amount
FROM performance_lab.enrollments
WHERE course_id = 1500
  AND status = '수강중';
```

| 관찰 항목 | 기록 |
| --- | --- |
| 주요 Scan/계획 노드 | Seq Scan on enrollments |
| estimated rows | 15 |
| actual rows | 15 (rows=15.00) |
| Filter | ((course_id = 1500) AND ((status)::text = '수강중'::text)), Rows Removed by Filter: 99990 |
| Index Cond | 없음 |
| Buffers hit/read | shared hit=736 / read 없음 |
| Execution Time | 9.921 ms (Planning Time 0.171 ms) |

### `cost`와 실제 실행 시간이 같은 개념이 아닌 이유

```text
cost는 PostgreSQL이 실행 전에 통계로 계산한 예상 비용이다. 밀리초가 아니라 계획끼리 비교하기 위한 점수다. 실행 시간은 실제로 실행한 뒤 잰 값이기 때문에 캐시나 컴퓨터 상태에 따라 달라진다. 실제로 Query B는 cost가 2061.42로 Query C(2236.07)보다 작았지만, 실행 시간은 14.899 ms로 Query C(9.921 ms)보다 길었다. 그래서 cost로는 계획을 비교하고, 실제 시간은 Execution Time으로 따로 확인해야 한다.
```

### `EXPLAIN ANALYZE`는 실제 SQL을 실행한다는 점을 왜 기억해야 하나요?

```text
ANALYZE를 붙이면 계획만 보여 주는 것이 아니라 SQL을 실제로 실행한다. UPDATE나 DELETE에 EXPLAIN ANALYZE를 쓰면 계획만 보려던 것인데 데이터가 실제로 바뀌게 되기 때문에 SELECT에만 EXPLAIN (ANALYZE, BUFFERS)를 쓴 것이다. 변경 SQL의 계획을 봐야 한다면 BEGIN 안에서 실행하고 ROLLBACK해야 한다.
```

### 증거 화면

권장 경로:

```text
assignments/chapter10/images/step04_before_plan.png
```

![인덱스 생성 전 Query C 실행 계획](./images/step04_before_plan.png)

---

# 5. 후보 인덱스를 만들기 전에 이유 작성

본문 실험 후보는 다음 세 개입니다.

```text
idx_performance_courses_title
idx_performance_enrollments_student_id
idx_performance_enrollments_course_status
```

각 인덱스의 이유를 먼저 작성합니다.

| 후보 인덱스 | 대응 조회 패턴 | 예상 이점 | 컬럼 순서 이유 | 예상 비용/단점 |
| --- | --- | --- | --- | --- |
| `idx_performance_courses_title` | 강의 제목 정확 일치 검색(Query A), 제목순 목록(ORDER BY title, LIMIT 20) | 2003행을 모두 읽던 Seq Scan 대신 제목으로 1행을 바로 찾는다. 제목순 첫 20개는 정렬 없이 읽을 수 있다. | 단일 컬럼 | 강의 추가나 제목 변경 때 인덱스도 고친다. 작은 테이블이라서 이득이 작을 수 있고, 제목 일부 검색에는 쓰이지 않는다. |
| `idx_performance_enrollments_student_id` | 학생별 신청 목록(Query B). students와 JOIN하는 FK 컬럼이다. | 학생 한 명의 신청은 10행(약 0.010%)뿐인데 지금은 10만 행을 모두 읽는다. 인덱스로 10행만 찾으면 읽는 양이 크게 준다. | 단일 컬럼 | 신청을 넣거나 student_id를 바꿀 때마다 인덱스도 고친다. |
| `idx_performance_enrollments_course_status` | 강의별 수강중 신청(Query C), 강의별 전체 신청(course_id 단독) | 15행을 인덱스로 바로 찾는다. 앞 컬럼이 course_id라서 course_id 단독 조회에도 쓸 수 있다. | 두 조회 모두 course_id를 = 조건으로 쓰고, course_id만으로 50행까지 줄어든다. status만으로는 30%가 남아 원하는 행을 충분히 걸러 내지 못하기 때문에 뒤에 두었다. | 신청 추가와 상태 변경 때마다 인덱스도 고친다. 상태는 자주 바뀌기 때문에 쓰기 비용이 늘어난다. |

### “중요한 컬럼이므로 인덱스를 만든다”는 설명이 부족한 이유

```text
인덱스가 도움이 되는지는 컬럼의 중요도가 아니라, 어떤 조회에 쓰이고 몇 행을 반환하는지에 달려 있다. status는 중요한 컬럼이지만 30%를 반환해서 인덱스를 써도 거의 모든 페이지를 읽는다. 반대로 student_id는 학생 한 명이 10행뿐이기 때문에 효과가 크다. 또 인덱스는 쓰기와 저장 비용이 들기 때문에, 어떤 SQL을 위한 것인지와 무엇이 줄어들지를 근거로 적어야 전후 계획으로 확인할 수 있다.
```

### `(course_id, status)`와 `(status, course_id)`가 항상 같은 효과가 아닌 이유

```text
B-tree 복합 인덱스는 앞 컬럼으로 먼저 정렬하고, 같은 값 안에서 뒤 컬럼으로 정렬한다.
(course_id, status)는 course_id = 1500인 항목이 한곳에 모여 있어서 course_id만 조건으로 걸어도 그 구간만 읽으면 된다. (status, course_id)는 같은 status 안에 강의가 흩어져 있어서 course_id만으로는 원하는 구간을 바로 찾을 수 없다.
두 컬럼을 모두 조건으로 걸 때는 결과가 같지만, course_id만 쓰는 조회까지 생각하면 (course_id, status)가 더 많은 조회에 쓰인다.
```

---

# 6. 후보 인덱스 생성

다음을 실행합니다.

```text
code/chapter10/04_create_candidate_indexes.sql
```

생성 후 확인:

```text
후보 인덱스 수: 3 (idx_performance_courses_title, idx_performance_enrollments_student_id, idx_performance_enrollments_course_status)
전체 인덱스 수: 9 (05, 06의 사전 검사와 06 결과에서 확인)
```

본문 기준:

```text
자동 인덱스 = 6
후보 인덱스 = 3
전체 인덱스 = 9
```

### PRIMARY KEY나 UNIQUE가 이미 인덱스를 만들 수 있는데 같은 목적의 인덱스를 또 만들면 어떤 문제가 생기나요?

```text
PRIMARY KEY와 UNIQUE를 만들면 PostgreSQL이 인덱스를 자동으로 만든다. 같은 컬럼에 인덱스를 또 만들면 조회는 빨라지지 않는데, INSERT와 UPDATE 때 두 인덱스를 모두 고쳐야 하고 저장 공간도 두 배로 든다. 그래서 인덱스를 만들기 전에 pg_indexes로 이미 있는 인덱스를 확인해야 한다. 이메일 검색도 이미 UNIQUE 인덱스(uq_performance_students_email, idx_scan 7)를 쓰고 있어서 후보에 넣지 않았다.
```

---

# 7. 같은 SQL로 인덱스 후 재측정

다음 파일을 실행합니다.

```text
code/chapter10/05_after_index_explain.sql
```

Chapter 4에서 기록한 **동일 SQL**을 비교합니다.

```text
05 파일을 실행해 통과 메시지(Chapter 10 after-index explain validation passed)를 확인한 뒤, 4번과 같은 EXPLAIN을 하나씩 다시 실행해 기록했다. 시간은 한 번 더 실행한 값도 함께 적었다. 04에서 ANALYZE를 다시 하지 않았기 때문에 전후 모두 같은 통계를 쓴다.
```

## Query A 전후 비교

| 항목 | Before | After | 해석 |
| --- | --- | --- | --- |
| 주요 계획 노드 | Seq Scan on courses | Index Scan using idx_performance_courses_title | 제목 인덱스로 바로 찾는 방식으로 바뀌었다. |
| actual rows | 1 | 1 | 같다. |
| Buffers hit/read | shared hit=34 / read 없음 | shared hit=3 / read 없음 | 34페이지에서 3페이지로 줄었다. |
| Execution Time | 0.462 ms | 0.080 ms, 다시 실행 0.291 ms | 줄었지만 원래도 1 ms가 안 되어 차이가 작다. 다시 재니 시간은 달랐지만 계획과 Buffers는 같았다. |
| Index Cond | 없음 (Filter로 2002행을 버림) | ((title)::text = '성능 테스트 강의 00500'::text) | 조건이 Filter가 아니라 Index Cond로 쓰였다. |

```text
결과 행이 동일했는가: 같다. 전후 모두 1행이고, 11번 최종 검증도 통과했다.
읽은 버퍼가 줄었는가: 줄었다. 34에서 3이 되었다.
계획이 바뀌었는가: 바뀌었다. Seq Scan에서 Index Scan이 되었다.
실행 시간 한 번만으로 결론낼 수 있는가: 없다. 같은 SQL을 다시 실행하니 계획과 Buffers는 같은데 시간은 0.080 ms에서 0.291 ms로 달라졌다. Query B와 C도 마찬가지라서 시간보다 계획 변화와 Buffers 감소를 근거로 판단했다.
```

## Query B 전후 비교

| 항목 | Before | After | 해석 |
| --- | --- | --- | --- |
| 주요 계획 노드 | enrollments는 Seq Scan, students와 courses는 PK Index Scan | enrollments도 Index Scan using idx_performance_enrollments_student_id | enrollments만 학생 번호로 바로 찾는 방식으로 바뀌었다. |
| actual rows | 10 | 10 | 같다. |
| Buffers hit/read | 전체 shared hit=769 (enrollments 736) / read 없음 | 전체 shared hit=36 (enrollments 3) / read 없음 | enrollments가 736에서 3페이지로 줄어 전체도 769에서 36이 되었다. |
| Execution Time | 14.899 ms | 0.092 ms, 다시 실행 0.617 ms | 다시 재니 달라졌지만 두 번 모두 크게 줄었다. |
| Index Cond | enrollments에는 없음 (Filter로 99995행을 버림) | enrollments에 (student_id = 5000) | 학생 번호 조건이 Index Cond로 쓰였다. |

## Query C 전후 비교

| 항목 | Before | After | 해석 |
| --- | --- | --- | --- |
| 주요 계획 노드 | Seq Scan on enrollments | Bitmap Index Scan on idx_performance_enrollments_course_status, 그 위에 Bitmap Heap Scan | 인덱스로 15행의 위치를 먼저 찾은 뒤, 그 행이 있는 페이지만 읽는 방식으로 바뀌었다. |
| actual rows | 15 | 15 | 같다. |
| Buffers hit/read | shared hit=736 / read 없음 | shared hit=17 (인덱스 2, 테이블 15) / read 없음 | 736에서 17로 줄었다. 15행이 서로 다른 15페이지에 있어 페이지마다 한 번씩 읽었다. |
| Execution Time | 9.921 ms | 0.112 ms, 다시 실행 0.190 ms | 다시 재도 크게 줄어 있었다. |
| Index Cond | 없음 (Filter로 99990행을 버림) | ((course_id = 1500) AND ((status)::text = '수강중'::text)) | 두 조건이 모두 Index Cond로 쓰였다. |

```text
같은 인덱스가 course_id 단독 조건(05의 4번 SQL)에도 쓰이는지 확인했다.
결과: Bitmap Index Scan, Index Cond (course_id = 1500), actual rows 50, Buffers 52, Execution Time 0.211 ms. 앞 컬럼 course_id만으로도 복합 인덱스를 썼다.
```

### `Index Scan`으로 바뀌었다는 사실만으로 성공이라고 할 수 없는 이유

```text
Index Scan으로 바뀐 것은 계획이 달라졌다는 뜻일 뿐이다. 결과 행 수가 같은지, Buffers와 시간이 실제로 줄었는지 함께 봐야 한다. 실제로 ORDER BY title은 Index Scan으로 바뀌었지만 Buffers는 49로, Seq Scan의 34보다 오히려 많았다. 또 인덱스 때문에 쓰기와 저장 비용이 늘기 때문에, 그 조회가 자주 쓰이는지도 따져야 한다.
```

### 증거 화면

권장 경로:

```text
assignments/chapter10/images/step07_after_plan.png
```

![인덱스 생성 후 같은 Query C 실행 계획](./images/step07_after_plan.png)

---

# 8. `status` 단독 조회와 Seq Scan 해석

전체 `status = '수강중'`은 약 30%의 행을 반환합니다.

```text
예상 행 수 = 30001
실제 행 수 = 30001
주요 계획 노드 = 인덱스 생성 전후 모두 Seq Scan on enrollments (estimated rows 30005, Rows Removed by Filter 70004, Buffers shared hit=736). Execution Time은 전 25.627 ms, 후 19.532 ms
```

### 인덱스가 존재해도 PostgreSQL이 Seq Scan을 선택할 수 있는 이유

```text
PostgreSQL은 인덱스가 있어도 예상 비용이 가장 싼 계획을 고른다. status = '수강중'은 30001행을 반환하고 그 행들이 거의 모든 페이지에 흩어져 있다. 인덱스를 써도 결국 테이블 페이지를 거의 다 읽어야 하기 때문에, 처음부터 순서대로 읽는 Seq Scan이 더 싸다. 또 (course_id, status) 인덱스는 앞 컬럼이 course_id라서 status만으로는 바로 찾을 수 없다. 실제로 인덱스를 만든 뒤에도 Seq Scan 그대로였고 Buffers도 736으로 같았다.
```

### “Seq Scan = 나쁜 계획”이라고 단정하면 안 되는 이유

```text
Seq Scan은 반환할 행이 많거나 테이블이 작을 때 가장 적게 읽는 방법이다. 문제는 Query B처럼 10행을 찾으려고 10만 행을 모두 읽는 경우다. 그래서 계획 이름보다 actual rows, Rows Removed by Filter, Buffers를 함께 보고 판단해야 한다.
```

### PostgreSQL 16과 18 이상에서 복합 B-tree 후행 컬럼 조건의 계획이 다를 수 있는 이유

```text
PostgreSQL 16에서는 복합 인덱스의 앞 컬럼 조건이 없으면 인덱스를 거의 쓰지 못한다. 18에서 추가된 Skip Scan은 앞 컬럼 값마다 한 번씩 찾아 들어가는 방식이라서 앞 컬럼 값의 종류가 적으면 뒤 컬럼 조건만으로도 인덱스를 쓸 수 있다. 하지만 이 데이터는 course_id 값이 2003가지이고 반환할 행도 30%이기 때문에, 18.6에서도 Seq Scan이 나왔다. 18이라고 항상 계획이 달라지는 것이 아니라 데이터 분포에 따라 달라지기 때문에, 버전과 실제 계획을 함께 기록해야 한다.
```

### 증거 화면

![인덱스 생성 후에도 status 단독 조회의 실행 계획](./images/step08_status_seqscan.png)

---

# 9. `ORDER BY`와 `LIMIT`에서 인덱스 관찰

`ORDER BY title`과 `ORDER BY title LIMIT 20` 계획을 비교합니다.

```text
ORDER BY title 계획:
인덱스 생성 후 Index Scan using idx_performance_courses_title로 2003행을 제목순으로 읽었고 Sort가 없었다. Buffers shared hit=49, Execution Time 1.236 ms. 정렬은 없어졌지만 Seq Scan(34페이지)보다 많이 읽었다.

ORDER BY title LIMIT 20 계획:
인덱스 생성 전: Limit 아래 Sort(top-N heapsort)와 Seq Scan on courses. 2003행을 모두 읽었다. Buffers shared hit=34, Execution Time 2.286 ms
인덱스 생성 후: Limit 아래 Index Scan using idx_performance_courses_title. 20행만 읽고 멈췄다. Sort 없음, Buffers shared hit=3, Execution Time 0.052 ms
```

### LIMIT이 있을 때 PostgreSQL이 전체 정렬보다 인덱스 순서를 활용하는 것이 유리할 수 있는 이유

```text
인덱스는 이미 제목순이기 때문에 앞에서 20개만 읽고 멈추면 된다. 인덱스가 없으면 2003행을 모두 읽고 정렬해서 20개를 골라야 한다. LIMIT이 없으면 어차피 전부 읽어야 하기 때문에 인덱스 순서를 쓰는 이득이 작다. 가져올 행이 적을수록 인덱스가 유리하다.
```

### 실제 계획에서 Sort 노드 또는 Index Scan을 어떻게 확인했나요?

```text
인덱스 생성 전 LIMIT 20 계획에는 Sort 노드(top-N heapsort)가 있었고, 그 아래 Seq Scan이 2003행을 읽었다. 인덱스 생성 후에는 Sort가 사라지고 Limit 바로 아래 Index Scan이 있었다. Index Scan의 actual rows가 20이라서 20행만 읽고 멈춘 것을 확인했고, Buffers도 34에서 3으로 줄었다.
```

---

# 10. 인덱스 검토

다음을 실행합니다.

```text
code/chapter10/06_index_review.sql
```

## 10-1. 인덱스별 판단

| 인덱스 | 크기/사용 관찰 | 유지 / 보류 / 제거 | 판단 근거 |
| --- | --- | --- | --- |
| `idx_performance_courses_title` | 크기 120 kB, idx_scan 8 | 보류 | Query A와 LIMIT 20 모두 Buffers가 34에서 3으로 줄었다. 하지만 원래도 1 ms 안팎인 작은 테이블이고, 제목 일부 검색에는 쓰이지 않는다. 제목 검색이 실제로 자주 쓰이는지 확인한 뒤 정한다. |
| `idx_performance_enrollments_student_id` | 크기 936 kB, idx_scan 4 | 유지 | Query B의 Buffers가 769에서 36, 시간이 14.899 ms에서 0.092 ms로 줄었다. 자주 쓰는 학생 화면 조회이고 FK 확인에도 쓰인다. |
| `idx_performance_enrollments_course_status` | 크기 960 kB, idx_scan 15 | 유지 | Query C의 Buffers가 736에서 17로 줄었고, course_id 단독 조회에도 쓰였다. status 단독 조회에는 쓰이지 않았지만 처음부터 목표한 조회가 아니다. |

### `idx_scan = 0`이라는 이유 하나만으로 인덱스를 삭제하면 안 되는 이유

```text
06 결과에서 enrollments_pkey와 uq_performance_instructors_email은 idx_scan이 0이었다. 하지만 둘은 중복을 막는 PRIMARY KEY와 UNIQUE 인덱스라서 지우면 제약조건이 없어진다. 또 idx_scan은 통계를 초기화한 뒤부터 센 값이기 때문에, 월말 마감처럼 가끔 쓰는 조회는 0으로 보일 수 있다. 사용자 SQL 횟수랑도 다르다. courses_pkey는 직접 조회한 것이 수십 번인데, 02에서 신청 10만 건을 넣을 때 FK가 이 인덱스로 강의를 확인했기 때문에 idx_scan이 100072였다. 그래서 관찰 기간과 제약조건 역할을 함께 보고 정해야 한다.
```

### 외래키 자식 컬럼 인덱스가 무결성 자체의 필수 조건은 아니지만 성능상 필요할 수 있는 이유

```text
FK는 자식 행을 넣을 때 부모 행이 있는지 부모의 PK 인덱스로 확인하기 때문에, student_id에 인덱스가 없어도 무결성은 지켜진다. 06에서 courses_pkey와 students_pkey의 idx_scan이 약 10만으로 늘어난 것도 이 확인 과정에서 생긴 것이다.
하지만 학생별 신청 JOIN이나 학생을 삭제할 때는 자식 테이블에서 student_id로 찾아야 한다. 인덱스가 없으면 그때마다 10만 행을 모두 읽는다. Query B도 인덱스 전에는 736페이지를 읽었고, 인덱스 후에는 3페이지만 읽었다. 그렇지만 courses.instructor_id처럼 강사가 2명뿐인 FK는 인덱스를 만들어도 효과가 작기 때문에, 모든 FK에 똑같이 만들지 않고 조회 패턴을 보고 정한다.
```

### 인덱스를 많이 만들었을 때 생기는 쓰기·저장 비용

```text
06 결과에서 enrollments 테이블은 5888 kB인데 인덱스 합계가 4104 kB로, 테이블의 약 70%만큼 공간을 더 쓴다. 실험 후보 두 개만 합쳐도 1896 kB다. 신청 한 건을 넣으면 테이블과 인덱스 세 개를 모두 고쳐야 하기 때문에, 인덱스가 많을수록 INSERT, UPDATE, DELETE가 느려지고 백업할 데이터도 늘어난다. 그래서 조회 이득이 쓰기와 저장 비용보다 클 때만 유지해야 한다.
```

---

# 11. 자동 완료 게이트

다음을 실행합니다.

```text
code/chapter10/07_result_validation.sql
```

```text
최종 검증 결과: Chapter 10 performance result validation passed. 활성 신청 중복 조회도 0행이었다.
```

검증할 핵심 내용:

```text
performance_lab 기준 행 수 유지
조회 결과 행 수 유지
후보 인덱스 3개 존재
course_project 기준 상태 유지
```

### 실행 계획 비교와 별도로 결과 행 동일성을 검증해야 하는 이유

```text
EXPLAIN ANALYZE는 계획만 보여 주기 때문에 반환한 내용이 같은지는 알 수 없다. 인덱스는 같은 데이터를 다른 길로 찾는 것이라서 결과가 바뀌면 안 된다. 그래서 07처럼 같은 조건의 COUNT와 금액, course_project 기준값을 따로 확인해야 인덱스가 결과를 바꾸지 않았다고 말할 수 있다.
```

---

# 12. 인덱스 만능론 반박

다음 주장 중 **두 개**를 골라 본문과 실제 실행 계획을 근거로 반박합니다.

```text
A. 인덱스는 많을수록 좋다.
B. 인덱스를 만들었는데 Seq Scan이면 실패다.
C. 모든 FK에는 무조건 같은 방식의 인덱스를 만든다.
D. 실행 시간이 한 번이라도 빨라졌으면 효과가 입증됐다.
E. 선택도가 낮으면 무조건 Index Scan이 나온다.
```

## 주장 1

```text
선택한 주장: B. 인덱스를 만들었는데 Seq Scan이면 실패다.

나의 반박: 인덱스를 쓸지는 PostgreSQL이 예상 비용을 비교해 고른다. 많은 행을 반환하는 조회는 Seq Scan이 더 적게 읽기 때문에 맞는 선택이다. 실패인지는 계획 이름이 아니라, 그 인덱스가 목표한 조회가 좋아졌는지로 판단해야 한다.

실행 계획에서 확인한 근거: status = '수강중'(30%)은 인덱스를 만든 뒤에도 Seq Scan이었고 Buffers도 736으로 같았다. 하지만 이 인덱스가 목표한 Query C는 Bitmap Index Scan으로 바뀌어 Buffers가 736에서 17로 줄었다. 목표한 조회에는 쓰이고 30% 조회에는 쓰이지 않은 것이기 때문에 실패가 아니다.
```

## 주장 2

```text
선택한 주장: D. 실행 시간이 한 번이라도 빨라졌으면 효과가 입증됐다.

나의 반박: 실행 시간은 캐시나 컴퓨터 상태에 따라 같은 계획에서도 달라진다. 그래서 한 번 빨라진 것만으로는 알 수 없고, 계획과 Buffers를 함께 보고 시간은 여러 번 재야 한다.

실행 계획에서 확인한 근거: status 단독 조회는 전후 계획과 Buffers(736)가 같았는데 시간은 25.627 ms에서 19.532 ms로 줄었다. 인덱스와 상관없이 시간만 달라진 것이다. 또 Query A, B, C를 다시 실행하니 계획과 Buffers는 같은데 시간은 0.080에서 0.291 ms, 0.092에서 0.617 ms, 0.112에서 0.190 ms로 달라졌다.
```

---

# 13. 개인 프로젝트 조회 패턴과 인덱스 후보

Chapter 07~09에서 발전시킨 개인 프로젝트를 사용합니다.

```text
개인 프로젝트는 BalanceBook(소규모 사업자용 복식부기 장부 서비스)이다. balancebook DB의 acct 스키마에 테이블 10개가 있고, 인덱스는 PRIMARY KEY와 UNIQUE가 만든 것뿐이다. FK 자식 컬럼에는 인덱스가 없다.
```

최소 2개의 **실제 반복 조회 질문**을 먼저 만듭니다.

| ID | 반복 조회 질문 | WHERE | JOIN | ORDER BY/LIMIT | 예상 반환 비율 | 후보 인덱스 |
| --- | --- | --- | --- | --- | --- | --- |
| P10-Q01 | 가나카페의 2026년 10월 전표 목록을 날짜순으로 보고, 전표마다 차변과 대변 합계를 본다. (전표 목록 화면) | je.company_id = 1 AND je.entry_date BETWEEN DATE '2026-10-01' AND DATE '2026-10-31' | journal_entries LEFT JOIN journal_lines (entry_id) | ORDER BY je.entry_date, je.entry_id / LIMIT 없음 | 지금: 4장 중 4장(100%). 운영 가정(사업자 100곳, 월 100장, 12개월): 12만 장 중 100장(약 0.08%) | journal_entries (company_id, entry_date) |
| P10-Q02 | 전표 한 장의 분개를 계정과목명, 거래처명과 함께 본다. (전표 상세 화면) | jl.entry_id = 1 | journal_lines JOIN accounts (account_id), LEFT JOIN partners (partner_id) | ORDER BY jl.line_id / LIMIT 없음 | 지금: 10줄 중 3줄(30%). 운영 가정(분개 36만 줄): 3줄(약 0.001%) | journal_lines (entry_id) |

```sql
-- P10-Q02 전표 상세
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
```

## 후보 1

```text
후보 인덱스: CREATE INDEX idx_journal_entries_company_date ON acct.journal_entries (company_id, entry_date);
컬럼 순서: company_id, entry_date
이 조회에 도움이 될 것으로 예상한 이유: 전표 목록은 항상 사업자 한 곳 안에서 보기 때문에 company_id는 = 조건이고 entry_date는 기간 조건이다. company_id를 앞에 두면 그 사업자의 전표가 날짜순으로 모여 있어 10월 구간만 읽으면 된다. entry_date를 앞에 두면 다른 사업자 전표까지 섞여 읽게 된다.
쓰기/저장 비용: 전표를 저장할 때마다 인덱스도 고친다. 전표는 수정하지 않고 역분개로 정정하기 때문에 쓰기 부담은 작다.
현재 바로 적용 / 후보로 보류: 후보로 보류. 지금은 전표 4장, 분개 10줄이 모두 가나카페 10월 전표이기 때문에 이 조회가 전표 전체를 반환한다. 실제 계획도 두 테이블 모두 Seq Scan으로 1페이지씩만 읽었다. journal_lines는 estimated rows 1070, actual rows 10으로 통계도 아직 맞지 않는다. 이 인덱스는 사업자 수와 월별 전표 수에 따라 효과가 달라지기 때문에, 데이터를 늘려 전후 계획을 비교한 뒤 적용한다.
```

## 후보 2

```text
후보 인덱스: CREATE INDEX idx_journal_lines_entry_id ON acct.journal_lines (entry_id);
컬럼 순서: entry_id 하나
이 조회에 도움이 될 것으로 예상한 이유: 전표 상세 화면, 전표 목록의 JOIN, Chapter 09 전표 저장 전 검증이 모두 entry_id로 분개를 찾는다. 전표 한 장의 분개는 2줄에서 3줄뿐인데, 인덱스가 없으면 분개 전체를 읽는다. PostgreSQL은 FK 자식 컬럼에 인덱스를 자동으로 만들지 않는다. performance_lab에서 student_id 인덱스로 736페이지가 3페이지로 준 것과 같은 구조다.
쓰기/저장 비용: 분개를 넣을 때마다 인덱스도 고친다. 분개도 수정하지 않기 때문에 UPDATE 부담은 거의 없다.
현재 바로 적용 / 후보로 보류: 현재 바로 적용. 지금은 분개가 10줄뿐이라서 효과를 확인할 수 없지만, performance_lab에서 같은 구조인 FK 자식 컬럼 student_id 인덱스로 736페이지가 3페이지로 준 것을 확인했다. 분개는 서비스에서 가장 빨리 늘어나는 테이블이고 수정하지 않기 때문에 쓰기 부담도 작다.
```

### 개인 프로젝트 데이터가 너무 적어 성능 검증이 어렵다면

```text
필요한 데이터 규모: 사업자 100곳, 월 100장씩 12개월로 전표 약 12만 장, 분개 약 36만 줄
필요한 데이터 분포: 사업자마다 전표 수가 다르게, 전표일자는 열두 달에 고르게, 전표당 분개 2줄에서 5줄, 자주 쓰는 계정과 드문 계정이 섞이게
비교할 SQL: 데이터를 넣고 ANALYZE한 뒤 P10-Q01, P10-Q02를 인덱스 전후에 똑같이 EXPLAIN (ANALYZE, BUFFERS)로 실행한다.
비교할 지표: 계획 노드, estimated rows와 actual rows, Index Cond, Buffers, 여러 번 잰 Execution Time, 결과 행 수, 인덱스 크기
현재 판단 상태: 후보 1은 보류, 후보 2는 바로 적용
```

> 작은 데이터에서 Index Scan이 나오지 않는다고 억지로 설정을 바꾸어 특정 계획을 강제하지 않습니다.

---

# 14. AI를 실행 계획 리뷰어로 활용

AI에게 인덱스를 바로 추천하게 하지 않고 실제 실행 계획과 조회 문맥을 제공합니다.

## 14-1. AI에게 전달한 정보

```text
업무 질문: BalanceBook에서 자주 쓰는 전표 목록 조회(P10-Q01)와 전표 상세 조회(P10-Q02)에 인덱스가 필요한지 검토해 달라. 인덱스를 바로 추천하지 말고, 아래 실행 계획과 데이터 규모를 근거로 지금 만들지, 데이터가 늘어난 뒤 만들지, 컬럼 순서와 쓰기 비용은 어떤지 함께 설명해 달라.
PostgreSQL 버전: PostgreSQL 18.6 (Windows 64비트)
테이블 행 수: companies 2, journal_entries 4, journal_lines 10. 운영 가정은 사업자 100곳, 전표 약 12만 장, 분개 약 36만 줄
데이터 분포: 전표 4장이 모두 가나카페의 2026년 10월 전표이고, 전표당 분개는 2줄에서 3줄이다. 전표와 분개는 수정하지 않고 역분개로 정정한다.
기존 인덱스: 테이블마다 PRIMARY KEY, users.email, accounts.code, company_users(사업자, 사용자), fiscal_periods(사업자, 월), journal_entries.reversal_of_entry_id의 UNIQUE. FK 자식 컬럼에는 인덱스 없음
SQL: 13번의 P10-Q01, P10-Q02
EXPLAIN (ANALYZE, BUFFERS) 핵심 결과(P10-Q01): journal_entries는 Seq Scan, Filter (entry_date가 10월 AND company_id = 1), 4행 모두 반환, Buffers read=1. journal_lines는 Seq Scan, estimated rows 1070, actual rows 10, Buffers read=1. Execution Time 7.437 ms
```

## 14-2. AI 제안 검토

| AI 제안 | 수용 / 수정 / 보류 / 거절 | 실제 계획/데이터 근거 | 최종 판단 |
| --- | --- | --- | --- |
| 분개는 가장 빨리 커지는 테이블이고 P10-Q01의 JOIN과 P10-Q02의 WHERE가 모두 entry_id를 쓰기 때문에 journal_lines(entry_id) 인덱스를 만든다. | 수용 | 지금은 1페이지(Buffers read=1)라서 차이가 없지만, performance_lab에서 같은 구조인 FK 자식 컬럼 student_id에 인덱스를 만들었을 때 736페이지가 3페이지로 줄었다. | 바로 적용 |
| P10-Q02의 ORDER BY line_id까지 생각해 journal_lines(entry_id, line_id)로 만들 수도 있다. | 수정 | 전표 한 장의 분개는 2줄에서 3줄뿐이라서 정렬할 양이 거의 없다. 컬럼을 늘리면 인덱스만 커진다. | entry_id 단독으로 만든다 |
| 전표 목록은 항상 사업자 조건이 있고 기간은 범위 조건이기 때문에 journal_entries는 (company_id, entry_date)로 만들고 company_id를 앞에 둔다. | 보류 | 컬럼 순서는 맞다고 봤지만, 지금은 4행을 모두 반환(100%)해서 효과를 확인할 수 없다. | 대량 데이터로 검증한 뒤 적용 |
| 계정별 원장 조회를 위해 journal_lines(account_id) 인덱스도 검토할 수 있다. | 보류 | 보통예금처럼 자주 쓰는 계정은 분개의 많은 부분을 차지해서, performance_lab의 status(30%)처럼 Seq Scan이 나을 수 있다. 지금 데이터로는 그 비율을 알 수 없다. | 보류 |
| 통계가 실제 데이터와 다르기 때문에 인덱스를 판단하기 전에 ANALYZE를 먼저 실행한다. | 수용 | P10-Q01 계획에서 journal_lines의 estimated rows는 1070인데 actual rows는 10이었다. | 대량 데이터 검증 때 ANALYZE부터 실행 |
| 지금 데이터에서는 Seq Scan이 정상이기 때문에, 인덱스를 쓰게 하려고 설정을 바꾸지 않는다. | 수용 | 두 테이블 모두 1페이지만 읽었다. | 설정은 그대로 둔다 |

### AI가 제안한 인덱스 중 만들지 않기로 한 것이 있다면 이유

```text
journal_lines(account_id)는 자주 쓰는 계정이 분개에서 차지하는 비율을 지금 데이터로는 알 수 없기 때문에 만들지 않았다. (company_id, entry_date)는 컬럼 순서는 맞다고 봤지만 지금은 전표 전체를 반환해서 효과를 확인할 수 없기 때문에 보류했다. entry_id에 line_id를 더한 인덱스 대신 entry_id 단독으로 정했다.
```

### AI가 PostgreSQL 버전이나 데이터 분포를 무시하고 단정한 내용이 있었나요?

```text
버전과 데이터 규모, 실제 계획을 함께 전달해서 단정한 내용은 없었다. 하지만 FK 자식 컬럼에 인덱스를 두라는 것은 일반 원칙으로 말한 것이고, 지금 BalanceBook은 두 테이블이 1페이지뿐이라서 실제 계획에는 차이가 없다. 그래서 entry_id 인덱스를 바로 적용한 근거는 지금 계획이 아니라 performance_lab에서 같은 구조로 확인한 결과라는 점을 구분해서 적었다.
```

### AI가 만든 인덱스 제안을 실제 계획 없이 채택하면 위험한 이유

```text
AI는 내 서버의 버전, 데이터 분포, 캐시 상태를 볼 수 없어서 일반 원칙으로 답한다. 그대로 채택하면 쓰이지 않는 인덱스가 쌓여 쓰기와 저장 비용만 늘 수 있다. 그래서 AI 제안은 후보로만 받고, 같은 SQL의 전후 계획과 Buffers, 결과 행 수를 확인한 뒤 채택해야 한다.
```

---

# 15. 최종 성찰

아래 문장은 본인의 말로 작성합니다.

```text
1. 인덱스가 필요한지 판단할 때 가장 먼저 확인할 것은
   그 컬럼을 쓰는 반복 조회가 무엇이고 몇 행을 반환하는지, 그리고 인덱스를 만들기 전에 어떤 계획으로 얼마나 읽고 있는지다.

2. 같은 SQL의 인덱스 전후를 비교할 때 통제해야 할 조건은
   같은 SQL과 조건값, 같은 데이터와 통계, 같은 버전과 설정, 비슷한 캐시 상태이다.

3. Seq Scan이 항상 나쁜 것이 아닌 이유는
   반환할 행이 많거나 테이블이 작을 때는 순서대로 한 번 읽는 것이 가장 적게 읽기 때문이다.

4. 실행 시간 한 번보다 계획과 Buffers를 함께 보는 이유는
   시간은 실행할 때마다 달라지지만, 계획과 Buffers는 같은 조건이면 그대로라서 무엇이 줄었는지 보여 주기 때문이다.

5. 내 개인 프로젝트에서 아직 인덱스를 보류한 후보가 있다면 그 이유는
   (company_id, entry_date)는 사업자 수와 월별 전표 수에 따라 효과가 달라지는데, 지금 데이터가 전표 4장, 분개 10줄뿐이라서 전후 차이를 확인할 수 없기 때문이다.
```

---

# 16. 제출 체크리스트

- [x] `chapter10_answer.md`를 본인 저장소에 만들었다.
- [x] PostgreSQL 버전을 기록했다.
- [x] Chapter 07·08 기준 상태를 확인했다.
- [x] `performance_lab`의 10003 / 2 / 2003 / 100005 기준을 확인했다.
- [x] `03_baseline_explain.sql`을 후보 인덱스 생성 전에 실행했다.
- [x] 기준 실행 계획을 최소 3개 기록했다.
- [x] 후보 인덱스 3개의 근거를 먼저 작성했다.
- [x] 동일 SQL의 인덱스 전후 계획을 비교했다.
- [x] 실행 시간뿐 아니라 Scan, actual rows, Buffers, Index Cond를 확인했다.
- [x] `status` 단독 조건의 계획을 해석했다.
- [x] `ORDER BY`와 `LIMIT` 계획을 확인했다.
- [x] 인덱스 만능론 주장 2개를 반박했다.
- [x] `07_result_validation.sql`로 최종 상태를 확인했다.
- [x] 개인 프로젝트의 반복 조회 2개와 인덱스 후보를 작성했다.
- [x] AI 제안을 실제 실행 계획과 비교했다.
- [x] 핵심 캡처 3~4장만 넣었다.
- [x] 캡처에 비밀번호·개인정보가 없다.
- [x] GitHub 웹에서 Markdown과 이미지가 정상적으로 보인다.
- [x] 최종 답안을 commit/push했다.

---

# 17. LMS 제출 URL

아래 형식의 **본인 GitHub 파일 URL**을 LMS에 제출합니다.

```text
https://github.com/<본인-GitHub-ID>/<본인-저장소>/blob/main/assignments/chapter10/chapter10_answer.md
```

내 제출 URL:

```text
https://github.com/dhdbwls777/database-course-2026-2/blob/main/assignments/chapter10/chapter10_answer.md
```

> 저장소 메인 URL, 교수자 템플릿 URL, Raw URL이 아니라 **작성 완료된 본인 `chapter10_answer.md` 파일 화면 URL**을 제출합니다.
