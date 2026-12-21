#!/usr/bin/env bash
# 모든 워크플로에 최상위 permissions가 있고 write-all을 쓰지 않는지 검사한다.
set -uo pipefail
fail=0
for f in .github/workflows/*.yml .github/workflows/*.yaml; do
  [ -f "$f" ] || continue
  grep -Eq '^permissions:' "$f" || { echo "::error file=$f::최상위 permissions: 가 없습니다 (기본 contents: read)."; fail=1; }
  grep -Eq 'write-all' "$f" && { echo "::error file=$f::permissions: write-all 은 쓰지 않습니다. 필요한 권한만 job에 적으세요."; fail=1; }
  grep -Eq 'pull_request_target' "$f" && { echo "::error file=$f::pull_request_target 은 포크 PR 코드에 비밀값을 노출할 수 있어 쓰지 않습니다."; fail=1; }
done
[ "$fail" -eq 0 ] && echo "워크플로 권한 검사 통과"
exit "$fail"
