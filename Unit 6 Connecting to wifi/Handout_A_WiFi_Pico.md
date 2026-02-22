<!-- command: render -->

# Student Handout: WiFi on the Pico W / Pico 2 W (Step-by-Step)

## Purpose

Today you will connect your Pico W / Pico 2 W to a WiFi network using MicroPython. The goal is not only to make WiFi work, but to understand the steps of the connection process and how to debug problems when WiFi does not connect.

WiFi on a microcontroller is different from WiFi on a laptop. The Pico is powerful enough to send and receive small text-based data, but not powerful enough to browse the web like a normal computer.

---

## What You Need

- Pico W / Pico 2 W
- USB cable
- Thonny on your computer
- WiFi network name (SSID) and password

---

## Part A: Minimal WiFi Connection Code

1. Open Thonny.
2. Make sure you can run code on your Pico.
3. Create a new file named `wifi_connect.py` on the Pico.

Copy and paste this code. Then replace YOUR_WIFI_NAME and YOUR_WIFI_PASSWORD.

```python
import network
import time

SSID = "YOUR_WIFI_NAME"
PASSWORD = "YOUR_WIFI_PASSWORD"

wlan = network.WLAN(network.STA_IF)
wlan.active(True)
wlan.connect(SSID, PASSWORD)

while not wlan.isconnected():
    print("Connecting...")
    time.sleep(1)

print("Connected!")
print("Network config:", wlan.ifconfig())
```

---

## Part B: What Does ifconfig() Show?

(ip, subnet_mask, gateway, dns)

Write down your values:

- IP address: ____________________________
- Subnet mask: ___________________________
- Gateway: _______________________________
- DNS server: ____________________________

---

## Part C: Measure Connection Time

```python
attempt = 0
start = time.ticks_ms()

while not wlan.isconnected():
    print("Attempt", attempt, "status:", wlan.status())
    attempt += 1
    time.sleep(1)

elapsed_ms = time.ticks_diff(time.ticks_ms(), start)
print("Connected after", elapsed_ms / 1000, "seconds")
```

---

## Part D: wlan.status() Codes

0   STAT_IDLE             WiFi idle or not attempting connection  
1   STAT_CONNECTING       WiFi is trying to connect  
2   STAT_WAITING_IP       Connected but no IP address yet
3   STAT_GOT_IP           Connected and has IP  
-1  STAT_CONNECT_FAIL     Connection failed  
-2  STAT_NO_AP_FOUND      Network not found  
-3  STAT_WRONG_PASSWORD   Wrong password  

---

## Part E: Add a Timeout

```python
MAX_SECONDS = 15
start = time.ticks_ms()

while not wlan.isconnected():
    elapsed = time.ticks_diff(time.ticks_ms(), start) / 1000
    if elapsed > MAX_SECONDS:
        print("Timeout")
        break
    print("Connecting...", wlan.status())
    time.sleep(1)
```

---

## Challenge

Take the code that we have written so far and modify it to do the following:

1. Make a function that takes in a number of attempts, a wifi network name, and a password, and tries to connect to 
that network. The function should return True if it successfully connects within the given number of attempts, and False otherwise.
2. Use this function to try connecting to your WiFi network with a maximum of 10 attempts. Print whether the connection 
was successful or not.
