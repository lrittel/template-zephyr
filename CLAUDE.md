# template-zephyr

<!--
  Starter file from template-agents (generate_claude_md). Copier never
  overwrites it on update, so fill it in and keep it current.
-->

The agent workflow (tickets, agents, git rules) is in `.claude/rules/agent-workflow.md`, which Claude Code loads automatically. This file describes the project itself. The agents rely on it for the layout, the commands, and the code conventions.

## Layout

- `copier.yml`: the questions, and the tasks that run after copying and updating.
- `template/`: the files of a generated project. Only `*.jinja` files are rendered; file names always are.
  - `template/.app-skeleton/`: what `just new-app` copies to `apps/` in a project.
- `scripts/test-update.sh`: checks that an update leaves `apps/` untouched.
- `test/`: the generated projects (ignored by Git). `create-test-projects` in the `Justfile` defines them.
- `run-copier.sh`, `flake.nix`: the `nix run` wrapper, and the dev shell.

## Commands

- `just check` generates the test projects, builds their apps and updates them. Run it before you consider work done. It downloads Zephyr and its SDK for each project, which takes several gigabytes and a while.
- `just create-test-projects`, `just run-test-project-builds` and `just run-test-project-updates` run its steps one at a time.
- All of them need Nix, direnv and the network, so run them outside the Claude Code sandbox.
- CI (`.github/workflows/test.yml`) runs the same steps, and also tests a project without the Nix flake.

## Conventions

- Commit messages: Conventional Commits, with `!` for changes that existing projects have to act on.
- Updates must never change `apps/` in a project.
- A new question or option needs to be covered by the test projects in the `Justfile` and by CI.
