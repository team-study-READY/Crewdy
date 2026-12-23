---
name: ready-release-check
description: READY 마일스톤 릴리스 전에 develop → main 릴리스 PR을 열고 운영 태그(`v*`)를 붙여도 되는지 점검한다(CONTRIBUTING 2-2, 기술스택 7장). main에 없는 develop 커밋·PR, 반쯤 켜진 기능, 범위 위반, CI·의존성 경고, 마이그레이션·되돌리기 SQL, 배포 보안(CSP·actuator·시연 기능), dev 서버 확인 순서, 롤백 준비를 모아 Go / 조건부 / No-go 보고서와 릴리스 PR 본문·태그 명령 초안을 만든다. 읽기만 하고 PR 머지·태그·push·배포는 하지 않는다. "릴리스 점검", "main 머지 전", "배포 전 확인", "운영 올려도 돼?", "마일스톤 끝", "Go/No-go"이면 이 스킬을 쓴다.
---

# READY 릴리스 점검 (develop → main → 운영 태그)

기능 PR은 `develop`에 Squash로 들어가 dev 서버에 배포되고, 마일스톤이 끝나면 **`develop` → `main` 릴리스 PR**(Merge commit)을 머지한 뒤 **`v*` 태그로 운영 배포**한다 (D-014, CONTRIBUTING 2-2, 기술스택 7장). 이 스킬은 "이번 `develop`을 운영에 올려도 되는가"를 본다. Go/No-go 판단은 QA(PR 코멘트), 릴리스 PR 승인은 CONTRIBUTING 7장 「자기 작업은 자기가 승인하지 않는다」, 릴리스 PR 생성·태그·배포는 형상관리자가 한다. 이 스킬은 근거만 모은다.

❓ 태그 이름 형식(예: `v0.1.0`)과 운영 배포 워크플로는 아직 문서에 없다 (#29). 없으면 "미정"으로 보고하고 지어내지 않는다.

## 0. 이번 릴리스 범위 (main에 없는 develop)

```bash
git fetch origin --tags
git log --oneline --first-parent origin/main..origin/develop     # 이번에 나갈 PR (develop은 Squash라 커밋 하나 = PR 하나)
git describe --tags --abbrev=0 --match 'v*' origin/main 2>/dev/null   # 지난 운영 태그 (없으면 첫 릴리스)
gh pr list --state merged --base develop --limit 200 --json number,title,body,labels,mergedAt,milestone
```

`origin/main..origin/develop`에 있는 커밋의 PR만 본다. 마일스톤이 붙은 이슈가 아직 열려 있으면 「확인 필요」에 적는다. 첫 릴리스가 아니면 `main`과 `develop` 사이에 `main`에만 있는 커밋(릴리스 머지 커밋 말고)이 없어야 한다 — 있으면 누군가 `main`에 직접 넣은 것이다.

## 1. 점검 항목

| # | 무엇 | 어떻게 | 막는가 |
| --- | --- | --- | --- |
| A | **반쯤 켜진 기능** | 포함 PR 본문 첫 줄 `Closes`/`Refs`. `Refs`만 들어간 이슈는 미완 기능이다 → 사용자에게 보이는 화면·API가 열려 있는지 본다. BE만 들어가고 FE 짝 이슈가 안 들어간 기능도 같다 | 사용자에게 보이면 막음 |
| B | 범위 | 기획안 9장 Must 밖 기능, 기획안 16장·기술스택 9장 미정이나 열린 `decision` 이슈를 코드로 정한 것, 시연 기능이 `@Profile("!prod")` 밖에 있음 (D-009) | 막음 |
| C | CI | `develop` 최신 커밋의 `gh run list --branch develop` ✅, DB 테스트 SKIPPED 없음 (SKIPPED는 통과 아님). 열린 Dependabot 보안 경고 `gh api repos/{owner}/{repo}/dependabot/alerts?state=open` (403이면 "미검증(권한)") → 심각도별로 목록만 | ❌·SKIPPED면 막음. 보안 경고를 막을지는 문서에 기준이 없어 ❓ QA 판단 |
| D | 마이그레이션 | 범위 안 `db/migration` 파일 목록. 머지된 파일 수정 없음(`db-rules.sh`), PR마다 되돌리기 SQL이 적혀 있음 (기술스택 7장), 빈 DB 새 설치 + dev DB 재실행 up to date (ai-rules L3) | 되돌리기 없으면 막음 |
| E | 배포 보안 | dev에서 `curl -sI`로 CSP 헤더를 **앱(`apps/app`)·공개 사이트(`apps/site`) 주소 각각** 확인 (회고_교훈 2장, D-013), 운영 `/actuator`가 외부에서 막힘, 번들 비밀값 검사 통과, 운영 비밀값(GitHub Secrets·SSM)은 **설정됨 / 미설정**만 확인 (값을 읽지 않음) | 막음 |
| F | 문서·계약 | 범위 안 Controller·DTO·ErrorCode·STOMP 메시지·푸시·`api.ts`·`types.ts`·`mocks/`가 바뀌었으면 `ready-contract-checker`에 범위를 넘긴다. API·DB·권한이 바뀐 PR에 문서 수정이 같이 있는지 | ❌이면 막음 |
| G | CodeRabbit 미해결 | 포함 PR마다 아래 GraphQL로 `isResolved: false` 스레드. 수정 / 미룸 / 반영 안 함으로 분류 제안. 격리·개인정보·보안·데이터 손상이면 막는 항목 | 경우에 따라 |
| H | 롤백 준비 | 직전 운영 Docker 이미지 태그, 최근 RDS 스냅샷 시각, 출시 전 롤백 리허설 1회 여부 (기술스택 7장) | 첫 출시는 리허설 없으면 막음 |

```bash
gh api graphql -F owner=team-study-READY -F repo=Crewdy -F n=<PR> -f query='
query($owner:String!,$repo:String!,$n:Int!){repository(owner:$owner,name:$repo){pullRequest(number:$n){
  reviewThreads(first:100){nodes{isResolved path comments(first:1){nodes{author{login} body}}}}}}}'
```

## 2. dev 서버 확인 순서 (QA가 직접)

[verification](../../rules/verification.md) 경계표를 이번 범위에 맞춰 고른다. 최소:

1. 기획안 11장 흐름 중 이번에 바뀐 것: 초대 코드 가입 → 자료 열기 → 퀴즈 만들기 → 풀이 → 오답 복습 / 자료 등록 → 글자 읽기 완료 → 과제 만들기 → 반에 공유 / 질문 → 강사 답변
2. 학원 B에만 소속된 계정으로 학원 A 경로·A의 id → 404
3. 학생 계정이 받는 응답 JSON·STOMP 메시지·푸시에 다른 수강생의 `accountId`·`membershipId`·실명·연락처·점수·풀이·질문 없음
4. 같은 퀴즈를 동시에 두 번 제출 → 1건만 저장
5. 과제 마감·D-day: 시드는 상대 날짜 (개발규칙 9장). 00:00 KST 경계는 테스트 결과로 확인

## 3. 출력

```markdown
# 릴리스 점검: <태그 후보> (YYYY-MM-DD) · 범위 origin/main..<develop 커밋> (지난 태그 <PREV>)

## 판정: Go / 조건부 / No-go
한 줄 이유 (1장 표에서 「막음」이 된 항목이 하나라도 있으면 → No-go, 사람 판단만 남음 → 조건부, 모두 깨끗 → Go)

## 포함 PR
| PR | 제목 | 이슈 | Closes/Refs | 마이그레이션 | 문서 |

## 막는 것
## 확인 필요 (QA·형상관리자 판단)
## 반쯤 켜진 기능
## 마이그레이션 · 되돌리기
## CodeRabbit 미해결
## dev 서버 확인 (QA가 채움)
## 롤백 준비

## 릴리스 노트 초안
(사용자에게 보이는 변화만, 포함 PR 제목에서)

## 릴리스 PR 본문 초안
제목: chore(release): <마일스톤> <태그 후보>
- 판정, 포함 PR 목록(`Refs #n`, **Closes 쓰지 않음**), 해결한 막는 항목, 미룬 지적과 사유

## 릴리스 PR · 태그 명령 (형상관리자가 실행)
gh pr list --base main --head develop --state open     # 늘 열려 있는 Draft 릴리스 PR 번호 (CONTRIBUTING 2-2)
# 열린 PR이 없을 때만: gh pr create --base main --head develop --title "chore(release): <마일스톤> <태그>" --body-file release.md
gh pr edit <번호> --title "chore(release): <마일스톤> <태그>" --body-file release.md
gh pr ready <번호>      # 이미 Ready면 건너뜀
# QA Go/No-go 코멘트 + 승인(CONTRIBUTING 7장, 형상관리자가 연 PR은 PM) + CI ✅ 확인 뒤 Merge commit으로 머지
git switch main && git pull --ff-only
git tag -a <태그> -m "<요약>"
git push origin <태그>          # 운영 배포가 시작된다
gh release create <태그> --generate-notes
```

PR 「AI 사용」/릴리스 기록용 한 줄: `| 날짜 | <태그> | ready-release-check | 판정 | 사람이 바꾼 것: |`

## 지킬 것

- **읽기만 한다.** 릴리스 PR 생성·수정·Ready 전환·머지, `git tag`·`git push`·`gh release create`·배포 명령은 사람이 실행한다 (`.claude/settings.json`이 확인을 묻는다). 사람이 시켜도 **이 스킬은 실행하지 않고** 3장 명령 초안만 준다. 판정이 No-go면 그 사실을 먼저 말한다.
- 실행하지 못한 확인은 "미검증(이유)". dev 서버가 없거나 주소를 모르면 2장은 "QA 확인 필요"로 둔다.
- 운영 서버·DB에 쓰기 요청을 보내지 않는다. `.env`·비밀값 내용을 읽지 않는다.
