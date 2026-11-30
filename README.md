# factory-setup-1st

Claude Code プラグインです。新しいリポジトリで `/factory-setup-1st` を実行すると、次の2つがセットアップされます。

1. **Claude Software Factory**: Issue に `ready` ラベルを付けると、Claude が実装 → PR 作成 → 別の Claude がレビュー → マージまで進めます。並行して進む PR のコンフリクトも Claude が解決します。
2. **pstack**: [michael-denyer/pstack-claude](https://github.com/michael-denyer/pstack-claude) をプロジェクト設定で有効にします。Lauren Tan (poteto) の pstack を Claude Code 向けに移植したコミュニティ版です。

Claude の認証には **Claude Pro / Max の月額枠**（`CLAUDE_CODE_OAUTH_TOKEN`）を使います。API キーや OpenRouter は不要です。

## インストール

Claude Code で次の2つを実行します。

```
/plugin marketplace add arata-ai-daisuki/factory-setup-1st
```

```
/plugin install factory-setup-1st@factory-setup-1st
```

pstack も全プロジェクトで常に使えるようにするには、続けて次の2つも実行します。

```
/plugin marketplace add michael-denyer/pstack-claude
```

```
/plugin install pstack@pstack-claude
```

## 使い方

対象リポジトリのルートで Claude Code を開き、`/factory-setup-1st` と入力します（「ファクトリーを入れて」と頼んでも動きます）。

Claude はまず dry-run で配置予定のファイルを見せ、確認を取ってからファイルを配置します。そのあとで、残りの手作業（secret の登録など）を一覧にして示します。

スクリプトを直接実行することもできます。

```bash
bash plugins/factory-setup-1st/skills/factory-setup-1st/scripts/setup.sh --repo-dir /path/to/repo --dry-run
```

### 手作業で必要なこと（初回だけ）

```bash
claude setup-token
```

```bash
gh secret set CLAUDE_CODE_OAUTH_TOKEN
```

- （推奨）Fine-grained PAT を secret `FACTORY_GH_TOKEN` として登録します。権限は Contents / Pull requests / Issues の Read and write です。
- Settings → Actions → General で「Allow GitHub Actions to create and approve pull requests」を ON にします。

詳細は [templates/docs/software-factory.md](plugins/factory-setup-1st/skills/factory-setup-1st/templates/docs/software-factory.md) を参照してください。

## 出典

ワークフローの設計は、安野貴博氏のライブ配信（2026-11-27「安野がバイブコーディングでチャットボットをつくってみる」）で作られた [team-mirai/mirai-gbot](https://github.com/team-mirai/mirai-gbot) の Claude Software Factory を参考にしています。元のリポジトリのライセンスは AGPL-3.0 です。このリポジトリのワークフローはコードを流用せず、書き直したものです。認証方式は Pro / Max の OAuth トークンに変えています。
