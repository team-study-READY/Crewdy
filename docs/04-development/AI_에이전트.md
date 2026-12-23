# AI 에이전트·스킬 구성

> 팀 READY · v0.1 (2026-12-21) · 결정 D-012 🟡
> 근거: 이전 프로젝트 4팀의 `.claude/` 원문과 머지된 PR 본문의 사용 기록 ([회고_교훈](회고_교훈.md) 3·4장). 규칙의 원본은 [ai-rules](../../.claude/rules/ai-rules.md)이고, 이 문서는 **무엇을 왜 두었나**와 개인 스킬 안내만 적는다.

> 처음 받아서 쓰는 법은 [AI_시작하기](AI_시작하기.md).

## 1. 한눈에

| 구분 | 어디 | 누가 고치나 | 이름 |
| --- | --- | --- | --- |
| **공동** | 레포 `.claude/agents/`·`.claude/skills/` | PR로만 (리뷰 1명) | `ready-` 로 시작 |
| **개인** | 각자 `~/.claude/skills/`, 레포 전용 개인 지시는 `CLAUDE.local.md`, 개인 권한은 `.claude/settings.local.json` (둘 다 git 제외) | 본인 | `ready-` 를 쓰지 않는다 (공동과 이름이 겹치지 않게) |

- 개인 스킬은 공동 규칙(CLAUDE.md, `.claude/rules/`, `.claude/settings.json`)을 덮어쓰지 못한다. 충돌하면 공동 규칙이 이긴다.
- **두 사람 이상이 같은 개인 스킬을 쓰면** PR로 공동 스킬로 올린다. 공동 스킬이 석 달 동안 PR 「AI 사용」에 한 번도 나오지 않으면 지운다.

## 2. 공동 에이전트·스킬

에이전트는 **읽기 전용 점검**만 한다. 절차와 출력 형식의 원본은 스킬 하나이고, 에이전트는 그 스킬을 싣고 떨어진 맥락에서 돈다 (차곡 방식: 절차를 두 곳에 쓰지 않는다).

| 이름 | 종류 | 언제 | 하는 일 | 쓰기 |
| --- | --- | --- | --- | --- |
| `ready-pr-reviewer` → `ready-pr-review` | 에이전트 + 스킬 | L2·L3 PR 전 필수, 리뷰어가 볼 때 | diff를 개발규칙·결정기록·기획안과 대조, 심각도별 지적·빠진 테스트·직접 실행 순서·코멘트 초안. CI ❌면 "머지하지 않음" | 없음 |
| `ready-contract-checker` → `ready-contract-check` | 에이전트 + 스킬 | diff에 Controller·DTO·ErrorCode·STOMP 메시지·푸시·`api.ts`·`types.ts`·`mocks/` | BE ↔ FE (명세가 생기면 명세까지) 대조, 학생 응답·메시지 금지 키 | 없음 |
| `ready-issue-coder` | 스킬 | "#12 구현해줘", 버그 | 분석 → 계획 → **승인 대기** → 구현 → 검증 → 보고. 버그는 재현 테스트부터 | 코드 |
| `ready-issue-splitter` | 스킬 (사람이 `/ready-issue-splitter`로만) | 기획안 Must를 이슈로 나눌 때 | BE·FE 짝 이슈 초안, 순서표, 파일 겹침표 | 없음 (초안만) |
| `ready-release-check` | 스킬 | 릴리스(`develop` → `main` PR, `v*` 태그) 전 | `main`에 없는 `develop` PR, 반쯤 켜진 기능, CI·의존성 경고, 마이그레이션 되돌리기, 배포 보안, 롤백 준비 → Go / 조건부 / No-go, 릴리스 노트·태그 명령 초안 | 없음 (PR·태그는 사람) |

흐름: `ready-issue-splitter`(초안) → 사람이 이슈 생성 → `ready-issue-coder` → `ready-contract-checker` → `ready-pr-reviewer` → PR(`develop`) → 리뷰어 승인 → Squash 머지(dev 서버) → 릴리스 기준(CONTRIBUTING 2-2)이 차면 `ready-release-check` → QA Go → `develop` → `main` 릴리스 PR(Merge commit) → 운영에 배포할 때만 DevOps가 `v*` 태그.

## 3. 왜 이 다섯인가 — 4팀 사용 기록

PR 본문에 이름이 나온 횟수 (차곡은 PR 「AI 사용」 칸, 나머지는 본문 전체 검색. 호출 로그가 아니라 사람이 적은 기록이다).

| 이전 팀 항목 | PR 언급 | READY |
| --- | --- | --- |
| 차곡 `pr-reviewer` 에이전트 | 342 (BE 머지 PR의 약 74%) | **가져옴** → `ready-pr-reviewer` |
| 차곡 `contract-checker` 에이전트 | 144 | **가져옴** → `ready-contract-checker` |
| 차곡 `issue-coder` + `bug-fix` | 40 + 11 | **합쳐서 가져옴** → `ready-issue-coder` (분량 1/2) |
| 돌아올개 `issue-splitter` | 1 (요구사항 58 → 이슈 초안 35, 한 번에) | **가져옴** → `ready-issue-splitter` |
| 차곡 `release-check` | 15 | **줄여서 가져옴** → `ready-release-check`. `develop → main` 릴리스 PR(Merge commit)과 `v*` 태그 전 점검 (CONTRIBUTING 2-2). 레포 3개 묶음·M2~M5 단계 판정은 뺌 |
| 차곡 `scope-guard`·`scope-keeper` | 8 | 뺌. ai-rules 「범위」로 충분. PM 개인 스킬 후보 |
| 차곡 `seed-data`·`seed-builder` | 13 | 스킬 대신 규칙 한 단락 ([개발규칙 9장](개발규칙.md#9-테스트-이름) 시드) |
| 차곡 `issue-writer`, `spec-sync` 모드 A·B | 5, 10 | 뺌. splitter와 contract-check가 핵심을 맡는다 |
| LOCORI·Keepsy `review-brief`, `doc-editor`, LOCORI 스킬 5개 | 0~5 | 뺌. 사용 기록이 거의 없다 |

함께 피한 것:

- **같은 결정 문장을 여러 파일에 복사** (차곡: 예외 문장 7곳, `ai-rules.md` 17커밋). 스킬은 문서·결정 번호를 링크만 한다.
- **한 번 만들고 방치된 규칙 파일** (Keepsy: 결정이 바뀐 뒤 `git-workflow.md`만 옛 내용). 결정이 바뀌는 PR에서 `.claude/`도 `grep`한다.
- **300줄짜리 `settings.json`** (차곡). READY는 deny·ask 핵심만 둔다.
- **스킬과 에이전트에 같은 절차를 두 벌** (차곡 `pr-review` 스킬 단독 사용 11건 — 에이전트가 사실상 대체).

## 4. 개인 스킬 추천 (직군별, 각자 `~/.claude/skills/`)

필요한 사람만 만든다. 만들 때 이 레포의 문서·결정 번호를 **링크**하고 복사하지 않는다.

| 직군 | 추천 개인 스킬 | 근거 |
| --- | --- | --- |
| PM (최은정) | 회의 결정 → [결정기록](결정기록.md) `D-xxx 🟡` 행 초안 · 기능 요청이 9장 Must 안인지 판정 | 차곡 scope-guard를 주로 PM이 썼다 |
| 그로스 (신아림) | 공개 사이트 문구·요금제 표 점검, GA4 이벤트 이름 점검 (공개 사이트만, 앱에는 GA4 없음) | 기술스택 3장 GA4 |
| QA (양다연) | [verification](../../.claude/rules/verification.md) 경계표로 테스트 시나리오 작성 · 버그 리포트를 이슈 템플릿 칸으로 정리 | 회고_교훈 1장 9·15번 |
| DevOps·릴리스 (김예린) | 배포 스크립트·인프라 작업 메모 (배포 전 점검은 공동 `ready-release-check`) | 기술스택 7장 |
| 데이터·VoC (류다연) | 지표 정의(D-005) ↔ 집계 SQL의 분모·관찰 창 대조 · 인터뷰 메모 → 이슈 초안 | 회고_교훈 1장 3번 |
| 개발자 각자 | 자기 커밋·리팩터링 습관 | — |

## 5. PR에 남기기

PR 템플릿 「AI 사용」에 쓴 스킬·에이전트 이름을 한 줄 적는다. 차곡만 이것을 적어서 무엇이 실제로 쓰였는지 셀 수 있었다. 3장의 "석 달 미사용이면 삭제"도 이 기록으로 판단한다.
