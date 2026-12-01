# 설정

workflow 플러그인의 설정 파일이다. 세 가지를 정한다: 하위 에이전트를 띄울 때 역할마다 쓸 모델과 노력(effort), 일을 끝냈을 때의 머지 방식, `/start`가 멈춰 확인받을 지점. 값은 JSON 설정 파일에 있고, `kit-setup` 스킬이 써 준다. `start`와 `backlog`가 이 파일을 따른다. 다른 스킬을 직접 부르면(`/how` 등) 이 설정은 쓰이지 않는다.

## 설정 파일

- 프로젝트: `<저장소 루트>/.claude/workflow.json`. 커밋하면 워크트리에서도 보인다.
- 사용자: `~/.claude/workflow.json`. 모든 프로젝트의 기본값이다.

에이전트를 띄우기 전에 두 파일을 Read 도구로 읽는다(없는 파일은 건너뛴다). 역할마다 프로젝트 값이 있으면 그것을, 없으면 사용자 값을, 그것도 없으면 아래 기본값을 쓴다. 두 파일이 모두 없거나 읽을 수 없으면 묻지 않고 기본값으로 간다. 한 번 읽은 값은 그 세션 동안 다시 읽지 않아도 된다.

기본값을 그대로 적으면 이렇다. 역할은 바꿀 것만 적어도 된다.

```json
{
  "models": {
    "judgment": { "model": "opus", "effort": "xhigh" },
    "mechanical": { "model": "opus", "effort": "high" }
  }
}
```

## 역할

| 역할 | 누구 | 기본값 |
| --- | --- | --- |
| `judgment` | 판단하는 일: 구현을 맡는 에이전트, 리뷰 에이전트(`code-review`, `security-review`, 스택 리뷰어), 판정 에이전트(AC·리뷰 지적, 서베이, `frontend-evaluator`) | `opus`, 노력 `xhigh` |
| `mechanical` | 판단이 남지 않는 일: 기계적 수정, 읽기만 하는 탐색과 조사(`Explore`, 서베이 수집) | `opus`, 노력 `high` |

## 기본값의 기준

pstack 의 역할별 기본값을 따른다(`cursor/plugins`의 `pstack/skills/poteto-mode/SKILL.md` Subagents 절). 코드, 글, 판단은 Opus 에 노력 `xhigh`이고, 기계적인 일은 Opus 에 `high`다.

- 어떤 역할도 `xhigh`를 넘지 않는다.
- 일에 맞춘다. 역할의 값에서 시작해, 가장 어렵거나 미묘한 일은 한 단계 올리고(`xhigh`까지), 반복적인 일은 두 단계 이상 내린다. 판정은 Acceptance Criteria 와 리뷰 지적을 가르는 마지막 관문이라 내리지 않는다.
- Fable 은 예외로만 쓴다. 사용자가 그 일에 Fable 을 지목했거나, 같은 지시문으로 Opus `xhigh`가 두 번 실패했을 때다. 어느 쪽인지 말한다. 어렵다는 이유만으로는 쓰지 않는다. 사용자가 설정 파일에 `fable`이나 `inherit`을 적어 둔 역할은 그 설정을 따른다.

## 값

- `model`: `fable`, `opus`, `sonnet`, `haiku`, `inherit`, `auto` 중 하나다.
  - `inherit`: 모델을 주지 않는다. 이 세션의 모델을 이어받는다.
  - `auto`: 이 세션이 Fable 이면 한 단계 낮은 최신 모델(지금은 `opus`)로, 아니면 `inherit`으로 한다. `inherit`으로 풀리면 그 역할의 `effort`도 주지 않는다(모델과 노력을 모두 이어받는다).
- `effort`: `low`, `medium`, `high`, `xhigh` 중 하나다. 적지 않으면 이어받는다.

Agent 도구의 `model`과 `effort`로 넘긴다. `model`은 별칭(`fable`, `opus`, `sonnet`, `haiku`)만 받는다. `inherit`이면 `model`을 주지 않는다. 이 값은 에이전트 정의 파일에 적힌 모델보다 우선한다. 도구가 값을 거부하면 그 값을 빼고 띄운 뒤 그렇다고 알린다.

## 머지 방식

같은 파일의 `merge` 키다. `models`와 나란히 적는다.

```json
{
  "merge": "local"
}
```

- `local`: 작업 브랜치를 로컬에서 기준 브랜치에 머지하고 기준 브랜치를 푸시한다.
- `pr`: 작업 브랜치를 푸시하고 기준 브랜치를 대상으로 PR 을 만든다.
- 프로젝트 값이 있으면 그것을, 없으면 사용자 값을 쓴다. 둘 다 없으면 `start`가 마지막 메시지에서 방식을 묻는다.
- 이 값은 방식만 정한다. 머지해도 되는지는 `start`가 마지막 메시지에서 그대로 묻는다. 머지와 기준 브랜치 푸시는 묻는 기준에 든다.

## 확인 지점

같은 파일의 `checkpoints` 키다. `/start`가 멈춰 확인받을 지점의 이름을 목록으로 적는다.

```json
{
  "checkpoints": ["plan", "review"]
}
```

- 이름: `plan`(계획 뒤 구현 전), `implement`(구현과 검증 뒤 리뷰 전), `review`(리뷰 판정 뒤 고치기 전), `decisions`(틀렸을 때 비용이 큰 것을 정하기 전). 뜻과 규칙은 `checkpoints.md`에 있다.
- 키가 없거나 빈 목록이면 확인 지점이 없다. `/start`는 착수 전 질문과 마지막 메시지에서만 멈춘다.
- 프로젝트 파일에 이 키가 있으면(빈 목록도) 그것을, 없으면 사용자 파일의 값을 쓴다. 두 목록을 합치지 않는다.
- `/start`는 시작할 때 이 값을 읽는다. 목록이 비어 있지 않거나, 이어 가는 항목에 `기다림`인 확인 지점이 있을 때만 `checkpoints.md`를 읽는다.

## 메인 세션

이 파일은 메인 세션의 모델을 바꾸지 못한다. 메인 세션의 모델과 노력은 Claude Code 설정(`settings.json`의 `model`, `effortLevel`)이 정하고, 새 세션부터 적용된다. `kit-setup`이 고른 값을 그 키에 써 준다. 세션 도중에는 `/model`로 바꾼다.
