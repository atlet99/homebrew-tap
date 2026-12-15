# atlet99/tap — личный универсальный Homebrew tap

Один tap для всех пакетов вне `homebrew/core` и `homebrew/cask`: своих CLI-инструментов
(formulae) и GUI-приложений (casks). Ставится из одного места:

```sh
brew tap atlet99/tap
brew install atlet99/tap/<formula>          # доверяет только этому пакету
brew install --cask atlet99/tap/<cask>      # доверяет только этому пакету
```

Или всё сразу одной командой (после клона репозитория):

```sh
brew bundle install   # читает Brewfile: tap + все пакеты списком
```

## Trust (Homebrew 7+)

`brew tap` сам по себе пакетам не доверяет. Варианты:

| Что нужно | Команда |
| --- | --- |
| Один пакет по полному имени | `brew install atlet99/tap/<имя>` (работает сразу) |
| Короткое имя одного пакета | `brew trust --formula atlet99/tap/<имя>` и `brew install <имя>` |
| Короткое имя cask | `brew trust --cask atlet99/tap/<имя>` и `brew install --cask <имя>` |
| Весь tap (свои пакеты) | `brew trust atlet99/tap`, затем `brew install <имя>` |

Список доверенных: `brew trust`. Отозвать: `brew untrust atlet99/tap`.

## Обновление и удаление

```sh
brew update            # tap обновляется вместе с остальными
brew uninstall <имя>   # или: brew uninstall --cask <имя>
brew untap atlet99/tap
```

## Как добавить пакет

### Formula (CLI, библиотеки, сервисы из исходников)

```sh
brew create --tap atlet99/tap https://example.com/tool-1.2.3.tar.gz
$EDITOR "$(brew --repository)/Library/Taps/atlet99/homebrew-tap/Formula/tool.rb"
brew audit --strict --new atlet99/tap/tool
brew install --build-from-source atlet99/tap/tool
brew test tool
```

Шаблон (`Formula/tool.rb`):

```ruby
class Tool < Formula
  desc "One-line description"
  homepage "https://example.com/"
  url "https://example.com/tool-1.2.3.tar.gz"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"
  license "MIT"

  depends_on "go" => :build # только если реально нужна зависимость

  def install
    system "./configure", "--prefix=#{prefix}"
    system "make", "install"
    # для готового скрипта: bin.install "tool.sh" => "tool"
    # для Node-пакета с npm: system "npm", "install", *std_npm_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tool --version")
  end
end
```

### Cask (готовые .app/.dmg/.zip, шрифты, плагины)

```sh
brew create --cask --tap atlet99/tap "https://example.com/download/Tool-1.2.3.dmg"
$EDITOR "$(brew --repository)/Library/Taps/atlet99/homebrew-tap/Casks/tool.rb"
brew audit --strict --cask atlet99/tap/tool
brew install --cask atlet99/tap/tool
```

Шаблон (`Casks/tool.rb`, порядок stanza — по Cask Cookbook):

```ruby
cask "tool" do
  version "1.2.3"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000" # или :no_check для auto-update вне brew

  url "https://example.com/download/Tool-#{version}.dmg"
  name "Tool"
  desc "One-line description"
  homepage "https://example.com/"

  app "Tool.app"

  zap trash: "~/Library/Application Support/Tool"
end
```

не забудьте: `sha256` считается `shasum -a 256 <файл>`, в `url` используйте `#{version}`.

## Структура репозитория

```
Formula/    # *.rb — formulae (brew create --tap atlet99/tap <url>)
Casks/      # *.rb — casks (brew create --cask --tap atlet99/tap <url>)
Brewfile    # tap + все пакеты: brew bundle install ставит всё одной командой
.github/workflows/tests.yml  # CI: brew test-bot --only-tap-syntax
```

Новый пакет = файл в `Formula/` или `Casks/` + строка в `Brewfile`, затем коммит и push
(все, у кого tap подключён, получат его через `brew update`).

## Ссылки

- [Документация Homebrew](https://docs.brew.sh/)
- [Создаём tap](https://docs.brew.sh/Taps) · [Tap Trust](https://docs.brew.sh/Tap-Trust)
- [Formula Cookbook](https://docs.brew.sh/Formula-Cookbook) · [Cask Cookbook](https://docs.brew.sh/Cask-Cookbook)
