# Medify (doctor app)

The Flutter app doctors use with the [OTP-based medicine dispenser](../README.md). Doctors sign in, fill in a prescription and check the medicine stock. Submitting a prescription texts an OTP to the patient and sends the prescription to the ESP32.

For setup, see [Doctor app (Flutter)](../README.md#2-doctor-app-flutter) in the main README. The app won't build until you create `lib/secrets.dart` from `lib/secrets.example.dart`.

## Code layout

| Path | What it is |
| --- | --- |
| `lib/main.dart` | App entry point |
| `lib/pages/` | App screens |
| `lib/providers/` | Shared app state (medicine inventory) |
| `lib/experimental/` | Experiments the app doesn't use |
| `assets/ipd.json` | Doctor list used for sign-in |
| `test/` | Widget tests |

## Tests

The tests also need `lib/secrets.dart`, but its values can be left empty.

```bash
flutter test
```
