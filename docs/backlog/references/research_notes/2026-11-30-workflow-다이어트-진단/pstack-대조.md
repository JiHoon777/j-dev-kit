# 최신 pstack 원본과 우리 차용본 대조 (2026-11-30)

## 핵심 다섯 줄

1. 2026-11-26 이후 pstack 변경은 커밋 하나다. `4d5593e`(11-28, #1366, v0.15.49)가 `/statechart`에 Lean 4 증명 차트를 더했다. 진입 스킬 `poteto-mode` SKILL.md는 11-19, `worker.md`는 11-16이 마지막 변경이다. 플레이북 22개, 원칙 24개, 우리가 가져온 16개 스킬의 원본도 모두 11-19 이전이 마지막이다. 그래서 원본이 바뀌어 낡은 우리 파일은 0건이다.
2. pstack 규모: 스킬 59개(진입 1, 원칙 24, 그 밖 34), 플레이북 22개(49,409 B), 원칙 24개(21,696 B). `skills/` 아래 md는 90개 277,346 B다. 진입 스킬이 늘 싣는 분량은 SKILL.md 11,238 B(1,719단어)다.
3. 우리 start는 SKILL.md와 procedure.md를 늘 끝까지 읽으니 55,141 B다(영어판 53,806 B, 9,125단어). 영어판끼리 견주면 poteto-mode의 약 4.8배(바이트), 약 5.4배(단어)다. 절차가 늘 부르는 스택 점검 4개(20,302 B)와 settings.md(5,838 B)까지 치면 81,281 B다.
4. 가져온 것 대부분은 원본 단어를 90% 넘게 그대로 둔다. 크게 고친 것은 opening-a-pr, feature(필수 `arena` 단계를 바꿈), investigation, architect, no-comments, figure-it-out이다.
5. 안 가져온 것 중 최신판에서 분명히 커진 것은 `statechart` 하나다(md 13,027→24,153 B, scripts 3,306,307 B). `reframe`이 새로 생겼고(1,330 B), `setup-pstack`도 커졌다. 나머지는 11-16에 대부분 줄었다.

## 잰 방법

- **pstack 받기:** `gh`가 없어서 `git clone --filter=blob:none`과 sparse checkout으로 scratchpad에 받았다. 스크립트는 실행하지 않았다.
- **pstack 바이트:** `git ls-tree -r -l origin/main`의 blob 크기다. 작업 트리는 CRLF로 바뀌어 `wc -c`가 줄마다 1 B 크게 나오므로 쓰지 않았다.
- **우리 바이트:** `wc -c`(LF)로 쟀다. 한국어 원문 기준이고, 영어판은 `i18n/en/` 기준이라고 따로 밝혔다.
- **단어 유지율:** 원본 단어 가운데 우리 영어판에 그대로 남은 비율이다. 우리 `i18n/en/` 파일과 원본을 Python difflib로 단어열(소문자, frontmatter와 `> Source` 줄 제외)끼리 맞췄다. 한국어 원문을 원본과 직접 견주지는 않았다.
- **크기 변화:** 스냅샷 c742dd6(10-27), bf0c7cd^(11-14 직전), 2f87c85(11-16), 9e278fe(11-23), 4d5593e(지금)의 blob 크기를 견줬다.

## 대응표

| 우리 파일 | 대응 원본 | 상태 | 메모 |
|---|---|---|---|
| start/SKILL.md (16,913 B) | poteto-mode/SKILL.md (11,238 B) | 고침 | 원칙 색인 24줄은 거의 그대로다. Autonomy(697 B)는 묻는 기준과 설치 규칙(3,321 B)으로 커졌다. 모델 라우팅(Subagents 절, 2,984 B)은 settings.md로 옮겼다. 플레이북은 22개 중 7개만 나열한다 |
| start/references/procedure.md (38,228 B) | 없음 | 우리만 있음 | 원본에서는 Shipping, Babysit, worktree-cleanup, session-pickup 플레이북에 흩어진 일이다. 진입 스킬에는 없다 |
| start/references/settings.md | poteto-mode Subagents 절, setup-pstack | 우리만 있음 | 역할별 모델 기본값만 개념을 빌렸다 |
| start/references/worker.md | poteto-mode/worker.md (1,352 B) | 같음 | 유지율 0.97. PR 줄을 조건부로 바꿨고, CLAUDE.md가 먼저라는 한 줄을 더했다 |
| playbooks/bug-fix, refactoring, perf-issue, prototype, hillclimb | 같은 이름 | 고침(작게) | 유지율 0.86~0.98. 모델 slug, `tdd`, `interrogate`, Opening a PR을 start 절차로 바꿨다. hillclimb은 decision.tsv 대신 `.claude/.local/`에 기록한다 |
| playbooks/feature.md | feature.md | 고침 | 유지율 0.78. 원본의 필수 `arena`를 "architect로 두 안을 그리고, 쓰지 않은 에이전트가 리뷰"로 바꿨다. `interrogate`는 뺐다 |
| playbooks/investigation.md | investigation.md | 고침 | 단어 수가 264 대 145다. 항목 있는 조사와 없는 조사를 다루는 문단을 더했다 |
| playbooks/opening-a-pr.md | opening-a-pr.md (845 B) | 고침(크게) | 유지율 0.61. rebase, deslop, 쌓기, Origin CLI를 뺐다 |
| principle-* 24개 | principle-* 24개 | 같음 | 유지율 0.91~1.00. 원본 description의 규칙 문장을 본문 `**When:**`과 규칙으로 옮겼다. type-system은 typescript-best-practices 줄을 뺐다. 11-16에 짧아진 판을 기준으로 했다 |
| architect | architect (722 B) | 고침 | 큰 설계를 `arena`로 넘기던 갈래를 시제품 2~3개 견주기로 바꿨다 |
| how, why | 같은 이름 | 고침(작게) | description을 본문 When으로 옮겼다. how는 Explore 에이전트를 쓴다 |
| figure-it-out | 같은 이름 | 고침 | `arena`를 뺐다. 몇 시간짜리 실행 확인을 착수 전 질문으로 옮겼다. show-me-your-work의 기록 규칙을 흡수했다 |
| no-comments | 같은 이름 | 고침 | 단어 수가 610 대 396이다. 스냅샷, worker.md 지시, settings 역할을 더했다 |
| agents/comment-sicko | 같은 이름 | 같음 | 유지율 0.99 |
| blast-radius, benchmark-checklist, create-/maintain-verification-skill, unslop, technical-writing | 같은 이름 | 같음 | 유지율 0.97~1.00. 기능 지도 예시 3개는 1.00이다. blast-radius는 `arena` 대신 같은 모델 여럿을 쓴다 |
| control-ui, control-cli, deslop, verify-this, fix-merge-conflicts | cursor-team-kit의 같은 이름 | 같음 | 유지율 0.99~1.00. 원본 마지막 커밋은 02-17~05-28이고, 11월에는 커밋이 없다 |
| backlog, kit-setup, kit-help | setup-pstack, poteto-help가 비슷한 자리 | 우리만 있음 | |
| *-start-check, *-end-check, ui-design, 리뷰 에이전트 5개, survey-* | 없음 | 우리만 있음 | |
| (해당 없음) | — | 원본에서 바뀜/지움 | 0건이다. 우리 파일은 지워진 Orchestrate, reflect 하위 에이전트 같은 것을 가리키지 않는다(grep으로 확인) |

## 진입 스킬 대비 우리가 더 하는 일 (한국어 원문 바이트)

- **백로그 연동** 4,273 B: 항목 찾기 1,036, 이어 가기 776, 4단계 기록 1,357, 11단계 닫기 1,104. 여기에 "항목 없이 할 때"가 3,014 B다.
- **워크트리와 브랜치 상태** 3,980 B: 기준 맞추기 936, 상태 표 1,742, 워크트리 따기 1,302. 12단계 머지가 2,362 B다. 스크립트 make-worktree.sh 2,308 B, pick-port.sh 4,330 B가 따로 있다.
- **스택 점검:** 2단계 1,400 B, SKILL.md의 한 줄 428 B, 7단계 일부. 점검 스킬 본문은 20,302 B다.
- **AC 판정과 리뷰·판정 파이프라인** 10,839 B: 6단계 2,727, 7단계 2,640(base-tests 1,964), 8단계 1,950, 9단계 3,522. base-tests.sh는 7,524 B다.
- **마지막 메시지** 2,803 B, 설치 규칙 1,278 B.
- **Stop 훅:** verify-on-stop.sh 5,648 B와 hooks.json 540 B. 절차에서 4줄이 이 훅을 언급한다.
- pstack에 있고 우리에게 없는 것: 다른 회사 모델에게 두 번째 의견을 묻는 규칙, 패널 좌석(Fable, Gemini), "Writing the reply"의 문장 규칙. 문장 규칙은 우리 쪽에서 unslop에 맡긴다.

## 안 가져온 것의 크기 변화 (md 바이트, 10-27 → 지금)

- **statechart:** 12,816 → 24,153이다. Lean 4가 들어오면서 스크립트가 3.3 MB가 됐다. create-formal-verification-skill과 poteto-help가 이 스킬을 가리킨다.
- **setup-pstack:** 6,387 → 8,751. **reframe:** 11-23에 새로 생겼다(1,330).
- **줄어든 것:** babysit 7,594→1,798, multi-phase-plan 13,418→1,539, reflect 20,359→1,396, arena 5,598→4,601, poteto-mode SKILL.md 21,670→11,238.
- **그대로인 것:** swarm, interrogate, tdd, ketchup, show-me-your-work, 형식 검증 스킬 두 개.
- **참고:** 저장소에 Claude Code용 생성 트리 `harness/pstack/claude-code/`가 있다(10-16, #637). 그 트리의 poteto-mode는 어댑터 `docs/harness/claude-code.md`(6,020 B)를 세션마다 한 번 읽으라는 한 줄만 다르다(11,426 B). 11-26 보고서는 어댑터만 다루고 이 트리는 다루지 않았다.

## 저자·Cursor가 2026-11에 한 말

- **11월 커밋 메시지(1차 출처, clone에서 읽음):** 아래 PR URL은 커밋 메시지의 PR 번호로 만든 것이고, 페이지를 직접 열지는 않았다.
  - #1249(11-16): worker.md를 둔 이유를 적었다. 운영자의 규칙이 슬래시 명령으로만 뜨는 스킬에 있어서, 띄우는 에이전트 지시문의 첫 줄로 넘긴다는 것이다. 트리거 목록을 짧은 10줄로 줄이고 Orchestrate 플레이북을 지웠다. architect를 짧은 지시와 `arena` 갈래로 줄였다. reflect는 하위 에이전트 없는 파일 하나가 됐다. 기본 모델은 Opus 5.5 xhigh이고 Fable은 예외로만 쓰며, xhigh가 상한이다. https://github.com/cursor/plugins/pull/1249
  - #1236(11-14): sharpen이 실험으로 정할 수 있는 선택은 시제품으로 정하게 하고, 제품·취향 선택은 사용자에게 남긴다. https://github.com/cursor/plugins/pull/1236
  - #1324·#1326(11-23): reframe을 더했다. #1366(11-28): Lean 4를 더했다.
- **Lightcone 대담 "The Rise Of AI Coworkers"(2026-11-14):** 에이전트가 스스로 작업을 확인할 수 있게 되었다는 말과, 제품 맥락 없는 에이전트 리뷰는 과적합한다는 말이 나온다. 집계 사이트 요약으로만 봤고 원 영상은 확인하지 못했다. pstack 설계 이야기는 아니다. https://realalpha.app/people/lauren-tan/
- 11월에 @poteto가 X에 쓴 pstack 글이나 Cursor 블로그 글은 찾지 못했다. 같은 집계 사이트는 저자 소속을 "SpaceXAI"라고 적는데, 확인하지 못했다.

## 확인 못 한 것

- 11-26 사본이 정확히 어느 커밋인지는 확인하지 못했다. 날짜로 보면 9e278fe다(11-23과 11-28 사이에 pstack 커밋이 없다).
- 한국어 원문은 원본과 직접 견주지 않았다. 영어판이 한국어 원문과 같다고 놓고 견줬다.
- Lean 스크립트 본문은 읽지 않았다.
- PR 페이지 본문과 X 게시물은 열지 않았다.
