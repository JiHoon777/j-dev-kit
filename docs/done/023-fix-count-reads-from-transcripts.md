---
id: '023'
title: 플러그인 파일 읽기를 세션 기록으로 센다
status: Done
labels: [fix]
priority: high
dependencies: []
created_date: 2026-12-03
updated_date: 2026-12-03
---

## Description

018 에서 둔 사용 기록 훅(`plugins/workflow/hooks/log-read.sh`)은 Read·Skill 도구만 남긴다. 그런데 세션은 플러그인 파일을 대부분 Bash `cat`으로 읽는다. 그래서 실제로 읽힌 원칙·플레이북·no-comments 가 기록에는 0으로 남는다.

- 2026-12-01 이후 todak 항목 넷의 세션 기록을 보면 원칙 3개(011 하위 에이전트), feature 플레이북(011, 013), deslop·no-comments(010~012)가 읽혔다. 같은 기간 훅 기록 93줄에는 이 파일들이 하나도 없다.
- 019 는 이 기록으로 지울 것을 정하게 되어 있다. 이대로 하면 읽힌 것을 안 읽혔다고 보고 지운다.
- 세션 기록(`~/.claude/projects/*/*.jsonl`)에는 도구와 상관없이 모든 읽기가 남는다. 지난 세션도 남아 있어 거슬러 셀 수 있다.

그래서 세션 기록에서 세는 스크립트를 두고, 고장 난 훅을 지운다. 019 는 이 스크립트로 센 기록이 쌓인 뒤에 한다.

근거: `docs/backlog/references/2026-12-02-workflow-다이어트-2.md`(후보 A), 조사 노트 `docs/backlog/references/research_notes/2026-12-02-workflow-다이어트-2/`(`안쪽.md` A1-2, `transcript-reads-by-file.md`, `usage.tsv`).

가정:

- 백로그 규칙상 019 는 더 큰 번호인 이 항목을 `dependencies`에 적을 수 없다. 그래서 019 의 Description 에 "023 뒤에 한다"를 글로 적었다.
- 기존 기록 파일 `~/.claude/workflow-usage.tsv`는 사용자 폴더에 있어 이 항목이 지우지 않는다. 지워도 된다고 알린다.

이번에 빼는 것: 무엇을 지울지 정하기(019), 이름만 대는 원칙 문제와 검증 스킬 다섯의 판단(019 에서 본다).

## Acceptance Criteria

<!-- AC:BEGIN -->

- [x] #1 기간과 프로젝트를 주고 스크립트를 돌리면, 플러그인 파일(원칙, 플레이북, 스킬, 참조)마다 읽힌 횟수와 항목(브랜치)이 나온다. Read 도구, 파일을 여는 Bash(`cat`·`sed`·`head`·`tail`), 하위 에이전트 기록을 세고, 스크립트 실행·`ls`·`wc`는 세지 않는다
- [x] #2 시나리오 테스트가 검증 명령에서 돈다. 변수로 만든 경로, 하위 에이전트 기록, 워크트리 세션 폴더, 판 번호가 다른 설치본 경로, 세지 않는 명령을 검사한다
- [x] #3 그 스크립트로 2026-12-01 이후 todak 기록을 센 결과에, 이미 확인한 읽기(011 의 원칙 3개, feature 플레이북)가 나온다
- [x] #4 `hooks/log-read.sh`, `hooks.json`의 PostToolUse, `scripts/test-log-read.sh`가 없다. README 두 개에 사용 기록 훅 문구가 없다
- [x] #5 019 의 AC #1 이 이 스크립트로 센 표를 가리키고, AC #6(훅을 남길지)이 빠졌다

<!-- AC:END -->

## Definition of Done

<!-- DOD:BEGIN -->

- [x] #1 `claude plugin validate . && bash scripts/check-repo-rules.sh` 통과
- [x] #2 `plugin.json` `version`을 올렸다

<!-- DOD:END -->

## Implementation Plan

**무엇을 하나:** 세션 기록(`~/.claude/projects/**/*.jsonl`)에서 workflow 플러그인 설치본의 `skills/` 파일을 읽은 도구 호출을 세는 스크립트 `scripts/count-reads.sh`와 그 시나리오 테스트를 두고, 고장 난 사용 기록 훅을 지운다. 019 의 AC 를 이 스크립트에 맞춘다. 이번에 빼는 것: 무엇을 지울지 정하기(019), 에이전트 정의(`agents/*.md`) 읽기.

**플레이북:** `playbooks/bug-fix.md`. 재현은 3단계에서 했다(아래 Baseline 의 재현). 원인은 훅 설계다: `hooks.json`의 matcher 가 `Read|Skill`이라 Bash 읽기와 사용자가 친 슬래시 명령을 볼 수 없다. 실패하는 테스트를 먼저 커밋하고 그 위에 스크립트를 올린다.

**도구와 단계:** bash 가 받고 perl(`JSON::PP`, macOS 기본 perl 에 있다)이 센다. `check-repo-rules.sh`가 이미 perl 을 쓴다. 줄마다 JSON 을 풀기 전에 `/plugins/cache/`나 `Base directory for this skill`이 든 줄만 고른다(기록이 크다. 12-01 이후 267MB).

**셀 것 (데이터 모양):** 읽기 하나 = (도구 호출 id 또는 기록 uuid, 시각, cwd, 브랜치, 플러그인 파일 `skills/...`).
- Read 도구의 `file_path`
- Bash `command` 안의 `cat`·`head`·`tail`·`sed`·`awk`·`nl`·`less`·`more` 인자. 한 명령 안의 `이름=값`, `export 이름=값`, `for 이름 in ...` 을 풀어 `$이름`·`${이름}`을 바꾼다. 작은따옴표 안은 풀지 않는다. 히어독 본문과 리다이렉트 대상은 인자가 아니다. `bash`·`ls`·`wc`·`grep`·`echo` 같은 다른 명령의 인자는 세지 않는다.
- 스킬 불러오기: `Base directory for this skill: <경로>` 로 시작하는 메타 기록 → `skills/<이름>/SKILL.md`. Skill 도구와 사용자가 친 `/start` 둘 다 이것을 남긴다.
- 플러그인 파일: 경로의 `.`·`..`를 접은 뒤 `/plugins/cache/<마켓>/workflow/<판>/skills/...` 꼴. 판이 달라도 같은 파일이다. 저장소의 `plugins/workflow/` 원본을 읽은 것(플러그인 개발)은 세지 않는다.
- 하위 에이전트 기록(`<세션>/subagents/*.jsonl`)도 읽는다. 같은 세션 기록이 두 폴더에 있을 수 있어(워크트리로 옮긴 세션) 도구 호출 id·uuid 로 한 번만 센다. 한 호출이 같은 파일을 여러 번 읽어도 1번이다.
- 프로젝트: 기록의 `cwd`가 주어진 경로이거나 그 아래(워크트리 `.claude/worktrees/` 포함). 기간: 기록 시각의 지역 날짜가 시작일~끝일.

**사용법:** `bash scripts/count-reads.sh <프로젝트 경로> <시작일> [<끝일>]`. 출력은 탭으로 나눈 `횟수, 파일, 브랜치들` 표이고 횟수가 많은 순이다. 저장소의 `plugins/workflow/skills/` 아래 `.md` 가운데 한 번도 안 읽힌 것은 `0 … -` 줄로 붙인다. 환경 변수 `CLAUDE_CONFIG_DIR`(기록 위치, Claude Code 와 같다), `COUNT_READS_SKILLS_DIR`(0 줄을 뽑을 폴더)는 테스트용이다.

**바꿀 파일과 순서:** 걷어 내기를 먼저 한다(principle-subtract-before-you-add).
1. 훅 지우기: `plugins/workflow/hooks/log-read.sh`, `hooks.json`의 `PostToolUse`와 description 의 사용 기록 문장, `scripts/test-log-read.sh`. README 두 개의 사용 기록 줄과 hooks 폴더 줄의 `log-read.sh`. `plugin.json` version 0.23.0 → 0.23.1. `marketplace.json`·README 의 플러그인 설명에는 사용 기록 문구가 없어 그대로다.
2. `scripts/test-count-reads.sh` (실패하는 것을 확인하고 커밋): 가짜 `CLAUDE_CONFIG_DIR`에 기록을 만들어 돌린다. 시나리오: Read, Bash `cat`, 변수 경로, `for` 목록, `..` 경로, 하위 에이전트 기록, 워크트리 세션 폴더, 판이 다른 설치본, 스킬 불러오기, 두 폴더에 같은 세션, 세지 않는 명령(`bash`, `ls`, `wc`, `echo`, 히어독, 리다이렉트), 다른 프로젝트·이름이 비슷한 프로젝트, 기간 밖, 저장소 원본 경로, 0 줄, 잘못된 인자.
3. `scripts/count-reads.sh`. README 두 개의 개발 쪽 파일 목록에 더한다.
4. `scripts/check-repo-rules.sh`: 검사 7의 짝 테스트 대상을 `scripts/`의 도구 스크립트까지 넓힌다(지금은 `check-repo-rules.sh`와 `plugins/`의 `.sh`만). 그래야 뒤에 `count-reads.sh`만 고쳐도 테스트가 돈다(AC #2). `scripts/test-check-repo-rules.sh`에 시나리오를 더하고 README 두 개의 검사 설명을 맞춘다.
5. 019: AC #1 이 이 스크립트로 센 표를 가리키게 고치고 AC #6 을 뺀다. Description 의 훅 이야기도 맞춘다.
6. 실제 기록으로 AC #3 을 돌려 Implementation Notes 에 남긴다.

**성공 기준:**
- AC #1: 실제 기록에 스크립트를 돌린 출력(Implementation Notes)과 테스트.
- AC #2: `bash scripts/check-repo-rules.sh` 출력에 `테스트 통과: scripts/test-count-reads.sh`, 그리고 check-repo-rules 시나리오(`scripts/` 도구만 바뀜 → 짝 테스트 돎).
- AC #3: `bash scripts/count-reads.sh /Users/jihoon/jihoons/projects/todak 2026-12-01` 출력에 원칙 3개와 `skills/start/playbooks/feature.md`.
- AC #4: `ls`·`grep` 출력.
- AC #5: 019 파일의 AC 절(판정 에이전트).

## Implementation Notes

### Baseline

- 검증 명령 통과(`claude plugin validate .` ✔, `저장소 규칙 검사 통과`).
- 재현(2026-12-03): `~/.claude/workflow-usage.tsv`의 todak 줄 가운데 2026-12-01 이후 78줄에 `principle-`·`playbooks/`가 0줄이다. 같은 기간 todak 세션 기록에는 `D=…/workflow/0.22.1/skills; for n in principle-make-operations-idempotent principle-test-behavior-not-implementation principle-laziness-protocol; do … cat $D/$n/SKILL.md …` 가 있다. 훅 기록에는 `workflow:start`도 없다(사용자가 친 `/start`).

### 정한 것

- 스크립트는 플러그인이 아니라 저장소 `scripts/`에 둔다 — 쓰는 사람은 플러그인을 고치는 쪽(019)이고, 사용자 기계에서 돌 일이 없다(principle-subtract-before-you-add: 배포되는 훅을 지우고 배포되지 않는 도구로 바꾼다) — 플러그인 사용자가 자기 사용량을 보고 싶어 하면 옮겨야 한다
- bash + perl(`JSON::PP`)로 쓴다 — `check-repo-rules.sh`가 이미 perl 을 요구하고 macOS 기본 perl 에 `JSON::PP`가 있다. jq·python 은 저장소 스크립트가 아직 쓰지 않는다 — 낮음
- 읽기로 세는 Bash 명령에 AC 의 넷 말고 `awk`·`nl`·`less`·`more`를 더하고, `grep`은 세지 않는다 — todak 기록에 `awk '/^### 원칙/…' …/start/SKILL.md`처럼 awk 로 본문을 읽은 명령이 있다. grep 은 맞는 줄만 보여 글을 읽었다고 보기 어렵다 — grep 으로만 본 파일이 0 으로 남는다
- 횟수는 도구 호출(또는 스킬 불러오기) 하나에 파일마다 1번이다. Read 를 offset 으로 나눠 읽으면 여러 번이다 — 019 는 읽혔는지와 몇 항목에 걸쳤는지를 보고, 그것은 브랜치 칸이 보여 준다 — 긴 파일이 실제보다 많아 보인다
- 0 줄을 붙인다(저장소 `plugins/workflow/skills/` 아래 `.md`) — AC #1 의 "파일마다"와 019 AC #2 의 "한 번도 나오지 않은 것"을 스크립트가 바로 답하게 — 낮음
- Bash 파서는 기록에서 본 꼴만 푼다: 한 명령 안의 변수, `for` 목록, `cd` 뒤 상대 경로, `{a,b}`, awk. glob, `$(...)` 안, 앞 호출에서 정한 변수와 폴더, 백틱은 풀지 않는다. 읽기 명령의 인자 가운데 확장자가 있는 것만 파일로 본다(sed 스크립트 `1,60p`, `head -n 5`의 5 를 빼려고) — principle-subtract-before-you-add("추측한 예외 경우가 아니라 관찰된 쓰임에 맞춰"). 모든 기록(가장 이른 것 2026-11-17)에서 플러그인 경로와 읽기 명령이 함께 든 Bash 157개를 훑어 꼴을 골랐다 — 풀지 않는 꼴로 읽은 파일은 0 으로 남는다
- 구현을 하위 에이전트에 맡기지 않고 직접 한다 — 셀 것과 세지 않을 것의 경계가 구현 중 정해지는 일이다(playbooks/bug-fix.md 는 맡기라고 한다) — 낮음
- 검증 스킬은 묻지 않는다 — 018 에서 정했다(이 저장소에는 몰아 볼 앱이 없다) — 없음

### 계획에서 바뀐 것

- `cd` 뒤 상대 경로와 `{a,b}`를 푼다. 처음에는 기록에 없다고 보고 뺐는데, 모든 기록(가장 이른 것 2026-11-17)에서 플러그인 경로와 읽기 명령이 함께 든 Bash 157개를 훑으니 `cd …/workflow/0.18.1/skills && cat principle-…/SKILL.md …` 꼴이 19개, `cat …/{README.md,search.md}`가 1개였다. 시나리오를 먼저 더해 실패를 보고 고쳤다.
- 정리(deslop): 문자열 내용의 스킬 불러오기, 백틱, `local`·`declare`·`readonly` 처리를 뺐다. 스킬 불러오기 기록 323건은 모두 리스트 내용이고, 문자열로 된 15건은 압축 뒤 다시 붙인 `attachment` 기록이라 세지 않는 것이 맞다. 빼기 전과 뒤의 출력이 todak·nolmeong·bbibik·j-dev-kit(2026-11-15 이후)에서 같다.
- 앞선 조사(`research_notes/2026-12-02-workflow-다이어트-2/transcript-reads-by-file.md`)와 숫자가 다른 곳: 그 조사는 `wc`·`bash`·`grep`도 읽기로 셌다. 013 의 `figure-it-out`은 `wc -l`로 줄 수만 센 것이라 이 스크립트에서는 0 이다. `base-tests.sh` 5 → 2 도 실행 3번이 빠진 것이다.

### AC #3 실행

`bash scripts/count-reads.sh /Users/jihoon/jihoons/projects/todak 2026-12-01` (2026-12-03, 기록 파일 129개). 0 이 아닌 줄 19개, 0 줄 53개. 원칙·플레이북 줄:

```
2	skills/principle-laziness-protocol/SKILL.md	w/011-feat-vocabulary-parser-sample-documents
2	skills/principle-make-operations-idempotent/SKILL.md	w/011-feat-vocabulary-parser-sample-documents
2	skills/principle-test-behavior-not-implementation/SKILL.md	w/011-feat-vocabulary-parser-sample-documents
2	skills/start/playbooks/feature.md	w/011-feat-vocabulary-parser-sample-documents, w/013-content-first-content-production
```

같은 기간 훅 기록(`~/.claude/workflow-usage.tsv`)에는 이 네 파일이 없었다(Baseline 의 재현). `skills/no-comments/SKILL.md` 7, `skills/deslop/SKILL.md` 4 도 훅 기록에는 0 이었다.

### 마무리 점검

- 정리(deslop): 위 "계획에서 바뀐 것"의 정리 줄.
- 주석(no-comments, comment-sicko): 코드를 다시 말한 주석 13개를 지우고 1개를 줄였다. `MUST KILL` 셋은 이름으로 고쳤다: 풀지 않을 `$` 자리 `"\x01"` → `$UNEXPANDED_DOLLAR`, cd 폴더를 붙이지 않을 경로 `$absolute` → `$not_relative`, 테스트의 mtime `touch` → `keep_records_in_period`. 에이전트가 머리 주석("glob 은 세지 않는다")과 코드가 다른 것을 찾았다(`skills/*/SKILL.md` 줄이 나왔다). 시나리오를 더하고 코드를 주석에 맞췄다. 실제 기록 출력은 todak·nolmeong·bbibik·j-dev-kit(2026-11-15 이후)에서 그대로다.
- 검증(2026-12-03): `claude plugin validate .` → `✔ Validation passed`, `bash scripts/check-repo-rules.sh` → `테스트 통과: scripts/test-check-repo-rules.sh`, `테스트 통과: scripts/test-count-reads.sh`, `저장소 규칙 검사 통과`.

### AC 판정

- #1 통과 — 테스트로 확인 — `scripts/test-count-reads.sh` 59개 통과: Read, `cat`·`sed`·`head`·`tail`·`awk`, 스킬 불러오기, 하위 에이전트 기록, 기간·프로젝트 거름, 세지 않는 `bash`·`ls`·`wc`·`echo`·`grep`. 실제 기록 실행은 "AC #3 실행"
- #2 통과 — 실행으로 확인 — 검증 출력의 `테스트 통과: scripts/test-count-reads.sh`. 시나리오 이름: 변수로 만든 경로, 하위 에이전트 기록, 워크트리 세션 폴더, 판 번호가 다른 설치본, `세지 않음: …`. 뒤에 `count-reads.sh`만 바뀌어도 돌게 한 것은 `test-check-repo-rules.sh`의 `scripts/ 도구만 바뀜 → 짝 테스트 돌림`(61개 중 61개 맞음)
- #3 통과 — 실행으로 확인 — "AC #3 실행"의 원칙 3줄과 `skills/start/playbooks/feature.md` 줄
- #4 통과 — 실행으로 확인 — `ls plugins/workflow/hooks/` → `hooks.json verify-on-stop.sh`, `scripts/`에 `test-log-read.sh` 없음, `grep -c PostToolUse hooks.json` → 0, `grep -nE 'log-read|workflow-usage|사용 기록|Usage log|usage log' README.md README.en.md hooks.json` → 끝 값 1(없음)
- #5 통과 — 실행으로 확인 — 판정 에이전트: 019:26 의 AC #1 이 `scripts/count-reads.sh`로 센 표를 가리킨다. 019 의 AC 절에 `grep -nE '#6|log-read|훅을 남길|workflow-usage'` → 끝 값 1(없음)
- DoD #1 통과 — 실행으로 확인 — 위 검증 출력
- DoD #2 통과 — 실행으로 확인 — `plugin.json` `"version": "0.23.1"`(기준 0.23.0), 검사 6 통과

### 리뷰

- 테스트가 고친 것을 증명하나(`base-tests.sh main 'bash {}'`): `기준에서 실패: scripts/test-check-repo-rules.sh`, `기준에서 실패: scripts/test-count-reads.sh`. 기준에서도 통과한 테스트는 없다.
- 리뷰: code-review 지적 16개와 확인 못 한 것 2개, security-review 는 취약점 없음과 기준 아래 후보 3개. 판정 에이전트가 합쳐 19개로 판정했다: 🔴 0, 🟡 2, ⚪ 16, 틀림 1.
- 고친 🟡 2(재판정: 둘 다 고쳐짐, 테스트와 실행으로 확인):
  - 풀리지 않은 값이 가짜 줄로 나왔다(`skills/a1 a2/SKILL.md`, `skills/$n/…`, `skills/$(…)/…`). `plugin_file`이 잡은 `skills/…`에 `$`나 공백이 있으면 버린다. `$HOME/…`으로 시작하는 경로는 그대로 센다. 시나리오 4개를 먼저 더했다.
  - 프로젝트 경로를 정규화하지 않아 `…/proj/.`를 주면 표가 모두 0 이었다. 상대 경로, `.`, `..`, 끝의 `/`를 접고, 기간 안에 그 경로의 기록이 없으면 표준 오류로 경고한다. 시나리오 3개를 먼저 더했다.
  - 고친 뒤 실제 기록 출력은 todak·nolmeong·bbibik·j-dev-kit(2026-11-15 이후)에서 그대로다.
- 틀림 1: AC #5 미체크 — 판정 전이었다. 위 AC 판정에 적었다.
- ⚪ 16 은 고치지 않았다. 그 가운데:
  - 나중 후보 10: 파서가 기록에 아직 없는 꼴에서 틀린다(서브셸 `cd`, `for` 안의 `cd`, `<(…)`, 앞에 붙인 대입, 큰따옴표 안 `{a,b}`, `<<EOF` 탭, `$(…)` 안 따옴표, `$'…'`), `projects`가 심볼릭 링크, 공백 든 홈 경로, 제어 문자 출력, 펼침 수 상한. 모든 기록(가장 이른 것 2026-11-17)에 이 꼴은 0건이다.
  - 사람이 정할 것 2: 세션 기록 보관 기간(CLI 세션은 `cleanupPeriodDays` 기본 30일 뒤 지워진다. Desktop 세션은 남는다), 커밋에 든 로컬 절대 경로와 개인 프로젝트 이름(기존 문제. main 에 이미 같은 꼴이 있다).
  - 그 밖 4: 없는 날짜(`2026-02-30`)에 rc 25, 테스트 for 목록의 glob 따옴표, 019 제목의 "사용 기록", 019 의 놓치는 경로 목록이 머리 주석보다 좁다.

### 머지

- 로컬 머지(`merge: local` 설정). `main`에 머지하고 푸시한다. main 에 먼저 있던 푸시 전 백로그 커밋 2개도 함께 올라간다(2026-12-03 사용자 승인).

### 사용자가 정한 것

- 세션 기록 보관 기간: 설정은 바꾸지 않는다. 019 시작 조건에 "터미널 세션 기록은 30일 안에 센다"를 적었다.
- 커밋에 든 로컬 경로와 프로젝트 이름: 그대로 둔다. 저장소 공개 여부는 `gh` 인증이 없어 확인하지 못했다.
- 나중 후보 10(파서가 기록에 아직 없는 꼴): 새 항목을 만들지 않는다. 019 를 하다 그 꼴이 기록에 나오면 그때 만든다.

## Final Summary

- 바뀐 것: 사용 기록 훅(`log-read.sh`)과 그 테스트를 지웠다(workflow 0.23.1). 세션 기록에서 플러그인 파일 읽기를 세는 `scripts/count-reads.sh`와 시나리오 테스트 66개를 두었다. 검사 7 이 `scripts/` 도구의 짝 테스트도 돌린다. README 두 개와 019 의 Description·AC·시작 조건을 맞췄다.
- 리뷰에서 고친 것: 풀리지 않은 값이 가짜 줄로 나오던 것, 프로젝트 경로를 정규화하지 않아 `…/proj/.`에서 표가 모두 0 이던 것.
- 미룬 것: 없다. 새 항목도 없다.
- 그대로 둔 지적: ⚪ 16. 파서가 못 푸는 꼴 10은 모든 기록(2026-11-17 이후)에 0건이라 지금 숫자를 바꾸지 않는다. 사람이 정할 것 2는 위 "사용자가 정한 것"대로 했다. 그 밖 4는 표의 숫자에 닿지 않는다.
- 사용자가 바로잡은 것: 019 에서 바로 지우자는 제안에 "데이터 수집도 제대로 안 됐는데 무엇을 지우냐"고 해서 이 항목을 따로 만들었다. 마지막 메시지가 어렵다고 해서 쉬운 말로 다시 썼다.
