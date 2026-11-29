# Avalon

Avalon-szerű rejtett szerepes társasjáték 5–10 főre, egyetlen körbeadott telefonnal. Flutter webes alkalmazás, böngészőben fut, telepítés nélkül.

- Szabályok és képernyők: [docs/avalon-szabalyok.md](docs/avalon-szabalyok.md)
- Fejlesztési irányelvek: [CLAUDE.md](CLAUDE.md)

## Futtatás fejlesztés közben

```bash
flutter run -d chrome
```

## Ellenőrzés

```bash
flutter analyze && flutter test
```

## Éles build

```bash
flutter build web --release --no-web-resources-cdn
```

Az eredmény a `build/web/` mappában van.

## Közzététel

Az oldal GitHub Pages-en fut: https://avalon.pixelpekseg.com. Minden `main` ágra történő push után a [deploy workflow](.github/workflows/deploy.yml) lefuttatja az ellenőrzéseket, buildel, és publikál.
