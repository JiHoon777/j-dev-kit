---
id: '020'
title: /start 가 매번 싣는 글의 중복을 걷고 018 이 남긴 고장을 고친다
status: Done
labels: [chore]
priority: medium
dependencies: ['018']
created_date: 2026-11-30
updated_date: 2026-12-01
---

## Description

018 뒤에 다시 한 workflow 리뷰 서베이에서 나온 후보 A 와 B 를 한 항목으로 묶었다. 둘 다 018 이 남긴 몫이다.

- 보고서: `docs/backlog/references/2026-11-30-workflow-리뷰.md`
- 조사 노트: `docs/backlog/references/research_notes/2026-11-30-workflow-리뷰/`

기준은 018 이 정한 "없어도 의도대로 동작하는 규칙은 두지 않는다"다.

### A: 매번 싣는 글의 중복

- `/start`가 매번 싣는 글은 SKILL.md, procedure.md, settings.md, worker.md 넷이다. 여기에 같은 규칙이 여러 곳에 있다(조사 노트 `안쪽.md` 1-1~1-10, 1-17).
- worker.md 의 멈춤 목록에는 머지와 원격 DB 가 없다. 그래서 묻는 기준 1 과 다르다. 리뷰·판정·서베이 에이전트는 worker.md 만 받으니, 그들에게는 이 둘이 멈춤 목록에 없다.
- 이제 닿는 곳이 없는 줄이 둘 있다.
  - worker.md 의 PR 제목·본문 줄: PR 은 12단계에서 메인 세션만 연다.
  - settings.md 의 옛 역할 키 줄.

### B: 018 이 기록만 하고 넘긴 것

2026-11-30 에 이 기계에서 재현했다.

- **perl 이 없을 때:** `check-repo-rules.sh`가 없는 명령 검사를 건너뛰고도 끝 값 0 으로 끝난다.
- **`scripts/test-make-worktree.sh`:** "첫 줄이 워크트리 경로"와 "이름 없이 첫 줄이 기준 폴더"가 실패한다.
  - 원인은 Windows 의 경로 표기 차이로 보인다(추론).
  - 이대로면 `make-worktree.sh`를 고치는 다음 변경이 검증 명령에서 막힌다.
- **훅 stdin:** 사용 기록 훅이 남은 입력을 비우는 동안 stdin 이 닫히는지 확인하지 못했다.
- **019:** 사용 기록 훅을 남길지 지울지 정하는 줄이 없다.

### 남기는 것과 이유

- "하위 세션을 띄우지 않는다"와 "플랜 모드에 들어가지 않는다"는 죽은 글이 아니다. `EnterPlanMode`와 `start_session` 도구가 있어 모델이 스스로 할 수 있는 일이다.
- `auto`/`inherit` 풀이는 `kit-setup`이 받는 값이라 남긴다.
- 규칙을 SKILL.md 에서 빼더라도, 절차를 끝까지 읽게 한 줄은 남긴다. arXiv 2610.04832 는 필요할 때 읽게 하면 이득의 51% 만 남는다고 한다.

### 이번에 빼는 것

- **서베이 후보 C, E:** C 는 판정자가 6단계 자가 체크를 다시 보는 것, E 는 6단계 정리를 내장 `/simplify`와 견주는 것이다. 다시 볼 조건을 `docs/backlog/README.md` 메모에 적었다.
- **서베이 후보 D:** 바로잡음을 검사로 옮기는 것이다. 019 AC #5 가 맡는다.
- **`안쪽.md` 1-11, 1-18.**

## Acceptance Criteria

<!-- AC:BEGIN -->

- [x] #1 `안쪽.md` 1-1~1-10, 1-17 의 규칙마다 메인 세션이 싣는 글(SKILL.md, procedure.md, settings.md)에 한 번만 나온다. 규칙별 `grep -n` 출력이 Implementation Notes 에 있다. worker.md 는 하위 에이전트에 닿는 길이라 셈에서 뺀다
- [x] #2 worker.md 의 멈춤 목록과 SKILL.md 묻는 기준 1 이 같은 일을 담는다. 절차 5단계 "맡길 때"에 그 목록을 다시 적지 않는다
- [x] #3 worker.md 의 PR 제목·본문 줄과 settings.md 의 옛 역할 키 줄이 없다
- [x] #4 "하위 세션을 띄우지 않는다", "플랜 모드에 들어가지 않는다", `auto`/`inherit` 풀이, SKILL.md 의 "절차를 끝까지 읽는다"가 남아 있다
- [x] #5 네 파일의 바이트 합을 전·후로 잰 값이 Implementation Notes 에 있고, 합이 줄었다. `PROCEDURE_MAX_BYTES`가 줄어든 절차 크기로 내려가 있다
- [x] #6 CLAUDE.md `## eval`대로 `/start` 사례만 전·후로 돌렸고, 012 판정 규칙으로 나빠지지 않았다
- [x] #7 perl 이 없는 것처럼 돌리면 `check-repo-rules.sh`가 0 이 아닌 값으로 끝나고 이유를 한 줄 찍는다. 이 시나리오가 `scripts/test-check-repo-rules.sh`에 있고 통과한다
- [ ] #8 `bash scripts/test-make-worktree.sh`가 이 기계(Windows, Git Bash)에서 끝 값 0 으로 끝난다. `make-worktree.sh`가 찍는 첫 줄의 경로 형식은 그대로다 (확인 못 함, 사용자가 받아들임)
- [x] #9 0.21.0 실제 세션에서 사용 기록 훅이 끝난 뒤 `log-read.sh` 프로세스가 남는지 확인했다. 그 방법과 결과가 Implementation Notes 에 있다. 남으면 고쳤다
- [x] #10 019 에 "기록을 다 쓴 뒤 사용 기록 훅을 남길지 지울지와 이유가 적혀 있다"는 AC 가 있다

<!-- AC:END -->

## Definition of Done

<!-- DOD:BEGIN -->

- [x] #1 `claude plugin validate . && bash scripts/check-repo-rules.sh` 통과
- [x] #2 `plugin.json` `version`을 올렸다

<!-- DOD:END -->

## Implementation Plan

**무엇을 하나:** `/start`가 매번 싣는 네 파일에서 같은 규칙의 되풀이(`안쪽.md` 1-1~1-10, 1-17)를 한 곳만 남기고 걷는다. worker.md 멈춤 목록을 묻는 기준 1 과 맞추고, 닿는 곳 없는 줄 둘을 지운다. `check-repo-rules.sh`가 perl 없이 통과하는 것과 `test-make-worktree.sh`의 경로 비교를 고친다. 훅 프로세스를 확인하고 019 에 AC 를 더한다. 빼는 것: 리뷰 후보 C·D·E, 1-11·1-18, 묻는 기준 1 의 내용.

**플레이북:** A 는 `refactoring.md`다. 동작 계약은 start-plan-real eval 의 전 판과 AC #4 의 남길 줄로 고정한다. B 의 스크립트 둘은 `bug-fix.md`다. 실패하는 재현을 고치기 전에 커밋한다.

**도구와 단계:** `claude plugin validate`, `claude plugin eval`(start-plan-real, `--ablation none --runs 3`, 터미널 패널), bash 시나리오 테스트, `grep -n`, `wc -c`. 설치할 것은 없다.

1. 전 판: eval 을 바꾸기 전 사본(`.claude/.local/run-020/before`)으로 돌린다. 네 파일 바이트를 잰다.
2. AC #7: `test-check-repo-rules.sh`에 perl 이 127 로 끝나는 가짜를 PATH 앞에 둔 시나리오를 더하고 실패를 본다. `check-repo-rules.sh`가 perl 의 끝 값을 보고 이유 한 줄과 실패로 끝나게 고친다.
3. AC #8: `test-make-worktree.sh`의 경로 비교 둘을 같은 파일인지 보는 `-ef`로 바꾼다. 고치기 전에, git 을 감싸 `worktree list` 경로를 같은 폴더의 다른 표기(`/private/var` → `/var`)로 바꾸는 재현으로 실패를 본다. `make-worktree.sh`는 건드리지 않는다.
4. AC #1~#5: 아래 표대로 네 파일을 고친다. `PROCEDURE_MAX_BYTES`를 새 절차 크기로 내린다.
5. AC #10: 019 에 AC #6 을 더한다.
6. AC #9: 이 세션(0.21.0)에서 플러그인 `skills/` 파일을 Read 한 뒤 `ps`로 `log-read.sh`가 남았는지 본다.
7. version 0.21.1, 후 판 eval, 검증 명령.

| 규칙(`안쪽.md`) | 남길 곳 | 걷을 곳 |
| --- | --- | --- |
| 1-1 지시문 첫 줄 worker.md | procedure.md:11 | SKILL.md:104 |
| 1-2 "닿는 길은 이것뿐" | procedure.md:122 | SKILL.md:104 |
| 1-3 `stack:` 규칙 | procedure.md:67 | SKILL.md:95 (고유한 "플레이북·figure-it-out 때도 건너뛰지 않는다"만 남김) |
| 1-4 검증 스킬 질문 조건 | procedure.md:86 | SKILL.md:100 |
| 1-5 deslop·no-comments | procedure.md:126 | SKILL.md:105, procedure.md:121 |
| 1-6 설치 규칙 | SKILL.md:52-58 | procedure.md:86, :118 |
| 1-7 돌려 보면 정해지는 갈림길 | SKILL.md:51 | SKILL.md:97, procedure.md:81, :84 |
| 1-8 묻는 기준만 묻는다 = never-block | SKILL.md:41·49 | SKILL.md:160 뒷문장, procedure.md:3 |
| 1-9 CLAUDE.md 우선 | SKILL.md:35 | procedure.md:9 (worker.md:3 은 PR 줄과 함께) |
| 1-10 스킬 본문 읽는 법 | SKILL.md:90 | SKILL.md:125, procedure.md:7 (색인을 가리키기만) |
| 1-17 모델 역할 | settings.md 역할 표 | procedure.md:122, :160, :172, :186, SKILL.md:86 괄호 |

**성공 기준:**
- #1: 규칙별 `grep -n` 출력. #2: worker.md 와 SKILL.md:43 을 나란히, procedure.md 5단계 `grep`. #3·#4: `grep -n`. #5: `wc -c` 전·후, 검사 스크립트 상수.
- #6: eval JSON 두 개의 평균 ± 표준편차와 012 판정 규칙. 실행마다 `error`가 없는지도 본다.
- #7: `bash scripts/test-check-repo-rules.sh`. #8: 이 맥에서 테스트 통과와 표기 차이 재현. Windows 실행은 이 맥에서 할 수 없다.
- #9: `ps` 출력과 사용 기록 줄. #10: `grep -n` 019.
- 스택 점검: `stack: 없음`이라 부르지 않는다.

## Implementation Notes

작업하며 알게 된 것, 계획에서 바뀐 것.

### Baseline

- 2026-12-01, macOS(darwin, bash 5.2). `claude plugin validate . && bash scripts/check-repo-rules.sh` 통과(끝 값 0).
- `bash scripts/test-make-worktree.sh` 끝 값 0, `bash scripts/test-check-repo-rules.sh` 57 개 중 57 개. 이 맥에서는 B 의 두 실패가 재현되지 않는다(항목은 Windows 에서 재현했다).
- 네 파일 바이트(전): SKILL.md 17,114 + procedure.md 38,505 + settings.md 4,615 + worker.md 1,819 = 62,053 B.

### 사용자가 정한 것

- eval 은 이 세션의 워크트리 가드가 낱말 "eval"을 막아 Terminal 패널에서 돌린다(착수 전 질문의 답).
- 작업 브랜치는 강제 푸시해도 된다(머지 뒤 바로잡음, 2026-12-01). 묻는 기준 1 과 worker.md 의 강제 푸시는 기준·배포 브랜치로만 한정한다. 같은 때 "다른 사람에게 가는 메시지"가 중의적이라는 지적으로 "PR·이슈 댓글·메일·채팅처럼 남이 읽는 곳에 글 올리기"로 바꿨다.
- 마지막 메시지의 네 결정을 추천대로 한다("ㅇ ㅇ", 2026-12-01):
  - worker.md 멈춤 목록과 묻는 기준 1 에 "강제 푸시"와 "다른 사람에게 가는 메시지"를 함께 더한다.
  - AC #1 의 1-10: 맡길 때 지시문 안의 경로는 worker.md 처럼 하위 에이전트에 가는 글로 보고 셈에서 뺀다.
  - AC #8: Windows 실행은 확인 못 함으로 남기고 닫는다.
  - 나중 후보(kit-setup 의 옛 키 옮기기, 남은 중복)는 항목으로 만들지 않는다.

### 머지

- 로컬에서 main 에 머지하고 main 을 푸시한다(설정 `merge: local`, 사용자가 "ㅇ ㅇ"으로 받아들임).

### 정한 것

- 플레이북은 A 에 `refactoring.md`, B 의 스크립트 둘에 `bug-fix.md` — 두 갈래지만 작아 `figure-it-out`까지 갈 일이 아니다 — 낮음
- eval 은 판마다 `--ablation none --runs 3 -j 2`로 돌린다 — 2026-12-01 공식 문서(plugin-evals, cli-reference)를 다시 확인했다. 두 판을 한 번에 견주거나 결과를 재사용하는 옵션은 없다. `-j`는 시간만 줄이고 비용은 같다 — 동시 실행이 사용량 한도에 걸리면 그 실행은 0점이라 다시 돌린다, 낮음
- worker.md 멈춤 목록은 기준 1 의 목록을 그대로 옮긴다 — AC #2 가 "같은 일"을 요구한다 — 없음. 처음에는 옛 목록의 "강제 푸시"와 "밖의 사람에게 가는 메시지"를 머리말에 든다고 보고 뺐다. 리뷰에서 둘이 이름으로 빠진 것이 짚혀, 사용자 결정으로 두 목록에 함께 더했다(`### 리뷰`)
- deslop·no-comments 는 6단계 1 의 지시 하나만 남기고, "커밋마다 하지 않는다"는 따로 두지 않는다 — deslop 은 모델 호출이 꺼져 있어 6단계가 부를 때만 읽힌다(SKILL.md 색인 첫 문단의 경로 규칙으로 찾는다) — 5단계에서 커밋마다 정리할 수 있다, 낮음
- SKILL.md 4절에서 "설정 파일은 `/kit-setup`이 쓴다. 없으면 그 파일의 기본값을 쓴다"도 뺐다 — settings.md 3·10줄과 같은 말이고 1-17 과 같은 문단이다(`principle-laziness-protocol`) — 없음
- 맡길 때 지시문의 "파일 안의 `${CLAUDE_SKILL_DIR}`는 그 폴더다"를 뺐다 — 맡은 에이전트가 읽는 두 절(`### 일하는 방식`, `### 원칙`)에 그 변수가 더는 없다. 원칙 절 첫 줄(경로)을 지워서다 — 없음
- 1-10 의 경로는 SKILL.md 색인 첫 문단에 두고, 맡길 때 지시문(procedure.md 5단계)에도 남긴다 — 맡은 에이전트는 SKILL.md 의 두 절만 읽어 색인 첫 문단을 보지 못한다. worker.md 처럼 하위 에이전트에 가는 글이다 — 판정이 중복으로 볼 수 있다, 낮음
- 범위 밖으로 본 중복은 고치지 않았다: 플레이북 고르기(SKILL.md 플레이북 절 첫 문단과 procedure.md 3단계 3), 머지 방식 설정(SKILL.md 2절, settings.md 머지 절, procedure.md 10단계) — AC #1 이 1-1~1-10, 1-17 로 정했다 — 없음
- perl 은 `command -v`가 아니라 실행의 끝 값으로 본다 — 없는 것과 고장 난 것을 함께 잡는다 — 없음
- 경로 비교는 `[ a -ef b ]`(같은 파일)로 한다 — 표기가 달라도 같은 폴더면 참이고 `make-worktree.sh` 출력은 그대로다. Git Bash 에서도 `-ef`가 맞게 도는지는 추론이다 — Windows 에서 다시 실패할 수 있다, 중간
- version 은 0.21.1 — 동작을 바꾸지 않는 정리와 검사 고장 고침이다 — 없음

### 규칙별 grep (AC #1)

세 파일(`SKILL.md`, `references/procedure.md`, `references/settings.md`)에 `grep -noF <문구>`를 돌렸다(`plugins/workflow/skills/start/`에서). 한 줄에 두 번 맞으면 두 번 찍힌다.

```text
== 1-1 "worker.md 를 읽는다"
references/procedure.md:11:worker.md 를 읽는다
== 1-2 "닿는 길은 이것뿐"
references/procedure.md:121:닿는 길은 이것뿐
== 1-3 "stack:"
references/procedure.md:67:stack:
references/procedure.md:67:stack:
references/procedure.md:138:stack:
== 1-4 "검증 스킬: 안 씀"
references/procedure.md:86:검증 스킬: 안 씀
== 1-5 "no-comments"
references/procedure.md:125:no-comments
references/procedure.md:125:no-comments
== 1-5 "커밋마다"
== 1-6 "버전을 고정"
SKILL.md:53:버전을 고정
== 1-6 "설치는 묻지 않는다"
SKILL.md:52:설치는 묻지 않는다
== 1-7 "돌려 보면 정해지는"
SKILL.md:51:돌려 보면 정해지는
== 1-8 "never-block-on-the-human"
SKILL.md:49:never-block-on-the-human
SKILL.md:155:never-block-on-the-human
== 1-8 "묻는 곳은"
== 1-9 "CLAUDE.md 의 규칙이"
SKILL.md:35:CLAUDE.md 의 규칙이
== 1-9 "PR·푸시 규칙"
== 1-10 "/<이름>/SKILL.md"
SKILL.md:90:/<이름>/SKILL.md
references/procedure.md:121:/<이름>/SKILL.md
== 1-17 "judgment"
references/settings.md:17:judgment
references/settings.md:27:judgment
== 1-17 "mechanical"
references/settings.md:18:mechanical
references/settings.md:28:mechanical
```

두 번 이상 나온 것:
- 1-3: procedure.md:138 은 7단계의 "2단계와 같은 `stack:` 규칙으로"라는 가리킴이다. 규칙을 다시 적지 않는다.
- 1-8: SKILL.md:155 는 원칙 색인 줄이다(원칙 이름). 묻는 기준이 그 원칙이라는 설명은 49줄 하나다.
- 1-10: procedure.md:121 은 맡은 에이전트에 넘기는 지시문 안이다(`### 정한 것`의 1-10 줄).
- 1-17: settings.md 의 기본값 JSON(17·18)과 역할 표(27·28)는 한 정의다. 절차와 SKILL.md 에는 역할 이름이 없다.

### 재현과 확인 (AC #2·#3·#4·#5·#7·#8·#9·#10)

- #2: `grep -o` → SKILL.md:43 과 worker.md:11 모두 "머지, 기준 브랜치·배포 브랜치로 푸시(강제 푸시 포함), 삭제, 원격 DB, 배포, PR·이슈 댓글·메일·채팅처럼 남이 읽는 곳에 글 올리기"(머지 뒤 사용자가 바로잡은 판). `grep -nF '원격 DB' references/procedure.md` → 출력 없음.
- #3: `grep -nE 'PR 제목|PR 본문|PR 을 연다면|옛 역할 키' references/worker.md references/settings.md` → 출력 없음.
- #4: `grep -nF` → SKILL.md:14 "끝까지 읽고 그대로 따른다", SKILL.md:18 "하위 세션을 띄우지 않는다", procedure.md:75 "플랜 모드에 들어가지 않는다", settings.md:41 `inherit`, :42 `auto`.
- #5: `wc -c` 전 62,053 B(17,114 + 38,505 + 4,615 + 1,819), 뒤 58,607 B(15,699 + 37,086 + 4,403 + 1,419). 3,446 B 줄었다(리뷰와 사용자 결정으로 가리킴 한 구절과 멈춤 목록 두 일을 더한 뒤). `scripts/check-repo-rules.sh`의 `PROCEDURE_MAX_BYTES=37086`.
- #7: 고치기 전 `bash scripts/test-check-repo-rules.sh` → "틀림: perl 없음 → 실패 (종료 0, 기대 1 …) / perl: command not found / 저장소 규칙 검사 통과", 58 개 중 57 개(커밋 5e03fbf). 고친 뒤 58 개 중 58 개. 항목의 재현(`perl`을 127 로 끝나는 함수로 덮고 `export -f`)으로도 "perl 을 돌리지 못해 글 속 /<이름> 검사를 하지 못했다. perl 을 PATH 에 둔다."와 끝 값 1.
- #8: 이 맥에서는 그대로 통과한다. 같은 종류의 실패를 만들려고 git 을 감싸 `worktree list` 경로를 같은 폴더의 다른 표기(`/private/var/…` → `/var/…`)로 바꿨다. 고치기 전: "실패: 첫 줄이 워크트리 경로", "실패: 이름 없이 첫 줄이 기준 폴더", 끝 값 1(항목이 Windows 에서 본 두 시나리오와 같다). 고친 뒤: 감싼 git 과 그대로 모두 끝 값 0. `make-worktree.sh`는 바꾸지 않았다(`git diff main...HEAD -- plugins/workflow/skills/start/scripts/` 비어 있음). Windows Git Bash 에서는 돌리지 못했다.
- #9: 이 세션이 0.21.0 실제 세션이다(플러그인 루트 `~/.claude/plugins/cache/j-dev-kit/workflow/0.21.0`). 방법: 플러그인 `skills/` 파일을 Read 도구로 읽어 훅을 일으키고, 사용 기록에 줄이 생긴 것을 본 뒤 `ps -axo pid,ppid,etime,command | grep '[l]og-read'`. 결과: 06:39:53 절차 전체(38,505 B, 남은 입력을 비우는 길) 읽기 뒤 몇 분 지나 본 `ps`에 없음. 06:54:32 기록 줄이 생기고 06:54:33 `ps`에 없음. 같은 기계의 다른 저장소 세션(todak) 훅 셋도 남지 않았다. 고칠 것 없음.
- #6: `start-plan-real`(`--ablation none --runs 3`) 0.718 ± 0.118 → 0.795 ± 0.089, 012 규칙으로 같음. 실행 오류 없음. 원시 결과 `.claude/.local/run-020/`.
- #10: 019 AC #6 "기록을 다 쓴 뒤 사용 기록 훅(`hooks/log-read.sh`)을 남길지 지울지와 이유가 적혀 있다"(커밋 14dccf5).

### AC 판정

- #2 통과 — 실행으로 확인 — 위 `grep` 출력. 두 목록이 같은 일곱 일이고 절차에는 그 목록이 없다
- #3 통과 — 실행으로 확인 — `grep` 출력 없음
- #4 통과 — 실행으로 확인 — `grep -nF` 다섯 줄
- #5 통과 — 실행으로 확인 — `wc -c` 62,053 → 58,607 B, `PROCEDURE_MAX_BYTES=37086`
- #6 통과 — 실행으로 확인 — eval 0.718 ± 0.118 → 0.795 ± 0.089, 012 규칙으로 같음
- #7 통과 — 테스트로 확인 — `test-check-repo-rules.sh` 58/58, 고치기 전 57/58
- #9 통과 — 실행으로 확인 — `ps`에 `log-read.sh` 없음, 기록 줄 06:39:53·06:54:32
- #10 통과 — 실행으로 확인 — 019 AC #6
- DoD #1 통과 — 실행으로 확인 — `claude plugin validate . && bash scripts/check-repo-rules.sh` 끝 값 0
- DoD #2 통과 — 실행으로 확인 — `plugin.json` 0.21.0 → 0.21.1
- #1 통과 — 실행으로 확인 — 사용자가 맡길 때 지시문 안의 경로를 worker.md 처럼 셈에서 빼기로 정했다(`### 사용자가 정한 것`). 판정 에이전트: 규칙 11개 중 10개는 한 번씩만 나온다(grep 을 다시 돌려 같은 출력). 1-10 의 경로가 SKILL.md:90 과 맡길 때 지시문(procedure.md:121)에 두 번 나온다. AC 가 셈에서 빼는 것은 worker.md 뿐이라 이것은 사용자가 정했다
- #8 확인 못 함 — 실행으로 확인(뒤 절반만) — 사용자가 받아들이고 닫는다. 뒤 절반(`make-worktree.sh` 그대로)은 실행으로 확인. 앞 절반 "Windows Git Bash 에서 끝 값 0"은 이 맥에서 돌릴 수 없다. 판정도 감싼 git 으로 같은 두 실패(main 판 테스트)와 통과(지금 판)를 다시 재현했다

### 마무리 점검

- deslop: `check-repo-rules.sh`의 루프 안 빈 줄 가드를 뺐다. 빈 perl 결과를 찍지 않게 해 빈 줄이 생기지 않는다(커밋 621c6d7). 동작은 같다(시나리오 58 개 통과).
- no-comments: comment-sicko 가 이 브랜치가 더한 주석 4개 중 3개를 지웠다(검사 머리말의 perl 줄, 가짜 perl 설명, `# 020 에서 더한 것` 배너). 모두 받아들였다. 코드와 이름만으로 뜻이 보인다. `test-make-worktree.sh`의 `-ef` 이유(Windows 의 git 은 `C:/…`로 쓴다)는 바꿀 수 없는 바깥 동작이라 남겼다. 되돌리거나 다시 돌린 것은 없다. 시나리오 58 개 통과.
- 기준 소스에 대고 돌린 테스트(`base-tests.sh main 'bash {}'`): `기준에서 실패: scripts/test-check-repo-rules.sh`(perl 시나리오가 고친 것을 증명한다), `기준에서도 통과: scripts/test-make-worktree.sh`. 뒤의 것은 고친 것이 테스트 자체이고 `make-worktree.sh`는 그대로라 기준 소스에서도 통과한다. 고치기 전 테스트가 다른 표기에서 틀리는 것은 감싼 git 재현(#8 줄)으로 보였다. 규칙대로 🟡 "고친 것을 증명하지 못함"으로 지적 목록에 넣는다.

### 리뷰

- 띄운 것: `code-review`, `security-review`(검사 스크립트의 명령 실행이 바뀌었다). `stack: 없음`이라 스택 리뷰어는 없다. 판정 에이전트 하나가 두 보고서와 7단계의 지적(worker.md "삭제")을 합쳐 판정했다: 🔴 0, 🟡 4, ⚪ 6, 틀림 6, 기존 문제 1.
- 고친 🟡 셋:
  - SKILL.md 색인의 `create-verification-skill` 줄에 "(만들지는 절차 3단계 7 에서 정한다)"를 더했다. 조건을 지운 뒤 색인 줄만 보면 묻지 않고 만들 수 있었다. 조건은 다시 적지 않고 가리키기만 한다(1-3 과 같은 방식).
  - `figure-it-out/SKILL.md` 첫 할 일을 "`## 5. 색인` 첫 문단(본문 경로)과 `### 원칙`을 읽는다"로 바꿨다. `### 원칙` 첫 줄(경로)을 지워 `/figure-it-out`을 직접 부르면 원칙 본문 경로를 잃었다.
  - 이 항목의 eval 줄을 한 줄로 줄였다. CLAUDE.md `## eval`은 결정을 바꾼 숫자만 항목에 둔다.
- 사람이 정할 🟡(멈춤 목록에서 이름으로 빠진 "강제 푸시"와 "밖의 사람에게 가는 메시지"): 마지막 메시지로 넘겼고, 사용자 결정대로 묻는 기준 1(SKILL.md:43)과 worker.md:11 에 함께 더했다. 두 목록은 글자까지 같다. 처음에는 "강제 푸시"를 브랜치 구분 없이 적어 작업 브랜치 강제 푸시까지 묻게 했다. 머지 뒤 사용자가 바로잡아 "기준 브랜치·배포 브랜치로 푸시(강제 푸시 포함)"로 고쳤다. 새 판정 에이전트가 고쳐짐(실행으로 확인)으로 판정했다.
- 고치지 않은 🟡:
  - 7단계의 "기준에서도 통과: test-make-worktree.sh": 고친 것이 테스트 자체라 기준 소스에서도 통과할 수밖에 없다(판정도 같은 의견). 고친 것의 증거는 감싼 git 재현이다.
- ⚪ 6(고치지 않음): "삭제"가 "데이터 삭제"보다 넓다, "커밋마다 하지 않는다"가 없어졌다, perl 실패 안내가 늘 PATH 탓을 한다, README 의 검사 실패 목록에 perl 이 없다, 옛 역할 키 안내를 지웠다(AC #3), 9단계 기계적 수정에 역할 표시가 없다.
- 틀림 6: prototype 가리킴 삭제(AC #1 이 요구), `-ef`가 상대 경로를 통과시킨다, "맡길 때"의 멈춤 목록 삭제(AC #2 가 요구), perl 2-인자 open, 가짜 perl 과 PATH 범위, 지운 안내 줄들.
- 기존 문제 1: `check-repo-rules.sh`의 perl 은 읽지 못한 파일에 "Can't open"만 찍고 0 으로 끝난다. 앞의 `[ -f ]`가 걸러 남는 경우는 읽기 권한 없는 md 뿐이다.
- 고친 뒤 eval 은 다시 돌리지 않았다. SKILL.md 에 더한 것은 가리킴 한 구절과 묻는 기준 1 의 두 일이고, `start-plan-real`의 3단계 계획과 상관없다.

## Final Summary

- 바뀐 것:
  - `/start`가 매번 싣는 네 파일에서 `안쪽.md` 1-1~1-10, 1-17 의 규칙을 한 곳씩만 남겼다. 62,053 B 에서 58,607 B 가 됐고, 절차 상한은 37,086 B 다.
  - worker.md 멈춤 목록을 묻는 기준 1 과 같은 일곱 일로 맞췄고, 절차 5단계의 같은 목록은 뺐다. 닿는 곳 없던 PR 줄과 옛 역할 키 줄은 지웠다.
  - `check-repo-rules.sh`는 perl 을 돌리지 못하면 이유 한 줄을 찍고 실패한다. `test-make-worktree.sh`는 경로를 같은 폴더인지(`-ef`)로 비교한다.
  - 019 에 사용 기록 훅의 처분을 정하는 AC #6 을 더했다. 사용 기록 훅 프로세스는 이 0.21.0 세션에서 남지 않았다.
  - `start-plan-real` eval 은 012 규칙으로 같음이다. version 0.21.1.
- 리뷰에서 고친 것:
  - 검증 스킬 색인 줄이 절차 3단계 7 을 가리킨다.
  - `figure-it-out`이 원칙 본문 경로(색인 첫 문단)를 읽는다.
  - 항목의 eval 줄을 한 줄로 줄였다.
  - 멈춤 목록과 묻는 기준 1 에 "기준·배포 브랜치로의 강제 푸시"와 "PR·이슈 댓글·메일·채팅처럼 남이 읽는 곳에 글 올리기"를 함께 밝혔다(사용자 결정, 머지 뒤 바로잡음).
- 미룬 것: 없음. 나중 후보 둘(kit-setup 의 옛 키 옮기기, 남은 중복: 플레이북 고르기·머지 방식 설명)은 사용자가 항목으로 만들지 않기로 했다.
- 그대로 둔 지적과 이유:
  - ⚪ 6 은 사소해서 고치지 않았다.
  - 기존 문제 1: perl 이 읽지 못한 md 에 0 으로 끝난다. 앞의 `[ -f ]`가 걸러 읽기 권한 없는 파일만 남는다.
  - "기준에서도 통과: test-make-worktree.sh"는 고친 것이 테스트 자체라 피할 수 없다.
  - AC #8 의 Windows 실행은 확인하지 못했고, 사용자가 받아들였다.
- 사용자가 바로잡은 것: "작업 브랜치는 강제 푸시해도 된다" — 머지 뒤, 묻는 기준 1 과 worker.md 의 "강제 푸시"가 브랜치를 가리지 않던 것을 기준·배포 브랜치로 한정하고, 작업 브랜치는 강제 푸시도 묻지 않는다고 밝혔다(0.21.2). "다른 사람에게 가는 메시지는 너무 중의적" — "PR·이슈 댓글·메일·채팅처럼 남이 읽는 곳에 글 올리기"로 바꿨다. eval 은 워크트리 가드가 막아 사용자가 고른 대로 Terminal 패널에서 돌렸다.
