# Deployment Notes

## Flutter App

Environment files:

- Dev: `env/dev.json`
- Prod: `env/prod.json`

Commands:

```sh
flutter run --dart-define-from-file=env/dev.json
flutter build apk --release --dart-define-from-file=env/prod.json
flutter build appbundle --release --dart-define-from-file=env/prod.json
```

Before prod, replace `API_BASE_URL` in `env/prod.json` with your HTTPS API URL.

## Backend API

Environment examples already live in:

- `/home/venkat/git/food-order/food-order-api/.env.dev.example`
- `/home/venkat/git/food-order/food-order-api/.env.prod.example`

Production must use `SPRING_PROFILES_ACTIVE=prod` and real values for database,
JWT, Razorpay, Firebase, SMS, and CORS.

## Admin Portal

Environment examples live in:

- `/home/venkat/git/food-order/admin-portal/.env.development.example`
- `/home/venkat/git/food-order/admin-portal/.env.production.example`

Production build:

```sh
cp .env.production.example .env.production
npm run build
```

Set `VITE_API_BASE_URL` to the same HTTPS API URL used by Flutter.
