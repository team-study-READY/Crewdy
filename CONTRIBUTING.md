# 협업 규칙

> 코드 규칙은 [개발규칙](docs/설계/개발규칙.md), 결정은 [결정기록](docs/설계/결정기록.md), 도구·버전은 [기술 스택](docs/설계/기술스택.md)이 원본이다.

## 1. 흐름

```
이슈 (템플릿) → 브랜치 → 커밋 → PR (템플릿) → CI ✅ + 리뷰 1명 → Squash Merge → 브랜치 삭제
```

- `main`에 직접 push하지 않는다. `main`은 보호 브랜치이고 필수 검사는 `frontend`·`backend`·`pr-check`·`docs`다.
- 작업 전에 이슈 Assignee를 자기로 지정한다. 지정된 이슈는 다른 사람이 손대지 않는다.
- 한 PR은 한 이슈. 400줄(생성 파일·lockfile 제외)을 넘으면 쪼갠다.

## 2. 이름 규칙

| 대상 | 형식 | 예 |
| --- | --- | --- |
| 브랜치 | `종류/이슈번호-영문-요약` | `feat/12-group-auto-close` |
| 커밋·PR 제목 | `종류(범위): 한국어 요약 (#이슈)` | `feat(be): 종료일 지난 그룹 자동 해산 (#12)` |
| 종류 | `feat` `fix` `docs` `refactor` `test` `chore` `design` | |
| 범위 | `be` `fe` `docs` `ci` 또는 도메인 (`study`, `chat` …) | |

PR 제목 형식은 `pr-check`가 검사한다.

## 3. PR

- 본문은 템플릿을 채운다. 첫 줄 `Closes #번호` (일부만 끝냈으면 `Refs #번호`).
- **명세가 바뀌는 변경**(마이그레이션, Controller·DTO, ErrorCode, 상태 전이)은 같은 PR에서 `docs/설계/` 문서도 고친다.
- 리뷰어는 코드가 아니라 **동작**을 확인한다: 실패 경로, 권한, 다른 학원, 동시 요청, 시간 경계.
- CodeRabbit 리뷰는 참고다. 승인은 사람이 한다.
- ❌가 붙은 PR은 머지하지 않는다. 검사를 끄거나 약하게 바꿔서 통과시키지 않는다.

## 4. 결정

- 문서에 없는 결정이 필요하면 `결정` 이슈 템플릿으로 연다. 선택지·추천·근거를 적는다.
- 정해지면 [결정기록](docs/설계/결정기록.md)에 `D-번호` 한 줄을 더하는 PR을 만든다.

## 5. 기록

- 중요한 오류를 해결하면 [트러블슈팅](docs/기록/트러블슈팅.md)에 한 항목.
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
git clone https://github.com/team-study-READY/readyready.git && cd readyready
git config core.quotepath false      # 한글 파일 이름
node scripts/check-docs.mjs          # 문서 링크 검사
```

프론트·백엔드 시작 명령은 스캐폴딩 뒤 각 `README.md`에 적는다.
