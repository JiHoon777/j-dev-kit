# j-dev-kit

Claude Code 플러그인 마켓플레이스 저장소다. 내용은 마크다운 스킬·에이전트와 훅 스크립트이고, 앱 코드는 없다.

## 작업 설정
- stack: 없음
- 기준 브랜치: main
- 검증 명령: `claude plugin validate . && bash scripts/check-repo-rules.sh`
- 문서 언어: 한국어

## 저장소 규칙
- 플러그인 글은 한국어로만 둔다. 영어는 `README.en.md` 하나이고, `README.md`를 고치면 `README.en.md`도 맞춘다.
- 플러그인을 고치면 그 플러그인의 `plugin.json` `version`을 올린다. README 두 개와 `marketplace.json` 설명도 맞춘다.
- 백로그 항목이 근거로 삼는 조사 보고서와 리서치 노트는 `docs/backlog/references/`에 두고 커밋한다. 항목에는 그 경로를 적는다. 그 밖의 메모와 실행 결과는 `.claude/.local/`에 둔다(커밋하지 않는다).

## eval
근거: `docs/backlog/references/research_notes/2026-11-30-workflow-다이어트-진단/eval-운영.md`
- 돌리기 전에 그때그때 공식 문서(`claude plugin eval`, 스킬 작성 지침)와 실무 글을 서베이해 가장 싼 방법을 고른다.
- 요청이 없으면 작업 범위에 든 사례만 `--case`나 `--tag`로 돌린다. 사례 전부는 모델이 바뀔 때와 요청할 때만 돌린다.
- 평소에는 `--ablation none --runs 3`. 플러그인 없는 기준선(`with-without`)과 5회 이상은 무엇을 덜어낼지·문구를 바꿀지 정할 때만. `--max-cost-usd`로 상한을 둔다.
- 사례는 실제로 본 실패가 있고 그것을 막는 글이 플러그인에 있을 때만 만든다. 두 판을 가르지 못하는 사례(늘 같은 점수, 늘 만점, 늘 실패)와 재던 글이 사라진 사례는 지운다.
- 원시 결과는 `.claude/.local/`에, 결정을 바꾼 숫자만 항목에 한 줄로 남긴다.
