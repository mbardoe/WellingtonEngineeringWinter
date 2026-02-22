<!-- command: render -->

# Challenge: Rotary Encoder + SSD1306 Display

You will work with a partner to wire a **rotary encoder** and use it as an input device. Your first goal is to read the encoder reliably in Python. Your second goal is to display the encoder's value on an **SSD1306 OLED** using **I2C**.

This challenge has three parts:

1. Wire and test the rotary encoder (print values in Thonny).
2. Show the encoder value on the SSD1306 as **text**.
3. Show the encoder value as a **progress bar** across the bottom of the screen.

---

## Materials

- Raspberry Pi Pico / Pico 2W
- Breadboard and jumper wires
- Rotary encoder module (pins labeled **CLK**, **DT**, sometimes **SW**, plus **VCC** and **GND**)
- SSD1306 OLED display (I2C, 128x64, blue/yellow is fine)
- Micro-USB cable
- `ssd1306.py` library on the Pico

---

## How a Rotary Encoder Works

A rotary encoder is different from a potentiometer.

- A **potentiometer** gives an *absolute* position as a voltage (analog).
- A **rotary encoder** gives *relative* motion as pulses (digital).

When you turn the encoder, it produces two digital signals:

- **CLK**: a pulse train as you turn (think of it as “tick-tick-tick”)
- **DT**: a second pulse train that is slightly offset from CLK

The key idea:

- The **order** of the CLK and DT changes tells you the **direction**.
- If you turn one way, DT leads CLK.
- If you turn the other way, CLK leads DT.

Your code will watch CLK for changes. Each time CLK changes, it will check DT to decide whether to count up or count down.

---

## Part A: Wire and Test the Encoder

### Encoder wiring (Pico pins)

Use these pins (match the code):

| Encoder Pin | Pico Pin |
|------------|----------|
| VCC | 3V3 |
| GND | GND |
| CLK | GP16 |
| DT  | GP17 |
| SW (optional) | not used today |

Important notes:

- Use **3V3** (not 5V).
- Connect **GND** from the encoder to **GND** on the Pico.

### Test code (copy/paste exactly)

```python
from machine import Pin
import time

clk = Pin(16, Pin.IN, Pin.PULL_UP)
dt  = Pin(17, Pin.IN, Pin.PULL_UP)

last_clk = clk.value()
position = 0

while True:
    current_clk = clk.value()

    if current_clk != last_clk:
        if dt.value() != current_clk:
            position += 1
        else:
            position -= 1

        print("Position:", position)

    last_clk = current_clk
    time.sleep(0.002)
```

#### Success criteria
- Turning clockwise makes the number change consistently (either up or down).
- Turning counterclockwise changes the number in the opposite direction.
- If the direction seems “backwards,” that is fine for now. You can fix that later by swapping the `+= 1` and `-= 1` lines (or swapping the DT/CLK wires).

---

## Interlude: Why Polling Breaks — and How Interrupts Fix It

Up to now, you have been reading the rotary encoder by **polling**:

- Your code runs in a `while True:` loop
- Each pass through the loop, you check the encoder pins
- If something changed, you update the position

This works *well enough* when your program is simple.

However, once you add an **I2C display**, a new problem appears.

---

### The Core Problem: Timing

Writing to an SSD1306 display over I2C is **slow** compared to checking a GPIO pin.

- Updating the display can take **milliseconds**
- During that time, your program is busy
- If the encoder changes state while you’re busy with I2C, you may **miss transitions**

Missing transitions is bad for rotary encoders because:

- Direction is determined by the **order** of two signals (CLK and DT)
- If you miss part of that sequence, the direction can appear wrong
- This is why the encoder may sometimes count *down no matter which way you turn*

This is not a wiring problem — it is a **timing problem**.

---

## What Is an Interrupt?

An **interrupt** is a way to tell the Pico:

> “Stop what you’re doing immediately when this pin changes, and run this small piece of code.”

Key ideas:

- Your main program keeps running normally
- When a specific event happens (like a pin changing), the Pico:
  1. pauses the main program
  2. runs a short **interrupt handler function**
  3. then resumes where it left off

This means:

- Encoder changes are handled instantly
- I2C display updates can take as long as they need
- You don’t miss encoder steps

---

## When to Use Interrupts

Interrupts are especially useful when:

- An input changes quickly
- You must not miss events
- Your main loop does slow work (I2C, printing, delays, drawing)

A rotary encoder is a perfect example.

---

## Important Rules for Interrupt Handlers

Interrupt handlers must be **short and simple**.

Inside an interrupt handler, you should:
- read pins
- update a variable
- return immediately

Inside an interrupt handler, you should **NOT**:
- print
- write to the display
- use long delays
- do I2C communication

Think of an interrupt handler as:
“Notice the event, record it, and get out.”

---

## Part A': Reading the Encoder Using Interrupts

In this version, the encoder is handled by an interrupt, and the main loop is free to update the display.

### Interrupt-based encoder code

```python
from machine import Pin
import utime

clk = Pin(16, Pin.IN, Pin.PULL_UP)
dt  = Pin(17, Pin.IN, Pin.PULL_UP)

position = 0
last_time = 0   # for debouncing

def on_clk(pin):
    global position, last_time

    now = utime.ticks_us()

    # simple debounce (ignore very fast repeats)
    if utime.ticks_diff(now, last_time) < 800:
        return

    last_time = now

    # determine direction
    if dt.value() != clk.value():
        position += 1
    else:
        position -= 1

# trigger interrupt on rising edge of CLK
clk.irq(trigger=Pin.IRQ_RISING, handler=on_clk)

while True:
    # main loop can do slow work safely
    print("Position:", position)
    utime.sleep_ms(100)
```

## Part B: Show the Encoder Value on the SSD1306 (Text)

Now you will connect the SSD1306 display and show the encoder value as text.

### SSD1306 wiring (I2C0)

Use the same I2C pins as in earlier work:

| Display Pin | Pico Pin |
|------------|----------|
| VCC | 3V3 |
| GND | GND |
| SDA | GP0 |
| SCL | GP1 |

Important notes:
- The display is an **I2C device**. It uses **two wires**: SDA and SCL.
- The display has an **I2C address** (usually `0x3C` or `0x3D`).

### Task B1: Confirm the I2C address

Write a short script that:
1. creates the I2C object
2. prints `i2c.scan()`
3. confirms that the display shows up on the bus

You may use this starting point:

```python
from machine import Pin, I2C

i2c = I2C(0, sda=Pin(0), scl=Pin(1), freq=400000)

# TODO: print the result of scanning the I2C bus
# print(...)
```

### Task B2: Show the encoder value as text

You will combine encoder reading + display writing. Use the encoder logic from Part A, and in the loop, update the display.

Use this structure. Replace the comments with working code.

```python
from machine import Pin, I2C
import time
import ssd1306

# 1) Set up I2C and the SSD1306 display
# i2c = ...
# oled = ...

# 2) Set up encoder pins
# clk = ...
# dt = ...
# last_clk = ...
position = 0

while True:
    # 3) Read CLK and detect changes
    # current_clk = ...
    # if current_clk != last_clk:
    #     decide direction using DT and update position

    # 4) Clear the screen
    # oled.fill(0)

    # 5) Draw text at the top (yellow band)
    # oled.text("encoder", 0, 0)

    # 6) Draw the numeric position below it (or on the right)
    # oled.text(str(position), 0, 16)

    # 7) Update the display
    # oled.show()

    # 8) Update last_clk and pause briefly
    # last_clk = ...
    time.sleep(0.01)
```

#### Success criteria
- The word `encoder` appears at the top of the display.
- The numeric value changes when you turn the knob.

---

## Part C: Show the Encoder Value as a Progress Bar

In this part you will convert the encoder position into a value in a fixed range (for example 0 to 100) and draw a bar across the bottom of the display.

### Progress bar requirements
- The title `encoder` must be on the top region of the display (yellow band).
- The bar must be on the bottom region of the display (blue band).
- The bar should fill from left to right as the value increases.

### Helpful display methods
- `oled.rect(x, y, w, h, 1)` draws an outline rectangle
- `oled.fill_rect(x, y, w, h, 1)` draws a filled rectangle
- `oled.text("...", x, y)` draws text
- `oled.fill(0)` clears the screen
- `oled.show()` updates the physical display

### Suggested layout constants (you can copy these)

```python
W, H = 128, 64
BAR_H = 10
BAR_Y = H - BAR_H
BAR_X = 0
BAR_W = W
```

### Task C1: Clamp the value to a range

Your encoder `position` can increase forever. For a bar, pick a fixed range.

For example, you can maintain a variable `value` that stays between 0 and 100.

Write a small helper function like this (or do it with `if` statements):

```python
def clamp(x, lo, hi):
    # TODO: return x clamped between lo and hi
    pass
```

### Task C2: Draw the bar

Write a function that draws the full screen based on the current value.

Use this structure and replace comments with code:

```python
def draw_screen(val):
    # 1) clear
    # 2) draw title text at top
    # 3) draw numeric value (optional)
    # 4) draw bar outline at the bottom using rect()
    # 5) compute fill width based on val
    # 6) draw filled bar using fill_rect()
    # 7) show()
    pass
```

Hints:

- If `val` is between 0 and 100, then the filled width can be computed by a proportion.
- Keep the outline rectangle visible, and fill inside it.

#### Success criteria

- Turning the encoder changes the bar smoothly.
- The bar fills left-to-right across the bottom of the screen.
- The title stays at the top.

---

## Extension (Optional)

1. Make the encoder behave like a “volume knob”:

   - turning right increases value
   - turning left decreases value
   - value stays between 0 and 100

2. Add a “reset to zero” feature using the encoder button pin **SW**.

3. If you have two SSD1306 displays on the same bus:

   - show the bar on one display
   - show the numeric value on the other display

---

## Turn-In Checklist

- [ ] Encoder wired correctly (VCC, GND, CLK, DT)
- [ ] Encoder test code prints changing values
- [ ] OLED wired correctly (VCC, GND, SDA, SCL)
- [ ] I2C scan shows the OLED address
- [ ] OLED shows `encoder` and the numeric value
- [ ] OLED shows a progress bar on the bottom
