# Jonas Portfolio

A bilingual Flutter Web portfolio showcasing Software Factory, Expensee and Blog App. Riverpod manages the theme and GitHub snapshot. GoRouter handles language routes. Project search and language filters work entirely in the browser.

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

## Fonts

DM Sans and JetBrains Mono are downloaded during setup, checked against fonts/checksums and bundled locally. See fonts/ for the SIL Open Font Licenses.
