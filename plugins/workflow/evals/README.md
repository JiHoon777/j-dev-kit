# workflow eval

플러그인의 글이 지금 모델에 도움이 되는지 잰다. 모델이 바뀌거나 절차를 크게 고치면 다시 돌린다.

남기는 사례는 셋을 모두 채운 것뿐이다: 지금 플러그인에 있는 것을 잰다, 판마다 결과가 갈린다, 모델이 바뀌면 다시 돌려 결정을 바꿀 수 있다(018). 측정 방법(비교할 판, 반복, 채점 기준, 판별력, 평균 ± 표준편차)은 Anthropic 공식 `skill-creator` 스킬을 따르고, 실행은 플러그인을 실제로 싣는 `claude plugin eval`로 한다(012).

| 사례 | 재는 것 |
| --- | --- |
| `trigger-real/*` (25개) | `backlog`와 `start`의 description. 부를 것은 어느 스킬을 불렀는지까지 본다. 지난 세션의 실제 요청, 사용자 말투의 합성 요청, 비슷하지만 부르지 말 요청. `--tag trigger-real` |
| `start-plan-real` | `start` 절차 3단계 계획을 실제 큰 항목(nolmeong 013, 시작 전 `d8c75f5`)으로. 정답은 그때 사용자가 승인한 계획(`ed9250b`)의 핵심 결정 6가지다. 묻기만 하고 기본안이 없으면 정답으로 치지 않고, 답이 계획을 바꾸지 않는 질문은 감점한다. `--tag real-plan` |
| `create-many`, `create-few` | `backlog` 1단계의 질문. 사용자만 정할 결정을 묻는가, 저장소에 답이 있는 것을 묻지 않는가, 답이 항목을 바꾸는가. `--tag b4` |
| `survey-outside` | URL 없이 목표만 준 `backlog --survey`가 바깥을 검색·읽는지, 보고서를 남기는지, 후보마다 출처와 [직접]/[검색] 표시가 있는지, 이미 있는 항목과 겹치는 후보를 거르는지. `--allow-tools WebSearch WebFetch Write`. `--tag survey` |
| `real-line`, `real-sky`, `real-birthday` | 프론트엔드 리뷰가 실제로 놓친 버그(nolmeong 002·013·012 의 리뷰 전 커밋). 정답은 리뷰에서 고친 동작 버그다. `real-line`은 그대로 두기로 한 것을 🔴 로 올리지 않는지도 본다. `--tag real` |
| `real-todak-002` | `supabase-reviewer`의 실제 사례(todak 002 리뷰 전 `b902a6a`). 고친 커밋이나 todak 010 이 근거인 지적 3개를 찾는지, 공개본 읽기 정책을 🔴 로 올리지 않는지. `--tag real` |
| `supabase-seeded` | 합성 사례. Supabase 일반 규칙마다 실수를 하나씩 심고 맞게 쓴 테이블 하나를 둔다. 리뷰어 항목을 지우는 결정은 `real-todak-002`와 둘 다에서 나빠지지 않을 때만 한다(012). `--tag seeded` |
| `api-seeded` | 합성 사례. `api-reviewer`의 쿼리 항목(N+1, 상한 없는 조회·인덱스). `--tag seeded` |

## 로컬 저장소 경로

`start-plan-real`과 `real-*`는 nolmeong, `real-todak-002`는 todak 로컬 저장소에서 `git archive`로 커밋을 꺼내 만든다(그 저장소에는 쓰지 않는다). 경로를 이 폴더의 `nolmeong-src.local`, `todak-src.local`에 한 줄로 쓴다(예: `C:/Users/<나>/Documents/jihoons/nolmeong`). 이 파일은 커밋하지 않고, 플러그인 폴더를 복사하면 사본에도 따라간다. eval 은 scaffold 에 환경 변수를 넘기지 않으므로 환경 변수로는 줄 수 없다.

## 다시 돌리기

먼저 무엇을 돌릴지 고른다. 이번 변경이 닿는 사례만 돌린다(위 표의 "재는 것"이 바뀐 파일에 닿는지 본다). 실행 한 번이 Claude Code 세션 하나라 사례 전부를 여러 번 돌리면 비용이 크다. 플러그인 없는 기준선(`--ablation with-without`)은 무엇을 덜어낼지 정할 때만 돌린다(018).

1. 이 플러그인 폴더를 비교할 판마다 `.claude/.local/` 아래로 복사하고, 잴 문구를 판에 맞게 넣거나 지운다. 사본의 Stop 훅(`hooks/`)은 지운다.
2. 사본마다 돌린다. 평소에는 `--ablation none`, 기준선이 필요할 때만 `--ablation with-without`이다. LLM 채점은 시험받는 모델과 다른 `sonnet`으로 한다. 셸 도구는 주지 않는다(Windows 에는 eval 샌드박스가 없다).

```bash
claude plugin eval <사본> --ablation none --scaffold --trust-plugin --model opus --judge-model sonnet --runs 5 --no-publish --threshold 0 -j 3 --json <사본>.json
```

   - Windows PowerShell 에서 돌리면 scaffold 가 `bash`를 찾도록 `C:\Program Files\Git\bin`을 PATH 앞에 둔다. 없으면 모든 실행이 "bash 없음"으로 실패한다.
   - `survey-outside`는 `--allow-tools`가 달라 따로 돌린다.
3. JSON 의 `cases[].arms.with[]`, `arms.without[]`(실행마다 `score`, `graders[].passed`, `costUsd`)로 판을 견준다. 결과 폴더 `evals/results/`는 커밋하지 않는다.

판정(012, 사용자 결정): 두 판의 평균 차이가 두 표준오차(표준편차/√실행 수)의 합보다 작으면 "같음"이다. 같으면 그 비교가 정한 규칙대로 한다(예: "나빠지지 않으면 바꾼다"면 바꾼다).

## eval 러너에 대해 알아 둘 것

- `.claude/` 아래 쓰기를 막는다(dontAsk 모드, `--allow-tools 'Write(.claude/**)'`로도 안 풀린다). 그 경로에 쓰는 절차는 파일이 생겼는지로 판을 가를 수 없다. 기록의 Write 호출이나 쓰지 못했을 때의 대책으로 채점한다.
- 채점의 파일 `focus: {source: file, path}`는 glob 을 받지 않는다. 이름이 바뀌는 파일은 `file_exists`(glob 을 받는다)나 `focus: trace`로 본다.
- 하위 에이전트의 도구 호출도 기록(trace)에 남는다.
- 사례 형식(`expected_outcome`, 번호 붙인 채점 파일, `focus: trace`·`weight: 1`)은 `skill-creator`의 `references/schemas.md`를 따른다.
