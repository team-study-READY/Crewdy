# CLAUDE.md — READY에서 AI로 작업할 때

성인 대상 학원용 AI 학습관리 플랫폼 Crewdy (B2B2C SaaS, 토익에 한정하지 않는다, D-018). 강사가 수업 자료를 올리면 수강생이 **요청할 때만** AI가 요약·카드·맞춤형 퀴즈를 만들고(본인만 봄), 강사는 AI로 과제를 내고 과제 결과를 보며 1:1로 답한다. 기획안 v0.5 기준이다. D-018~D-028은 ✅, 나머지 🟡·❓는 합의 전이다.
모노레포: `frontend/`(pnpm workspace: `apps/app` Vite + React 19 PWA, `apps/site` Next.js 공개 사이트), `backend/`(Java 21 · Spring Boot 4 · MySQL · Redis), `ai/`(Python · FastAPI, 스캐폴딩 때 생성), `docs/`. DB와 AI 서버는 팀 합의 전 🟡 (D-016, D-017).

## 먼저 읽을 곳

| 알고 싶은 것 | 파일 |
| --- | --- |
| 무엇을 왜 만드나, 기능·역할·정책 | `docs/02-planning/학원 스터디 SaaS 통합 기획안.md` (장 번호로 인용) |
| 도구·버전·패키지 구조 | `docs/01-overview/기술스택.md` |
| **코드 규칙 (꼭 기억할 10개)** | `docs/04-development/개발규칙.md` |
| 결정 번호 `D-xxx`, 지표 정의 | `docs/04-development/결정기록.md` |
| 이전 프로젝트에서 무엇이 깨졌나 | `docs/04-development/회고_교훈.md` |
| 브랜치·커밋·PR | `CONTRIBUTING.md` |
| 공동 에이전트·스킬, 개인 스킬 | `docs/04-development/AI_에이전트.md` |

## 규칙

- 공통 AI 규칙: `.claude/rules/ai-rules.md` (작업 절차·작업 등급 L0~L3·범위), `.claude/rules/security.md`, `.claude/rules/verification.md`.
- 기획안의 장 번호, 결정 번호, 테이블·API 이름은 문서 그대로 쓴다. 문서에 없으면 지어내지 않고 ❓로 표시해 묻는다.
- 문서와 코드가 다르면 문서가 기준이다. 코드에 맞춰 문서를 몰래 고치지 않고 차이를 보고한다.
- 기획안 9장 Must 밖의 기능을 구현하지 않는다. 기획안 16장·기술스택 9장 미정 사항과 열린 `decision` 이슈를 임의로 정해 구현하지 않는다.

## READY에서 특히 조심할 것

1. **수강생끼리 보이지 않기:** 수강생에게 가는 응답에 다른 수강생의 `accountId`·`membershipId`·실명·연락처·점수·풀이·질문이 없어야 한다. REST 응답뿐 아니라 STOMP 메시지·푸시도 같다. 1:1 대화는 당사자만 읽는다. 수강생이 스스로 만든 콘텐츠와 결과는 강사에게도 주지 않는다(질문에 붙인 부분은 예외 🟡, 기획안 5-2). (개발규칙 1-2, D-004, D-021)
2. **학원 격리:** 현재 학원은 경로로 받고 서버가 소속을 확인한 뒤에만 쓴다. 요청 본문의 `academy_id`는 믿지 않는다. 다른 학원 자원은 404. 학습 목표 같은 개인 데이터는 `account_id` 소유. (개발규칙 2장, D-011)
3. **시간:** `LocalDateTime.now()` 금지, 주입한 `Clock`. 기준 `Asia/Seoul`. (D-007)
4. **두 번 오는 요청:** 쓰기 API는 멱등. AI 사용 한도와 초대 코드 횟수는 잠금 + 경합 테스트. (개발규칙 5장)
5. **이력:** 상태를 바꾸면 `*_history`에 한 줄. 풀이는 덮어쓰지 않는다. 자료·과제를 내릴 때, 탈퇴할 때, 보관 기간(1년)이 끝났을 때만 지운다. (D-002, D-024)
6. **AI에 보내는 값:** 허용 목록(기획안 6-1)에 있는 것만 보낸다. 이름·연락처·회원 ID·학원·반 이름·1:1 대화 원문은 보내지 않는다. AI 서버는 Spring의 `ai` 패키지만 부른다. 숫자는 서버가 계산하고 AI는 설명만 한다. (개발규칙 6장, D-017, D-025)

## 명령 (스캐폴딩 후 채운다)

| 어디서 | 명령 | 뜻 |
| --- | --- | --- |
| 루트 | `node scripts/check-docs.mjs` | 문서 상대 링크 검사 |
| `backend/` | `./gradlew build` | 컴파일 + 테스트(ArchUnit 포함, Testcontainers는 Docker 필요) |
| `frontend/` | `pnpm lint && pnpm typecheck && pnpm test && pnpm build` | CI와 같은 순서 (workspace 루트에서 두 앱 모두) |

## 깃

- **파일을 고치기 전에** `git fetch origin`으로 최신 `develop`을 받고, 새 작업이면 거기서 새 브랜치를 만들어 시작한다. push 직전에 다시 확인한다 (ai-rules 「작업 시작」).
- 사용자가 시킬 때만 커밋·push·PR을 한다(작업 브랜치에 `develop`을 합치는 머지 커밋은 예외, ai-rules 「작업 시작」). `develop`·`main`에 직접 커밋·push하지 않는다. force push 금지.
- 작업 브랜치는 `develop`에서 따고 PR도 `develop`으로. `main`은 `develop` → `main` 릴리스 PR만 (CONTRIBUTING 2-2, D-014).
- `main` 대상 PR은 사용자가 PR 번호를 지정해 지시하기 전에는 머지하지 않는다. PR 승인도 하지 않는다 (ai-rules 「main 머지와 승인」, D-015). 형상관리자는 CONTRIBUTING 7장.
- 커밋·PR 본문에 `Co-authored-by: Claude`나 "Generated with Claude Code"를 넣지 않는다 (AI는 도구, 책임은 사람, pr-check가 막는다).
