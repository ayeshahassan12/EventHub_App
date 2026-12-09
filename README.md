# EventHub

Flutter app for browsing events, reserving tickets, managing bookings, and organizing events. The source archive includes the Android and web projects. It connects to the existing EventHub backend configured in `lib/constants/api_constants.dart`.

## Run the app

Use Flutter 3.44.6 with Dart 3.12.2 or a compatible later Flutter SDK. From the folder containing `pubspec.yaml`:

```sh
flutter pub get
flutter run -d chrome --web-hostname localhost --web-port 5000
```

Open `http://localhost:5000` if Chrome does not launch automatically. The existing backend allows that exact origin. Deployments on a different origin need that origin added to the backend's CORS configuration. The backend source is separate from this project.

For Android, connect a device or start an emulator, then select it with `flutter devices` and run `flutter run -d DEVICE_ID`. The configured ngrok endpoint must be reachable from the device.

## Account recovery

1. Open **Forgot Password?** from Login and submit your registered email address.
2. Open the email, then paste the reset link or token into the reset form.
3. Enter the same new password twice. It must be at least 10 characters long.
4. Log in with the new password.

Receiving the email depends on the existing backend's email service. The forgot-password endpoint gives the same response for registered and unregistered email addresses.

## Checks

```sh
dart analyze
flutter test
flutter build web
```
