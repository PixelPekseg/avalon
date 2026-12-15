# False Crown – titkos szerepes társasjáték webes alkalmazásként

## A projekt
- Flutter webes alkalmazás (Dart), csak web platform: nincs iOS- vagy Android-projekt. Telefonos böngészőben fut, egy telefonon, amit a játékosok körbeadnak.
- A kód és a csomag neve (`kerekasztal`) belső név; a felhasználó minden nyelven „False Crown” néven látja (a nevet nem fordítjuk). Az „Avalon” név csak a webes leírás egy mondatában szerepelhet.
- A teljes szabályrendszer és a képernyők sorrendje: `docs/false-crown-szabalyok.md`. Ez az elsődleges specifikáció, ettől ne térj el egyeztetés nélkül.
- A Tó Úrnője kiegészítés NEM része a játéknak.
- Az app statikus fájlokként van kiszolgálva: GitHub Pages, https://pixelpekseg.github.io/avalon/ (saját domain nélkül; a `web/index.html` canonical linkje, a `web/sitemap.xml` és a `web/robots.txt` erre a címre mutat). A `main` ágra pusholva a `.github/workflows/deploy.yml` automatikusan buildel és publikál. Betöltés után nincs szerver és nincs hálózati kommunikáció, minden a böngészőben fut.

## Technikai irányelvek
- Flutter stable, Material 3. Csak a feltétlenül szükséges csomagokat használd (pl. `shared_preferences` a mentéshez); új csomag felvétele előtt kérdezz.
- Mappák:
  - `lib/models/` – szerepek, szabálytáblázatok, játékállapot (tiszta Dart, Flutter-függőség nélkül)
  - `lib/screens/` – képernyőnként egy fájl
  - `lib/widgets/` – közös elemek (pl. „Add át a telefont” képernyő)
  - `lib/l10n/` – fordítások: `app_strings.dart` (közös felület), `strings_hu.dart`, `strings_en.dart`, `strings_de.dart`. Új szöveg minden nyelvi fájlba kerüljön.
  - `lib/services/` – mentés (`shared_preferences`, weben a böngésző tárhelye) és az app állapota
  - `test/` – unit tesztek a játéklogikához
- A játékállapot legyen JSON-ná alakítható, és mentődjön, hogy bezárás után folytatható legyen.
- A felület többnyelvű (magyar, angol, német), a nyelv a főmenüben és játék közben is váltható.
- A kódban minden angol: azonosítók, kommentek, hibaüzenetek, tesztek. A felhasználónak szóló szöveg csak a fordítási fájlokban lehet, a `lib/models/` mappában nem.
- Álló telefonra tervezve, de minden képernyőn (kis és nagy telefon, tablet, laptop) igazodjon a mérethez: a felület arányosan skálázódik (`AdaptiveScale`), a háttér kitölti az ablakot, a tartalom pedig egy olvasható szélességű középső oszlopban van (`ContentColumn`). Lásd: `lib/widgets/responsive.dart`.
- Webes fájlok: `web/` (`index.html`, `manifest.json`, ikonok). Az ikonok forrása: `assets/icon/app_icon.svg`.
- Éles build: `flutter build web --release --no-web-resources-cdn` (minden fájl a saját tárhelyről töltődik, nem külső CDN-ről).

## Titkosság (fontos)
- Titkos információ (szerep, küldetéslap) csak egy „Add át a telefont: X” képernyő és egy megerősítő érintés után jelenhet meg, és egy „Elrejt” gombbal tűnjön el.
- A küldetés eredményénél csak a siker/kudarc lapok száma látszódjon, ki melyiket adta, soha.

## Ellenőrzés
- Változtatás után futtasd: `flutter analyze` és `flutter test`, és javítsd a hibákat.
