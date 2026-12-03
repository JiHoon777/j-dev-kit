# 플러그인 파일을 어떤 도구로든 읽은 횟수 (세션 기록, 2026-12-01 ~ 12-02)
센 방법: todak·j-dev-kit 세션 기록(*.jsonl, 하위 에이전트 포함)에서 tool_use 의 Read file_path 와 Bash command 에 든 플러그인 설치본 경로(~/.claude/plugins/cache/j-dev-kit/workflow/<판>/) 아래 파일을 뽑는다. 쓰기·편집은 빼고, Bash 는 cat/sed/head/tail/wc/grep 이 든 명령만 읽기로 센다. j-dev-kit 저장소 작업 폴더의 plugins/workflow 를 읽은 것(플러그인 개발)은 세지 않는다. 같은 메시지 안 같은 파일은 1번.

| 프로젝트 | 파일 | 횟수 | 도구 | 브랜치 |
| --- | --- | --- | --- | --- |
| j-dev-kit | skills/start/references/worker.md | 19 | Read 18, Bash 1 | main, w/022-feat-start-checkpoints |
| j-dev-kit | skills/backlog/references/survey.md | 2 | Read 1, Bash 1 | main |
| j-dev-kit | skills/backlog | 1 | Bash 1 | main |
| j-dev-kit | skills/backlog/scripts/next-number.sh | 1 | Bash 1 | main |
| j-dev-kit | skills/start/playbooks/feature.md | 1 | Bash 1 | w/022-feat-start-checkpoints |
| todak | skills/start/references/worker.md | 33 | Bash 1, Read 32 | w/011-feat-vocabulary-parser-sample-documents, w/012-feat-screens, w/013-content-first-content-production |
| todak | skills/start/scripts/base-tests.sh | 5 | Bash 5 | w/011-feat-vocabulary-parser-sample-documents, w/012-feat-screens |
| todak | skills/no-comments/SKILL.md | 4 | Bash 4 | w/011-feat-vocabulary-parser-sample-documents, w/012-feat-screens |
| todak | skills/frontend-start-check/references/svelte.md | 3 | Read 3 | w/011-feat-vocabulary-parser-sample-documents, w/012-feat-screens, w/013-content-first-content-production |
| todak | skills/start/references/procedure.md | 3 | Read 3 | main, w/012-feat-screens |
| todak | skills/start/references/settings.md | 3 | Read 1, Bash 2 | main, w/012-feat-screens, w/013-content-first-content-production |
| todak | skills/start/scripts/branch-state.sh | 3 | Bash 3 | main, w/012-feat-screens |
| todak | skills/frontend-end-check/references/svelte.md | 2 | Read 1, Bash 1 | w/011-feat-vocabulary-parser-sample-documents, w/012-feat-screens |
| todak | skills/server-end-check/scripts/config-check.sh | 2 | Bash 2 | w/011-feat-vocabulary-parser-sample-documents, w/012-feat-screens |
| todak | skills/start/playbooks/feature.md | 2 | Bash 2 | w/011-feat-vocabulary-parser-sample-documents, w/013-content-first-content-production |
| todak | skills/start/scripts/make-worktree.sh | 2 | Bash 2 | main, w/012-feat-screens |
| todak | skills/start/scripts/pick-port.sh | 2 | Bash 2 | w/011-feat-vocabulary-parser-sample-documents, w/012-feat-screens |
| todak | skills/why/SKILL.md | 2 | Read 2 | w/011-feat-vocabulary-parser-sample-documents, w/012-feat-screens |
| todak | skills/deslop/SKILL.md | 1 | Bash 1 | w/011-feat-vocabulary-parser-sample-documents |
| todak | skills/explain-plainly/SKILL.md | 1 | Bash 1 | w/011-feat-vocabulary-parser-sample-documents |
| todak | skills/figure-it-out/SKILL.md | 1 | Bash 1 | w/013-content-first-content-production |
| todak | skills/frontend-end-check/scripts/diff-check.sh | 1 | Bash 1 | w/011-feat-vocabulary-parser-sample-documents |
| todak | skills/no-comments | 1 | Bash 1 | w/012-feat-screens |
| todak | skills/start/SKILL.md | 1 | Bash 1 | w/011-feat-vocabulary-parser-sample-documents |

## 변수로 경로를 만든 Bash 읽기까지 (낱말로 셈)

센 방법: todak 세션 기록의 Bash 명령 가운데 cat/sed/head 가 들고 플러그인 설치본 경로나 `$D` 같은 변수를 쓴 명령에서 원칙(principle-*), 플레이북 이름(playbooks/<이름> 또는 for 목록), 스킬 이름 낱말을 뽑는다. 명령 하나에 같은 이름은 1번.

- skill:no-comments: 6 (w/011-feat-vocabulary-parser-sample-documents, w/012-feat-screens)
- skill:backlog: 4 (main, w/011-feat-vocabulary-parser-sample-documents, w/012-feat-screens)
- playbook:feature: 2 (w/011-feat-vocabulary-parser-sample-documents, w/013-content-first-content-production)
- skill:deslop: 2 (w/011-feat-vocabulary-parser-sample-documents, w/012-feat-screens)
- skill:principle-laziness-protocol: 2 (w/011-feat-vocabulary-parser-sample-documents)
- skill:principle-make-operations-idempotent: 2 (w/011-feat-vocabulary-parser-sample-documents)
- skill:principle-test-behavior-not-implementation: 2 (w/011-feat-vocabulary-parser-sample-documents)
- skill:explain-plainly: 1 (w/011-feat-vocabulary-parser-sample-documents)
- skill:figure-it-out: 1 (w/013-content-first-content-production)
- skill:frontend-end-check: 1 (w/011-feat-vocabulary-parser-sample-documents)

원칙 24개 중 읽힌 것: 3개. 플레이북 8개 중 읽힌 것: 1개.
