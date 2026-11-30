# factory-setup-1st

[English](README.md) | **日本語**

> **非公式**です。安野貴博氏のライブ配信 [「【緊急実験】安野がバイブコーディングでチャットボットをつくってみる」（2026-11-27）](https://www.youtube.com/live/hT2pg7H5IFA) で使われていた開発環境を**参考に作った**セットアップスキルで、安野氏・チームみらいとは関係がなく、公認も受けていません。

Claude Code プラグインです。新しいリポジトリで `/factory-setup-1st` を実行すると、次の2つがセットアップされます。

1. **Claude Software Factory**: Issue に `ready` ラベルを付けると、Claude が実装 → PR 作成 → 別の Claude がレビュー → マージまで進めます。並行して進む PR のコンフリクトも Claude が解決します。
2. **pstack**: [michael-denyer/pstack-claude](https://github.com/michael-denyer/pstack-claude) をプロジェクト設定で有効にします。Lauren Tan (poteto) の pstack を Claude Code 向けに移植したコミュニティ版です。

Claude の認証には **Claude Pro / Max の月額枠**（`CLAUDE_CODE_OAUTH_TOKEN`）を使います。API キーや OpenRouter は不要です。

読み方は「ファクトリーセットアップファースト」です。私は個人的に「Anno式」（非公認）と呼んでいます。

## 公開の経緯

私はこれまで、AI のレスポンスを1つずつ確認しながら、Issue を使わずに順番にバージョンを上げていく方法で開発していました。

安野貴博氏のライブコーディングでは、Issue を書いて `ready` ラベルを付けるだけで、Claude が実装からレビュー、マージまで並行して進めていました。それを見て「こういう方法がスマートだ」と感じ、自分のリポジトリでも真似できるようにスキルにしたのがこのプラグインです。新しいリポジトリでも同じ環境をすぐ作れるので、一般向けに公開することにしました。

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

Issue 1件につき Claude が2回（実装とレビュー）動き、手元で Claude を使うときと同じ利用枠を消費します。一度にたくさん `ready` を付けると5時間の枠を使い切ることがあります。失敗した Issue には `needs-human` が付くので、時間を置いて `ready` を付け直してください。

詳細は [templates/docs/software-factory.md](plugins/factory-setup-1st/skills/factory-setup-1st/templates/docs/software-factory.md) を参照してください。

## 出典

- 配信：[【緊急実験】安野がバイブコーディングでチャットボットをつくってみる（YouTube, 2026-11-27）](https://www.youtube.com/live/hT2pg7H5IFA)
- 配信中に作られたリポジトリ：[team-mirai/mirai-gbot](https://github.com/team-mirai/mirai-gbot)（AGPL-3.0-or-later）の Claude Software Factory

主な変更点：認証を OpenRouter から Claude Pro / Max の OAuth トークン（`CLAUDE_CODE_OAUTH_TOKEN`）に変更、モデル・ターン数・ビルドコマンドを変数で調整できるようにした、プロンプトの書き直し、Pro の利用枠に合わせて同時処理数を削減、任意のリポジトリに配置するスキルとスクリプトの追加。

## ライセンス

ファイルによってライセンスが異なります。

| ファイル | ライセンス |
|---|---|
| `templates/workflows/claude-factory.yml`<br>`templates/workflows/claude-conflict-resolver.yml`<br>`templates/docs/software-factory.md` | **AGPL-3.0-or-later**（[LICENSE-AGPL](LICENSE-AGPL)）。mirai-gbot の同名ファイルを改変したものです |
| 上記以外（スキル、`setup.sh`、プラグイン定義など） | **MIT**（[LICENSE](LICENSE)） |

`/factory-setup-1st` で配置した上の3ファイルは、配置先のリポジトリでも AGPL-3.0-or-later のままです。各ファイルの先頭にライセンスと出典のヘッダーを付けているので、消さずに残してください。
