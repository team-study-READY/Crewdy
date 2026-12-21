# READY · 학원 스터디 SaaS (가칭)

같은 학원 수강생끼리, 연락처 교환 없이, 정해진 기간 동안 공부만 같이 하는 스터디 공간.

> **지금 단계:** 기획·설계 문서와 협업 규칙까지. 앱 코드는 스캐폴딩 전이고, 그 전에 정할 것은 [`decision` 이슈](https://github.com/team-study-READY/readyready/issues?q=is%3Aissue+is%3Aopen+label%3Adecision)에 있다. 마지막 릴리스: `main` ← `chore(release): 개발 기반 v0.1.0`.

| 폴더 | 내용 |
| --- | --- |
| [docs](docs/README.md) | 문서 목차 — [01-overview](docs/01-overview) 개요 · [02-planning](docs/02-planning) 기획 · 03-design 설계(예정) · [04-development](docs/04-development) 개발 규칙·결정·회고 |
| [frontend](frontend) | pnpm workspace — 앱 `apps/app`(React 19 · TypeScript · Vite · PWA) / 공개 사이트 `apps/site`(Next.js 정적) (D-013) |
| [backend](backend) | Java 21 · Spring Boot 4 · PostgreSQL · Redis |

## 먼저 읽을 문서

| 알고 싶은 것 | 문서 |
| --- | --- |
| 무엇을 왜 만드나 | [통합 기획안](docs/02-planning/학원%20스터디%20SaaS%20통합%20기획안.md) |
| 시장·경쟁 서비스 | [시장조사](docs/01-overview/시장조사.md), [유사서비스조사](docs/01-overview/유사서비스조사.md) |
| 도구·버전·구조 | [기술스택](docs/01-overview/기술스택.md), [아키텍처](docs/01-overview/아키텍처.html) |
| 코드 규칙·결정 | [개발규칙](docs/04-development/개발규칙.md), [결정기록](docs/04-development/결정기록.md) |

## 협업

```
이슈 → 브랜치(develop에서) → PR → develop (CI ✅ + 리뷰 1명, Squash) → dev 서버
                                    └ 마일스톤 끝: 릴리스 PR develop → main (Merge commit) → v* 태그 → 운영
```

- 기본 브랜치는 `develop`, `main`은 운영 배포본. 둘 다 보호 브랜치이고 직접 push하지 않는다 (D-014).
- 브랜치·커밋·PR·릴리스 규칙: [CONTRIBUTING.md](CONTRIBUTING.md)
- AI(Claude Code)로 작업할 때: [CLAUDE.md](CLAUDE.md), [.claude/rules](.claude/rules), [AI_시작하기](docs/04-development/AI_시작하기.md), [AI_에이전트](docs/04-development/AI_에이전트.md)
- 문서 검사: `node scripts/check-docs.mjs` (CI `docs` job과 같음)

## 팀

[팀 소개](docs/01-overview/팀소개.md) — 최은정(PM) · 신아림(그로스) · 양다연(QA) · 김예린(DevOps·릴리스) · 류다연(데이터·VoC)
