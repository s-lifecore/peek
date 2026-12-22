# peek

WSL / Linux / macOS ターミナルから各種ファイルを開く CLI ビューアです。  
ブラウザでの高品質レンダリングと、ターミナルを離れない TUI モードの両方に対応しています。

```bash
peek README.md          # ブラウザで開く（デフォルト）
peek -t README.md       # TUI で開く
peek -s                 # 設定画面を開く
```

---

## 特徴

- **Markdown レンダリング** — 見出し・表・コードブロック・チェックリストをきれいに表示
- **TUI モード** — `-t` でターミナルを離れずに表示（textual ベース）
- **TUI エディタ** — `-t -e` でリアルタイムプレビュー付きの分割エディタ
- **ブラウザモード** — OS を自動検出し、適切なブラウザで開く
- **PDF ビューア** — ブラウザのネイティブ PDF ビューア、TUI では pdftotext でテキスト抽出
- **画像ビューア** — PNG / JPG / GIF / WEBP / SVG をブラウザで表示、TUI では chafa でプレビュー
- **CSV / TSV ビューア** — ブラウザでソート対応テーブル表示、TUI ではテキスト表形式
- **HTML プレビュー** — `.html` `.htm` を実際の表示で確認、ワンクリックでコード表示に切り替え。`-e` では編集しながらプレビュー
- **コードビューア** — `.py` `.js` `.css` など 40 以上の言語をシンタックスハイライト表示・編集対応
- **diff ビューア** — `peek file1 file2` で差分表示、`git diff | peek` でパイプ入力にも対応
- **テキスト表示** — 行番号付きで等幅フォント表示
- **汎用テキスト表示** — 拡張子のない設定ファイルや未対応拡張子もプレーンテキストとして表示
- **URL 表示** — `peek https://...` でリモートファイルを直接取得して表示
- **プリントモード** — `-p` でターミナルに ANSI フォーマット出力（パイプ対応）
- **PDF 生成** — `.md` から PDF を直接生成（pandoc / weasyprint 対応）
- **ライブ編集モード** — `-e` でサーバーをバックグラウンドに切り離し、ブラウザ上でリアルタイム編集
- **自動アップデート** — 起動時に1日1回リリースを確認し、Git 版は安全な状態なら自動更新
- **名前を付けて保存** — ブラウザのネイティブファイルダイアログで保存先を指定
- **設定画面** — `-s` でテーマ・カラー・フォント・キーバインドを TUI で変更
- **マルチプラットフォーム** — WSL / Linux / macOS に対応
- **ファイルダウンロード** — Windows は `C:\Users\...\Downloads\` へ、Linux / macOS は `~/Downloads/` に保存
- **セキュリティ** — アクセストークン認証、nh3 による XSS サニタイズ、CSP / Referrer-Policy ヘッダー付き
- **もしかして？** — 不明なオプション入力時に近いコマンドを提案
- **peak コマンド** — `peak` と打ち間違えたときにグラフアニメーションを表示（`sl` と同じ立場）

---

## インストール

### APT（Debian / Ubuntu / WSL）

GitHub Releases から `.deb` を取得して、APT でインストールできます。

```bash
VERSION=1.22.0
wget "https://github.com/s-lifecore/peek/releases/download/v${VERSION}/peek_${VERSION}_all.deb"
sudo apt install "./peek_${VERSION}_all.deb"
```

APT が Python 仮想環境を作成し、必要な Python パッケージもセットアップします。更新時は新しい `.deb` を取得して同じ `apt install ./peek_..._all.deb` を実行してください。削除は `sudo apt remove peek` です。

Git 版は `peek` の起動時に1日1回リリースを確認し、作業ツリーにローカル変更がなければ最新版へ自動更新します。ローカル変更がある場合は自動更新せず、`peek --update` で手動更新できます。APT 版は `peek --update` を実行すると、最新版の `.deb` を取得して `sudo apt install` するコマンドが表示されます。

リポジトリをクローンして開発版を使う場合は、以下のセットアップ手順を利用してください。

### 1. リポジトリをクローン

```bash
git clone https://github.com/s-lifecore/peek.git ~/peek
cd ~/peek
```

### 2. セットアップスクリプトを実行

Python の仮想環境を作成し、依存パッケージをインストールします。

```bash
chmod +x setup.sh
./setup.sh
```

### 3. PATH を通す

**Bash の場合 (WSL / Linux):**
```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

**Zsh の場合 (macOS / Linux):**
```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

### 4. 動作確認

```bash
peek --version
```

---

## 使い方

```bash
peek [オプション] <ファイル または URL>
```

### ブラウザモード（デフォルト）

```bash
peek README.md                      # OS を自動検出してブラウザで開く
peek -b README.md                   # 同上（明示指定）
peek -w README.md                   # Windows のデフォルトブラウザで開く
peek -l notes.txt                   # Linux のデフォルトブラウザで開く
peek -m README.md                   # macOS のデフォルトブラウザで開く
peek index.html                     # Web ページをプレビュー（コード表示に切り替え可）
peek -e index.html                  # 左: エディタ、右: HTML プレビュー
peek https://example.com/file.md    # URL から直接取得して表示
```

**HTML プレビューについて:**

- 相対パスの CSS・JS・画像は、HTML と同じフォルダ以下にあるものだけ読み込みます（`.env` などの隠しファイルは対象外）。`/style.css` のようなルート相対パスには対応していません
- ページ内の JavaScript は隔離された sandbox で動作します。`localStorage` や、ローカルの JSON などを `fetch` で読む処理は動きません
- CDN など外部の `https` リソースは読み込まれます
- URL から開いた HTML では、相対パスの CSS・画像などは読み込まれません
- 編集モードでは入力が止まるとプレビューを再読み込みするため、プレビュー側のスクロール位置は先頭に戻ります

### TUI モード

```bash
peek -t README.md       # ターミナル内で Markdown をレンダリング
peek -t notes.txt       # 行番号付きテキスト表示
peek -t document.pdf    # pdftotext でテキスト抽出して表示
peek -t photo.png       # chafa でターミナル内プレビュー
peek -t data.csv        # テキスト表形式で表示
peek -t script.py       # シンタックスハイライト表示
peek -t -e index.html   # HTML ファイルをエディタで開く
```

**操作キー（デフォルト設定）:**

| キー | 動作 |
|------|------|
| `Ctrl+Q` | 終了 |
| `↑` `↓` / `j` `k` | スクロール |
| `Page Up` `Page Down` / `Ctrl+U` `Ctrl+D` | ページスクロール |
| `Home` `End` | 先頭 / 末尾 |
| `g` `G` | 先頭 / 末尾へジャンプ（Vim モード時） |

> キーバインドは `peek -s` で変更できます。Vim スタイル（`:q` / `:q!`）も選択可能です。

### TUI エディタモード

```bash
peek -t -e README.md    # 左: エディタ、右: Markdown プレビュー（リアルタイム）
```

**操作キー（デフォルト設定）:**

| キー | 動作 |
|------|------|
| `Ctrl+S` | 保存 |
| `Ctrl+Q` | 終了 |

### URL 表示

```bash
peek https://raw.githubusercontent.com/user/repo/main/README.md
peek -t https://example.com/script.py    # TUI で表示
peek -p https://example.com/notes.txt    # ターミナルに出力
```

ファイルをローカルにダウンロードせず、直接表示できます。  
Content-Type ヘッダーまたは URL の拡張子からファイル形式を自動判定します。

### プリントモード

```bash
peek -p README.md           # Markdown を ANSI フォーマットで出力
peek -p script.py           # シンタックスハイライト付きで出力
peek -p data.csv            # テーブル形式で出力
peek -p README.md | head -20    # パイプ対応
```

ブラウザ・TUI を起動せず、Rich によるフォーマット出力をターミナルに直接表示します。  
`head` や `grep` などとパイプで組み合わせて使えます。

### 編集モード（ブラウザ）

```bash
peek -e README.md
```

サーバーをバックグラウンドに切り離し、ターミナルを解放します。  
ブラウザ上でリアルタイム編集・保存ができます（Markdown はプレビュー付き）。  
終了するにはターミナルに表示された PID を使って `kill <PID>` します。

> **新規ファイル:** 存在しないファイル名を指定すると自動で作成します。

### 設定画面

```bash
peek -s
```

TUI の設定画面が起動します。保存すると `~/.config/peek/settings.json` に記録され、次回起動から反映されます。

| 設定項目 | 選択肢 |
|----------|--------|
| テーマ | Catppuccin Mocha（デフォルト）/ Latte / Nord / Gruvbox Dark / Tokyo Night / カスタム |
| カスタムカラー | bg / surface / overlay / text / muted / accent を hex 指定 |
| 本文フォント | システム標準 / Noto Sans JP / Inter / Georgia |
| コードフォント | システム標準 / JetBrains Mono / Fira Code / Source Code Pro |
| フォントサイズ | 小 (13px) / 中 (15px) / 大 (17px) |
| 終了キー | Ctrl+Q / q / Escape / Vim（`:q` / `:q!`） |
| 保存キー | Ctrl+S / F5 / Vim（`:w` / `:wq` / `:x`） |

> Noto Sans JP・Inter・JetBrains Mono・Fira Code・Source Code Pro は Google Fonts から自動読み込みされます。

---

## コマンドオプション

| オプション | 説明 |
|------------|------|
| `-t`, `--tui` | ターミナル内 TUI モードで表示 |
| `-b`, `--browser` | ブラウザで開く（デフォルト・OS 自動検出） |
| `-w`, `--windows` | ブラウザ: Windows のデフォルトブラウザ・Windows Downloads に保存 |
| `-l`, `--linux` | ブラウザ: Linux のデフォルトブラウザ・`~/Downloads/` に保存 |
| `-m`, `--mac` | ブラウザ: macOS のデフォルトブラウザ・`~/Downloads/` に保存 |
| `-e`, `--edit` | 編集モード: バックグラウンドサーバー + ブラウザライブエディタ（`-t` と組み合わせで TUI エディタ） |
| `-p`, `--print` | ターミナルに ANSI フォーマット出力（Markdown / コード / CSV 対応・パイプ可） |
| `-s`, `--settings` | TUI 設定画面を開く（単独フラグ） |
| `--update` | 公開済み最新版を確認して更新 |
| `--help-ja` | 日本語ヘルプを表示 |
| `--help-en` | 英語ヘルプを表示 |
| `--version` | バージョンを表示 |

---

## 対応ファイル形式

ここに記載のない拡張子や拡張子のないファイルも、UTF-8 テキストとしてブラウザ・TUI・プリントモードで表示できます。NUL バイトを含む明らかなバイナリファイルはテキスト表示の対象外です。

| 拡張子 | ブラウザモード | TUI モード |
|--------|---------------|-----------|
| `.md` `.markdown` | Markdown レンダリング（コードブロック・表・チェックリスト対応） | Markdown レンダリング |
| `.txt` | 行番号付きプレーンテキスト | 行番号付きプレーンテキスト |
| `.pdf` | ブラウザのネイティブ PDF ビューア | pdftotext でテキスト抽出（要 poppler-utils） |
| `.png` `.jpg` `.jpeg` `.gif` `.webp` `.svg` | 画像を直接表示 | chafa でターミナルプレビュー（要 chafa） |
| `.csv` `.tsv` | ソート可能なテーブル表示 | テキスト表形式 |
| `.html` `.htm` | 実際の表示をプレビュー（コード表示に切り替え可） | Rich でシンタックスハイライト |
| `.py` `.js` `.ts` `.css` `.go` `.rs` `.json` `.yaml` ... | シンタックスハイライト表示（40以上の言語） | Rich でシンタックスハイライト |
| `.diff` `.patch` | 差分シンタックスハイライト | Rich でシンタックスハイライト |

> **TUI で PDF を表示:** `sudo apt install poppler-utils`（Linux / WSL）/ `brew install poppler`（macOS）  
> **TUI で画像を表示:** `sudo apt install chafa`（Linux / WSL）/ `brew install chafa`（macOS）

---

## peak コマンド

`peek` を `peak` と打ち間違えると、折れ線グラフが左から右へ伸びて頂点（★）に達するアニメーションが表示されます。  
`sl` と `ls` と同じ立場のコマンドです。

```bash
peak            # グラフアニメーションを表示
peak -v         # バージョンを表示（peak --version も同様）
```

> 既に `peak` という別コマンドがインストールされている場合はスキップされます。

---

## サーバーの停止

**通常ブラウザモード (`peek file.md`):**  
ターミナルで `Ctrl+C` を押すとサーバーが終了します。

**編集モード (`peek -e file.md`):**  
起動時に表示された PID で停止します。

```
peek: README.md  [Windows] [edit]
      http://localhost:8899/?token=***
      PID 12345 — kill 12345 to stop
```

```bash
kill 12345
```

**TUI モード (`peek -t file.md`):**  
設定した終了キー（デフォルト: `Ctrl+Q`）で終了します。

---

## アップデート

通常起動時に1日1回リリースを確認します。Git 版はローカル変更がない場合に自動更新されます。すぐに確認・更新したい場合は次を実行してください。

```bash
peek --update
```

Git 版は公開済みタグと依存関係を取得します。ローカル変更がある場合は上書きせず停止します。APT 版は最新版の `.deb` を取得してインストールするコマンドを案内します。

---

## 仕組み

**ブラウザモード（デフォルト）:**
1. Flask がローカルサーバーを起動（ポート 8899〜8999 を自動選択）
2. OS を自動検出して適切なコマンドでブラウザを開く
   - WSL: `cmd.exe /c start <URL>` または `wslview`
   - Linux: `xdg-open` / `firefox` / `chromium` など
   - macOS: `open <URL>`
3. `.md` は markdown2 でサーバーサイドレンダリング
4. アクセストークンによるセッション認証でローカル外からのアクセスを防止
5. nh3（Rust 製 ammonia バインディング）でサーバーサイド XSS サニタイズ、DOMPurify でクライアントサイドも二重防御
6. `.html` のプレビューは sandbox 付き iframe に隔離し、読み取り専用の別トークンで配信
7. CSP・Referrer-Policy・X-Frame-Options 等のセキュリティヘッダーを全レスポンスに付与

**TUI モード (`-t`):**
1. textual がターミナル上に直接レンダリング
2. `.md` は Markdown ウィジェットでレンダリング、`.txt` は行番号付きスクロール表示
3. `.pdf` は pdftotext でテキスト抽出して表示（未インストールの場合はブラウザ案内）
4. 画像は chafa でターミナルプレビュー（未インストールの場合はブラウザ案内）
5. `.csv` / `.tsv` はデリミタを自動検出してテキスト表形式で表示
6. `peek -s` で設定したテーマ・カラー・フォント・キーバインドを反映

WSLg は不要です。

---

## 依存関係

- Python 3.10+
- [Flask](https://flask.palletsprojects.com/) — ローカル HTTP サーバー
- [markdown2](https://github.com/trentm/python-markdown2) — Markdown レンダリング
- [nh3](https://github.com/messense/nh3) — Rust 製 HTML サニタイザー（XSS 防止）
- [WeasyPrint](https://weasyprint.org/) — HTML → PDF 変換（PDF 生成機能用）
- [textual](https://github.com/Textualize/textual) — TUI フレームワーク（`-t` / `-s` モード用）

セットアップスクリプトが仮想環境を作成し自動でインストールします。  
PDF 生成は [pandoc](https://pandoc.org/) が入っていれば優先的に使用されます。

---

## 注意事項

**`peek` だけ打ったら何も起きない / エラーになる**

ファイルパスが必要です。使い方の概要が表示されます。

```
$ peek
peek 1.18.x  —  ファイルビューア for WSL / Linux / macOS

  使い方: peek [オプション] <ファイル>

    peek README.md          ブラウザで開く（デフォルト）
    peek -t README.md       TUI で開く
    peek -t -e README.md    TUI エディタ（リアルタイムプレビュー）
    peek -e README.md       ブラウザライブエディタ
    peek -s                 設定（テーマ・カラー・フォント・キーバインド）

  詳細: peek --help-ja  /  peek --help-en
```

**`peek -list` など存在しないオプションを指定した**

不明なオプションはエラーになり、近いコマンドを提案します（もしかして？）。

```
$ peek -tui README.md
peek: 不明なオプション '-tui'
      もしかして: --tui
      詳細: peek --help-ja  /  peek --help-en
```

**`peek: command not found` と表示される**

PATH が通っていません。以下を実行してください。

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

**ブラウザが自動で開かない**

ターミナルに表示された URL を手動でブラウザに貼り付けてください。

```
peek: README.md  [Windows]
      http://localhost:8899/?token=***   ← これをブラウザのアドレスバーに入力
      Ctrl+C to close
```

**PDF を TUI で表示したい**

`pdftotext` が必要です。

```bash
sudo apt install poppler-utils   # WSL / Linux
brew install poppler             # macOS
```

**画像を TUI で表示したい**

`chafa` が必要です。

```bash
sudo apt install chafa   # WSL / Linux
brew install chafa       # macOS
```

**ポートが毎回変わる**

8899〜8999 の範囲で空いているポートを自動選択するため、起動のたびに変わる場合があります。  
ターミナルに表示された URL を使ってください。

---

## バグ報告・機能追加の要望

GitHub Issues からお気軽にどうぞ。

- **バグ報告・機能追加:** [github.com/s-lifecore/peek/issues](https://github.com/s-lifecore/peek/issues)

---

## ライセンス

[MIT License](LICENSE)

## 作成者

- 作者: [s-lifecore](https://github.com/s-lifecore)
