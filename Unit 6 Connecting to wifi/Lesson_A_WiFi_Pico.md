<!-- command: render -->

# Lesson Plan: Understanding WiFi on the Pico W / Pico 2 W (Extended)

## Lesson Overview

Students will connect a Pico W / Pico 2 W to a local WiFi network using MicroPython. The emphasis is on understanding WiFi as a multi-step, stateful process that takes time and can fail in multiple ways. Students will instrument their code with print statements and timing, test common failure modes, and improve their code with a timeout and basic error handling.

This lesson is designed to come immediately after students watch the two weekend WiFi videos.

Recommended duration: 90 minutes (or two shorter periods)

---

## Learning Goals

By the end of this lesson, students should be able to:

- Explain why a microcontroller cannot browse the web like a laptop
- Describe the WiFi connection process as a sequence of steps (and states)
- Connect a Pico W / Pico 2 W to a WiFi network in MicroPython
- Interpret wlan.isconnected() and wlan.ifconfig()
- Use print statements to observe and debug connection behavior
- Implement a timeout to avoid infinite waiting loops
- Identify likely causes of WiFi connection failure in a classroom setting

---

## Materials

- Raspberry Pi Pico W or Pico 2 W (1 per student or pair)
- USB cable for each Pico
- Computer with Thonny installed
- MicroPython firmware installed on the Pico (Pico W / Pico 2 W build)
- WiFi network credentials (SSID and password) OR a phone hotspot
- Optional: a printed copy of the student handout

---

## Instructor Preparation (Before Class)

1. Decide on the network students should use:

   - Option A: School WiFi (only if it allows IoT devices; some do not)
   - Option B: A dedicated classroom hotspot (recommended)
   - Option C: Student phone hotspots (works but adds variability)

2. Create a plan for distributing SSID and password:

   - Put on board
   - Provide on paper
   - Provide via LMS

3. Have a backup plan ready:

   - One spare hotspot
   - One spare Pico
   - A known-good USB cable

---

## Lesson Timeline

### Part 1: Opening and Concept Review (10-15 minutes)

Prompt students with quick questions:

- What kind of data does the Pico send/receive over WiFi (from the video)?
- Why can it not stream video or browse the web?
- What does it mean to be "connected" to WiFi?

On the board, build a shared state model:

- WiFi hardware off
- WiFi hardware on
- Trying to connect (authentication + association)
- Connected (has IP address)
- Failed / timed out

Key idea:
WiFi is not a single action; it is a process.

---

### Part 2: Guided Coding - Minimal Connection Script (15 minutes)

Project and type the script slowly. Students follow along.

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

Instructor notes:

- Explain STA_IF as "station mode" (joins an existing network).
- Explain active(True) as turning the WiFi hardware on.
- Explain why we must wait in a loop (WiFi takes time).
- Emphasize: print output is our window into what the Pico is doing.

Checkpoint:
Every group should see "Connected!" and an ifconfig tuple.

---

### Part 3: Instrumentation - Add Timing and Status (15-20 minutes)

Goal: make the connection process measurable and observable.

Have students modify the loop to count seconds and print status.

```python
attempt = 0
start = time.ticks_ms()

while not wlan.isconnected():
    print("Attempt", attempt, "status:", wlan.status())
    attempt += 1
    time.sleep(1)

elapsed_ms = time.ticks_diff(time.ticks_ms(), start)
print("Connected after", elapsed_ms / 1000, "seconds")
print("Network config:", wlan.ifconfig())
```

Discussion prompts:

- How long did your connection take?
- Did different groups get different times?
- What might cause variation? (signal strength, congestion, authentication)

Optional mini-task:
Have students record three connection times and compute a rough average.

---

### Part 4: Debugging by Design - Add Clear Print Markers (10 minutes)

Students add prints before/after each major step to create a "trace".

```python
print("Creating WLAN object")
wlan = network.WLAN(network.STA_IF)

print("Turning WiFi hardware on")
wlan.active(True)

print("Starting connection")
wlan.connect(SSID, PASSWORD)
```

Discussion:

- Where could failure happen?
- Which print statement would be the last one you see?

---

### Part 5: Learning Through Failure (20 minutes)

Students deliberately break the system and observe behavior.

Failure tests (do one at a time):
1. Wrong password (one character wrong)
2. Wrong SSID (misspell network name)
3. Turn off hotspot while connecting
4. Start program with hotspot off, then turn it on

Student questions:

- What does the output look like?
- Where does it get stuck?
- What does wlan.status() do during failure?

Instructor move:
Normalize failures as data: "We are learning how systems fail."

---

### Part 6: Make It Robust - Add a Timeout (10-15 minutes)

Explain why infinite loops are dangerous in real devices.

Introduce a timeout pattern:

```python
MAX_SECONDS = 15
start = time.ticks_ms()

while not wlan.isconnected():
    elapsed = time.ticks_diff(time.ticks_ms(), start) / 1000
    if elapsed > MAX_SECONDS:
        print("Timeout: could not connect")
        break
    print("Connecting... elapsed =", elapsed)
    time.sleep(1)

if wlan.isconnected():
    print("Connected!")
    print("Network config:", wlan.ifconfig())
else:
    print("Not connected. Check SSID/password and network availability.")
```

Checkpoint:

Students should be able to explain what the timeout does and why it matters.

---

### Part 7: Exit Ticket / Reflection (5-10 minutes)

Students answer on paper or LMS:

1. In your own words, what does wlan.ifconfig()[0] represent?
2. Why do we need a while loop when connecting to WiFi?
3. Name one failure mode and how you detected it.

---

## Differentiation

Support:

- Provide a template script with blanks for SSID and PASSWORD.
- Pair students strategically (one careful typist, one debugger).
- Encourage students to add fewer changes at a time.

Challenge:

- Add a function connect_wifi() that returns wlan or None.
- Add a reconnect attempt after timeout.
- Print different messages depending on wlan.status() value (if available).

---

## Looking Ahead (Bridge to MQTT)

Preview:

- Direct device-to-device connections require IP addresses and coordination.
- MQTT uses a broker and topics so devices do not need to know about each other.
- Next lesson: publish/subscribe messaging.
