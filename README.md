# MozkeyForLinux

[koyasi777/mozkey](https://github.com/koyasi777/mozkey)（Mozc フォークの日本語入力「Mozkey」）を **Linux 向けにビルドし、dnf / apt でインストールできる形で配布する**ための非公式プロジェクトです。

Mozkey 本家は Windows / macOS 向けのインストーラーしか配布していません（Linux は「インストーラーの配布なし、Mozkey 固有機能は未検証」）。一方でソースツリーには Linux 用 IBus 実装と Linux CI が既に含まれているため、本プロジェクトはそのビルド成果物を RPM / DEB パッケージにまとめ、GitHub Pages 上のリポジトリから配布します。

> 本プロジェクトは koyasi777/mozkey および Google / google/mozc の公式配布物ではありません。

## インストール

パッケージ名は **`ibus-mozkey`** です。インストール先は Mozkey 専用パス（`/usr/lib/mozkey`、`/usr/lib/ibus-mozkey`、`/usr/share/ibus/component/mozkey.xml`）で、**ibus-mozc と競合せず共存できます**。

### Fedora (dnf)

```sh
sudo dnf config-manager addrepo --from-repofile=https://kotya31415.github.io/MozkeyForLinux/mozkey.repo
sudo dnf install ibus-mozkey
```

### Ubuntu / Debian (apt)

現行の apt リポジトリは未署名（v0.1）のため `trusted=yes` が必要です。署名対応は [docs/REPO-SIGNING.md](docs/REPO-SIGNING.md) を参照してください。

```sh
echo 'deb [trusted=yes] https://kotya31415.github.io/MozkeyForLinux/apt ./' \
  | sudo tee /etc/apt/sources.list.d/mozkey.list
sudo apt update
sudo apt install ibus-mozkey
```

署名鍵を設定済みの環境では、代わりにこちらを使います：

```sh
curl -fsSL https://kotya31415.github.io/MozkeyForLinux/mozkey-archive-keyring.gpg \
  | sudo tee /usr/share/keyrings/mozkey.gpg > /dev/null
echo 'deb [signed-by=/usr/share/keyrings/mozkey.gpg] https://kotya31415.github.io/MozkeyForLinux/apt ./' \
  | sudo tee /etc/apt/sources.list.d/mozkey.list
sudo apt update
sudo apt install ibus-mozkey
```

### Arch Linux (AUR)

AUR パッケージ **`ibus-mozkey-bin`**（`packaging/aur/`）を用意しています。GitHub Releases の .deb（保守スクリプトなし、ファイルのみ）を再パッケージする -bin 方式です：

```sh
yay -S ibus-mozkey-bin   # または paru など任意の AUR ヘルパー
```

### インストール後

1. 一度ログアウトして再ログインします（IBus コンポーネントの認識のため）。
2. IBus の入力メソッドに **Japanese (Mozkey)** を追加します（GNOME 設定 → キーボード → 入力ソース、または `ibus-setup`）。
3. 入力ソースを Mozkey に切り替えて日本語入力を確認します。

パッケージファイルを直接入れる場合は、Releases から `.rpm` / `.deb` をダウンロードして `sudo dnf install ./ibus-mozkey-*.rpm` / `sudo apt install ./ibus-mozkey_*.deb` でも構いません。

## 現在のスコープと制限

- 対象フレームワークは **IBus のみ**です（Mozkey のツリーに Fcitx 実装はありません）。
- 対応アーキテクチャは **x86_64 / amd64** のみです。
- **Zenz ランタイムはまだ Linux パッケージに含まれていません。** upstream の Linux パッケージ（`mozc.zip`）に収録されるのは `mozc_server` / `mozc_tool` / `mozc_renderer` / IBus エンジン / アイコンのみで、Zenz 補正の Linux 動作は今後の課題です。変換エンジン本体とサーバ側の Mozkey 機能が対象です。
- dnf / apt リポジトリは v0.1 では未署名です（[docs/REPO-SIGNING.md](docs/REPO-SIGNING.md)）。
- **本プロジェクト独自パッチ**（`patches/`、ビルド時に upstream へ適用）：
  - `0001` ライブ変換の読みを IBus 候補ウィンドウの補助テキストに表示します。浮動ルビウィンドウは Wayland では実現できない（ポップアップの配置はコンポジタ側の領分）ため、コンポジタがキャレット位置に置く候補ウィンドウ内に読みを出す方式です。表示は設定の「ルビウィンドウを表示」（既定 ON）に従います。見た目は IBus の候補ウィンドウの流儀になります。
  - `0002` Wayland では候補ウィンドウに常に IBus のものを使います（GNOME のみ upstream で動作確認済みの renderer を維持）。renderer は GNOME 以外の Wayland 連携ではキャレット矩形が届かず、候補ウィンドウが画面左上に張り付くためです（KDE Plasma で実測）。デバッグ用に `MOZC_IBUS_CANDIDATE_WINDOW=mozc` で renderer を強制できます。

## 更新の仕組み

- **利用者側**：リポジトリを一度追加すれば、新しい版は通常の `dnf upgrade` / `apt upgrade` で入ります。
- **配布側（自動）**：毎週月曜 18:00 UTC（火曜 03:00 JST）にワークフローが `koyasi777/mozkey` の最新リリースを確認し、新しいリリースがあれば自動でビルド＋公開（Release とリポジトリの差し替え）まで行います。新しいリリースがなければ何もしません。
- **配布側（手動）**：任意の ref を今すぐ公開したい場合は、Actions からバージョンを指定して `publish=true` で実行してください。
- Pages リポジトリに載るのは最新版のみです。過去の版は GitHub Releases に残ります。

## ビルドの仕組み

GitHub Actions（`.github/workflows/build.yml`）が upstream の Linux CI と同じ手順でビルドします：

1. `koyasi777/mozkey` を指定 ref（既定 `v1.2.0`）でチェックアウトし、`patches/` のパッチを適用
2. PowerShell で日次辞書を生成（`tools/dictionary/prepare_daily_dictionary.ps1`）
3. `bazelisk build package --config release_build` → `mozc.zip`
4. Fedora コンテナで RPM 化（`packaging/rpm/ibus-mozkey.spec`）、Ubuntu で DEB 化（`packaging/deb/build-deb.sh`）
5. publish 指定時：GitHub Release を作成し、dnf リポジトリ（createrepo_c）と apt リポジトリを GitHub Pages（`gh-pages` ブランチ）へ公開

### ローカルビルド

```sh
./scripts/build-upstream.sh v1.2.0 ./dist   # mozc.zip を作る（要: pwsh, bazelisk, libibus-1.0-dev, qt6-base-dev）
./scripts/build-rpm.sh dist/mozc.zip ./dist # Fedora 上で RPM 化
./packaging/deb/build-deb.sh dist/mozc.zip ./dist  # Debian/Ubuntu 上で DEB 化
```

## ライセンス

バイナリは upstream のライセンスに従います（Mozc 本体は BSD 3-Clause、Mozkey の追加分・同梱物については本家の `LICENSE` / `THIRD_PARTY_NOTICES.md` を参照）。本リポジトリのパッケージングスクリプトも BSD 3-Clause とします。

---

## English

**MozkeyForLinux** builds [koyasi777/mozkey](https://github.com/koyasi777/mozkey) (a Mozc fork) for Linux and distributes it as packages you can install with **dnf / apt**. Upstream ships installers only for Windows and macOS, but its source tree already contains the Linux IBus implementation and Linux CI; this project packages that build output as RPM/DEB and serves a package repository from GitHub Pages.

- Fedora: add `https://kotya31415.github.io/MozkeyForLinux/mozkey.repo` via `dnf config-manager addrepo`, then `sudo dnf install ibus-mozkey`.
- Ubuntu/Debian: add the apt repository under `https://kotya31415.github.io/MozkeyForLinux/apt` (see the Japanese section above; v0.1 is unsigned, `trusted=yes` required), then `sudo apt install ibus-mozkey`.

Scope: IBus only, x86_64/amd64 only, and the Zenz runtime is not yet included in the Linux package. Install paths are Mozkey-specific, so the package coexists with `ibus-mozc`. This is an unofficial project, not affiliated with koyasi777/mozkey or Google.
