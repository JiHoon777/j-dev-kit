#!/usr/bin/env bash
# PostToolUse 훅(Read|Skill). 이 플러그인의 skills/ 아래 파일을 읽거나 workflow: 스킬을 부르면 사용 기록에 한 줄 더한다.
# 줄: 시각(ISO 8601)<TAB>저장소<TAB>브랜치<TAB>read|skill<TAB>대상(플러그인 루트 기준 경로, 또는 스킬 이름).
# 저장소는 입력 cwd 의 기본 저장소 폴더 이름(워크트리면 그 원래 저장소), 브랜치와 함께 깃이 아니면 -.
# 기록 파일은 WORKFLOW_USAGE_LOG, 없으면 ~/.claude/workflow-usage.tsv 다. 저장소 밖이라 커밋되지 않는다.
# Read 마다 도니 해당하지 않으면 프로세스를 띄우지 않고 끝낸다. 늘 0 으로 끝나고 아무것도 출력하지 않는다.
# 이 스크립트를 고치면 scripts/test-log-read.sh 를 돌린다.

exec > /dev/null 2>&1
# 입력은 한 줄 JSON 이다. Read 의 결과 본문(tool_response)이 길 수 있어 tool_input 이 닫힐 때까지만 읽는다
input=
while IFS= read -r -d '}' chunk; do
  input+="$chunk}"
  [[ $input == *'"tool_input"'* ]] && break
done
str='[[:space:]]*:[[:space:]]*"(([^"\\]|\\.)*)"' # 문자열 값(아직 이스케이프된 채)
re_tool="\"tool_name\"$str" re_file="\"file_path\"$str" re_skill="\"skill\"$str" re_cwd="\"cwd\"$str"
# 견줄 경로: JSON 의 \\ 와 역슬래시는 /, C:/ 는 /C/. 드라이브 글자 대소문자는 nocasematch 가 맡는다
norm() {
  p=${1//\\\\//}
  p=${p//\\//}
  [[ $p =~ ^([A-Za-z]):(/.*)?$ ]] && p=/${BASH_REMATCH[1]}${BASH_REMATCH[2]}
  p=${p%/}
}
shopt -s nocasematch

[[ $input =~ $re_tool ]] || exit 0
case ${BASH_REMATCH[1]} in
  Read)
    [[ $input =~ $re_file ]] && [ -n "${CLAUDE_PLUGIN_ROOT-}" ] || exit 0
    norm "${BASH_REMATCH[1]}"
    file=$p
    norm "$CLAUDE_PLUGIN_ROOT"
    [[ $file == "$p"/skills/* ]] || exit 0
    kind=read target=${file:${#p}+1}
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
  if common=$(git -C "$cwd" rev-parse --path-format=absolute --git-common-dir); then
    common=${common%/*} # .git 의 부모가 기본 저장소 폴더다
    repo=${common##*/}
    branch=$(git -C "$cwd" branch --show-current)
    branch=${branch:--}
  fi
fi
t=$(date +%Y-%m-%dT%H:%M:%S%z)
printf '%s\t%s\t%s\t%s\t%s\n' "${t%??}:${t: -2}" "$repo" "$branch" "$kind" "$target" >> "${WORKFLOW_USAGE_LOG:-$HOME/.claude/workflow-usage.tsv}"
exit 0
