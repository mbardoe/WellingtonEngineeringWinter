<!-- command: render -->
# UART: A First Look at Device Communication

## What Is UART?

**UART** stands for **Universal Asynchronous Receiver–Transmitter**.

At its core, UART is a way for **two electronic devices to talk to each other by sending characters one at a time over wires**.

Key ideas:

* One wire sends data (**TX**)
* One wire receives data (**RX**)
* Both devices agree on a **speed** (called the *baud rate*)
* There is **no shared clock** (that’s what “asynchronous” means)

> Think of UART like passing notes back and forth at an agreed reading speed.

---

## What UART Is *Not*

* It is **not USB**
* It is **not a network**
* It does **not** support many devices on the same wires

UART is **simple and direct**, which is exactly why it’s useful.

---

## The Three Signals UART Needs

To communicate, UART requires **three connections**:

| Signal | Meaning                   |
| ------ | ------------------------- |
| TX     | Transmit (send data)      |
| RX     | Receive (get data)        |
| GND    | Shared ground (reference) |

**Important:** TX on one device must connect to RX on the other.

---

## Three Common UART Use Cases

### 1. Debugging and Status Messages

Microcontrollers often send messages like:

* Sensor values
* Error messages
* Program state updates

This is the **most common use of UART**.

**Why UART works well here:**

* Simple
* Reliable
* Human-readable text

---

### 2. Communication Between Two Microcontrollers

Two boards can communicate directly:

* Robot brain <-> motor controller
* Main Pico <-> secondary Pico
* Controller <-> custom hardware module

**Why UART works well here:**

* Only two devices involved
* Easy wiring
* No addressing required

---

### 3. Talking to External Modules

Many devices use UART internally:

* GPS modules
* Bluetooth modules
* Radio or WiFi modules
* Serial displays

**Why UART works well here:**

* Widely supported
* Stable and well-documented
* Low hardware overhead

---

## UART on the Raspberry Pi Pico 2 W

The Pico 2 W includes **hardware UART peripherals** built into the chip.
These are *separate from USB*.

In this course, we will typically use **UART1** and choose our own GPIO pins.

---

## Boilerplate: Sending Data Over UART

```python
from machine import UART
import time

# Create UART1 using GPIO4 (TX) and GPIO5 (RX)
uart = UART(1, baudrate=9600, tx=4, rx=5)

count = 0
while True:
    uart.write(f"Hello {count}\n")
    count += 1
    time.sleep(1)
```

What this does:

* Sends a line of text once per second
* Ends messages with `\n` so the receiver knows when a message is complete

---

## Boilerplate: Receiving Data Over UART

```python
from machine import UART
import time

uart = UART(1, baudrate=9600, tx=4, rx=5)

while True:
    if uart.any():                  # Check if data is waiting
        msg = uart.readline()       # Read one line
        if msg:
            print("Received:", msg)
    time.sleep(0.1)
```

Key ideas:

* `uart.any()` checks if data has arrived
* `readline()` reads until a newline character

---

## Two-Way Communication (Conversation)

UART is **not one-way**. Both devices can send and receive.

```python
uart.write("ping\n")
response = uart.readline()
```

There is no “leader” — both sides must cooperate.

---

## Pros and Cons of UART

### Advantages

* Very simple to use
* Minimal wiring (TX, RX, GND)
* Excellent for debugging
* Widely supported across devices

### Limitations

* Only works well for **two devices**
* No built-in device addressing
* Not very fast compared to other protocols
* Not ideal for large amounts of data

---

## When Is UART the Right Choice?

UART is a good choice when:

* You are connecting **exactly two devices**
* You want simplicity and reliability
* You need readable messages or debugging output

UART is *not* a good choice when:

* Many devices need to share the same wires
* High-speed data transfer is required
* Devices must be added or removed dynamically

---

## Looking Ahead

This is the **simplest communication method** you’ll learn.

In future lessons, we’ll ask:

* What if we want **many devices** on the same wires?
* What if we need **much faster communication**?
* What if devices are **far apart**?

Those questions lead to **I2C**, **SPI**, and **WiFi**.

---

## Big Takeaway

> UART is where communication becomes *intentional*.
> Two devices agree on timing, wiring, and meaning — and then cooperate.

This idea will carry through every protocol you learn next.
