#!/usr/bin/env bash
# PostToolUse 훅(Read|Skill). 이 플러그인의 skills/ 아래 파일을 읽거나 workflow: 스킬을 부르면 사용 기록에 한 줄 더한다.
# 줄: 시각(ISO 8601)<TAB>저장소<TAB>브랜치<TAB>read|skill<TAB>대상(플러그인 루트 기준 경로, 또는 스킬 이름).
# 저장소는 입력 cwd 의 기본 저장소 폴더 이름(워크트리면 그 원래 저장소), 브랜치와 함께 깃이 아니면 -.
# 기록 파일은 WORKFLOW_USAGE_LOG, 없으면 ~/.claude/workflow-usage.tsv 다.
# 늘 0 으로 끝나고 아무것도 출력하지 않는다.

exec > /dev/null 2>&1
trap 'cat > /dev/null' EXIT # 남은 입력을 비워 쓰는 쪽(Claude Code)이 파이프 오류를 받지 않게 한다
# 입력은 한 줄 JSON 이다. Read 의 결과 본문(tool_response)이 길 수 있어 tool_input 이 닫힐 때까지만 읽는다
input=
while IFS= read -r -d '}' chunk; do
  input+="$chunk}"
  [[ $input == *'"tool_input"'* ]] && break
done
escaped_str_re='[[:space:]]*:[[:space:]]*"(([^"\\]|\\.)*)"'
re_tool="\"tool_name\"$escaped_str_re" re_file="\"file_path\"$escaped_str_re" re_skill="\"skill\"$escaped_str_re" re_cwd="\"cwd\"$escaped_str_re"
slash_path() {
  slashed=${1//\\\\//}
  slashed=${slashed//\\//}
  [[ $slashed =~ ^([A-Za-z]):(/.*)?$ ]] && slashed=/${BASH_REMATCH[1]}${BASH_REMATCH[2]}
  local IFS=/ part parts kept=()
  read -ra parts <<< "$slashed"
  for part in "${parts[@]}"; do
    case $part in
      '' | .) ;;
      ..) [ ${#kept[@]} -gt 0 ] && unset "kept[$((${#kept[@]} - 1))]" ;;
      *) kept+=("$part") ;;
    esac
  done
  slashed="/${kept[*]}"
}

[[ $input =~ $re_tool ]] || exit 0
case ${BASH_REMATCH[1]} in
  Read)
    [[ $input =~ $re_file ]] && [ -n "${CLAUDE_PLUGIN_ROOT-}" ] || exit 0
    slash_path "${BASH_REMATCH[1]}"
    file=$slashed
    slash_path "$CLAUDE_PLUGIN_ROOT"
    root=$slashed
    shopt -s nocasematch # Windows 경로는 대소문자를 가리지 않는다
    [[ $file == "$root"/skills/* ]] || exit 0
    shopt -u nocasematch
    kind=read target=${file:${#root}+1}
    ;;
  Skill)
    [[ $input =~ $re_skill ]] && [[ ${BASH_REMATCH[1]} == workflow:* ]] || exit 0
    kind=skill target=${BASH_REMATCH[1]}
    ;;
  *) exit 0 ;;
esac

repo=- branch=-
if [[ $input =~ $re_cwd ]]; then
  cwd=${BASH_REMATCH[1]//\\\\//}
  if common_dir=$(git -C "$cwd" rev-parse --path-format=absolute --git-common-dir); then
    main_root=${common_dir%/*}
    repo=${main_root##*/}
    branch=$(git -C "$cwd" branch --show-current)
    branch=${branch:--}
  fi
fi
t=$(date +%Y-%m-%dT%H:%M:%S%z)
printf '%s\t%s\t%s\t%s\t%s\n' "${t%??}:${t: -2}" "$repo" "$branch" "$kind" "$target" >> "${WORKFLOW_USAGE_LOG:-$HOME/.claude/workflow-usage.tsv}"
exit 0
