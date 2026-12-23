---
name: ready-contract-check
description: READY의 API 계약을 대조한다. 백엔드 Controller·DTO·ErrorCode와 프론트 features/*/api.ts·types.ts, STOMP 메시지가 서로(그리고 API 명세 문서가 생기면 명세와) 같은지, 수강생용 응답·메시지에 들어가면 안 되는 키가 없는지 본다. 고치지 않고 어긋난 곳만 표로 보고한다. diff에 Controller·DTO·ErrorCode·STOMP 메시지·푸시·api.ts·types.ts·mocks/가 있을 때, BE·FE를 처음 연결했을 때, 기능 묶음이 끝났을 때 쓴다. "API 계약 점검", "프론트랑 백 안 맞아", "필드 이름 달라"이면 이 스킬을 쓴다.
---

# READY API 계약 점검

## 기준

- **API 명세 문서는 아직 없다 ❓.** 생기기 전까지는 백엔드를 기준으로 프론트를 대조하고, 서로 다른 곳은 "어느 쪽이 맞는지 ❓"로 둔다. 명세가 생기면 명세가 기준이고 코드에 맞춰 명세를 고치지 않는다.
- 응답 키 규칙은 문서가 기준이다: 수강생 역할 응답(REST·STOMP·푸시)에 다른 수강생의 `accountId`·`membershipId`·실명·연락처·점수·풀이·질문이 없다 (D-004, 개발규칙 1장 2번).

## 볼 곳

| 쪽 | 볼 곳 |
| --- | --- |
| 백엔드 | Controller 매핑(클래스 `@RequestMapping` + 메서드), 요청·응답 DTO(역할별 DTO 포함), `ErrorCode`, 전역 예외 처리기, STOMP(`@MessageMapping`·`@SubscribeMapping`·`SimpMessagingTemplate` 전송)와 푸시의 목적지·내용 |
| 프론트 | `features/*/api.ts`의 경로·메서드·보내는 필드, `features/*/types.ts`, `mocks/`, 화면이 읽는 응답 필드, STOMP 구독·전송 경로와 메시지 타입, 푸시 수신 처리 |

범위를 받는다: 전체 / 도메인 / 브랜치·PR. 브랜치·PR이면 `git fetch origin` 뒤 `git diff origin/develop...HEAD --name-only`로 위 파일만 먼저 추린다. 범위가 넓으면 백엔드 → 프론트 순서로 나눠 읽고 합친다.

## 확인 항목

- 경로(`/api/academies/{academyId}/…` 형태와 개인 경로), 메서드, 필드 이름(camelCase 오타)·타입·필수 여부, enum 값, 날짜 형식(`Asia/Seoul`, ISO-8601)
- 상태 코드와 ErrorCode: 400 입력 / 401 / 403 역할 / 404 없음·다른 학원 / 409 현재 상태와 충돌, 공통 오류 응답(`details[].field`)
- 쓰기 API의 `Idempotency-Key` 헤더를 프론트가 보내는지
- STOMP: 구독·전송 경로, 메시지 필드·타입, `client_message_id`(D-003), 오류 전달 방식. 메시지·푸시에 보낸 사람의 `accountId`·`membershipId`가 섞이지 않는지
- 학생 역할 응답 DTO의 금지 키, 코드에만 있는 API, 프론트만 부르는 없는 API

## 출력

```markdown
## API 계약 점검 (범위: …, 읽은 브랜치: …)
| API | 항목 | 명세 | 백엔드 | 프론트 | 판정 |
| --- | --- | --- | --- | --- | --- |
판정: ✅ 일치 · ❌ 불일치(고칠 쪽) · ❓ 기준 없음·모호 · 미검증(이유)

## 요약
- ❌ n건: 백엔드 n / 프론트 n / 결정 필요 n
- 학생 응답·메시지 금지 키: 없음 / 있음(DTO:줄)
```

PR 「AI 사용」용 한 줄: `| 날짜 | PR #n | ready-contract-checker | ❌ n건 | 사람이 바꾼 것: |`
