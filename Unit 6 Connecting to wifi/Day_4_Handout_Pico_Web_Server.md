<!-- command: render -->

# Student Handout: Pico W as a Web Server (Control from Your Browser)

## Purpose

Today you will turn your Pico W / Pico 2 W into a web server.

Instead of asking the internet for information, your Pico will answer requests from a web browser.

By the end of this lesson, you will:

- Connect your Pico to WiFi
- Find its IP address
- Host a webpage from the Pico
- Control the onboard LED from a browser
- Understand how HTTP requests work at a basic level

---

## Big Idea

So far, your Pico has been a client:

Pico -> Internet API -> Response

Today your Pico becomes the server:

Browser -> Pico -> Response

This is how many IoT devices work.

---

## What You Need

- Pico W / Pico 2 W
- USB cable
- Thonny
- Working WiFi credentials
- A laptop or phone connected to the same WiFi network

---

## Part 1: Connect to WiFi

Create a new file called:

pico_server.py

Paste this code and fill in your WiFi credentials.

```python
import network
import time
import socket
from machine import Pin

SSID = "YOUR_WIFI_NAME"
PASSWORD = "YOUR_WIFI_PASSWORD"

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

print("Connecting to WiFi...")
wlan = connect_wifi(SSID, PASSWORD)

if wlan is None:
    print("WiFi connection failed.")
    raise SystemExit

print("Connected!")
print("IP address:", wlan.ifconfig()[0])
```

Run the file.

Write down your Pico’s IP address:

____________________________

---

## Part 2: Create a Simple Web Server

Wire a LED to GP15 (with a resistor).

Add this code below the WiFi section.

```python
led = Pin(15, Pin.OUT)

addr = socket.getaddrinfo("0.0.0.0", 80)[0][-1]
server = socket.socket()
server.bind(addr)
server.listen(1)

print("Server listening on port 80...")

while True:
    client, address = server.accept()
    print("Connection from:", address)

    request = client.recv(1024)
    print("Request:", request)

    if b"/on" in request:
        led.value(1)

    if b"/off" in request:
        led.value(0)

    response = """HTTP/1.1 200 OK

<html>
<head><title>Pico Control</title></head>
<body>
<h1>Pico LED Control</h1>
<p><a href="/on">Turn LED ON</a></p>
<p><a href="/off">Turn LED OFF</a></p>
</body>
</html>
"""

    client.send(response)
    client.close()
```

Save and run the file.

---

## Part 3: Open the Webpage

1. Make sure your computer is on the same WiFi network.
2. Open a browser.
3. Type:

http://YOUR_PICO_IP

Example:

http://192.168.1.25

You should see a simple webpage.

Click the links to turn the LED on and off.

---

## What Just Happened?

When you typed the IP address:

- Your browser sent an HTTP request to the Pico.
- The Pico received the request.
- The Pico looked for "/on" or "/off" inside the request.
- The Pico sent back an HTTP response containing HTML.
- The browser displayed that HTML.

Your Pico is now a web server.

---

## Understanding the Request

When you click:

http://IP/on

The browser sends something like:

GET /on HTTP/1.1

That is why this line works:

```python
if b"/on" in request:
```

---

## Extension 1: Add Status Display

Modify the HTML so it shows whether the LED is currently on or off.

Hint:

```python
status = "ON" if led.value() else "OFF"
```

Then include that inside the HTML.

---

## Extension 2: Add a Second Page

Add another path:

/blink

Make the LED blink 5 times when that path is requested.

---

## Extension 3: Return JSON Instead of HTML

Replace the response with:

```python
response = """HTTP/1.1 200 OK
Content-Type: application/json

{"led": "%s"}
""" % status
```

Then visit:

http://IP

You will see raw JSON.

This is how APIs work.

---

## Troubleshooting

If the browser cannot connect:

- Check that your Pico printed an IP address.
- Confirm your computer is on the same WiFi network.
- Restart the Pico.

If the LED does not respond:

- Check the print statements in Thonny.
- Make sure "/on" or "/off" appears in the request.

If you see "Address already in use":

- Restart the Pico to reset the socket.

---

## Reflection Questions

1. What is the difference between a client and a server?

2. What part of this code listens for connections?

3. What part sends HTML back to the browser?

4. How is this different from using urequests?

---

## Looking Ahead

Today you hosted a webpage.

Next, you can:

- Have one Pico request data from another Pico.
- Build a small multi-device system.
- Compare polling (HTTP) to messaging systems.

You now understand both sides of HTTP communication.
