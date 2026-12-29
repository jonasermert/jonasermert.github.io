# Jonas Portfolio

[Portfolio](https://jonasermert.github.io/Jonas-Portfolio/) · [Deutsch](https://jonasermert.github.io/Jonas-Portfolio/de)

A bilingual Flutter Web portfolio showcasing Software Factory, Expensee and Blog App. Riverpod manages the theme and GitHub snapshot. GoRouter handles language routes.

## Local development

Use Flutter 3.50.4 with Dart 3.14.4, Bash, curl and shasum.

```sh
bash tool/prepare.sh
flutter pub get --enforce-lockfile
dart tool/stats.dart
flutter analyze
flutter test
flutter run -d chrome
```

The stats step is optional. It updates only the public repository and follower counts. A checked-in snapshot is available if GitHub is unreachable.

## Deployment

GitHub Pages serves the `gh-pages` branch, which holds only the built site. To publish a change, build with the commands below and push the contents of build/web, including an empty `.nojekyll` file, to that branch. The copy named de.html lets GitHub Pages open /de directly.

```sh
flutter build web --release --no-web-resources-cdn --base-href /Jonas-Portfolio/
sed 's/<html lang="en">/<html lang="de">/' build/web/index.html > build/web/de.html
```

## Fonts

DM Sans and JetBrains Mono are downloaded during setup, checked against fonts/checksums and bundled locally. See fonts/ for the SIL Open Font Licenses.
