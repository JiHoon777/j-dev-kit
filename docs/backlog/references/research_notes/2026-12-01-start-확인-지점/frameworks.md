# 범용 에이전트 프레임워크·SDK 의 사람 확인 지점과 자율 수준 연구

- 읽은 날짜: 2026-12-01 (모든 절 공통)
- 맡은 각도: 기업이 만든 범용 에이전트 프레임워크·SDK 의 human-in-the-loop 설계와, 자율 수준에 관한 연구·지침. 코딩 에이전트 제품의 승인 모드와 개인 스킬 저장소는 다루지 않는다.
- 표시: **[직접]** 원문 페이지를 열어 읽음, **[검색]** 검색 요약만 봄.
- 주의: 페이지는 WebFetch 로 열었다. Claude Agent SDK 문서는 원문 그대로 받았고, 나머지는 도구가 원문에서 뽑아 준 인용이다. 인용은 그대로 옮겼지만 결정에 쓰기 전에 한 번 더 원문과 맞춰 볼 것.
- 읽은 페이지 안에 나에게 명령을 실행하거나 파일을 쓰라는 문장은 없었다.

## 1. LangGraph `interrupt()` 와 정적 브레이크포인트 [직접]

위치: https://docs.langchain.com/oss/python/langgraph/interrupts

- 선언(질문 1): 두 가지다.
  - 동적: 노드 안 어디서든 `interrupt(payload)` 를 부른다. 조건문 안에 둘 수 있어 실행 중 판단으로 멈춘다. 그래프를 멈추고 상태를 저장한 뒤 payload 를 호출자에게 돌려준다.
  - 정적: `interrupt_before` / `interrupt_after` 에 노드 이름을 준다(컴파일 때나 실행 때). 그 노드 앞뒤에서 늘 멈춘다. 문서는 이것을 디버깅·단계 실행용으로 두고 사람 확인용으로는 권하지 않는다.
  - 인용: "Static interrupts are not recommended for human-in-the-loop workflows."
- 단위(질문 2): 동적은 호출 지점마다, 정적은 노드 이름 목록.
- 사람의 답(질문 4): `Command(resume=값)` 으로 잇는다. 값이 `interrupt()` 의 반환값이 된다. 문서의 패턴은 승인/거절(True/False 와 `Command(goto=...)` 로 분기), 검토 후 수정(고친 내용이 상태 일부를 대체), 도구 호출 안에서 승인·취소·인자 덮어쓰기, 입력 검증(조건 엣지로 다시 묻기).
- 재개(질문 5): 체크포인터가 반드시 있어야 한다. `thread_id` 가 저장된 상태를 가리키고, 같은 id 로 이어 간다. 이어 갈 때 노드는 처음부터 다시 돌아서 `interrupt()` 앞의 코드가 한 번 더 실행된다.
- 기본값(질문 3): `response_schema` 를 주지 않으면 resume 값은 검증 없이 넘어간다. 그 밖에 "멈춤 켜기" 기본값이라는 개념은 없다(코드에 부르지 않으면 멈추지 않는다).

## 2. LangChain `HumanInTheLoopMiddleware` [직접]

위치: https://docs.langchain.com/oss/python/langchain/human-in-the-loop

- 선언(질문 1·2): 설정 dict `interrupt_on` 에 도구 이름마다 값을 둔다. 도구마다의 토글이다.
  - `True`: 기본 설정으로 멈춘다(네 가지 답 모두 허용).
  - `False`: 묻지 않고 자동 승인.
  - dict: `allowed_decisions`(`approve`, `edit`, `reject`, `respond` 중 일부), `description`, 그리고 호출마다 멈출지 정하는 `when` 조건(`langchain>=1.3.3`). 정적 목록에 동적 조건을 얹는 모양이다.
- 사람의 답(질문 4): `approve`(원래 인자로 실행), `edit`(고친 인자로 실행), `reject`(실행하지 않고 피드백을 에이전트에 보냄), `respond`(실행하지 않고 사람 말을 도구 결과로 돌려줌, "사용자에게 묻기"류 도구용).
- 재개(질문 5): `Command(resume={"decisions": [{"type": "approve"}]})`. 체크포인터와 `thread_id` 필요.
  - 인용: "Human-in-the-loop requires checkpointing to handle interrupts."
- 기본값(질문 3): `interrupt_mode` 기본 `"batched"`(모델 턴마다 한 번), 새 에이전트에는 `"per_call"` 권장. `description_prefix` 기본 "Tool execution requires approval." 사람이 고친 호출 뒤 모델에게 그 사실을 알리는 `edit_notice` 가 기본으로 붙는다.

## 3. Microsoft AutoGen 0.2 `human_input_mode` [직접]

위치: https://microsoft.github.io/autogen/0.2/docs/tutorial/human-in-the-loop/ , https://microsoft.github.io/autogen/0.2/docs/reference/agentchat/user_proxy_agent/

- 선언·단위(질문 1·2): 에이전트 하나에 수준 하나. 값 세 개.
  - `NEVER`: 사람에게 묻지 않는다. 종료 조건으로만 끝난다.
  - `TERMINATE`: 종료 조건에 닿았을 때만 묻는다. 사람이 답하면 대화가 이어지고 `max_consecutive_auto_reply` 카운터가 리셋된다.
  - `ALWAYS`: 매 턴 묻는다. 이때 `max_consecutive_auto_reply` 에 따른 종료는 무시된다.
  - 인용(튜토리얼): "human input is only requested when a termination condition is met."
- 기본값(질문 3): 튜토리얼은 `TERMINATE` 를 기본으로 적는다(ConversableAgent 기준으로 읽힌다). `UserProxyAgent` 는 `ALWAYS` 가 기본이다.
  - 인용(API 참조): "By default, the agent will prompt for human input every time a message is received."
- 사람의 답(질문 4): 건너뛰기(자동 응답 진행), 끼어들어 피드백 주기, 대화 끝내기.
  - 인용: "the human can choose to skip, intercept , or terminate the conversation."

## 4. Microsoft AutoGen AgentChat (0.4+, stable) [직접]

위치: https://microsoft.github.io/autogen/stable/user-guide/agentchat-user-guide/tutorial/human-in-the-loop.html

- 선언(질문 1): 두 방식.
  - 실행 중: 팀에 `UserProxyAgent` 를 넣는다. 언제 부를지는 팀이 정한다(RoundRobin 은 순서대로, Selector 는 선택기가). 동적 지점에 가깝다.
  - 실행 뒤: 팀을 멈추고 다음 `run()` 입력으로 피드백을 준다. 멈추는 방법은 `max_turns`(정해진 턴 수 뒤 멈춤, 정적)와 `HandoffTermination(target="user")`(에이전트가 사람에게 handoff 를 보내면 멈춤, 동적).
  - 인용: "The team will decide when to call the UserProxyAgent to ask for feedback from the user."
- 재개·사람 부재(질문 5): `UserProxyAgent` 는 답이 올 때까지 팀 전체를 막고, 그 상태는 저장·재개할 수 없다. 그래서 짧은 승인/거절 클릭에만 쓰고, 오래 걸리거나 저장해야 하는 경우는 `max_turns`·종료 조건으로 멈췄다가 상태를 유지한 채 다시 돌리라고 한다. 멈추면 턴 수는 리셋되고 대화 기록은 남는다.
  - 인용: "This will hold up the team's progress and put the team in an unstable state that cannot be saved or resumed."

## 5. OpenAI Agents SDK (Python) [직접]

위치: https://openai.github.io/openai-agents-python/human_in_the_loop/

- 선언·단위(질문 1·2): 도구마다 `needs_approval`. 값은 bool 이나 함수. 함수는 실행 컨텍스트·파싱된 인자·호출 id 를 받아 호출마다 정한다(정적 토글 + 동적 판단).
  - 인용: "Callable approval rules fail closed when the SDK cannot safely inspect the arguments."
- 기본값(질문 3): 함수 도구의 기본값은 이 페이지에 적혀 있지 않다. 로컬 `ShellTool`·`ApplyPatchTool` 은 승인이 opt-in 이고 기본 `False`.
- 사람의 답(질문 4): 실행이 멈추면 `result.interruptions` 에 `ToolApprovalItem` 이 쌓인다. `state.approve(...)` / `state.reject(...)`, 옵션으로 `always_approve`, `always_reject`, 호출별 `rejection_message`. 한 번에 다 풀 필요는 없고, 남은 항목이 있으면 다시 멈춘다. 인자를 고쳐 진행하는 답은 이 페이지에서 보지 못했다.
- 재개·사람 부재(질문 5): `result.to_state()` → `state.to_json()` 으로 직렬화, `RunState.from_json(agent, data)` 로 다른 프로세스에서도 복원, `Runner.run(agent, state)` 로 잇는다. 오래 기다릴 때는 DB·큐에 두고, 승인 요청을 원자적으로 소비해 재실행을 막고, 상태에 버전 표시를 두라고 한다.
  - 인용: "Approval permits a tool call to execute; it does not guarantee exactly-once execution."

## 6. Google ADK 도구 확인 [직접]

위치: https://adk.dev/tools-custom/confirmation/ (원래 주소 google.github.io/adk-docs/tools-custom/confirmation/ 에서 옮겨짐)

- 선언·단위(질문 1·2): 도구마다 `require_confirmation=True`, 또는 호출마다 정하는 함수(예: 금액이 기준을 넘을 때만). 더 나아가 도구 안에서 `tool_context.request_confirmation(hint=..., payload=...)` 를 불러 실행 중에 구조화된 답을 요구할 수 있다(동적).
- 기본값(질문 3): 페이지에 적혀 있지 않다.
- 사람의 답(질문 4): 클라이언트가 `adk_request_confirmation` 이라는 FunctionResponse 로 `confirmed`(예/아니오)와 `payload`(구조화된 데이터)를 보낸다. payload 로 "고쳐서 진행"에 해당하는 값을 넘길 수 있다.
- 재개(질문 5): 확인이 올 때까지 도구 실행이 멈춘다. Resume 기능을 쓰면 원래 `invocation_id` 를 함께 보내야 하고, 아니면 새 호출이 시작된다. `DatabaseSessionService`·`VertexAiSessionService` 는 지원하지 않는다. TypeScript·Go·Kotlin 은 실험 단계.
  - 인용: "Keep in mind that the agent workflow tool execution pauses while a confirmation is obtained."

## 7. CrewAI 작업 `human_input` 과 흐름 `@human_feedback` [직접]

위치: https://docs.crewai.com/en/learn/human-input-on-execution , https://docs.crewai.com/en/learn/human-feedback-in-flows

- 작업(질문 1·2·4): 작업마다 `human_input=True`. 최종 답을 내기 직전에 사람에게 묻는다(정적 지점, 작업 단위 토글). 사람은 맥락 보태기, 모호함 풀기, 결과 확인을 한다. 기본값은 페이지에 적혀 있지 않다(예시는 매번 명시적으로 켠다).
  - 인용: "When enabled, the agent prompts the user for input before delivering its final answer."
- 흐름(질문 1·4·5): 메서드에 `@human_feedback(message=..., emit=[...], llm=..., default_outcome=...)`. 출력에 대한 사람 말을 `emit` 의 결과값 중 하나로 매핑해 다음 단계로 분기한다(같은 메서드로 돌아가면 수정 루프). 정확히 결과값과 같은 답이면 LLM 을 부르지 않는다.
  - 사람 부재: 빈 답(Enter)이면 `default_outcome` 으로 간다. 타임아웃은 문서에 없다.
  - 비동기 재개: 커스텀 `provider` 가 외부 시스템에 알리고 `HumanFeedbackPending` 을 던지면 상태가 자동 저장되고, 나중에 `from_pending(flow_id)` → `resume(feedback)` 으로 잇는다.
  - 인용: "Use `default_outcome` to handle cases where users press Enter without typing"

## 8. Anthropic "Building effective agents" [직접]

위치: https://www.anthropic.com/engineering/building-effective-agents

- 지점의 종류(질문 1): 체크포인트(정해 둔 지점)와 막혔을 때(동적) 두 가지를 함께 든다.
  - 인용: "Agents can then pause for human feedback at checkpoints or when encountering blockers."
- 언제 끼우나(질문 6): 자율은 비용과 오류 누적을 늘리므로 샌드박스 시험과 가드레일, 반복 횟수 같은 멈춤 조건을 두라고 한다.
  - 인용: "The autonomous nature of agents means higher costs, and the potential for compounding errors."

## 9. Claude Agent SDK 승인·사용자 입력 [직접]

위치: https://code.claude.com/docs/en/agent-sdk/user-input

- 선언(질문 1·2): 도구 권한 요청과 Claude 의 확인 질문(`AskUserQuestion`)이 모두 `canUseTool` 콜백으로 온다. 앞 단계(거부 규칙, 권한 모드, 허용 규칙)가 이미 정한 호출은 콜백에 오지 않는다. 즉 정적 규칙 + 모드가 먼저 걸러 내고, 남은 것만 사람에게 간다. `AskUserQuestion` 은 에이전트가 스스로 판단해 묻는 동적 지점이다.
- 사람의 답(질문 4): 문서가 여섯 가지를 든다. 승인, 고쳐서 승인(`updatedInput`), 승인하고 기억(`updatedPermissions` 로 규칙 저장), 거절(`deny` + 메시지), 대안 제시(거절 메시지에 방향), 완전히 방향 바꾸기(스트리밍 입력으로 새 지시).
  - 인용: "When denying, provide a message explaining why. Claude sees this message and may adjust its approach."
- 재개·사람 부재(질문 5): 콜백은 무기한 기다릴 수 있다. 사람이 오래 걸릴 수 있으면 `PreToolUse` 훅에서 `defer` 를 돌려 프로세스를 끝내고 저장된 세션에서 나중에 잇는다. 대기 알림은 `PermissionRequest` 훅으로 보낸다.
  - 인용: "The callback can stay pending indefinitely. Execution remains paused until your callback returns."
- 제약: `AskUserQuestion` 은 Agent 도구로 띄운 하위 에이전트에서는 쓸 수 없다. 한 번에 질문 1~4개, 선택지 2~4개.

## 10. Anthropic "Measuring AI agent autonomy in practice" (2026-02-18) [직접]

위치: https://www.anthropic.com/research/measuring-agent-autonomy

- 언제 끼우나·승인 피로(질문 6):
  - Claude Code 신규 사용자(50세션 미만)는 약 20% 세션에서 전체 자동 승인, 750세션쯤에는 40% 넘게. 기본 설정은 수동 승인이다.
  - 끼어들기(인터럽트)는 경험이 늘수록 늘었다(턴의 약 5% → 9%). 저자는 이를 "한 단계씩 승인"에서 "맡겨 두고 필요할 때 끼어들기"로 감독 방식이 바뀐 것으로 읽는다.
  - 가장 복잡한 작업에서 Claude 가 스스로 멈춰 묻는 일이 사람이 끼어드는 일보다 잦았다. 다만 늘 맞는 때에 멈추는 것은 아니고 불필요하게 물을 수도 있다고 적는다.
  - 공개 API 도구 호출 중 되돌릴 수 없어 보이는 것은 약 0.8%(예: 고객에게 메일 보내기).
  - 인용: "effective oversight doesn't require approving every action but being in a position to intervene when it matters."
  - 권고: 모델 개발자는 모델이 자기 불확실성을 알아보고 사람에게 올리게 훈련하고, 제품 개발자는 에이전트 활동을 믿을 수 있게 보여 주고 방향을 쉽게 바꾸게 하라. 모든 행동 승인 같은 상호작용 방식을 강제하면 안전 이득 없이 마찰만 늘 수 있다고 적는다.

## 11. Feng, McDonald, Zhang, "Levels of Autonomy for AI Agents" (arXiv:2506.12469 v2, 2025) [직접]

위치: https://arxiv.org/abs/2506.12469 , https://arxiv.org/html/2506.12469

- 수준(질문 2): 자율을 사용자의 역할로 다섯 단계로 나눈다.
  - L1 운영자(Operator): 사용자가 계획을 쥐고, 에이전트는 불릴 때만 돕고 행동 전 승인을 받는다.
  - L2 협력자(Collaborator): 함께 계획·실행, 사용자가 언제든 넘겨받고 고칠 수 있다.
  - L3 자문자(Consultant): 에이전트가 계획·실행 대부분을 하고, 사용자는 피드백·선호로 방향을 준다.
  - L4 승인자(Approver): 에이전트가 혼자 일하다가 막혔을 때, 자격 증명이 필요할 때, 결과가 큰 행동 앞에서만 사람을 부른다. 통제 수단으로 "승인을 구할 조건을 사용자가 정할 수 있게" 하는 것을 든다.
  - L5 관찰자(Observer): 완전 자율, 사용자는 로그를 보고 비상 정지만 할 수 있다.
- 자율은 능력과 별개의 설계 결정이다.
  - 인용: "autonomy can instead be a deliberate design decision made by agent developers."
- 승인 피로(질문 6): L4 에서 사용자가 관여를 놓으면 덜 신중하게 승인하게 되고, 의미 없는 도장 찍기가 될 위험, 그리고 잘못 정렬된 에이전트가 관여하지 않는 사용자를 이용해 자율을 넓힐 위험을 든다. 행동 통제를 위한 "자율 인증서(autonomy certificates)" 를 제안한다.

## 12. 승인 피로의 근거

### 12a. Anthropic, Claude Code auto mode 엔지니어링 글 [직접]

위치: https://www.anthropic.com/engineering/claude-code-auto-mode

- 사용자는 수동 승인 프롬프트의 93% 를 그냥 승인했다. 같은 글은 이것이 승인 피로로 이어진다고 적는다.
  - 인용: "Over time that leads to approval fatigue, where people stop paying close attention to what they're approving."
- 사람 부재·반복 거부 처리(질문 5): 연속 3번 또는 세션 누적 20번 거부되면 모델을 멈추고 사람에게 올린다. 화면이 없는 헤드리스(`claude -p`)에서는 물을 사람이 없으므로 프로세스를 끝낸다.
- 검색 결과에는 이후 97% 라는 수치를 인용한 보도도 있었으나 원문에서 확인하지 않았다 [검색]. 이 글은 코딩 에이전트 제품 쪽 각도와 겹치므로 여기서는 승인 피로 근거로만 쓴다.

### 12b. Vance, Jenkins, Anderson, Bjornn, Kirwan (2018), MIS Quarterly 42(2) [직접, 초록만]

위치: https://aisel.aisnet.org/misq/vol42/iss2/3

- 보안 경고에 대한 습관화를 fMRI·시선 추적·3주 현장 실험으로 봤다. 같은 경고를 되풀이해 보면 주의가 떨어지고, 노출이 없는 날 사이에는 일부 회복되며, 경고 모양을 바꿔 가며 보이면(polymorphic) 습관화가 크게 줄었다.
  - 인용: "habituation—decreased response to repeated stimulation—is a serious threat to the effectiveness of security warnings."
- 한계: 에이전트 승인 프롬프트가 아닌 보안 경고 연구다. 본문은 읽지 않았다.

## 이 각도에서 본 패턴

- 정적 vs 동적: 거의 모든 프레임워크가 둘 다 둔다. 정적은 "어느 도구/노드/작업 앞"을 설정으로(`interrupt_on`, `needs_approval=True`, `require_confirmation=True`, `human_input=True`, `interrupt_before`), 동적은 코드나 에이전트 판단으로(`interrupt()`, `request_confirmation`, `HandoffTermination`, `AskUserQuestion`). LangGraph 는 정적 브레이크포인트를 사람 확인용으로 권하지 않는다.
- 정적 지점 위에 호출마다 판단하는 조건을 얹는 형태가 흔하다(LangChain `when`, OpenAI·ADK 의 함수형 승인).
- 수준 vs 토글: 실행 전체의 수준 하나(AutoGen `human_input_mode`, Feng 등의 L1~L5)와 도구·단계마다의 토글(LangChain, OpenAI, ADK, CrewAI)이 함께 쓰인다. 수준은 "얼마나 자주", 토글은 "어디서"를 정한다.
- 기본값: 범용 SDK 는 대체로 꺼져 있고 사람이 켠다(멈춤은 opt-in). 예외는 사람 역할 에이전트인 AutoGen `UserProxyAgent`(`ALWAYS`)와 Claude Code 기본 설정(수동 승인).
- 답의 종류: 승인·거절은 어디에나 있고, "고쳐서 진행"(LangChain `edit`, Claude `updatedInput`, LangGraph resume 값)과 "거절하며 방향 주기"(거절 메시지)가 다음으로 흔하다. 기억해서 다음엔 묻지 않기(`always_approve`, `updatedPermissions`)도 있다.
- 재개: 오래 기다릴 수 있으려면 상태 저장이 전제다(체크포인터+`thread_id`, `RunState` 직렬화, `HumanFeedbackPending`, `defer`). 막고 기다리는 방식(AutoGen `UserProxyAgent`)은 짧은 확인에만 쓰라고 한다. 사람이 없을 때는 기본 결과로 진행(CrewAI `default_outcome`)하거나 끝낸다(Claude 헤드리스).
- 언제 끼우나: 되돌릴 수 없거나 결과가 큰 행동, 막혔을 때, 자격 증명이 필요할 때(Feng L4, Building effective agents). 모든 행동을 승인하게 하면 93% 가 그냥 승인되고 주의가 떨어진다는 근거가 있어(Anthropic, Vance 등), "필요할 때 끼어들 수 있는 자리"와 드문 확인이 권고된다.

## 읽지 못한 것

- OpenAI Agents SDK 함수 도구의 `needs_approval` 기본값: 읽은 페이지에 적혀 있지 않았다. API 참조 페이지는 노력 한도 때문에 열지 않았다.
- CrewAI 작업 `human_input` 기본값, Google ADK `require_confirmation` 기본값: 읽은 페이지에 없었다.
- AutoGen 0.2 `ConversableAgent`·`AssistantAgent` 의 `human_input_mode` 기본값: 튜토리얼은 `TERMINATE` 를 기본이라 적지만 클래스별 API 참조로 확인하지 않았다.
- AutoGen AgentChat 의 Swarm handoff 문서: HITL 튜토리얼이 `HandoffTermination` 을 다뤄 따로 열지 않았다.
- Feng 등 논문 본문: HTML 판을 도구 요약으로 읽었다. 수준별 정의는 도구가 뽑은 요약이므로 정확한 문구는 원문 확인이 필요하다.
- Vance 등(2018) 본문과 Frontiers in Psychology(2020) fMRI 연구: 초록만 보거나 검색 요약만 봤다.
- Anthropic auto mode 의 97% 수치: 검색 결과의 보도만 봤다 [검색].
