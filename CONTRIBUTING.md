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
| 브랜치 | `종류/이슈번호-영문-요약` | `feat/12-group-auto-close` |
| 커밋·PR 제목 | `종류(범위): 한국어 요약 (#이슈)` | `feat(be): 종료일 지난 그룹 자동 해산 (#12)` |
| 종류 | `feat` `fix` `docs` `refactor` `test` `chore` `design` | |
| 범위 | `be` `fe` `docs` `ci` 또는 도메인 (`study`, `chat` …) | |

PR 제목 형식은 `pr-check`가 검사한다. `develop`은 Squash Merge라 **PR 제목이 그대로 `develop`의 커밋 메시지**가 된다.

### 2-1. 브랜치 수명 — 한 이슈, 여러 브랜치

**브랜치 하나 = PR 하나.** 브랜치는 PR이 머지되면 GitHub가 바로 지운다(레포 설정). 이슈는 그대로 열려 있으므로, 같은 이슈의 다른 브랜치·PR은 영향을 받지 않는다.

| 상황 | 하는 법 |
| --- | --- |
| 한 이슈를 BE·FE 또는 여러 단계로 나눔 | 브랜치를 PR마다 따로: `feat/12-be-close-batch`, `feat/12-fe-close-notice`. 같은 이슈 번호를 쓴다 |
| 이슈를 닫지 않는 중간 PR | 본문 첫 줄 `Refs #12` |
| 이슈를 끝내는 마지막 PR | 본문 첫 줄 `Closes #12` → 머지되면 이슈가 닫힌다 |
| 머지된 브랜치에서 이어서 작업 | **하지 않는다.** Squash 뒤의 브랜치를 다시 쓰면 이미 들어간 커밋이 다음 PR에 또 나오고 충돌한다. 최신 `develop`에서 새 브랜치를 딴다 |
| 앞 PR이 머지되기 전에 다음 작업을 시작해야 함 | 되도록 `develop`에서 딴다. 앞 브랜치 위에 쌓았다면(`feat/12-b` ← `feat/12-a`), 앞 PR이 머지된 뒤 GitHub가 뒤 PR의 기준을 `develop`으로 바꿔 준다. 그다음 `git rebase --onto origin/develop feat/12-a` 로 앞 커밋을 걷어 낸다 |
| 머지 뒤 지워진 브랜치가 다시 필요함 | PR 화면의 **Restore branch** 버튼으로 되살린다 |
| 머지하지 않고 닫은 PR의 브랜치 | 자동으로 지워지지 않는다. 버릴 것이면 PR을 닫은 사람이 지운다 |

### 2-2. 릴리스 — develop → main (D-014)

| 언제 | 마일스톤이 끝날 때. 마일스톤은 PM이 GitHub Milestones로 정한다 (길이 추천 2주, 기술스택 9장 미정) |
| --- | --- |
| 누가 | 릴리스 PR은 DevOps·릴리스 담당이 연다. 승인은 QA(Go/No-go)가 한다 — 운영 규칙이고, 보호 규칙은 승인 1명만 강제한다. 승인자는 head가 `develop`인지 확인한다 |
| 점검 | `ready-release-check` 스킬 → Go / 조건부 / No-go |
| PR | head `develop` → base `main`, 제목 `chore(release): <마일스톤> v0.x.y`, 본문에 포함 PR 목록. **이슈를 닫는 `Closes`는 쓰지 않는다** (이슈는 `develop` 머지 때 이미 닫힘) |
| 머지 | **Merge commit** (규칙으로 고정). Squash하면 다음 릴리스 PR이 충돌한다 (1팀 TS-01). 머지해도 `develop`은 지워지지 않는다(기본 브랜치) |
| 그 뒤 | `main`에 `v*` 태그 → 운영 배포 (기술스택 7장) |
| 역머지 | **하지 않는다** (`main` → `develop` PR 없음). 릴리스가 Merge commit이라 `develop`의 커밋은 이미 모두 `main`에 있고, `main`에만 있는 것은 릴리스 머지 커밋뿐이다. 역머지를 Squash하면 릴리스마다 빈 커밋만 쌓인다 (첫 릴리스 뒤 #12) |
| 릴리스 PR은 늘 열어 둔다 | 릴리스 PR을 머지한 뒤 `develop`에 **첫 PR이 머지되면** DevOps·릴리스 담당이 바로 다음 `develop` → `main` PR을 **Draft**로 연다 (머지 직후에는 두 브랜치 내용이 같아 GitHub가 PR을 만들지 못한다) (제목 `chore(release): <다음 마일스톤> (진행 중)`). `develop`에 PR이 머지될 때마다 GitHub가 띄우는 「develop had recent pushes · Compare & pull request」 안내는 `develop`에서 열린 PR이 있으면 뜨지 않고, Draft PR이 다음 릴리스에 들어갈 목록 역할도 한다. 마일스톤이 끝나면 제목을 고치고 **Ready for review**로 바꾼 뒤 `ready-release-check` |
| 급한 수정 | 따로 `main`에서 따지 않는다. `fix/*`를 `develop`에 머지한 뒤 마일스톤 밖 릴리스 PR을 연다. 그사이 `develop`에 들어간 미완 기능이 같이 나가지 않는지 `ready-release-check` 「반쯤 켜진 기능」으로 본다 |

## 3. PR

- 본문은 템플릿을 채운다. 첫 줄 `Closes #번호` (일부만 끝냈으면 `Refs #번호`).
- **명세가 바뀌는 변경**(마이그레이션, Controller·DTO, ErrorCode, 상태 전이)은 같은 PR에서 `docs/04-development/` 문서도 고친다.
- 리뷰어는 코드가 아니라 **동작**을 확인한다: 실패 경로, 권한, 다른 학원, 동시 요청, 시간 경계.
- CodeRabbit 리뷰는 참고다. 승인은 사람이 한다.
- ❌가 붙은 PR은 머지하지 않는다. 검사를 끄거나 약하게 바꿔서 통과시키지 않는다.

## 4. 결정

- 문서에 없는 결정이 필요하면 `결정` 이슈 템플릿으로 연다. 선택지·추천·근거를 적는다.
- 정해지면 [결정기록](docs/04-development/결정기록.md)에 `D-번호` 한 줄을 더하는 PR을 만든다.

## 5. 기록

- 중요한 오류를 해결하면 [트러블슈팅](docs/04-development/트러블슈팅.md)에 한 항목.
- AI를 써서 의미 있는 작업을 했으면 PR 「AI 사용」 칸에 한 줄. AI를 공동 작성자로 올리지 않는다(`Co-authored-by` 없이). 리뷰·머지 책임은 사람이 진다.

## 6. 라벨

`.github/labels.yml`을 한 번 반영한다:

```bash
# gh CLI 로그인 후 레포 루트에서
python3 - <<'PY'
import subprocess, yaml
for l in yaml.safe_load(open('.github/labels.yml')):
    subprocess.run(['gh','label','create',l['name'],'--color',l['color'],'--description',l.get('description',''),'--force'])
PY
```

## 7. 처음 받았을 때

```bash
git clone https://github.com/team-study-READY/Crewdy.git && cd Crewdy
git config core.quotepath false      # 한글 파일 이름
node scripts/check-docs.mjs          # 문서 링크 검사
```

프론트·백엔드 시작 명령은 스캐폴딩 뒤 각 `README.md`에 적는다.
