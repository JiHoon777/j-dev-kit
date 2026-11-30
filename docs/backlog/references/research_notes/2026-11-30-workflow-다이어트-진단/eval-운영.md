# eval 을 언제 만들고 돌리고 지우나 (2026-11-30)

018 진행 중에 남긴 eval 11개 전부를 플러그인 있음·없음으로 5회씩 돌리다 51분 만에 멈췄다. 이번 변경이 닿는 사례는 하나뿐이었다. 사용자가 "요청이 없으면 작업 범위에 든 eval 만 돌린다, 정말 필요한 eval 만 만들고 관리한다"를 CLAUDE.md 에 적으라고 했고, 적기 전에 조사했다. 아래는 조사 에이전트의 보고를 줄이지 않고 옮긴 것이다. 11-23·11-24 보고서와 겹치는 것은 다시 조사하지 않았다.

## 핵심 다섯 줄

1. 공식 `claude plugin eval` 문서는 사례마다 기본 3회를 돌리고, 한 번 돌릴 때 실행 수가 대략 사례 × 회수 × 2(플러그인 있음·없음)라고 한다. 비교가 필요 없으면 `--ablation none`으로 실행을 반으로 줄이고, 돌릴 사례는 `--case <glob>`과 `--tag`로 고른다. 오늘 돌린 것은 35개(trigger-real 25개 포함) × 5 × 2 = 350세션이다.
2. 사례를 만드는 때는 출처마다 같다. 스킬 없이 돌려서 본 실제 실패에서 시작한다(Anthropic 지침은 시나리오 셋, Anthropic 에이전트 eval 글은 실제 실패 20~50개, Hamel·Shreya 는 상상한 오류가 아닌 발견한 오류).
3. 언제 돌리나: 공식 쪽은 "바꿀 때와 새 모델이 나올 때 회귀를 잡는다"까지만 말한다. "변경이 닿는 사례만 돌린다"는 공식 문서에 없다. 받치는 것은 실무 쪽(Hamel·Shreya 의 "비쌀수록 이득이 커야 한다", OpenRouter 의 경로 필터)이다.
4. 포화된 사례: 공식 문서는 "두 판이 모두 1.0 이면 플러그인 덕이 아니다"까지만 말하고, 지우라는 말은 없다. Anthropic 에이전트 eval 글은 통과율이 높은 사례를 회귀 세트로 "졸업"시키라고 한다. Hamel·Shreya 는 은퇴시키거나 덜 자주 돌리고, 비싼 LLM 채점부터 걷어내라고 한다.
5. 기준선(플러그인 없음)은 공식 문서도 비교가 필요 없을 때는 끄라고 한다. 반복 수는 기본 3회, 문구를 견줄 때는 5회 이상(obra, 11-23 보고서 P1)이 근거다.

## 근거 표

| 주장 | 누가 | 날짜 | URL | 1차/2차 |
| --- | --- | --- | --- | --- |
| 기본 3회. 실행 수는 사례×회수, 기준선이 같은 수를 더하고, 채점 모델 호출이 붙는다 | Claude Code 문서 | 11-30 열람 | https://code.claude.com/docs/en/plugin-evals | 1차 |
| 두 판이 모두 1.0 이면 플러그인 덕에 통과한 것이 아니다 | 같음 | 같음 | 같음 | 1차 |
| `--ablation none`은 비교가 필요 없을 때 비용을 반으로 줄인다(예: 채점 기준을 고칠 때) | 같음 | 같음 | 같음 | 1차 |
| `--case <glob>`, `--tag`(태그가 하나라도 맞으면 돈다). 한 사례는 `--runs 1 --ablation none`으로 고치고, 믿기 전에 기본 3회로 확인한다 | 같음 | 같음 | 같음 | 1차 |
| 변경마다 도는 묶음에는 채점 모델을 부르지 않는 채점만 두고, 필요 없으면 `--ablation none`을 쓴다. `--max-cost-usd`로 비용 상한을 둔다. 모델을 고정해 모델 교체를 회귀로 오인하지 않는다 | 같음 | 같음 | 같음 | 1차 |
| 결과 폴더 `results/`는 .gitignore 에 넣는다. JSON 에 `costUsd`, `claudeVersion`이 남는다 | 같음 | 같음 | 같음 | 1차 |
| 스킬 없이 대표 작업을 돌려 실패를 적고, 시나리오 셋을 만들고, 기준선을 잰다. eval 은 최소 3개. 쓸 모델 모두로 시험한다 | Anthropic 스킬 작성 지침 | 11-30 열람 | https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices | 1차 |
| 현실적인 프롬프트 2~3개. 기준선은 새 스킬이면 스킬 없음, 고칠 때는 이전 판. 판별하지 못하는 assertion 을 찾되, 찾은 뒤 처리법과 반복 수는 적지 않았다 | anthropics/skills `skill-creator` | 11-30 열람(커밋 날짜 확인 못 함) | https://github.com/anthropics/skills/blob/main/skills/skill-creator/SKILL.md | 1차 |
| 모델이 업데이트된 뒤와 스킬을 고칠 때 돌린다. 스킬 없이 통과하면 스킬이 고장 난 게 아니라 더는 필요 없는 것이다 | Anthropic 블로그 | 2026-03-03 | https://claude.com/blog/improving-skill-creator-test-measure-and-refine-agent-skills | 1차 |
| 실제 실패에서 뽑은 20~50개로 시작한다. capability eval 은 통과율이 낮고, 회귀 eval 은 100%에 가깝다. 높은 통과율이면 회귀로 졸업시킨다. 에이전트를 바꿀 때마다, 모델을 올릴 때마다 CI 에서 돌린다. 포화는 정의만 하고 은퇴 지시는 없다 | Grace 외, Anthropic | 2026-01-09 | https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents | 1차 |
| 좋은 eval 은 최고 모델에서도 100%보다 한참 아래다. 기준선이 95% 이상이면 경고한다. 늘 실패하는 사례는 고치거나 지운다. 노이즈가 가장 작은 개선보다 작아야 한다 | Lance Martin, Anthropic | 2026-09-28 | https://claude.dev/blog/automating-eval-design-and-hillclimbing/ | 1차 |
| 발견한 오류에만 평가자를 쓴다. 자동 평가자는 프롬프트를 고쳐도 남는 실패에만 둔다 | Hamel Husain·Shreya Shankar FAQ | 페이지 표기 2026-09-18 | https://hamel.dev/blog/posts/evals-faq/ | 1차 |
| 포화되면 은퇴시키거나 덜 자주 돌린다. 비쌀수록 큰 이득이 필요하다. 모두 통과하는 중간 비용 채점은 은퇴시키거나 2주마다 돌린다 | 같음 | 2026-09-27 | https://hamel.dev/blog/posts/evals-faq/how-often-should-i-run-my-evals.html | 1차 |
| 다 통과하면 그 eval 은 덜 쓸모 있다는 신호다. 비싼 LLM 채점부터 걷어낸다. 그래도 단위 테스트처럼 다시 돌아온 버그를 잡는다 | 같음 | 2026-09-15 | https://hamel.dev/blog/posts/evals-faq/what-should-i-do-when-my-gold-eval-dataset-becomes-stale.html | 1차 |
| eval 은 유지 비용이 드니 다 재지 않는다. 오류 발견으로 추적할 실패만 고른다 | Hamel·Shreya(Lenny's) | 2026-09-22 | https://lennysnewsletter.com/p/advanced-evals-how-to-find-and-fix | 1차(유료벽이라 앞부분만) |
| 설정을 바꾸면 바로 평가한다. 합성 결함만 있으면 실제 샘플을 더한다 | Eugene Yan | 2025-11-23 | https://eugeneyan.com/writing/product-evals/ | 1차 |
| 관련 경로가 바뀔 때만 eval 작업을 돌린다. 3회 다수결. 비용은 사례 × 샘플 × PR 수다 | OpenRouter | 2026-10-01 | https://openrouter.ai/blog/tutorials/how-to-gate-pull-requests-on-llm-evals-in-ci/ | 1차(업체) |

## 확인하지 못한 것

- 공식 문서 어디에도 포화된 사례를 지우라는 규칙은 없다. 바뀐 곳만 돌리라는 규칙도 없다.
- Eugene Yan 의 2026년 글 중 이 주제를 다룬 것, Shreya Shankar 가 혼자 쓴 2025~2026년 글은 찾지 못했다.
- Hamel FAQ 원본의 첫 게시일, `skill-creator`의 마지막 커밋 날짜, Lenny's 글의 유료벽 뒷부분은 확인하지 못했다.

## 규칙 제안 (보고 그대로)

1. **만들 때:** 실제로 본 실패(세션, 리뷰가 놓친 것, 기준선 실행)가 있고, 그 실패를 막는 글이 플러그인에 있을 때만 사례를 만든다. 사례에는 재는 파일과 태그를 적는다.
2. **돌릴 때(범위):** 요청이 없으면 바뀐 파일에 닿는 사례만 `--case`나 `--tag`로 돌린다. 전체는 모델이 바뀌었을 때와 사용자가 요청할 때만 돌린다.
3. **반복 수와 기준선:** 평소에는 `--ablation none --runs 3`, 고치는 동안에는 `--runs 1`. `with-without`은 덜어낼지, 문구를 바꿀지 정할 때만 켜고 그때는 5회 이상. 두 판의 차이가 노이즈보다 클 때만 결정한다.
4. **지울 때:** 두 판이 늘 만점이라 Δ가 없거나, 늘 실패하거나, 재던 글이 플러그인에서 사라진 사례는 지운다. 회귀 보호용으로 남길 사례는 README 표에 남기는 이유를 적고 모델이 바뀔 때만 돌린다.
5. **결과를 남기는 곳:** 원시 결과는 `.claude/.local/`에, 결정을 바꾼 숫자만 백로그 항목이나 `docs/backlog/references/`에 한 줄로. 돌릴 때는 `--max-cost-usd`로 상한을 둔다.
