#!/usr/bin/env bash
# /start 1단계의 브랜치 상태: bash branch-state.sh <기준 브랜치> <이름>
# <이름>은 .md 를 뺀 항목 파일 이름(항목 없이 할 때는 짧은 영어 이름)이다. 지금 폴더의 저장소를 본다.
# 첫 줄에 상태 한 낱말을 쓴다. 위에서부터 처음 맞는 것:
#   no-base-commits  기준 브랜치에 커밋이 없다
#   dirty            커밋하지 않은 변경이 있다(추적 안 된 파일 포함, 무시된 것은 빼고)
#   this-item        지금 브랜치가 w/<이름>
#   item-elsewhere   w/<이름> 이 이미 있고 지금 그 브랜치가 아니다. 다른 워크트리에 있으면 둘째 줄에 그 경로
#   base             지금 브랜치가 기준 브랜치
#   fresh            워크트리 안이고, 기준 이후 커밋이 없고, 브랜치 이름이 w/ 로 시작하지 않는다(앱이 붙인 이름)
#   merged           다른 w/ 브랜치이고 기준에 더할 것이 없다(squash 머지와 커밋 없는 브랜치 포함)
#   other            그 밖
# 판정할 수 없으면(깃 저장소가 아님, 기준 브랜치가 없음) 이유를 표준 오류에 쓰고 2로 끝난다.
# 이 스크립트를 고치면 scripts/test-branch-state.sh 를 돌린다.

usage() { echo "사용법: bash branch-state.sh <기준 브랜치> <이름>" >&2; exit 2; }
[ "$#" = 2 ] && [ -n "$1" ] && [ -n "$2" ] || usage
base=$1 item=w/$2
git() { command git -c core.quotePath=false "$@"; }
die() { echo "$1" >&2; exit 2; }
state() { printf '%s\n' "$@"; exit 0; }

git rev-parse --git-dir > /dev/null 2>&1 || die "깃 저장소가 아니다: $(pwd)"
if ! git rev-parse -q --verify "$base^{commit}" > /dev/null; then
  git rev-parse -q --verify HEAD > /dev/null && die "기준 브랜치 $base 를 찾지 못했다"
  state no-base-commits
fi
changes=$(git status --porcelain --untracked-files=normal) || die "git status 가 실패했다"
[ -z "$changes" ] || state dirty
branch=$(git branch --show-current)
[ "$branch" = "$item" ] && state this-item
if git show-ref -q --verify "refs/heads/$item"; then
  path= at=
  while IFS= read -r line; do
    case $line in
      "worktree "*) path=${line#worktree } ;;
      "branch refs/heads/$item") at=$path ;;
    esac
  done < <(git worktree list --porcelain)
  state item-elsewhere ${at:+"$at"}
fi
[ "$branch" = "$base" ] && state base
dirs=$(git rev-parse --path-format=absolute --git-dir --git-common-dir)
if [ "${dirs%$'\n'*}" != "${dirs#*$'\n'}" ] && [ "$(git rev-list --count "$base..HEAD" 2> /dev/null)" = 0 ] && [[ $branch != w/* ]]; then
  state fresh
fi
if [[ $branch == w/* ]]; then
  tree=$(git merge-tree --write-tree "$base" HEAD 2> /dev/null)
  [ "${tree%%$'\n'*}" = "$(git rev-parse "$base^{tree}")" ] && state merged
fi
state other
