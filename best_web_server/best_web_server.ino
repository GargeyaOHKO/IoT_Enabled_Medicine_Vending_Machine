#include <WiFi.h>
#include <SPI.h>
#include <Adafruit_GFX.h>
#include <Adafruit_SSD1306.h>
#include <WebServer.h>
#include <ArduinoJson.h>
#include <ESP32Servo.h>
#include <Wire.h>
#include <Keypad.h>
#include <Adafruit_PWMServoDriver.h>
#include <set>
#include <esp_task_wdt.h>
#include <qrcode.h>
#include "secrets.h"  // gitignored; copy secrets.example.h to secrets.h

#define OLEDDISPLAY
#define ser1 1
#define ser2 2
#define ser3 3
#define ser4 4
#define ser5 5
#define ser6 6
#define ser7 7
#define ser8 8
#define ser9 9
#define SERVO_MIN 125
#define SERVO_MAX 410
#define SCREEN_WIDTH 128 
#define SCREEN_HEIGHT 64
#define OLED_RESET -1 
#define SCREEN_ADDRESS 0x3C

Adafruit_SSD1306 display(SCREEN_WIDTH, SCREEN_HEIGHT, &Wire, OLED_RESET);
// QRcode qrcode (&display);

const char* ssid = WIFI_SSID;
const char* password = WIFI_PASSWORD;

String enteredOTP = "";

std::unordered_map<std::string, int> medmap;
std::unordered_map<int, std::set<int>> otpmednum;
std::unordered_map<int, int> otpbill;
std::unordered_map<int, std::string> servocon;

Adafruit_PWMServoDriver pwm = Adafruit_PWMServoDriver(0x40);
int pwma[10];

const byte rows = 4;
const byte cols = 4;

char hexkeys[rows][cols] = {
  {'1', '2', '3', 'A'},
  {'4', '5', '6', 'B'},
  {'7', '8', '9', 'C'},
  {'*', '0', '#', 'D'}
};

byte rowpins[rows] = {32, 33, 25, 26};
byte colpins[cols] = {27, 14, 12, 13};

Keypad kp = Keypad(makeKeymap(hexkeys), rowpins, colpins, rows, cols);

WebServer server(80);


void sweepservo(int num) {
    Serial.print("Rotating Servo: ");
    Serial.println(num);

    // int pulse = map(150, 0, 180, SERVO_MIN, SERVO_MAX);
    // pwm.setPWM(num, 0, pulse);
    
    pwm.setPWM(num, 0, SERVO_MAX);
    delay(1500);
    pwm.setPWM(num, 0, 0);
}

void handleOptions() {
    server.sendHeader("Access-Control-Allow-Origin", "*");
    server.sendHeader("Access-Control-Allow-Methods", "POST, GET, OPTIONS");
    server.sendHeader("Access-Control-Allow-Headers", "Content-Type");
    server.send(204);  
}

void handleJson() {
    if (!server.hasArg("plain")) {  
        server.sendHeader("Access-Control-Allow-Origin", "*");
        server.sendHeader("Access-Control-Allow-Methods", "POST, GET, OPTIONS");
        server.sendHeader("Access-Control-Allow-Headers", "Content-Type");
        server.send(400, "application/json", "{\"error\":\"No JSON received\"}");
        return;
    }

    String json = server.arg("plain");
    Serial.println("Received JSON: " + json);

    StaticJsonDocument<512> jsonDoc;
    DeserializationError error = deserializeJson(jsonDoc, json);
    if (error) {
        server.sendHeader("Access-Control-Allow-Origin", "*");
        server.sendHeader("Access-Control-Allow-Methods", "POST, GET, OPTIONS");
        server.sendHeader("Access-Control-Allow-Headers", "Content-Type");
        server.send(400, "application/json", "{\"error\":\"Invalid JSON\"}");
        return;
    }

    int otp = jsonDoc["otp"].as<int>();
    int bill = jsonDoc["bill"].as<int>();

    JsonArray medicines = jsonDoc["medicines"].as<JsonArray>();
    for (JsonObject med : medicines) {
        String medName = med["name"].as<String>();
        Serial.println(medName);
        otpmednum[otp].insert(medmap[std::string(medName.c_str())]); 
    }
    otpbill[otp] = bill;

    server.sendHeader("Access-Control-Allow-Origin", "*");
    server.sendHeader("Access-Control-Allow-Methods", "POST, GET, OPTIONS");
    server.sendHeader("Access-Control-Allow-Headers", "Content-Type");
    server.send(200, "application/json", "{\"status\":\"success\"}");
}

void handleOTPmatch(int otp) {
    for(auto val: otpmednum[otp]) {
        Serial.print(" ");
        Serial.print(val);
        Serial.print(" ");
        sweepservo(val);
    }
}

void setup() {
    Serial.begin(115200);
    WiFi.begin(ssid, password);
    
    while (WiFi.status() != WL_CONNECTED) {
        delay(500);
        Serial.print(".");
    }
        
    medmap["Cetrizine"] = 1;
    medmap["Pan 40"] = 2;
    medmap["Pan D"] = 3;
    medmap["Sinarest"] = 4;
    medmap["Cyclo"] = 5;
    medmap["Gp 200"] = 6;
    medmap["Augmentin 625"] = 7;
    medmap["Flavocip 200"] = 8;
    medmap["Diclogen"] = 9;

    servocon[1] = "ser1";
    servocon[2] = "ser2";
    servocon[3] = "ser3";
    servocon[4] = "ser4";
    servocon[5] = "ser5";
    servocon[6] = "ser6";
    servocon[7] = "ser7";
    servocon[8] = "ser8";
    servocon[9] = "ser9";
        
    Serial.println("\nConnected to Wi-Fi");
    Serial.println(WiFi.localIP());

    if(!display.begin(SSD1306_SWITCHCAPVCC, SCREEN_ADDRESS)) {
      Serial.println(F("SSD1306 allocation failed"));
      for(;;); 
    }

    display.clearDisplay();
    display.setTextSize(1);
    display.setTextColor(WHITE);
    display.setCursor(0,28);
    display.println("Enter OTP!");
    display.display();
    pwm.begin();
    pwm.setPWMFreq(60);
    delay(10);

    server.on("/upload", HTTP_POST, handleJson);
    server.on("/upload", HTTP_OPTIONS, handleOptions);  
    server.begin();
    Serial.println("Web Server Started");

}

void loop() {
    server.handleClient();

    char key = kp.getKey();
    if(key) {
      if(isDigit(key)) {
        if(enteredOTP.length() < 6) {
          enteredOTP += key;
          display.clearDisplay();
          display.setTextSize(1);
          display.setTextColor(WHITE);
          display.setCursor(28,28);
          display.println(enteredOTP);
          display.display();
          Serial.print(key);
        }
      } else if(key == '#') {
        if(enteredOTP.length() == 6) {
          int num = enteredOTP.toInt();
          if(otpmednum.find(num) != otpmednum.end()) {
            display.clearDisplay();
            display.display();
            handleOTPmatch(num);
            server.on("/get", HTTP_GET, []() {
              StaticJsonDocument<256> doc;
              JsonArray meds = doc.createNestedArray("medicines");
              for (int val : otpmednum[enteredOTP.toInt()]) {
                meds.add(val);
              }
              String jsonResponse;
              serializeJson(doc, jsonResponse);
              server.send(200, "application/json", jsonResponse);
            });

          } else {
            display.clearDisplay();
            display.setTextSize(1);
            display.setTextColor(WHITE);
            display.setCursor(28,28);
            display.println("Incorrect OTP");
            display.display();
            Serial.println("\nIncorrect OTP!");
            delay(5000);
          }
        } else {
          display.clearDisplay();
          display.setTextSize(1);
          display.setTextColor(WHITE);
          display.setCursor(0,28);
          display.println("Enter 6 digit OTP before submitting");
          display.display();
          Serial.println("\nEnter 6 digit otp before pressing #!");
          delay(2000);
        }
        enteredOTP = "";
        display.clearDisplay();
        display.setTextSize(1);
        display.setTextColor(WHITE);
        display.setCursor(28,28);
        display.println("Enter OTP: ");
        display.display();
      } else {
        display.clearDisplay();
        display.setTextSize(1);
        display.setTextColor(WHITE);
        display.setCursor(0,28);
        display.println("OTP cannot have characters!");
        display.display();
        Serial.println("OTP cannot have characters!");
        delay(5000);
        enteredOTP = "";
        display.clearDisplay();
        display.setTextSize(1);
        display.setTextColor(WHITE);
        display.setCursor(28,28);
        display.println("Enter OTP: ");
        display.display();
      }
    }
    delay(100);
}
