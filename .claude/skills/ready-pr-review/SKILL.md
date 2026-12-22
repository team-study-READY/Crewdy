---
name: ready-pr-review
description: READY PR을 머지 전에 점검한다. PR diff·본문·CI를 개발규칙·결정기록·기획안과 대조해 심각도별 지적, 빠진 테스트, 직접 실행 확인 순서, 리뷰 코멘트 초안을 만든다. 승인·코멘트 게시·머지는 하지 않는다. "PR 리뷰", "#n 봐줘", "PR 올리기 전에 봐줘", "이 브랜치 점검"이면 이 스킬을 쓴다. 작업 등급 L2·L3는 PR 전에 필수, L1은 선택, L0에는 쓰지 않는다.
---

# READY PR 점검

코드 규칙의 원본은 [개발규칙](../../../docs/04-development/개발규칙.md), 등급·검증은 `.claude/rules/`다. 여기에 규칙을 복사하지 않고 **놓치기 쉬운 것을 순서대로** 본다. 취향보다 결함 위험이 먼저다.

## 1. 가져오기

- PR이 있으면: `gh pr view <n> --json title,body,baseRefName,headRefName,files` · `gh pr diff <n>` · `gh pr checks <n>` · 연결 이슈 `gh issue view <n>`
- PR 전 자가 점검이면: `git fetch origin` · `git diff origin/develop...HEAD` · `git log origin/develop..HEAD`. 결론은 "올려도 됨 / 고친 뒤 올림", 코멘트 초안 대신 PR 템플릿에서 빠진 칸을 알려 준다.
- 둘 다: 열린 결정 `gh issue list --label decision --state open` (2번 「범위」에서 쓴다)

## 2. 검토 순서

| # | 무엇 | 기준 | 위반이면 |
| --- | --- | --- | --- |
| 0 | 형식·CI | base `develop` (릴리스 PR만 `develop` → `main`, CONTRIBUTING 2-2), 제목 `type(scope): …`(pr-check), 본문 첫 줄 `Closes #n`(이슈 완료) 또는 `Refs #n`(일부, CONTRIBUTING 2-1). **`gh pr checks`에 ❌가 하나라도 있으면 "머지하지 않음"**. Draft는 판단하지 않는다 | blocker |
| 1 | 완료 조건 | `Closes`면 이슈 「완료 조건」 전체를 채웠는가. `Refs`면 PR 본문에 적은 범위만 | major |
| 2 | 범위 | 기획안 9장 Must 밖 기능, 기획안 16장·기술스택 9장 미정이나 열린 `decision` 이슈를 코드로 정함, 이슈 밖 리팩터링, 미리 만든 빈 화면·API·테이블 | blocker |
| 3 | 학원 격리 | 소속 확인 없이 경로 `academyId` 사용, 본문의 `academy_id`를 믿음, 다른 학원 자원에 403(404여야 함), 개인 데이터에 `account_id` 조건 없음, STOMP 구독·전송에 소속·채널 멤버 검사 없음 (개발규칙 2장, D-011) | blocker |
| 4 | 인증·권한 | API에 역할 검사가 없거나 기획안 8장 표와 다름(화면 숨김은 검사가 아님), 강사가 담당 강좌 밖을 봄, 토큰에 학원·역할을 담음, 세션을 끊는 사건에 `token_version`을 안 올림, 로그인·초대 코드·재설정 메일에 요청 제한 없음 (개발규칙 6장, D-006·D-011) | blocker |
| 5 | 익명·개인정보 | 학생용 DTO·STOMP 메시지·푸시에 `accountId`·`membershipId`·실명·연락처, 익명 매핑을 `moderation` 밖에서 풂, 로그에 토큰·실명·채팅 원문, 연락처 필터를 안 거친 자유 입력 (D-004, 개발규칙 6장) | blocker |
| 6 | 집계·AI | 대시보드·리포트로 학원에 개인 단위 값을 줌(신고 건 처리·별도 동의는 예외, 기획안 8·10장), 5명 미만 칸에 숫자, `report`가 채팅·질문 원문을 읽음, 공부 시간 순위·미인증자 표시, AI에 닉네임·원문을 보냄 (기획안 4장 원칙 5·5-4·5-5, 개발규칙 3장, 기술스택 6장, D-008) | blocker |
| 7 | 시간·상태 | `now()` 직접 호출, 시간 조건 없는 전이, 이력 없이 덮어쓰기 (D-002, D-007) | blocker |
| 8 | 쓰기 안전 | 멱등 키·UNIQUE 없는 쓰기 API, 잠금 없이 세는 정원·방 개수, 잠금 순서 계정 → 그룹 (개발규칙 5장) | blocker |
| 9 | 구조 | 다른 도메인 내부 import, Controller의 업무 규칙·try/catch, 범용 ErrorCode, 400/409 혼용, 한 번만 쓰는 인터페이스·유틸 (개발규칙 3장) | major |
| 10 | DB | 머지된 마이그레이션 수정, 복합 FK 빠짐, `ddl-auto`가 validate 아님, 데이터 인벤토리에 없는 개인정보 칸 | blocker |
| 11 | 운영 안전 | 시연·테스트 기능이 `@Profile("!prod")` 밖에 있음 (개발규칙 1-10, D-009) | blocker |
| 12 | 테스트 증거 | 다른 학원 404 · 역할별 거부 · 학생 응답 키 · 경합 · 시간 경계 · 이력 1행 중 해당하는 것. 실행 기록 없는 "통과"는 미검증, SKIPPED는 통과 아님. 테스트·ArchUnit·보안 규칙을 약하게 바꿔 통과시켰으면 blocker | major |
| 13 | 문서 동기화 | API·DB·권한이 바뀌었는데 같은 PR에 문서 수정이 없음, 코드에 맞춰 문서를 슬쩍 고침, 결정 번호(D-xxx)가 결정기록에 없음 | major |
| 14 | FE | feature 간 import, 손으로 하는 목록 재조회, 409 뒤 무효화 누락, 확인창 없는 되돌릴 수 없는 버튼, `VITE_*`·`NEXT_PUBLIC_*` 비밀값 (개발규칙 7장) | major |
| 15 | AI 표기 | 커밋·PR에 AI 공동 작성자 표기 없음, PR 「AI 사용」에 쓴 스킬·에이전트 | minor |

지적마다 근거(문서 절·결정 번호·규칙 번호)를 단다. 근거가 없으면 지적하지 않는다. 문제가 없으면 억지로 만들지 않는다.

## 3. 직접 실행 확인 순서

리뷰어가 브랜치를 받아 따라 할 순서: 실행 명령(CLAUDE.md 「명령」), 화면 이동과 기대 결과. 격리에 닿으면 학원 B 계정으로 같은 요청 → 404. 시간에 닿으면 어느 시드가 어떤 상태가 되어야 하는지.

## 4. 출력

```markdown
## 결론: 머지 가능 / 고친 뒤 다시 확인 / 머지하지 않음
한 줄 이유 (blocker 1개 이상 → 머지하지 않음, major만 → 고친 뒤 다시 확인)

## 지적
| 심각도 | 파일:줄 | 문제 | 근거 | 최소 수정 |
| --- | --- | --- | --- | --- |

## 빠진 테스트
## 직접 실행 확인 순서
## 리뷰 코멘트 초안
```

맨 끝 한 줄: "머지는 리뷰어가 승인하고 CI ✅를 확인한 뒤 GitHub에서 합니다."
PR 「AI 사용」용 한 줄: `| 날짜 | PR #n | ready-pr-reviewer | blocker n · major n | 사람이 바꾼 것: |`

`gh pr review`·`gh pr comment`·`gh pr merge`는 실행하지 않는다. 코멘트는 초안으로만 돌려준다.
