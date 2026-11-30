#!/usr/bin/env bash
# factory-setup-1st: 対象リポジトリに Claude Software Factory と pstack 設定を配置する。
#
# 使い方: setup.sh [--repo-dir DIR] [--force] [--no-pstack] [--no-labels] [--dry-run]
#   --force      既存のワークフロー / ドキュメントを上書きする（既定は差分を表示してスキップ）
#   --no-pstack  .claude/settings.json に pstack を追加しない
#   --no-labels  GitHub ラベルを作成しない
#   --dry-run    何も書き込まず、行う予定の操作だけ表示する
#
# 破壊的な操作はしない: ファイルの上書きは --force 時のみ、settings.json はキーの追加マージのみ。
set -euo pipefail

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TPL="$SKILL_DIR/templates"
REPO_DIR="$PWD"
FORCE=0; PSTACK=1; LABELS=1; DRY=0

while [ $# -gt 0 ]; do
  case "$1" in
    --repo-dir) REPO_DIR="$2"; shift 2 ;;
    --force) FORCE=1; shift ;;
    --no-pstack) PSTACK=0; shift ;;
    --no-labels) LABELS=0; shift ;;
    --dry-run) DRY=1; shift ;;
    -h|--help) sed -n '2,12p' "$0"; exit 0 ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
done

cd "$REPO_DIR"
git rev-parse --show-toplevel >/dev/null 2>&1 || { echo "ERROR: $REPO_DIR は git リポジトリではありません" >&2; exit 1; }
cd "$(git rev-parse --show-toplevel)"

say()  { printf '%s\n' "$*"; }
ok()   { printf '  ✅ %s\n' "$*"; }
warn() { printf '  ⚠️  %s\n' "$*"; }
todo() { printf '  ⬜ %s\n' "$*"; TODOS+=("$*"); }
TODOS=()

# ---- 1. files ---------------------------------------------------------------
place() { # src dst
  local src="$1" dst="$2"
  if [ -f "$dst" ] && cmp -s "$src" "$dst"; then ok "$dst（変更なし）"; return; fi
  if [ -f "$dst" ] && [ "$FORCE" -ne 1 ]; then
    warn "$dst は既に存在し内容が異なるためスキップ（--force で上書き）。差分:"
    diff -u "$dst" "$src" | sed 's/^/      /' | head -40 || true
    return
  fi
  if [ "$DRY" -eq 1 ]; then ok "(dry-run) $dst を配置"; return; fi
  mkdir -p "$(dirname "$dst")"
  [ -f "$dst" ] && cp "$dst" "$dst.bak" && warn "既存の $dst を $dst.bak に退避"
  cp "$src" "$dst"; ok "$dst を配置"
}

say "■ ファイル配置"
place "$TPL/workflows/claude-factory.yml"           .github/workflows/claude-factory.yml
place "$TPL/workflows/claude-conflict-resolver.yml" .github/workflows/claude-conflict-resolver.yml
place "$TPL/docs/software-factory.md"               docs/software-factory.md

# ---- 2. pstack in project settings -----------------------------------------
if [ "$PSTACK" -eq 1 ]; then
  say "■ pstack（.claude/settings.json）"
  SETTINGS=.claude/settings.json
  PATCH='{
    "extraKnownMarketplaces": {
      "pstack-claude": { "source": { "source": "github", "repo": "michael-denyer/pstack-claude" } }
    },
    "enabledPlugins": { "pstack@pstack-claude": true }
  }'
  if [ -f "$SETTINGS" ]; then
    jq empty "$SETTINGS" 2>/dev/null || { warn "$SETTINGS が JSON として読めないためスキップ"; SETTINGS=""; }
  fi
  if [ -n "$SETTINGS" ]; then
    current="$( [ -f "$SETTINGS" ] && cat "$SETTINGS" || echo '{}')"
    merged="$(jq -S --argjson p "$PATCH" '. * $p' <<<"$current")"
    if [ "$(jq -S . <<<"$current")" = "$merged" ]; then ok "$SETTINGS（変更なし）"
    elif [ "$DRY" -eq 1 ]; then ok "(dry-run) $SETTINGS に pstack を追加"
    else
      mkdir -p .claude; printf '%s\n' "$merged" > "$SETTINGS"; ok "$SETTINGS に pstack を追加（既存キーは保持）"
    fi
  fi
fi

# ---- 3. GitHub side ---------------------------------------------------------
say "■ GitHub 側"
SLUG=""
if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
  SLUG="$(gh repo view --json nameWithOwner -q .nameWithOwner 2>/dev/null || true)"
fi

if [ -z "$SLUG" ]; then
  warn "gh が未ログインまたはリモート未設定のため、GitHub 側の確認をスキップ"
  todo "gh auth login 後に再実行するか、下記を手動で設定"
else
  ok "対象: $SLUG"
  if [ "$LABELS" -eq 1 ]; then
    if [ "$DRY" -eq 1 ]; then ok "(dry-run) ラベル ready を作成"
    else
      gh label create ready --color 0E8A16 --description "Claude に実装を任せる" -R "$SLUG" >/dev/null 2>&1 \
        && ok "ラベル ready を作成" || ok "ラベル ready は作成済み"
    fi
  fi
  secrets="$(gh secret list -R "$SLUG" 2>/dev/null | awk '{print $1}' || true)"
  grep -qx CLAUDE_CODE_OAUTH_TOKEN <<<"$secrets" && ok "secret CLAUDE_CODE_OAUTH_TOKEN あり" \
    || todo "secret CLAUDE_CODE_OAUTH_TOKEN を登録: ローカルで \`claude setup-token\` → \`gh secret set CLAUDE_CODE_OAUTH_TOKEN -R $SLUG\`"
  grep -qx FACTORY_GH_TOKEN <<<"$secrets" && ok "secret FACTORY_GH_TOKEN あり" \
    || todo "（推奨）secret FACTORY_GH_TOKEN: Fine-grained PAT（Contents / Pull requests / Issues: Read and write）"
  perm="$(gh api "repos/$SLUG/actions/permissions/workflow" -q .can_approve_pull_request_reviews 2>/dev/null || echo unknown)"
  [ "$perm" = "true" ] && ok "Actions が PR を作成・承認できる設定" \
    || todo "Settings → Actions → General →「Allow GitHub Actions to create and approve pull requests」を ON"
  todo "（任意）Settings → General →「Allow auto-merge」ON ＋ ブランチ保護で必須 CI を設定"
fi

say ""
say "■ 残りの手作業"
if [ "${#TODOS[@]}" -eq 0 ]; then say "  なし。Issue に ready ラベルを付ければ動きます。"
else for t in "${TODOS[@]}"; do say "  - $t"; done; fi
say ""
say "配置したファイルはまだコミットされていません。内容を確認してからコミット / push してください。"
