---
name: kit-help
description: workflow 플러그인을 어떻게 쓰는지 안내한다. 처음 설정, /backlog 와 /start 쓰는 법, 상황에 맞는 스킬·플레이북·원칙 고르기, 잘 안 될 때. /kit-help 뒤에 질문을 적는다.
disable-model-invocation: true
---

# kit-help

> pstack 의 `poteto-help`(`cursor/plugins`의 `pstack/skills/poteto-help/SKILL.md`, MIT, Lauren Tan)의 짜임을 따랐다.

workflow 플러그인에 대한 질문에 답하고, 사용자가 그대로 보낼 수 있는 명령 한 줄을 주고, 답이 나온 파일을 알려 준다. 도움말 질문에는 일을 시작하지 않는다. 사용자는 방법을 물은 것이니, 명령은 사용자가 보내게 둔다.

"이 버그 고쳐 줘"처럼 일을 시키는 말은 도움말 질문이 아니다. Skill 도구로 `start` 스킬을 불러 그 절차로 한다.

## 답의 출처

이 파일은 표를 따로 들고 있지 않는다. 답하기 전에 아래를 Read 도구로 읽고 거기서 답한다.

- README: `~/.claude/plugins/marketplaces/j-dev-kit/README.md`. 없으면 공개본 `https://github.com/JiHoon777/j-dev-kit#readme`. 설치, 처음 설정, `/backlog`와 `/start`로 일하기, 설정, 스킬 목록이 있다.
- `start` 색인: `${CLAUDE_SKILL_DIR}/../start/SKILL.md`의 묻는 기준과 `## 5. 색인`. 언제 어떤 스킬·플레이북·원칙을 쓰는지가 있다.
- 스킬 하나를 추천할 때는 그 스킬(`${CLAUDE_SKILL_DIR}/../<이름>/SKILL.md`)도 읽는다.

사용자에게는 공개 사본을 알려 준다: `https://github.com/JiHoon777/j-dev-kit/blob/main/plugins/workflow/` 뒤에 경로를 붙인다.

## 무엇이 필요한지 알아내기

질문과 대화에서 알아낸다. 상황이 분명하면 바로 답한다. 분명하지 않으면 처음 설정하기, `/backlog`와 `/start`로 일하기, 상황에 맞는 스킬 고르기, 잘 안 될 때 가운데 무엇인지 한 번 묻는다.

답을 바꾸는 상태만 확인하고, 답이 달라질 때만 말한다.

- `.claude/workflow.json`과 `~/.claude/workflow.json`이 모두 없으면 `/kit-setup`을 돌린 적이 없고, 모든 역할이 기본 모델을 쓴다.
- 프로젝트에 `verify-*` 스킬이 없으면 앱을 실제로 몰아 확인할 정해진 방법이 없다. 변경을 증명하는 방법을 물으면 `/create-verification-skill`을 알려 준다.
- 프로젝트 CLAUDE.md 에 `검증 명령:` 줄이 없으면 `/start`가 무엇으로 검증할지 묻는다.

## 잘 안 될 때

| 증상 | 해결 |
| --- | --- |
| `/start`, `/backlog`가 안 불린다 | `claude plugin list`에서 workflow 의 판과 상태를 본다. 옛 판이거나 "failed to load"면 `claude plugin marketplace update j-dev-kit`, 그다음 프로젝트 폴더에서 `claude plugin update workflow@j-dev-kit --scope project` |
| 너무 자주 묻는다 | 켜 둔 확인 지점이면 `/kit-setup`에서 끈다. 이미 진행 중인 워크트리는 자기 설정 사본을 쓰니, 그 항목에서는 "끝까지 해"라고 한다. 묻는 기준 다섯 밖의 질문이면 "묻지 말고 정해서 적어"라고 한다. 되풀이되면 `start` SKILL.md 의 묻는 기준을 고칠 일이다 |
| 머지 방식을 매번 묻는다 | `/kit-setup`에서 머지 방식을 정한다 |
| 자리를 비우는 동안 멈추지 않게 하고 싶다 | "끝까지 해"라고 한다. 머지와 되돌릴 수 없는 일만 묻는다 |
| 계획을 보고 싶다 | "계획 보자"고 하면 보여 주고 기다린다 |
| 매번 계획이나 리뷰 지적에서 멈춰 확인하고 싶다 | `/kit-setup`에서 확인 지점(`checkpoints`: `plan`, `implement`, `review`, `decisions`)을 켠다. 켠 지점에서만 멈춘다 |
| 모델을 바꿨는데 그대로다 | 역할별 설정은 다음에 에이전트를 띄울 때부터, 메인 세션 설정은 새 세션부터 적용된다 |
| 비용이 많이 든다 | 토큰은 리뷰·판정 에이전트에 많이 든다. `/kit-setup`에서 "아끼기"를 고르거나, 작은 일은 `/start <할 일>`로 한다 |
| 스택 점검이 돌지 않는다 | CLAUDE.md 의 `stack:`에 그 스택이 빠져 있거나(`stack: 없음`), 코드에 프레임워크가 없다 |
| 멈출 때 검증 명령이 돈다 | 검증 훅이다. `w/` 브랜치에서 항목의 Definition of Done 이 체크돼 있고 코드가 마지막 통과 뒤에 바뀌었을 때만 돈다 |
| 빌드가 통과했다고만 하고 끝낸다 | 실제 명령, 화면, 저장된 값을 보여 달라고 한다. prove it works 원칙이다 |

## 답하는 법

답부터 말한다. 예시 명령은 코드 블록 하나까지만 주고, 그 답이 나온 파일의 링크를 붙인다. 사용자가 전체 지도를 달라고 하지 않았으면 짧게 답한다.
