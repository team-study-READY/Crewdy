# AI(Claude Code)로 작업 시작하기

> 공동 에이전트·스킬을 받아서 쓰는 법. 무엇을 왜 두었는지는 [AI_에이전트](AI_에이전트.md), 규칙의 원본은 [ai-rules](../../.claude/rules/ai-rules.md).

## 0. 핵심

공동 에이전트·스킬은 **레포의 `.claude/` 안에 있다.** 따로 설치하지 않는다. 레포를 받고 Claude Code로 레포 폴더를 열면 적용되고, 바뀐 것은 `git pull`로 받는다.

```
.claude/
├─ settings.json   # 팀 권한 (막는 것·묻는 것)
├─ rules/          # ai-rules · security · verification
├─ agents/         # ready-pr-reviewer · ready-contract-checker (읽기 전용)
└─ skills/         # ready-issue-coder · ready-issue-splitter · ready-pr-review · ready-contract-check · ready-release-check
```

## 1. 처음 한 번

1. **Claude Code 준비:** Claude 데스크톱 앱의 Code 탭을 쓰거나, 터미널 CLI를 설치한다 (Windows PowerShell: `irm https://claude.ai/install.ps1 | iex`).
2. **GitHub CLI 로그인:** 스킬이 PR·이슈를 `gh`로 읽는다. `gh auth login`
3. **레포 받기:** `git clone https://github.com/team-study-READY/Crewdy.git` (기본 브랜치 `develop`)
   - 이미 받아 둔 사람: `git fetch --prune` → `git switch develop` → `git pull`
4. **Claude Code로 `Crewdy` 폴더 열기:** "이 폴더를 신뢰할까요?"에 허용해야 `.claude/settings.json`이 적용된다.
5. **확인:** 입력창에 `/`를 쳐서 `ready-`로 시작하는 스킬이 보이면 된다.

## 2. 매번

1. 작업 전 `develop`을 `git pull`. 공동 스킬이 바뀌었을 수 있으니 **받은 뒤에는 새 세션**을 연다. AI도 파일을 고치기 전에 최신 `develop`을 받고, 새 작업이면 브랜치를 만든다 ([ai-rules](../../.claude/rules/ai-rules.md) 「작업 시작」). **이슈 번호를 함께 말해 준다.**
2. **이슈부터.** 이슈 없는 PR은 `pr-check`가 막는다.
3. 브랜치는 `develop`에서 `종류/이슈번호-영문-요약`(예: `feat/12-quiz-submit`)으로 따고 PR도 `develop`으로. 본문 첫 줄 `Closes #12`(완료) 또는 `Refs #12`(일부) ([CONTRIBUTING](../../CONTRIBUTING.md) 2·3장).
4. **머지는 승인 1명 + 대화 해결 + CI ✅.** 관리자도 예외 없다. 승인 뒤 새 커밋을 올리면 다시 승인받는다. 고치지 않은 지적을 해결 처리하지 않는다.
5. `main` 머지·릴리스·태그는 형상관리자(김예린, 대행 양다연)만 한다. 형상관리자 작업은 PM이 승인하고, PM 부재 시 `develop` PR만 양다연이 대행한다 (CONTRIBUTING 7장).

## 3. 무엇을 언제 쓰나

| 상황 | 이렇게 말한다 | 도는 것 |
| --- | --- | --- |
| 이슈 구현·버그 수정 | "#12 구현해줘" 또는 `/ready-issue-coder #12` | `ready-issue-coder` — 분석 → 계획 → **사람 승인 대기** → 구현 → 검증 → 보고 |
| BE↔FE 계약 확인 | "ready-contract-checker로 이 브랜치 점검해줘" | 읽기 전용 에이전트 (Controller·DTO·`api.ts`·`types.ts` 대조) |
| PR 올리기 전 | "ready-pr-reviewer로 점검해줘" | 읽기 전용 에이전트 — L2·L3는 **필수** ([ai-rules](../../.claude/rules/ai-rules.md) 작업 등급) |
| 남의 PR 리뷰 | "#40 리뷰해줘" | `ready-pr-review` 스킬 |
| 기획안 → 이슈 초안 | `/ready-issue-splitter` 로만 | 초안만, 이슈 생성은 사람 |
| 마일스톤 릴리스 전 | "릴리스 점검해줘" | `ready-release-check` — Go/No-go·릴리스 PR 본문 초안, 태그·머지는 사람 |

- 스킬은 요청 내용을 보고 Claude가 고른다. 이름을 꼭 말하지 않아도 된다 (`ready-issue-splitter`만 `/` 명령으로).
- **Claude가 묻는 것:** 커밋(작업 브랜치에 `develop`을 합치는 머지 커밋은 제외)·push·PR·이슈 생성·수정·댓글·닫기, 태그·라벨, rebase, `gh api` 쓰기, 레포·워크플로 설정. 매번 확인을 받는 게 정상이다.
- **막혀 있는 것:** `.env`·키·`secrets/` 읽기, `develop`·`main` 직접 push(`HEAD:main` 같은 우회 포함), force push, 레포·이슈·릴리스 삭제, 비밀값·변수 변경, `gh api` DELETE, PR 승인, 보호 규칙을 건너뛰는 머지(`--admin`). 막혀서 일이 안 되면 설정을 풀지 말고 팀에 알린다.
- **AI는 도구다:** 커밋·PR 본문에 AI 공동 작성자 표기(Claude 공동 작성자 줄, Claude Code로 만들었다는 꼬리말)를 넣지 않는다. 팀 `settings.json`의 `attribution`이 기본 표기를 꺼 두었고, 그래도 들어가면 `pr-check`가 막는다. AI는 사용자가 PR 번호를 지정해 시키기 전에는 `main`에 머지하지 않는다 ([ai-rules](../../.claude/rules/ai-rules.md) 「main 머지와 승인」).
- PR 본문 「AI 사용」 칸에 쓴 스킬·에이전트 이름을 적는다 ([AI_에이전트](AI_에이전트.md) 5장 — 석 달 미사용 공동 스킬 삭제의 근거).

## 4. 개인 스킬 (선택)

| 무엇 | 어디 | 공유 |
| --- | --- | --- |
| 나만 쓰는 스킬 | `~/.claude/skills/<이름>/SKILL.md` | 내 컴퓨터만 |
| 이 레포 전용 개인 지시 | 레포 루트 `CLAUDE.local.md` | git 제외 |
| 개인 권한 | `.claude/settings.local.json` | git 제외 |

- 이름을 `ready-`로 시작하지 않는다. 공동 규칙을 덮어쓰지 못한다 (팀 설정이 막은 것은 개인 설정으로 안 풀린다).
- 직군별 추천은 [AI_에이전트](AI_에이전트.md) 4장. 두 사람 이상이 같은 개인 스킬을 쓰면 PR로 공동에 올린다. 공동 스킬 수정도 PR + 리뷰 1명.

## 5. 결정 이슈를 모아서 정할 때

결정 이슈(라벨 `decision`)는 코드가 아니라 회의로 정한다. 코딩용 에이전트는 쓰지 않는다.

1. **회의 전:** 각자 이슈에 댓글. Claude에게 "decision 이슈 댓글 정리해줘"라고 하면 쟁점을 표로 모은다.
2. **회의 후:** 정해진 것을 문서 PR 하나로 — [결정기록](결정기록.md)에 D-번호, 기획안 16장·[기술스택](../01-overview/기술스택.md) 9장 미정 항목 정리. 🟡 → ✅는 사람이 바꾼다.
3. **닫기:** PR 본문에 정해진 이슈를 모두 `Closes #15, closes #16`처럼 적으면 `develop` 머지 때 닫힌다. 일부만 정해졌으면 `Refs` ([CONTRIBUTING](../../CONTRIBUTING.md) 4장).

> 미검증: 에이전트를 `@`로 지정하는 방식은 Claude Code 버전마다 달라 적지 않았다. 이름을 말로 부르면 된다.
