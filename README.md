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

## ビルドの仕組み

GitHub Actions（`.github/workflows/build.yml`）が upstream の Linux CI と同じ手順でビルドします：

1. `koyasi777/mozkey` を指定 ref（既定 `v1.2.0`）でチェックアウト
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
