---
id: '018'
title: 'workflow 다이어트: 겹친 단계·번역본·eval 을 덜고, 무엇이 읽히는지 잰다'
status: Done
labels: [chore]
priority: high
dependencies: []
created_date: 2026-11-30
updated_date: 2026-11-30
---

## Description

2026-11-30 진단(`docs/backlog/references/2026-11-30-workflow-다이어트-진단.html`, 조사 노트 `docs/backlog/references/research_notes/2026-11-30-workflow-다이어트-진단/`)의 결론은 이렇다. workflow 의 뼈대는 실무자 주류와 같다(AC 계약, 실행 중 묻지 않기, 만든 쪽이 아닌 판정, 사람 머지). 하지만 같은 일을 하는 겹이 있고 유지 비용이 크다.

- `/start`는 매번 약 4.3만 자를 싣는다. 진입·절차 2.9만 자에, 해당 없는 항목에도 스택 점검 넷이 모두 불려 1.4만 자가 더해진다.
- 커밋 310개 중 122개가 영어판(`i18n/`)을 건드렸다.
- eval 392개 파일 중 절반 가까이가 결정에 쓰이지 않는다.

사용자 기준 "없어도 의도대로 동작하는 규칙은 두지 않는다"(11-27)로 덜어 낸다. 원칙·플레이북을 지울지는 나중에 숫자로 정할 수 있게, 무엇이 읽히는지 재는 장치를 둔다.

남길 eval 은 `start-plan-real`, `create-many`, `survey-outside`, `real-line`, `real-sky`, `real-birthday`, `real-todak-002` 7개다(2026-11-30 사용자 요청으로 11개에서 더 줄였다. 기준은 CLAUDE.md `## eval`, 근거는 조사 노트 `eval-운영.md`). `trigger-real`, `create-few`, `supabase-seeded`, `api-seeded`는 두 판을 가르지 못했다. 나머지 16개(`compose-real-*` 9개, `end-fix-real`, `start-plan`, `reviewer-svelte`, `real-svelte-001`, `real-svelte-005`, `mockup-cart`, `plan-todak-010`)는 우리 기록이 근거로 쓰지 않는다고 적었거나, 결정을 끝냈거나, 정답이 없다.

### 사용자가 정한 것 (2026-11-30)

- 번역본 `i18n/`은 모두 지운다. `README.en.md`는 남긴다.
- `/backlog`도 하위 세션을 쓰지 않는다(`/start`는 11-27, 5cbb52b 에 뺐다).
- eval 은 정말 필요한 것만 남긴다.
- 원칙 24·플레이북 8·가져온 스킬은 이번에 지우지 않는다. 사용 기록을 3~5 항목 모은 뒤 따로 정한다.
- 한 항목으로 한다.

이번에 빼는 것: 원칙·플레이북·가져온 스킬 삭제, 리뷰어 구성 변경, 머지 방식 변경.

## Acceptance Criteria

<!-- AC:BEGIN -->

- [x] #1 `i18n/`이 없다. CLAUDE.md, `check-repo-rules.sh`와 그 테스트에 번역본(`i18n/en/`) 규칙과 검사가 없다(`docs/` 밖에서 `git grep -n 'i18n'`이 비어 있다). `README.en.md`는 남아 있다
- [x] #2 `docs/backlog/_proposals.md`가 없다
- [x] #3 eval 사례는 Description 의 7개만 남았고, 안내 README 는 하나다
- [x] #4 `/backlog`가 하위 세션을 띄우지 않고 부른 세션에서 한다. backlog 스킬, README 두 개, kit-help 에 `--here`와 하위 세션 지휘 규칙이 없다
- [x] #5 모델 역할이 둘이다(판단하는 일 opus·xhigh, 기계적인 일 opus·high). `kit-setup`도 둘만 다룬다. `merge` 설정은 그대로다. 이 저장소의 `.claude/workflow.json`도 새 형식이다
- [x] #6 정리(deslop, no-comments)는 6단계에서 한 번만 한다. 5단계에 커밋마다 하는 deslop 이 없다
- [x] #7 리뷰가 끝난 뒤 판정 에이전트 하나가 AC 판정과 리뷰 지적 판정을 함께 한다. 고친 뒤 재판정은 따로 남는다. AC 가 실패하면 고친 뒤 리뷰를 다시 돈다
- [x] #8 판정의 "통과"마다 "실행으로 확인 / 테스트로 확인 / 읽기만 함" 중 하나가 붙는다. 마지막 메시지가 읽기만 한 통과의 개수를 알린다
- [x] #9 스택 점검은 CLAUDE.md 의 `stack:` 줄을 따른다. 줄이 있으면 그 줄에 든 영역의 점검만 부르고, `stack: 없음`이면 하나도 부르지 않고, 줄이 없으면 지금처럼 모두 부른다
- [x] #10 플러그인 설명(plugin.json·marketplace.json·README 표)이 500자 이하다. kit-help 에 스킬 목록 표가 없고, README 와 start 색인을 읽어 답한다. start 색인의 unslop 대상에 "대화 중 답"이 없다
- [x] #11 1단계의 브랜치 상태를 스크립트가 판정하고, 그 시나리오 테스트가 검증 명령에서 돈다. 절차에는 상태표 대신 결과별로 할 일만 있다
- [x] #12 플러그인의 스킬·원칙·플레이북 파일을 읽을 때마다 날짜·항목(브랜치)·파일이 한 줄씩 남는다. 기록은 커밋되지 않는 곳에 둔다. 훅에 시나리오 테스트가 있다
- [x] #13 `check-repo-rules.sh`가 SKILL.md 가 20,000 B 를 넘을 때, start 절차 파일이 이 항목을 마친 크기를 넘을 때, 없는 스킬·명령 이름(예: `/task`, `/lead`)을 가리키는 글이 있을 때 실패한다. 시나리오 테스트가 있다
- [x] #14 남긴 eval 가운데 이번 변경이 닿는 사례를 이 항목 전과 뒤로 돌린 결과(평균 ± 표준편차)가 Implementation Notes 에 있고, 바꾼 뒤가 012 판정 규칙으로 나빠지지 않았다. 닿지 않아 돌리지 않은 사례와 그 이유가 적혀 있다(2026-11-30 사용자가 좁힘)
- [x] #15 README 두 개와 kit-help 가 바뀐 것과 맞고, workflow `version`이 올랐다

<!-- AC:END -->

## Definition of Done

<!-- DOD:BEGIN -->

- [x] #1 `claude plugin validate . && bash scripts/check-repo-rules.sh` 통과
- [x] #2 `plugin.json` `version`을 올렸다

<!-- DOD:END -->

## Implementation Plan

**무엇을 하나:** 번역본·낡은 파일·쓰지 않는 eval 을 지우고, `/start`·`/backlog`의 겹친 단계와 글을 줄이고, 무엇이 읽히는지 재는 훅과 되돌아가지 않게 막는 검사를 더한다. 원칙·플레이북·가져온 스킬은 건드리지 않는다.

**플레이북:** 맞는 것이 없고 여러 갈래라 `figure-it-out`. 끝 조건은 AC #1~#15 와 DoD. 단위 약 12개. 엄밀함은 높은 쪽(다섯 프로젝트가 쓰는 절차를 바꾼다): 단위마다 스크립트 테스트와 검증 명령, 끝에 eval 전후 비교와 리뷰.

**도구와 단계:** 이 분야(Claude Code 플러그인 작성)의 도구는 `claude plugin validate`, `claude plugin eval`(무플러그인 기준선 `--ablation with-without`), bash 스크립트와 그 시나리오 테스트(`scripts/test-*.sh`), `scripts/check-repo-rules.sh`. 설치할 것은 없다.

**순서와 바꿀 파일**

1. 검증 수단 먼저: 바꾸기 전 플러그인 사본(`.claude/.local/evals/018/before/`)으로 남길 eval 11개를 `--ablation with-without --runs 5`로 돌린다(AC #14 의 "전"과 "기준선").
2. 지우기(AC #1·#2·#3): `i18n/`, `docs/backlog/_proposals.md`, eval 16개 사례. eval 안내 README 셋을 하나로 합친다. CLAUDE.md 의 번역본 규칙을 README 두 개 규칙으로 바꾼다.
3. 스크립트·훅·검사(AC #1·#11·#12·#13, 하위 에이전트에 맡김):
   - `scripts/check-repo-rules.sh`와 테스트: 번역본 검사를 빼고, SKILL.md 20,000 B·절차 파일 상한·없는 스킬·명령 이름 검사를 더한다.
   - `plugins/workflow/skills/start/scripts/branch-state.sh`와 테스트: 1단계의 브랜치 상태를 한 단어로 찍는다.
   - `plugins/workflow/hooks/log-read.sh`, `hooks.json`과 테스트: 플러그인 스킬 파일 Read 와 `workflow:` 스킬 호출을 `~/.claude/workflow-usage.tsv`에 한 줄씩 남긴다.
4. 절차·스킬·설정(AC #4~#10, 직접):
   - `start/references/procedure.md`: 1단계 상태표를 스크립트 결과로, 2·7단계 스택 점검을 `stack:` 줄로, 5단계의 커밋마다 deslop 을 빼고, 6단계 AC 판정 에이전트를 9단계 판정에 합치고 강도 값을 붙이고, 10단계에 읽기만 한 통과 개수, 이어 가기 규칙, `--here` 빼기, 역할 이름.
   - `start/SKILL.md`: 색인의 deslop·unslop·스택 점검 줄, 모델 절.
   - `start/references/settings.md`, `kit-setup`: 역할 둘(`judgment`, `mechanical`).
   - `backlog/SKILL.md`, `backlog/references/survey.md`: 하위 세션과 `--here`를 빼고 역할 이름.
   - `no-comments`, `frontend-evaluator`: 역할 이름과 강도 값.
   - `kit-help`: 스킬 표를 빼고 README 와 색인을 읽어 답한다.
   - `plugin.json`, `marketplace.json`, README 두 개: 설명 500자 이하, 바뀐 동작.
   - `.claude/workflow.json`: 새 형식.
5. 마무리: 바꾼 뒤 사본으로 같은 eval 을 다시 돌려 비교(AC #14), 절차 파일 상한을 마친 크기로 고정, 검증 명령, 판정, 리뷰.

**성공 기준(AC 마다 확인 방법)**

- #1·#2·#3: `git ls-files i18n docs/backlog/_proposals.md`가 비어 있음, `git grep -n i18n -- . ':!docs'`가 비어 있음, `ls plugins/workflow/evals`.
- #4~#10, #15: 해당 파일의 grep 과 판정 에이전트.
- #11·#12·#13: 시나리오 테스트 출력, `bash scripts/check-repo-rules.sh`.
- #14: eval JSON 요약(평균 ± 표준편차)과 012 판정 규칙.
- 스택 점검의 "플랜에 넣을 것": 없음(`stack: 없음`).

## Implementation Notes

### Baseline

- `claude plugin validate . && bash scripts/check-repo-rules.sh`: 통과(2026-11-30, main 57b21e7).
- 스택 점검: `workflow:frontend-start-check`, `workflow:server-start-check` 모두 해당 없음(CLAUDE.md `stack: 없음`).

### AC 판정

- #1 통과 — 실행으로 확인 — `git ls-files i18n` 0줄, `git grep -n -i i18n -- . ':!docs'` 0줄, `README.en.md` 있음
- #2 통과 — 실행으로 확인 — 기준 폴더에서 `ls docs/backlog/_proposals.md` → No such file, 워크트리에도 없음
- #3 통과 — 실행으로 확인 — `ls -d plugins/workflow/evals/*/` 11개, 안내 README 는 `README.md` 하나(처음 확인)
- #3 다시 통과 — 실행으로 확인 — 사용자 요청으로 넷을 더 지운 뒤 `ls -d plugins/workflow/evals/*/` 7개(create-many, real-birthday, real-line, real-sky, real-todak-002, start-plan-real, survey-outside), 파일 78개, 안내 README 하나
- #14 통과 — 실행으로 확인 — `survey-outside` 5회씩(sonnet 채점): 바꾸기 전 0.85 ± 0.137, 바꾼 뒤 0.90 ± 0.224. 차이 0.05 가 두 표준오차 합(0.061 + 0.100 = 0.161)보다 작아 012 규칙으로 "같음"이다. 참고로 플러그인 없는 기준선은 0.25 ± 0.177. 돌리지 않은 열 사례와 이유는 `### 정한 것`의 eval 줄
- 나머지 AC 는 리뷰 뒤 판정 에이전트가 함께 판정했다(이 항목이 만든 새 9단계). 아래는 판정 에이전트의 판정이다
- #4 통과 — 읽기만 함 — `docs/` 밖 `git grep -- '--here'` 0줄, backlog/SKILL.md:18, README.md:92, README.en.md:94. eval 은 돌리지 않음
- #5 통과 — 실행으로 확인 — settings.md:17-18·27-28, kit-setup/SKILL.md:3·33, `.claude/workflow.json` 두 키. merge 절 diff 없음
- #6 통과 — 읽기만 함 — procedure.md:121·126, start/SKILL.md:105
- #7 통과 — 읽기만 함 — procedure.md:129-133, :172, :177, :187
- #8 통과 — 읽기만 함 — procedure.md:130-131, :175, :177, :187, :200, README.md:98
- #9 통과 — 읽기만 함 — procedure.md:67, :139, start/SKILL.md:95
- #10 통과 — 실행으로 확인 — 설명 379자(두 매니페스트 같음), README 표 칸 72·136자, kit-help 표는 증상 표 12줄뿐(main 36), kit-help/SKILL.md:17-21, start/SKILL.md:107
- #11 통과 — 테스트로 확인 — `test-branch-state.sh` 31개, 검증 명령에서 돈다. procedure.md:35-46 은 상태 → 할 일 표
- #12 통과 — 테스트로 확인 — hooks.json PostToolUse(Read|Skill, async), `test-log-read.sh` 29개. 실제 세션에서 훅이 도는 것은 보지 못함
- #13 실패 — 없는 명령 검사가 백틱 꼴만 잡아 평문·코드 블록의 `/task 001`, `/lead로`가 지나간다(check-repo-rules.sh:103, :126)
- #15 통과 — 읽기만 함(version 은 실행으로 확인: 0.20.0 → 0.21.0) — README 두 개 diff 가 같은 내용, kit-help/SKILL.md:31·44-46
- 통과 10개 가운데 읽기만 함 6개(#4·6·7·8·9·15), 실행 2개(#5·10), 테스트 2개(#11·12)
- #13 을 고쳤다(아래 `### 1차 리뷰에서 고친 것`). 새 절차대로 고친 것을 리뷰하고 다시 판정받는다
- #13 재판정 통과 — 실행으로 확인 — 재판정 에이전트가 `check-repo-rules.sh`의 perl 식과 스크립트 전체를 가짜 저장소에 돌렸다. 놓친다던 꼴(백틱·평문·코드 블록·`/lead로`·굵게·기울임·취소선·`/task.`·이어 쓴 명령)을 모두 잡고, 잘못 잡던 꼴(`/workflow:start`, `통과/fail`, `cmd /c`, `@/`, glob, 닫는 태그, 경로, URL)은 통과. 시나리오 57개(`test-check-repo-rules.sh:232-249`). 남은 빈틈은 밑줄 기울임 `_/task_` 하나(⚪)
- 최종: AC 15개 모두 통과. 강도는 실행으로 확인 7(#1·2·3·5·10·13·14), 테스트로 확인 2(#11·12), 읽기만 함 6(#4·6·7·8·9·15)

### 7단계(리뷰 준비)

- 스택 마무리 점검: `stack: 없음`이라 부르지 않는다(새 2·7단계 규칙).
- `base-tests.sh main 'bash {}'`: `scripts/test-branch-state.sh`, `scripts/test-check-repo-rules.sh`, `scripts/test-log-read.sh` 셋 모두 "기준에서 실패". 이번 변경 없이는 통과하지 않으니 테스트가 변경을 증명한다.

### 1차 리뷰에서 고친 것

리뷰: `code-review`(14건), `security-review`(취약점 없음, 확인 못 한 것 2건). 판정 에이전트가 합친 뒤 15건: 🔴 2, 🟡 3, ⚪ 9, 기존 문제 1. 완전히 틀린 지적은 없었다.

- 🔴 `create-many/fixture.sh`가 지운 `create-few/fixture.sh`를 불렀다 → 그 본문을 옮겼다
- 🔴 없는 명령 검사가 백틱 꼴만 잡았다(AC #13) → 평문·코드 블록·조사가 붙은 `/이름`도 잡는다. 닫는 태그, glob, 경로, URL, 한글 경로 조각은 거른다. 시나리오 셋 추가, 54개 통과
- 🟡 사용 기록 훅이 `..`를 접지 않아 같은 원칙이 다른 경로로 세어지고 skills 밖 파일도 남았다 → 경로의 `.`·`..`를 접는다. 시나리오 둘 추가
- 🟡 `branch-state.sh`가 HEAD 가 분리된 워크트리를 `fresh`로 봐 4단계 `git branch -m`이 실패했다 → 브랜치 이름이 있을 때만 `fresh`. 시나리오 추가(고치기 전 실패 확인), 32개 통과
- 🟡 9단계 판정 지시문에서 "중복을 합치고"가 빠졌다 → 되살렸다
- ⚪ 셋도 고쳤다. 한 줄씩이고 방금 쓴 규칙과 어긋나거나 오류를 낼 수 있어서다: eval README 실행 예시를 CLAUDE.md `## eval`대로(`--tag`, `--runs 3`, `--max-cost-usd`), 훅이 끝날 때 남은 입력을 비운다(큰 Read 결과에서 쓰는 쪽이 SIGPIPE 141 로 끝나던 것, 시나리오 추가, 고치기 전 실패 확인), opening-a-pr 의 "절차 5·6단계" 문구
- ⚪ 나머지 여섯은 고치지 않았다: 훅 입력 키 순서·`}`에 기댐, 서브모듈 저장소 이름, 이어 가기에서 AC 실패 뒤 `### 리뷰` 순서, 항목 없는 `w/<x>`의 이름, deslop 스킬 "언제" 문구(가져온 원문이고 어긋나지 않음, 지적의 이 부분은 틀림)
- 사람이 정할 것 둘(마지막 메시지): 사용 기록을 끌 방법(저장소·브랜치 이름이 홈에 쌓임), 옛 역할 키를 읽지 않아 "아끼기"를 골랐던 사용자가 알림 없이 opus xhigh 로 도는 것
- 기존 문제(나중 후보): 기준 폴더 안 `.claude/worktrees/`가 무시 목록에 없으면 기준 폴더에서 부른 `/start`가 늘 `dirty`. 이 저장소는 `.git/info/exclude`에 있어 걸리지 않는다. 판정 에이전트는 `scripts/test-make-worktree.sh`가 이 환경에서 2개 실패한다고도 했다(이 브랜치는 건드리지 않았고 검증 명령에 걸리지 않는다)
- 절차 파일 상한 `PROCEDURE_MAX_BYTES`를 마친 크기 38505 로 맞췄다(main 38228 보다 277 B 크다. 상태표를 스크립트로 옮긴 만큼 판정 합치기·강도 값·stack 규칙 글이 늘었다)

### 2차 리뷰에서 고친 것

AC #13 이 실패해 고친 커밋(`9be2922..5427ef1`)만 `code-review`로 다시 봤다. 8건 가운데 7건은 확인됐고 1건은 확인 못 함.

- 없는 명령 검사(1~4번): 정규식을 고칠수록 놓치는 꼴과 잘못 잡는 꼴이 번갈아 나왔다. 굵게·기울임·취소선·문장 끝 마침표를 놓쳤고, 이어 쓴 두 명령 중 둘째를 놓쳤다. `/workflow:start`는 거꾸로 잘못 잡았다. 그래서 grep 대신 perl 한 줄로 뽑는다. 앞뒤 글자를 매치에 넣지 않고 앞뒤만 본다(lookbehind/lookahead). 앞은 줄 처음·공백·여는 기호만, 뒤는 경로·확장자·플러그인 접두어가 아닐 때만 잡는다. 시나리오 셋 추가, 57개 통과 — 정규식 갈래를 더 붙이기보다 뽑는 방법을 바꿨다(`principle-attack-the-premise`) — perl 이 없는 기계에서는 검사가 돌지 않는다. Git for Windows 와 macOS 에는 들어 있다, 낮음
- 5번: 항목의 "`### 리뷰`" 참조를 실제 제목으로 고쳤다. 재리뷰가 남은 동안 `### 리뷰`로 시작하는 제목을 쓰지 않는다(이어 가기 규칙과 부딪히지 않게)
- 6번: `branch-state.sh` 머리 주석의 `fresh` 정의를 코드에 맞췄다
- 7번: "조사가 붙은" 시나리오가 파일·줄까지 본다
- 8번(확인 못 함): 훅이 남은 입력을 EOF 까지 비우는 동안 Claude Code 가 stdin 을 닫지 않으면 프로세스가 남는다는 지적. 고치지 않았다 — 공식 hooks 문서의 예시 훅이 `jq`로 입력을 EOF 까지 읽으니 Claude Code 는 입력을 쓰고 닫는다고 본다(추론) — 틀리면 Read 마다 async 프로세스가 남는다. 실제 세션에서 다음 항목 때 확인한다, 낮음

### 리뷰

리뷰는 끝났다. 1차(`code-review` 14건, `security-review` 취약점 없음)와 2차(고친 커밋만 `code-review` 8건)에서 고친 것은 위 두 절에 있다. 재판정(`9be2922..e064974`): 고친 지적 9건 모두 고쳐짐(실행 4, 테스트 1, 읽기 4), AC #13 통과, 새 버그 없음.

- 남은 ⚪: 밑줄 기울임 `_/task_`를 놓친다. perl 이 없는 기계에서는 없는 명령 검사가 말없이 건너뛴다. 훅 입력 키 순서·`}`, 서브모듈 저장소 이름, 이어 가기에서 AC 실패 뒤 `### 리뷰` 순서, 항목 없는 `w/<x>`의 이름. 고치지 않고 개수만 적는다
- 사람이 정할 것: 사용 기록을 끄는 방법. 판정이 사람이 정할 것으로 올린 다른 하나(옛 역할 키)는 이 기계의 다섯 프로젝트와 사용자 폴더 어디에도 `workflow.json`이 없어 닿는 설정이 없다. 그래서 알림으로만 둔다
- 기존 문제(나중 후보): 기준 폴더 안 `.claude/worktrees/`가 무시 목록에 없으면 `/start`가 `dirty`로 멈춘다. `scripts/test-make-worktree.sh`가 이 환경에서 2개 실패한다(이 브랜치는 건드리지 않았다)
- `### 리뷰 준비` 제목을 `### 7단계(리뷰 준비)`로 바꿨다. 이어 가기가 찾는 `### 리뷰`와 헷갈리지 않게 했다

### 사용자가 정한 것

- 번역본 `i18n/`은 모두 지우고 `README.en.md`는 남긴다(2026-11-30).
- `/backlog`도 하위 세션을 쓰지 않는다(2026-11-30, "우리 하위세션 안 쓰기로 하지 않았나?").
- eval 은 정말 필요한 것만 남긴다. 원칙·플레이북·가져온 스킬은 측정 뒤 따로 정한다. 한 항목으로 한다.
- eval 은 이번 변경이 닿는 사례만 돌린다(2026-11-30, "필요한 것만 해야지. 왜 이렇게 비효율적으로 하지"). 남긴 11개 전부를 플러그인 있음·없음으로 5회씩 돌리던 것을 멈추고 AC #14 를 좁혔다.
- eval 규칙을 CLAUDE.md 에 적는다. 적기 전에 서베이한다. 정말 필요한 eval 만 만들고 관리한다(2026-11-30, "CLAUDE.md 에 적어놔… 지금 왜 200개나 있는거야 다 필요한거야?", "CLAUDE.md 에 작성하기전에 서베이부터 해바"). 서베이는 `research_notes/2026-11-30-workflow-다이어트-진단/eval-운영.md`. 그 규칙으로 사례를 11개에서 7개(파일 206개에서 78개)로 더 줄이고 AC #3 의 수를 고쳤다.

### 정한 것

- 플레이북은 `figure-it-out` — 맞는 플레이북이 없고 갈래가 여럿이다(`figure-it-out` 스킬) — 단계를 잘못 나누면 다시 짠다, 낮음
- eval 전후 실행은 착수 전에 묻지 않는다 — AC #14 를 사용자가 승인했고 백그라운드라 다른 일을 막지 않는다(`principle-never-block-on-the-human`) — 몇 시간 걸린다, 낮음
- 검증 스킬(`create-verification-skill`)은 묻지 않는다 — 이 저장소에는 몰아 볼 앱이 없고 실행 확인 수단은 `claude plugin eval`과 스크립트 테스트다 — 없음
- 모델 역할 키는 `judgment`(구현·리뷰·판정, opus·xhigh)와 `mechanical`(기계적 수정·탐색, opus·high). 옛 키는 읽지 않는다 — 옛 기본값이 이 둘과 같아 결과가 같다(`principle-laziness-protocol`) — 옛 키에 다른 모델을 적어 둔 사용자는 `/kit-setup`을 다시 돌려야 한다, 낮음
- 사용 기록은 `~/.claude/workflow-usage.tsv`에 둔다 — 저장소에 커밋되지 않고, 여러 프로젝트를 한 파일로 모아 다이어트 판단에 쓸 수 있다 — 위치를 바꾸면 환경 변수 하나, 낮음
- 브랜치 상태 판정 스크립트는 `branch-state.sh <기준> <이름>`이 한 단어를 찍게 한다 — 상태표를 테스트로 고정한다(`principle-build-the-lever`) — 빠진 상태는 "other"로 떨어져 묻게 되니 지금보다 나빠지지 않는다
- eval 을 PowerShell 에서 돌릴 때 `C:\Program Files\Git\bin`을 PATH 앞에 둔다 — 첫 실행에서 scaffold 가 "bash 없음"으로 모두 실패했다 — 없음
- `docs/backlog/_proposals.md`는 추적되지 않는 로컬 파일(.gitignore)이라 기준 폴더에서 지우고 그 무시 줄도 지웠다 — AC #2. 그 파일을 쓰던 scout 는 006 에서 지웠다 — git 으로 되돌릴 수 없다. 남은 아이디어 한 줄은 근거 보고서에 있다, 낮음
- eval 프롬프트 셋(`create-few`, `create-many`, `survey-outside`)에서 `--here`를 뺐다 — 인자가 없어졌다 — 전후 비교에서 프롬프트 글이 조금 다르다, 낮음
- `stack:` 줄과 점검은 스킬 이름 앞부분(`frontend`, `server`)으로 맞춘다 — `kit-setup`과 점검 스킬이 이미 쓰는 값이다 — 이름 규칙을 어긴 다른 플러그인 점검은 줄이 있을 때 빠진다, 낮음
- AC 판정 기록은 `Implementation Notes`의 `### AC 판정`에 둔다. AC 줄 글은 바꾸지 않는다 — AC 는 사용자가 승인한 계약이다 — 없음
- `frontend-evaluator`는 고치지 않았다 — 그 통과는 화면에서 본 것이라 늘 "실행으로 확인"이고, 절차 6단계가 그렇게 적는다(`principle-laziness-protocol`) — 없음
- `kit-help`는 README 를 마켓플레이스 사본(`~/.claude/plugins/marketplaces/j-dev-kit/README.md`)에서 읽고, 없으면 공개본을 읽는다 — 플러그인 캐시에는 README 가 없다 — 경로가 바뀌면 공개본으로 떨어진다, 낮음
- 스크립트 셋(검사, `branch-state.sh`, `log-read.sh`)과 테스트는 하위 에이전트에 맡겼고 diff 를 직접 읽었다. 테스트 51·31·29 개 모두 통과를 다시 돌려 확인했다 — 범위가 파일로 나뉘어 함께 돌릴 수 있었다(`principle-separate-before-serializing-shared-state`) — 없음
- `branch-state.sh`는 `base`를 `fresh`보다 먼저 본다(에이전트가 고름) — 워크트리에 기준 브랜치가 체크아웃돼 있으면 `fresh` 조건에도 맞아 4단계가 기준 브랜치 이름을 바꿔 버린다. 테스트가 이 경우를 고정한다 — 없음
- 사용 기록 훅은 `async: true`로 돌린다 — 동기로 두면 Read 마다 약 150 ms(빈 bash 훅만으로 143 ms)를 기다린다. 공식 hooks 문서: async 는 결과를 막지 않고 백그라운드로 돌고 timeout 은 걸리지 않는다 — 스크립트가 멈추면 프로세스가 남는다. 스크립트는 입력을 끝까지 읽고 끝나 위험은 낮다
- 사용자가 직접 친 슬래시 명령(`/start` 등)은 기록되지 않는다 — Skill 도구도 Read 도 거치지 않는다. 원칙·플레이북은 Read 로 읽혀 남는다. U1 판단에 필요한 것은 원칙·플레이북이다 — 진입 스킬 사용 횟수는 따로 재야 한다, 낮음
- Skill 훅 입력의 이름 필드를 `tool_input.skill`로 본다 — 공식 문서에 Skill 입력 형식이 없고, Skill 도구 스키마(`skill`, `args`)에서 추론했다 — 틀리면 `workflow:` 스킬 호출만 기록에서 빠진다, 낮음
- README 두 개와 `kit-help`의 옛 이름 문제 해결 줄(`/task`, superpowers, 옛 플러그인 이름)을 줄이고 "안 불린다" 줄을 더했다 — 다섯 프로젝트 모두 새 판이고, 옛 명령 이름은 #13 의 죽은 참조 검사에 걸린다. 11-30 에 실제로 겪은 로드 실패다 — 옛 판을 쓰는 사람이 있으면 안내가 줄어든다, 낮음
- 앞 줄 바로잡기: `log-read.sh`는 입력을 끝까지 읽지 않고 `tool_input`이 닫힐 때까지만 읽는다(comment-sicko 가 짚음). 그 뒤 읽기를 멈추고 바로 끝나니 async 로 남는 프로세스 위험이 낮다는 판단은 그대로다
- 이 실행의 5~9단계는 이 항목이 만든 새 절차를 따랐다: 커밋마다 deslop 을 하지 않았고, AC 판정은 9단계 판정에 합친다. 실행 중인 판(0.20.0) 절차와 다르다 — 새 절차를 처음 써 보는 실행이고, 6단계 정리가 브랜치 전체를 다시 보니 결과물은 같다 — 새 9단계에 빈틈이 있으면 이 항목의 판정에서 드러난다, 낮음
- eval(AC #14): 남긴 11개 전부를 플러그인 있음·없음 5회씩 돌리던 것은 51분 만에 멈췄다(결과 없음). 이번 변경이 닿는 것은 `survey-outside`뿐이라 그것만 쓴다. 나머지 열 사례가 닿지 않는 이유: `trigger-real`은 `start`·`backlog` description 을 재는데 바꾸지 않았다. `real-*`·`supabase-seeded`·`api-seeded`는 리뷰어 에이전트를 재는데 바꾸지 않았다. `start-plan-real`은 프롬프트가 1~2단계를 건너뛰고 3단계(계획)를 재는데 3단계는 바꾸지 않았다. `create-few`·`create-many`는 `backlog` 1단계 질문을 재는데 그 절은 그대로이고, 지운 하위 세션 갈래는 옛 프롬프트도 `--here`로 건너뛰던 길이다 — 계획 때 영향 범위를 따지지 않고 "전부 세 판"으로 잡은 것이 낭비였다 — 없음
- eval README 에 "이번 변경이 닿는 사례만 돌린다. 기준선은 덜어낼지 정할 때만" 줄을 더했다 — 같은 낭비를 글이 아닌 첫 단계에서 막는다(`principle-encode-lessons-in-structure`) — 없음
- 정리(6단계): deslop 은 고칠 것이 없었다(스크립트 머리 주석은 이웃 스크립트와 같은 관례). no-comments: comment-sicko 가 주석 46개를 지우고 MUST KILL 10개를 붙였다. 9개를 받아들여 고쳤다(`log-read.sh`의 이름 넷과 `nocasematch`를 경로 비교에만 걸기, 검사의 `known_cmds`를 `outside_cmds`·`path_words`로 나누고 이름을 정규식으로 꺼내기, 테스트 도우미 이름 셋). `plugin_md` 하나는 받아들이지 않았다: 그 목록을 쓰는 두 곳이 모두 `[ -f ]`로 거른다. 고치다 테스트 도우미의 이름을 잘못 바꿔 6개가 깨졌고 바로 고쳤다. 테스트 29·31·51 개 통과

## Final Summary

### 머지

- 로컬 머지 후 main 푸시(2026-11-30, 사용자 "머지하고 푸시")

### 바뀐 것

- 지운 것: `i18n/`(78개 파일), eval 사례 27개 중 20개(파일 392 → 78), 로컬 `_proposals.md`와 그 무시 줄, `/backlog` 하위 세션과 `--here`, 커밋마다 하던 deslop, 6단계 AC 판정 에이전트(9단계 판정에 합침), 모델 역할 6개 → 2개(`judgment`, `mechanical`), 플러그인 설명 3,906자 → 379자, `kit-help`의 스킬 표
- 더한 것: `branch-state.sh`(1단계 상태 판정, 테스트 32개), 사용 기록 훅 `log-read.sh`(비동기 PostToolUse, `~/.claude/workflow-usage.tsv`, 테스트 33개), `check-repo-rules.sh`의 SKILL.md 20,000 B·절차 상한 38,505 B·없는 이름 검사(perl, 테스트 57개), 판정 강도 값, 스택 점검은 `stack:` 줄대로, CLAUDE.md `## eval`
- `/start`마다 싣는 글(`stack: 없음` 저장소, SKILL.md + 절차 + 스택 점검 SKILL.md): 40,275자 → 28,955자(−28%). 진단 보고서의 "42,979 → 28,775"는 references 2,704자를 "전"에 넣어 부풀렸고, 절차는 180자 늘었다. 실제 실행으로는 아직 보지 못했다(이 실행은 0.20.0)
- workflow 0.21.0. 파일 421개, +834 / −7,543

### 리뷰에서 고친 것

- 1차: 🔴 create-many fixture 가 지운 파일을 부름, 🔴 없는 명령 검사가 백틱만 잡음(AC #13 실패), 🟡 훅의 `..` 경로, 🟡 분리된 HEAD 가 fresh, 🟡 판정 지시문의 "중복을 합치고" 빠짐. ⚪ 셋(eval 예시, 훅 SIGPIPE, opening-a-pr 문구)
- 2차(고친 커밋만): 없는 명령 검사를 perl 로 바꿔 굵게·마침표·이어 쓴 명령을 잡고 `/workflow:start`·경로를 거름, 머리 주석·제목 참조·시나리오 기대 문구

### 미룬 것

- 없음(새 항목 없음)

### 그대로 둔 지적과 이유

- ⚪ 6건(밑줄 기울임 `_/task_`, perl 없을 때 말없이 건너뜀, 훅 입력 키 순서·`}`, 서브모듈 저장소 이름, AC 실패 뒤 `### 리뷰` 순서, 항목 없는 `w/<x>` 이름): 사소함
- 사용 기록을 끄는 스위치: 사람이 정할 것으로 올렸고 답이 없어 두었다(`WORKFLOW_USAGE_LOG=/dev/null`로 버릴 수 있다)
- 옛 역할 키를 읽지 않음: 이 기계 어디에도 `workflow.json`이 없어 닿는 설정이 없다
- 기존 문제: `test-make-worktree.sh`가 이 기계에서 2개 실패, 기준 폴더 안 `.claude/worktrees/`가 무시되지 않으면 `dirty`(11-27 에 일부러 뺀 동작이라 후보로 올리지 않음)
- 확인 못 함: 훅이 남은 입력을 비우는 동안 Claude Code 가 stdin 을 닫는지

### 사용자가 바로잡은 것

- U3: "우리 하위세션 안 쓰기로 하지 않았나?" — `/backlog`의 하위 세션도 뺐다
- `README.en.md`는 남긴다
- "start 가 왜 안 불러와지는지를 먼저 파악해야지" — 설치된 플러그인이 0.16.0 에 멈춰 superpowers 의존으로 로드에 실패하던 것을 찾아 다섯 프로젝트를 0.20.0 으로 올렸다
- "/workflow:start 잘만 반영됐고만" — 업데이트가 이 세션에도 바로 반영됐다(재시작이 필요하다고 잘못 말함)
- eval 비용: "필요한 것만 해야지" — 51분 돌던 전체 eval 을 멈추고 변경이 닿는 사례만으로 AC #14 를 좁혔다
- "CLAUDE.md 에 적어놔… 다 필요한거야?", "작성하기전에 서베이부터" — 서베이 뒤 `## eval` 규칙을 쓰고 eval 을 11개에서 7개로 더 줄였다
- "서베이 결과가 어땠고, 왜 이런 결정을 했는지도 알려줘야지", "한국어로 해" — 보고 방식
