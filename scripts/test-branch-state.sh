#!/usr/bin/env bash
# plugins/workflow/skills/start/scripts/branch-state.sh 의 시나리오 테스트. `bash scripts/test-branch-state.sh`
# 임시 폴더에 저장소와 워크트리를 만들어 상태마다 기준 main, 이름 001-x 로 돌린다. 하나라도 틀리면 1로 끝난다.

script="$(cd "$(dirname "$0")/.." && pwd)/plugins/workflow/skills/start/scripts/branch-state.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com
export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=core.autocrlf GIT_CONFIG_VALUE_0=false # 줄 끝 경고 끄기
fail=0
check() { # check <이름> <조건 명령...>
  local n=$1
  shift
  if "$@"; then echo "통과: $n"; else echo "실패: $n"; sed 's/^/    /' <<< "끝 값 $rc: $out"; fail=1; fi
}
run() { out=$(cd "$1" && bash "$script" "${2-main}" 001-x 2>&1); rc=$?; } # run <폴더> [<기준>]
is() { run "$2"; check "$1" [ "$rc:$out" = "0:$3" ]; } # is <이름> <폴더> <상태>: 끝 값 0, 상태 한 줄만
rejects() { # rejects <이름> <폴더> <인자...>: 끝 값 2, 표준 출력 없음, 표준 오류에 이유
  local n=$1 d=$2
  shift 2
  out=$(cd "$d" && GIT_CEILING_DIRECTORIES=$tmp bash "$script" "$@" 2> "$tmp/err"); rc=$?
  check "$n" [ "$rc" = 2 ] && check "$n: 출력 없음" [ -z "$out" ] && check "$n: 표준 오류에 이유" [ -s "$tmp/err" ]
}
same_dir() { [ -n "$1" ] && [ "$(git -C "$1" rev-parse --show-toplevel 2> /dev/null)" = "$(git -C "$2" rev-parse --show-toplevel)" ]; }
repo() { git init -q -b main "$1" && git -C "$1" commit -q --allow-empty -m base; }
commit_file() { echo "$2" > "$1/$2" && git -C "$1" add "$2" && git -C "$1" commit -qm "$2"; } # commit_file <폴더> <파일>

# 기준 브랜치에 커밋이 없다: 추적 안 된 파일이 있어도 이것이 먼저
git init -q -b main "$tmp/empty"
is "커밋 없음 → no-base-commits" "$tmp/empty" no-base-commits
echo x > "$tmp/empty/a.txt"
is "커밋 없고 파일 있음 → no-base-commits" "$tmp/empty" no-base-commits

# 기준 브랜치: 무시된 파일은 변경이 아니고, 추적 안 된 파일과 고친 파일은 변경이다
repo "$tmp/a"
is "기준 브랜치 → base" "$tmp/a" base
printf '*.log\n' > "$tmp/a/.gitignore" && git -C "$tmp/a" add .gitignore && git -C "$tmp/a" commit -qm ignore
echo x > "$tmp/a/debug.log"
is "무시된 파일만 → base" "$tmp/a" base
echo x > "$tmp/a/new.txt"
is "추적 안 된 파일 → dirty" "$tmp/a" dirty
rm "$tmp/a/new.txt"
echo '*.tmp' >> "$tmp/a/.gitignore"
is "고친 파일 → dirty" "$tmp/a" dirty
git -C "$tmp/a" checkout -q -- .gitignore

# 이 항목의 브랜치
git -C "$tmp/a" switch -q -c w/001-x && git -C "$tmp/a" commit -q --allow-empty -m work
is "w/001-x → this-item" "$tmp/a" this-item
echo x > "$tmp/a/new.txt"
is "w/001-x 에 고친 것 → dirty 가 먼저" "$tmp/a" dirty
rm "$tmp/a/new.txt"

# 이 항목의 브랜치가 따로 있다: 기준 브랜치에 있어도 새로 따지 않는다
git -C "$tmp/a" switch -q main
is "기준 브랜치인데 w/001-x 가 있음 → item-elsewhere, 둘째 줄 없음" "$tmp/a" item-elsewhere
git -C "$tmp/a" worktree add -q "$tmp/a-wt" w/001-x
run "$tmp/a"
check "w/001-x 가 다른 워크트리에 → item-elsewhere" [ "$rc:$(sed -n 1p <<< "$out")" = "0:item-elsewhere" ]
check "둘째 줄이 그 워크트리 경로" same_dir "$(sed -n 2p <<< "$out")" "$tmp/a-wt"

# 앱이 막 딴 워크트리(w/ 가 아닌 이름, 기준 이후 커밋 없음)
repo "$tmp/f"
git -C "$tmp/f" worktree add -q "$tmp/f-app" -b claude/brave-name main
git -C "$tmp/f" worktree add -q "$tmp/f-app2" -b claude/other-name main
is "앱이 막 딴 워크트리 → fresh" "$tmp/f-app" fresh
git -C "$tmp/f-app" commit -q --allow-empty -m work
is "앱 워크트리에 커밋이 있음 → other" "$tmp/f-app" other
git -C "$tmp/f" worktree add -q "$tmp/f-old" -b w/000-old main
is "다른 항목의 커밋 없는 w/ 워크트리 → merged" "$tmp/f-old" merged
git -C "$tmp/f" switch -q -c feature
is "워크트리 밖 커밋 없는 새 브랜치 → other" "$tmp/f" other
git -C "$tmp/f-app2" switch -q main
is "워크트리에 기준 브랜치가 있음 → base" "$tmp/f-app2" base
git -C "$tmp/f-app2" switch -q claude/other-name && git -C "$tmp/f" branch -q w/001-x main
is "앱 워크트리인데 w/001-x 가 있음 → item-elsewhere" "$tmp/f-app2" item-elsewhere

# 다른 항목의 w/ 브랜치: 기준에 더할 것이 없으면 머지된 것
repo "$tmp/m"
git -C "$tmp/m" switch -q -c w/000-old && commit_file "$tmp/m" a.txt
is "머지 안 된 다른 w/ → other" "$tmp/m" other
git -C "$tmp/m" switch -q main && git -C "$tmp/m" merge -q --squash w/000-old > /dev/null && git -C "$tmp/m" commit -qm squash
git -C "$tmp/m" switch -q w/000-old
is "squash 머지된 다른 w/ → merged" "$tmp/m" merged
git -C "$tmp/m" switch -q main && commit_file "$tmp/m" b.txt && git -C "$tmp/m" switch -q w/000-old
is "머지 뒤 기준이 더 나아감 → merged" "$tmp/m" merged
git -C "$tmp/m" switch -q -c w/000-empty main
is "커밋 없는 다른 w/ → merged" "$tmp/m" merged
git -C "$tmp/m" switch -q w/000-old && git -C "$tmp/m" branch -q w/001-x main
is "머지된 다른 w/ 인데 w/001-x 가 있음 → item-elsewhere" "$tmp/m" item-elsewhere

# 판정할 수 없음
mkdir "$tmp/nogit"
rejects "깃 저장소가 아님 → 끝 값 2" "$tmp/nogit" main 001-x
rejects "인자 하나 → 끝 값 2" "$tmp/a" main
rejects "기준 브랜치가 없음 → 끝 값 2" "$tmp/a" develop 001-x

exit "$fail"
