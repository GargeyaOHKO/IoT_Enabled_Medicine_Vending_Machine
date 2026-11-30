# OTP-based Medicine Dispenser

An automated medicine dispenser that hands out a patient's prescription only after they enter a one-time password (OTP). A doctor fills in a prescription in a Flutter app. The app texts a 6-digit OTP to the patient through Twilio and sends the prescription to an ESP32 over Wi-Fi. When the patient types the OTP on the dispenser's keypad, the ESP32 turns the servos for each prescribed medicine and releases them.

## How it works

![System flowchart: the doctor app sends the OTP to the patient's phone and the prescription to the ESP32 dispenser, which turns the servos once the OTP is validated](docs/flowchart.png)

1. **Doctor sign-in.** The doctor enters their name and registration number. The app checks them against the bundled registry in [doctor_app/assets/ipd.json](doctor_app/assets/ipd.json).
2. **Prescription.** The doctor enters the patient's name, age, phone number and gender, then picks up to 9 medicines from the supported list.
3. **On submit**, the app:
   - generates a 6-digit OTP,
   - texts it to the patient through the Twilio REST API,
   - works out the bill from the built-in price list,
   - POSTs the prescription as JSON to the ESP32's `/upload` endpoint,
   - reduces the local inventory counts.
4. **Dispensing.** The ESP32 stores the OTP and the servo for each medicine. The patient types the 6 digits on the keypad and presses `#`. If the OTP matches, each medicine's servo turns and drops that medicine.

## Repository layout

| Path | What it is |
| --- | --- |
| [best_web_server/best_web_server.ino](best_web_server/best_web_server.ino) | ESP32 firmware: Wi-Fi web server, keypad, OLED and servo control |
| [doctor_app/](doctor_app/) | Flutter app for doctors (the "Medify" app) |
| [doctor_app/lib/pages/prescription_form.dart](doctor_app/lib/pages/prescription_form.dart) | Prescription form, OTP generation, Twilio SMS, bill and the POST to the ESP32 |
| [doctor_app/lib/pages/doctor_sign_inpage.dart](doctor_app/lib/pages/doctor_sign_inpage.dart) | Doctor sign-in against `ipd.json` |
| [doctor_app/lib/inventory_provider.dart](doctor_app/lib/inventory_provider.dart) | In-memory stock for each medicine (starts at 7 of each) |
| [doctor_app/lib/pages/inventory_info.dart](doctor_app/lib/pages/inventory_info.dart) | Inventory screen with a reset button for each medicine |
| [doctor_app/lib/send otp/send_otp_to_patient.js](doctor_app/lib/send%20otp/send_otp_to_patient.js) | Optional Node/Express server with a `POST /send-otp` endpoint, for sending the SMS from a server instead of the app |
| [doctor_app/lib/send_data_to_esp32.dart](doctor_app/lib/send_data_to_esp32.dart), [send_json_file.dart](doctor_app/lib/send_json_file.dart), [database/](doctor_app/lib/database/), [pages/patient_info.dart](doctor_app/lib/pages/patient_info.dart) | Experimental code (MQTT transport, a test JSON sender, SQLite patient history). None of it is used by the main flow. |

## Hardware

| Component | Connection |
| --- | --- |
| ESP32 dev board | — |
| 4x4 matrix keypad | Rows → GPIO 32, 33, 25, 26 · Columns → GPIO 27, 14, 12, 13 |
| SSD1306 128×64 OLED (I²C) | Address `0x3C` on the default I²C pins |
| PCA9685 16-channel PWM driver (I²C) | Address `0x40`, PWM frequency 60 Hz |
| 9 servos (one per medicine compartment) | PCA9685 channels 1–9 |

### Medicine → servo mapping

Medicine names must match exactly in the app and the firmware.

| Channel | Medicine | Price (₹) |
| --- | --- | --- |
| 1 | Cetrizine | 50 |
| 2 | Pan 40 | 100 |
| 3 | Pan D | 150 |
| 4 | Sinarest | 100 |
| 5 | Cyclo | 75 |
| 6 | Gp 200 | 200 |
| 7 | Augmentin 625 | 125 |
| 8 | Flavocip 200 | 200 |
| 9 | Diclogen | 160 |

To add or rename a medicine, change all of these together: `medmap` in `setup()` in the firmware, `_allMeds` and `generateBill()` in `prescription_form.dart`, and the map in `inventory_provider.dart`.

## Setup

### 1. ESP32 firmware

Arduino libraries you need: **ESP32 board support**, **Adafruit GFX**, **Adafruit SSD1306**, **Adafruit PWM Servo Driver**, **ArduinoJson** (v6), **Keypad**, **ESP32Servo** and **QRCode**.

1. Open [best_web_server/best_web_server.ino](best_web_server/best_web_server.ino) in the Arduino IDE.
2. Create your local secrets file and add your Wi-Fi network details. `secrets.h` is gitignored.
   ```bash
   cp best_web_server/secrets.example.h best_web_server/secrets.h
   ```
   ```cpp
   #define WIFI_SSID     "your-ssid"
   #define WIFI_PASSWORD "your-password"
   ```
3. Flash the board and open the Serial Monitor at **115200 baud**. Note the IP address it prints after connecting.
4. The OLED shows `Enter OTP!` once the board is ready.

### 2. Doctor app (Flutter)

You need the Flutter SDK with Dart `>=3.4.3`.

1. Create your local secrets file. `lib/secrets.dart` is gitignored, and the app won't build without it.
   ```bash
   cp doctor_app/lib/secrets.example.dart doctor_app/lib/secrets.dart
   ```
   Then fill in these values:
   - `twilioAccountSid`, `twilioAuthToken` and `twilioNumber` (the number in E.164 format, e.g. `+15551234567`)
   - `esp32Url`, for example `http://192.168.1.50/upload`, using the IP from step 1.3
2. Run the app:
   ```bash
   cd doctor_app
   flutter pub get
   flutter run
   ```
3. The phone or emulator running the app must be on the **same network** as the ESP32.

> **Warning:** Put real credentials only in `secrets.dart`, `secrets.h` or `.env`. All three are gitignored. Never put them in the `*.example` templates.

### 3. (Optional) OTP server in Node

[send_otp_to_patient.js](doctor_app/lib/send%20otp/send_otp_to_patient.js) is a small Express server that sends the OTP SMS from a backend instead of from the app:

It reads its Twilio credentials from the environment variables `TWILIO_ACCOUNT_SID`, `TWILIO_AUTH_TOKEN` and `TWILIO_NUMBER`. [.env.example](doctor_app/lib/send%20otp/.env.example) lists them. If any of them is missing, the server exits on startup.

```bash
npm install express twilio
export TWILIO_ACCOUNT_SID=AC... TWILIO_AUTH_TOKEN=... TWILIO_NUMBER=+1...
node "doctor_app/lib/send otp/send_otp_to_patient.js"
# POST http://localhost:3000/send-otp  {"phone": "+91...", "otp": "123456"}
```

The Flutter app doesn't call this server at the moment; it talks to Twilio directly.

## ESP32 API

### `POST /upload`

Registers a prescription against an OTP.

```json
{
  "otp": "482915",
  "name": "Patient Name",
  "phone": "+91XXXXXXXXXX",
  "age": "34",
  "gender": "male",
  "medicines": [{ "name": "Pan 40" }, { "name": "Cetrizine" }],
  "bill": 150,
  "doctor": ""
}
```

The firmware only reads `otp`, `bill` and `medicines[].name`.

- `200 {"status":"success"}` when the prescription is stored
- `400 {"error":"No JSON received"}` or `400 {"error":"Invalid JSON"}` when the body is missing or can't be parsed

`OPTIONS /upload` answers the CORS preflight request.

### `GET /get`

After a successful dispense, returns the servo channel numbers for the last OTP entered, for example `{"medicines":[1,2]}`.

## Using the keypad

| Key | Action |
| --- | --- |
| `0`–`9` | Enter an OTP digit (6 at most) |
| `#` | Submit the OTP |
| `A`–`D`, `*` | Not allowed. The entry is cleared and an error is shown. |

The OLED shows `Incorrect OTP` for an unknown OTP, or a prompt if you press `#` before entering 6 digits.
