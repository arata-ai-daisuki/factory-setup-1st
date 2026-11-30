# factory-setup-1st

**English** | [日本語](README.ja.md)

> **Unofficial.** This setup skill is **inspired by** the development environment used in Takahiro Anno's livestream ["【緊急実験】安野がバイブコーディングでチャットボットをつくってみる" (Nov 27, 2026, Japanese)](https://www.youtube.com/live/hT2pg7H5IFA). It is not affiliated with or endorsed by Takahiro Anno or Team Mirai.

A Claude Code plugin. Run `/factory-setup-1st` in a new repository and it sets up two things:

1. **Claude Software Factory**: label an Issue `ready` and Claude implements it, opens a PR, has a second Claude review it, and merges it. Claude also resolves conflicts between PRs that progress in parallel.
2. **pstack**: enables [michael-denyer/pstack-claude](https://github.com/michael-denyer/pstack-claude) in the project settings, a community port of Lauren Tan's (poteto) pstack to Claude Code.

Claude authenticates with your **Claude Pro / Max subscription** (`CLAUDE_CODE_OAUTH_TOKEN`). No API key or OpenRouter account is needed.

The name is read "factory setup first". I personally call it "Anno-shiki" (Anno style; unofficial).

## Why I made this

Until now, I developed by checking AI responses one at a time and bumping versions in sequence, without using Issues.

In Takahiro Anno's live coding session, he just wrote Issues and added a `ready` label, and Claude carried each one through implementation, review, and merge, many in parallel. Watching it, I thought "this is the smart way to do it," and turned it into a skill so I could copy the approach in my own repositories. Since it sets up the same environment in any new repository in minutes, I decided to publish it for everyone.

## Install

Run these two commands in Claude Code:

```
/plugin marketplace add arata-ai-daisuki/factory-setup-1st
```

```
/plugin install factory-setup-1st@factory-setup-1st
```

To have pstack available in every project, also run:

```
/plugin marketplace add michael-denyer/pstack-claude
```

```
/plugin install pstack@pstack-claude
```

## Usage

Open Claude Code at the root of the target repository and type `/factory-setup-1st` (asking "set up the factory" works too).

Claude first shows a dry run of the files it will add, places them after you confirm, then lists the remaining manual steps (such as registering secrets).

You can also run the script directly:

```bash
bash plugins/factory-setup-1st/skills/factory-setup-1st/scripts/setup.sh --repo-dir /path/to/repo --dry-run
```

### One-time manual steps

```bash
claude setup-token
```

```bash
gh secret set CLAUDE_CODE_OAUTH_TOKEN
```

- (Recommended) Register a fine-grained PAT as the secret `FACTORY_GH_TOKEN`, with Contents / Pull requests / Issues set to Read and write.
- Turn on "Allow GitHub Actions to create and approve pull requests" under Settings → Actions → General.

Each Issue runs Claude twice (implement + review), using the same quota as your interactive Claude use. Labeling many Issues at once can use up the 5-hour window; failed runs get a `needs-human` label, so re-add `ready` later.

See [templates/docs/software-factory.md](plugins/factory-setup-1st/skills/factory-setup-1st/templates/docs/software-factory.md) (Japanese) for details.

## Credits

- Livestream: [【緊急実験】安野がバイブコーディングでチャットボットをつくってみる (YouTube, Nov 27, 2026)](https://www.youtube.com/live/hT2pg7H5IFA)
- The Claude Software Factory in [team-mirai/mirai-gbot](https://github.com/team-mirai/mirai-gbot) (AGPL-3.0-or-later), the repository built during the stream

Main changes: authentication switched from OpenRouter to a Claude Pro / Max OAuth token (`CLAUDE_CODE_OAUTH_TOKEN`); model, turn count, and build command configurable through repository variables; prompts rewritten; concurrency reduced to fit subscription quotas; a skill and script added to install it into any repository.

## License

Licenses differ by file.

| Files | License |
|---|---|
| `templates/workflows/claude-factory.yml`<br>`templates/workflows/claude-conflict-resolver.yml`<br>`templates/docs/software-factory.md` | **AGPL-3.0-or-later** ([LICENSE-AGPL](LICENSE-AGPL)). Modified versions of the files of the same name in mirai-gbot |
| Everything else (skill, `setup.sh`, plugin manifests, etc.) | **MIT** ([LICENSE](LICENSE)) |

The three files above stay AGPL-3.0-or-later in the repository you install them into. Each starts with a license and attribution header; please keep it.
