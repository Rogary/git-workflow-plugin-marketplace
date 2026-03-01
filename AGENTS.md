## Codex Git Flow Rules (Mandatory)

These rules are mandatory for Codex in this repository.

1. Before any file modification, ensure work is on a feature branch created from `main`.
2. Never edit, commit, or push directly on `main`, `master`, or `develop`.
3. Branch name must use prefix `codex/` and describe the task.
4. After changes are done, Codex must:
   - run relevant checks/tests;
   - create a Conventional Commit with `[agent: codex]` tag;
   - push the branch;
   - open a Pull Request targeting `main`.
5. If PR creation is blocked by missing credentials/tools, Codex must report the exact blocker and provide a direct compare URL.

## Operational Steps For Codex

- Start work:
  - `./scripts/codex-flow.sh start <task-slug>`
- Submit work:
  - `./scripts/codex-flow.sh submit "<commit-message>" "<pr-title>" "<pr-body>"`

Example:

```bash
./scripts/codex-flow.sh start enforce-git-flow
# ...edit files...
./scripts/codex-flow.sh submit \
  "chore(git): enforce codex branch-and-pr flow [agent: codex]" \
  "chore(git): enforce codex branch-and-pr flow" \
  "Add AGENTS.md policy and codex-flow automation script."
```
