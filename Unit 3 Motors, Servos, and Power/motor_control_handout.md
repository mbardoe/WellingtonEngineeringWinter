<!-- command: render -->

# Controlling a DC Motor with a Raspberry Pi Pico and L293D

## Overview

In this activity, you will connect a **single DC motor** to a **Raspberry Pi Pico** using an **L293D H-bridge driver IC**.  
You will control the motor's speed using **PWM (Pulse Width Modulation)** and a **potentiometer**.

A major goal of this activity is to **separate the motor power** from the Pico's power.  
This keeps your Pico safe while providing the correct voltage to the motor.

---

# How to Identify Pins on the L293D

Integrated circuits almost never label their pins directly, so you must learn how to identify them.

### Step 1: Find the Half-Circle Notch

Look at the top of the L293D.  
You will see a small **half-circle notch** (or "U-shaped cut") on one end of the chip.

### Step 2: Hold the Chip so the Notch Faces Up

Place the chip so that:

- The **half-circle notch is at the top**,  
- The text on the chip is facing toward you.

### Step 3: Count Pins Counterclockwise

With the notch at the top:

- **Pin 1 is the top-left pin.**
- Count **down the left side** to Pin 8.
- Bottom-left pin is **Pin 8**.
- Move to bottom-right for **Pin 9**.
- Count **up the right side** to **Pin 16**.

```
        Notch
       _________
      |         |
 Pin1 | o     o | Pin16
 Pin2 | o     o | Pin15
 Pin3 | o     o | Pin14
 Pin4 | o     o | Pin13
 Pin5 | o     o | Pin12
 Pin6 | o     o | Pin11
 Pin7 | o     o | Pin10
 Pin8 | o____ o | Pin9
```

---

# Required Parts

- Raspberry Pi Pico  
- Breadboard and jumper wires  
- L293D motor driver IC  
- DC motor  
- Potentiometer (10 k ohm recommended)  
- External 6–7 V battery pack  
- USB cable  

---

# Safety with the Separate Battery Pack

1. **Never connect the battery positive to the Pico.**  
2. **Always share ground** between the battery and Pico.  
3. **Double-check polarity** before connecting.  
4. **Keep the motor supply rail separate** from the Pico 3.3 V and 5 V rails.

---

# L293D Pins Used for One Motor

| Pin | Name | Purpose |
|-----|------|---------|
| 1 | EN1 | Enable motor driver |
| 2 | IN1 | Motor input A |
| 3 | OUT1 | Output A to motor |
| 4,5 | GND | Ground |
| 6 | OUT2 | Output B to motor |
| 7 | IN2 | Motor input B |
| 8 | Vcc2 | Motor battery supply |
| 16 | Vcc1 | Logic 5 V from Pico |

---

# Wiring Instructions

## 1. Power and Ground

- Pico GND → breadboard ground  
- Battery negative → same ground  
- Pico 5 V → Pin 16 (Vcc1)

## 2. Motor Power (Separate Supply)

- Battery positive → motor rail  
- Motor rail → Pin 8 (Vcc2)

## 3. Motor Connections

- Motor → Pins 3 and 6

## 4. Control Pins (Example)

- EN1 → GPIO 13  
- IN1 → GPIO 15  
- IN2 → GPIO 16  

---

# Understanding and Wiring the Potentiometer

A potentiometer is a **variable resistor** used to create a voltage divider.  
The Pico reads this divided voltage to determine motor speed.

## How the Potentiometer Works

A potentiometer has **three pins**:

1. One outside pin → **3.3 V**  
2. Other outside pin → **GND**  
3. Middle pin (wiper) → voltage between **0 and 3.3 V**

Turning the knob moves the wiper between the two ends, giving an ADC reading between **0 and 65535**.

---

## Wiring the Potentiometer Correctly

### Connections:

- Left pin → **3.3 V**  
- Right pin → **GND**  
- Middle pin → **GP26 (ADC0)**  

Text diagram:

```
3.3V ----[ Pot ]---- GND
           |
         Wiper
           |
         GP26
```

If the knob works backwards, swap the two outer wires.

![Wiring Diagram](img/DC%20Motor_bb.png)

---

## Diagnosing Wiring Problems

### Motor always runs full speed  
- Wiper may be wired to 3.3 V.

### Reading always zero  
- Wiper may be wired to ground or not connected.

### Motor speed jumps around  
- Loose wire or bad breadboard connection.

### Knob works backwards  
- Swap the outer pins.

---

## Testing the Potentiometer

Use:

```python
while True:
    print(pot.read_u16())
    time.sleep(0.1)
```

Turning the knob should give:

- ~0 (full left)  
- ~32768 (middle)  
- ~65535 (full right)

---

# Example Program: PWM Motor Control with a Potentiometer

```python
from machine import Pin, PWM, ADC
import time

enable = Pin(13, Pin.OUT)
in1 = Pin(15, Pin.OUT)
in2 = Pin(16, Pin.OUT)

motor_pwm = PWM(Pin(15))
pot = ADC(26)

motor_pwm.freq(10_000)

def map_range(x, in_min, in_max, out_min, out_max):
    return (out_max - out_min) / (in_max - in_min) * (x - in_min) + out_min

enable.value(1)

while True:
    reading = pot.read_u16()
    time.sleep(0.01)

    power = map_range(reading, 0, 65535, 0, 100)

    in1.high()
    in2.low()

    duty = int(65535 * power / 100)
    motor_pwm.duty_u16(duty)
```

---

# Before You Leave

1. Disconnect the battery pack.  
2. Set `enable.value(0)` or unplug USB power.  
3. Re-check wiring before reconnecting power.
