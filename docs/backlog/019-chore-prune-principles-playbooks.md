---
id: '019'
title: 원칙·플레이북·가져온 스킬을 사용 기록과 기준선으로 정리한다
status: To Do
labels: [chore]
priority: medium
dependencies: ['018']
created_date: 2026-11-30
updated_date: 2026-12-03
---

## Description

018 다이어트 진단의 U1 이다. 원칙 24·플레이북 8·가져온 스킬 16은 016 에서 "가져올 것은 다 가져온다"고 정했다. 들인 뒤로 실제로 읽혔는지는 모른다. 018 에서 둔 사용 기록 훅은 Bash 로 읽은 것을 놓쳐 023 에서 지우고, 세션 기록에서 세는 `scripts/count-reads.sh`로 바꿨다. 017 의 정한 것 줄에 원칙 이름이 2번 나왔지만, 이것은 인용 횟수이지 읽힌 횟수가 아니다. 바깥 근거는 모델이 이미 하는 일을 다시 적은 글은 덜라는 쪽이다(`docs/backlog/references/2026-11-30-workflow-다이어트-진단.html`, 조사 노트 `docs/backlog/references/research_notes/2026-11-30-workflow-다이어트-진단/바깥-근거.md`). 그 스크립트로 실제 읽힌 것을 센 뒤 정리한다.

- 스크립트가 놓치는 경로: glob, `$(…)` 안, 앞 호출에서 정한 변수로 읽은 것과 에이전트 정의(`agents/*.md`)다. 표에 0 이라고 안 쓰인 것은 아니다(`scripts/count-reads.sh` 머리 주석).
- 시작 조건: 023 이 끝난 뒤, 023 의 스크립트로 센 `/start` 항목이 3개 이상일 때 시작한다. 018 의 훅 기록은 Bash 로 읽은 것을 놓쳐 쓰지 않는다(2026-12-02 서베이, `docs/backlog/references/2026-12-02-workflow-다이어트-2.md`). 터미널에서 연 세션의 기록은 `cleanupPeriodDays`(기본 30일)가 지나면 지워지므로, 터미널에서 한 항목은 30일 안에 센다. Desktop 앱 세션의 기록은 남는다(023 리뷰).
- 리뷰 후보 D: 2026-11-30 리뷰 서베이에 바로잡음을 검사로 옮기자는 후보 둘이 있었다. 하나는 지운 개념(`하위 세션`, `--here`)을 잡는 금지어 검사이고, 다른 하나는 작업 범위의 eval 사례를 고르는 스크립트다. 둘 다 바로잡음이 한 번뿐이라 미뤘다. 이 항목에서 두 번째가 나왔는지 본다(`docs/backlog/references/2026-11-30-workflow-리뷰.md`).

이번에 빼는 것: `start`·`backlog` 본체, 스택 점검, 리뷰·판정 에이전트.

## Acceptance Criteria

<!-- AC:BEGIN -->

- [ ] #1 0.21.0 이후 항목 3개 이상의 세션 기록을 `scripts/count-reads.sh`로 센 표(원칙·플레이북·가져온 스킬별 읽힌 횟수)가 Implementation Notes 에 있다. 센 프로젝트와 기간, 스크립트가 놓치는 경로가 함께 적혀 있다
- [ ] #2 기록에 한 번도 나오지 않은 것마다, 직접 부른 적이 있는지 사용자에게 확인한 결과와 함께 지울지 남길지와 이유가 적혀 있다
- [ ] #3 지운 것은 지우기 전과 뒤를 작업 범위의 eval 로 견준 결과가 Implementation Notes 에 있고, 012 판정 규칙으로 나빠지지 않았다. eval 은 CLAUDE.md `## eval`을 따르고, 플러그인 없는 기준선은 필요할 때만 쓴다
- [ ] #4 지운 것이 `start` 색인, README 두 개, `kit-help`, `THIRD_PARTY_NOTICES.md`에서도 빠졌고 `check-repo-rules.sh`가 통과한다
- [ ] #5 사용자가 바로잡은 것이나 리뷰 지적에서 두 번 이상 어겨진 원칙·규칙은 검사·테스트·린트로 옮겨졌거나, 옮기지 못한 이유가 적혀 있다. 리뷰 후보 D 의 둘(지운 개념이 다시 나옴, 범위 밖 eval 실행)은 이 항목을 마칠 때까지 몇 번 나왔는지가 적혀 있다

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
