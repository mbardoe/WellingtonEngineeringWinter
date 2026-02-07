<!-- command: render -->

# Day 10 Student Handout: Servos, Libraries, and Tilt Sensors

## 1. Installing Your First Library

Today you will install the MicroPython library:

```
micropython-servo
```

Steps:
1. Open Thonny  
2. Connect your Pico 2W  
3. Tools → Manage Packages  
4. Search for `micropython-servo`  
5. Install **onto the Pico**  

You can now import:

```python
from servo import Servo
```

---

## 2. Wiring the Servo

![servo wiring](img/servo_bb.png)

Servo wires:
- Ground (brown/black) → Pico GND  
- Power (red) → VBUS (5V from USB)  
- Signal (yellow/orange) → GP16  

Double-check:
- Do not use 3.3V  
- Ground must be shared  

---

## 3. Basic Servo Test Code

```python
from servo import Servo
import time

my_servo = Servo(pin_id=16)

while True:
    for position in range(0,180):
        print(position)
        my_servo.write(position)
        time.sleep_ms(10)
        
    for position in reversed(range(0,180)):
        print(position)
        my_servo.write(position)
        time.sleep_ms(10)
```


---

## 4. Angle Challenge

Write code to:
- Move to 90°, wait  
- Move to 0°, wait  
- Move to 180°, wait  

---

## 5. Tilt Sensor

A tilt sensor is a simple switch activated by gravity.

![tilt sensor setup](img/tilt%20setup_bb.png)

Wiring:
- One leg → Ground 
- Other leg → GP15 with internal pull-down  

Reading code:

```python
from machine import Pin
import time

tilt = Pin(15, Pin.IN, Pin.PULL_UP)

while True:
    print(tilt.value())
    time.sleep(0.2)
```

Interpretation:
- 1 = tilted  
- 0 = not tilted  

---
## 6. Integrate the Tilt Sensor and the Servo

See if you can write code and wire a circuit where the tilt sensor activates the servo.

## 7. Homework Preview: Potentiometer → Servo

You will:
- Read an ADC value from a potentiometer  
- Map it to an angle  
- Set servo position  

Mapping requires converting:
- Input range: 0–65535  
- Output range: 0–180  

You’ll use:

```python
def map_range(x, in_min, in_max, out_min, out_max):
    return (x - in_min) * (out_max - out_min) // (in_max - in_min) + out_min
```

