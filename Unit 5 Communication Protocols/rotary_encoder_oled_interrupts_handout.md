<!-- command: render -->

# Rotary Encoder + SSD1306 OLED (I2C) Lab Handout
## Wiring, Interrupts, and Bit Math Explained

In this lab you will:

1. Wire a **rotary encoder** (CLK/DT) to a Raspberry Pi Pico / Pico 2W.
2. Wire an **SSD1306 OLED display** using the **I2C** bus (SDA/SCL).
3. Run a program that uses **interrupts** and a **lookup table** to track encoder motion reliably, even when turning fast.
4. Display the encoder value as a **progress bar** on the OLED.

This handout assumes you have used Python, but you have **not** learned interrupts or bit operations yet. We will explain both carefully.

---

## Materials

- Raspberry Pi Pico / Pico 2W
- Breadboard and jumper wires
- Rotary encoder module (pins: VCC, GND, CLK, DT, optional SW)
- SSD1306 OLED display (I2C, 128x64)
- Micro-USB cable
- `ssd1306.py` library copied onto the Pico


---

## Part A: Wiring

### A1. Wire the SSD1306 OLED (I2C)

I2C uses **two shared signal wires**:

- **SDA** = data
- **SCL** = clock

We will use **I2C bus 0** on the Pico:

- **GP0** = SDA
- **GP1** = SCL

Connect:

| OLED Pin | Pico Pin |
|---------|----------|
| VCC | 3V3 |
| GND | GND |
| SDA | GP0 |
| SCL | GP1 |

Important notes:

- Use **3V3**, not 5V.
- SDA goes to SDA, SCL goes to SCL (do not swap them).
- I2C allows multiple devices on the same SDA/SCL wires if they have different addresses.

### A2. Wire the Rotary Encoder

Connect:

| Encoder Pin | Pico Pin |
|------------|----------|
| VCC | 3V3 |
| GND | GND |
| CLK | GP16 |
| DT  | GP17 |
| SW (button) | not used in this lab |

Important notes:

- Use **3V3**, not 5V.
- You must connect encoder **GND** to Pico **GND**.
- CLK and DT are digital signals. The encoder produces patterns of 0/1 changes as you turn.

---

## Part B: The Goal of the Program

The encoder gives two signals (CLK and DT). When you turn the knob, those signals change in a particular order:

- One direction produces a repeating sequence of states (CLK,DT)
- The opposite direction produces the same states in reverse order

The program will:

1. Convert (CLK,DT) into a small number called a **state** (0, 1, 2, or 3).
2. Compare **old state** and **new state** to decide whether to count up or down.
3. Use **interrupts** so we do not miss turns when the knob is turned quickly.
4. Draw the current value (0–100) as a progress bar on the OLED.

---

## Part C: The Full Program (Read It With the Notes Below)

Copy this program into Thonny and run it after wiring.

```python
from machine import Pin, I2C
import utime
import ssd1306
from array import array

# ----------------------------
# OLED (I2C0 on GP0/GP1)
# ----------------------------
i2c = I2C(0, sda=Pin(0), scl=Pin(1), freq=200000)
oled = ssd1306.SSD1306_I2C(128, 64, i2c, addr=0x3C)

# ----------------------------
# Encoder pins
# ----------------------------
clk = Pin(16, Pin.IN, Pin.PULL_UP)
dt  = Pin(17, Pin.IN, Pin.PULL_UP)

REVERSE = True

# ----------------------------
# Preallocated shared state
# ----------------------------
position = array('i', [0])
delta    = array('i', [0])

# last 2-bit state: (CLK<<1 | DT)
last_state = array('b', [0])

# Optional small debounce (keep small; table handles a lot)
last_irq_us = array('I', [0])
DEBOUNCE_US = 0  # small; too large will miss fast turns

# Quadrature transition table:
# index = (old_state << 2) | new_state
# returns: +1, -1, or 0 for invalid/bounce
# Here we use state = (CLK<<1) | DT
TRANS = (
     0, -1, +1,  0,
    +1,  0,  0, -1,
    -1,  0,  0, +1,
     0, +1, -1,  0
)

def read_state():
    return (clk.value() << 1) | dt.value()

# Initialize last_state before enabling IRQs
last_state[0] = read_state()

def on_change(pin):
    now = utime.ticks_us()
    if utime.ticks_diff(now, last_irq_us[0]) < DEBOUNCE_US:
        return
    last_irq_us[0] = now

    old = last_state[0]
    new = read_state()
    last_state[0] = new

    step = TRANS[(old << 2) | new]
    if step:
        if REVERSE:
            step = -step
        delta[0] += step

# Trigger on BOTH pins, BOTH edges (captures fast turns)
clk.irq(trigger=Pin.IRQ_RISING | Pin.IRQ_FALLING, handler=on_change)
dt.irq(trigger=Pin.IRQ_RISING | Pin.IRQ_FALLING, handler=on_change)

# ----------------------------
# UI helpers
# ----------------------------
W, H = 128, 64
BAR_H = 30
BAR_Y = H - BAR_H
BAR_W = W

def clamp(x, lo, hi):
    if x < lo: return lo
    if x > hi: return hi
    return x

def draw_screen(val):
    oled.fill(0)
    oled.text("encoder", 0, 0)
    oled.text(str(val), 90, 0)
    oled.rect(0, BAR_Y, BAR_W, BAR_H, 1)

    fill_w = int((val / 100) * (BAR_W - 2))
    if fill_w > 0:
        oled.fill_rect(1, BAR_Y + 1, fill_w, BAR_H - 2, 1)

    oled.show()

# Initial draw
draw_screen(0)
last_draw = -1

while True:
    d = delta[0]
    if d:
        delta[0] = 0
        position[0] += d

    val = clamp(position[0], 0, 100)
    if val != last_draw:
        draw_screen(val)
        last_draw = val

    utime.sleep(0.02)
```

---

## Part D: Step-by-Step Explanation of the Code

### D1. I2C and the OLED object

```python
i2c = I2C(0, sda=Pin(0), scl=Pin(1), freq=200000)
oled = ssd1306.SSD1306_I2C(128, 64, i2c, addr=0x3C)
```

- `I2C(0, ...)` creates an I2C bus on the Pico using GP0 (SDA) and GP1 (SCL).
- `freq=200000` sets the bus speed (200 kHz). This is a safe speed for many breadboard setups.
- `SSD1306_I2C(128, 64, i2c, addr=0x3C)` creates the display object.
- `addr=0x3C` is the I2C address of the display (many displays use 0x3C; some use 0x3D).

If your display is blank, a common check is to run `i2c.scan()` to see the address.

---

### D2. Reading the encoder pins

```python
clk = Pin(16, Pin.IN, Pin.PULL_UP)
dt  = Pin(17, Pin.IN, Pin.PULL_UP)
```

- The encoder pins are digital inputs.
- `PULL_UP` means the Pico internally pulls the signal up to 3.3 V when the encoder switch is open.
- The encoder connects the pin to ground when the switch closes, creating a 0.

---

## Part E: Bit Math (Carefully Explained)

The encoder has two signals (CLK and DT). We want to combine them into one number 0–3.

### E1. What does `<<` mean? (bit shift)

`x << 1` means “shift the binary bits of x left by 1 place.”

For our use:

- CLK is 0 or 1
- shifting left by 1 turns it into 0 or 2

Examples:

- if `clk = 0`, then `0 << 1 = 0`
- if `clk = 1`, then `1 << 1 = 2`

### E2. What does `|` mean? (bitwise OR)

`a | b` combines bits. For 0/1 values, it behaves like:
- `0 | 0 = 0`
- `0 | 1 = 1`
- `1 | 0 = 1`
- `1 | 1 = 1`

### E3. Building a 2-bit state

```python
state = (clk.value() << 1) | dt.value()
```

This treats CLK as the “2's place” and DT as the “1's place”.

| CLK | DT | (CLK<<1) | state |
|----:|---:|---------:|------:|
| 0 | 0 | 0 | 0 |
| 0 | 1 | 0 | 1 |
| 1 | 0 | 2 | 2 |
| 1 | 1 | 2 | 3 |

---

## Part F: Interrupts (Carefully Explained)

### F1. What is an interrupt?

Normally, your code runs line-by-line in a loop. An interrupt is a way to say:

“When this pin changes, call this function immediately.”

This helps us catch fast changes without constantly polling in a tight loop.

### F2. Why we use interrupts for encoders

If you turn the encoder fast, the signals can change faster than a slow loop might detect.

Using interrupts means we respond quickly when a change happens.

### F3. The interrupt handler

```python
def on_change(pin):
    ...
```

This function runs automatically when CLK or DT changes.

Important rule for MicroPython:

- Do very little work inside the interrupt handler.
- Avoid printing and avoid I2C display updates inside the handler.

---

## Part G: Old State, New State, and the Lookup Table

### G1. Why we store the old state

A single state does not tell direction. Direction comes from the change:

- `old_state -> new_state`

### G2. The transition index

We have:

- old_state is 0–3
- new_state is 0–3

There are 16 possible transitions.

We encode the pair into one number 0–15:

```python
index = (old_state << 2) | new_state
```

### G3. The transition table

```python
step = TRANS[index]
```

- `step` is one of `+1`, `-1`, or `0`.
- `0` means “ignore” (invalid transition or bounce).
- This helps the encoder still work when turned quickly.

### G4. Why `REVERSE` exists

Different encoder modules and wiring choices can flip direction.

```python
if REVERSE:
    step = -step
```

If your bar fills when turning the “wrong way,” flip `REVERSE`.

---

## Part H: Why we use `array(...)`

In MicroPython, interrupt code should avoid creating lots of new Python objects. Objects are collection of memory addresses
and values that are thought of as a unit. Objects generally expand in memory as they are used, and then they need to moved
to memory addresses that have more room. We want to use the `array` object, because they are built with the proper sized 
memory from the beginning, and don't need to be cleared and rewritten in memory over and over again.


We use:

```python
position = array('i', [0])
delta    = array('i', [0])
```

Important idea:

- The interrupt handler updates `delta[0]`.
- The main loop consumes `delta[0]` and updates `position[0]`.

This keeps the interrupt safe and the display stable.

---

## Part I: The Main Loop and the OLED Drawing

### I1. Why we do display updates in the main loop

The OLED uses I2C communication, which is much slower than pin changes.
We do not want to do I2C work inside an interrupt.

So the interrupt only updates `delta[0]`.

### I2. The progress bar math

```python
fill_w = int((val / 100) * (BAR_W - 2))
```

If `val` is 0–100, then:

- `val/100` is a fraction from 0.00 to 1.00
- multiplying by the screen width gives a pixel width

That is how a number becomes a bar.

---

## Part J: Troubleshooting

1. OLED is blank

   - Check VCC is 3V3, not 5V.
   - Check SDA/SCL are not swapped.
   - Check the I2C address (0x3C vs 0x3D) with `i2c.scan()`.

2. Encoder does not change

   - Check GND connection to Pico.
   - Check CLK and DT are on GP16 and GP17.
   - Turn slowly and listen/feel detents (clicks).

3. Direction is backwards

   - Change `REVERSE = True` to `False` (or vice versa).

4. Jumpiness

   - Try a small debounce, for example `DEBOUNCE_US = 200` or `500`.
   - Do not set it too large or fast turns may not register.

---

## Checkoff

- [ ] OLED wired and displays text
- [ ] Encoder wired and changes the value
- [ ] Bar fills smoothly from 0 to 100
- [ ] You can explain what `state = (CLK<<1) | DT` does
- [ ] You can explain what an interrupt is in one sentence
