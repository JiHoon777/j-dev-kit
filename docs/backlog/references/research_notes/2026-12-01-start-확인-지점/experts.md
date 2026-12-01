# start 확인 지점 조사: 전문가 레포·스킬 각도

읽은 날짜: 2026-12-01. 맡은 각도: 실무자가 만든 레포·스킬. 기업 제품의 승인 모드와 에이전트 프레임워크는 다루지 않는다.
표시: **[직접]** 원문 파일을 열어 읽음, **[검색]** 검색 요약만 봄.
웹 자료 안에서 이 조사에 명령을 내리는 문장(명령 실행·파일 쓰기·설정 변경 요청)은 보지 못했다.

## 1. obra/superpowers: executing-plans, subagent-driven-development **[직접]**

- 본 것: `skills/executing-plans/SKILL.md`, `skills/subagent-driven-development/SKILL.md`(main), 그리고 executing-plans 의 커밋 기록.
- 멈추는 곳: 이제 태스크 사이에서 멈추지 않는다. 두 스킬 모두 "Do not pause to check in with your human partner between tasks." (각 파일 앞부분, 27~30행 무렵). 멈춤은 네 가지뿐이다. 되돌릴 수 없거나 파괴적인 작업, 보안에 민감한 작업, 워크트리 밖 부작용(머지, 공유 브랜치 푸시, 공개), 그리고 "a plan so broken that every path forward is a guess." 그 밖의 모호함은 스스로 정하고 원장(`progress.md`)에 `Ruling:` 한 줄로 남긴 뒤 계속한다.
- 보여 주는 것: 마지막 메시지에 "Rulings I made"와 "Deferred minors"를 모아 보인다. 사람이 스스로 내린 결정을 보는 곳은 마지막 메시지뿐이다.
- 켜고 끄기: 토글이 없다. 사람이 고르는 것은 실행 방식(서브에이전트 / 인라인) 하나다.
- 변경 근거: 커밋 `3bdd66e`(2026-03-08) "Remove batch-and-stop pattern from executing-plans skill". 메시지는 "Executing-plans no longer pauses every 3 tasks for review." 이 커밋 전 규칙: "**Default: First 3 tasks**"를 실행한 뒤 구현한 것과 검증 출력을 보이고 "Ready for feedback."라고 말하고 기다렸다. 피드백을 받으면 고치고 다음 배치로 갔고, "Between batches: just report and wait"였다. 커밋 메시지에 제거한 이유는 없다.
- 위치: https://github.com/obra/superpowers/commit/3bdd66e , https://raw.githubusercontent.com/obra/superpowers/main/skills/executing-plans/SKILL.md

## 2. obra/superpowers: brainstorming, writing-plans **[직접]**

- 멈추는 곳(설계): HARD-GATE. "Nothing gets built until your human partner approves the design doc" (brainstorming, 236행 무렵). 질문은 "Ask one at a time." 승인 범위는 "Approval covers what you showed them."
- 멈추는 곳(계획 뒤): writing-plans 의 Execution Handoff(끝부분)에서 계획 경로를 보이고, 계획 검토와 실행 방식 선택(서브에이전트 / 이 세션에서 직접)을 받은 뒤에야 구현한다. 실행 방식을 미리 정해 두었어도 계획 검토는 기다린다.
- 건너뛰기: "If they opted out of the questions, the skill is done and the gate goes with it." 스파이크라고 하면 계획·리뷰를 건너뛴다("When they just want to spike, get out of the way."). 설정 키는 없고, 사람이 그 자리에서 한 말로 건너뛴다.
- 위치: https://raw.githubusercontent.com/obra/superpowers/main/skills/brainstorming/SKILL.md , .../skills/writing-plans/SKILL.md (행 번호는 요약 도구가 어림한 값이다)

## 3. humanlayer/humanlayer: `.claude/commands/implement_plan.md`, `create_plan.md` **[직접]**

- 현재 상태: main 에는 `.claude/commands/` 가 없다. 커밋 `d8197ba`(2026-10-22, 저장소 전면 개편)에서 사라졌다. 그래서 사라지기 직전 판(`1c150cc`, 2025-10-15)을 읽었다.
- 멈추는 곳(구현): 단계(phase)마다, 자동 검증을 통과한 뒤 사람의 수동 확인을 기다린다. "After completing all automated verification for a phase, pause and inform the human that the phase is ready for manual testing." (implement_plan.md 50행)
- 보여 주는 것: 틀이 정해져 있다. "Phase [N] Complete - Ready for Manual Verification", 통과한 자동 검증 목록, 계획의 수동 확인 항목 목록, 그리고 "Let me know when manual testing is complete so I can proceed to Phase [N+1]." (52~60행). 사람이 확인해 주기 전에는 수동 항목에 체크하지 않는다(65행).
- 건너뛰기: "If instructed to execute multiple phases consecutively, skip the pause until the last phase." (63행). 지시가 없으면 한 단계만 한다고 본다. 설정 키가 아니라 호출할 때 하는 말로 정한다.
- 멈추는 곳(계획): create_plan.md 는 대화형이다. 조사한 뒤 단계 구성을 보이고 "Does this phasing make sense? Should I adjust the order or granularity?"라고 묻는다(163행). 그다음 "Get feedback on structure before writing details" (166행). 계획 틀은 성공 기준을 "Automated Verification"과 "Manual Verification"으로 나누고, 단계마다 "pause here for manual confirmation from the human"이라는 Implementation Note 를 둔다(240행).
- 변경 근거: 커밋 `91c8c81`(2025-10-05) "Add manual verification pause points between implementation phases". 멈춤은 처음부터 있던 것이 아니라 나중에 더해졌다.
- 위치: https://github.com/humanlayer/humanlayer/blob/1c150cc092797f30c4942197e984dc0957ea9ad8/.claude/commands/implement_plan.md , 같은 커밋의 create_plan.md

## 4. humanlayer/12-factor-agents: Factor 7 "Contact humans with tool calls" **[직접]**

- 본 것: `content/factor-07-contact-humans-with-tools.md`.
- 내용: 사람에게 묻는 일을 도구 호출 하나로 둔다. "declare it's intent with some natural language tokens like `request_human_input` or `done_for_now`" (17행 무렵). 질문 형식은 `free_text`, `yes_no`, `multiple_choice` 세 가지이고 `urgency` 필드가 있다. 물을 때는 상태를 저장하고 루프를 끝낸 뒤, 답(웹훅)이 오면 같은 스레드를 다시 이어 간다.
- 어디에서 물어야 하는지 일반 규칙은 없다. 예시는 운영 배포에 yes/no 를 묻는 것 하나다.
- 위치: https://raw.githubusercontent.com/humanlayer/12-factor-agents/main/content/factor-07-contact-humans-with-tools.md

## 5. bmad-code-org/BMAD-METHOD **[직접]** (`6f79ae3`, 2026-11-30 얕은 클론)

- 대화형과 무인을 스킬 둘로 나눈다. `bmad-build`는 대화형이고, `bmad-build-auto`는 무인 단일 티켓 작업자다. 후자는 "**not recommended for direct interactive invocation**"이다(`skills/method/bmad-build-auto/help/unattended-builds.md` 10행).
- bmad-build 의 멈추는 곳:
  - 계획 중 열린 질문: 계획을 쓰는 동안에는 사람에게 묻지 않는다("Do not ask the human during investigation.", `step-02-plan.md` 15행). 저장소에서 답을 찾을 수 없는 것만 `## Open Questions`에 모아 번호를 매기고, 선택지와 그 뜻을 붙여 보인 뒤 HALT 한다(43행).
  - CHECKPOINT 1(계획 뒤, 45행~): 요약, 계획의 `risk`와 그 이유, 계획 파일 경로를 보인다. 답은 셋이다. "Approve and continue", "Approve and stop"(새 세션에서 이어 가게 `ready-for-dev`로 두고 멈춤), "Review plan"(61~65행). 승인을 받으면 계획 파일을 디스크에서 다시 읽고, 사람이 바깥에서 고친 내용을 반영한다(67행).
  - 리뷰 뒤: 원인이 승인된 의도 블록 안에 있으면(`intent_gap`) 코드를 되돌리고 사람에게 돌아간다(`step-04-review.md` 85행).
  - 마무리: 로컬 커밋만 하고 "NEVER auto-push." (`step-05-present.md` 9행). PR 은 다음 할 일로 한 줄 권한다.
- 설정: `skills/method/bmad-build/customize.toml`의 `[workflow]`에 `route = "auto"`(`oneshot`/`full`/`auto`)와 `review = "quick"`(`none`/`quick`/`thorough`/`auto`)가 있다. 이 둘은 실행 경로와 리뷰 깊이를 정하는 키이고, 확인 지점을 켜고 끄는 키는 아니다.
- 티켓별 체크포인트 토글: `tickets.toml` 항목에 `plan_checkpoint = true`("a person reviews the ticket or plan first")와 `done_checkpoint = true`("pause after it until a person says continue")를 둘 수 있다. 틀에서는 주석 처리돼 있으니 기본은 꺼짐이다(`skills/method/bmad-agent-po/assets/tickets-template.toml` 25~26행). 사람이 일의 일부를 직접 해야 하는 항목은 `hitl = true`로 표시한다(17행).
- 누가 지키나: 빌드 스킬은 두 키를 무시하고, 바깥 오케스트레이터가 지킨다. "Build Auto ignores both entry fields; the orchestrator enforces them." (`docs/reference/autonomous-loop-contract.md` 46행). `plan_checkpoint`를 지키려면 오케스트레이터가 지시문에 "Halt after planning."을 넣어 `ready-for-dev`에서 멈추게 하고, 사람이 승인하면 다시 보낸다(같은 행). 무인 실행에서 `blocked`는 오류가 아니라 사람에게 넘기라는 신호로 다룬다(189~190행).
- "yolo": 현재 main 의 md/toml/yaml 에는 `yolo`라는 낱말이 없다. 대화형과 무인은 모드 전환이 아니라 스킬을 나눠서 가른다.
- 변경 근거(CHANGELOG.md): 498행 "Fix checkpoint-preview step-05 advancing without user confirmation by adding explicit HALT (#2184)". 확인 지점에서 확인을 받지 않고 넘어간 버그가 있었다. 165행에는 `stories.yaml`이 `spec_checkpoint`/`done_checkpoint`를 가졌다는 기록이 있고, 58행에는 `spec_checkpoint`가 `plan_checkpoint`로 이름이 바뀌었다는 기록이 있다.
- 위치: https://github.com/bmad-code-org/BMAD-METHOD (위 경로들)

## 6. github/spec-kit **[직접]** (`5ee5bb4`, 2026-11-30 얕은 클론)

- `/speckit.clarify` (`templates/commands/clarify.md`): 계획 전에 모호한 점을 묻는다. "Present EXACTLY ONE question at a time." (141행). 한 세션에 질문은 많아야 5개다(130행). 질문마다 "Why it matters" 한 줄, 추천안("**Recommended:** Option [X] - <reasoning>"), 선택지 표를 보인다. 답은 글자 하나, 추천을 받는 "yes"/"recommended", 5단어 이하 직접 답 가운데 하나다(166~168행). "done", "good", "no more"라고 하면 그만 묻는다(175~178행). 건너뛰기는 "If the user explicitly states they are skipping clarification (e.g., exploratory spike), you may proceed, but must warn that downstream rework risk increases." (64행 무렵)
- 구현 전 게이트 (`templates/commands/implement.md` 74~84행): 체크리스트에 체크하지 않은 항목이 있으면 표를 보이고 "**STOP** and ask: \"Some checklists have unchecked items. Do you want to proceed with implementation anyway? (yes/no)\""라고 묻는다. 모두 체크되어 있으면(PASS) 묻지 않고 지나간다. 사람이 만든 체크리스트의 상태로 멈춤이 켜지는 셈이다.
- 계획 게이트 (`templates/plan-template.md` 41행): "*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*" 이 게이트는 헌법(constitution) 위반 검사다. 정당한 이유가 없으면 ERROR 를 내고, 사람에게 묻는 지점은 아니다.
- 설정 파일 훅: `.specify/extensions.yml`의 `hooks.before_clarify` 등에 훅을 둔다. `enabled`는 따로 적지 않으면 켜짐이다. `optional: true`인 훅은 "Optional Pre-Hook"으로 명령을 보여 주기만 하고(사람이 실행할지 고른다), `optional: false`인 훅은 끝날 때까지 기다리며 자동으로 실행한다(clarify.md 22~57행). 단계마다 앞뒤로 끼울 수 있는 설정 기반 확장점이다.
- 위치: https://github.com/github/spec-kit/tree/main/templates

## 7. cursor/plugins `pstack/` (Lauren Tan) **[직접]** (`eb55343`, 2026-11-30 얕은 클론)

- 원칙 (`pstack/skills/principle-never-block-on-the-human/SKILL.md` 9~15행): "The human supervises asynchronously. Agents must stay unblocked." 되돌릴 수 있는 일은 묻지 않고 하고 결과를 보인다. 되돌릴 수 없는 일(force-push, 운영 데이터 삭제, 외부 메시지)은 확인받는다. "Product direction comes from the human."
- 플레이북을 골라 사람 확인 지점을 정한다. 설정 키가 아니다. `autopilot-full`은 머지까지 간다. `autopilot-stack`은 "autopilot-full without the merge"로, 검증된 PR 까지만 만들고 넘긴다("Stop when each PR is verified and green at its current head, then hand the PRs to the operator.", `playbooks/autopilot-stack.md` 5행). `multi-phase-plan`은 계획만 만들고 "Execution starts on the operator's explicit go." (9행). autopilot-full 은 "A request to state the plan is not a go."라고 적고(`autopilot-full.md` 7행), 운영자가 자기 것이라고 한 항목은 머지 직전에서 멈춘다.
- 긴 실행: `figure-it-out/SKILL.md` 23행 "Reversible work proceeds ..., but a multi-hour run earns one checkpoint." 몇 시간짜리 실행만 시작 전에 확인 지점을 한 번 둔다.
- 자리를 비울 때: `docs/guide/07-overnight.md` 18~37행의 "overnight contract". "im going to bed" is a session override. The agent stops asking and keeps going.' "don't ask me before committing"처럼 허락을 미리 답해 두고, 막다른 길에서 멈추는 탈출구를 함께 준다. 멈추고 싶으면 "pause" 등으로 말하면 `pause-safely` 플레이북이 WIP 체크포인트 커밋과 재개 메모를 남긴다(40행).
- 다른 곳의 확인 지점: `reflect/SKILL.md` 15행 "wait for approval before editing any skill". bugbot 지적 분류에서 새롭거나 심각하거나 보안·데이터에 관한 것, 또는 모호한 것은 `ask`로 사람에게 묻는다(`references/bugbot-triage.md` 11행). 리뷰 지적에 사람 확인 지점을 두는 드문 예다.
- 위치: https://github.com/cursor/plugins/tree/main/pstack

## 8. gsd-build/get-shit-done (GSD, 별 약 6.4만) **[직접]** (`bdcaab2` 얕은 클론)

- 설정 파일: `.planning/config.json`. 위치는 `docs/CONFIGURATION.md`.
  - 수준 하나: `mode` = `interactive` | `yolo`, 기본 `interactive`. "`yolo` auto-approves decisions; `interactive` confirms at each step" (137행). 다만 새 프로젝트 설정 질문에서는 "YOLO (Recommended)"를 권한다(`get-shit-done/workflows/new-project.md` 594행). 문서 기본값과 설치할 때 권하는 값이 다르다.
  - 단계별 토글: `gates.*`는 모두 기본 `true`다(599~606행). `confirm_project`, `confirm_phases`, `confirm_roadmap`, `confirm_breakdown`, `confirm_plan`("Confirm each plan before execution"), `execute_next_plan`, `issues_review`("Review issues before creating fix plans"), `confirm_transition`.
  - 안전: `safety.always_confirm_destructive`, `safety.always_confirm_external_services`가 있고 기본 `true`다(614~615행).
  - 자동 연쇄: `workflow.auto_advance`(기본 `false`)는 "Auto-chain discuss → plan → execute without stopping"이다(226행). 명령 플래그 `--auto`로도 켠다(CHANGELOG 1298행).
  - 수동 확인 위치: `workflow.human_verify_mode`. 기본 `'end-of-phase'`이고 `'mid-flight'`로 바꿀 수 있다(250행).
  - 병렬 실행: `parallelization.skip_checkpoints`, 기본 `true` (523행).
  - 권장 조합 표(331~333행): Prototyping 은 `yolo`, Normal·Production 은 `interactive`.
- 확인 지점 종류 (`get-shit-done/references/checkpoints.md`): `checkpoint:human-verify`(90%), `checkpoint:decision`(9%), `checkpoint:human-action`(1%). 보여 주는 것은 만든 것, 확인할 방법, 그리고 `<resume-signal>`이다. 답은 "Type \"approved\" or describe issues" (72행), decision 은 "Select: supabase, clerk, or nextauth" (157행) 식이다. 원칙은 "User only does what requires human judgment" (9행). 명령 실행이나 서버 띄우기를 사람에게 시키지 않는다.
- 건너뛰기 규칙 (checkpoints.md 11행): "Auto-mode bypasses verification/decision checkpoints". 자동 모드에서 human-verify 는 자동 승인, decision 은 첫 선택지를 자동으로 고른다. human-action 은 그래도 멈춘다(인증 같은 것은 자동화할 수 없어서). yolo 에서 실행 중 문제가 생기면 "log and continue"하고, interactive 에서는 보이고 확인을 기다린다(`workflows/execute-plan.md` 427행).
- 귀찮았다는 근거: 이슈 #3309 "checkpoint type = human-verify burns tokens" (2026-05-09 닫힘). v1.36 에서 단계 끝의 HUMAN-UAT 파일을 실행 중 멈춤(`checkpoint:human-verify`)으로 바꿨다. 멈출 때마다 하위 에이전트를 끝내고 새로 띄워 토큰이 많이 들었다. 그 결과 기본값이 `end-of-phase`로 돌아갔다. 문서에 적힌 이유: "every mid-flight halt costs a full executor cold-start ... A plan with N human-verify checkpoints pays the cold-start cost N+1 times" (checkpoints.md 23행).
- 그 밖의 변경 기록: CHANGELOG 1082행 "`auto_advance` config flag no longer persists across sessions". 1249행은 자동 모드가 컨텍스트 압축 뒤에도 살아남도록 config 에 저장한다는 기록이다. 자동 모드를 세션 사이에 유지할지를 두고 오간 흔적이다.
- 위치: https://github.com/gsd-build/get-shit-done/blob/main/docs/CONFIGURATION.md , .../get-shit-done/references/checkpoints.md , https://github.com/gsd-build/get-shit-done/issues/3309

## 이 각도에서 본 패턴

- 멈추는 곳: 거의 모두 계획 뒤에 한 번 멈춘다(superpowers 설계·계획, humanlayer create_plan, BMAD CHECKPOINT 1, GSD `confirm_plan`, pstack multi-phase-plan). 머지·푸시 같은 되돌릴 수 없는 일 앞의 멈춤은 모드와 상관없이 늘 켜져 있다. 구현 도중의 멈춤은 humanlayer(단계마다 수동 확인)와 GSD(`mid-flight`)에만 있다.
- 구현 도중 멈춤은 줄어드는 쪽이다. superpowers 는 "3개마다 보고하고 기다리기"를 지웠고(2026-03), GSD 는 토큰 비용 때문에 실행 중 수동 확인을 단계 끝으로 옮겼다(#3309). 수동 확인은 끝에 모아서 받는 쪽으로 가고 있다.
- 켜는 방법은 셋이다. (a) 수준 하나(GSD `mode: interactive|yolo`, `auto_advance`), (b) 단계별 불리언(GSD `gates.confirm_*`, BMAD 티켓의 `plan_checkpoint`/`done_checkpoint`, spec-kit 훅의 `optional`/`enabled`), (c) 설정 없이 호출할 때 하는 말이나 플레이북 선택(humanlayer "consecutively", pstack autopilot-full/stack, "im going to bed"). GSD 는 (a)와 (b)를 함께 둔다.
- 기본값: 무인에 가까운 도구(superpowers, pstack, BMAD build-auto)는 꺼짐이고 머지 앞만 켜짐이다. GSD 는 문서상 켜짐(`interactive`, gates 모두 `true`)이지만 설치할 때는 YOLO 를 권한다. BMAD 티켓 체크포인트는 꺼짐(틀에서 주석 처리)이다.
- 보여 주는 것과 받는 답: 요약, 위험도, 파일 경로, 수동 확인 목록을 보이고, 답은 "승인하고 계속 / 승인하고 멈춤 / 고치기"(BMAD), "approved 또는 문제 설명"(GSD, humanlayer), 추천안과 함께 선택지 글자나 "yes"(spec-kit)다.
- 건너뛰는 규칙: 자동 모드에서는 확인 지점을 자동 승인하거나 첫(추천) 선택지를 고르고, 사람만 할 수 있는 일(인증, 실제 손으로 하는 일)과 되돌릴 수 없는 일은 그래도 멈춘다(GSD, superpowers, pstack). 스스로 정한 것은 기록해 마지막에 보인다(superpowers `Ruling:`, pstack 결정 로그).
- 체크포인트를 스킬 안에서 지키지 않고 바깥 오케스트레이터가 지키게 나누는 설계도 있다(BMAD). 작업자 스킬은 묻지 않는다는 규칙을 그대로 둘 수 있다.

## 읽지 못한 것

- humanlayer 의 현재 판(2026-10-22 개편 뒤)에서 implement_plan 을 무엇이 대신하는지는 보지 않았다. `.claude/commands/`가 main 에서 사라져 옛 커밋 판을 읽었다.
- superpowers 가 배치 멈춤을 없앤 이유: 커밋 메시지에 없다. 관련 이슈나 블로그는 찾지 않았다(호출 예산).
- BMAD 의 옛 판(v4 무렵)에 "yolo" 전환이 있었는지는 확인하지 않았다. 현재 main 에 그 낱말이 없다는 것만 확인했다.
- superpowers 의 subagent-driven-development 에서 NEEDS_CONTEXT/BLOCKED 보고가 사람에게 가는지: 그 규칙이 있는 참조 파일을 열지 않았다.
- spec-kit 의 `converge.md`와 `checklist.md`, GSD 의 `gates.*`가 각 워크플로에서 실제로 어떻게 분기하는지: 문서 표만 봤고 워크플로 전체는 읽지 않았다.
- 행 번호: superpowers 와 12-factor-agents 는 WebFetch 요약 도구가 어림한 값이다. humanlayer, BMAD, spec-kit, pstack, GSD 는 받은 파일에서 grep 으로 확인한 값이다.
