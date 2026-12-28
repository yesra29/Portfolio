# Yesra Fatima

My portfolio, built with Flutter for the web.

Press **C**, **Q**, **E** or **X** on the home screen. Each key plays a small demo of something I've built.

## Run it

```bash
flutter pub get
flutter run -d chrome
```

Run the tests with `flutter test`.

## Where things are

| Path | What's inside |
|---|---|
| `lib/data/content.dart` | All the text and links on the site |
| `lib/theme/loadout.dart` | The colour sets |
| `lib/sections/` | One file per section, plus the ability demos and project drawings |
| `lib/widgets/` | Shared shapes, buttons and motion |
| `web/Yesra_Fatima_Resume.pdf` | The resume behind the "View resume" button |

## Publishing

Every push is tested and built, but nothing goes live by itself. To publish to GitHub Pages, open **Actions > Site > Run workflow** on `main`.

For any other host, run `flutter build web --release` and upload `build/web`.

Fonts are Saira Extra Condensed and Barlow, both under the SIL Open Font License. This is a fan-made theme and isn't affiliated with Riot Games.
