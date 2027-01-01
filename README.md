# Steam Kiezer

Een kleine Mac-app die bij het openen vraagt welke Steam je wilt starten:

- **Native**: Steam voor Mac
- **CrossOver**: de Windows-versie van Steam in CrossOver

Draait de andere Steam nog, dan sluit de app die eerst netjes af.

## Vereisten

- Steam in `/Applications/Steam.app`
- CrossOver in `/Applications/CrossOver.app`
- Een CrossOver-bottle met de naam `Steam`, met Steam in de standaardmap

Gebruik je een andere bottle? Pas dan `bottleName` aan in `src/SteamKiezer.applescript`.

## Installeren

```sh
./build.sh
cp -R "build/Steam Kiezer.app" /Applications/
```

De eerste keer kan macOS toestemming vragen om Steam te bedienen. Dat is nodig om Steam voor Mac af te sluiten.

## Verwijderen

Gooi `Steam Kiezer.app` in de prullenmand.
