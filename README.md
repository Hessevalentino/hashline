<p align="center">
  <img src="docs/images/icon.png" width="128" height="128" alt="Ikona aplikace Hashline Markdown">
</p>

<h1 align="center">Hashline Markdown</h1>

<p align="center">
  <strong>Nativní markdown editor pro macOS.</strong><br>
  Vlevo zdroj se zvýrazněnou syntaxí, vpravo živý HTML náhled. Obyčejné soubory <code>.md</code>, žádná databáze, žádný účet.
</p>

<p align="center">
  <a href="https://apps.apple.com/app/hashline/id6833908694"><img src="https://img.shields.io/badge/Mac%20App%20Store-zdarma-0A84FF?logo=apple&logoColor=white" alt="Mac App Store, zdarma"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/licence-MIT-2ea44f" alt="Licence MIT"></a>
  <img src="https://img.shields.io/badge/open%20source-%E2%9C%93-2ea44f" alt="Open source">
  <img src="https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white" alt="macOS 14 a novější">
  <img src="https://img.shields.io/badge/Apple%20Silicon-arm64-000000?logo=apple&logoColor=white" alt="Apple Silicon">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white" alt="Swift 6">
  <img src="https://img.shields.io/badge/SwiftUI-%2B%20AppKit-0A84FF?logo=swift&logoColor=white" alt="SwiftUI a AppKit">
  <img src="https://img.shields.io/badge/Markdown-CommonMark%20%2B%20GFM-000000?logo=markdown&logoColor=white" alt="CommonMark a GFM">
  <img src="https://img.shields.io/badge/sandbox-ano-555555?logo=apple&logoColor=white" alt="App Sandbox">
  <img src="https://img.shields.io/badge/telemetrie-%C5%BE%C3%A1dn%C3%A1-555555" alt="Bez telemetrie">
  <img src="https://img.shields.io/badge/jazyk-%C4%8De%C5%A1tina%20%C2%B7%20English-555555" alt="Čeština a angličtina">
</p>

<p align="center">
  <a href="https://apps.apple.com/app/hashline/id6833908694"><strong>Stáhnout v Mac App Store</strong></a>
  &nbsp;·&nbsp;
  <a href="https://hashline.hesse.works/">Web projektu</a>
  &nbsp;·&nbsp;
  <a href="CHANGELOG.md">Změny</a>
</p>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/screenshot-dark.png">
  <img src="docs/images/screenshot-light.png" alt="Hashline: vlevo knihovna se třemi složkami, uprostřed zdroj Markdownu se zvýrazněnou syntaxí, vpravo vykreslený náhled s tabulkou, kódem a matematikou">
</picture>

## Obsah

- [Proč Hashline](#proč-hashline)
- [Instalace](#instalace)
- [Funkce](#funkce)
- [Technologie](#technologie)
- [Výkon](#výkon)
- [Sestavení ze zdrojů](#sestavení-ze-zdrojů)
- [Struktura repozitáře](#struktura-repozitáře)
- [Licence](#licence)

## Proč Hashline

- **Píše se, nic se nenastavuje.** Otevře se okamžitě, ukáže text a pak nepřekáží.
- **Soubor je pravda.** Pracuje s obyčejnými `.md` na disku. Žádný vlastní formát ani databáze.
- **Nativní.** Swift, AppKit a TextKit 2, žádný Electron. Světlý i tmavý režim, zkratky, Undo, Služby, Quick Look.
- **Rychlý.** Psaní pod 10 ms i v 1MB dokumentu, otevření 1MB souboru zhruba za 0,2 s. Měří se, neodhaduje.
- **Bezpečný a soukromý.** Sandbox, náhled bez JavaScriptu stránky, sanitizace HTML, žádná telemetrie. Asistent AI je jen volitelný, bez vašeho klíče nic neposílá a před první zprávou poskytovateli se zeptá na souhlas.

## Instalace

Požadavky: **macOS 14 Sonoma** nebo novější, Mac s **Apple Silicon**.

Hashline Markdown (zkráceně Hashline) je zdarma, funkce jsou všude stejné:

- **[Mac App Store](https://apps.apple.com/app/hashline/id6833908694)** – aktualizace obstará App Store.
- **Homebrew** – `brew install --cask hessevalentino/tap/hashline` nainstaluje stejný DMG jako web.
- **[DMG z webu](https://hashline.hesse.works/#stahnout)** – podepsaný a notarizovaný Applem. Aplikace se po spuštění a jednou denně zeptá na novou verzi, po vašem potvrzení ji stáhne, ověří podpis a nainstaluje ([Sparkle](https://sparkle-project.org)). Kontrolu jde vypnout v Nastavení ▸ Obecné. Verze 1.0.0 a 1.0.1 z webu se ještě samy neaktualizují, novější DMG stáhněte ručně.

**Přechod z DMG na App Store:** smažte starou kopii z Aplikací a nainstalujte Hashline z App Store. Dokumenty i nastavení zůstanou. Při prvním spuštění se macOS zeptá, jestli nová verze smí k datům té předchozí: klikněte na **Přesto otevřít**. Klíče asistenta AI v Klíčence si vyžádají povolení znovu.

## Funkce

| | |
|---|---|
| ✍️ **Editor** | TextKit 2, zvýraznění Markdownu i bloků kódu (36 nejběžnějších jazyků), formátovací lišta, chytré seznamy, úprava tabulek tabulátorem |
| 👁️ **Náhled** | GFM tabulky, úkoly, poznámky pod čarou, `[toc]`, emoji, matematika (KaTeX), diagramy (Mermaid), lokální i vzdálené obrázky, synchronní scrollování |
| 🗂️ **Knihovna** | Libovolný počet složek dokumentů s podsložkami (správa v Nastavení ▸ Knihovna, vytváření i přesun do koše), strom složek, osnova, hledání v knihovně ⇧⌘F, rychlé otevření ⌘P, najít a nahradit s regexem, přesun do koše (pravé tlačítko nebo ⌘⌫) |
| 🎨 **Vzhled** | Přepínač ☀︎ / ☾ v liště, témata `theme.json` + `theme.css` (dvanáct vestavěných: Paper, Ink, GitHub Light a Dark, Catppuccin Latte, Solarized Light a Dark, Gruvbox Light a Dark, Tomorrow Night, Nord, Dracula), písmo, výška řádku, šířka textu |
| 📖 **Čtení** | Tlačítko s knížkou v liště (⌘/): jen vykreslený dokument jako čitelná stránka, bez zdrojového kódu |
| 🧘 **Režimy** | Soustředění F8, psací stroj F9, stavový řádek se slovy, znaky a dobou čtení |
| 📤 **Export** | Markdown (kopie kamkoli), HTML, PDF se záložkami, PNG; kopírování jako formátovaný text, HTML nebo prostý text |
| 🍎 **macOS** | Quick Look pro `.md` ve Finderu, výchozí aplikace pro `.md` jedním tlačítkem v Nastavení, Služby („Nový dokument Hashline s výběrem“), Sdílení, čeština a angličtina, přístupnost |
| 🤖 **Asistent AI** | Volitelný, ve výchozím stavu vypnutý (Nastavení ▸ Obecné ▸ Pokročilé). Chat u každého dokumentu s Claude, OpenAI nebo DeepSeek na vlastní klíč API (uložený jen v Klíčence), nebo s lokálním modelem v Ollamě či LM Studiu, kdy text neopustí Mac. Na požádání rovnou upravuje text, každý pokyn jde vrátit jedním ⌘Z, volitelná rešerše na webu se zdroji. Vidí jen svůj dokument. |
| 🔒 **Bezpečnost** | App Sandbox, CSP, allow-list sanitizace HTML, test proti 77 XSS vektorům, ochrana proti nepřátelským dokumentům |

### Knihovna z více složek

Knihovna ukazuje dokumenty z libovolného počtu složek: poznámky na iCloud Drive, projekty na Synology, blog v Dokumentech. Každá složka je v knihovně nahoře pod svým jménem a pod ní její podsložky a soubory. Složky se přidávají a odebírají v **Nastavení ▸ Knihovna**, kam vede i tlačítko **Složky** ve spodní liště knihovny. Odebrání složky z knihovny nic nemaže z disku.

<table>
  <tr>
    <td align="center"><img src="docs/images/library-settings-light.png" alt="Nastavení ▸ Knihovna ve světlém režimu: složky Poznámky, Projekty a Blog s tlačítky pro přidání a odebrání"></td>
    <td align="center"><img src="docs/images/library-settings-dark.png" alt="Nastavení ▸ Knihovna v tmavém režimu"></td>
  </tr>
  <tr>
    <td align="center"><sub>Nastavení ▸ Knihovna, světlý režim</sub></td>
    <td align="center"><sub>Nastavení ▸ Knihovna, tmavý režim</sub></td>
  </tr>
</table>

### Světlý a tmavý režim

Přepínač ☀︎ / ☾ v liště nebo podle systému. Editor i náhled mají vlastní téma pro každý režim.

<table>
  <tr>
    <td align="center"><img src="docs/images/screenshot-light.png" alt="Hashline ve světlém režimu: knihovna, editor a náhled"></td>
    <td align="center"><img src="docs/images/screenshot-dark.png" alt="Hashline v tmavém režimu: knihovna, editor a náhled"></td>
  </tr>
  <tr>
    <td align="center"><sub>Světlý režim</sub></td>
    <td align="center"><sub>Tmavý režim</sub></td>
  </tr>
</table>

## Technologie

<p>
  <img src="https://img.shields.io/badge/Swift-F05138?logo=swift&logoColor=white" alt="Swift">
  <img src="https://img.shields.io/badge/JavaScript-F7DF1E?logo=javascript&logoColor=black" alt="JavaScript">
  <img src="https://img.shields.io/badge/HTML5-E34F26?logo=html5&logoColor=white" alt="HTML5">
  <img src="https://img.shields.io/badge/CSS3-1572B6?logo=css3&logoColor=white" alt="CSS3">
  <img src="https://img.shields.io/badge/Python-3776AB?logo=python&logoColor=white" alt="Python">
  <img src="https://img.shields.io/badge/Shell-4EAA25?logo=gnubash&logoColor=white" alt="Shell">
  <img src="https://img.shields.io/badge/Xcode-147EFB?logo=xcode&logoColor=white" alt="Xcode">
  <img src="https://img.shields.io/badge/Markdown-000000?logo=markdown&logoColor=white" alt="Markdown">
</p>

| Oblast | Použito |
|---|---|
| Jazyk a UI | Swift 6 (strict concurrency), SwiftUI pro okna a nastavení, AppKit (`NSTextView`, `NSToolbar`) |
| Editor | TextKit 2, inkrementální parsování po blocích, stylování jen viditelné oblasti |
| Markdown | [swift-markdown](https://github.com/swiftlang/swift-markdown) (cmark-gfm): CommonMark + GitHub Flavored Markdown |
| Náhled | WebKit (`WKWebView`) bez JavaScriptu stránky, DOM se mění po blocích z izolovaného světa skriptů |
| Zvýraznění kódu | [highlight.js](https://highlightjs.org) v JavaScriptCore mimo hlavní vlákno |
| Matematika a diagramy | [KaTeX](https://katex.org) (JavaScriptCore), [Mermaid](https://mermaid.js.org) |
| Export | WebKit tisk a PDFKit (záložky) |
| Distribuce | Mac App Store (schéma `Hashline`) a notarizovaný DMG s aktualizacemi přes [Sparkle](https://sparkle-project.org) (schéma `HashlineWeb`) |
| Build a kvalita | XcodeGen, Swift Testing, XCUITest, SwiftLint, os_signpost + Instruments |

Kód: ~11 900 řádků Swiftu v aplikaci a jádru (`HashlineCore`, testovatelné bez UI), ~2 500 řádků testů.

## Výkon

| Metrika | Rozpočet | Naměřeno (M4) |
|---|---|---|
| Latence psaní v 1MB dokumentu | < 16 ms | p50 ~6 ms, p95 ~7 ms |
| Otevření 1MB souboru | < 200 ms | 187–202 ms |
| Přepnutí režimu nebo tématu (1 MB) | < 50 ms | 2–40 ms (první přepnutí tématu až 70 ms) |
| Velikost aplikace | < 15 MB | 8,9 MB (App Store), 11,8 MB (DMG) |

Měří se přes `os_signpost` v Instruments a skriptem `scripts/bench-typing.sh`.

## Sestavení ze zdrojů

Vyžaduje Xcode 16+ a XcodeGen.

```sh
brew install xcodegen swiftlint
git clone https://github.com/Hessevalentino/hashline.git
cd hashline
xcodegen generate
open Hashline.xcodeproj
```

Projekt podepisuje tým autora (`DEVELOPMENT_TEAM` v `project.yml`). Pro vlastní build ho nahraďte svým Team ID, případně předejte `DEVELOPMENT_TEAM=<vaše ID>` příkazu `xcodebuild`. Aplikace, framework i rozšíření musí mít stejný tým, jinak sdílený framework neprojde library validation.

Testy a měření z příkazové řádky:

```sh
swift test --scratch-path ~/Library/Caches/Hashline-spm   # jádro (parser, renderer, export, bezpečnost)
scripts/verify-security.sh                                 # XSS v prohlížeči, nepřátelské dokumenty
scripts/bench-typing.sh 3                                  # latence psaní
```

## Struktura repozitáře

```
Sources/HashlineCore/       jádro bez AppKitu: kódování souborů, parser, renderer, export, knihovna
Sources/Hashline/           aplikace (SwiftUI a AppKit): editor, náhled, knihovna, nastavení, asistent
Sources/HashlineQuickLook/  rozšíření Quick Look pro .md ve Finderu
Tests/                      Swift Testing (jádro) a XCUITest (kritické toky)
Fixtures/                   testovací korpus: kódování, konce řádků, XSS, nepřátelské dokumenty
Support/                    Info.plist a entitlements
scripts/                    vydání, lokalizace, měření a ověřovací skripty
project.yml                 XcodeGen (Hashline.xcodeproj se generuje, není v gitu)
```

Vydání nové verze: `scripts/release.sh` (App Store Connect) a `scripts/release-web.sh` (DMG na web).

## Licence

Hashline je open source pod licencí [MIT](LICENSE). Převzaté části (MacDown, highlight.js, KaTeX, Mermaid, gemoji, swift-markdown, cmark-gfm, Sparkle) mají vlastní licence, viz [Sources/Hashline/Resources/Licenses](Sources/Hashline/Resources/Licenses).
