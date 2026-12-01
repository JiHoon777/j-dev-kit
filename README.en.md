# j-dev-kit

[한국어](README.md) | **English**

> Translation of README.md. The Korean README is the source.

A Claude Code plugin that turns a task into a backlog item (`/backlog`) and then implements it, reviews it, and merges it (`/start`). It asks only what is truly needed, and for the rest it goes to the end while writing what it decided and why into the item file.

```mermaid
flowchart LR
  C["/backlog<br/>task → item file"] --> S["/start 001<br/>implement → verify → review → merge"]
  D["/start task<br/>right away, no item"] --> S
```

No need to memorize the commands. Say "put this in the backlog" or "start 001" and Claude invokes it on its own. If you want to know how to use it, ask `/kit-help`.

## Plugins

| Plugin | What it does |
| --- | --- |
| `workflow` | The `/backlog` and `/start` loop, stack checks (frontend, server), principles, skills and playbooks, model settings, and the verify hook |

There is one plugin. It has no dependency plugins. Stack checks run only when they apply to the project.

## Stacks

`workflow` runs the same loop in every project. The checks that differ per project (framework rules, migrations, screen verification) belong to stack check skills. `/start` calls the start checks before implementation and the end checks before the review. If CLAUDE.md has a `stack:` line, it calls only the checks named there, and none for `stack: 없음` (none). A check it calls runs only when the item touches its area; otherwise it drops out as "not applicable".

```mermaid
flowchart LR
  subgraph wf["workflow"]
    S["/start<br/>calls the start checks and the end checks"]
  end
  subgraph stack["Stack checks · only when they apply"]
    F["frontend<br/>Svelte · React · screens"]
    V["server<br/>Node server · Supabase"]
  end
  wf --> stack
```

| Stack | Runs when | Start check | End check |
| --- | --- | --- | --- |
| frontend | package.json has a framework such as react or svelte | Gives the framework rules. Makes mockups for a new screen. Verifies in the browser when the UI changes | Checks for leftover debug code and the lockfile. `frontend-reviewer` reviews, and `design-reviewer` too when a screen changed |
| server | There are Node server dependencies or Supabase | Gives the transaction and migration rules. Blocks commands that change a remote database | Checks for missing migrations and config keys. `api-reviewer` and `supabase-reviewer` review |

The `stack:` line in CLAUDE.md sets which stacks run (for example `stack: frontend, server`, or `stack: 없음` (none) if there are none). Without the line, every check is called and decides from the code. Supabase is covered by the server check even if you only call it from the frontend.

## Quick start

**1. Install**

```bash
claude plugin marketplace add JiHoon777/j-dev-kit --scope project
claude plugin install workflow@j-dev-kit --scope project
```

**2. Set up**

```
/kit-setup
```

It asks which model and effort each role uses, how to merge, and which checkpoints to turn on, and writes them to `.claude/workflow.json`. If the project CLAUDE.md has no work settings, it finds them and asks whether to add them. You can also write them yourself. It looks at the project's stack and installs the official skills and plugins that fit it ("Nice-to-have plugins"), without asking. To keep one from being installed, write `- 공식 스킬 설치 안 함: <name>` (official skills not installed) in the work settings section of CLAUDE.md, the `## Work settings` section shown below. The names are `frontend-design`, `chrome-devtools-mcp`, `modern-web-guidance`, `typescript-lsp`, `svelte`, `react`, `react-router`, `supabase`. Installs happen only here. `/start` does not install them. It only says so when the official Svelte, React, React Router or Supabase skills are missing.

```markdown
## Work settings
- stack: frontend, server
- base branch: main
- verify command: pnpm verify
- document language: English
```

For `stack:`, see [Stacks](#stacks) above. The superpowers plugin is not used. If it is on, turn it off. Left on, superpowers cuts into the planning step.

**3. Use it**

```
/backlog Add a login screen               # make the item docs/backlog/001-….md
/start 001                                # in a new worktree: implement → verify → review → merge
/start Fix the login button label         # right away in this session, no item
/kit-help What do I run before a commit?  # ask how to use it
```

## More

<details>
<summary>What /backlog and /start do</summary>

```
/backlog --survey Reduce frequent errors logs/  # research the repo and the outside, show item candidates as a report
```

- **What it asks:** only five things. Work that cannot be undone or that goes outside (merging, pushing to the base or a deploy branch, deleting, a remote DB, deploying), work that changes settings outside the project or shared settings (CLAUDE.md), product or taste decisions that code or a run cannot settle, choosing what to do, and states that could lose work. It decides the rest and writes it into the item file as `decision — reason — cost if wrong`. It does not get the plan approved. If you say "let me see the plan", it shows the plan and waits. If you turn on checkpoints in the settings, it also stops at those points (see "Checkpoint setting" below).
- **Sessions:** `/backlog` and `/start` work in the session that called them. They do not open sub-sessions. `/start` pulls the base branch up to date and moves into a new worktree off it (on a `w/<item>` branch).
- **/start <task>:** given words that are not a backlog item, it does not create an item and does the work right away in this session. In the first message it restates the goal, the smallest change, and the condition for calling it done, then goes on. Verification and the last message are the same, and the review is sized to the change.
- **/backlog:** shows the full Acceptance Criteria of the item draft and gets approval. It is the only contract a person checks before implementation.
- **/backlog --survey:** splits the goal into research questions and researches the repository and the outside (official docs, issues, precedents, practitioners' writing) with subagents in parallel. The collector agent has only read and web tools and note writing; the judge agent has only read and web tools. It shows the candidates a judge agent filtered, together with draft ACs, and writes only the ones picked. The report is committed to `docs/backlog/references/`. To leave out the outside, `--internal`.
- **/start:** baseline verification → stack checks → restating the goal and picking a playbook → pre-start questions (once, only when there are any) → implementation → cleanup (deslop, once at the end) → verification → review (`code-review`, plus `security-review` and stack reviewers when needed) → one judge agent judges the ACs and the review findings together → fixing, without asking, the valid 🔴 and 🟡 findings → one last message → merge. Called on a work branch that already exists, it continues from the step that remains.
- **Last message:** asks every remaining decision at once: the findings for a person to decide, the "later" candidates, and how to merge. Each decision comes with a recommendation, the evidence, and the risk. The base branch is pushed only on request.
- **Judgment:** Acceptance Criteria are checked off only with command output or a judge agent other than the implementing session. Each pass carries how it was checked: by running it, by a test, or by reading only. The last message counts the read-only passes. If the same AC still fails after three fixes, it stops and hands over. A new test that passes without the fixed code is flagged as 🟡.
- **Running to the end:** say "run it to the end" or "I'm stepping away" and it does not stop. It asks only about the merge and work that cannot be undone, decides the other questions and the checkpoints you turned on by its recommendation, and collects them in the last message.
- **Subagent rules:** every time an agent is launched, the first line of its brief has it read the rules file (`start/references/worker.md`). The bar in the brief is the whole bar, the agent does not ask a person, and it reports what it chose and why.
- **Principles, skills, playbooks:** the `start` skill has a "when → what" index, and each body is its own skill, read when it is used. They do not fire on their own, and you can invoke them directly, as in `/architect`, `/how` or `/deslop`. There are 24 principles, 16 skills (architect, figure-it-out, blast-radius, how, why, creating a verification skill, control-ui, deslop, no-comments and others), and 8 playbooks (investigation, feature, bug-fix, refactoring, prototype, perf-issue, hillclimb, opening-a-pr). For an item no playbook fits, figure-it-out designs the steps for that work. They were brought in from [pstack](https://github.com/cursor/plugins/tree/main/pstack) and [cursor-team-kit](https://github.com/cursor/plugins/tree/main/cursor-team-kit).
- **Merge setting:** written as `merge` in `.claude/workflow.json` (project) or `~/.claude/workflow.json` (user). `local` merges into the base branch locally and pushes. `pr` opens a PR that targets the base branch. `/kit-setup` asks and writes it. Once set, `/start` does not ask how to merge at the end; it asks only whether to merge that way. Without it, `/start` asks how.
- **Checkpoint setting:** list the points where `/start` stops for your check as `checkpoints` in the same file (for example `["plan", "review"]`). `plan` is after the plan is written and before implementation, `implement` is after implementation and verification and before review, `review` is after the review findings are judged and before fixing (only when there is something to fix), and `decisions` is right before deciding something that is costly if wrong. At a checkpoint you answer with proceed, say what to change, run to the end, or stop here. For work on a backlog item, if you stop there, `/start` shows that checkpoint again when you continue. Without the key, or with an empty list, it stops only at the pre-start questions and the last message, as before. The project file's key wins when it is there; otherwise the user file's is used. `/kit-setup` asks and writes it.
- **Model settings:** the model and effort that subagents use are written for two roles (`judgment`: implementation, review, judging; `mechanical`: mechanical fixes and exploration) in `.claude/workflow.json` (project) or `~/.claude/workflow.json` (user). `/kit-setup` asks and writes them. Without a file, the defaults match pstack's. Both run on Opus: `judgment` at effort `xhigh`, `mechanical` at `high`. Fable runs only when you name it for the task or Opus has failed the same brief twice. The main session's model is set by `model` and `effortLevel` in the Claude Code settings, and `/kit-setup` can write those keys too.
- **/kit-help:** ask what to use when. It gives the answer and one command line to send, and does not start work.

</details>

<details>
<summary>What runs on its own (verify hook, ports, worktrees, design)</summary>

- **Verify hook:** on a `w/` branch, when the item's Definition of Done is checked and Claude stops, it runs the `verify command:` from the base branch's CLAUDE.md. On failure it sends Claude back with the output. It does not run again while the code is unchanged. It waits up to 30 minutes. On Windows it needs Git Bash.
- **Usage log:** each time a skill, principle, or playbook file of the plugin is read, or a `workflow:` skill is called, one line (date, repository, branch, file) goes to `~/.claude/workflow-usage.tsv`. It shows what is really used, so what to cut can be decided from data. Nothing is written into the repository.
- **Ports:** with `- 웹 포트: 5000` (web port) and `- 서버 포트: 6000` (server port) under `## 작업 설정` (work settings) in CLAUDE.md, each item uses `base port + item number` (item 007 → 5007, 6007). Ports in use are skipped by going up by 1. If you work on several projects together, keep base ports 1000 apart per project (for example A on 5000 and 6000, B on 7000 and 8000).
- **Worktrees:** if a worktree is created inside the repository (for example `.claude/worktrees/`), leave that folder out of test and lint settings. For a worktree `/start` made, after the merge, close the session and remove it from the base folder with `git worktree remove <path>` and `git branch -d w/<name>`.
- **Browser check (frontend):** when the UI changes, the `frontend-evaluator` agent, not the implementing session, judges each AC on the running screen.
- **Verification skill and feature map:** if the project has no set way to drive the real app and check it, `/start` asks once per project whether to create the project skill `verify-<app>` (launch, check, drive, evidence, cleanup, and a feature map). When there is one, the screen check and the AC judgment follow that map.
- **Design (frontend):** for an item that adds or redesigns a screen, `/start` makes 3 mockups on the design canvas before planning and writes the chosen one into the plan. For a UI item with no `DESIGN.md`, it asks whether to make one (to opt out, `- DESIGN.md: 안 씀`). Saying "make mockups for the login screen" without an item also runs `ui-design`.

</details>

<details>
<summary>Nice-to-have plugins</summary>

| Plugin / skill | Install |
| --- | --- |
| frontend-design (invoked when designing a new screen) | `/plugin install frontend-design@anthropic-plugin-directory` |
| typescript-lsp | `/plugin install typescript-lsp@anthropic-plugin-directory` |
| Official Svelte | `/plugin marketplace add sveltejs/ai-tools`, `/plugin install svelte@svelte` |
| Chrome DevTools | `/plugin marketplace add ChromeDevTools/chrome-devtools-mcp`, `/plugin install chrome-devtools-mcp@chrome-devtools-plugins` |
| modern-web-guidance | `/plugin marketplace add GoogleChrome/modern-web-guidance`, `/plugin install modern-web-guidance@googlechrome` |
| React (Vercel react-best-practices, composition-patterns) | `npx -y skills@1.7.5 add vercel-labs/agent-skills --skill vercel-react-best-practices --skill vercel-composition-patterns -a claude-code` |
| React Router | `npx -y skills@1.7.5 add https://github.com/remix-run/react-router --skill react-router -a claude-code` |
| Next.js docs | On 16.3 or later `next dev` writes `AGENTS.md`. Below that, `npx @next/codemod@canary agents-md` |
| Official Supabase | `/plugin install supabase@anthropic-plugin-directory` (turn off its bundled MCP in `/mcp`) |

</details>

<details>
<summary>Troubleshooting</summary>

| Symptom | Fix |
| --- | --- |
| `/start` or `/backlog` is not available | Check the version and status of workflow in `claude plugin list`. If it is old or "failed to load", run the two commands under "Updating" below. The marketplace is not refetched on its own. |
| An old plugin (`frontend`, `server`, `supabase`, `architecture`, `design` `@j-dev-kit`) cannot be found | All were merged into `workflow` or removed. Remove them from `enabledPlugins` in the project's `.claude/settings.json`. |
| The verify command runs when Claude stops | That is the verify hook. It runs only when the item's Definition of Done is checked and the code changed since the last pass. Without a `verify command:` line in CLAUDE.md it does not run. |
| No stack checks run | That stack is missing from `stack:` in CLAUDE.md (`stack: 없음`, none), or the code has no framework. |

</details>

<details>
<summary>Updating and contributing</summary>

```bash
claude plugin marketplace update j-dev-kit
claude plugin update workflow@j-dev-kit --scope project
```

Then open a new session. If a plugin's `version` is unchanged, the update is not picked up.

```
plugins/workflow/skills/backlog/    SKILL.md + references/survey.md + scripts/next-number.sh
plugins/workflow/skills/start/      SKILL.md (asking criteria, index) + references/procedure.md, settings.md, checkpoints.md, worker.md + playbooks/ (8) + scripts/make-worktree.sh, branch-state.sh, pick-port.sh, base-tests.sh
plugins/workflow/skills/<skill>/    the 16 skills the index points to (architect, how, why, deslop and more). You can also invoke them directly (`/architect`)
plugins/workflow/skills/principle-*/  the 24 principles
plugins/workflow/THIRD_PARTY_NOTICES.md  copyright notices for the imported texts (pstack, cursor-team-kit)
plugins/workflow/skills/kit-setup/, kit-help/   setup and help
plugins/workflow/skills/frontend-{start,end}-check/ (scripts/dev-server.sh, diff-check.sh), ui-design/   frontend checks and mockups
plugins/workflow/skills/server-{start,end}-check/ (scripts/config-check.sh)   server and Supabase checks
plugins/workflow/agents/            frontend-reviewer.md, design-reviewer.md, frontend-evaluator.md, api-reviewer.md, supabase-reviewer.md, survey-collector.md, survey-judge.md, comment-sicko.md
plugins/workflow/hooks/             hooks.json, verify-on-stop.sh (Stop hook), log-read.sh (usage log)
plugins/workflow/evals/             7 eval cases and their README
scripts/check-repo-rules.sh         repository rule check
scripts/test-*.sh                   scenario tests for the check script, the verify hook and the plugin scripts
```

- The plugin text is Korean only. When you change `README.md`, update `README.en.md` to match.
- To add a stack, add `<stack>-start-check` and `<stack>-end-check` skills under `plugins/workflow/skills/`. `start` also finds and calls skills that another plugin provides under the same naming rule.
- Bump `version` in the changed plugin's `plugin.json`, run the verify command (`claude plugin validate . && bash scripts/check-repo-rules.sh`), then push.
- The check script fails when: a `SKILL.md` is over 20,000 bytes or the `start` procedure file is over its set limit; some text points to a skill or command that does not exist; a plugin's description differs between `plugin.json` and `marketplace.json`; a plugin is missing from the table in either README; a changed plugin kept or lowered its `version`; the `port_open` bodies in `pick-port.sh` and `dev-server.sh` differ; or a script changed since `main` has no paired test `scripts/test-<name>.sh` or that test fails. A test that runs past `CHECK_TESTS_TIMEOUT` seconds (default 540) is stopped and fails.

</details>

<details>
<summary>Sources</summary>

[Backlog.md](https://github.com/MrLesk/Backlog.md) item format, [pstack](https://github.com/cursor/plugins/tree/main/pstack) (asking criteria, the shape of the index, 24 principles, skills and playbooks, the last-message format, test rules), [cursor-team-kit](https://github.com/cursor/plugins/tree/main/cursor-team-kit) (control-ui, control-cli, deslop, verify-this, fix-merge-conflicts), [spec-kit](https://github.com/github/spec-kit) (at most 3 questions), [compound-engineering](https://github.com/EveryInc/compound-engineering-plugin) (planning sized to the task), [andrej-karpathy-skills](https://github.com/multica-ai/andrej-karpathy-skills), Claude Code built-in `code-review`, `security-review`, OWASP API Security Top 10, [supabase/agent-skills](https://github.com/supabase/agent-skills), Anthropic [Skill authoring best practices](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices).

Verify hook, `frontend-evaluator`, `design-reviewer`: Claude Code [hooks](https://code.claude.com/docs/en/hooks.md) (rules that must hold go in hooks, not instructions), Anthropic [harness design](https://www.anthropic.com/engineering/harness-design-long-running-apps) (an evaluator kept apart from the builder uses the running app itself).

Practitioners' tools and steps, outside judging, trimming with evals, survey: the Felix Rieseberg talk ([video](https://youtu.be/D-SVFneJ_Nk)), Lauren Tan ([video](https://www.youtube.com/watch?v=MN9dGgmLyso), grouping related reports and reproducing them), Satya Nadella ([video](https://www.youtube.com/watch?v=0NE89Nzfk20), keep evals and re-measure when the model changes). How the survey researches: Anthropic [multi-agent research system](https://www.anthropic.com/engineering/multi-agent-research-system) (parallel gathering per angle, primary sources), Hamel Husain [error analysis](https://hamel.dev/blog/posts/evals-faq/why-is-error-analysis-so-important-in-llm-evals-and-how-is-it-performed.html) (notes → categories → counts → saturation), Teresa Torres [opportunity solution trees](https://www.producttalk.org/ai-opportunity-solution-trees/) (candidates as problems or needs), Claude Code `/dedupe` (filtering separately).

`ui-design` and `design-reviewer`: [Google DESIGN.md](https://github.com/google-labs-code/design.md), WCAG 2.2, Claude Code [artifacts](https://code.claude.com/docs/en/artifacts.md). Ideas borrowed from: [emilkowalski/skills](https://github.com/emilkowalski/skills) `prototype` (name and axis, 3–5 mockups, stop until the user picks), [impeccable](https://github.com/pbakaus/impeccable) (axis list, identity lock), [gstack](https://github.com/garrytan/gstack) `design-shotgun` (headline swap test), [OneRedOak/claude-code-workflows](https://github.com/OneRedOak/claude-code-workflows) `design-review` (live review per width).

</details>
