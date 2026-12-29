# Global Agent Instructions

## Atlas: use CI for full-project validation

- On Atlas, do not run repository-wide, workspace-wide, or full-project typechecks or test suites locally. This includes `tsc`, `tsgo`, `tsc-rs`, and package-manager or task-runner commands that invoke them or run broad test suites.
- Use CI for these checks: push the relevant changes, wait for CI results for the current commit, inspect failures, and fix them. Do not substitute a local full check when CI is queued, slow, or failing.
- Do not launch duplicate or background validation processes while waiting for CI. If CI does not provide the required check, report that gap rather than launching it on Atlas.
- Small, targeted tests for the specific change are permitted; do not expand them into a full-project run. If a validation command's scope is unclear, inspect its script/configuration before running it.
- This restriction applies to Atlas and all agent worktrees on it, including child agents. Include it when delegating work. It does not apply to other machines or CI runners.

## CI runs cost money

- When a CI run fails, re-run only the failed jobs (`gh run rerun <run-id> --failed`), never the whole run. Jobs that already passed are billed again on a full re-run.
- Re-run only when the failure looks transient (runner, network, flake). For a real failure, push a fix instead; the new push starts a fresh run.

## MCP servers

- All MCP servers are connected through June's MCP gateway (`june-gateway`, `https://apis.junepartner.com/mcp`).
- Treat `june-gateway` as the single MCP gateway: call its `skills` tool with `name: "execute"` first, then find integrations inside `execute` via `tools.search`.
- Do not add or configure individual MCP servers directly in Codex, Claude Code, or project-local config unless explicitly requested. For T3 Code's agents, change MCP servers with `t3_mcp_server_update`.
- When an MCP tool or integration appears unavailable, first check `june-gateway` connectivity, auth, and the integration's connection in June before changing client-side MCP configuration.
- Prefer documenting new MCP wiring in agent-infra so Codex, Claude Code, T3 Code, and other agent surfaces stay aligned.

## Passwords and secrets

- Passwords and other secrets live in Bitwarden; read them with the `bw` CLI.
- To unlock the vault, get the Bitwarden master password from June: use `june-gateway`'s `vault` tool (call `skills` with `name: "vault"` first). Where `bw-session` is installed, it mints a session without prompting.
- Never ask for the master password in chat, and never put it or any other secret in a message, commit, task brief, or log.

## Web pages

- Use `pnpm dlx browse` when you need to fetch web pages with JS or need a full browser.

## Git

- always merge via github via merge commit (no squash merge)

## Changes to this file (global AGENTS.md / CLAUDE.md)

- When asked to change these global agent instructions, edit `darwin/agents/global-agents.md` in `NicolaiSchmid/dotfiles-nix` and deliver via PR + Nix deploy, never by editing the deployed `~/.codex/AGENTS.md` / `~/.claude/CLAUDE.md` symlinks:
  - Write the change on a branch and open a PR.
  - Merge it (merge commit) only if the user asked directly to merge.
  - Deploy: bump `dotfiles-src` in `NicolaiSchmid/agent-infra` (PR, merge commit), then switch the machines to that agent-infra revision: `ssh root@atlas "nixos-rebuild switch --flake github:NicolaiSchmid/agent-infra/<rev>#atlas"`, `ssh root@black "nixos-rebuild switch --flake github:NicolaiSchmid/agent-infra/<rev>#black"`, `ssh -t nschmid10049@forge "sudo /run/current-system/sw/bin/darwin-rebuild switch --flake github:NicolaiSchmid/agent-infra/<rev>#forge"`, and on the Mac `sudo darwin-rebuild switch --flake ~/git/personal/dotfiles-nix/darwin#nicolais-MacBook-Pro` (see agent-infra `runbooks/agent-fleet-update-2026-11-16.md`).
  - Run those switches over SSH yourself when you can; otherwise (sudo password, no access, not yet merged) remind the user with the exact commands, or schedule the follow-up with `schedule_task`.
