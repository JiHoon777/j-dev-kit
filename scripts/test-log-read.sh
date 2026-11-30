#!/usr/bin/env bash
# plugins/workflow/hooks/log-read.sh 의 시나리오 테스트. `bash scripts/test-log-read.sh`
# PostToolUse 입력(JSON)을 넣어 돌리고, WORKFLOW_USAGE_LOG 로 돌린 임시 기록 파일을 본다.
# 하나라도 틀리면 1로 끝난다.

hook="$(cd "$(dirname "$0")/.." && pwd)/plugins/workflow/hooks/log-read.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com
export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com
export WORKFLOW_USAGE_LOG=$tmp/usage.tsv
log=$WORKFLOW_USAGE_LOG
fail=0
check() {
  local n=$1
  shift
  if "$@"; then echo "통과: $n"; else echo "실패: $n"; printf '    끝 값 %s, 출력 [%s], 기록 [%s]\n' "$rc" "$out" "$got"; fail=1; fi
}
run() { rm -f "$log"; out=$(printf '%s' "$2" | CLAUDE_PLUGIN_ROOT=$1 bash "$hook" 2>&1); rc=$?; got=$(cat "$log" 2> /dev/null); }
iso() { [[ $1 =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}[+-][0-9]{2}:[0-9]{2}$ ]]; }
logged() {
  local name=$1 plugin_root=$2 input=$3 repo=$4 branch=$5 kind=$6 target=$7
  run "$plugin_root" "$input"
  check "$name" [ "$rc:$out:${got#*$'\t'}" = "0::$repo"$'\t'"$branch"$'\t'"$kind"$'\t'"$target" ]
  check "$name: 시각이 ISO 8601" iso "${got%%$'\t'*}"
}
skipped() { run "$2" "$3"; check "$1" [ "$rc:$out:$got" = "0::" ]; }
read_in() {
  local cwd_json=$1 path_json=$2
  printf '{"session_id":"s","transcript_path":"/t.jsonl","cwd":"%s","permission_mode":"default","hook_event_name":"PostToolUse","tool_name":"Read","tool_input":{"file_path":"%s"},"tool_response":{"type":"text","file":{"filePath":"%s","content":"a}b"}},"tool_use_id":"t"}' "$cwd_json" "$path_json" "$path_json"
}
skill_in() {
  local cwd_json=$1 skill=$2
  printf '{"session_id":"s","cwd":"%s","hook_event_name":"PostToolUse","tool_name":"Skill","tool_input":{"skill":"%s","args":"018"},"tool_response":{"success":true,"commandName":"%s"},"tool_use_id":"t"}' "$cwd_json" "$skill" "$skill"
}

git init -q -b main "$tmp/proj" && git -C "$tmp/proj" commit -q --allow-empty -m base
git -C "$tmp/proj" switch -q -c w/007-x
git -C "$tmp/proj" worktree add -q "$tmp/proj-wt" -b w/008-y main
mkdir "$tmp/nogit"
fake_root=$tmp/plugin proj=$tmp/proj

logged "플러그인 스킬 파일 Read → 한 줄" "$fake_root" "$(read_in "$proj" "$fake_root/skills/principle-x/SKILL.md")" proj w/007-x read skills/principle-x/SKILL.md
logged "플러그인 플레이북 Read → 한 줄" "$fake_root" "$(read_in "$proj" "$fake_root/skills/start/playbooks/bug-fix.md")" proj w/007-x read skills/start/playbooks/bug-fix.md
skipped "다른 파일 Read → 없음" "$fake_root" "$(read_in "$proj" "$proj/README.md")"
skipped "플러그인의 skills 밖 Read → 없음" "$fake_root" "$(read_in "$proj" "$fake_root/hooks/hooks.json")"
skipped "이름만 비슷한 옆 폴더 Read → 없음" "$fake_root" "$(read_in "$proj" "$fake_root-old/skills/start/SKILL.md")"
logged "start 옆 원칙을 ../ 로 Read → 접은 경로 한 줄" "$fake_root" "$(read_in "$proj" "$fake_root/skills/start/../principle-x/SKILL.md")" proj w/007-x read skills/principle-x/SKILL.md
skipped "../ 로 skills 밖을 Read → 없음" "$fake_root" "$(read_in "$proj" "$fake_root/skills/start/../../hooks/hooks.json")"
long=$(printf 'x%.0s' $(seq 1 200000))
out=$(printf '{"cwd":"%s","tool_name":"Read","tool_input":{"file_path":"%s"},"tool_response":{"content":"%s"}}' "$proj" "$proj/a.txt" "$long" | CLAUDE_PLUGIN_ROOT=$fake_root bash "$hook" 2>&1; echo "writer=${PIPESTATUS[0]}")
check "긴 결과 본문 → 입력을 다 읽어 쓰는 쪽이 끊기지 않음" [ "$out" = "writer=0" ]
logged "workflow:start Skill → 한 줄" "$fake_root" "$(skill_in "$proj" workflow:start)" proj w/007-x skill workflow:start
skipped "다른 플러그인 Skill → 없음" "$fake_root" "$(skill_in "$proj" figma:figma-use)"
skipped "접두어 없는 Skill → 없음" "$fake_root" "$(skill_in "$proj" code-review)"

logged "역슬래시 경로 → 한 줄" 'C:\fake\plugin' "$(read_in "$proj" 'C:\\fake\\plugin\\skills\\start\\SKILL.md')" proj w/007-x read skills/start/SKILL.md
logged "루트는 역슬래시, 파일은 /c/ → 한 줄" 'C:\fake\plugin' "$(read_in "$proj" /c/fake/plugin/skills/a/SKILL.md)" proj w/007-x read skills/a/SKILL.md
logged "루트는 /c/, 파일은 c:/ → 한 줄" /c/fake/plugin/ "$(read_in "$proj" c:/fake/plugin/skills/b/SKILL.md)" proj w/007-x read skills/b/SKILL.md

logged "워크트리 → 기본 저장소 이름" "$fake_root" "$(skill_in "$tmp/proj-wt" workflow:backlog)" proj w/008-y skill workflow:backlog
logged "깃이 아닌 폴더 → -" "$fake_root" "$(skill_in "$tmp/nogit" workflow:start)" - - skill workflow:start
git -C "$tmp/proj-wt" switch -q --detach
logged "브랜치 없음(detached) → -" "$fake_root" "$(skill_in "$tmp/proj-wt" workflow:start)" proj - skill workflow:start
if command -v cygpath > /dev/null; then # Windows: Claude Code 는 cwd 를 C:\\... 로 준다
  win=$(cygpath -w "$proj")
  logged "Windows 꼴 cwd → 저장소 이름" "$fake_root" "$(skill_in "${win//\\/\\\\}" workflow:start)" proj w/007-x skill workflow:start
fi

skipped "깨진 JSON → 없음" "$fake_root" '{"tool_name":"Read","tool_input":{"file_path":'
skipped "빈 입력 → 없음" "$fake_root" ''
skipped "결과 본문에만 스킬 경로 → 없음" "$fake_root" "{\"cwd\":\"$proj\",\"tool_name\":\"Read\",\"tool_input\":{\"file_path\":\"$proj/a.json\"},\"tool_response\":{\"content\":\"{\\\"file_path\\\":\\\"$fake_root/skills/x/SKILL.md\\\"}\"}}"
WORKFLOW_USAGE_LOG=$tmp/missing/usage.tsv run "$fake_root" "$(skill_in "$proj" workflow:start)"
check "기록 파일을 못 쓰면 → 끝 값 0, 출력 없음" [ "$rc:$out" = "0:" ]

exit "$fail"
