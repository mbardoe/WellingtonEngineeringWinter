<!-- command: render -->

# Day 10 Lesson Plan: Introduction to Servos, Libraries, and Tilt Sensors  
**Electronics and Programming – 70 minutes**

## Lesson Goals

Students will:
- Download and use their first MicroPython library (`micropython-servo`).
- Wire and control a standard positional servo using a Raspberry Pi Pico 2W.
- Write a script that waves the servo back and forth.
- Practice controlling specific servo angles: 90°, 0°, 180°.
- Learn how a tilt sensor works and practice reading its digital values.
- Prepare for homework using a potentiometer to control a servo angle, including discussion of the `map_range` function.

---

## Materials

For each student or pair:
- Raspberry Pi Pico 2W  
- Breadboard  
- Jumper wires  
- One SG90 or similar positional servo  
- One tilt sensor  
- One potentiometer (for homework)  
- USB cable  
- Thonny IDE  

---

## 0–10 Minutes: Introduction

1. Review PWM briefly and connect prior knowledge.
2. Explain today’s objectives:
   - First library installation
   - Servo control
   - Tilt sensor reading
   - Potentiometer-to-servo mapping for homework

---

## 10–20 Minutes: Installing the `micropython-servo` Library

Explain:
- A library is reusable code.
- MicroPython libraries must be installed onto the Pico itself.

Steps:
1. Open Thonny  
2. Connect Pico 2W via USB  
3. Tools → Manage Packages  
4. Search for:
   ```
   micropython-servo
   ```
5. Install **onto the Pico**, not the computer  
6. Verify the library now appears under the device’s files panel  

Explain imports:

```python
from servo import Servo
```

This class handles timing and angle conversion.

---

## 20–30 Minutes: Wiring the Servo

Typical servo wires:
- Brown/Black → GND  
- Red → 5V  
- Yellow/Orange → Signal  

Connect:
- GND → Pico GND  
- +5V → Pico VBUS  
- Signal → GP15  

Clarify:
- Servos should not be powered from the 3.3V pin.
- GND must be shared.

Give students time to wire.

---

## 30–45 Minutes: First Servo Program (Wave Back and Forth)

Starter code:

```python
from servo import Servo
from machine import Pin
import time

my_servo = Servo(pin_id=15)

while True:
    my_servo.write(0)
    time.sleep(1)
    my_servo.write(180)
    time.sleep(1)
```

Tasks:
- Run the script and observe motion  
- Modify angles  
- Observe physical range limits  

---

## 45–55 Minutes: Angle Challenge

Students complete a program that moves:
1. To 90°, wait 1s  
2. To 0°, wait 1s  
3. To 180°, wait 1s  

Example:

```python
from servo import Servo
import time

my_servo = Servo(pin_id=15)

while True:
    my_servo.write(90)
    time.sleep(1)
    my_servo.write(0)
    time.sleep(1)
    my_servo.write(180)
    time.sleep(1)
```

---

## 55–65 Minutes: Introducing the Tilt Sensor

Explain:
- A tilt sensor is a switch with a rolling metal ball.
- Reads as HIGH or LOW depending on orientation.

Wiring:
- One leg → 3.3V  
- Other leg → GP14 with internal pull-down  

Reading code:

```python
from machine import Pin
import time

tilt = Pin(14, Pin.IN, Pin.PULL_DOWN)

while True:
    print(tilt.value())
    time.sleep(0.2)
```

Discuss:
- 1 = closed circuit  
- 0 = open circuit  

---

## 65–70 Minutes: Wrap-Up

Key takeaways:
- How to install and use libraries
- Basic servo control
- Digital sensor reading

Preview homework: potentiometer + servo mapping.

---

# Homework Preview
Students will write code mapping ADC readings (0–65535) to servo angles (0–180) using `map_range`.

