# Kerekasztal – Avalon-szerű társasjáték iOS-re és Androidra

## A projekt
- Flutter app (Dart), egyetlen kódbázis iPhone-ra és Androidra. Egy telefonon fut, amit a játékosok körbeadnak.
- A teljes szabályrendszer és a képernyők sorrendje: `docs/avalon-szabalyok.md`. Ez az elsődleges specifikáció, ettől ne térj el egyeztetés nélkül.
- A Tó Úrnője kiegészítés NEM része a játéknak.
- Az app teljesen offline működik, nincs szerver és nincs hálózati kommunikáció.

## Technikai irányelvek
- Flutter stable, Material 3. Csak a feltétlenül szükséges csomagokat használd (pl. `shared_preferences` a mentéshez); új csomag felvétele előtt kérdezz.
- Mappák:
  - `lib/models/` – szerepek, szabálytáblázatok, játékállapot (tiszta Dart, Flutter-függőség nélkül)
  - `lib/screens/` – képernyőnként egy fájl
  - `lib/widgets/` – közös elemek (pl. „Add át a telefont” képernyő)
  - `lib/l10n/` – fordítások: `app_strings.dart` (közös felület), `strings_hu.dart`, `strings_en.dart`. Új szöveg minden nyelvi fájlba kerüljön.
  - `lib/services/` – mentés (`shared_preferences`) és az app állapota
  - `test/` – unit tesztek a játéklogikához
- A játékállapot legyen JSON-ná alakítható, és mentődjön, hogy bezárás után folytatható legyen.
- A felület többnyelvű, a nyelv választható. Egyelőre csak a magyar fordítás készül el.
- A kódban minden angol: azonosítók, kommentek, hibaüzenetek, tesztek. A felhasználónak szóló szöveg csak a fordítási fájlokban lehet, a `lib/models/` mappában nem.
- Álló tájolás, telefonra optimalizálva; működjön kis és nagy kijelzőn is.

## Titkosság (fontos)
- Titkos információ (szerep, küldetéslap) csak egy „Add át a telefont: X” képernyő és egy megerősítő érintés után jelenhet meg, és egy „Elrejtem” gombbal tűnjön el.
- A küldetés eredményénél csak a siker/kudarc lapok száma látszódjon, ki melyiket adta, soha.

## Ellenőrzés
- Változtatás után futtasd: `flutter analyze` és `flutter test`, és javítsd a hibákat.
