# ESP8266 NodeMCU Hardware Integration Guide

HALA-MITRA is designed to receive telemetry from your prototype hardware:
- **ESP8266 NodeMCU** (Wi-Fi microcontroller)
- **u-blox NEO-6M GPS module** (latitude, longitude)
- **DHT22** (temperature °C, humidity %)
- **Vibration sensor** (vibration detection / level)
- **Gyroscope (e.g., MPU-6050)** (tilt angle)
- **RTC module (e.g., DS3231)** (accurate timestamp)
- **OLED display (SSD1306)** (local status display)

## IMPORTANT SECURITY RULE
**NEVER put Firebase Admin private keys or service account JSON files inside the Flutter app OR commit them to GitHub.**

Recommended safe cloud path for ESP8266 → Cloud Firestore:
1. Create a lightweight **HTTPS Cloud Function** (or authenticated REST endpoint) that verifies a device API token stored in server secrets.
2. The ESP8266 sends an HTTPS `POST` request with JSON telemetry to that endpoint.
3. The Cloud Function writes the verified reading into Firestore collection `sensor_data/{deviceId}`.
4. The HALA-MITRA Flutter app reads `sensor_data` and automatically replaces the clearly labelled **Demo Mode** panel with live data!

## Expected Firestore Document Structure (`sensor_data/{deviceId}`)
```json
{
  "deviceId": "ESP8266-HM-001",
  "machineryId": "mach_1",
  "machineryName": "Mahindra 575 DI Tractor",
  "latitude": 17.9784,
  "longitude": 79.5941,
  "locationLabel": "Warangal Sector 2",
  "temperatureC": 31.4,
  "humidityPercent": 56.0,
  "vibrationStatus": "Moderate",
  "vibrationDetected": true,
  "tiltAngle": 3.2,
  "workingStatus": "Running",
  "isOnline": true,
  "isSampleData": false,
  "lastUpdated": "2026-12-26T09:15:00Z"
}
```

## Ready-to-Use Arduino Firmware Template
A complete ESP8266 NodeMCU sketch covering **NEO-6M GPS, DHT22, Vibration sensor, MPU-6050 Gyroscope, DS3231 RTC, and SSD1306 OLED** is saved at:

`hardware/hala_mitra_esp8266/hala_mitra_esp8266.ino`

Open it in Arduino IDE, install the listed libraries via Library Manager, fill in your Wi-Fi credentials, secure HTTPS ingestion URL, and device key, then upload to your NodeMCU.

## Example Arduino Sketch Skeleton (ESP8266)
> Use this as a starting template after deploying your HTTPS ingestion endpoint.

```cpp
#include <ESP8266WiFi.h>
#include <ESP8266HTTPClient.h>
#include <WiFiClientSecure.h>

const char* WIFI_SSID = "YOUR_WIFI_NAME";
const char* WIFI_PASS = "YOUR_WIFI_PASSWORD";
const char* INGEST_URL = "https://YOUR_REGION-YOUR_PROJECT.cloudfunctions.net/ingestTelemetry";
const char* DEVICE_KEY = "REPLACE_WITH_DEVICE_SECRET";

void sendTelemetry(float lat, float lon, float tempC, float humidity,
                   bool vibration, float tiltDeg, const char* status) {
  if (WiFi.status() != WL_CONNECTED) return;

  WiFiClientSecure client;
  client.setInsecure(); // Replace with server root CA certificate for production!

  HTTPClient http;
  http.begin(client, INGEST_URL);
  http.addHeader("Content-Type", "application/json");
  http.addHeader("X-Device-Key", DEVICE_KEY);

  String payload = "{";
  payload += "\"deviceId\":\"ESP8266-HM-001\",";
  payload += "\"machineryName\":\"Mahindra 575 DI Tractor\",";
  payload += "\"latitude\":" + String(lat, 6) + ",";
  payload += "\"longitude\":" + String(lon, 6) + ",";
  payload += "\"temperatureC\":" + String(tempC, 1) + ",";
  payload += "\"humidityPercent\":" + String(humidity, 1) + ",";
  payload += "\"vibrationDetected\":" + String(vibration ? "true" : "false") + ",";
  payload += "\"vibrationStatus\":\"" + String(vibration ? "Moderate" : "Normal") + "\",";
  payload += "\"tiltAngle\":" + String(tiltDeg, 1) + ",";
  payload += "\"workingStatus\":\"" + String(status) + "\",";
  payload += "\"isOnline\":true,";
  payload += "\"isSampleData\":false";
  payload += "}";

  int httpCode = http.POST(payload);
  Serial.printf("Telemetry POST status: %d\n", httpCode);
  http.end();
}
```
