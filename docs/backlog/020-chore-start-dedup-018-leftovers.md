---
id: '020'
title: /start 가 매번 싣는 글의 중복을 걷고 018 이 남긴 고장을 고친다
status: To Do
labels: [chore]
priority: medium
dependencies: ['018']
created_date: 2026-11-30
updated_date: 2026-11-30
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

- [ ] #1 `안쪽.md` 1-1~1-10, 1-17 의 규칙마다 메인 세션이 싣는 글(SKILL.md, procedure.md, settings.md)에 한 번만 나온다. 규칙별 `grep -n` 출력이 Implementation Notes 에 있다. worker.md 는 하위 에이전트에 닿는 길이라 셈에서 뺀다
- [ ] #2 worker.md 의 멈춤 목록과 SKILL.md 묻는 기준 1 이 같은 일을 담는다. 절차 5단계 "맡길 때"에 그 목록을 다시 적지 않는다
- [ ] #3 worker.md 의 PR 제목·본문 줄과 settings.md 의 옛 역할 키 줄이 없다
- [ ] #4 "하위 세션을 띄우지 않는다", "플랜 모드에 들어가지 않는다", `auto`/`inherit` 풀이, SKILL.md 의 "절차를 끝까지 읽는다"가 남아 있다
- [ ] #5 네 파일의 바이트 합을 전·후로 잰 값이 Implementation Notes 에 있고, 합이 줄었다. `PROCEDURE_MAX_BYTES`가 줄어든 절차 크기로 내려가 있다
- [ ] #6 CLAUDE.md `## eval`대로 `/start` 사례만 전·후로 돌렸고, 012 판정 규칙으로 나빠지지 않았다
- [ ] #7 perl 이 없는 것처럼 돌리면 `check-repo-rules.sh`가 0 이 아닌 값으로 끝나고 이유를 한 줄 찍는다. 이 시나리오가 `scripts/test-check-repo-rules.sh`에 있고 통과한다
- [ ] #8 `bash scripts/test-make-worktree.sh`가 이 기계(Windows, Git Bash)에서 끝 값 0 으로 끝난다. `make-worktree.sh`가 찍는 첫 줄의 경로 형식은 그대로다
- [ ] #9 0.21.0 실제 세션에서 사용 기록 훅이 끝난 뒤 `log-read.sh` 프로세스가 남는지 확인했다. 그 방법과 결과가 Implementation Notes 에 있다. 남으면 고쳤다
- [ ] #10 019 에 "기록을 다 쓴 뒤 사용 기록 훅을 남길지 지울지와 이유가 적혀 있다"는 AC 가 있다

<!-- AC:END -->

## Definition of Done

<!-- DOD:BEGIN -->

- [ ] #1 `claude plugin validate . && bash scripts/check-repo-rules.sh` 통과
- [ ] #2 `plugin.json` `version`을 올렸다

<!-- DOD:END -->

## Implementation Plan

만들 때는 비워 둔다. `/start`가 계획을 적는다.

## Implementation Notes

작업하며 알게 된 것, 계획에서 바뀐 것.

## Final Summary

`/start`가 쓴다: 바뀐 것, 리뷰에서 고친 것, 미룬 것, 그대로 둔 지적과 이유, 사용자가 바로잡은 것.
