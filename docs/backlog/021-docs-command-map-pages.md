---
id: '021'
title: workflow 명령 지도를 GitHub Pages 로 배포한다
status: To Do
labels: [docs]
priority: medium
dependencies: []
created_date: 2026-11-30
updated_date: 2026-11-30
---

## Description

workflow 플러그인의 명령 지도를 누구나 열 수 있는 GitHub Pages 사이트로 올린다. 원본은 아티팩트(https://claude.ai/artifact/81Hnm4FfMqYAcBLAV1QRfY)의 2026-11-30 버전 1 이다. 아티팩트는 비공개라 소유자만 열 수 있다. 플러그인을 쓰는 사람이 README 에서 바로 흐름을 보게 하려는 것이다.

- **원본 파일:** 이 기계에는 게시한 사본이 `.claude/.local/artifacts/workflow-command-map.html`에 있다. 이 사본은 커밋되지 않는다. 아티팩트는 게시할 때 doctype, charset, viewport, 기본 스타일을 덧씌우므로, 파일을 그대로 올리면 빠지는 것이 있다.
- **주소:** 저장소는 공개(public)이고 Pages 는 꺼져 있다. 2026-11-30 에 확인했고, 그때 `jihoon777.github.io/j-dev-kit/`는 404 였다. 기본 주소 `https://jihoon777.github.io/j-dev-kit/`를 쓴다고 가정한다.
- **언어:** 한국어만 둔다. CLAUDE.md 에 영어는 `README.en.md` 하나라고 되어 있다.
- **사람 승인:** Pages 를 켜는 저장소 설정과 main 푸시는 밖으로 나가는 일이라 `/start` 10단계에서 승인받는다. 이 기계에는 `gh`가 없다.

이번에 빼는 것:

- 플러그인이 바뀔 때 페이지를 맞추는 장치(검사, 자동 생성). 페이지에 기준 버전(0.21.0)과 날짜가 적혀 있다. 맞출 일이 생기면 따로 항목으로 만든다.
- 사용자 지정 도메인.

## Acceptance Criteria

<!-- AC:BEGIN -->

- [ ] #1 `https://jihoon777.github.io/j-dev-kit/`에서 명령 지도가 열린다. 내용이 아티팩트 버전 1 과 같고, 탭 넷(한눈에, /start 12단계, /backlog, 항목 파일)이 모두 열린다
- [ ] #2 그 주소에서 한글과 그림이 깨지지 않는다. 데스크톱 폭과 휴대폰 폭(375px)에서 본문이 가로로 넘치지 않고, 밝은 테마와 어두운 테마에서 글이 읽힌다
- [ ] #3 사이트는 저장소에 커밋된 HTML 에서 배포되고, main 에 푸시하면 다시 배포된다. 배포 기록이나 바뀐 페이지로 확인한다
- [ ] #4 사이트 주소로는 명령 지도만 열린다. `docs/backlog/`·`docs/done/`의 항목과 조사 자료는 열리지 않는다
- [ ] #5 `README.md`와 `README.en.md`에 사이트 링크가 있다

<!-- AC:END -->

## Definition of Done

<!-- DOD:BEGIN -->

- [ ] #1 `claude plugin validate . && bash scripts/check-repo-rules.sh` 통과
- [ ] #2 사이트를 브라우저에서 확인함

<!-- DOD:END -->

## Implementation Plan

만들 때는 비워 둔다. `/start`가 계획을 적는다.

## Implementation Notes

작업하며 알게 된 것, 계획에서 바뀐 것.

## Final Summary

`/start`가 쓴다: 바뀐 것, 리뷰에서 고친 것, 미룬 것, 그대로 둔 지적과 이유, 사용자가 바로잡은 것.
