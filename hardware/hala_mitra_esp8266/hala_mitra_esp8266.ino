/*
 * HALA-MITRA – ESP8266 NodeMCU Telemetry Firmware Template
 *
 * Hardware components supported:
 *  - ESP8266 NodeMCU (Wi-Fi)
 *  - u-blox NEO-6M GPS module (SoftwareSerial RX/TX)
 *  - DHT22 Temperature & Humidity sensor
 *  - Vibration Sensor (Digital pin)
 *  - MPU-6050 Gyroscope / Accelerometer (I2C: SDA=D2, SCL=D1)
 *  - DS3231 RTC Module (I2C: SDA=D2, SCL=D1)
 *  - SSD1306 OLED Display 128x64 (I2C: SDA=D2, SCL=D1)
 *
 * Required Arduino Libraries (install via Library Manager):
 *  - TinyGPSPlus
 *  - DHT sensor library (by Adafruit)
 *  - Adafruit SSD1306 & Adafruit GFX Library
 *  - RTClib (by Adafruit)
 *  - Adafruit MPU6050
 *
 * SECURITY IMPORTANT:
 *  - NEVER embed Firebase Admin private keys or service account JSON in ESP8266 code.
 *  - Send JSON telemetry over HTTPS to a trusted ingestion endpoint (e.g. Firebase Cloud Function
 *    or authenticated backend API) that verifies X-Device-Key and writes to Firestore:
 *    sensor_data/{deviceId}.
 */

#include <ESP8266WiFi.h>
#include <ESP8266HTTPClient.h>
#include <WiFiClientSecure.h>
#include <Wire.h>
#include <SoftwareSerial.h>
#include <TinyGPSPlus.h>
#include <DHT.h>
#include <RTClib.h>
#include <Adafruit_GFX.h>
#include <Adafruit_SSD1306.h>
#include <Adafruit_MPU6050.h>
#include <Adafruit_Sensor.h>

// -------- EDIT THESE VALUES BEFORE UPLOADING --------
const char* WIFI_SSID   = "YOUR_WIFI_NAME";
const char* WIFI_PASS   = "YOUR_WIFI_PASSWORD";
const char* INGEST_URL  = "https://YOUR_REGION-YOUR_PROJECT.cloudfunctions.net/ingestTelemetry";
const char* DEVICE_KEY  = "REPLACE_WITH_SECURE_DEVICE_KEY";
const char* DEVICE_ID   = "ESP8266-HM-001";
const char* MACHINE_ID  = "mach_1";
const char* MACHINE_NAME = "Mahindra 575 DI Tractor";
// ----------------------------------------------------

// Pin definitions for NodeMCU ESP8266
#define DHTPIN         D4
#define DHTTYPE        DHT22
#define VIBRATION_PIN  D5
#define GPS_RX_PIN     D6   // Connect to NEO-6M TX
#define GPS_TX_PIN     D7   // Connect to NEO-6M RX

#define SCREEN_WIDTH   128
#define SCREEN_HEIGHT  64

DHT dht(DHTPIN, DHTTYPE);
SoftwareSerial gpsSerial(GPS_RX_PIN, GPS_TX_PIN);
TinyGPSPlus gps;
RTC_DS3231 rtc;
Adafruit_MPU6050 mpu;
Adafruit_SSD1306 display(SCREEN_WIDTH, SCREEN_HEIGHT, &Wire, -1);

bool rtcOk = false;
bool mpuOk = false;
bool oledOk = false;
unsigned long lastSendMs = 0;
const unsigned long SEND_INTERVAL_MS = 10000; // Every 10 seconds

void setup() {
  Serial.begin(115200);
  gpsSerial.begin(9600);
  Wire.begin(D2, D1); // SDA=D2, SCL=D1

  pinMode(VIBRATION_PIN, INPUT);
  dht.begin();

  oledOk = display.begin(SSD1306_SWITCHCAPVCC, 0x3C);
  if (oledOk) {
    display.clearDisplay();
    display.setTextSize(1);
    display.setTextColor(SSD1306_WHITE);
    display.setCursor(0, 0);
    display.println("HALA-MITRA IoT");
    display.println("Connecting WiFi...");
    display.display();
  }

  rtcOk = rtc.begin();
  mpuOk = mpu.begin();

  WiFi.mode(WIFI_STA);
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  Serial.print("Connecting to WiFi");
  int attempts = 0;
  while (WiFi.status() != WL_CONNECTED && attempts < 30) {
    delay(500);
    Serial.print(".");
    attempts++;
  }
  Serial.println();
  if (WiFi.status() == WL_CONNECTED) {
    Serial.print("WiFi Connected! IP: ");
    Serial.println(WiFi.localIP());
  } else {
    Serial.println("WiFi connection timeout - will retry in loop.");
  }
}

void loop() {
  // Continuously read GPS stream
  while (gpsSerial.available() > 0) {
    gps.encode(gpsSerial.read());
  }

  if (millis() - lastSendMs >= SEND_INTERVAL_MS) {
    lastSendMs = millis();

    float tempC = dht.readTemperature();
    float humidity = dht.readHumidity();
    if (isnan(tempC)) tempC = 0.0;
    if (isnan(humidity)) humidity = 0.0;

    bool vibrationDetected = digitalRead(VIBRATION_PIN) == HIGH;

    float lat = gps.location.isValid() ? gps.location.lat() : 0.0;
    float lon = gps.location.isValid() ? gps.location.lng() : 0.0;

    float tiltAngle = 0.0;
    if (mpuOk) {
      sensors_event_t a, g, temp;
      mpu.getEvent(&a, &g, &temp);
      // Approximate pitch tilt angle in degrees
      tiltAngle = abs(atan2(a.acceleration.x, a.acceleration.z) * 180.0 / PI);
    }

    String workingStatus = vibrationDetected ? "Running" : "Idle";
    String vibrationStatus = vibrationDetected ? "Moderate" : "Normal";
    String isoTime = "";

    if (rtcOk) {
      DateTime now = rtc.now();
      char buf[25];
      snprintf(buf, sizeof(buf), "%04d-%02d-%02dT%02d:%02d:%02dZ",
               now.year(), now.month(), now.day(),
               now.hour(), now.minute(), now.second());
      isoTime = String(buf);
    }

    updateOled(lat, lon, tempC, humidity, workingStatus);
    sendTelemetry(lat, lon, tempC, humidity, vibrationDetected,
                  vibrationStatus, tiltAngle, workingStatus, isoTime);
  }
}

void updateOled(float lat, float lon, float tempC, float hum, String status) {
  if (!oledOk) return;
  display.clearDisplay();
  display.setCursor(0, 0);
  display.println("HALA-MITRA MONITOR");
  display.printf("Status: %s\n", status.c_str());
  display.printf("T: %.1fC  H: %.1f%%\n", tempC, hum);
  display.printf("Lat: %.4f\n", lat);
  display.printf("Lon: %.4f\n", lon);
  display.printf("WiFi: %s\n", WiFi.status() == WL_CONNECTED ? "OK" : "OFF");
  display.display();
}

void sendTelemetry(float lat, float lon, float tempC, float humidity,
                   bool vibrationDetected, String vibrationStatus,
                   float tiltDeg, String workingStatus, String isoTime) {
  if (WiFi.status() != WL_CONNECTED) {
    Serial.println("WiFi offline - skipping POST.");
    return;
  }

  WiFiClientSecure client;
  // IMPORTANT: For production, replace setInsecure() with your server's root CA certificate!
  client.setInsecure();

  HTTPClient http;
  if (!http.begin(client, INGEST_URL)) {
    Serial.println("HTTP begin failed.");
    return;
  }
  http.addHeader("Content-Type", "application/json");
  http.addHeader("X-Device-Key", DEVICE_KEY);

  String payload = "{";
  payload += "\"deviceId\":\"" + String(DEVICE_ID) + "\",";
  payload += "\"machineryId\":\"" + String(MACHINE_ID) + "\",";
  payload += "\"machineryName\":\"" + String(MACHINE_NAME) + "\",";
  payload += "\"latitude\":" + String(lat, 6) + ",";
  payload += "\"longitude\":" + String(lon, 6) + ",";
  payload += "\"locationLabel\":\"" + String(gps.location.isValid() ? "NEO-6M GPS Fix" : "Waiting for GPS Fix") + "\",";
  payload += "\"temperatureC\":" + String(tempC, 1) + ",";
  payload += "\"humidityPercent\":" + String(humidity, 1) + ",";
  payload += "\"vibrationDetected\":" + String(vibrationDetected ? "true" : "false") + ",";
  payload += "\"vibrationStatus\":\"" + vibrationStatus + "\",";
  payload += "\"tiltAngle\":" + String(tiltDeg, 1) + ",";
  payload += "\"workingStatus\":\"" + workingStatus + "\",";
  payload += "\"isOnline\":true,";
  payload += "\"isSampleData\":false";
  if (isoTime.length() > 0) {
    payload += ",\"lastUpdated\":\"" + isoTime + "\"";
  }
  payload += "}";

  int code = http.POST(payload);
  Serial.printf("POST telemetry -> HTTP %d\n", code);
  http.end();
}
