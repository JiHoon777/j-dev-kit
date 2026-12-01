# 기업 코딩 에이전트 제품의 자율·사람 확인 설정

읽은 날짜: 2026-12-01. 각도: 기업이 만든 코딩 에이전트 제품의 공식 문서·저장소.

표시: **[직접]**은 WebFetch 로 원문 페이지를 열어 읽은 것이다. 다만 WebFetch 는 작은 모델이 페이지를 요약해 돌려주므로, 인용문도 그 모델이 뽑아 준 것이다. 글자 하나까지 맞는지는 원문에서 다시 봐야 한다. **[검색]**은 검색 결과 요약만 본 것이다.

## AWS Kiro: 권한 모드 (Supervised / Accept file changes / Approve for me)

- 위치: https://kiro.dev/docs/ide/chat/autopilot/ (옛 주소 /docs/chat/autopilot/ 에서 옮겨짐) **[직접]**
- 설정: 모드 하나를 고르는 방식이다(수준형). 채팅 입력창의 권한 모드 메뉴에서 고른다. 설정 키는 `kiroAgent.agentAutonomy`(Settings → Agent → Agent Autonomy)다. Kiro IDE 1.4.154 에서 Autopilot 이름이 "Accept file changes"로 바뀌었다.
  - Accept file changes: 파일 생성·수정·삭제를 묻지 않는다. 명령 실행은 권한 규칙이 허용하지 않으면 여전히 묻는다.
  - Supervised: "Kiro pauses for your approval after each turn that contains file edits."(요약 모델이 준 문장)
- 확인 지점에서 보여 주는 것과 받는 답: 바뀐 내용을 hunk 단위로 보여 주고, 파일별·hunk별로 볼 수 있다. hunk 마다 수락, 거절, 인라인 채팅으로 수정 요청을 할 수 있다. Accept All 은 이어서 진행하고, Reject All 은 모두 되돌린 뒤 다른 방향을 피드백으로 받는다.
- 세션 도중 변경: 된다. 다음 동작부터 적용되고 그 채팅에 남는다.
- 기본값: 이 페이지에는 없다. 검색 요약에는 "Autopilot is the default"라고 나온다 **[검색]**.
- 구분: 편집 승인(턴 단위)과 명령 실행 승인(권한 규칙 allow/ask/deny)이 따로 있다.

## AWS Kiro: 스펙 단계 승인 (requirements → design → tasks)

- 위치: https://kiro.dev/docs/specs/ **[직접]**
- 인용: "For well-understood features, you can also use Quick Spec to auto-generate all three artifacts without approval gates."
- 흐름 확인: 이 페이지는 Feature Spec 의 단계 사이 승인을 명시하지 않는다. Quick Spec 을 "without approval gates"로 설명하는 것으로 미루어, 기본 Feature Spec 은 단계마다 검토 관문이 있다고 읽힌다. 각 단계 문서에는 떠 있는 Review 버튼이 있다("select the floating Review button on requirements, design, bugfix, or behavior documents").
- 작업 실행: "Run tasks individually or all at once". 한꺼번에 돌리면 의존 그래프를 만들어 작업을 웨이브로 묶는다. 웨이브는 차례로 돌고, 웨이브 안의 작업은 동시에 돈다.
- 설정 방식: 관문을 켜고 끄는 토글은 없다. 스펙 종류(Feature Spec 과 Quick Spec)를 골라 관문 유무를 정한다.

## AWS Kiro: "Approve for me" 블로그 (승인 피로의 공식 인정)

- 위치: https://kiro.dev/blog/introducing-approve-for-me/ **[직접]**
- 인용: "After enough of them, many users turned on `trust-all-tools`, which lets Kiro run tools without asking for approvals."
- 사용자 이슈에서 인용한 말: "constantly approving every read/write/shell action kills momentum." (GitHub 이슈 #10364, #9732. 이슈 원문은 읽지 않았다.)
- 설계: 규칙(allow/ask/deny)이 다루지 않는 동작은 LLM 리뷰에 보낸다. 리뷰는 동작을 안전·위험·불확실로 나누고, 불확실할 때만 사람에게 묻는다. 기본값은 꺼짐이다.
- 시사점: 도구 단위 승인을 자주 하면 사용자가 아예 전부 허용으로 넘어간다고 제품 쪽이 직접 적었다.

## OpenAI Codex CLI: `approval_policy` 와 sandbox

- 위치: https://learn.chatgpt.com/docs/config-file/config-reference (developers.openai.com/codex/config-reference 에서 308 리다이렉트) **[직접]**, 앞 100,000자만 읽음
- 인용: "Controls when Codex pauses for approval before executing commands."
- 값: `on-request`(대화형에 권장)와 `never`(비대화형에 권장)가 있다. 세분 테이블 `{ granular = { ... } }`의 불리언 항목은 `sandbox_approval`, `rules`, `mcp_elicitations`, `request_permissions`, `skill_approval`이다. 이 판에서 `untrusted`는 더 이상 지원하지 않고 `on-failure`는 폐기 예정이다. 다른 검색 요약은 `untrusted`가 아직 목록에 있다고 했다 **[검색]**. 문서 판마다 다르다.
- 관련 키: `sandbox_mode`(`read-only` / `workspace-write` / `danger-full-access`), `approvals_reviewer`(`user` / `auto_review`).
- 설정 파일: 사용자는 `~/.codex/config.toml`, 프로젝트는 `.codex/config.toml`(신뢰한 프로젝트만), 프로필은 `--profile`로 고른다.
- 구분: 수준 하나에 더해, 세분 테이블로 범주별 토글을 할 수 있다. 다만 모두 도구·명령 권한이고, 작업 흐름 단계의 확인은 없다.

## OpenAI Codex: Agent approvals & security

- 위치: https://learn.chatgpt.com/docs/agent-approvals-security.md **[직접]**
- 인용: "Version-controlled folders: `Auto` (workspace write + on-request approvals)."
- 인용: "If you want to chat or plan without making changes, switch to `read-only` mode with the `/permissions` command."
- 승인 지점: "Codex asks for approval to edit files outside the workspace or to run commands that require network access." 확인 지점은 sandbox 경계를 넘는 순간이다.
- `approvals_reviewer = "auto_review"`이면 승인 요청을 리뷰어 에이전트에게 보낸다.
- 승인 프롬프트에서 받는 답(한 번 승인, 세션 동안 승인, 거절 등)은 이 페이지에 없다.
- 우선순위: CLI 플래그와 `--config`, 그다음 `--profile`, 그다음 프로젝트 `.codex/config.toml`(작업 폴더에 가까운 것이 이김), 사용자 `~/.codex/config.toml`, 시스템 `/etc/codex/config.toml`, 내장 기본값 순이다(Config basics 페이지의 검색 요약) **[검색]**. 판마다 프로젝트 층의 자리가 다르게 나왔다.

## Anthropic Claude Code: 권한 모드

- 위치: https://code.claude.com/docs/en/permission-modes **[직접]**, 앞 100,000자만 읽음
- 모드(값): `default`(Manual), `acceptEdits`, `plan`, `auto`, `dontAsk`, `bypassPermissions`. 하나를 고르는 수준형이다. 그 위에 allow/deny 규칙이 따로 있다("Deny rules block in every mode").
- 기본값: 대화형 터미널과 VS Code 는 v2.1.283 부터 `auto`다. `claude -p`와 Agent SDK 는 Manual(`default`)이다.
- 설정: `permissions.defaultMode`(예 `~/.claude/settings.json`). 인용: "If you set `"auto"` in `.claude/settings.json` or `.claude/settings.local.json`, the value doesn't take effect". 프로젝트 설정은 `auto`와 `bypassPermissions`를 시작 모드로 받지 않는다.
- 우선순위: `--permission-mode` 플래그, 그다음 설정 파일의 `defaultMode`, 그다음 내장 기본값이다. 설정 파일끼리는 settings precedence 를 따르고, 프로젝트·관리 값이 사용자 값보다 앞선다.
- 세션 도중 변경: 인용 "press `Shift+Tab` to cycle permission modes." 한 프롬프트에만 `/plan`을 앞에 붙일 수도 있다.
- 흐름 확인(플랜 모드): 인용 "edits stay blocked until you approve the plan." 승인 선택지는 "Yes, and use auto mode", "Yes, manually approve edits", "No, keep planning" 셋이다. 승인 뒤 어느 모드로 실행할지를 같은 자리에서 고른다. `Ctrl+G`로 플랜을 편집기에서 고칠 수 있다.
- auto 모드: "A separate classifier model reviews actions before they run and blocks the ones it judges risky."

## Anthropic Claude Code: 훅

- 위치: https://code.claude.com/docs/en/hooks **[직접]**, 앞 100,000자만 읽음
- 읽은 범위에서 확인한 것: PreToolUse 훅은 `permissionDecision`으로 `"deny"`와 `"allow"`를 돌려준다. Stop 훅은 exit 2 일 때 "Prevents Claude from stopping, continues the conversation".
- 확인하지 못한 것: `"ask"` 값의 동작, AskUserQuestion·ExitPlanMode 를 matcher 로 잡을 수 있는지. 해당 절이 잘린 부분에 있었다.

## Cline: Plan / Act 모드

- 위치: https://docs.cline.bot/features/plan-and-act **[직접]**
- 인용: "Plan mode lets you explore and strategize without changing files."
- 흐름 확인: 사용자가 Act 로 바꾸는 것이 곧 계획 승인이다("When confident in the plan, switch to Act mode."). 기본 모드는 적혀 있지 않다. 모드마다 다른 모델을 쓰는 설정이 있다.
- 페이지 머리에 AI 에이전트에게 docs.cline.bot/llms.txt 를 먼저 받으라는 문구가 있었다. 따르지 않았다.

## Cline: Auto-approve

- 위치: https://docs.cline.bot/features/auto-approve **[직접]**
- 설정: 범주별 토글이다. Read project files, Read all files, Edit project files, Edit all files, Execute safe commands, Execute all commands, Use the browser, Use MCP servers, Enable notifications 가 있고, "all" 토글은 해당 base 토글이 켜져 있어야 한다. 문서는 Read project files 만 켜기를 권한다. 기본값은 적혀 있지 않다.
- YOLO 모드는 파일 변경, 명령, 브라우저, MCP 와 함께 **Plan→Act 전환**까지 자동 승인한다. 도구 승인과 흐름 확인을 한 스위치로 같이 끄는 예다.
- 알림: 승인이 필요할 때 OS 알림을 보낸다. 자동 승인된 명령이 30초 넘게 돌 때도 알린다.
- 같은 llms.txt 안내 문구가 있었다. 따르지 않았다.

## Factory Droid: 자율 수준과 Spec Mode

- 위치: https://docs.factory.com/cli/user-guides/auto-run (docs.factory.ai 에서 308 리다이렉트) **[직접]**
- 수준(Off / Low / Medium / High): Off 는 읽기와 정책이 허용한 명령까지 묻지 않는다. Low 는 파일 편집과 저위험 명령을 더한다. Medium 은 되돌릴 수 있는 작업공간 변경, push, PR 을 더한다. High 는 고위험까지 묻지 않되, 안전 검사가 요구하면 묻는다. 위험도를 기준으로 한 수준 하나를 고른다.
- 변경: `Ctrl+L`로 돌아가며 바꾼다. 기본값은 `/settings`에서 둔다(키 이름은 안 적혀 있음). 조직 정책으로 최대 수준을 막을 수 있다. `droid exec`는 기본이 읽기 전용이고 `--auto low|medium|high`로 올린다.
- 흐름 확인(Spec Mode): `Shift+Tab`으로 Normal 과 Spec 모드를 오간다. Spec Mode 는 읽기 전용으로 계획을 세운다. 계획을 승인하는 대화창에서 "Proceed with implementation"(수동 승인 유지)을 고르거나 Low/Medium/High 를 골라 구현 단계의 자율 수준을 정한다.
- 기본 수준: 페이지에 없다. 기업 관리자가 정할 수 있다.

## GitHub Copilot coding agent

- 위치: https://docs.github.com/en/copilot/how-tos/use-copilot-agents/coding-agent/review-copilot-prs **[직접]**, https://docs.github.com/en/copilot/concepts/agents/coding-agent/about-coding-agent **[직접]**
- 인용: "By default, GitHub Actions workflows will not run automatically when Copilot pushes changes to a pull request." 사람이 머지 박스의 버튼(Approve and run workflows)을 눌러야 돈다.
- 인용: "your approval of a Copilot pull request won't count" 필수 리뷰 수를 채우려면 다른 리뷰어가 승인해야 한다.
- 수정 지시: PR 댓글에서 `@copilot`을 부르거나 브랜치에 직접 커밋한다.
- 개요 페이지에서는 PR 을 만들기 전에 바뀐 내용을 보고 다듬게 하는 것만 사람 확인으로 적혀 있다. 계획 승인 단계는 설명되어 있지 않다.
- 2026-03-13 changelog: 저장소 관리자가 워크플로 승인을 건너뛰게 할 수 있다. 기본은 여전히 사람 승인이다 **[검색]** (https://github.blog/changelog/2026-03-13-optionally-skip-approval-for-copilot-coding-agent-actions-workflows/). "Copilot PR 은 늘 draft"라는 말도 검색 요약에만 있다 **[검색]**.
- 구분: 흐름 확인이 PR 리뷰와 CI 실행 승인이라는 저장소 기능 위에 있다. 에이전트 쪽 설정이 아니다.

## Google Jules: 계획 승인

- 위치: https://jules.google/docs/review-plan/ **[직접]**, https://jules.google/docs/ **[직접]**
- 인용: "Click **approve plan** when you're ready for Jules to begin executing and writing code."
- 인용: "If you navigate away, Jules will eventually auto-approve the plan, which is set on a timer." 답이 없으면 타이머 뒤에 자동 승인한다. 타이머 길이는 안 적혀 있다.
- 수정 지시: 채팅창으로 요청하면 계획을 고친다("Jules will respond and update its plan if needed."). 계획 승인을 켜고 끄는 설정은 문서에 없다.

## Devin: 계획 확인 대기

- 위치: https://docs.devin.ai/work-with-devin/interactive-planning, https://cognition.ai/blog/devin-2-1 **[검색]**. 직접 연 페이지(.md 와 HTML)는 둘 다 튜토리얼 목록이 나와 내용을 읽지 못했다.
- 검색 요약에 나온 내용: 계획에 대한 피드백을 30초 기다린 뒤 자동으로 진행한다. 이 시간은 Settings > Customization 에서 바꾼다. 작업마다 "Wait for my approval" 버튼이 있다. Devin 2.1 은 이 설정을 없애고, 프롬프트나 knowledge 로 계획 확인 선호를 두게 했다. Devin 이 계획에 자신이 없으면 기다리고, 아니면 진행하면서 비동기 피드백을 받는다.
- 페이지 머리에 AI 에이전트에게 docs.devin.ai/llms.txt 를 먼저 받으라는 문구가 있었다. 따르지 않았다.

## 이 각도에서 본 패턴

- **수준 하나가 대세다.** Claude Code 의 모드, Droid 의 Off–High, Kiro 의 권한 모드, Codex 의 `approval_policy`가 그렇다. 지점별 토글은 Cline 의 범주 토글과 Codex 의 `granular` 테이블뿐인데, 둘 다 도구 범주 단위이지 작업 흐름 단계 단위가 아니다.
- **흐름 확인은 거의 "계획 승인" 한 지점이다.** Claude Code 플랜 모드, Cline Plan→Act, Droid Spec Mode, Jules, Devin 이 그렇다. 여러 단계에 관문을 두는 제품은 Kiro 스펙(requirements → design → tasks)뿐이고, 여기서는 Quick Spec 이라는 다른 종류를 골라 관문을 끈다.
- **계획을 승인하는 자리에서 다음 단계의 자율 수준을 같이 고른다.** Claude Code 와 Droid 가 그렇다. 확인 지점이 곧 자율을 다시 정하는 지점이다.
- **기본값은 자율 쪽으로 옮겨 가고 있다.** Claude Code 는 대화형 기본이 `auto`이고, Kiro 는 Autopilot/Accept file changes 가 기본이라는 검색 요약이 있다. Jules 는 타이머 자동 승인, Devin 은 30초 뒤 자동 진행이다. 사람 확인을 기본으로 남긴 곳은 머지 앞(Copilot 의 PR 리뷰·워크플로 승인)과 비대화형 실행의 안전 쪽(`claude -p`, `droid exec`) 정도다.
- **도구 승인 피로는 공식 문서도 인정한다.** Kiro 블로그와 Claude Code auto 모드가 예이고, 대응은 "분류 모델이 대신 판정하고 불확실할 때만 묻기"(Kiro Approve for me, Claude Code auto, Codex `auto_review`)로 모인다. 흐름 확인을 귀찮다고 말한 공식 글은 이번에 찾지 못했다.
- **세션 도중 변경은 모두 된다.** 단축키(`Shift+Tab`, `Ctrl+L`), `/permissions`, 메뉴로 바꾼다. 프로젝트 설정은 위험한 수준을 받지 않는 제한이 있다(Claude Code 프로젝트 설정은 `auto`와 `bypassPermissions`를 받지 않음, Codex 프로젝트 설정은 신뢰한 프로젝트만). 조직은 최대 수준에 상한을 둔다(Droid).
- **확인 지점에서 받는 답은 승인, 거절, 수정 지시 셋이 기본이다.** Kiro hunk 의 inline chat, Claude Code 의 "No, keep planning"과 `Ctrl+G`, Jules·Devin 의 채팅이 그렇다. "건너뛰기"를 따로 둔 곳은 없었다.

## 읽지 못한 것

- Cursor 의 agent 승인 설정: 도구 호출 예산 안에서 우선 출처를 먼저 읽느라 열지 않았다.
- Devin interactive-planning 원문: 직접 연 두 주소가 모두 튜토리얼 목록을 돌려줬다. 그래서 검색 요약만 적었다.
- Codex 승인 프롬프트의 답 선택지와 내장 `approval_policy` 기본값: 읽은 페이지에 없었다. config reference 의 뒤 66,000자는 읽지 않았다.
- Claude Code 훅 문서의 PreToolUse `"ask"` 절, AskUserQuestion·ExitPlanMode matcher, permission-modes 의 뒤 22,000자: 페이지가 길어 앞 100,000자만 읽었다.
- Kiro GitHub 이슈 #10364, #9732 원문: 블로그 인용으로만 봤다.
- Kiro 스펙의 단계 사이 승인 동작을 자세히 설명하는 하위 페이지(requirements, design 페이지): 예산 때문에 열지 않았다.
- Copilot agent mode(IDE)의 도구 승인 설정: 이번에는 coding agent(클라우드)만 봤다.
