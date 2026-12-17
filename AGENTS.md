# AGENTS.md

This file provides guidance to coding agents (Claude Code, Codex) when working with code in this repository.

## System Overview

This is a dotfiles repository using Nix with Home Manager for declarative package and configuration management on macOS. Homebrew (via Brewfile) is used for GUI applications that are not available in Nix.

## Common Commands

```bash
# Apply Nix/Home Manager configuration
make nix

# Install Homebrew packages
make brew
```

## Architecture

### Core Structure

- `nix/flake.nix`: Nix flake definition
- `nix/home.nix`: Main Home Manager configuration (imports program modules and defines packages)
- `nix/programs/`: Per-program Nix configurations
- `config/`: Application configuration files (symlinked to `$HOME`)
- `Brewfile`: Homebrew packages (primarily GUI applications)
- `install.sh`: Script to install Nix and apply Home Manager configuration

### Adding New Packages

- CLI tools: add to `home.packages` in `nix/home.nix`
- Programs with configuration: create `nix/programs/<tool>.nix` and import it in `nix/home.nix`
- GUI apps: add a `cask` to `Brewfile`
- 一部の PC でしか使わないパッケージも、構成としてはリポジトリに入れておき、入れない PC では dotfiles 直下の `packages.ignore`（git 管理外）に名前を 1 行に 1 つ書いて外す。無ければ `make nix`・`make brew` が `packages.ignore.sample` をコピーして作る。`Brewfile` の `brew`・`cask`（tap 付きの cask は tap を除いた名前でもよい）と、`nix/home.nix` の `home.packages`（`nix/ignore.nix` で絞る）が対象で、`programs.*` が入れるパッケージは対象外。テストは `tests/ignore_test.sh`
- 会社の PC では Google Chrome と Slack を jamf が入れる。brew が取り込もうとすると macOS のアプリ管理の保護で失敗するため、会社の PC では `packages.ignore` に `google-chrome` と `slack` を書く

### Configuration Files Management

- Place application config files in `config/` directory matching the target location structure
- Files in `config/` are symlinked to `$HOME/` by Home Manager or manually
- For Nix-managed programs, prefer using Home Manager's native configuration options
- `make nix` は実行時の `HOME` と `USER` を Home Manager に渡し、実ファイルへのリンクは実行した dotfiles のパスを使う
- Neovim の `~/.config/nvim` は `config/.config/nvim/` を指す。lazy.nvim の初回インストールや更新で `lazy-lock.json` が書き戻される
- ghq の root 外に実体を置く必要があるリポジトリ（Obsidian の vault など）は、`nix/programs/ghq.nix` で `mkOutOfStoreSymlink` を使い、ghq 側のパスから実体へのシンボリックリンクを張る
- ツール自身が設定ファイルに書き戻す場合は、Nix store へのリンク（`home.file` の通常の `source`・`text`）を使わない。読み取り専用のため書き込みが失敗する。dotfiles の中の実ファイルをそのまま書き換えてよいなら `mkOutOfStoreSymlink` でリンクする。ツールが書き込む区画を dotfiles に入れたくないなら、`home.activation` で書き込み可能な実ファイルとしてコピーし、ツールが書き込む区画だけ引き継ぐ
- `mkOutOfStoreSymlink` でフォルダごと張っていたリンクを、中のファイルやフォルダごとのリンクに分けるときは、`make nix` の前に古いフォルダのリンクを外して空のフォルダを作っておく。古いリンクが残っていると、Home Manager はそれをたどって dotfiles の中に新しいリンクを張り、本物のファイルを `*.backup` に退避してしまう
- 起動中に設定を読み込むツールは `home.activation` で明示的に再起動・再読込する。Home Manager はシンボリックリンクを張り替えるだけで、稼働中のプロセスには何も伝えない。launchd agent も plist が前回と同一なら Home Manager 側の処理ごとスキップされるため、設定だけを変えても反映されない。SketchyBar は `launchctl kickstart -k` で再起動し、AeroSpace は `aerospace reload-config` で読み直す

### Obsidian

- vault は `~/.obsidian/memo`（雑なメモ。`sora-ichigo/memo`）と `~/.obsidian/personal`（整理した個人の資料。`sora-ichigo/personal`）の 2 つで、vault ごとに private の GitHub リポジトリにする。ghq からは `ghq.nix` でリンクする
- 1 つのリポジトリにまとめない。AI エージェントがリポジトリを取ってきたときに、ほかの vault の中身で文脈が汚れないようにするため
- vault の中身は `make obsidian`（`obsidian.sh`）で `~/.obsidian/` に取ってくる。clone は初回だけで、以後の同期は Obsidian Git が受け持つため、`make nix` には入れない。`make nix` が先に共通設定のリンクを置いて vault のフォルダが空でなくなるので、`git clone` ではなく `git init` してから既定のブランチを checkout する。コミットがある vault は触らない。続けて memo と personal を Obsidian の vault の一覧（`~/Library/Application Support/obsidian/obsidian.json`）に登録する。Obsidian は登録されていない vault を `obsidian://` の URI でも開けないため。Obsidian は起動中にこのファイルを上書きするので、起動中なら登録を飛ばして警告だけ出す
- プラグインと共通の設定は `config/obsidian/` に 1 か所だけ置き、`nix/programs/obsidian.nix` で各 vault の `.obsidian/` に `mkOutOfStoreSymlink` でリンクする。Obsidian が設定を書き戻すので、Nix store ではなく dotfiles の実ファイルを指す。vault を足すときは `obsidian.nix` の `vaults` に、プラグインを足すときは `sharedConfigs` に足す
  - 共通: `plugins/` の中のプラグイン（フォルダごと）・`snippets/`・`themes/`・`hotkeys.json`・`appearance.json`・`community-plugins.json`・`core-plugins.json`・`types.json`・`page-preview.json`・`backlink.json`・`canvas.json`・`.obsidian.vimrc`（vault 直下）
  - vault ごと（各 vault のリポジトリで管理）: 新規ノートの置き場所が vault で違う `app.json`（エディタの設定もここに入る）、新しい図の置き場所が vault で違う Excalidraw の `plugins/obsidian-excalidraw-plugin/data.json`（本体の `main.js`・`manifest.json`・`styles.css` はファイルごとに共通のものへリンクする）、その vault のファイルを指す `bookmarks.json`・`graph.json`。`workspace.json` は git 管理しない
  - 各 vault の `.gitignore` で、共通設定のパス・`workspace.json`・`workspace-mobile.json`・`.trash/`・`.DS_Store` を除外する
  - Excalidraw 以外のプラグインの設定（`plugins/*/data.json`）はフォルダごと共通なので、vault ごとには変えられない
- memo は年で分ける。ノートと単独の図は作った年のフォルダ（`2024/` など）、ノートに埋め込む図はノートと同じフォルダの下の `attachments/`、使わなくなった daily などは `archive/` に置く。新規ノートと新しい図は今年のフォルダにできるので、年が変わったら memo の `app.json` の `newFileFolderPath` と Excalidraw の `data.json` の `folder` を新しい年に書き換える。personal の Excalidraw の `folder` は空（vault 直下）にしてあり、図はノートに埋め込むコマンドかフォルダの右クリックから作る。添付はノートと同じフォルダの下の `attachments/` に置く。テンプレートは使わない
- memo の `archive/` は普段は見えなくする。CSS スニペット `snippets/hideArchive.css` でファイルエクスプローラーから隠し、memo の `app.json` の `userIgnoreFilters` で検索・クイックスイッチャー・グラフから外す。見たいときは設定の外観で `hideArchive` をオフにする
- Obsidian Sync は使わない。同期は Obsidian Git プラグイン（`plugins/obsidian-git/`）で、起動時と 5 分おきに pull し、編集が止まって 3 分たつと commit して、pull（rebase）してから push する
- スマホには vault を置かない。スマホからは Claude アプリや GitHub アプリで GitHub 上のリポジトリを触る

### AeroSpace のワークスペース配置

- Rex・Obsidian・Chrome・Slack をワークスペース 1〜4 に振り分け、`alt-shift-a`（`config/.config/aerospace/arrange.sh`）で並べ直す
- 外部ディスプレイがあるときは、2（Obsidian）と 4（Slack）を `workspace-to-monitor-force-assignment` でサブモニターに固定する。モニターが 1 枚のときは割り当てが一致せず、メインに表示される
- モニターが 2 枚のときは Slack を 2 に移し、サブモニターで Obsidian と縦に並べる。ワークスペース 2 は起動時にメインモニター（横長）で作られて横並びになるため、縦長のサブモニターに合わせて `layout v_tiles` で縦並びにする。AeroSpace にはモニター数の条件もモニターの抜き差しを受け取るコールバックもないため、`config/.config/aerospace/place_slack.sh` を Slack のウィンドウが開いたとき（`on-window-detected`）と SketchyBar の `display_change` イベントで呼んで振り分ける
- SketchyBar（`config/.config/sketchybar/`）は常には出さず、ワークスペースを切り替えたときと、`alt-shift-数字` でウィンドウを別のワークスペースに移したときだけ画面下の中央に chip として浮かべ、1.5 秒で隠す（`plugins/chip.sh`）。`alt-b` で出したままにでき、もう一度押すと隠す。フォーカスが変わっただけのときは出さない。バーの幅は中身に合わせて変わらないため、出すたびに画面幅とワークスペースの数から左右の `margin` を計算する。隠すときは `y_offset` で画面の外に出す。macOS 標準のメニューバーはコントロールセンター・通知センター・アプリのメニューを使うため残す

### Rex

- Superlogical の Rex（libghostty ベースのターミナル）を `Brewfile` の cask `rex-app` で入れる。設定は `config/.config/rex/init.lua`（Lua）を `nix/programs/rex.nix` で `~/.config/rex/init.lua` にリンクする。Rex は設定ファイルの変更を監視しないため、`home.activation` で `rex config reload` を呼ぶ
- UI の外観、テーマ、ペイン、サイドバー、タブの設定は `nix/programs/rex.nix` で macOS の設定として適用する。起動中に適用した外観は Rex アプリを起動し直すと読み込まれる
- ペインの分割と移動は tmux と同じキーにする。prefix の `Ctrl-t` に続けて、`v`・`|` で左右、`-` で上下に分割し、`h`・`j`・`k`・`l` で移動し、`z` でペインを一時的に最大化し（もう一度押すと戻る）、`c` で新しいタブを開き、`L` で直前に見ていた場所に戻り（`client.navigate.back`）、`[` で copy mode に入る（`pane.copy_mode.enter`）。Rex の中で tmux を動かすと prefix を Rex が先に取るため、Rex では tmux を使わない。`|` は `Shift-\` と書く（`|` のままだと読み込みエラーになる）。書き換えたら `rex config check <path>` で確かめる
- セッションはリポジトリごとに分ける。`Ctrl-t` → `T`（コマンドパレットでは「Open Repository…」）で、ghq のリポジトリを Rex の選択画面（`rex.ui.pick`）に出し（`-worktrees/` は除く）、リポジトリ名と同じラベルのセッションがあればそこへ移り、なければ `session.create` で作って移る。すべて `init.lua` のアクションの中で動かす。`rex.exec` は `~/.zshrc` を読まないため、Homebrew の `ghq` を優先する PATH を渡す。`rex.ui.pick` はキーかコマンドパレットから動かしたアクションの中でしか使えず、CLI から呼んでも一覧は出ない
- Rex を Claude Code と Codex から操作する skill は `config/agents/skills/rex/` に置く。`rex skill setup` は `~/.claude/skills` と `~/.claude/settings.json` に書き込もうとするが、どちらも Nix store へのリンクで書き込めないため使わない。skill は Rex の CLI が出す手引きを読ませるだけの短いもので、手引きは Rex を更新すると新しくなる。Rex の環境をセッションの始めに伝える hook は `config/.claude/settings.json` の `SessionStart` に書く

### 日本語入力（macSKK）

- macSKK は `Brewfile` の cask で入れ、辞書は `nix/programs/macskk.nix` の `home.activation` でコンテナ内の辞書フォルダにコピーする。サンドボックス内で動くため、Nix store へのシンボリックリンクではなく実ファイルとして置く。同じフォルダには macSKK がユーザー辞書を書き込む
- 辞書は nixpkgs の `skkDictionaries.l`（`SKK-JISYO.L`）と、Mozc のオープンソース版の辞書から生成する `SKK-JISYO.mozc` の 2 つ。`SKK-JISYO.L` は「深掘り」のような新しめの口語が弱いため Mozc で補う。`nix/programs/macskk/mozc2skk.py` が Mozc の読みと表記を macSKK が読める辞書の形式に変換し、候補は Mozc のコストが低い順に並べる。表記の末尾のひらがなが読みの末尾と一致すれば、送りありの見出し（`深掘り` → `ふかぼr /深掘/`）も作る。読みをカタカナにしただけの候補は `q` で出せるので除く。macSKK の辞書の文字コードの既定に合わせて EUC-JP で書き出し、EUC-JP で表せない候補は捨てる
- 自分で足す単語は、private リポジトリ `sora-ichigo/skk-dict` の `SKK-JISYO.private`（UTF-8）に書く。dotfiles は public なので単語を入れない。`ghq get -p sora-ichigo/skk-dict` で取ってきてあれば、`make nix` が EUC-JP に変換してほかの辞書と同じフォルダにコピーし、無ければ飛ばす。単語を足したら push して `make nix` する
- コンテナは macSKK の初回起動時に macOS が作るため、無ければコピーを飛ばす。`make brew` → ログアウト・ログイン → 入力ソースに追加 → `make nix` の順で入れる。辞書は置いただけでは有効にならないので、macSKK の設定画面で一度有効にする。候補は設定画面の辞書の並び順で上にある辞書から出る
- macOS はほかのアプリのコンテナへのターミナルからの書き込みを拒否するため、ターミナルにフルディスクアクセスが無いとコピーは失敗する。失敗しても activation は止めず警告だけ出すので、その場合は Finder で辞書フォルダにコピーする
- zsh の `select_worktree` は `Ctrl-s` に割り当て、端末の出力が止まらないよう `no_flow_control` にしている

### キーボード（Karabiner-Elements と Keychron K7 Max）

- Karabiner-Elements の設定は `config/.config/karabiner/karabiner.json` を使う。Home Manager でディレクトリごとリンクし、設定画面からの変更を dotfiles に書き戻せるようにする。既存の設定ディレクトリは初回の `make nix` で `~/.config/karabiner.backup` に退避する。自動バックアップと読み込み用のアセットは端末内に置く

- Mac と Galaxy Z Fold の両方で使うため、Karabiner ではなく Keychron Launcher（https://launcher.keychron.com ）でキーボード本体にキーマップを書き込む。Karabiner の設定は内蔵キーボードなど別のキーボード用で、K7 Max は対象にしない（二重に変換されるため）
- 側面の OS スイッチは、Mac でも Fold でも Mac 側（レイヤー 0）にしておく。接続先を切り替えるたびにスイッチを触らずに済み、キーの位置も変わらない
- Caps Lock を左 Ctrl、左下を左 Cmd、スペースの左隣を英数（`KC_LNG2`）、右隣を単押しでかな（`KC_LNG1`）、押しながらで左 Option にする。右隣は QMK の Mod-Tap（`LALT_T(KC_LNG1)`）で、Launcher では Custom の Any に `0x2490` と入力する
- Android のコピーや貼り付けは Ctrl を使うため、Fold では Caps Lock + `C` / `V` で押す。左下は Win キーとして届き、`/` と押すとショートカット一覧が開く
- Win 側（レイヤー 1）は普段使わない。左下が左 Ctrl、左 Option の位置が Win になるほかは Mac 側と同じ
- `Fn2`（スペースの 3 つ右）+ `W` で `Alt+F4`（`LALT(KC_F4)`、`0x043D`）を送り、Fold で今のアプリを閉じる。`Fn2` のレイヤー（レイヤー 4）は Mac 側と Win 側で共通
- `config/keychron/k7-max.json` は Launcher の Export で書き出したバックアップ。`make nix` では反映されない。変えるときは USB でつないで Launcher で書き換え、Export し直して置き換える。戻すときは Import する

### AI コーディングエージェントの設定

- Claude Code と Codex で指示と skills を共通にし、`config/agents/` に置く
  - 全体の指示 `config/agents/AGENTS.md` を `~/.claude/CLAUDE.md` と `~/.codex/AGENTS.md` にリンクする。Claude Code はユーザー全体の指示として `~/.claude/CLAUDE.md` しか読まないため
  - skills は `config/agents/skills/` を `~/.claude/skills` と `~/.agents/skills`（Codex が読む場所）にリンクする。SKILL.md の frontmatter には `name` と `description` を書く（Codex は両方を必須とする）
  - このリポジトリの指示も、両方が読める `AGENTS.md` に書く。Claude Code は同じ場所に `CLAUDE.md` が無ければ `AGENTS.md` を読む（v2.1.277 以降）
- Claude Code の設定は `config/.claude/` に置く
- Codex の設定は `config/.codex/config.toml` に置く。Codex はプロジェクトの信頼設定や画面の状態を `config.toml` に書き戻すため、`nix/programs/codex.nix` の `home.activation` で書き込み可能な実ファイルとしてコピーし、Codex が書く `[projects.*]`・`[tui]`・`[notice]` の区画だけを元のファイルから引き継ぐ。それ以外の区画は dotfiles の内容で上書きされる
- Claude Code の MCP サーバーは `config/.claude/mcp.json` に定義し、`make claude-code` が `claude mcp add` に流し込む
- セッション内の diff サイドバーは使わないため、`~/.claude.json` の `diffSidebarOpen` を `false` にして無効化している。`~/.claude.json` は Claude Code 自身が書き戻すので、`nix/programs/claude-code.nix` の `home.activation` でこのキーだけを書き換える
- Claude Code 2.1.334 から 1M コンテキストのモデルでも約 400K で自動 compact が走るようになったため、`config/.claude/settings.json` の `env` で `CLAUDE_CODE_AUTO_COMPACT_WINDOW` を `1000000` にして 1M に戻している。この環境変数は `/autocompact` やモデルごとの設定より優先される
- 応答完了（Stop）と入力待ち（Notification）の hook で `config/.claude/notify.sh` が terminal-notifier で macOS 通知を出す。応答完了の本文には最後の応答（`last_assistant_message`）の先頭 100 文字を使う。tmux 内で動いていれば、サブタイトルに tmux セッション名を出し、通知をクリックすると通知元の pane に切り替わる。`claude agents` のバックグラウンドセッションは daemon 配下で動き `TMUX_PANE` を持たないため、`cwd` かその親ディレクトリで開いている pane を遷移先にする。claude が動いている pane をパスの近さより優先する。親ディレクトリの pane の `claude agents` からセッションを操作しているときに、同じリポジトリを開いた別の pane へ飛ばないようにするため。`cwd` が ghq 配下の symlink の実体（Obsidian vault 内のリポジトリなど）なら、ghq 側のパスでも pane を探す。

### 導入していないツール

- Gemini CLI: 2026-06-18 に個人向け OAuth サインイン（無料枠 / AI Pro / Ultra）が停止され、個人アカウントでは利用できないため導入しない。使うには billing 有効な API キー、Vertex AI、または Code Assist Standard/Enterprise ライセンスが必要
