English | [Русский](README.ru.md)

# homebrew-tap

Personal Homebrew tap: formulae and casks that are not in `homebrew/core` or `homebrew/cask`, collected from multiple upstream repositories. Versions and checksums are pinned here; the files themselves are downloaded from the upstream repositories listed below.

## Install

```sh
brew tap atlet99/tap
brew install atlet99/tap/<formula>
brew install --cask atlet99/tap/<cask> # e.g. prisma-desk
```

Or everything at once, using the `Brewfile` in this repository:

```sh
git clone https://github.com/atlet99/homebrew-tap.git
cd homebrew-tap
brew bundle install
```

> [!NOTE]
> Homebrew 7 does not trust third-party taps by default. Installing by full name (`atlet99/tap/prisma-desk`) trusts only that package. `brew trust atlet99/tap` trusts the whole tap; `brew trust` lists what is trusted, `brew untrust atlet99/tap` revokes it.

## Packages

| Name | Type | Upstream | Install |
| --- | --- | --- | --- |
| `prisma-desk` | Cask | [Sheinices/prisma-desk](https://github.com/Sheinices/prisma-desk) | `brew install --cask atlet99/tap/prisma-desk` |

A new package is a new file in `Formula/` or `Casks/` plus one line in the `Brewfile`. Commit and push — everyone with this tap connected receives it via `brew update`.

## Add a package

Formula (CLI built from source):

```sh
brew create --tap atlet99/tap https://example.com/tool-1.2.3.tar.gz
brew audit --strict --new atlet99/tap/tool
brew install --build-from-source atlet99/tap/tool
brew test tool
```

Cask (prebuilt `.dmg` / `.zip` / `.app`):

```sh
brew create --cask --tap atlet99/tap https://example.com/Tool-1.2.3.dmg
brew audit --strict --cask atlet99/tap/tool
brew install --cask atlet99/tap/tool
```

Minimum contents:

- formula: `desc`, `homepage`, `url`, `sha256`, `license`, and a working `test` block;
- cask: `version`, `sha256` per architecture, `url`, `name`, `desc`, `homepage`, one artifact (`app`, `pkg`, `binary`, …), and `zap` for user data.

<details>
<summary>Templates</summary>

Formula:

```ruby
class Tool < Formula
  desc "One-line description"
  homepage "https://example.com/"
  url "https://example.com/tool-1.2.3.tar.gz"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"
  license "MIT"

  def install
    system "./configure", "--prefix=#{prefix}"
    system "make", "install"
    # single script: bin.install "tool.sh" => "tool"
    # Node package:  system "npm", "install", *std_npm_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tool --version")
  end
end
```

Cask:

```ruby
cask "tool" do
  arch arm: "aarch64", intel: "x64" # only if upstream ships per-arch files

  version "1.2.3"
  sha256 arm:   "0000000000000000000000000000000000000000000000000000000000000000",
         intel: "1111111111111111111111111111111111111111111111111111111111111111"

  url "https://example.com/Tool-#{version}.dmg"
  name "Tool"
  desc "One-line description"
  homepage "https://example.com/"

  livecheck do
    url :url
    strategy :github_latest # only for GitHub releases
  end

  depends_on :macos

  app "Tool.app"

  zap trash: [
    "~/Library/Application Support/com.example.tool",
    "~/Library/Caches/com.example.tool",
    "~/Library/Preferences/com.example.tool.plist",
  ]
end
```

`sha256` is the output of `shasum -a 256 <downloaded file>`.

</details>

## Updates

Packages from third-party repositories stay current by themselves:

1. each package declares how to find new versions — a `livecheck` block (GitHub releases: `strategy :github_latest`);
2. a scheduled workflow (`.github/workflows/autobump.yml`, daily at 09:00 GMT+3) runs `brew bump --open-pr --tap atlet99/tap`;
3. for each out-of-date package it opens a PR that changes only the `version` and `sha256` lines, after downloading the new artifact and auditing the package.

Auto-merge is then enabled on the PR: it merges itself once CI passes, and users get the update through `brew update` and `brew upgrade`. One-time setup: push `main`, store a fine-grained PAT (Contents and Pull requests: read/write, this repository only) as the `HOMEBREW_BUMP_TOKEN` secret, and protect `main` (pull requests required, status checks `test-bot (macos-26)` and `test-bot (ubuntu-latest)` required). Without the PAT the workflow falls back to `GITHUB_TOKEN` — its PRs do not trigger CI and auto-merge simply waits. Opt a package out with `no_autobump!`.

## Update and remove

```sh
brew update # taps update along with everything else
brew uninstall <formula>
brew uninstall --cask <cask>
brew uninstall --zap --cask <cask> # also remove app data
brew untap atlet99/tap
```

## Links

[Homebrew documentation](https://docs.brew.sh/) · [Taps](https://docs.brew.sh/Taps) · [Tap Trust](https://docs.brew.sh/Tap-Trust) · [Formula Cookbook](https://docs.brew.sh/Formula-Cookbook) · [Cask Cookbook](https://docs.brew.sh/Cask-Cookbook)
