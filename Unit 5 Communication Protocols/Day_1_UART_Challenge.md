<!-- command: render -->

# UART Challenge: Remote Sensor Node

## Background

In many real engineering systems, **sensors run unattended**. They quietly collect data and do their job without anyone watching them.

But engineers still need a way to:

* Check that a sensor is working
* See what it is measuring
* Diagnose problems if something goes wrong

In this challenge, you will build a **remote sensor node** using **two Raspberry Pi Pico 2 W boards** that communicate using **UART**.

One Pico will act as the **sensor node**.
The other Pico will act as a **monitoring device** that you can temporarily connect to check on the sensor.

This is a very common real-world pattern in embedded systems.

---

## Your Task

Working in **pairs**, you will design and build a system where:

* **Pico A (Sensor Node)** measures something in the environment
* **Pico B (Monitor / Display)** receives that data over UART and displays it in a meaningful way

You must:

* Use **UART over GPIO pins** (not USB)
* Decide **how data is formatted and sent**
* Decide **how the data is displayed**
* Make sure both Picos agree on the communication protocol

---

## Roles (Split the Work!)

Each pair should clearly divide responsibilities:

### Sensor Engineer (Pico A)

Responsible for:

* Reading the sensor
* Converting the reading into a useful value
* Sending data over UART in an agreed format

### Systems / Display Engineer (Pico B)

Responsible for:

* Receiving UART messages
* Interpreting the data correctly
* Displaying the information in a useful way

You will need to **communicate with your partner** as much as your Picos communicate with each other.

---

## Sensor Options (Choose One)

Your sensor node may use **one** of the following:

* Potentiometer
* Photoresistor (light sensor)
* Tilt sensor
* Ultrasonic distance sensor
* Thermistor (temperature)

Choose a sensor that your pair feels confident working with.

---

## Display Options (Choose One or More)

Your monitoring Pico can display information using:

* Text output (Serial Monitor)
* Onboard LED (threshold-based)
* External LED(s)
* Buzzer or speaker (sound changes with value)

Think like an engineer:

> What is the *clearest* way to know whether the sensor is behaving normally?

---

## UART Communication Requirements

Your system **must**:

* Use UART over GPIO pins (TX, RX, GND)
* Use the same baud rate on both Picos
* Send data as **readable text**

You must agree on a **message format**.

### Example Formats (You may use or design your own)

```
LIGHT:523
TEMP:24.7
DIST:38
```

Good message formats are:

* Easy to read
* Easy to parse
* Consistent

---

## Minimum Success Criteria

By the checkpoint, your system should:

* Successfully transmit sensor data from Pico A to Pico B
* Display or represent the data in real time
* Work reliably for at least 30 seconds
* Allow you to explain how your protocol works

---

## Stretch Goals (Optional)

If you finish early, consider adding:

* Status messages (e.g. `STATUS:OK`)
* Threshold warnings (`ALERT:HIGH_LIGHT`)
* Adjustable update rate
* A second type of message

---

## Deliverables

By the **first half of class on Monday**, each pair must be ready to show:

1. A working system
2. Your wiring setup
3. Your UART message format
4. A short explanation of:

   * Why UART was a good choice here
   * One problem you encountered and how you solved it

---

## Debugging Checklist (Use This First)

Before asking for help, check:

* TX and RX are crossed correctly
* Both Picos share a common ground
* Baud rates match
* Messages end with `\n`
* Receiver checks `uart.any()` before reading

---

## Reflection Question

Answer briefly:

> Why does it make sense for the sensor Pico to operate on its own most of the time, with a second Pico only connected for monitoring?

---

## Big Idea

> Engineering systems are rarely single devices.
> They are **cooperating parts**, each with a clear role.

This challenge is your first step toward building systems that communicate intentionally.

---

## Sensor Starter Code (Optional)

Use these snippets to get your **sensor node (Pico A)** reading values quickly. You will still need to:

* Choose GPIO pins
* Decide on a message format
* Send the data over UART

### UART send boilerplate (Pico A)

```python
from machine import UART

# UART1 on Pico 2 W (choose pins that work for your wiring)
uart = UART(1, baudrate=9600, tx=4, rx=5)

def send_reading(label: str, value) -> None:
    """Send one line of data like: LABEL:123"""
    uart.write(f"{label}:{value}
")
```

---

### Potentiometer (analog)

Wiring: potentiometer ends to **3V3** and **GND**, middle (wiper) to an **ADC pin** (example: GP26 = ADC0).

```python
from machine import ADC, Pin
import time

pot = ADC(Pin(26))  # GP26 / ADC0

while True:
    raw = pot.read_u16()            # 0 to 65535
    send_reading("POT", raw)
    time.sleep(0.2)
```

---

### Photoresistor (analog)

Typical wiring: photoresistor + fixed resistor as a voltage divider into an **ADC pin**.

```python
from machine import ADC, Pin
import time

light = ADC(Pin(26))  # GP26 / ADC0 (or any ADC pin)

while True:
    raw = light.read_u16()
    send_reading("LIGHT", raw)
    time.sleep(0.2)
```

---

### Tilt sensor (digital)

Many tilt switches act like a simple on/off switch.
Wiring (common): one leg to **GND**, the other to a GPIO input with **pull-up**.

```python
from machine import Pin
import time

tilt = Pin(16, Pin.IN, Pin.PULL_UP)  # change pin as needed

while True:
    # With pull-up: 1 = open, 0 = closed to ground (often when tilted)
    state = 1 - tilt.value()  # make it 1 when "triggered", 0 otherwise
    send_reading("TILT", state)
    time.sleep(0.1)
```

---

### Ultrasonic sensor (HC-SR04 style)

Notes:

* Many HC-SR04 modules are 5V devices; check your specific module and class wiring guidance.
* You will need two GPIO pins: **TRIG** and **ECHO**.

```python
from machine import Pin, time_pulse_us
import time

trig = Pin(14, Pin.OUT)
echo = Pin(15, Pin.IN)

trig.value(0)
time.sleep_ms(50)

while True:
    # Send a 10 microsecond trigger pulse
    trig.value(1)
    time.sleep_us(10)
    trig.value(0)

    # Measure the echo pulse length in microseconds
    duration = time_pulse_us(echo, 1, 30_000)  # timeout ~30ms (~5m)

    if duration > 0:
        # Speed of sound ~343 m/s = 0.0343 cm/us
        # Distance is half the travel (out and back)
        distance_cm = (duration * 0.0343) / 2
        send_reading("DIST_CM", round(distance_cm, 1))
    else:
        send_reading("DIST_CM", "ERR")

    time.sleep(0.2)
```

---

### Thermistor (analog temperature)

This example uses a common 10k thermistor with a 10k fixed resistor in a voltage divider.
You may need to adjust constants for your specific thermistor.

```python
from machine import ADC, Pin
import math
import time

adc = ADC(Pin(26))  # ADC pin used for the divider

# Assumptions for a typical 10k NTC thermistor setup:
R_FIXED = 10_000.0      # fixed resistor value (ohms)
BETA = 3950.0           # beta constant (typical)
T0 = 298.15             # 25 C in Kelvin
R0 = 10_000.0           # thermistor resistance at 25 C

def read_temp_c() -> float:
    raw = adc.read_u16()
    # Convert ADC reading to voltage ratio
    v = raw / 65535.0
    # Avoid division errors at extremes
    v = min(0.9999, max(0.0001, v))

    # If thermistor to 3V3 and fixed resistor to GND, divider node is ADC:
    # R_therm = R_FIXED * (v / (1 - v))
    r_therm = R_FIXED * (v / (1.0 - v))

    # Beta equation: 1/T = 1/T0 + (1/B) * ln(R/R0)
    inv_T = (1.0 / T0) + (1.0 / BETA) * math.log(r_therm / R0)
    T = 1.0 / inv_T

    return T - 273.15

while True:
    temp_c = read_temp_c()
    send_reading("TEMP_C", round(temp_c, 1))
    time.sleep(0.5)
```

---

### Tip: Make your messages consistent

Pick one pattern and stick to it.
Examples:

* `LIGHT:523`
* `TEMP_C:24.7`
* `TILT:1`

A consistent format makes the monitoring Pico much easier to write.
