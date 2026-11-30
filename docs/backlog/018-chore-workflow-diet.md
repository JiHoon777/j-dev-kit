---
id: '018'
title: 'workflow 다이어트: 겹친 단계·번역본·eval 을 덜고, 무엇이 읽히는지 잰다'
status: To Do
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

남길 eval 은 지금 플러그인에 있는 것을 재고, 판마다 결과가 갈리고, 모델이 바뀌면 다시 돌려 결정을 바꿀 수 있는 것이다: `trigger-real`, `start-plan-real`, `create-many`, `create-few`, `survey-outside`, `real-line`, `real-sky`, `real-birthday`, `real-todak-002`, `supabase-seeded`, `api-seeded`. 나머지 16개(`compose-real-*` 9개, `end-fix-real`, `start-plan`, `reviewer-svelte`, `real-svelte-001`, `real-svelte-005`, `mockup-cart`, `plan-todak-010`)는 우리 기록이 근거로 쓰지 않는다고 적었거나, 결정을 끝냈거나, 정답이 없다.

### 사용자가 정한 것 (2026-11-30)

- 번역본 `i18n/`은 모두 지운다. `README.en.md`는 남긴다.
- `/backlog`도 하위 세션을 쓰지 않는다(`/start`는 11-27, 5cbb52b 에 뺐다).
- eval 은 정말 필요한 것만 남긴다.
- 원칙 24·플레이북 8·가져온 스킬은 이번에 지우지 않는다. 사용 기록을 3~5 항목 모은 뒤 따로 정한다.
- 한 항목으로 한다.

이번에 빼는 것: 원칙·플레이북·가져온 스킬 삭제, 리뷰어 구성 변경, 머지 방식 변경.

## Acceptance Criteria

<!-- AC:BEGIN -->

- [ ] #1 `i18n/`이 없다. CLAUDE.md, `check-repo-rules.sh`와 그 테스트에 번역본(`i18n/en/`) 규칙과 검사가 없다(`docs/` 밖에서 `git grep -n 'i18n'`이 비어 있다). `README.en.md`는 남아 있다
- [ ] #2 `docs/backlog/_proposals.md`가 없다
- [ ] #3 eval 사례는 Description 의 11개만 남았고, 안내 README 는 하나다
- [ ] #4 `/backlog`가 하위 세션을 띄우지 않고 부른 세션에서 한다. backlog 스킬, README 두 개, kit-help 에 `--here`와 하위 세션 지휘 규칙이 없다
- [ ] #5 모델 역할이 둘이다(판단하는 일 opus·xhigh, 기계적인 일 opus·high). `kit-setup`도 둘만 다룬다. `merge` 설정은 그대로다. 이 저장소의 `.claude/workflow.json`도 새 형식이다
- [ ] #6 정리(deslop, no-comments)는 6단계에서 한 번만 한다. 5단계에 커밋마다 하는 deslop 이 없다
- [ ] #7 리뷰가 끝난 뒤 판정 에이전트 하나가 AC 판정과 리뷰 지적 판정을 함께 한다. 고친 뒤 재판정은 따로 남는다. AC 가 실패하면 고친 뒤 리뷰를 다시 돈다
- [ ] #8 판정의 "통과"마다 "실행으로 확인 / 테스트로 확인 / 읽기만 함" 중 하나가 붙는다. 마지막 메시지가 읽기만 한 통과의 개수를 알린다
- [ ] #9 스택 점검은 CLAUDE.md 의 `stack:` 줄을 따른다. 줄이 있으면 그 줄에 든 영역의 점검만 부르고, `stack: 없음`이면 하나도 부르지 않고, 줄이 없으면 지금처럼 모두 부른다
- [ ] #10 플러그인 설명(plugin.json·marketplace.json·README 표)이 500자 이하다. kit-help 에 스킬 목록 표가 없고, README 와 start 색인을 읽어 답한다. start 색인의 unslop 대상에 "대화 중 답"이 없다
- [ ] #11 1단계의 브랜치 상태를 스크립트가 판정하고, 그 시나리오 테스트가 검증 명령에서 돈다. 절차에는 상태표 대신 결과별로 할 일만 있다
- [ ] #12 플러그인의 스킬·원칙·플레이북 파일을 읽을 때마다 날짜·항목(브랜치)·파일이 한 줄씩 남는다. 기록은 커밋되지 않는 곳에 둔다. 훅에 시나리오 테스트가 있다
- [ ] #13 `check-repo-rules.sh`가 SKILL.md 가 20,000 B 를 넘을 때, start 절차 파일이 이 항목을 마친 크기를 넘을 때, 없는 스킬·명령 이름(예: `/task`, `/lead`)을 가리키는 글이 있을 때 실패한다. 시나리오 테스트가 있다
- [ ] #14 남긴 eval 을 이 항목 전, 이 항목 뒤, 플러그인 없는 기준선 세 판으로 돌린 결과(평균 ± 표준편차, 차이)가 Implementation Notes 에 있고, 바꾼 뒤가 012 판정 규칙으로 나빠지지 않았다. nolmeong·todak 저장소가 없어 못 돈 사례는 그렇다고 적혀 있다
- [ ] #15 README 두 개와 kit-help 가 바뀐 것과 맞고, workflow `version`이 올랐다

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
