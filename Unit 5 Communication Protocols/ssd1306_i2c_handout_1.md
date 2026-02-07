<!-- command: render -->
# Using an SSD1306 OLED Display with I2C

In this activity, you will wire and program a **0.96" SSD1306 OLED display** using the **I2C communication protocol**.  
This will be your first time working with an I2C device.

By the end of this handout, you should be able to:

- Explain what I2C is and why it is useful
- Wire an SSD1306 display correctly
- Send text and simple graphics to the display
- Understand how multiple devices can share the same I2C bus

---

## What is I2C?

**I2C (Inter-Integrated Circuit)** is a communication protocol that allows a microcontroller to talk to many devices using **only two signal wires**.

Those two wires are:

- **SDA** — Serial Data  
- **SCL** — Serial Clock  

All I2C devices:

- share the same SDA and SCL wires
- have a **unique address** so the controller knows which device it is talking to

This is why I2C is very common for displays, sensors, and other peripherals.

---

## SSD1306 Display Overview

The SSD1306 is a small OLED display controlled over I2C.

Typical pins on the display module:

| Display Pin | Purpose |
|------------|---------|
| VCC | Power (3.3 V) |
| GND | Ground |
| SDA | I2C Data |
| SCL | I2C Clock |

---

## Wiring the SSD1306 to the Pico

We will use **I2C bus 0** on the Pico.

### Pico I2C Pins
 
- **GP0** → SDA  
- **GP1** → SCL  

### Connections

| Pico 2W | SSD1306 |
|--------|---------|
| 3V3 | VCC |
| GND | GND |
| GP0 | SDA |
| GP1 | SCL |

Important notes:

- All I2C devices connect to the **same SDA and SCL wires**
- Do **not** use 5 V power for the display
- SDA and SCL are **not interchangeable**

---

## Creating the I2C Object in Code

This code creates an I2C bus on the Pico:

```python
from machine import Pin, I2C

i2c = I2C(0, sda=Pin(0), scl=Pin(1), freq=400000)
```

The Pico is now ready to communicate with any I2C device on those two wires.

---

## Checking That the Display Is Connected

Before drawing anything, we can scan the I2C bus to see what devices are present:

```python
print(i2c.scan())
```

You should see a number like:

- `60` → address `0x3C`
- or `61` → address `0x3D`

That number is the **I2C address** of your display.

---

## Creating the Display Object

Most SSD1306 displays are **128×64 pixels**.

```python
import ssd1306

oled = ssd1306.SSD1306_I2C(128, 64, i2c, addr=0x3C)
```

If your scan returned `0x3D`, change the address accordingly.

---

## Drawing Text on the Display

```python
oled.fill(0)
oled.text("Hello, I2C!", 0, 0)
oled.show()
```

Key ideas:

- `fill(0)` clears the screen
- `text(string, x, y)` draws text
- `show()` sends the buffer to the display

---

## Drawing Rectangles

### Outline Rectangle

```python
oled.rect(10, 20, 100, 20, 1)
oled.show()
```

Arguments:
- `x`, `y` → top-left corner
- `width`, `height`
- `1` means “on”

---

### Filled Rectangle

```python
oled.fill_rect(10, 20, 50, 20, 1)
oled.show()
```

Filled rectangles are especially useful for **bars and indicators**.

---

## Combining Text and Graphics

```python
oled.fill(0)
oled.text("encoder", 0, 0)
oled.rect(0, 54, 128, 10, 1)
oled.fill_rect(0, 54, 64, 10, 1)
oled.show()
```

This draws:

- a title at the top
- a bar across the bottom

This layout will be useful later when you visualize sensor data.

---

## Why I2C Is Powerful

Because I2C uses addresses, **multiple devices can share the same SDA and SCL wires**.

Later, we will:

- connect **two SSD1306 displays** to the same bus
- show that each display responds only to its own address

No extra signal pins are required.

---

## Adding a Second SSD1306 Display on the Same I2C Bus

One of the biggest advantages of I2C is that **multiple devices can share the same two wires**.

In this section, we will connect **a second SSD1306 display** to the *same* SDA and SCL pins and control each display independently using I2C addresses.

---

## Hardware Setup: Two Displays, One Bus

The wiring for the second display is **identical** to the first one.

Both displays connect **in parallel**:

| Pico 2W | Display #1 | Display #2 |
|--------|-----------|-----------|
| 3V3 | VCC | VCC |
| GND | GND | GND |
| GP0 (SDA) | SDA | SDA |
| GP1 (SCL) | SCL | SCL |

Important:

- SDA is shared
- SCL is shared
- Power and ground are shared
- **No extra signal pins are required**

---

## I2C Addresses Matter

Because both displays are on the same bus, they **must have different I2C addresses**.

Most SSD1306 modules support two addresses:

- `0x3C`
- `0x3D`

One display will use the default address, and the other uses the alternate address (usually selected with a solder jumper on the back of the board).

---

## Verifying Both Displays Are Connected

Scan the I2C bus again:

```python
print(i2c.scan())
```

You should now see **two addresses**, for example:

```
[60, 61]
```

These correspond to:
- `0x3C`
- `0x3D`

---

## Creating Two Display Objects

Each display gets its **own object**, even though they share the same I2C bus.

```python
import ssd1306

oled_a = ssd1306.SSD1306_I2C(128, 64, i2c, addr=0x3C)
oled_b = ssd1306.SSD1306_I2C(128, 64, i2c, addr=0x3D)
```

From this point on, you control each display separately by calling methods on the appropriate object.

---

## Sending Different Content to Each Display

```python
oled_a.fill(0)
oled_a.text("Display A", 0, 0)
oled_a.show()

oled_b.fill(0)
oled_b.text("Display B", 0, 0)
oled_b.show()
```

Even though both displays are connected to the same wires:

- each responds only to its own address
- each shows different content

---

## Why This Works

I2C works because:

- all devices listen on the bus
- only the device with the matching address responds
- the controller chooses which device to talk to

This is why I2C is commonly used for:

- displays
- sensors
- real-world hardware systems with many peripherals

---
## Looking Ahead

Soon, you will:
 
- read input from a rotary encoder
- convert that input into a number
- visualize that number as a bar on the display

Everything you practiced here — I2C wiring, text, rectangles, and filled rectangles — will be reused.
