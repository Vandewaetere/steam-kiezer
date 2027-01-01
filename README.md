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
