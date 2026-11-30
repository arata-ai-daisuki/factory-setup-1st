<!-- SPDX-License-Identifier: AGPL-3.0-or-later
     Modified version of docs/software-factory.md from https://github.com/team-mirai/mirai-gbot (AGPL-3.0-or-later).
     See LICENSE-AGPL at https://github.com/arata-ai-daisuki/factory-setup-1st. -->

# Claude Software Factory

Issue に `ready` ラベルを付けるだけで、Claude が **実装 → PR 作成 → 自動レビュー → 承認 → マージ** まで行います。
並行 PR で起きたコンフリクトも Claude が自動で解決します。Claude は **Pro / Max の月額枠**（`CLAUDE_CODE_OAUTH_TOKEN`）で動きます。

（このファイルとワークフローは `factory-setup-1st` プラグインで配置されました）

## 流れ

```
Issue に `ready`
  └─ implement（claude-factory.yml）
       ├─ `claude-working` ラベル + 着手コメント
       ├─ Claude が実装（テスト / ビルドも実行）
       ├─ `claude/issue-<番号>` に push、PR 作成（Closes #<番号>）
       └─ 要件が曖昧 → PR を作らず Issue に質問 + `needs-human`
  └─ review-and-merge
       ├─ 別の Claude が差分をレビュー → APPROVE / REQUEST_CHANGES
       ├─ APPROVE → 承認して squash マージ（auto-merge 有効なら CI 通過後）
       └─ REQUEST_CHANGES → 変更要求 + `needs-human`

main への push / 毎時 / 手動 / PR に `resolve-conflicts`
  └─ claude-conflict-resolver.yml
       ├─ コンフリクト中の PR（claude/* か resolve-conflicts 付き、needs-human なし）を最大 3 件
       ├─ ベースを merge → Claude が「両方の意図を残す」方針で解決
       ├─ マーカー残りチェック →（任意）ビルド確認
       ├─ 別の Claude が `git show --remerge-diff` をレビュー
       └─ APPROVE → push + 解説コメント / それ以外 → push せず `needs-human`
```

やり直したいときは `ready` を外して付け直してください（同じブランチ / PR を上書きします）。

## セットアップ

1. **Claude の認証（Pro / Max 月額枠）**
   ```bash
   claude setup-token          # ブラウザでログイン → 1 年有効の OAuth トークンが表示される
   gh secret set CLAUDE_CODE_OAUTH_TOKEN
   ```
2. **（推奨）`FACTORY_GH_TOKEN`**: Fine-grained PAT（Contents / Pull requests / Issues: Read and write）
   - 無いと `GITHUB_TOKEN` で PR を作るため、(a) PR で CI が起動しない (b) 作成者と承認者が同じ bot になり承認できない。
   - ベース側でワークフローが変わった後のコンフリクト解決 push には **Workflows: Read and write** も必要。
3. **Settings → Actions → General**:「Allow GitHub Actions to create and approve pull requests」を ON
4. **（任意）** Settings → General →「Allow auto-merge」ON、ブランチ保護で必須 CI
5. `ready` ラベル（他のラベルは初回実行時に自動作成）

### 調整用の Repository variables（Settings → Secrets and variables → Actions → Variables）

| 変数 | 既定 | 用途 |
|---|---|---|
| `FACTORY_MODEL` | `sonnet` | 使うモデル。Max なら `opus` も可 |
| `FACTORY_MAX_TURNS` | `80` | 実装ジョブの最大ターン数 |
| `FACTORY_BUILD_CMD` | （なし） | コンフリクト解決後に走らせるビルド / テスト（例: `npm ci && npm run build`） |

## Pro 月額枠で使うときの注意

- 利用量は **手元の Claude Code / claude.ai と同じ枠**を消費します。1 Issue で実装 + レビューの 2 回、コンフリクト解決で最大 2 回 Claude が走ります。
- `ready` を一度に大量に付けると 5 時間枠をすぐ使い切ります。枠切れで失敗したジョブは `needs-human` が付くので、枠が戻ったら `ready` を付け直してください。
- トークンは個人アカウントに紐づきます。チームで回す場合や常時大量に回す場合は Max か API キーを検討してください。

## 安全面

- ラベルを付けた人が **Write 以上**のときだけ実装が動きます。Issue 本文はそのまま Claude に渡るので、**外部の人が書いた Issue に `ready` を付けない**でください（プロンプトインジェクション対策）。
- Claude には push 権限を渡していません（`persist-credentials: false`）。commit / push はシェルステップが行います。
- `.github/` 配下の変更、`.env*` / `*.pem` / `*.key` などは自動で破棄します。
- PR に `REVIEW_RESULT.md` が含まれていたらマージしません（判定偽装の防止）。
- 外部アクションはコミット SHA で固定しています。
- 自動レビューも Claude なので、インジェクションを完全には防げません。`main` が本番に直結するなら必須 CI を設定してください。
