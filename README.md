# Crewdy · 성인 대상 학원 AI 학습관리 플랫폼 (팀 READY)

강사가 수업 자료를 올리면 수강생이 원할 때 AI가 요약·카드·맞춤형 퀴즈를 만들고, 강사는 AI로 과제를 내고 과제 결과와 취약 유형을 보며 1:1로 답한다.

> **지금 단계:** 기획·설계 문서와 협업 규칙까지. 앱 코드는 스캐폴딩 전이고, 그 전에 정할 것은 [`decision` 이슈](https://github.com/team-study-READY/Crewdy/issues?q=is%3Aissue+is%3Aopen+label%3Adecision)에 있다. 다음 릴리스에 들어갈 변경은 열린 [`develop` → `main` 릴리스 PR](https://github.com/team-study-READY/Crewdy/pulls?q=is%3Apr+is%3Aopen+base%3Amain)에서 본다.

| 폴더 | 내용 |
| --- | --- |
| [docs](docs/README.md) | 문서 목차 — [01-overview](docs/01-overview) 개요 · [02-planning](docs/02-planning) 기획 · 03-design 설계(예정) · [04-development](docs/04-development) 개발 규칙·결정·회고 |
| [frontend](frontend) | pnpm workspace — 앱 `apps/app`(React 19 · TypeScript · Vite · PWA) / 공개 사이트 `apps/site`(Next.js 정적) (D-013) |
| [backend](backend) | Java 21 · Spring Boot 4 · MySQL · Redis (D-016 🟡) |
| `ai` (스캐폴딩 때 생성) | Python · FastAPI — PDF 글자 추출, AI 콘텐츠 생성 (D-017 🟡) |

## 먼저 읽을 문서

| 알고 싶은 것 | 문서 |
| --- | --- |
| 무엇을 왜 만드나 | [통합 기획안](docs/02-planning/학원%20스터디%20SaaS%20통합%20기획안.md) |
| 시장·경쟁 서비스 | [시장조사](docs/01-overview/시장조사.md), [학원피드백요청](docs/02-planning/학원피드백요청.md) |
| 도구·버전·구조 | [기술스택](docs/01-overview/기술스택.md), [아키텍처](docs/01-overview/아키텍처.html) |
| 코드 규칙·결정 | [개발규칙](docs/04-development/개발규칙.md), [결정기록](docs/04-development/결정기록.md) |
| 이전 프로젝트에서 깨진 것·막혔을 때 | [회고_교훈](docs/04-development/회고_교훈.md), [트러블슈팅](docs/04-development/트러블슈팅.md) |

## 협업

```
이슈 → 브랜치(develop에서) → PR → develop (CI ✅ + 리뷰 1명, Squash) → dev 서버
                                    └ 기획안 큰 버전 확정 또는 흐름 하나 완성: 릴리스 PR develop → main (QA Go/No-go + 승인, Merge commit) → 운영에 배포할 때만 v* 태그
```

- 기본 브랜치는 `develop`, `main`은 릴리스본(운영에 나간 버전은 `v*` 태그로 본다). 둘 다 보호 브랜치(관리자에게도 적용, 대화 해결 필수)이고 직접 push하지 않는다 (D-014, D-029 🟡).
- 자기 작업은 자기가 승인하지 않는다. `main` 머지·태그·레포 설정은 형상관리자 김예린(대행 양다연), 형상관리자 작업의 승인은 PM 최은정(부재 시 `develop` PR만 양다연 대행) (CONTRIBUTING 7장, D-015).
- 릴리스 PR(`develop` → `main`)은 Draft로 늘 열려 있고, 기획안의 큰 버전이 확정되거나 주요 흐름 하나가 완성되면 Ready for review로 바꾼다 (D-029 🟡). `main` → `develop` 역머지는 하지 않는다 — GitHub가 「develop is N commits behind main」이라고 보여 줘도 릴리스 머지 커밋뿐이라 PR을 만들지 않는다 (CONTRIBUTING 2-2).
- 브랜치·커밋·PR·릴리스 규칙: [CONTRIBUTING.md](CONTRIBUTING.md)
- AI(Claude Code)로 작업할 때: [CLAUDE.md](CLAUDE.md), [.claude/rules](.claude/rules), [AI_시작하기](docs/04-development/AI_시작하기.md), [AI_에이전트](docs/04-development/AI_에이전트.md)
- 문서 검사: `node scripts/check-docs.mjs` (CI `docs` job과 같음)

## 팀

[팀 소개](docs/01-overview/팀소개.md) — 최은정(PM) · 신아림(그로스) · 양다연(QA, 대행 형상관리자) · 김예린(DevOps·릴리스, 형상관리자) · 류다연(데이터·VoC)
