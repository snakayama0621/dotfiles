# Neovim 設定ガイド

プロフェッショナルグレードのNeovim IDE環境

## 📋 目次

- [概要](#概要)
- [機能](#機能)
- [インストール](#インストール)
- [キーマッピング](#キーマッピング)
- [プラグイン](#プラグイン)
- [トラブルシューティング](#トラブルシューティング)

---

## 概要

この設定は、NeovimをモダンなIDE環境に変えるための包括的な構成です。

**特徴:**
- 🚀 高速起動（50-100ms目標）
- 🎯 LSP統合（補完・診断・定義ジャンプ）
- 🔍 強力なファジー検索（Telescope + ripgrep）
- 🌳 高度な構文ハイライト（Treesitter）
- 📝 インテリジェントな補完（nvim-cmp）
- 🤖 AI補完（GitHub Copilot）
- 🎨 Git統合（Gitsigns）

---

## 機能

### 1. LSP（Language Server Protocol）

**対応言語:**
- TypeScript/JavaScript
- Python
- Go
- Rust
- Lua
- HTML/CSS
- JSON/YAML

**自動インストール:** Mason経由でLSPサーバーを自動管理

### 2. 補完システム

- LSP補完
- バッファ補完
- パス補完
- スニペット（LuaSnip）

### 3. ファイル検索

- ファイル名検索（Telescope）
- grep検索（ripgrep統合）
- バッファ検索
- ヘルプ検索

### 4. Git統合

- 変更箇所のサインカラム表示
- Hunkステージング/リセット
- Git blame表示
- 差分表示

### 5. Dev Container統合

- VS Code互換のdevcontainer.json対応
- コンテナ内でのコマンド実行
- ターミナル統合（toggleterm）

---

## インストール

### 前提条件

Neovim 0.11 以降を使用してください。

```bash
# 必須
brew install neovim ripgrep node

# 推奨
brew install fd lazygit yazi im-select deno

# HTMLライブプレビュー使用時
npm install -g live-server

# Dev Container使用時
npm install -g @devcontainers/cli
```

### セットアップ

1. **初回起動:**
```bash
nvim
```

lazy.nvimが自動的にプラグインをインストールします（初回は1-2分かかります）

2. **LSPサーバーインストール確認:**

LuaやPythonなどのコードファイルを開くと、LSP関連プラグインが読み込まれ、サーバーの自動インストールが始まります。その後、以下で状態を確認します。

```vim
:Mason
```

3. **フォーマッター・リンターの初回インストール:**

起動時の自動導入は無効にしているため、コードファイルを開いた後、初回に以下を実行します。

```vim
:MasonToolsInstall
```

完了は `:Mason` で確認できます。`lsp.lua` の導入対象を追加した場合も、このコマンドを再実行してください。

4. **健全性チェック:**
```vim
:checkhealth
```

設定の回帰テストは、dotfilesのルートから `npm run test:nvim` で実行できます。プラグインの導入や外部接続は行わず、一時環境でバッファ操作と設定のコールバックを検証します。

インストール済みプラグインとの連携（DAPの識別子解決、Copilotの改名時の接続解除）も検証する場合は、以下を実行します。LSPの通信先はテスト内で置き換えます。

```bash
DOTFILES_NVIM_PLUGINS="$HOME/.local/share/nvim/lazy" npm run test:nvim
```

---

## キーマッピング

### リーダーキー

`<leader>` はスペースキーです。Neovim 本来の `i` や `u` は、この表には入れていません。

### 基本操作

| キー | モード | 説明 |
|------|--------|------|
| `<C-s>` | ノーマル/インサート | ファイル保存 |
| `<C-q>` | ノーマル | 終了 |
| `jk` | インサート | Esc |
| `<Esc>` | ノーマル | 検索ハイライト解除 |
| `J` / `K` | ビジュアル | 選択行を下へ / 上へ |
| `<` / `>` | ビジュアル | インデントを減らす / 増やす。選択は残る |
| `p` | ビジュアル | 貼り付け。コピー内容は残る |
| `H` / `L` | ノーマル/ビジュアル | 行頭 / 行末 |
| `<C-d>` / `<C-u>` | ノーマル | 半ページ下 / 上。カーソルは中央 |
| `n` / `N` | ノーマル | 次の検索 / 前の検索。カーソルは中央 |
| `<leader>=` | ノーマル | ファイル全体をインデント |

### ウィンドウ、バッファ、タブ

| キー | 説明 |
|------|------|
| `<leader>wv` / `<leader>wh` | 縦分割 / 横分割 |
| `<leader>wc` / `<leader>wo` | このウィンドウを閉じる / ほかを閉じる |
| `<C-h>` / `<C-j>` / `<C-k>` / `<C-l>` | 左 / 下 / 上 / 右のウィンドウへ |
| `<C-Up>` / `<C-Down>` / `<C-Left>` / `<C-Right>` | ウィンドウの高さと幅 |
| `<leader>bn` / `<leader>bp` | 次のバッファ / 前のバッファ |
| `<leader>bd` / `<leader>ba` | このバッファを消す / ほかのバッファを消す |
| `<leader>Tn` / `<leader>Tc` / `<leader>To` | 新しいタブ / タブを閉じる / ほかのタブを閉じる |

`T` は Shift を押しながら押します。

### LSP操作

| キー | 説明 |
|------|------|
| `gd` / `gD` / `gr` / `gi` | 定義 / 宣言 / 参照 / 実装へ |
| `<leader>gt` | 型定義へジャンプ |
| `K` | ホバー情報表示 |
| `<leader>k` | シグネチャヘルプ |
| `<leader>ca` | コードアクション |
| `<leader>rn` | リネーム |
| `<leader>fm` | フォーマット |
| `[d` / `]d` | 前の診断 / 次の診断 |
| `<leader>e` | 診断をその場に表示 |
| `<leader>q` | 診断の一覧 |
| `<leader>ll` | 手動でリント |

### 補完操作（インサートモード）

| キー | 説明 |
|------|------|
| `<Tab>` / `<S-Tab>` | 次の候補 / 前の候補 |
| `<CR>` | 選択を確定 |
| `<C-Space>` | 補完を手動起動 |
| `<C-e>` | 補完をキャンセル |

### ファイルを探す

| キー | 説明 |
|------|------|
| `<leader>ff` | ファイル名 |
| `<leader>fg` | ファイルの中身 |
| `<leader>fb` | 開いているバッファ |
| `<leader>fh` | ヘルプ |
| `<leader>fr` | 最近開いたファイル |
| `<leader>fc` | コマンド |
| `<leader>fk` | キーマップ検索 |
| `<leader>y` | Yazi で今のファイル |
| `<leader>Y` | Yazi で今のディレクトリ |
| `<leader>fy` | Yazi を前回の状態で開く |

### Git操作

| キー | 説明 |
|------|------|
| `<leader>lg` | Lazygit |
| `<leader>gs` / `<leader>gr` | 変更をステージ / 戻す。ビジュアルでは選択範囲 |
| `<leader>gS` / `<leader>gR` | ファイル全体をステージ / 戻す |
| `<leader>gu` | ステージを取り消し |
| `<leader>gp` | 変更のプレビュー |
| `<leader>gb` / `<leader>gB` | その行の blame / blame の表示切替 |
| `<leader>gd` / `<leader>gD` | 差分 / 最後のコミットとの差分 |
| `]c` / `[c` | 次の変更 / 前の変更 |
| `<leader>gc` / `<leader>gf` | コミット一覧 / Git が追跡しているファイル |
| `ih` | 変更のかたまりを選択 |

### プレビューとメモ

| キー | 説明 |
|------|------|
| `<leader>op` | HTML か Markdown をブラウザで開く |
| `<leader>mp` / `<leader>mc` | Markdown プレビューを開く / 閉じる |
| `<leader>ls` | HTML のライブサーバー |
| `<leader>cp` / `<leader>cc` | 色を選ぶ / 色の書き方を変換 |
| `<leader>od` / `<leader>on` / `<leader>os` / `<leader>ol` | Obsidian の今日のノート / 新規 / 検索 / リンク。Obsidian のファイルだけ |

### デバッグ

| キー | 説明 |
|------|------|
| `<leader>dc` | デバッグ開始、または続行 |
| `<leader>ds` / `<leader>di` / `<leader>do` | 次の行 / 関数の中 / 関数から出る |
| `<leader>db` / `<leader>dB` / `<leader>dl` | 停止位置 / 条件付き / ログだけ |
| `<leader>du` / `<leader>de` | デバッグ画面 / 式の値 |
| `<leader>dr` / `<leader>dR` / `<leader>dq` | REPL / 前回を再実行 / 終了 |

### Copilot（AI補完）

| キー | モード | 説明 |
|------|--------|------|
| `<C-l>` | インサート | Copilot提案を受け入れ |
| `<C-;>` | インサート | 単語単位で受け入れ |
| `<C-y>` | インサート | 行単位で受け入れ |
| `<M-]>` | インサート | 次の提案 |
| `<M-[>` | インサート | 前の提案 |
| `<C-]>` | インサート | 提案を却下 |
| `<C-CR>` | インサート | 候補一覧パネルを開く |

### ターミナル

| キー | 説明 |
|------|------|
| `<leader>tt` | ターミナルを出す。開いていれば隠す |
| `<leader>tv` | 縦分割のターミナルを出す。開いていれば隠す |
| `<leader>th` | 横分割のターミナルを出す。開いていれば隠す |
| `<C-\>` | 開いているターミナルを隠す。閉じていれば横分割で出す |
| `<Esc><Esc>` | ターミナルモード終了 |

### Dev Container操作

| キー | 説明 |
|------|------|
| `<leader>Du` | コンテナをビルド・起動 |
| `<leader>Dc` | コンテナ内シェルに接続 |
| `<leader>Dt` | コンテナターミナル切替 |
| `<leader>Dd` | コンテナを停止・削除 |
| `<leader>De` | コンテナ内でコマンド実行 |
| `<leader>Dv` | 垂直分割でコンテナ内コマンド実行 |
| `<leader>Dh` | 水平分割でコンテナ内コマンド実行 |
| `<leader>DN` | Neovim終了してコンテナ内で再起動 |

**使い方:**
```
1. .devcontainer/devcontainer.json があるプロジェクトを開く
2. <leader>Du でコンテナをビルド・起動
3. <leader>Dc でコンテナ内シェルに接続（画面下部に表示）
4. <C-\> でターミナルの表示/非表示を切替
5. ターミナル内で <C-\><C-n> → <C-w>k でファイルへ移動
6. <leader>Dd で作業終了時にコンテナ停止
```

---

## プラグイン

### プラグインマネージャー

**lazy.nvim** - 遅延ロード対応の高速プラグインマネージャー

```vim
:Lazy              " プラグイン管理UI
:Lazy update       " 全プラグイン更新
:Lazy sync         " インストール+更新+クリーン
:Lazy profile      " 起動時間プロファイル
```

### インストール済みプラグイン

#### 基本セット
- **nvim-treesitter** - 構文ハイライト・コード解析
- **nvim-treesitter-textobjects** - Treesitterベースのテキストオブジェクト
- **telescope.nvim** - ファジーファインダー
- **telescope-fzf-native.nvim** - Telescopeのfzfネイティブソーター
- **plenary.nvim** - Lua関数ライブラリ（Telescope依存）
- **alpha-nvim** - スタート画面
- **lualine.nvim** - ステータスライン
- **nvim-web-devicons** - アイコン表示

#### LSP環境
- **nvim-lspconfig** - LSPクライアント設定
- **mason.nvim** - LSPサーバー管理UI
- **mason-lspconfig.nvim** - Mason↔lspconfig連携
- **mason-tool-installer.nvim** - フォーマッター・リンターの自動インストール

#### フォーマット・Lint・デバッグ
- **conform.nvim** - フォーマッター統合
- **nvim-lint** - リンター統合
- **nvim-dap** - デバッグアダプター統合
- **nvim-dap-ui** - デバッグUI
- **nvim-dap-virtual-text** - デバッグ情報のインライン表示
- **mason-nvim-dap.nvim** - DAPアダプター管理

#### 補完環境
- **nvim-cmp** - 補完エンジン
- **cmp-nvim-lsp** - LSP補完ソース
- **cmp-buffer** - バッファ補完ソース
- **cmp-path** - パス補完ソース
- **cmp-cmdline** - コマンドライン補完ソース
- **LuaSnip** - スニペットエンジン
- **cmp_luasnip** - スニペット補完統合

#### 編集補助・表示
- **nvim-autopairs** - 括弧の自動補完
- **nvim-ts-autotag** - HTML/XMLタグの自動補完
- **nvim-surround** - 囲み文字操作
- **Comment.nvim** - コメント操作
- **nvim-colorizer.lua** - カラーコード表示
- **ccc.nvim** - カラーピッカー
- **im-select.nvim** - 入力ソース切り替え

#### AI補完
- **copilot.lua** - GitHub Copilot統合（インライン提案・パネル表示）

#### Git統合
- **gitsigns.nvim** - Git変更可視化・操作
- **lazygit統合** - toggletermでLazygit起動（`<leader>lg`）

#### ファイル・プレビュー・メモ
- **yazi.nvim** - Yazi統合
- **peek.nvim** - Markdownプレビュー
- **live-server.nvim** - HTMLライブプレビュー
- **obsidian.nvim** - Obsidian vault統合

#### Dev Container
- **devcontainer-cli.nvim** - Dev Container CLI統合
- **toggleterm.nvim** - ターミナル統合

---

## ディレクトリ構成

```
~/.config/nvim/
├── init.lua                 # エントリーポイント
├── lua/
│   ├── core/
│   │   ├── options.lua      # 基本設定
│   │   ├── keymaps.lua      # キーマッピング
│   │   └── autocmds.lua     # オートコマンド
│   └── plugins/
│       ├── init.lua         # lazy.nvim設定
│       ├── treesitter.lua   # 構文ハイライト
│       ├── telescope.lua    # ファジーファインダー
│       ├── lsp.lua          # LSP設定
│       ├── completion.lua   # 補完設定
│       ├── gitsigns.lua     # Git統合
│       ├── lazygit.lua      # Lazygit統合
│       ├── conform.lua      # フォーマッター
│       ├── lint.lua         # リンター
│       ├── dap.lua          # デバッガー
│       ├── devcontainer.lua # Dev Container統合
│       └── *.lua            # その他プラグイン設定
└── README.md                # このファイル
```

---

## トラブルシューティング

### プラグインがインストールされない

```vim
:Lazy sync
```

lazy.nvimを手動で再インストール:
```bash
rm -rf ~/.local/share/nvim/lazy/
nvim
```

### LSPが動作しない

1. **LSPサーバー状態確認:**
```vim
:LspInfo
:Mason
```

2. **健全性チェック:**
```vim
:checkhealth lspconfig
```

3. **手動インストール例（TypeScript）:**
```bash
npm install -g typescript typescript-language-server
```

### 補完が表示されない

```vim
:CmpStatus
```

インサートモードで `<C-Space>` を押して手動起動を試す

### Telescope grep検索が失敗する

ripgrepがインストールされているか確認:
```bash
which rg
# なければ: brew install ripgrep
```

### Treesitterハイライトが不安定

```vim
:TSUpdate              " パーサー更新
:TSInstall javascript  " 特定言語の再インストール
```

### 起動が遅い

起動時間を確認:
```vim
:Lazy profile
```

問題のあるプラグインを特定して、遅延ロード設定を調整

### 設定をリセットしたい

```bash
# バックアップから復元
cp ~/.config/nvim/lua/core/options.lua.backup ~/.config/nvim/lua/core/options.lua

# 完全リセット
rm -rf ~/.config/nvim/
rm -rf ~/.local/share/nvim/
rm -rf ~/.local/state/nvim/
```

---

## カスタマイズ

### 新しいキーマッピングを追加

`lua/core/keymaps.lua` を編集:

```lua
vim.keymap.set('n', '<leader>xx', '<cmd>YourCommand<CR>', { desc = '説明' })
```

### 新しいLSPサーバーを追加

`lua/plugins/lsp.lua` の `ensure_installed` に追加:

```lua
ensure_installed = {
  'lua_ls',
  'ts_ls',
  'your_new_lsp',  -- 追加
}
```

### 新しいプラグインを追加

`lua/plugins/` に新しいファイルを作成:

```lua
-- lua/plugins/your-plugin.lua
return {
  'author/plugin-name',
  config = function()
    -- 設定
  end,
}
```

`lua/plugins/init.lua` に追加:
```lua
{ import = 'plugins.your-plugin' },
```

---

## よくある質問

### Q: どのファイルから編集すればいい？

**A:** 目的別に以下を編集してください：
- 基本設定: `lua/core/options.lua`
- キーマッピング: `lua/core/keymaps.lua`
- 自動化: `lua/core/autocmds.lua`
- プラグイン設定: `lua/plugins/*.lua`

### Q: プラグインを削除するには？

**A:** 該当ファイルを `lua/plugins/` から削除して、`:Lazy sync`

### Q: タブ幅を変更するには？

**A:** `lua/core/options.lua` で設定:
```lua
vim.opt.tabstop = 2      -- タブ幅
vim.opt.shiftwidth = 2   -- インデント幅
```

### Q: テーマを変更するには？

**A:** カラースキームプラグインを追加:
```lua
-- lua/plugins/colorscheme.lua
return {
  'folke/tokyonight.nvim',
  lazy = false,
  priority = 1000,
  config = function()
    vim.cmd([[colorscheme tokyonight]])
  end,
}
```

---

## パフォーマンス

### 期待される起動時間

- 初回起動: 1-2分（プラグインインストール）
- 通常起動: 50-100ms
- プラグインなし起動: 20-30ms

### 最適化のヒント

1. **遅延ロード活用:** プラグインに `event`、`cmd`、`ft` を設定
2. **不要なプラグイン無効化:** `performance.rtp.disabled_plugins` に追加
3. **大規模ファイル対策:** `autocmds.lua` の大規模ファイル最適化が自動適用

---

## 更新履歴

- **2024-12**: 初期リリース
  - LSP統合
  - Telescope検索
  - Treesitter構文ハイライト
  - nvim-cmp補完
  - Gitsigns Git統合
- **2025**: 機能追加
  - GitHub Copilot統合（AI補完）
  - Dev Container統合
  - Lazygit統合

---

## ライセンス

このNeovim設定はMITライセンスの下で公開されています。

## 参考リンク

- [Neovim公式](https://neovim.io/)
- [lazy.nvim](https://github.com/folke/lazy.nvim)
- [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig)
- [Telescope](https://github.com/nvim-telescope/telescope.nvim)
- [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter)
