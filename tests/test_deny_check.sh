#!/bin/bash
# ============================================================================
# deny-check.sh テスト
# ============================================================================
# 使い方: bash tests/test_deny_check.sh
# deny-check.sh のパターンマッチング・コマンド分割ロジックを検証する

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
DENY_CHECKS=(
  "$REPO_DIR/.claude/scripts/deny-check.sh"
  "$REPO_DIR/scripts/deny-check.sh"
)

# テスト用の一時ディレクトリ
TEST_HOME=$(mktemp -d)
trap 'rm -rf "$TEST_HOME"' EXIT

# カウンター
PASS=0
FAIL=0
TOTAL=0

# 色付き出力
green() { printf "\033[32m%s\033[0m\n" "$1"; }
red() { printf "\033[31m%s\033[0m\n" "$1"; }
bold() { printf "\033[1m%s\033[0m\n" "$1"; }

# ----------------------------------------------------------------------------
# テストヘルパー
# ----------------------------------------------------------------------------

# deny-check.sh を実行するヘルパー
run_deny_check() {
  local deny_check="$1"
  local command="$2"
  local tool_name="${3:-Bash}"
  local input
  input=$(jq -n --arg cmd "$command" --arg tool "$tool_name" \
    '{tool_input: {command: $cmd}, tool_name: $tool}')

  echo "$input" | HOME="$TEST_HOME" bash "$deny_check" 2>/dev/null
  return $?
}

assert_exit_code() {
  local description="$1"
  local expected="$2"
  local command="$3"
  local tool_name="${4:-Bash}"
  local deny_check

  for deny_check in "${DENY_CHECKS[@]}"; do
    local label
    local exit_code
    label=$(basename "$(dirname "$(dirname "$deny_check")")")
    TOTAL=$((TOTAL + 1))

    run_deny_check "$deny_check" "$command" "$tool_name"
    exit_code=$?

    if [ "$exit_code" -eq "$expected" ]; then
      green "  PASS: [$label] $description"
      PASS=$((PASS + 1))
    else
      red "  FAIL: [$label] $description (expected: $expected, got: $exit_code)"
      FAIL=$((FAIL + 1))
    fi
  done
}

assert_allowed() { assert_exit_code "$1" 0 "$2"; }
assert_denied() { assert_exit_code "$1" 2 "$2"; }
assert_skipped() { assert_exit_code "$1" 0 "$2" "$3"; }

# ----------------------------------------------------------------------------
# テスト前の検証
# ----------------------------------------------------------------------------

if ! command -v jq &>/dev/null; then
  red "Error: jq がインストールされていません"
  exit 1
fi

for deny_check in "${DENY_CHECKS[@]}"; do
  if [ ! -f "$deny_check" ]; then
    red "Error: deny-check.sh が見つかりません: $deny_check"
    exit 1
  fi
done

# ----------------------------------------------------------------------------
# テスト実行
# ----------------------------------------------------------------------------

bold "=== deny-check.sh テスト ==="
echo ""

# --- 正常系: 許可されるコマンド ---
bold "--- 許可されるコマンド ---"

assert_allowed "通常のlsコマンドは許可" "ls -la"
assert_allowed "gitステータスは許可" "git status"
assert_allowed "npmインストールは許可" "npm install"
assert_allowed "echoコマンドは許可" "echo hello"
assert_allowed "catコマンドは許可" "cat README.md"
assert_allowed "安全なrmは許可" "rm file.txt"
assert_allowed "mkdirは許可" "mkdir -p /tmp/test"

echo ""

# --- 異常系: 拒否されるコマンド ---
bold "--- 拒否されるコマンド ---"

assert_denied "terraform destroy は拒否" "terraform destroy -auto-approve"
assert_denied "docker system prune は拒否" "docker system prune -af"
assert_denied "systemctl は拒否" "systemctl stop nginx"
assert_denied "shutdown は拒否" "shutdown -h now"
assert_denied "reboot は拒否" "reboot"

echo ""

# --- インフラ系以外は制限しない ---
bold "--- インフラ系以外は許可 ---"

assert_allowed "rm -rf の絶対パス指定は許可" "rm -rf /tmp/mytest"
assert_allowed "sudo は許可" "sudo apt install vim"
assert_allowed "chmod 777 は許可" "chmod 777 file"
assert_allowed "git config --global は許可" "git config --global user.name x"
assert_allowed "ssh は許可" "ssh user@host"
assert_allowed "rsync は許可" "rsync -a src/ dst/"
assert_allowed "export TOKEN は許可" "export MY_TOKEN=value"

echo ""

# --- コマンド分割テスト ---
bold "--- 複合コマンドのチェック ---"

assert_denied "セミコロン区切りの危険なコマンドを検出" "echo hello; reboot"
assert_denied "&& 区切りの危険なコマンドを検出" "ls -la && systemctl restart nginx"
assert_denied "|| 区切りの危険なコマンドを検出" "test -f file || shutdown -h now"
assert_denied "パイプ区切りの危険なコマンドを検出" "echo y | docker system prune"
assert_denied "コマンド置換内の危険なコマンドを検出" "echo \$(terraform destroy)"
assert_denied "バッククォート内の危険なコマンドを検出" "echo \`reboot\`"

echo ""

# --- 境界値テスト ---
bold "--- 境界値テスト ---"

assert_allowed "空のコマンドは許可" ""
assert_allowed "スペースのみは許可" "   "
assert_allowed "terraform plan は許可" "terraform plan"
assert_allowed "docker system df は許可" "docker system df"
assert_allowed "安全なパイプラインは許可" "echo hello | grep hello"

echo ""

# --- ツール名フィルタリングテスト ---
bold "--- ツール名フィルタリング ---"

assert_skipped "Readツールはスキップ" "reboot" "Read"
assert_skipped "Writeツールはスキップ" "shutdown -h now" "Write"
assert_skipped "Editツールはスキップ" "systemctl stop nginx" "Edit"

echo ""

# ----------------------------------------------------------------------------
# テスト結果サマリー
# ----------------------------------------------------------------------------

bold "=== テスト結果 ==="
echo "合計: $TOTAL  成功: $PASS  失敗: $FAIL"

if [ $FAIL -eq 0 ]; then
  green "All tests passed!"
  exit 0
else
  red "$FAIL test(s) failed."
  exit 1
fi
