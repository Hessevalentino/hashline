# Změny

## 1.1.1 – 2026-12-19 – jen verze z webu

- Po aktualizaci se Hashline spustí se stejnými dokumenty, jaké byly otevřené před ní. Platí pro aktualizace z verze 1.1.1 a novějších; při běžném ukončení se dál řídí nastavením systému.

## 1.1.0 – 2026-12-18

- Dvě nová témata v barvách GitHubu: GitHub Light a GitHub Dark. Náhled, export i editor vypadají jako README na GitHubu. Vestavěných témat je teď dvanáct, vybírají se v Nastavení ▸ Vzhled.
- Kopírovat jako formátovaný text (⌥⇧⌘C, menu Úpravy a pravé tlačítko ▸ Kopírovat jako): výběr nebo celý dokument vložíte do Mailu, Poznámek nebo Pages s nadpisy, tučným písmem, seznamy a tabulkami. Obrázky se nekopírují.
- Nastavení ▸ Obecné ▸ Soubory Markdown: jedním tlačítkem nastavíte Hashline jako výchozí aplikaci pro soubory `.md`.

## 1.0.2 – 2026-12-17 – jen verze z webu

- Hashline stažený z webu si sám hlídá nové verze: po spuštění a potom jednou denně. Novou verzi nabídne, po potvrzení ji stáhne, ověří podpis a nainstaluje. Verze z App Store se nemění, aktualizuje ji App Store.
- Ruční kontrola: menu Hashline ▸ Zkontrolovat aktualizace…. Automatickou kontrolu jde vypnout v Nastavení ▸ Obecné.
- Verze 1.0.0 a 1.0.1 z webu tuhle novinku nemají, 1.0.2 je potřeba stáhnout ručně z https://hashline.hesse.works/. Dokumenty a nastavení zůstanou.

## 1.0.1 – 2026-12-17

- Šest nových vestavěných témat: světlá Catppuccin Latte, Gruvbox Light a Ink, tmavá Dracula, Gruvbox Dark a Nord. S dosavadními čtyřmi je jich deset, vybírají se v Nastavení ▸ Vzhled.

## 1.0.0 – 2026-11-12 – první vydání v Mac App Store

- V Mac App Store vyšla 2026-12-15 jako Hashline Markdown (https://apps.apple.com/cz/app/hashline-markdown/id6833908694). V pevninské Číně není dostupná, protože asistent AI by tam potřeboval místní povolení.
- Hashline je nově jen v Mac App Store, zdarma. Aktualizace obstará App Store, aplikace už sama nic nehledá (konec DMG a Sparkle).
- Export do Wordu, OpenDocument, RTF, ePub, LaTeX a dalších formátů přes Pandoc a Soubor ▸ Import přes Pandoc jsou pryč: aplikace z App Store nesmí spouštět jiné programy. Export do Markdownu, HTML, PDF a PNG zůstává. Pandoc jde dál použít ručně v Terminálu.
- Nahrávání obrázků vlastním příkazem je pryč ze stejného důvodu. Vložené obrázky se dál ukládají do `assets/` vedle dokumentu.
- Asistent AI se před první zprávou poskytovateli v cloudu zeptá, jestli mu smí poslat text, a jmenuje ho. Souhlas jde odvolat v Nastavení ▸ Obecné ▸ Pokročilé. Lokální servery (Ollama, LM Studio) se neptají.
- Aplikace je menší (8,6 MB místo 13 MB).

## 0.3.6 – 2026-10-28

- Náhled, export i Quick Look kreslí vložené SVG (`<svg>…</svg>` přímo v textu nebo blok ` ```svg `) jako obrázek místo kódu. Pouští se jen statická grafika, skripty, animace a odkazy ven zůstávají zakázané.

## 0.3.5 – 2026-10-16

- Seznam složek v Nastavení ▸ Knihovna má popis pro VoiceOver a každý řádek se čte jako jedna položka (jméno a cesta složky)
- Opravené automatické testy aplikace: při spuštění už neotevírají prázdné okno navíc

## 0.3.4 – 2026-10-15

- Knihovna umí libovolný počet složek, dokumenty už nemusí být v jedné. Každá složka je v knihovně nahoře pod svým jménem, pod ní její podsložky a soubory.
- Nová záložka Nastavení ▸ Knihovna: přidání složek (i víc najednou), odebrání a zobrazení ve Finderu. Odebrání složky z knihovny nic nesmaže z disku.
- Tlačítko Složky ve spodní liště knihovny otevře tuto záložku rovnou.
- Dosavadní složka knihovny zůstane po aktualizaci zachovaná jako první.

## 0.3.3 – 2026-09-27

- Knihovna ukazuje i prázdné složky, takže do nové složky jde rovnou vytvořit dokument. Složky s obrázky (`assets`) zůstávají skryté.
- Složky jde vytvářet přímo v knihovně: tlačítko se složkou ve spodní liště nebo pravé tlačítko na prázdném místě
- Složku jde přesunout do koše přes pravé tlačítko. Hashline se vždy zeptá a ukáže počet dokumentů, otevřené dokumenty ze složky nejdřív uloží a zavře.

## 0.3.2 – 2026-09-27

- Knihovna ukazuje podsložky: v seznamu Dokumenty jsou složky nahoře i s počtem dokumentů, kliknutím se otevřou a šipka Zpět vede o úroveň výš
- Nový dokument (⌥⌘N) i přidané nebo přetažené soubory se ukládají do právě otevřené složky
- Hledání dál prochází celou knihovnu

## 0.3.1 – 2026-09-26

- Oprava pádu aplikace při zapnutí asistenta nebo připojení Ollamy či LM Studia, když bylo otevřeno víc oken nebo panelů

## 0.3.0 – 2026-09-26

- Asistent AI umí lokální modely přes Ollamu a LM Studio: text dokumentu neopustí Mac a není potřeba klíč API. V Nastavení ▸ Obecné ▸ Pokročilé stačí u Ollamy nebo LM Studia kliknout na Připojit (výchozí adresa localhost, jde změnit). Model se vybírá v chatu jako dosud.
- Claude, OpenAI a DeepSeek fungují beze změny.

## 0.2.0 – 2026-09-26

- Asistent AI u dokumentu (volitelný, ve výchozím stavu vypnutý): zapíná se v Nastavení ▸ Obecné ▸ Pokročilé, kde zadáte vlastní klíč API pro Claude, OpenAI nebo DeepSeek. Klíče jsou jen v Klíčence. Ikona robota v liště (⌥⌘A) se objeví až po zapnutí a zadání klíče.
- Chat vpravo vedle náhledu, pro každý dokument vlastní. Model se volí přímo v chatu. Asistent vidí jen svůj dokument, konverzace se neukládá.
- Pokyny jako „přepiš úvod čtivěji“ nebo „zkrať výběr“ asistent provede rovnou v textu. Během práce je dokument jen pro čtení, změněná místa se zvýrazní a celý pokyn vrátí jedno ⌘Z. Tlačítko Stop práci přeruší.
- Volitelná rešerše na webu (Claude, OpenAI) se zdroji jako odkazy. U velkých dokumentů se před odesláním zobrazí odhad tokenů a nabídka poslat jen výběr.
- Nová ikona aplikace

## 0.1.6 – 2026-09-25

- Fix visual problems UI

## 0.1.5 – 2026-09-25

- Dělicí čáry mezi knihovnou, editorem a náhledem končí pod lištou, už neprocházejí titulkovým pruhem
- Šířka knihovny a poměr editoru a náhledu se pamatují pro všechna okna a dokumenty i po restartu, dokud dělič znovu nepřetáhnete
- Tlačítko náhledu přepne z režimu čtení rovnou do rozdělení editor a náhled, není potřeba nejdřív vypnout čtení
- Dokument otevřený z knihovny v režimu čtení už krátce neprobliká v rozdělení

## 0.1.4 – 2026-09-24

- Knihovna ukazuje název souboru (jako Finder), ne první nadpis; přejmenování souboru se v ní hned projeví. Nadpis je vidět v náhledu textu pod názvem.

## 0.1.3 – 2026-09-24

- Přejmenování dokumentu přímo v knihovně: pravé tlačítko ▸ Přejmenovat… (v seznamu i ve stromu složek), otevřené okno se přesune s ním
- Dělicí čára mezi editorem a náhledem si pamatuje polohu: platí pro všechna okna i po restartu, dokud ji znovu nepřetáhnete
- Sdílení vždy posílá soubor .md s aktuálním textem (i neuloženým), taky u dokumentu bez názvu
- Soubor ▸ Poslat přes AirDrop… a Soubor ▸ Sdílet…, v knihovně Sdílet a AirDrop v kontextové nabídce
- Soubor ▸ Exportovat jako Markdown… (⌥⌘E): kopie .md do libovolné složky přímo v nabídce Soubor

## 0.1.2 – 2026-09-24

- Mazání dokumentů v knihovně: pravé tlačítko ▸ Přesunout do koše (nebo ⌘⌫), v seznamu i ve stromu složek
- Čtecí režim v liště (tlačítko s knížkou, ⌘/): jen vykreslený dokument jako čitelná stránka se sloupcem uprostřed
- Export ▸ Markdown…: kopie dokumentu kamkoli v systémovém okně pro uložení
- Oprava: okno otevřené ve čtecím režimu zůstávalo prázdné
- Čeština pro položky aktualizací

## 0.1.1 – 2026-09-24

- Úkolové položky v náhledu, exportu a Quick Looku už nemají vedle zaškrtávátka navíc odrážku
- Copyright a odkaz na zdrojový kód v okně O aplikaci
- Hashline je open source pod licencí MIT

## 0.1.0 – 2026-09-24

První veřejné vydání.

- Editor Markdownu se zvýrazněnou syntaxí a živým HTML náhledem (rozvržení podle MacDownu)
- Formátovací lišta, přepínač světlého a tmavého vzhledu, režimy čtení, soustředění a psacího stroje
- Knihovna dokumentů, osnova, hledání v knihovně, rychlé otevření, najít a nahradit s regexem
- Tabulky, poznámky pod čarou, obsah, emoji, matematika, diagramy Mermaid, obrázky
- Export do HTML, PDF, PNG a přes Pandoc; import přes Pandoc
- Témata, čeština a angličtina, Quick Look, Služby, přístupnost
- Bezpečnost: sandbox, sanitizace HTML, ochrana proti nepřátelským dokumentům
- Aktualizace přes Sparkle (jednou týdně, po souhlasu)
