---
id: '023'
title: 플러그인 파일 읽기를 세션 기록으로 센다
status: To Do
labels: [fix]
priority: high
dependencies: []
created_date: 2026-12-03
updated_date: 2026-12-03
---

## Description

018 에서 둔 사용 기록 훅(`plugins/workflow/hooks/log-read.sh`)은 Read·Skill 도구만 남긴다. 그런데 세션은 플러그인 파일을 대부분 Bash `cat`으로 읽는다. 그래서 실제로 읽힌 원칙·플레이북·no-comments 가 기록에는 0으로 남는다.

- 2026-12-01 이후 todak 항목 넷의 세션 기록을 보면 원칙 3개(011 하위 에이전트), feature 플레이북(011, 013), deslop·no-comments(010~012)가 읽혔다. 같은 기간 훅 기록 93줄에는 이 파일들이 하나도 없다.
- 019 는 이 기록으로 지울 것을 정하게 되어 있다. 이대로 하면 읽힌 것을 안 읽혔다고 보고 지운다.
- 세션 기록(`~/.claude/projects/*/*.jsonl`)에는 도구와 상관없이 모든 읽기가 남는다. 지난 세션도 남아 있어 거슬러 셀 수 있다.

그래서 세션 기록에서 세는 스크립트를 두고, 고장 난 훅을 지운다. 019 는 이 스크립트로 센 기록이 쌓인 뒤에 한다.

근거: `docs/backlog/references/2026-12-02-workflow-다이어트-2.md`(후보 A), 조사 노트 `docs/backlog/references/research_notes/2026-12-02-workflow-다이어트-2/`(`안쪽.md` A1-2, `transcript-reads-by-file.md`, `usage.tsv`).

가정:

- 백로그 규칙상 019 는 더 큰 번호인 이 항목을 `dependencies`에 적을 수 없다. 그래서 019 의 Description 에 "023 뒤에 한다"를 글로 적었다.
- 기존 기록 파일 `~/.claude/workflow-usage.tsv`는 사용자 폴더에 있어 이 항목이 지우지 않는다. 지워도 된다고 알린다.

이번에 빼는 것: 무엇을 지울지 정하기(019), 이름만 대는 원칙 문제와 검증 스킬 다섯의 판단(019 에서 본다).

## Acceptance Criteria

<!-- AC:BEGIN -->

- [ ] #1 기간과 프로젝트를 주고 스크립트를 돌리면, 플러그인 파일(원칙, 플레이북, 스킬, 참조)마다 읽힌 횟수와 항목(브랜치)이 나온다. Read 도구, 파일을 여는 Bash(`cat`·`sed`·`head`·`tail`), 하위 에이전트 기록을 세고, 스크립트 실행·`ls`·`wc`는 세지 않는다
- [ ] #2 시나리오 테스트가 검증 명령에서 돈다. 변수로 만든 경로, 하위 에이전트 기록, 워크트리 세션 폴더, 판 번호가 다른 설치본 경로, 세지 않는 명령을 검사한다
- [ ] #3 그 스크립트로 2026-12-01 이후 todak 기록을 센 결과에, 이미 확인한 읽기(011 의 원칙 3개, feature 플레이북)가 나온다
- [ ] #4 `hooks/log-read.sh`, `hooks.json`의 PostToolUse, `scripts/test-log-read.sh`가 없다. README 두 개에 사용 기록 훅 문구가 없다
- [ ] #5 019 의 AC #1 이 이 스크립트로 센 표를 가리키고, AC #6(훅을 남길지)이 빠졌다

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
