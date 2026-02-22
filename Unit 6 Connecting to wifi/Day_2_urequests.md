<!-- command: render -->

# Student Handout: Pico W Internet Messages with urequests (Choice Lab)

## Purpose

Today you will use your Pico W / Pico 2 W to send an HTTP request over the internet and receive text-based data. You will then display a result on the OLED screen.

You will choose ONE data source:

- Temperature for a location you choose (by ZIP code)
- Current time using TimeAPI.io
- Number of earthquakes detected recently (USGS)

The goal is to understand the idea:
"Your Pico is a messenger that asks the internet a question and receives an answer."

---

## What You Need

- Pico W / Pico 2 W
- USB cable
- Thonny
- Working WiFi connection code
- Small SSD1306 OLED (I2C)
- Libraries on the Pico:
  - ssd1306.py
  - urequests.py

---

## Part 0: OLED Setup

Wiring (common SSD1306 I2C):

- VCC -> 3V3(OUT)
- GND -> GND
- SDA -> GP0
- SCL -> GP1

OLED test code:

```python
from machine import Pin, I2C
import ssd1306
import time

i2c = I2C(0, sda=Pin(0), scl=Pin(1), freq=400000)
oled = ssd1306.SSD1306_I2C(128, 64, i2c, addr=0x3C)

oled.fill(0)
oled.text("OLED ready", 0, 0)
oled.show()
time.sleep(1)
```

If nothing appears, run:

```python
print(i2c.scan())
```

If it prints [60], your address is 0x3C.
If it prints [61], your address is 0x3D.

---

## Part 1: What is urequests?

When you use a browser, your computer sends an HTTP request and waits for a response.

`urequests` lets the Pico do the same thing.

Important:

- `urequests.get(url)` sends a request and waits for a response.
- It is blocking. Your program pauses while waiting.
- `response.status_code` shows if the request succeeded (200 means success).
- `response.text` is raw text.
- `response.json()` converts JSON into Python dictionaries.
- `response.close()` is required to free memory.

Example:

```python
import urequests

r = urequests.get("https://example.com")
try:
    print(r.status_code)
    print(r.text[:200])
finally:
    r.close()
```

---

## Part 2: Starter Code (WiFi + OLED)

Create a new file called `internet_choice_lab.py`.

Fill in your WiFi credentials.

```python
import network
import time
import urequests

from machine import Pin, I2C
import ssd1306

SSID = "YOUR_WIFI_NAME"
PASSWORD = "YOUR_WIFI_PASSWORD"

def oled_lines(oled, lines):
    oled.fill(0)
    y = 0
    for line in lines:
        oled.text(line[:16], 0, y)
        y += 10
    oled.show()

def connect_wifi(ssid, password, max_seconds=20):
    wlan = network.WLAN(network.STA_IF)
    wlan.active(True)
    if not wlan.isconnected():
        wlan.connect(ssid, password)

    start = time.ticks_ms()
    while not wlan.isconnected():
        elapsed = time.ticks_diff(time.ticks_ms(), start) / 1000
        if elapsed > max_seconds:
            return None
        time.sleep(1)

    return wlan

i2c = I2C(0, sda=Pin(0), scl=Pin(1), freq=400000)
oled = ssd1306.SSD1306_I2C(128, 64, i2c, addr=0x3C)

oled_lines(oled, ["Connecting..."])
wlan = connect_wifi(SSID, PASSWORD)

if wlan is None:
    oled_lines(oled, ["WiFi failed"])
    raise SystemExit

oled_lines(oled, ["WiFi OK"])
print("WiFi connected:", wlan.ifconfig())
```

---

## Part 3: Choose ONE Data Source

---

### Option A: Temperature by ZIP Code

```python
ZIP = "43210"

r = urequests.get("http://api.zippopotam.us/us/" + ZIP)
try:
    data = r.json()
    place = data["places"][0]
    city = place["place name"]
    state = place["state abbreviation"]
    lat = float(place["latitude"])
    lon = float(place["longitude"])
finally:
    r.close()

url = (
    "https://api.open-meteo.com/v1/forecast"
    "?latitude={:.4f}&longitude={:.4f}"
    "&current=temperature_2m"
    "&temperature_unit=fahrenheit"
).format(lat, lon)

r = urequests.get(url)
try:
    data = r.json()
    temp = data["current"]["temperature_2m"]
finally:
    r.close()

print("Temperature:", city, temp)
oled_lines(oled, [city[:16], "Temp:", str(temp) + " F"])
```

---

### Option B: Current Time (TimeAPI.io)

We will use:

https://timeapi.io/api/Time/current/zone?timeZone=America/New_York

```python
url = "https://timeapi.io/api/Time/current/zone?timeZone=America/New_York"

print("Requesting time...")
r = urequests.get(url)
try:
    print("Status:", r.status_code)
    data = r.json()
    time_string = data["time"]
    date_string = data["date"]
finally:
    r.close()

print("Date:", date_string)
print("Time:", time_string)

oled_lines(oled, ["New York Time", date_string, time_string])
```

Change the timezone in the URL if desired.

---

### Option C: Earthquake Count (USGS Past Hour)

```python
url = "https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/all_hour.geojson"

r = urequests.get(url)
try:
    data = r.json()
    count = data["metadata"]["count"]
finally:
    r.close()

print("Earthquakes in past hour:", count)
oled_lines(oled, ["USGS quakes", "Past hour:", "Count: " + str(count)])
```

---

## Extensions

1. Refresh every 60 seconds.
2. Add a loading screen.
3. Alternate between two screens.
4. Add error checking using status_code.
5. Change the timezone parameter.

---

## Troubleshooting

If the program appears to hang:

```python
print("Before request")
r = urequests.get(url)
print("After request")
```

If "After request" never prints, the site may be blocked.

If JSON parsing fails:

```python
print(r.text[:200])
```

If OLED is blank:
- Run i2c.scan()
- Check wiring
- Confirm address (0x3C vs 0x3D)

---

## Exit Ticket

1. What does urequests.get() do?
2. Why does your program pause during the request?
3. What did your Pico send and receive?
