<!-- command: render -->

# Introduction to SPI and Level Shifting

## MAX7219 8x8 LED Matrix with SN74AHCT125N

In this lab you will build a circuit that uses **SPI (Serial Peripheral Interface)** to control an 8x8 LED matrix driven by a **MAX7219** chip. Because the Raspberry Pi Pico uses **3.3 V logic** and the MAX7219 expects **5 V logic**, you will also use a **SN74AHCT125N level shifter**.

This activity introduces two important engineering ideas:

* How SPI communication works (clocked serial data)
* Why and how we shift voltage levels between devices

---

## Learning Goals

By the end of this activity, you should be able to:

* Explain the purpose of the SPI signals **MOSI**, **SCK**, and **CS**
* Describe why a level shifter is needed in this circuit
* Wire a MAX7219 module safely to a Raspberry Pi Pico
* Install and use a MicroPython driver from GitHub

---

## Parts List

* Raspberry Pi Pico / Pico W / Pico 2W
* MAX7219 8x8 LED matrix module
* SN74AHCT125N (DIP-14)
* Breadboard
* Jumper wires
* 0.1 uF ceramic capacitor (recommended)

---

## Background

### What is SPI?

SPI is a communication protocol where:

* Data is sent **one bit at a time**
* A **clock signal** controls when bits are read
* A **chip select (CS)** line chooses which device is active

For this project:

* The Pico is the **controller**
* The MAX7219 is the **peripheral**
* Data only flows **from the Pico to the MAX7219**

### Why Level Shifting?

* The Pico outputs **3.3 V** for logic HIGH
* The MAX7219 expects close to **5 V** for logic HIGH
* The SN74AHCT125N converts 3.3 V signals into clean 5 V signals

---

## Step 1: Power and Ground

**All devices must share a common ground.**

* Pico **GND** → breadboard ground rail
* MAX7219 **GND** → same ground rail
* SN74AHCT125N **pin 7 (GND)** → same ground rail

Power:

* Pico **VBUS (5 V)** → MAX7219 **VCC**
* Pico **VBUS (5 V)** → SN74AHCT125N **pin 14 (VCC)**

Optional but recommended:

* Place a **0.1 uF capacitor** between pins **14 (VCC)** and **7 (GND)** on the SN74AHCT125N

## Why Do We Add a Capacitor?

You may notice a small **0.1 µF (100 nF) capacitor** placed between **VCC (5 V)** and **GND** near the **SN74AHCT125N**. This capacitor is not decorative — it plays an important role in making the circuit reliable.

### What problem does it solve?

When SPI is running, the digital signals change **very quickly**.  
Every time a signal switches from LOW to HIGH, the chip briefly draws **extra current**.

Because wires and breadboards are not perfect:
- Voltage can momentarily **dip**
- Electrical **noise** can appear
- Logic signals can become unreliable

These effects happen too fast to see, but they can cause:
- Flickering displays
- Missed bits
- Unpredictable behavior

---

### What the capacitor does

The capacitor acts like a **tiny local battery**:

- It stores a small amount of charge
- When the chip suddenly needs extra current, the capacitor supplies it
- This helps keep the voltage **stable** at the chip

In simple terms:

> The capacitor smooths out fast voltage changes so digital signals stay clean.

---

### Why place it close to the chip?

The capacitor only works well if it is **physically close** to the chip’s power pins.

That’s why we place it:
- Between **pin 14 (VCC)** and **pin 7 (GND)**
- As close as possible to the SN74AHCT125N

Long wires reduce its effectiveness.

---

### Key idea to remember

> Digital circuits may look “on/off,” but the electricity underneath is still analog.

The capacitor helps bridge that gap.

---

### Engineer’s rule of thumb

> Every digital IC should have a small decoupling capacitor between power and ground.

You will see this same idea repeated in almost every real electronic device.

---

## Step 2: Pico SPI Pins (Example)

We will use SPI0 on the Pico:

| Signal | Pico GPIO | Purpose         |
| ------ | --------- | --------------- |
| MOSI   | GP19      | Data to MAX7219 |
| SCK    | GP18      | Clock           |
| CS     | GP17      | Chip Select     |

---

## Step 3: SN74AHCT125N Wiring

Orient the chip with the **notch at the top**.

### Enable Pins (must be LOW)

Tie these pins to **GND**:

* Pin 1  (/OE1)
* Pin 4  (/OE2)
* Pin 10 (/OE3)
* Pin 13 (/OE4)

### Signal Connections (A → Y)

| SPI Signal | Pico → Level Shifter | Level Shifter → MAX7219 |
| ---------- | -------------------- | ----------------------- |
| MOSI       | GP19 → Pin 2 (1A)    | Pin 3 (1Y) → DIN        |
| SCK        | GP18 → Pin 5 (2A)    | Pin 6 (2Y) → CLK        |
| CS         | GP17 → Pin 9 (3A)    | Pin 8 (3Y) → CS / LOAD  |

(The fourth channel is unused.)

---

## Step 4: MAX7219 Module Pins

Typical MAX7219 labels:

* **VCC** → 5 V
* **GND** → GND
* **DIN** → from level shifter
* **CLK** → from level shifter
* **CS / LOAD** → from level shifter

---

## Step 5: Installing the MAX7219 MicroPython Library

We will use a MicroPython driver from GitHub.

1. Download the file **max7219.py** from:
   [https://github.com/mcauser/micropython-max7219](https://github.com/mcauser/micropython-max7219)
2. Open **Thonny**
3. Connect to your Pico
4. Open the **Files** sidebar
5. Copy **max7219.py** to the Pico (same folder as `main.py`)

Once copied, you can import it like any other module.

---

## Step 6: Test Code

Create or edit `main.py` and paste the following:

```python
from machine import Pin, SPI
import time
import max7219

spi = SPI(0,
          baudrate=1_000_000,
          polarity=0,
          phase=0,
          sck=Pin(18),
          mosi=Pin(19))

cs = Pin(17, Pin.OUT)

display = max7219.Matrix8x8(spi, cs, 1)

display.fill(0)
display.text("HI", 0, 0, 1)
display.show()

while True:
    for x in range(8):
        display.fill(0)
        display.pixel(x, 0, 1)
        display.show()
        time.sleep(0.1)
```

---

## Troubleshooting

* **Nothing lights up**: check that all grounds are connected
* **Random flicker**: wires may be too long or loose
* **No response**: verify /OE pins are tied to GND
* **Import error**: confirm `max7219.py` is on the Pico

---

## Reflection Questions

1. Why does SPI need a clock signal?
2. What problem does the level shifter solve?
3. How would this circuit change if we added a second MAX7219 module?

---

## Extension

* Daisy-chain a second matrix using DOUT → DIN
* Create a scrolling message
* Display sensor data as a bar graph
