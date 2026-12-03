# 명령 출력 (2026-12-02, main 2d0c2e3)

## find plugins/workflow -name "*.md" -not -path "*/evals/*" | xargs wc -c | sort -n
     800 plugins/workflow/skills/principle-exhaust-the-design-space/SKILL.md
     987 plugins/workflow/skills/principle-encode-lessons-in-structure/SKILL.md
    1028 plugins/workflow/skills/frontend-end-check/references/svelte.md
    1051 plugins/workflow/skills/principle-laziness-protocol/SKILL.md
    1052 plugins/workflow/skills/principle-prove-it-works/SKILL.md
    1086 plugins/workflow/skills/principle-redesign-from-first-principles/SKILL.md
    1087 plugins/workflow/skills/why/SKILL.md
    1097 plugins/workflow/skills/principle-guard-the-context-window/SKILL.md
    1103 plugins/workflow/skills/principle-migrate-callers-then-delete-legacy-apis/SKILL.md
    1248 plugins/workflow/skills/deslop/SKILL.md
    1300 plugins/workflow/skills/principle-boundary-discipline/SKILL.md
    1355 plugins/workflow/skills/principle-attack-the-premise/SKILL.md
    1446 plugins/workflow/skills/principle-never-block-on-the-human/SKILL.md
    1457 plugins/workflow/skills/principle-minimize-reader-load/SKILL.md
    1464 plugins/workflow/skills/start/references/worker.md
    1473 plugins/workflow/agents/survey-judge.md
    1505 plugins/workflow/skills/principle-outcome-oriented-execution/SKILL.md
    1515 plugins/workflow/skills/principle-subtract-before-you-add/SKILL.md
    1517 plugins/workflow/skills/architect/SKILL.md
    1553 plugins/workflow/skills/principle-model-the-domain/SKILL.md
    1556 plugins/workflow/skills/ui-design/references/system.md
    1566 plugins/workflow/skills/principle-foundational-thinking/SKILL.md
    1577 plugins/workflow/skills/principle-sequence-verifiable-units/SKILL.md
    1605 plugins/workflow/skills/fix-merge-conflicts/SKILL.md
    1613 plugins/workflow/skills/principle-make-operations-idempotent/SKILL.md
    1634 plugins/workflow/skills/principle-separate-before-serializing-shared-state/SKILL.md
    1693 plugins/workflow/skills/principle-fix-root-causes/SKILL.md
    1698 plugins/workflow/skills/principle-experience-first/SKILL.md
    1738 plugins/workflow/skills/frontend-start-check/references/react.md
    1742 plugins/workflow/skills/ui-design/SKILL.md
    1795 plugins/workflow/skills/principle-build-the-lever/SKILL.md
    1805 plugins/workflow/agents/survey-collector.md
    1837 plugins/workflow/skills/principle-type-system-discipline/SKILL.md
    1875 plugins/workflow/skills/start/playbooks/investigation.md
    1887 plugins/workflow/skills/frontend-start-check/references/svelte.md
    1918 plugins/workflow/skills/principle-explain-the-number/SKILL.md
    2037 plugins/workflow/skills/start/playbooks/opening-a-pr.md
    2053 plugins/workflow/skills/start/playbooks/perf-issue.md
    2055 plugins/workflow/skills/how/SKILL.md
    2243 plugins/workflow/skills/principle-test-behavior-not-implementation/SKILL.md
    2721 plugins/workflow/agents/frontend-evaluator.md
    3035 plugins/workflow/agents/design-reviewer.md
    3036 plugins/workflow/skills/start/references/checkpoints.md
    3116 plugins/workflow/skills/create-verification-skill/references/feature-map-example/README.md
    3117 plugins/workflow/agents/comment-sicko.md
    3189 plugins/workflow/skills/ui-design/references/mockup.md
    3221 plugins/workflow/skills/start/playbooks/feature.md
    3269 plugins/workflow/skills/start/playbooks/bug-fix.md
    3317 plugins/workflow/skills/start/playbooks/prototype.md
    3364 plugins/workflow/THIRD_PARTY_NOTICES.md
    3404 plugins/workflow/agents/supabase-reviewer.md
    3457 plugins/workflow/skills/create-verification-skill/references/feature-map-example/create-note.md
    3596 plugins/workflow/skills/server-start-check/SKILL.md
    3763 plugins/workflow/skills/verify-this/SKILL.md
    4066 plugins/workflow/agents/frontend-reviewer.md
    4162 plugins/workflow/skills/start/playbooks/refactoring.md
    4210 plugins/workflow/skills/create-verification-skill/references/feature-map-example/search.md
    4378 plugins/workflow/skills/explain-plainly/SKILL.md
    4640 plugins/workflow/skills/kit-help/SKILL.md
    4907 plugins/workflow/agents/api-reviewer.md
    5113 plugins/workflow/skills/unslop/SKILL.md
    5126 plugins/workflow/skills/no-comments/SKILL.md
    5204 plugins/workflow/skills/frontend-end-check/SKILL.md
    5260 plugins/workflow/skills/blast-radius/SKILL.md
    5264 plugins/workflow/skills/start/references/settings.md
    5369 plugins/workflow/skills/server-end-check/SKILL.md
    5437 plugins/workflow/skills/control-cli/SKILL.md
    5764 plugins/workflow/skills/figure-it-out/SKILL.md
    5964 plugins/workflow/skills/control-ui/SKILL.md
    5986 plugins/workflow/skills/start/playbooks/hillclimb.md
    6133 plugins/workflow/skills/frontend-start-check/SKILL.md
    6494 plugins/workflow/skills/benchmark-checklist/SKILL.md
    6538 plugins/workflow/skills/technical-writing/SKILL.md
    6736 plugins/workflow/skills/backlog/SKILL.md
    6814 plugins/workflow/skills/maintain-verification-skill/SKILL.md
    7728 plugins/workflow/skills/backlog/references/survey.md
    8525 plugins/workflow/skills/create-verification-skill/SKILL.md
   11547 plugins/workflow/skills/kit-setup/SKILL.md
   16340 plugins/workflow/skills/start/SKILL.md
   37736 plugins/workflow/skills/start/references/procedure.md
  302097 total

## 영역별 바이트
skills/start	   89760
skills/principle-	   34881
skills/start/playbooks	   25920
agents	   24528
skills/backlog	   14464
skills/kit-	   16187

## git log --oneline 2d0c2e3 이후 50개 (최근)
2d0c2e3 docs(backlog): 022 done
b1cdd7c chore(backlog): 022 줄인 판의 AC 판정
d534a33 refactor(start): 확인 지점을 AC 에 필요한 것만 남기고 줄인다 (022)
2421aaf fix(start): 3차 리뷰대로 멈출 때의 검증과 기록, decisions 질문을 고친다 (022)
cbcf7c4 fix(start): 2차 리뷰대로 이어 가기를 checkpoints.md 한 곳에 모으고 멈춤 기록을 고친다 (022)
6ca8e8c fix(start): 리뷰 지적대로 확인 지점의 기록, 이어 가기, 끈 뒤 동작을 고친다 (022)
abb3066 fix(kit-help): 너무 자주 묻을 때 켠 확인 지점을 끄는 법을 적는다 (022)
161fd47 chore(backlog): 022 마무리 점검과 AC #8·#10 판정
afb289c docs: README 두 개와 플러그인 설명에 확인 지점 설정을 적는다 (022)
116331d feat(kit-setup): 확인 지점을 켤지 함께 묻는다 (022)
fbb3141 feat(start): 절차의 지점마다 켠 확인 지점을 가리킨다 (022)
5298a6a feat(start): 설정으로 켜는 확인 지점의 규칙을 checkpoints.md 에 둔다 (022)
7ddcd8a chore(backlog): 022 start
844fb07 docs(backlog): 022 start 에 설정으로 켜는 확인 지점을 둔다
39e63ec feat(explain-plainly): 직접 부르면 앞의 답이나 준 주제를 다시 설명한다
50f8379 docs(backlog): 021 workflow 명령 지도를 GitHub Pages 로 배포한다
ab318e8 feat(workflow): 보고와 결정 질문을 쉽게 쓰는 explain-plainly 스킬을 더한다
72299b9 fix(start): 멈춤 목록의 "다른 사람에게 가는 메시지"를 구체적으로 쓴다
cc8167c fix(start): 강제 푸시는 기준·배포 브랜치로만 묻는다
bf57e0a docs(backlog): 020 done
c984fad fix(start): 멈춤 목록과 묻는 기준 1 에 강제 푸시와 다른 사람에게 가는 메시지를 함께 둔다
5026377 fix(start): 리뷰 지적 셋을 고친다
7e3fa7e docs(backlog): 020 eval 전후와 바깥 증거로 확인한 AC 를 적는다
f3dd5fe chore(scripts): 코드로 뜻이 보이는 주석을 지우고 020 근거를 적는다
621c6d7 refactor(scripts): 빈 perl 결과는 찍지 않아 루프의 빈 줄 가드를 뺀다
14dccf5 docs(backlog): 019 에 사용 기록 훅의 처분을 정하는 AC 를 더한다
ef4ec7b refactor(start): 매번 싣는 글에서 같은 규칙을 한 곳만 남긴다
82a505a fix(scripts): 워크트리 테스트가 경로를 표기가 아니라 같은 폴더인지로 본다
1a22d99 fix(scripts): perl 을 돌리지 못하면 저장소 규칙 검사가 실패한다
5e03fbf test(scripts): perl 이 없을 때 저장소 규칙 검사가 통과하는 것을 재현한다
9ad2515 chore(backlog): 020 start
58832db docs(backlog): 019 에 리뷰 후보 D 를 넣는다
68aabe4 docs(backlog): 2026-11-30 리뷰에서 미룬 후보를 메모로 남긴다
dad2dab docs(backlog): 020 /start 가 매번 싣는 글의 중복을 걷고 018 이 남긴 고장을 고친다
cdeda2b docs(backlog): 019 원칙·플레이북·가져온 스킬을 사용 기록과 기준선으로 정리한다
5d0c473 docs(backlog): 018 done
64d251c docs(backlog): 018 재판정과 리뷰 기록, AC·DoD 체크
e064974 fix(workflow): 없는 명령 검사를 perl 로 뽑아 놓치는 꼴과 잘못 잡는 꼴을 없앤다 (018)
5427ef1 fix(workflow): 1차 리뷰 판정의 🔴·🟡 를 고친다 (018)
9be2922 docs(backlog): 018 리뷰 준비 기록
ffbad21 chore(workflow): eval 규칙을 CLAUDE.md 에 적고, 두 판을 가르지 못하는 사례 넷을 지운다 (018)
93ec682 chore(workflow): 주석을 걷고 이름으로 드러내며, eval 은 변경이 닿는 사례만 돌린다 (018)
f229ae8 feat(workflow): 브랜치 상태 스크립트, 사용 기록 훅, 크기·없는 이름 검사를 더한다 (018)
59b9ed1 feat(workflow): 겹친 단계와 글을 줄인다 (018)
abecf54 chore(workflow): 번역본·낡은 제안함·결정에 쓰지 않는 eval 을 지운다 (018)
97659f8 chore(backlog): 018 start
57b21e7 docs(backlog): 018 #14 에서 저장소가 없을 때의 예외를 뺀다
54a9499 docs(backlog): 018 workflow 다이어트: 겹친 단계·번역본·eval 을 덜고, 무엇이 읽히는지 잰다
6794dab fix(workflow): 리뷰 원칙 파일과 그것을 쌓고 읽는 단계를 없앤다
150d99a fix(workflow): make-worktree.sh 가 .git/info/exclude 를 고치지 않는다

## 018 이후 커밋 수와 procedure.md 크기 변화
d534a33 2026-12-01    37736
2421aaf 2026-12-01    38078
cbcf7c4 2026-12-01    37930
6ca8e8c 2026-12-01    37987
fbb3141 2026-12-01    37638
ab318e8 2026-12-01    37083
ef4ec7b 2026-12-01    37086
5427ef1 2026-11-30    38505
59b9ed1 2026-11-30    38474

## grep PROCEDURE_MAX_BYTES scripts/check-repo-rules.sh
6:# 4. SKILL.md 가 20000 B 를 넘지 않는다. start 절차 파일이 PROCEDURE_MAX_BYTES 를 넘지 않는다.
91:PROCEDURE_MAX_BYTES=37736
96:elif size=$(($(wc -c < "$procedure"))) && [ "$size" -gt "$PROCEDURE_MAX_BYTES" ]; then
97:  echo "절차 파일이 상한을 넘는다: $procedure ($size B, 상한 $PROCEDURE_MAX_BYTES B). 줄이거나, 늘려야 하면 상한을 올리고 이유를 커밋 메시지에 적는다."

## ls hooks, cat hooks.json
{
  "description": "On a w/* work branch, when the item's Definition of Done is checked, run the base branch's verify command before Claude stops (waiting up to 30 minutes) and send it back if it fails, once per working-tree content, even after another Stop hook such as /goal has blocked. Each time Claude reads a file under this plugin's skills/ or invokes a workflow: skill, append a line (time, repository, branch, file or skill) to ~/.claude/workflow-usage.tsv.",
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "bash \"${CLAUDE_PLUGIN_ROOT}/hooks/verify-on-stop.sh\"",
            "timeout": 1800
          }
        ]
      }
    ],
    "PostToolUse": [
      {
        "matcher": "Read|Skill",
        "hooks": [
          {
            "type": "command",
            "command": "bash \"${CLAUDE_PLUGIN_ROOT}/hooks/log-read.sh\"",
            "async": true
          }
        ]
      }
    ]
  }
}

## disable-model-invocation 인 스킬 수
      42
## 전체 스킬 수
      50
## ~/.claude/workflow.json
{
  "merge": "local"
}
