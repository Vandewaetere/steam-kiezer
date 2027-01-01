# Steam Kiezer

Een keuzescherm voor de Mac: start je **Steam voor Mac** of de **Windows-versie van Steam in CrossOver**? Kies met je controller, toetsenbord of muis.

![Keuzescherm met Native en CrossOver](docs/screenshot.jpg)

Draait de andere Steam nog, dan sluit Steam Kiezer die eerst netjes af.

## Wat heb je nodig?

- Een Mac met Apple Silicon en macOS 14 of nieuwer
- [Homebrew](https://brew.sh)
- Steam voor Mac
- [CrossOver](https://www.codeweavers.com/crossover) (betaald, met gratis proefperiode)
- De Command Line Tools van Apple, om de app te bouwen

## Installeren

### 1. Installeer Steam en CrossOver

```sh
brew install --cask steam
brew install --cask crossover
```

### 2. Installeer Steam ook in CrossOver

CrossOver heeft zijn eigen Windows-versie van Steam nodig:

1. Open CrossOver en klik op **Install**.
2. Zoek **Steam** en volg de stappen.
3. Noem de bottle precies **`Steam`** en laat de standaardmap staan.
4. Open Steam één keer vanuit CrossOver en log in.

### 3. Bouw en installeer Steam Kiezer

Heb je de Command Line Tools nog niet, voer dan eerst `xcode-select --install` uit.

```sh
git clone https://github.com/Vandewaetere/steam-kiezer.git
cd steam-kiezer
./build.sh
cp -R "build/Steam Kiezer.app" /Applications/
```

Zet **Steam Kiezer** daarna in je Dock, in plaats van Steam zelf.

## Bediening

| | Controller | Toetsenbord |
|---|---|---|
| Kiezen | D-pad of linkerstick | ← → |
| Openen | A (PlayStation: ✕) | Enter of spatie |
| Sluiten | B (PlayStation: ○) | Esc |

Met de muis klik je gewoon op een icoon. Je koppelt een controller via **Systeeminstellingen > Bluetooth**.

## De Home-knop van je controller

Je kunt Steam Kiezer openen door de Home-knop (Xbox- of PS-knop) lang in te drukken:

1. Open **Systeeminstellingen > Gamecontrollers**.
2. Kies **Steam Kiezer** als app voor lang drukken op de Home-knop.
3. Laat **Steam** in de lijst met uitzonderingen voor de Home-knop staan, zodat de knop in Steam zelf blijft werken.

Wat er dan gebeurt:

- **Er draait geen Steam:** je krijgt het keuzescherm.
- **Er draait al een Steam:** die komt meteen naar voren, zonder keuzescherm.

### Instellen via de terminal

Dit doet hetzelfde als stap 2:

```sh
defaults write com.apple.GameController homeButtonLongPressAction -string local.steam-kiezer
```

Terug naar gewoon Steam:

```sh
defaults write com.apple.GameController homeButtonLongPressAction -string com.valvesoftware.steam
```

Apple documenteert deze instelling niet, dus een macOS-update kan haar veranderen. Werkt de knop niet meteen, koppel je controller dan opnieuw of kies de app in Systeeminstellingen.

### Beperking bij CrossOver

De uitzondering voor de Home-knop geldt alleen voor Steam voor Mac. Steam in CrossOver heeft voor macOS geen eigen app-ID. Lang drukken haalt die Steam wel naar voren, maar of de knop daarin ook het Steam-menu opent, is niet getest.

### Wisselen

Wil je wisselen terwijl Steam draait? Sluit Steam eerst af, of houd **Option (⌥)** ingedrukt terwijl je Steam Kiezer opent.

## Problemen oplossen

| Melding | Oplossing |
|---|---|
| Steam voor Mac staat niet in Programma's | `brew install --cask steam` |
| CrossOver staat niet in Programma's | `brew install --cask crossover` |
| Steam staat nog niet in de CrossOver-bottle | Doe stap 2, en controleer of de bottle `Steam` heet |
| Steam sluit niet af | Sluit je game en daarna Steam zelf, en probeer opnieuw |

Heet je bottle anders? Pas `bottle` aan in `src/Launcher.swift` en bouw de app opnieuw.

## Goed om te weten

- Installeer een update door `git pull`, `./build.sh` en het kopiëren te herhalen.
- Test de controllerbediening met `./build.sh test`.
- Verwijderen: gooi `Steam Kiezer.app` in de prullenmand.
- Het Dock-icoon wordt bij het bouwen overgenomen van je eigen Steam.

Dit is een hobbyproject en hoort niet bij Valve, Apple of CodeWeavers.
