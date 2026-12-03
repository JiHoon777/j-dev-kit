#!/usr/bin/env bash
# scripts/count-reads.sh 의 시나리오 테스트. `bash scripts/test-count-reads.sh`
# 임시 CLAUDE_CONFIG_DIR 에 가짜 세션 기록을 만들어 돌리고, 파일마다 나온 줄을 본다.
# 시나리오마다 다른 플러그인 파일을 읽게 해서 줄 하나가 시나리오 하나다. 하나라도 틀리면 1로 끝난다.

script="$(cd "$(dirname "$0")" && pwd)/count-reads.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cfg=$tmp/cfg
projects=$cfg/projects
fail=0
check() {
  local name=$1
  shift
  if "$@"; then echo "통과: $name"; else echo "실패: $name"; printf '    끝 값 %s, 출력:\n%s\n    오류: %s\n' "$rc" "$out" "$err"; fail=1; fi
}

n=0
add() {
  n=$((n + 1))
  mkdir -p "$(dirname "$1")"
  perl -MJSON::PP -e '
    my ($kind, $cwd, $branch, $ts, $value, $id) = @ARGV;
    my %r = (cwd => $cwd, gitBranch => $branch, timestamp => $ts, uuid => "u-$id", sessionId => "s");
    if ($kind eq "skill") {
      @r{qw(type isMeta)} = ("user", JSON::PP::true);
      $r{message} = {role => "user", content => [{type => "text", text => "Base directory for this skill: $value\n\n# 스킬"}]};
    } elsif ($kind eq "blob") {
      %r = (type => "api-request-blob", message => {content => [{type => "text", text => $value}]});
    } else {
      my %in = $kind eq "Read" ? (file_path => $value) : $kind eq "Bash" ? (command => $value) : (prompt => $value);
      $r{type} = "assistant";
      $r{message} = {role => "assistant", content => [{type => "tool_use", id => $id, name => $kind, input => \%in}]};
    }
    print JSON::PP->new->canonical->encode(\%r), "\n";
  ' "$2" "$3" "$4" "$5" "$6" "t$n" >> "$1"
}

P=/w/proj
WT=$P/.claude/worktrees/007-x
C=/u/.claude/plugins/cache/j-dev-kit/workflow/0.22.1
OLD=/u/.claude/plugins/cache/j-dev-kit/workflow/0.21.0
main=$projects/-w-proj/s1.jsonl
wt=$projects/-w-proj--claude-worktrees-007-x/s2.jsonl
T='2026-12-02T01:00:00.000Z'

add "$main" Read "$P" w/001-a "$T" "$C/skills/a-read/SKILL.md"
add "$main" Bash "$P" w/001-a "$T" "cat $C/skills/b-cat/SKILL.md | head -20"
add "$main" Bash "$P" w/001-a "$T" 'D='"$C"'/skills; cat $D/c-var/SKILL.md; echo ===; cat "${D}/c-brace/SKILL.md"'
add "$main" Bash "$P" w/001-a "$T" 'D='"$C"'/skills; for n in d-for1 d-for2; do echo "=== $n"; cat $D/$n/SKILL.md | head -50; done'
add "$main" Bash "$P" w/001-a "$T" "export D=$C/skills/start && sed -n 1,40p \"\$D/../e-dots/SKILL.md\""
add "$main" Read "$P" w/001-a "$T" "$C/skills/start/../e-read-dots/SKILL.md"
add "$main" Bash "$P" w/001-a "$T" "head -3 $C/skills/l-head/a.md; tail -n 5 $C/skills/l-tail/b.md; awk '/^## /' $C/skills/l-awk/c.md"
add "$main" Bash "$P" w/001-a "$T" "cat $C/skills/k-once/SKILL.md; cat $C/skills/k-once/SKILL.md"
add "$main" Bash "$P" w/001-a "$T" "cd $C/skills && cat ad-cd/SKILL.md; sed -n 1,60p ad-cd2/SKILL.md; head -n 5 ad-cd3/x.md"
add "$main" Bash "$P" w/001-a "$T" 'cd '"$C"'/skills && for n in ae-for1 ae-for2; do echo "=== $n"; cat $n/SKILL.md; done'
add "$main" Bash "$P" w/001-a "$T" "cd $C/skills; cd /w/proj && cat af-cd-away/SKILL.md; cat skills/ah-rel/SKILL.md"
add "$main" Bash "$P" w/001-a "$T" "cat $C/skills/ag-brace/{a.md,b.md}"
add "$main" Bash "$P" w/001-a "$T" "cat $C/skills/ai-glob*/SKILL.md $C/skills/ai-glob/?.md"
add "$main" Bash "$P" w/001-a "$T" 'cat $HOME/.claude/plugins/cache/j-dev-kit/workflow/0.22.1/skills/ak-home/SKILL.md'
add "$main" Bash "$P" w/001-a "$T" 'C='"$C"'; NAMES="aj-a1 aj-a2"; for n in $NAMES; do cat $C/skills/$n/SKILL.md; done; cat $C/skills/$m/SKILL.md $C/skills/$(ls $C/skills | head -1)/SKILL.md'
add "$main" Read "$P" main "$T" "$C/skills/k-branches/SKILL.md"
add "$main" Read "$P" w/001-a "$T" "$C/skills/k-branches/SKILL.md"
add "$main" Read "$P" w/001-a "$T" "$C/skills/h-ver/SKILL.md"
add "$main" Read "$P" w/001-a "$T" "$OLD/skills/h-ver/SKILL.md"
add "$main" skill "$P" main "$T" "$C/skills/i-skill"
add "$main" skill "$P" main "$T" /w/proj/.claude/skills/verify-proj
add "$projects/-w-proj/s1/subagents/agent-1.jsonl" Bash "$P" w/001-a "$T" "cat $C/skills/f-sub/SKILL.md"
add "$wt" Read "$WT" w/007-x "$T" "$C/skills/g-wt/SKILL.md"
add "$projects/-w-proj/s3.jsonl" Read "$P" main "$T" "$C/skills/j-dup/SKILL.md"
mkdir -p "$(dirname "$wt")" && cat "$projects/-w-proj/s3.jsonl" > "$projects/-w-proj--claude-worktrees-007-x/s3.jsonl"
add "$main" Read "$P" main '2026-11-30T16:00:00.000Z' "$C/skills/x-tz-in/SKILL.md"

S=$C/skills/m-run/scripts
add "$main" Bash "$P" main "$T" "S=$S; bash \$S/make.sh main; ls $C/skills/n-ls; wc -l $C/skills/o-wc/SKILL.md; echo $C/skills/p-echo/SKILL.md"
add "$main" Bash "$P" main "$T" "cat > /tmp/x.sh <<'EOF'
cat $C/skills/q-heredoc/SKILL.md
EOF
cat /tmp/a > $C/skills/r-redir/SKILL.md; grep -n x $C/skills/s-grep/SKILL.md"
add "$main" Agent "$P" main "$T" "먼저 $C/skills/aa-agent/SKILL.md 를 읽는다"
add "$main" blob "$P" main "$T" "cat $C/skills/ab-blob/SKILL.md"
add "$main" Read "$P" main "$T" "/w/j-dev-kit/plugins/workflow/skills/y-src/SKILL.md"
add "$main" Read "$P" main '2026-11-30T14:00:00.000Z' "$C/skills/x-tz-out/SKILL.md"
add "$main" Read "$P" main '2026-12-04T01:00:00.000Z' "$C/skills/w-late/SKILL.md"
add "$projects/-w-other/s4.jsonl" Read /w/other main "$T" "$C/skills/t-other/SKILL.md"
add "$projects/-w-proj2/s5.jsonl" Read /w/proj2 main "$T" "$C/skills/u-similar/SKILL.md"

keep_records_in_period() { find "$projects" -name '*.jsonl' -exec touch -t 202612100000 {} +; }
keep_records_in_period

skills=$tmp/skills
mkdir -p "$skills/z-unread/scripts" "$skills/a-read" "$skills/start/playbooks"
touch "$skills/z-unread/SKILL.md" "$skills/z-unread/scripts/t.sh" "$skills/a-read/SKILL.md" "$skills/start/playbooks/z-play.md"

run() { out=$(TZ=Asia/Seoul CLAUDE_CONFIG_DIR=${cfg_dir:-$cfg} COUNT_READS_SKILLS_DIR=$skills bash "$script" "$@" 2> "$tmp/err"); rc=$?; err=$(cat "$tmp/err"); }
row() { [[ $'\n'$out$'\n' == *$'\n'"$1"$'\n'* ]]; }
starts() { [[ $1 == "$2"* ]]; }
no_zero() { ! row "0${tab}$1${tab}-"; }
no_file() { ! printf '%s\n' "$out" | cut -f2 | grep -qxF "$1"; }
tab=$'\t'

run "$P" 2026-12-01 2026-12-03
check "끝 값 0" [ "$rc" = 0 ]
check "머리 줄" [ "${out%%$'\n'*}" = "횟수${tab}파일${tab}브랜치" ]
check "Read 도구" row "1${tab}skills/a-read/SKILL.md${tab}w/001-a"
check "Bash cat" row "1${tab}skills/b-cat/SKILL.md${tab}w/001-a"
check "변수로 만든 경로" row "1${tab}skills/c-var/SKILL.md${tab}w/001-a"
check "중괄호 변수와 큰따옴표" row "1${tab}skills/c-brace/SKILL.md${tab}w/001-a"
check "for 목록 첫째" row "1${tab}skills/d-for1/SKILL.md${tab}w/001-a"
check "for 목록 둘째" row "1${tab}skills/d-for2/SKILL.md${tab}w/001-a"
check "export 변수와 ../ 를 접은 sed" row "1${tab}skills/e-dots/SKILL.md${tab}w/001-a"
check "Read 의 ../ 를 접음" row "1${tab}skills/e-read-dots/SKILL.md${tab}w/001-a"
check "head" row "1${tab}skills/l-head/a.md${tab}w/001-a"
check "tail" row "1${tab}skills/l-tail/b.md${tab}w/001-a"
check "awk" row "1${tab}skills/l-awk/c.md${tab}w/001-a"
check "cd 뒤 상대 경로 cat" row "1${tab}skills/ad-cd/SKILL.md${tab}w/001-a"
check "cd 뒤 상대 경로 sed" row "1${tab}skills/ad-cd2/SKILL.md${tab}w/001-a"
check "cd 뒤 상대 경로 head -n" row "1${tab}skills/ad-cd3/x.md${tab}w/001-a"
check "cd 뒤 sed 스크립트는 파일이 아님" no_file skills/1,60p
check "cd 뒤 head 의 줄 수는 파일이 아님" no_file skills/5
check "cd 와 for 목록 첫째" row "1${tab}skills/ae-for1/SKILL.md${tab}w/001-a"
check "cd 와 for 목록 둘째" row "1${tab}skills/ae-for2/SKILL.md${tab}w/001-a"
check "중괄호 묶음 첫째" row "1${tab}skills/ag-brace/a.md${tab}w/001-a"
check "중괄호 묶음 둘째" row "1${tab}skills/ag-brace/b.md${tab}w/001-a"
check "모르는 변수로 시작하는 경로(\$HOME)" row "1${tab}skills/ak-home/SKILL.md${tab}w/001-a"
check "공백이 든 값은 파일이 아님" no_file "skills/aj-a1 aj-a2/SKILL.md"
check "풀지 못한 변수는 파일이 아님" no_file 'skills/$m/SKILL.md'
check "풀지 못한 \$(…) 는 파일이 아님" no_file 'skills/$(ls $C/skills | head -1)/SKILL.md'
check "한 호출에 같은 파일 두 번 → 1" row "1${tab}skills/k-once/SKILL.md${tab}w/001-a"
check "브랜치 둘" row "2${tab}skills/k-branches/SKILL.md${tab}main, w/001-a"
check "판 번호가 다른 설치본 → 한 줄" row "2${tab}skills/h-ver/SKILL.md${tab}w/001-a"
check "스킬 불러오기 → SKILL.md" row "1${tab}skills/i-skill/SKILL.md${tab}main"
check "하위 에이전트 기록" row "1${tab}skills/f-sub/SKILL.md${tab}w/001-a"
check "워크트리 세션 폴더" row "1${tab}skills/g-wt/SKILL.md${tab}w/007-x"
check "두 폴더의 같은 세션 → 1" row "1${tab}skills/j-dup/SKILL.md${tab}main"
check "UTC 로 전날이어도 지역 날짜가 기간 안" row "1${tab}skills/x-tz-in/SKILL.md${tab}main"
check "안 읽힌 md → 0 줄" row "0${tab}skills/z-unread/SKILL.md${tab}-"
check "안 읽힌 플레이북 → 0 줄" row "0${tab}skills/start/playbooks/z-play.md${tab}-"
check "읽힌 파일은 0 줄이 없다" no_zero skills/a-read/SKILL.md
check "안 읽힌 .sh → 줄 없음" no_file skills/z-unread/scripts/t.sh
check "많은 순으로 놓는다" [ "$(printf '%s\n' "$out" | sed -n 2p | cut -f1)" = 2 ]
for f in m-run/scripts/make.sh n-ls o-wc/SKILL.md p-echo/SKILL.md q-heredoc/SKILL.md r-redir/SKILL.md s-grep/SKILL.md \
  aa-agent/SKILL.md ab-blob/SKILL.md af-cd-away/SKILL.md ah-rel/SKILL.md ai-glob*/SKILL.md ai-glob/?.md y-src/SKILL.md x-tz-out/SKILL.md w-late/SKILL.md t-other/SKILL.md u-similar/SKILL.md; do
  check "세지 않음: $f" no_file "skills/$f"
done
check "workflow 밖 스킬 불러오기 → 줄 없음" no_file skills/verify-proj/SKILL.md

run "$P/" 2026-12-01 2026-12-03
check "프로젝트 경로 끝의 / → 같은 결과" row "1${tab}skills/g-wt/SKILL.md${tab}w/007-x"
run "$P/." 2026-12-01 2026-12-03
check "프로젝트 경로 끝의 /. → 같은 결과" row "1${tab}skills/g-wt/SKILL.md${tab}w/007-x"
run "$P/x/../" 2026-12-01 2026-12-03
check "프로젝트 경로의 .. 를 접음" row "1${tab}skills/g-wt/SKILL.md${tab}w/007-x"
run /w/none 2026-12-01 2026-12-03
check "맞는 기록이 없음 → 표준 오류로 알림" starts "$rc:${err#*$'\n'}" "0:경고:"
run "$P" 2026-12-04
check "끝일 없음 → 시작일부터 끝까지" row "1${tab}skills/w-late/SKILL.md${tab}main"
run "$P"
check "인자 모자람 → 끝 값 2, 사용법" starts "$rc:$err" "2:사용법:"
run "$P" 2026-12
check "날짜 꼴이 아님 → 끝 값 2" [ "$rc" = 2 ]
cfg_dir=$tmp/none run "$P" 2026-12-01
check "기록 폴더 없음 → 끝 값 2" [ "$rc" = 2 ]

exit "$fail"
