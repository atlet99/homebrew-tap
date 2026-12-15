[English](README.md) | Русский

# homebrew-tap

Личный Homebrew tap: formulae и casks, которых нет в `homebrew/core` и `homebrew/cask`, собранные из нескольких upstream-репозиториев. Здесь закреплены версия и контрольная сумма, сами файлы скачиваются из upstream-репозиториев, перечисленных ниже.

## Установка

```sh
brew tap atlet99/tap
brew install atlet99/tap/<formula>
brew install --cask atlet99/tap/<cask> # например, prisma-desk
```

Или всё сразу — через `Brewfile` в этом репозитории:

```sh
git clone https://github.com/atlet99/homebrew-tap.git
cd homebrew-tap
brew bundle install
```

> [!NOTE]
> Homebrew 7 по умолчанию не доверяет сторонним tap. Установка по полному имени (`atlet99/tap/prisma-desk`) доверяет только этому пакету. `brew trust atlet99/tap` доверяет всему tap; `brew trust` показывает список доверенных, `brew untrust atlet99/tap` отзывает доверие.

## Пакеты

| Имя | Тип | Upstream | Установка |
| --- | --- | --- | --- |
| `prisma-desk` | Cask | [Sheinices/prisma-desk](https://github.com/Sheinices/prisma-desk) | `brew install --cask atlet99/tap/prisma-desk` |

Новый пакет — это новый файл в `Formula/` или `Casks/` плюс одна строка в `Brewfile`. Коммит и push — все, у кого подключён этот tap, получат пакет через `brew update`.

## Добавление пакета

Formula (CLI, собирается из исходников):

```sh
brew create --tap atlet99/tap https://example.com/tool-1.2.3.tar.gz
brew audit --strict --new atlet99/tap/tool
brew install --build-from-source atlet99/tap/tool
brew test tool
```

Cask (готовый `.dmg` / `.zip` / `.app`):

```sh
brew create --cask --tap atlet99/tap https://example.com/Tool-1.2.3.dmg
brew audit --strict --cask atlet99/tap/tool
brew install --cask atlet99/tap/tool
```

Минимум в файле пакета:

- formula: `desc`, `homepage`, `url`, `sha256`, `license` и рабочий блок `test`;
- cask: `version`, `sha256` по архитектурам, `url`, `name`, `desc`, `homepage`, один артефакт (`app`, `pkg`, `binary`, …) и `zap` с пользовательскими данными.

<details>
<summary>Шаблоны</summary>

Formula:

```ruby
class Tool < Formula
  desc "Однострочное описание"
  homepage "https://example.com/"
  url "https://example.com/tool-1.2.3.tar.gz"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"
  license "MIT"

  def install
    system "./configure", "--prefix=#{prefix}"
    system "make", "install"
    # один скрипт: bin.install "tool.sh" => "tool"
    # Node-пакет:  system "npm", "install", *std_npm_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tool --version")
  end
end
```

Cask:

```ruby
cask "tool" do
  arch arm: "aarch64", intel: "x64" # только если upstream поставляет файлы по архитектурам

  version "1.2.3"
  sha256 arm:   "0000000000000000000000000000000000000000000000000000000000000000",
         intel: "1111111111111111111111111111111111111111111111111111111111111111"

  url "https://example.com/Tool-#{version}.dmg"
  name "Tool"
  desc "Однострочное описание"
  homepage "https://example.com/"

  livecheck do
    url :url
    strategy :github_latest # только для GitHub-релизов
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

`sha256` — это вывод `shasum -a 256 <скачанный файл>`.

</details>

## Обновления пакетов

Пакеты из сторонних репозиториев обновляются сами, вручную это делать не нужно:

1. каждый пакет объявляет, как искать новые версии — блок `livecheck` (для GitHub-релизов: `strategy :github_latest`);
2. запланированный workflow (`.github/workflows/autobump.yml`, ежедневно в 09:00 GMT+3) запускает `brew bump --open-pr --tap atlet99/tap`;
3. для каждого устаревшего пакета он открывает PR, который меняет только строки `version` и `sha256`: новый артефакт скачивается, контрольные суммы пересчитываются, пакет проходит аудит.

Затем на PR включается авто-мерж: после зелёного CI он смержится сам, а пользователи получат обновление через `brew update` и `brew upgrade`. Одноразовая настройка: запушить `main`, сохранить fine-grained PAT (Contents и Pull requests: read/write, только этот репозиторий) как секрет `HOMEBREW_BUMP_TOKEN` и защитить `main` (pull requests required, обязательные проверки `test-bot (macos-15)` и `test-bot (ubuntu-latest)`). Без PAT workflow откатится на `GITHUB_TOKEN` — его PR не запускают CI, и авто-мерж просто ждёт. Исключить пакет можно stanza `no_autobump!`.

## Обновление и удаление

```sh
brew update # tap обновляется вместе со всем остальным
brew uninstall <formula>
brew uninstall --cask <cask>
brew uninstall --zap --cask <cask> # плюс данные приложения
brew untap atlet99/tap
```

## Ссылки

[Документация Homebrew](https://docs.brew.sh/) · [Tap](https://docs.brew.sh/Taps) · [Tap Trust](https://docs.brew.sh/Tap-Trust) · [Formula Cookbook](https://docs.brew.sh/Formula-Cookbook) · [Cask Cookbook](https://docs.brew.sh/Cask-Cookbook)
