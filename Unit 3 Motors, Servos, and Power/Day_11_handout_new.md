<!-- command: render -->

# Stepper Motors with the ULN2003 Driver  
### Wiring, Programming, and Applications

## 1. What Is a Stepper Motor?

A stepper motor is an electric motor that moves in precise increments called steps.  
It is used when accurate positioning or repeatable rotation is required.

## 2. The 28BYJ-48 Stepper Motor and ULN2003 Driver

The 28BYJ-48 motor is a common 5‑wire stepper paired with a ULN2003 driver board.  
The driver allows the microcontroller to power the motor safely.

## 3. Wiring the Stepper Motor to the Microcontroller

ULN2003 → Microcontroller  
IN1 → GP16  
IN2 → GP17  
IN3 → GP18  
IN4 → GP19  
+5V → 5V  
GND → GND  

The motor connects using the white JST plug on the ULN2003 board.

## 4. MicroPython Code Example

```python
from machine import Pin
from time import sleep_ms

pins = [
    Pin(16, Pin.OUT),
    Pin(17, Pin.OUT),
    Pin(18, Pin.OUT),
    Pin(19, Pin.OUT)
]

sequence = [
    [1,0,0,0],
    [1,1,0,0],
    [0,1,0,0],
    [0,1,1,0],
    [0,0,1,0],
    [0,0,1,1],
    [0,0,0,1],
    [1,0,0,1],
]

delay = 2
steps_per_rev = 4096

def step_once(direction=1):
    seq = sequence if direction == 1 else reversed(sequence)
    for step in seq:
        for i in range(4):
            pins[i].value(step[i])
        sleep_ms(delay)

def rotate(revolutions, direction=1):
    for _ in range(int(steps_per_rev * revolutions)):
        step_once(direction)

rotate(0.5, 1)
sleep_ms(500)
rotate(0.5, -1)

for p in pins:
    p.value(0)
```

## 5. Why Use a Stepper Motor?

Advantages:  
- Precise control  
- Repeatable positioning  
- No feedback sensors required  

Disadvantages:  
- Lower efficiency  
- Limited high-speed torque  

## 6. Practice Questions

1. Why does the stepper motor require a driver instead of direct wiring?  
2. What happens if the grounds are not shared?  
3. Modify the code to rotate exactly 90 degrees.  
4. How would you increase or decrease speed?  
5. Compare a stepper motor to a servo motor.
