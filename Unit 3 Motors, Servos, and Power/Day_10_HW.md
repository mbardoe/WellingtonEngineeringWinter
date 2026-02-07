<!-- command: render -->

# Day 10 Homework: Servo Control Using a Potentiometer

## Goal

Write a script that:
1. Reads a value from a potentiometer  
2. Converts that value to an angle between 0 and 180  
3. Sends the angle to a servo  

---

## Why We Use `map_range`

Potentiometer readings from the ADC range from:
- 0 (minimum resistance)
- 65535 (maximum resistance)

But servo angles are between:
- 0 degrees  and 180 degrees

To translate values between these ranges, we use:

```python
def map_range(x, in_min, in_max, out_min, out_max):
    return (x - in_min) * (out_max - out_min) // (in_max - in_min) + out_min
```

This rescales the number so the servo receives a correct angle.

---

## Wiring for Homework

Potentiometer:
- Left pin → 3.3V  
- Right pin → GND  
- Middle wiper pin → GP26 (ADC0)  

Servo:
- GND → Pico GND  
- Power → VBUS  
- Signal → GP15  

---

## Starter Code

```python
from machine import __________
from servo import __________
import time

# Potentiometer on GP26 (ADC0)
pot = ___________

# Servo on GP15
my_servo = ____________

def map_range(x, in_min, in_max, out_min, out_max):
    return (x - in_min) * (out_max - out_min) // (in_max - in_min) + out_min

while True:
    reading = _________________    # 0 to 65535
    angle = map_range(reading, 0, 65535, 0, 180)
    ________________
    time.sleep(0.02)
```

## Deliverable

Submit:
- Your `.py` file  
- A short explanation (3–4 sentences) of how you used `map_range` to convert input into servo angle  

