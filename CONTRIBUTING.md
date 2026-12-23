# 협업 규칙

> 코드 규칙은 [개발규칙](docs/04-development/개발규칙.md), 결정은 [결정기록](docs/04-development/결정기록.md), 도구·버전은 [기술 스택](docs/01-overview/기술스택.md)이 원본이다.

## 1. 흐름

```
이슈 → 브랜치(develop에서) → PR → develop (CI ✅ + 리뷰 1명, Squash) → dev 서버
                                    └ 마일스톤 끝: 릴리스 PR develop → main (Merge commit) → v* 태그 → 운영
```

- **`develop`이 기본 브랜치다.** 모든 작업 브랜치는 `develop`에서 따고 PR도 `develop`으로 연다 (D-014).
- **`main`은 운영 배포본이다.** `develop` → `main` 릴리스 PR만 들어간다(`pr-check`가 막는다). 직접 push하지 않는다.
- 두 브랜치 모두 보호 브랜치이고 필수 검사는 `frontend`·`backend`·`pr-check`·`docs`, 리뷰 1명이다. 머지 방식은 GitHub 규칙으로 고정했다: `develop`은 **Squash만**, `main`은 **Merge commit만**.
- 작업 전에 이슈 Assignee를 자기로 지정한다. 지정된 이슈는 다른 사람이 손대지 않는다.
- 한 PR은 한 이슈. 400줄(생성 파일·lockfile 제외)을 넘으면 쪼갠다. 한 이슈를 여러 PR로 나누는 방법은 2-1.

## 2. 이름 규칙

| 대상 | 형식 | 예 |
| --- | --- | --- |
| 브랜치 | `종류/이슈번호-영문-요약` | `feat/12-quiz-submit` |
| 커밋·PR 제목 | `종류(범위): 한국어 요약 (#이슈)` | `feat(be): 퀴즈 제출과 채점 (#12)` |
| 종류 | `feat` `fix` `docs` `refactor` `test` `chore` `design` | |
| 범위 | `be` `fe` `docs` `ci` 또는 도메인 (`material`, `learning` …) | |

PR 제목 형식은 `pr-check`가 검사한다. `develop`은 Squash Merge라 **PR 제목이 그대로 `develop`의 커밋 메시지**가 된다.

### 2-1. 브랜치 수명 — 한 이슈, 여러 브랜치

**브랜치 하나 = PR 하나.** 브랜치는 PR이 머지되면 GitHub가 바로 지운다(레포 설정). 이슈는 그대로 열려 있으므로, 같은 이슈의 다른 브랜치·PR은 영향을 받지 않는다.

| 상황 | 하는 법 |
| --- | --- |
| 한 이슈를 BE·FE 또는 여러 단계로 나눔 | 브랜치를 PR마다 따로: `feat/12-be-quiz-submit`, `feat/12-fe-quiz-result`. 같은 이슈 번호를 쓴다 |
| 이슈를 닫지 않는 중간 PR | 본문 첫 줄 `Refs #12` |
| 이슈를 끝내는 마지막 PR | 본문 첫 줄 `Closes #12` → 머지되면 이슈가 닫힌다 |
| 머지된 브랜치에서 이어서 작업 | **하지 않는다.** Squash 뒤의 브랜치를 다시 쓰면 이미 들어간 커밋이 다음 PR에 또 나오고 충돌한다. 최신 `develop`에서 새 브랜치를 딴다 |
| 앞 PR이 머지되기 전에 다음 작업을 시작해야 함 | 되도록 `develop`에서 딴다. 앞 브랜치 위에 쌓았다면(`feat/12-b` ← `feat/12-a`), 앞 PR이 머지된 뒤 GitHub가 뒤 PR의 기준을 `develop`으로 바꿔 준다. 그다음 `git rebase --onto origin/develop feat/12-a` 로 앞 커밋을 걷어 낸다 |
| 머지 뒤 지워진 브랜치가 다시 필요함 | PR 화면의 **Restore branch** 버튼으로 되살린다 |
| 머지하지 않고 닫은 PR의 브랜치 | 자동으로 지워지지 않는다. 버릴 것이면 PR을 닫은 사람이 지운다 |

### 2-2. 릴리스 — develop → main (D-014)

| 언제 | 마일스톤이 끝날 때. 마일스톤은 PM이 GitHub Milestones로 정한다 (길이 추천 2주, 기술스택 9장 미정) |
| --- | --- |
| 누가 | 릴리스 PR은 형상관리자(7장)가 연다. **QA가 Go/No-go를 코멘트로** 남기고, **승인은 7장 「자기 작업은 자기가 승인하지 않는다」**(형상관리자가 열었으면 PM). 대행 형상관리자(QA)가 열었으면 PM이 Go/No-go와 승인을 함께 한다. 승인자는 head가 `develop`인지 확인한다 |
| 점검 | `ready-release-check` 스킬 → Go / 조건부 / No-go |
| PR | head `develop` → base `main`, 제목 `chore(release): <마일스톤> v0.x.y`, 본문에 포함 PR 목록. **이슈를 닫는 `Closes`는 쓰지 않는다** (이슈는 `develop` 머지 때 이미 닫힘) |
| 머지 | **Merge commit** (규칙으로 고정). Squash하면 다음 릴리스 PR이 충돌한다 (1팀 TS-01). 머지해도 `develop`은 지워지지 않는다(기본 브랜치) |
| 그 뒤 | `main`에 `v*` 태그 → 운영 배포 (기술스택 7장) |
| 역머지 | **하지 않는다** (`main` → `develop` PR 없음). 릴리스가 Merge commit이라 `develop`의 커밋은 이미 모두 `main`에 있고, `main`에만 있는 것은 릴리스 머지 커밋뿐이다. 역머지를 Squash하면 릴리스마다 빈 커밋만 쌓인다 (첫 릴리스 뒤 #12) |
| 릴리스 PR은 늘 열어 둔다 | 릴리스 PR을 머지한 뒤 `develop`에 **첫 PR이 머지되면** DevOps·릴리스 담당이 바로 다음 `develop` → `main` PR을 **Draft**로 연다 (머지 직후에는 두 브랜치 내용이 같아 GitHub가 PR을 만들지 못한다) (제목 `chore(release): <다음 마일스톤> (진행 중)`). `develop`에 PR이 머지될 때마다 GitHub가 띄우는 「develop had recent pushes · Compare & pull request」 안내는 `develop`에서 열린 PR이 있으면 뜨지 않고, Draft PR이 다음 릴리스에 들어갈 목록 역할도 한다. 마일스톤이 끝나면 제목을 고치고 **Ready for review**로 바꾼 뒤 `ready-release-check` |
| 급한 수정 | 따로 `main`에서 따지 않는다. `fix/*`를 `develop`에 머지한 뒤 마일스톤 밖 릴리스 PR을 연다. 그사이 `develop`에 들어간 미완 기능이 같이 나가지 않는지 `ready-release-check` 「반쯤 켜진 기능」으로 본다 |

## 3. PR

- 작업은 최신 `origin/develop`에서 시작한다. push 직전에 `develop`이 앞서 있으면 작업 브랜치에 머지한 뒤 다시 검증한다. AI의 세부 절차는 [ai-rules](.claude/rules/ai-rules.md) 「작업 시작」.
- 본문은 템플릿을 채운다. 첫 줄 `Closes #번호` (일부만 끝냈으면 `Refs #번호`).
- **명세가 바뀌는 변경**(마이그레이션, Controller·DTO, ErrorCode, 상태 전이)은 같은 PR에서 `docs/04-development/` 문서도 고친다.
- 리뷰어는 코드가 아니라 **동작**을 확인한다: 실패 경로, 권한, 다른 학원, 동시 요청, 시간 경계.
- CodeRabbit 리뷰는 참고다. 승인은 사람이 한다.
- **리뷰 → 수정 → 재검증 → 승인 → 머지.** 열린 PR에서 고칠 수 있는 지적은 그 PR에서 고친다(범위 밖만 후속 이슈). 승인 뒤 새 커밋이 오면 승인이 무효가 되므로 다시 받는다. 고치지 않은 지적을 해결 처리하지 않는다(대화 해결 필수).
- L3 PR(ai-rules 작업 등급)은 작성자가 아닌 사람의 리뷰를 받는다. 승인자는 7장 「자기 작업은 자기가 승인하지 않는다」.
- ❌가 붙은 PR은 머지하지 않는다. 검사를 끄거나 약하게 바꿔서 통과시키지 않는다.
- `pr-check`가 막는 것: PR 제목·브랜치 이름 형식(Dependabot·GitHub Revert 브랜치·릴리스 PR은 제외), 이슈 연결(Closes/Refs) 없음, AI 공동 작성자 표기, 비밀값·민감 파일·설정 파일의 평문 비밀번호, DB·Flyway 규칙, 문서 없이 바뀐 마이그레이션, 워크플로 권한. 경고만: 문서 없이 바뀐 Controller·DTO·ErrorCode, `secrets.*` 사용.

## 4. 결정

- 문서에 없는 결정이 필요하면 `결정` 이슈 템플릿으로 연다. 선택지·추천·근거를 적는다.
- 정해지면 [결정기록](docs/04-development/결정기록.md)에 `D-번호` 한 줄을 더하는 PR을 만든다.
- 그 PR은 **정해진 결정 이슈를 모두 닫는다**(「한 PR은 한 이슈」의 예외). 열린 `decision` 이슈를 훑어 본문에 `Closes #17, closes #19`처럼 번호마다 `closes`를 붙인다. 일부만 정해진 이슈는 `Refs`로 두고, 정해진 항목과 남은 항목을 이슈에 적는다.
- 결정과 어긋나게 된 다른 문서는 같은 PR에서 고친다. 못 고치면 어긋난 곳을 적은 후속 이슈를 만든다.

## 5. 기록

- 중요한 오류를 해결하면 [트러블슈팅](docs/04-development/트러블슈팅.md)에 한 항목.
- AI를 써서 의미 있는 작업을 했으면 PR 「AI 사용」 칸에 한 줄. AI를 공동 작성자로 올리지 않는다(`Co-authored-by` 없이). 리뷰·머지 책임은 사람이 진다.

## 6. 라벨

`.github/labels.yml`을 한 번 반영한다:

```bash
# gh CLI 로그인 후 레포 루트에서
python3 - <<'PY'
import subprocess, yaml
for l in yaml.safe_load(open('.github/labels.yml', encoding='utf-8')):
    subprocess.run(['gh','label','create',l['name'],'--color',l['color'],'--description',l.get('description',''),'--force'])
PY
```

## 7. 형상관리자와 승인 (D-015)

레포 설정·보호 규칙·`.github/`·`.claude/`·릴리스를 책임지는 사람이 형상관리자다. 다른 문서의 「DevOps·릴리스 담당」은 이 표의 **현재 형상관리자**를 뜻한다.

| 역할 | 사람 (계정) | 하는 일 |
| --- | --- | --- |
| 주 형상관리자 | 김예린 (`paaaraaaeaaa`, DevOps·릴리스) | 릴리스 PR 생성·`main` 머지·태그, 상시 Draft 릴리스 PR(2-2), 레포 설정·보호 규칙, `.github/`·`.claude/` 리뷰 |
| 대행 형상관리자 | 양다연 (`yang7493`, QA) | 주 형상관리자가 없을 때 같은 일을 대행한다. 주 형상관리자보다 넓은 권한은 없다 |
| 교차 검토자 | 최은정 (`eunjung01230`, PM) | 형상관리자가 작성·수행한 작업을 승인한다 |
| 교차 검토 대행 | 양다연 (`yang7493`, QA). 양다연이 작성한 PR이면 김예린 | PM이 부재중일 때 `develop` PR의 승인을 대행한다 (아래 「PM 부재」) |

**현재 형상관리자: 김예린** (대행 아님). 대행을 시작·끝낼 때 PM 확인을 이슈에 남기고 이 줄을 고친다. 대행이 끝나면 대행자가 그동안의 결정·머지·설정 변경을 이슈에 인계 메모로 남긴다.

- **자기 작업은 자기가 승인하지 않는다.**

  | 작성·수행한 사람 | 승인하는 사람 |
  | --- | --- |
  | 형상관리자(주·대행) | PM. PM이 부재중이면 교차 검토 대행 (`develop` PR만) |
  | PM | 형상관리자 |
  | 그 밖의 팀원 | 아무 팀원 1명. `.github/`·`.claude/`는 형상관리자 |
  | 위 사람이 공동 작성 등으로 독립적이지 않음 | 작성에 참여하지 않은 다른 팀원 |

  **PM 부재:** 작성자가 PR 댓글에 PM 부재와 대행 승인자를 남기고 대행 승인자를 리뷰어로 지정한다. 대행 승인자는 그 PR의 작성에 참여하지 않은 사람이어야 하고, 승인할 때 대행임을 적는다. PM은 복귀하면 대행으로 승인된 PR을 확인하고, 고칠 것은 새 PR로 고친다. **`main` 릴리스 PR은 대행하지 않고 PM을 기다린다.**

  L3(ai-rules)는 그 영역 담당 리뷰를 더한다. CI ✅·`ready-pr-reviewer`·CodeRabbit은 사람의 승인을 대신하지 않는다.
- **GitHub 설정 (형상관리자가 관리):**
  - `main`: 머지(push) 허용 = 주 형상관리자 + 대행 형상관리자. PR 필수, 승인 1명, 새 커밋이 오면 승인 무효, 대화 해결 필수, **관리자에게도 적용**, force push·삭제 금지, Merge commit만.
  - `develop`: PR 필수, 승인 1명, 새 커밋이 오면 승인 무효, 대화 해결 필수, **관리자에게도 적용**, force push·삭제 금지, Squash만. 머지는 승인한 팀원 누구나.
  - 장치: 머지 방식은 ruleset(D-014, 우회 없음). **머지할 수 있는 사람·관리자 적용·대화 해결은 classic branch protection** — `main`의 Restrict who can push(사용자 = 주·대행 형상관리자), Do not allow bypassing(enforce admins), Require conversation resolution. 바꾼 뒤 형상관리자가 `gh api …/branches/main/protection`·`…/rulesets`를 조회해 이 절과 맞는지 이슈에 남긴다.
  - 리뷰 요청 자동 지정은 [CODEOWNERS](.github/CODEOWNERS). 코드 담당은 개발 분담(#26)이 정해지면 채운다. 형상관리자 본인 PR은 CODEOWNERS가 본인을 가리키므로 **PM을 리뷰어로 직접 지정**한다 (PM 부재 시 교차 검토 대행).
- AI는 형상관리자가 아니다. AI가 `main`에 머지하는 조건은 [ai-rules](.claude/rules/ai-rules.md) 「main 머지와 승인」.

## 8. 처음 받았을 때

```bash
git clone https://github.com/team-study-READY/Crewdy.git && cd Crewdy
git config core.quotepath false      # 한글 파일 이름
node scripts/check-docs.mjs          # 문서 링크 검사
```

프론트·백엔드 시작 명령은 스캐폴딩 뒤 각 `README.md`에 적는다.
