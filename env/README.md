# Flutter Environment Files

Use these with `--dart-define-from-file` so each build points at the right API.

Dev:

```sh
flutter run --dart-define-from-file=env/dev.json
```

Prod APK:

```sh
flutter build apk --release --dart-define-from-file=env/prod.json
```

Prod app bundle:

```sh
flutter build appbundle --release --dart-define-from-file=env/prod.json
```

Before production, replace `https://api.your-domain.com` in `env/prod.json`
with the deployed backend URL.
