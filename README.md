# CityPulse

Мобильное приложение для поиска и покупки билетов на городские мероприятия.

## Запуск

```powershell
cd C:\Users\college\Desktop\prilozhenie
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
flutter run -d <Android_device_id>
```

В Chrome недоступны push-уведомления, вибрация, геолокация и некоторые мобильные API.
Карты могут быть ограничены сетевой доступностью браузера.

## Supabase

Не храните ключи в исходном коде. Передайте публичные параметры запуска:

```powershell
flutter run -d chrome --dart-define=SUPABASE_URL=https://PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=PUBLIC_ANON_KEY
```

Примените миграцию и деплой Edge Functions через установку Supabase CLI отдельно.
Секреты провайдера оплаты и подписи QR задаются только в Supabase Environment Variables.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
