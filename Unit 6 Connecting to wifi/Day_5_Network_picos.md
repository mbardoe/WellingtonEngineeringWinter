<!-- command: render -->

# Final Lesson: Build a Networked Device

## Purpose

In this final lesson, you will build a complete networked device using your Pico W / Pico 2 W.

Your device must:

- Connect to WiFi
- Host a webpage that allows control from a browser
- Provide a JSON API endpoint
- Display its state locally (LED and/or OLED)
- Maintain internal state

This lesson brings together everything we have learned:
WiFi, HTTP, client/server communication, JSON, hardware control, and state management.

---

## Big Idea

Your Pico is now a networked device.

It is:

- A server (it responds to HTTP requests)
- A device (it controls hardware)
- An API (it exposes data in JSON format)
- A system (it maintains state)

---

## Requirements Checklist

Your device must include the following:

1. A main webpage served at:
   /

2. At least two control routes, for example:
   /on
   /off
   /auto
   /blink

3. A JSON endpoint at:
   /status

   Example JSON:
   {"led": "ON", "mode": "manual"}

4. A local display of state
   - LED indicates on/off
   - OLED displays current status

---

## Starter Template

Use this as a base and modify it.

```python
import network
import time
import socket
from machine import Pin, I2C
import ssd1306

SSID = "YOUR_WIFI_NAME"
PASSWORD = "YOUR_WIFI_PASSWORD"

def connect_wifi(ssid, password, max_seconds=20):
    wlan = network.WLAN(network.STA_IF)
    wlan.active(True)
    if not wlan.isconnected():
        wlan.connect(ssid, password)

    start = time.ticks_ms()
    while not wlan.isconnected():
        if time.ticks_diff(time.ticks_ms(), start) / 1000 > max_seconds:
            return None
        time.sleep(1)

    return wlan

wlan = connect_wifi(SSID, PASSWORD)
if wlan is None:
    raise SystemExit("WiFi failed")

ip = wlan.ifconfig()[0]
print("Device IP:", ip)

led = Pin("LED", Pin.OUT)

i2c = I2C(0, sda=Pin(0), scl=Pin(1), freq=400000)
oled = ssd1306.SSD1306_I2C(128, 64, i2c, addr=0x3C)

mode = "manual"

def update_display():
    oled.fill(0)
    state = "ON" if led.value() else "OFF"
    oled.text("LED: " + state, 0, 0)
    oled.text("Mode: " + mode, 0, 10)
    oled.show()

update_display()

addr = socket.getaddrinfo("0.0.0.0", 80)[0][-1]
server = socket.socket()
server.bind(addr)
server.listen(1)

print("Server running at http://%s/" % ip)

while True:
    client, address = server.accept()
    request = client.recv(1024)

    if b"GET /on" in request:
        led.value(1)
        mode = "manual"

    elif b"GET /off" in request:
        led.value(0)
        mode = "manual"

    elif b"GET /auto" in request:
        mode = "auto"

    if mode == "auto":
        led.toggle()

    update_display()

    state = "ON" if led.value() else "OFF"

    if b"GET /status" in request:
        body = '{"led": "%s", "mode": "%s"}' % (state, mode)
        response = (
            "HTTP/1.1 200 OK\r\n"
            "Content-Type: application/json\r\n"
            "Connection: close\r\n"
            "\r\n"
            + body
        )
    else:
        body = """<html>
<head><title>Pico Device</title></head>
<body>
<h1>Pico Networked Device</h1>
<p>LED is: %s</p>
<p>Mode is: %s</p>
<p><a href="/on">Turn ON</a></p>
<p><a href="/off">Turn OFF</a></p>
<p><a href="/auto">Auto Toggle</a></p>
<p><a href="/status">View JSON Status</a></p>
</body>
</html>""" % (state, mode)

        response = (
            "HTTP/1.1 200 OK\r\n"
            "Content-Type: text/html\r\n"
            "Connection: close\r\n"
            "\r\n"
            + body
        )

    client.send(response.encode())
    client.close()
```

---

## Extensions

Choose one or more:

1. Add a counter that increments each time the LED changes.
2. Add a route called /blink that blinks 5 times.
3. Add a second OLED screen that rotates every 2 seconds.
4. Add a 404 response for unknown routes.
5. Improve the HTML layout.

---

## Peer Testing

Before the end of class:

1. Share your IP address with another group.
2. Visit each other's devices.
3. Test each other's JSON endpoint at:
   http://IP/status

---

## Reflection Questions

1. What makes this a server?
2. What makes this an API?
3. How is this different from using urequests?
4. What would happen if 100 people tried to connect at once?
5. Why might larger systems use a broker system instead of simple HTTP?

---

## Closing Thought

All internet systems are structured conversations.

Today, your Pico both asked questions and answered them.
You built a complete networked device.
