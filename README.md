# IoT_Enabled_Medicine_Vending_Machine


An IoT medicine vending machine, built as our Innovative Product Development (IPD) project. It aims to cut waiting times and make medicines easier to get. The machine hands out a patient's prescription only after they enter a one-time password (OTP). A doctor fills in a prescription in a Flutter app. The app texts a 6-digit OTP to the patient through Twilio and sends the prescription to an ESP32 over Wi-Fi. When the patient types the OTP on the dispenser's keypad, the ESP32 turns the servos for each prescribed medicine and releases them.

## Demo

**[Watch the full demonstration (54 seconds)](docs/media/full-demonstration.mp4)**

| Time | What happens |
| --- | --- |
| 0:00 | The doctor signs in to the app |
| 0:09 | The doctor fills in the patient's details and adds two medicines |
| 0:32 | The app generates an OTP after the prescription is submitted |
| 0:35 | The patient receives the OTP by SMS |
| 0:38 | The patient enters the OTP on the keypad |
| 0:50 | The machine dispenses the medicines |
| 0:52 | The patient collects them from the tray |

| Final machine: OTP to medicine | First prototype (3× speed) |
| :---: | :---: |
| <a href="docs/media/full-demonstration.mp4"><img src="docs/media/final-machine-demo.gif" alt="The app generates an OTP, the patient shows it on their phone and types it on the keypad, then the machine drops two strips of tablets" width="300"></a> | [![A cardboard prototype's motorised wire spiral pushing out strips of tablets](docs/media/prototype-dispensing-demo.gif)](docs/media/prototype-dispensing-demo.mp4) |
| May 2025 · [full demonstration](docs/media/full-demonstration.mp4) | July 2024 · [full video](docs/media/prototype-dispensing-demo.mp4) |

| Entering the OTP | Keypad and OLED |
| :---: | :---: |
| <img src="docs/media/otp-entry.jpg" alt="Pressing a key on the vending machine's keypad, with medicines loaded in the spirals" width="380"> | <img src="docs/media/keypad-closeup.jpg" alt="Close-up of the keypad and OLED screen beside the loaded spirals" width="320"> |

The videos have no sound. Faces and private details are blurred in the full demonstration.

## How it works

![System flowchart: the doctor app sends the OTP to the patient's phone and the prescription to the ESP32 dispenser, which turns the servos once the OTP is validated](docs/flowchart.png)

This is the final design. The [earlier design diagrams](#earlier-design-diagrams) are further down.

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
| [firmware/medicine_dispenser/](firmware/medicine_dispenser/) | ESP32 firmware: Wi-Fi web server, keypad, OLED and servo control |
| [doctor_app/](doctor_app/) | Flutter app for doctors (the "Medify" app) |
| [doctor_app/lib/pages/](doctor_app/lib/pages/) | App screens: home, doctor sign-in, loading, prescription form and inventory |
| [doctor_app/lib/pages/prescription_form_page.dart](doctor_app/lib/pages/prescription_form_page.dart) | Prescription form, OTP generation, Twilio SMS, bill and the POST to the ESP32 |
| [doctor_app/lib/providers/inventory_provider.dart](doctor_app/lib/providers/inventory_provider.dart) | In-memory stock for each medicine (starts at 7 of each) |
| [docs/](docs/) | Diagrams, photos and demo videos |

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

To add or rename a medicine, change all of these together: `medmap` in `setup()` in the firmware, `_allMeds` and `generateBill()` in `prescription_form_page.dart`, and the map in `inventory_provider.dart`.

## Setup

### 1. ESP32 firmware

Arduino libraries you need: **ESP32 board support**, **Adafruit GFX**, **Adafruit SSD1306**, **Adafruit PWM Servo Driver**, **ArduinoJson** (v6) and **Keypad**.

1. Open [firmware/medicine_dispenser/medicine_dispenser.ino](firmware/medicine_dispenser/medicine_dispenser.ino) in the Arduino IDE.
2. Create your local secrets file and add your Wi-Fi network details. `secrets.h` is gitignored.
   ```bash
   cp firmware/medicine_dispenser/secrets.example.h firmware/medicine_dispenser/secrets.h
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

> **Warning:** Put real credentials only in `secrets.dart` and `secrets.h`. Both are gitignored. Never put them in the `*.example` templates.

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

Available after the first successful dispense. It's meant to return the servo channel numbers for the OTP just used, for example `{"medicines":[1,2]}`. The firmware clears the entered OTP before it can answer, so for now it normally returns an empty list.

## Using the keypad

| Key | Action |
| --- | --- |
| `0`–`9` | Enter an OTP digit (6 at most) |
| `#` | Submit the OTP |
| `A`–`D`, `*` | Not allowed. The entry is cleared and an error is shown. |

The OLED shows `Incorrect OTP` for an unknown OTP, or a prompt if you press `#` before entering 6 digits.

## Earlier design diagrams

**Process flow (August 2024).** The final firmware keeps prescriptions in memory, so they're lost when it restarts. It doesn't use the database shown here.

![Early process flow: the doctor's Flutter form creates a JSON file and an OTP; the user enters the OTP on a keypad, the matching servos move and the medicines are dispensed](docs/process-flow.png)

**Hardware block diagram (March 2025).** The servo shield is the PCA9685 driver.

![Hardware block diagram: a matrix keypad and the Flutter app connect to the ESP32, which drives several dispensing servos through a servo shield](docs/hardware-block-diagram.png)

## Team

- [GargeyaOHKO](https://github.com/GargeyaOHKO)
- [adit-smoak](https://github.com/adit-smoak)

The final app and firmware come from the team's [OTP-based-Medicine-Dispenser](https://github.com/adit-smoak/OTP-based-Medicine-Dispenser) repository. Its commit history is included here.
