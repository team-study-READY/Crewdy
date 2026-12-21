# READY · 학원 스터디 SaaS (가칭)

같은 학원 수강생끼리, 연락처 교환 없이, 정해진 기간 동안 공부만 같이 하는 스터디 공간.

| 폴더 | 내용 |
| --- | --- |
| [docs/기획](docs/기획) | 기획안, 요구사항, 운영 정책 |
| [docs/설계](docs/설계) | [기술 스택](docs/설계/기술스택.md), [아키텍처](docs/설계/아키텍처.html), [개발 규칙](docs/설계/개발규칙.md), [결정 기록](docs/설계/결정기록.md), [회고 교훈](docs/설계/회고_교훈.md), ERD, API 명세 |
| [docs/기록](docs/기록) | [트러블슈팅](docs/기록/트러블슈팅.md) |
| [frontend](frontend) | 앱: React 19 · TypeScript · Vite · PWA / 공개 사이트: Next.js (정적) |
| [backend](backend) | Java 21 · Spring Boot 4 · PostgreSQL · Redis |

## 시작하기

- 협업 흐름·이름 규칙: [CONTRIBUTING.md](CONTRIBUTING.md)
- AI(Claude Code)로 작업할 때: [CLAUDE.md](CLAUDE.md), [.claude/rules](.claude/rules)
- 문서 검사: `node scripts/check-docs.mjs`

## 팀

모든 팀원이 기능 개발에 참여하고, 직군은 그 위에 얹는 책임 영역이다. 기술 영역별 담당은 [기술 스택 1장](docs/설계/기술스택.md#1-직군과-기술-담당) 참고.

| 이름 | 직군 |
| --- | --- |
| 최은정 | PM |
| 신아림 | 그로스 마케터 |
| 양다연 | QA 엔지니어 |
| 김예린 | DevOps·릴리즈 매니저 |
| 류다연 | 데이터·VoC |
