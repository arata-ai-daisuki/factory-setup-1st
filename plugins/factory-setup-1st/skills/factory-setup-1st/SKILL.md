---
name: factory-setup-1st
description: Set up a "Claude Software Factory" in the current repository — GitHub Actions where labeling an Issue `ready` makes Claude implement it, open a PR, have a second Claude review it, and merge; plus automatic conflict resolution for parallel PRs. Runs on the user's Claude Pro/Max subscription (CLAUDE_CODE_OAUTH_TOKEN), not an API key. Use when the user says things like "ファクトリーを入れて", "factory をセットアップ", "安野さん方式の環境にして", "ready ラベルで自動実装させたい", "新しいリポジトリの初期設定", or invokes /factory-setup-1st.
---

# factory-setup-1st

Puts the live-coding setup (Issue → Claude implements → Claude reviews → merge, plus conflict auto-resolution) into the current repository.

## What gets installed

| Path | Purpose |
|---|---|
| `.github/workflows/claude-factory.yml` | `ready` label → implement → PR → review → squash merge |
| `.github/workflows/claude-conflict-resolver.yml` | Resolves conflicts on `claude/*` PRs (or PRs labeled `resolve-conflicts`) |
| `docs/software-factory.md` | How it works, setup, Pro quota notes, safety notes |

Templates live in this skill's `templates/` directory; the installer is `scripts/setup.sh` (path: `${CLAUDE_PLUGIN_ROOT}/skills/factory-setup-1st/scripts/setup.sh`).

## Procedure

1. **Confirm the target.** Check you are at the root of the intended git repository (`git rev-parse --show-toplevel`, `git remote -v`). If not in a repo, stop and ask.

2. **Dry run first** and show the user the result:
   ```bash
   bash "${CLAUDE_PLUGIN_ROOT}/skills/factory-setup-1st/scripts/setup.sh" --dry-run
   ```
   If any target file already exists with different content, the script prints a diff and skips it. Show that diff and ask whether to overwrite before using `--force` (it backs up to `*.bak`). Never pass `--force` without the user's explicit OK.

3. **Run it for real** (add `--no-labels` if the user declined that):
   ```bash
   bash "${CLAUDE_PLUGIN_ROOT}/skills/factory-setup-1st/scripts/setup.sh"
   ```
   The script only adds files, creates the `ready` label, and reads (never writes) secret names and Actions settings. It prints a checklist of what is still missing.

4. **Tailor to the project.** Look at the repo's stack and, if there's an obvious build/test command (e.g. `npm ci && npm run build`, `uv run pytest`), tell the user they can set it as the repository variable `FACTORY_BUILD_CMD` (`gh variable set FACTORY_BUILD_CMD --body '...'`). Offer to run that command for them; it changes repo settings, so ask first. If the repo has no CLAUDE.md, suggest creating one — the factory prompt tells Claude to read it.

5. **Hand the user the remaining manual steps** from the script's checklist. The important ones:
   - `claude setup-token` on their own machine (needs a Pro or Max login), then `gh secret set CLAUDE_CODE_OAUTH_TOKEN`. **Never ask the user to paste the token into chat**, and never run `gh secret set` with the value on the command line yourself.
   - Optional but recommended: `FACTORY_GH_TOKEN` fine-grained PAT.
   - Settings → Actions → General → "Allow GitHub Actions to create and approve pull requests".
   You may offer to enable the last one via `gh api -X PUT repos/<owner>/<repo>/actions/permissions/workflow -f default_workflow_permissions=read -F can_approve_pull_request_reviews=true`, but only after the user says yes.

6. **Do not commit or push automatically.** Show `git status` / `git diff --stat`, and commit only if the user asks.

7. **Mention the Pro quota caveat once:** each Issue runs Claude twice (implement + review) on the same quota as their interactive use; labeling many Issues at once can exhaust the 5-hour window. Failed runs get `needs-human`; re-add `ready` later.

## Options

`setup.sh [--repo-dir DIR] [--force] [--no-labels] [--dry-run]`
