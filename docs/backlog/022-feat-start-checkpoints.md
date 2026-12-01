---
id: '022'
title: start 에 설정으로 켜는 확인 지점을 둔다
status: In Progress
labels: [feat]
priority: medium
dependencies: []
created_date: 2026-12-01
updated_date: 2026-12-01
---

## Description

`/start`는 착수 전 질문과 마지막 메시지(머지) 말고는 멈추지 않는다. 프로젝트나 작업에 따라 사람이 중간에 한 번 보고 싶을 때가 있다. 계획, 구현 결과, 리뷰 지적, 큰 갈림길이 그런 곳이다. `.claude/workflow.json`에서 켠 지점에서만 멈추게 한다. 켜지 않으면 지금과 똑같이 돈다.

배경:

- 016 에서 계획 승인과 리뷰 지적 질문을 없앴다.
  - 다른 프로젝트에서는 계획 승인을 17번 물었고, 바뀐 것은 0번이다.
  - j-dev-kit 에서는 004·008·010·012 에서 계획 승인 때 AC 가 바뀌었다(`docs/backlog/references/2026-11-26-016-추가-조사.md` 1절).
  - 같은 지점의 쓸모가 프로젝트마다 다르다. 그래서 기본은 끄고 프로젝트마다 켠다.
- 바깥 도구도 같은 쪽으로 간다.
  - 계획 뒤 확인은 거의 모든 도구에 있다.
  - 구현 도중 멈춤은 줄고 있다(superpowers `3bdd66e`, GSD #3309).
  - 작업 흐름의 확인은 지점마다 켜는 불리언이다(GSD `gates.*`, BMAD `plan_checkpoint`).
- 설계안과 출처는 `docs/backlog/references/2026-12-01-start-확인-지점-설계.md`에 있다. 자료 메모는 `docs/backlog/references/research_notes/2026-12-01-start-확인-지점/`에 있다. 버린 선택지와 이유는 설계 문서 3절 "하지 않는 것"에 있다.

가정:

- 설정 모양은 `"checkpoints": ["plan", "review"]` 같은 목록 하나다.
- 묻는 기준 다섯은 그대로 둔다. 사용자가 켠 확인 지점을 여섯째 기준으로 더한다.
- `procedure.md`는 크기 상한(`scripts/check-repo-rules.sh`의 `PROCEDURE_MAX_BYTES`, 37086 B)까지 3 B 남았다(2026-12-01). 늘어나는 만큼 상한을 올리고 이유를 커밋 메시지에 적는다. 검사가 안내하는 방법이다.

이번에 빼는 것: 021 명령 지도 페이지 고치기. 이 항목이 `/start` 흐름을 바꾸지만, 021 은 페이지를 플러그인에 맞추는 일을 빼 두었다.

## Acceptance Criteria

<!-- AC:BEGIN -->

- [ ] #1 설정 파일에 `checkpoints`가 없거나 빈 목록이면 `/start`는 지금과 같은 곳에서만 멈춘다.
- [ ] #2 `/start`는 `checkpoints`에 적은 지점(`plan`, `implement`, `review`, `decisions` 중)에서만 멈춘다. 항목 없이 `/start <할 일>`로 할 때도 같다. 프로젝트 파일(`.claude/workflow.json`)에 키가 있으면 그것을 쓰고, 없으면 사용자 파일(`~/.claude/workflow.json`)을 쓴다. 모르는 이름은 무시하고 첫 메시지에서 알린다.
- [ ] #3 지점마다 멈추는 때는 이렇다. `plan`은 계획을 쓴 뒤 구현 전이고, 항목이 있으면 계획을 항목 파일에 적고 커밋한 뒤다. `implement`는 구현과 검증을 마친 뒤 리뷰 전이다. `review`는 리뷰 지적을 판정한 뒤 고치기 전이고, 고칠 지적이 없으면 멈추지 않는다. `decisions`는 돌려 봐도 정해지지 않고 틀렸을 때 비용이 큰 것을 정하기 직전이다.
- [ ] #4 확인 지점 메시지는 첫 줄에 무엇을 기다리는지 쓰고, 그 지점의 내용과 추천을 보인다. 답은 넷 중에서 받는다: 진행, 고칠 것 말하기, 끝까지(남은 확인 지점 건너뛰기), 여기서 멈춤. 같은 때에 착수 전 질문이나 사람이 정할 지적이 있으면 이 메시지에 합쳐 한 번만 멈춘다.
- [ ] #5 "고칠 것 말하기"로 답하면 반영한 뒤 같은 지점에서 다시 보인다. 답은 항목 파일 `### 사용자가 정한 것`에 남는다. 항목 없이 할 때는 마지막 메시지에 남는다.
- [ ] #6 항목으로 하는 일에서 "여기서 멈춤"을 골랐거나 답하기 전에 세션이 끝났으면, `/start`로 이어 갈 때 답하지 않은 확인 지점부터 다시 보인다. 이미 답한 지점은 다시 묻지 않는다.
- [ ] #7 사용자가 "끝까지 해", "자리 비운다"고 했거나 "끝까지"를 고르면 남은 확인 지점에서 멈추지 않는다. 추천안으로 진행하고, 건너뛴 지점과 고른 안을 마지막 메시지에 모은다. 머지 질문은 그대로 묻는다.
- [x] #8 확인 지점은 메인 세션만 묻는다. 하위 에이전트는 설정과 상관없이 사람에게 묻지 않는다.
- [ ] #9 `/kit-setup`은 한 번에 묻는 질문에 확인 지점을 켤지를 넣어 묻고(추천은 끄기), 고른 것을 설정 파일에 쓴다.
- [x] #10 확인 지점 규칙의 본문(메시지 모양, 답, 건너뛰기, 이어 가기)은 `checkpoints`를 켠 실행만 읽는다. 켜지 않은 실행이 읽는 `SKILL.md`·`procedure.md`에는 지점마다 그 규칙을 따르라는 안내만 늘어난다.

<!-- AC:END -->

## Definition of Done

<!-- DOD:BEGIN -->

- [x] #1 `claude plugin validate . && bash scripts/check-repo-rules.sh` 통과
- [x] #2 `plugin.json` `version`을 올리고, README 두 개와 `marketplace.json` 설명을 맞췄다

<!-- DOD:END -->

## Implementation Plan

**무엇을 하나:** 확인 지점 규칙 본문을 새 파일 `start/references/checkpoints.md` 하나에 두고, `checkpoints`가 비어 있지 않을 때만 읽게 한다. `SKILL.md`·`procedure.md`에는 그 파일을 읽으라는 안내와 지점마다 한 줄만 넣는다. 설정 설명, `kit-setup`, `kit-help`, README 두 개, 버전을 맞춘다. 빼는 것: eval 사례, 021 명령 지도.

**플레이북:** `feature.md`. 모양은 `architect` 스킬로 두 안을 견줬다.

| 안 | 모양 | 고르지 않은/고른 이유 |
| --- | --- | --- |
| A | 규칙을 `procedure.md` 각 단계에 바로 쓴다 | 켜지 않은 실행도 규칙 본문을 읽는다(AC #10 위반). 규칙이 다섯 곳에 흩어져 주인이 여럿이 된다 |
| B (고름) | 규칙 본문은 `checkpoints.md` 하나, 절차에는 지점 이름과 그 파일을 가리키는 한 줄 | 규칙의 주인이 하나다. 끈 실행이 읽는 글은 안내 줄만 는다 |

**처리량 점검**

- 먼저 막는 단계: `checkpoints.md`가 지점 이름, 답, 기록 형식을 정한다. 다른 파일이 이것을 가리키니 먼저 쓴다.
- 독립된 작업 줄기: README 두 개와 `kit-setup`은 서로 겹치지 않지만, 모두 `checkpoints.md`의 낱말을 따라야 한다.
- 함께 쓰는 바뀌는 상태: 없다.
- 가장 작게 나누기: 한 명(이 세션)이 쓴다. 마크다운 몇 줄씩이고, 파일마다 같은 이름과 낱말을 써야 해서 나누면 맞추는 비용이 더 든다.

**도구와 단계:** 이 일은 에이전트 스킬 문서 작성이다. 도구는 `claude plugin validate .`, `scripts/check-repo-rules.sh`(크기 상한, 없는 이름, 설명 일치, 버전), `grep`으로 낱말 확인. 설치할 것 없음.

**바꿀 파일과 순서** (단위마다 검증하고 커밋한다)

1. `start/references/checkpoints.md`(새 파일): 지점 넷의 멈추는 때와 보여 줄 것, 모르는 이름, 메시지와 답 넷, 기록(`### 확인 지점`), 건너뛰기, 이어 가기, 항목 없이 할 때, 맡길 때(`decisions`면 큰 결정은 정하지 말고 돌아오게). `start/references/settings.md`: `checkpoints` 키, 값, 우선순위(프로젝트 키가 있으면 빈 목록도 그것), 기본 없음.
2. `start/SKILL.md`: 2절에 "`checkpoints`가 비어 있지 않으면 `checkpoints.md`를 읽는다", 묻는 기준에 여섯째(켠 확인 지점, `/start`만), "끝까지 해" 줄에 확인 지점. `start/references/procedure.md`: 1단계 이어 가기 맨 위, 3단계 7(착수 전 질문을 plan 메시지에 합침), 4단계 끝(plan), 5단계(decisions), 6단계 끝(implement), 9단계(review), 10단계(건너뛴 지점). `scripts/check-repo-rules.sh`의 `PROCEDURE_MAX_BYTES`를 늘어난 만큼 올린다.
3. `kit-setup/SKILL.md`: 1단계 읽기, 2단계 질문(끄기 추천 / `plan`만 / 골라 켜기), 3단계 값 확인, 6단계 알리기. `kit-help/SKILL.md`: 표에 한 줄.
4. `README.md`·`README.en.md`: 묻는 것, 확인 지점 설정, `/kit-setup`, 파일 목록. `plugin.json` `version` 0.22.1 → 0.23.0, `plugin.json`·`marketplace.json` 플러그인 설명.

**먼저 쓸 테스트:** 없다. 마크다운 절차만 바뀌어 싸고 분명한 테스트 길이 없다. 대신 검증 명령과 `grep` 확인을 쓴다. `check-repo-rules.sh`의 상한 숫자만 바뀌고, 짝 테스트(`scripts/test-check-repo-rules.sh`)는 상한을 스크립트에서 읽으니 검사 7 이 그대로 돌린다.

**성공 기준**

| AC | 확인 |
| --- | --- |
| #1 | `checkpoints.md`를 읽는 조건이 "목록이 비어 있지 않을 때"뿐인지, 절차의 안내 줄이 모두 "켰으면"으로 시작하는지 grep. 판정 에이전트 |
| #2 | `settings.md`의 우선순위·모르는 이름, `checkpoints.md`의 항목 없이 할 때. 판정 에이전트 |
| #3 | 절차의 네 안내 줄 위치(4단계 끝, 5단계, 6단계 끝, 9단계)와 `checkpoints.md`의 표. 판정 에이전트 |
| #4 | `checkpoints.md`의 메시지와 답 절, 3단계 7 의 합치기 줄. 판정 에이전트 |
| #5, #6 | `checkpoints.md`의 기록·이어 가기 절, 절차 1단계 이어 가기 첫 줄. 판정 에이전트 |
| #7 | `SKILL.md` "끝까지 해" 줄, `checkpoints.md` 건너뛰기, 10단계 줄. 판정 에이전트 |
| #8 | `worker.md`가 바뀌지 않음(`git diff --stat`), `checkpoints.md`의 맡길 때 절. 실행으로 확인 + 판정 |
| #9 | `kit-setup` 2·3·6단계. 판정 에이전트 |
| #10 | `git diff main -- SKILL.md procedure.md`에 규칙 본문(답 넷, 기록 형식)이 없고 안내 줄만 있는지. 실행으로 확인 + 판정 |

**정한 것**은 아래 `### 정한 것`에 있다.

## Implementation Notes

### Baseline

- `claude plugin validate . && bash scripts/check-repo-rules.sh` 통과 (2026-12-01, `844fb07`)

### 정한 것

- 규칙 본문을 `checkpoints.md` 한 파일에 두고 켰을 때만 읽는다 — `architect` 스킬로 두 안을 견줌, AC #10, `principle-guard-the-context-window` — 틀리면 지점 안내와 본문 사이를 오가며 읽어야 해서 지점 하나를 놓칠 수 있다. 리뷰가 지점마다 안내 줄을 본다
- 한 명이 쓴다(맡기지 않는다) — `feature.md` 처리량 점검: 같은 낱말을 여러 파일에 맞춰야 한다 — 틀리면 느릴 뿐이다
- `decisions`를 켜고 구현을 맡기면 지시문에 "틀렸을 때 비용이 큰 결정은 정하지 말고 돌아온다"를 넣는다 — AC #8(하위 에이전트는 묻지 않는다)을 지키면서 `decisions`가 맡긴 일에서도 돌게 하려고 — 틀리면 맡긴 에이전트가 자주 돌아와 느려진다
- 버전은 0.23.0(새 기능이라 minor) — 앞선 feat 커밋 `ab318e8`이 0.22.0 으로 올린 선례 — 틀려도 숫자만 다르다
- 플러그인 설명에 "켠 확인 지점"을 짧게 더한다 — 저장소 규칙(README·marketplace 설명 맞추기). 지금 문구 "asking only about irreversible or outward actions and product decisions"가 켰을 때는 틀린다 — 틀려도 설명 한 줄이다
- eval(`start-plan-real`)은 돌리지 않는다 — CLAUDE.md `## eval`: 작업 범위의 사례만. 이 사례의 fixture 에는 `checkpoints`가 없어 `checkpoints.md`를 읽지 않고, 절차에 는 줄은 모두 "켰으면"으로 시작한다 — 틀리면 3단계 7 의 문구 변화가 계획 질문에 주는 영향을 못 잡는다. 마지막 메시지에 올린다

### 정리

- `deslop`: 걷어 낼 것 없음. 바뀐 것은 마크다운과 `check-repo-rules.sh`의 숫자 하나다. 더한 줄의 줄표는 원래 있던 기록 형식(`정한 것 — 이유 — 틀렸을 때 비용`)뿐이다.
- `no-comments`: 건너뜀. 코드 주석을 더하지 않았다.

### AC 판정

- #8 통과 — 실행으로 확인 — `git diff main...HEAD --stat -- .../worker.md` 출력 0줄(바뀌지 않음), `worker.md:11` "사람에게 질문을 보이는 도구를 부르지 않는다", `checkpoints.md:5` "확인 지점은 메인 세션만 지킨다"
- #10 통과 — 실행으로 확인 — `grep -c "고칠 것 말하기\|여기서 멈춤\|: 기다림\`\|건너뜀,"`이 `SKILL.md`·`procedure.md` 모두 0. 두 파일에 더한 줄은 "켰으면"·"비어 있지 않으면"으로 시작하는 안내와 `checkpoints.md`를 가리키는 줄뿐이다(`git diff main...HEAD -U0`)

### 리뷰 준비

- 고친 것을 증명하는 테스트: 확인 못 함. 이 브랜치의 테스트를 찾지 못했다(`base-tests.sh main 'bash {}'` → "바뀐 테스트 없음.", 끝 값 2). 마크다운 절차만 바뀌어 테스트를 쓰지 않았다(계획 "먼저 쓸 테스트").
- `blast-radius`: 안전한 까닭인 사실은 "`checkpoints`가 없으면 더한 안내가 하나도 걸리지 않는다"이다. 더한 줄을 grep 으로 뽑아 모두 "켰으면"·"비어 있지 않으면"·"켜지 않으면"으로 묶인 것을 확인했다(돌려 봤다). grep 이 놓치는 곳:
  - `backlog/SKILL.md:24`는 `start`의 "묻는 기준"을 따른다. 더한 문단은 "`/start`는"으로 시작해 `backlog`에는 걸리지 않는다(줄을 짚었다).
  - `pick-port.sh:64`는 `### 포트` 절만 읽고 다른 `###`에서 멈춘다. 새 `### 확인 지점` 절과 섞이지 않는다(줄을 짚었다).
  - `verify-on-stop.sh`는 DoD 가 체크된 뒤 멈출 때 검증을 돌린다. `implement` 지점에서 멈추면 검증이 한 번 돈다. 마지막 메시지에서 멈출 때와 같은 동작이다(추론).
  - `kit-help` "너무 자주 묻는다" 줄에 켠 확인 지점을 끄는 법이 없었다. 더했다.
  - 판정에 맡길 것: `kit-setup` 2단계가 한 번에 묻는 질문이 6개에서 7개가 됐다. 묻는 도구는 한 번에 4개까지다. 6개였을 때부터 넘었다(기존 문제일 수 있다).

### 검증

- 2026-12-01 `afb289c`: `claude plugin validate .` 통과, `bash scripts/check-repo-rules.sh` 통과(짝 테스트 `scripts/test-check-repo-rules.sh` 통과 포함)
- `procedure.md` 37083 B → 37638 B, `SKILL.md` 15926 B → 16340 B. `PROCEDURE_MAX_BYTES`를 37638 로 올렸다

## Final Summary
