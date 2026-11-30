#!/usr/bin/env bash
# plugins/workflow/hooks/log-read.sh 의 시나리오 테스트. `bash scripts/test-log-read.sh`
# PostToolUse 입력(JSON)을 넣어 돌리고, WORKFLOW_USAGE_LOG 로 돌린 임시 기록 파일을 본다.
# 플러그인 루트(CLAUDE_PLUGIN_ROOT)는 경로 글자만 견주니 없는 경로여도 된다. 하나라도 틀리면 1로 끝난다.

hook="$(cd "$(dirname "$0")/.." && pwd)/plugins/workflow/hooks/log-read.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com
export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com
export WORKFLOW_USAGE_LOG=$tmp/usage.tsv
log=$WORKFLOW_USAGE_LOG
fail=0
check() { # check <이름> <조건 명령...>
  local n=$1
  shift
  if "$@"; then echo "통과: $n"; else echo "실패: $n"; printf '    끝 값 %s, 출력 [%s], 기록 [%s]\n' "$rc" "$out" "$got"; fail=1; fi
}
# run <플러그인 루트> <입력>: 기록을 비우고 훅을 돌린다. 끝 값 rc, 출력(표준 출력과 오류) out, 기록 got
run() { rm -f "$log"; out=$(printf '%s' "$2" | CLAUDE_PLUGIN_ROOT=$1 bash "$hook" 2>&1); rc=$?; got=$(cat "$log" 2> /dev/null); }
iso() { [[ $1 =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}[+-][0-9]{2}:[0-9]{2}$ ]]; }
# logged <이름> <루트> <입력> <저장소> <브랜치> <종류> <대상>: 끝 값 0, 출력 없음, 기록 한 줄
logged() {
  run "$2" "$3"
  check "$1" [ "$rc:$out:${got#*$'\t'}" = "0::$4"$'\t'"$5"$'\t'"$6"$'\t'"$7" ]
  check "$1: 시각이 ISO 8601" iso "${got%%$'\t'*}"
}
skipped() { run "$2" "$3"; check "$1" [ "$rc:$out:$got" = "0::" ]; } # skipped <이름> <루트> <입력>: 끝 값 0, 출력도 기록도 없음
read_in() { # read_in <cwd> <file_path>: 둘 다 JSON 문자열 안의 글자 그대로
  printf '{"session_id":"s","transcript_path":"/t.jsonl","cwd":"%s","permission_mode":"default","hook_event_name":"PostToolUse","tool_name":"Read","tool_input":{"file_path":"%s"},"tool_response":{"type":"text","file":{"filePath":"%s","content":"a}b"}},"tool_use_id":"t"}' "$1" "$2" "$2"
}
skill_in() { # skill_in <cwd> <skill>
  printf '{"session_id":"s","cwd":"%s","hook_event_name":"PostToolUse","tool_name":"Skill","tool_input":{"skill":"%s","args":"018"},"tool_response":{"success":true,"commandName":"%s"},"tool_use_id":"t"}' "$1" "$2" "$2"
}

# 저장소 proj(w/007-x)와 그 워크트리 proj-wt(w/008-y), 깃이 아닌 폴더
git init -q -b main "$tmp/proj" && git -C "$tmp/proj" commit -q --allow-empty -m base
git -C "$tmp/proj" switch -q -c w/007-x
git -C "$tmp/proj" worktree add -q "$tmp/proj-wt" -b w/008-y main
mkdir "$tmp/nogit"
root=$tmp/plugin proj=$tmp/proj

logged "플러그인 스킬 파일 Read → 한 줄" "$root" "$(read_in "$proj" "$root/skills/principle-x/SKILL.md")" proj w/007-x read skills/principle-x/SKILL.md
logged "플러그인 플레이북 Read → 한 줄" "$root" "$(read_in "$proj" "$root/skills/start/playbooks/bug-fix.md")" proj w/007-x read skills/start/playbooks/bug-fix.md
skipped "다른 파일 Read → 없음" "$root" "$(read_in "$proj" "$proj/README.md")"
skipped "플러그인의 skills 밖 Read → 없음" "$root" "$(read_in "$proj" "$root/hooks/hooks.json")"
skipped "이름만 비슷한 옆 폴더 Read → 없음" "$root" "$(read_in "$proj" "$root-old/skills/start/SKILL.md")"
logged "workflow:start Skill → 한 줄" "$root" "$(skill_in "$proj" workflow:start)" proj w/007-x skill workflow:start
skipped "다른 플러그인 Skill → 없음" "$root" "$(skill_in "$proj" figma:figma-use)"
skipped "접두어 없는 Skill → 없음" "$root" "$(skill_in "$proj" code-review)"

# 경로 꼴: 역슬래시(JSON 에서는 \\), /c/... 와 C:/..., 드라이브 글자 대소문자
logged "역슬래시 경로 → 한 줄" 'C:\fake\plugin' "$(read_in "$proj" 'C:\\fake\\plugin\\skills\\start\\SKILL.md')" proj w/007-x read skills/start/SKILL.md
logged "루트는 역슬래시, 파일은 /c/ → 한 줄" 'C:\fake\plugin' "$(read_in "$proj" /c/fake/plugin/skills/a/SKILL.md)" proj w/007-x read skills/a/SKILL.md
logged "루트는 /c/, 파일은 c:/ → 한 줄" /c/fake/plugin/ "$(read_in "$proj" c:/fake/plugin/skills/b/SKILL.md)" proj w/007-x read skills/b/SKILL.md

# 저장소와 브랜치
logged "워크트리 → 기본 저장소 이름" "$root" "$(skill_in "$tmp/proj-wt" workflow:backlog)" proj w/008-y skill workflow:backlog
logged "깃이 아닌 폴더 → -" "$root" "$(skill_in "$tmp/nogit" workflow:start)" - - skill workflow:start
git -C "$tmp/proj-wt" switch -q --detach
logged "브랜치 없음(detached) → -" "$root" "$(skill_in "$tmp/proj-wt" workflow:start)" proj - skill workflow:start
if command -v cygpath > /dev/null; then # Windows: Claude Code 는 cwd 를 C:\\... 로 준다
  win=$(cygpath -w "$proj")
  logged "Windows 꼴 cwd → 저장소 이름" "$root" "$(skill_in "${win//\\/\\\\}" workflow:start)" proj w/007-x skill workflow:start
fi

# 입력이 이상하거나 기록할 수 없어도 끝 값 0, 출력 없음
skipped "깨진 JSON → 없음" "$root" '{"tool_name":"Read","tool_input":{"file_path":'
skipped "빈 입력 → 없음" "$root" ''
skipped "결과 본문에만 스킬 경로 → 없음" "$root" "{\"cwd\":\"$proj\",\"tool_name\":\"Read\",\"tool_input\":{\"file_path\":\"$proj/a.json\"},\"tool_response\":{\"content\":\"{\\\"file_path\\\":\\\"$root/skills/x/SKILL.md\\\"}\"}}"
WORKFLOW_USAGE_LOG=$tmp/missing/usage.tsv run "$root" "$(skill_in "$proj" workflow:start)"
check "기록 파일을 못 쓰면 → 끝 값 0, 출력 없음" [ "$rc:$out" = "0:" ]

exit "$fail"
