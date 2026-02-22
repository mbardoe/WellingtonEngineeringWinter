<!-- command: render -->

# Stepper Motors with the ULN2003 Driver  
### Wiring, Programming, and How Stepper Motors Work

## 1. What Is a Stepper Motor?

A stepper motor moves in precise increments called steps.  
Unlike DC motors, which spin continuously, stepper motors rotate in controlled, repeatable angles.

They are used when accurate positioning is required, such as in 3D printers, CNC machines, and robotic mechanisms.

---

## 2. Internal Structure and How a Stepper Motor Works

A stepper motor contains:

- Four electromagnetic coils  
- A permanent‑magnet rotor  
- A gearbox (in the case of the 28BYJ‑48)

When a coil is energized, it becomes a magnet. The rotor aligns with it.  
By energizing coils in a sequence, the magnetic field rotates around the stator, and the rotor follows in discrete steps.

### Diagram (conceptual)

```
Coil A --- Coil B --- Coil C --- Coil D
    \        \           \               +---- Permanent-Magnet Rotor ----+
```

### Why It Moves in Steps

Each energized coil provides a “target position” for the rotor.  
Changing which coil is energized causes the rotor to move to the next position.

The 28BYJ‑48 has:

- 64 internal steps per motor revolution  
- A 1:63.684 reduction gearbox  
- About 4096 output steps per shaft rotation

---

## 3. Stepping Modes

### Full Stepping  
One (or sometimes two) coils on at a time.  
Good torque, fewer steps, slightly rough motion.

### Half Stepping  
Alternates: one coil → two coils → one coil → etc.  
This produces smoother movement and twice the step count.

Example 8-step half-step sequence:

```
[1,0,0,0]
[1,1,0,0]
[0,1,0,0]
[0,1,1,0]
[0,0,1,0]
[0,0,1,1]
[0,0,0,1]
[1,0,0,1]
```

Forward sequence → rotates forward  
Reverse sequence → rotates backward

---

## 4. Wiring the Stepper Motor Using a ULN2003 Driver

ULN2003 → Microcontroller Example (Raspberry Pi Pico):

```
IN1 → GP16
IN2 → GP17
IN3 → GP18
IN4 → GP19
+5V → 5V pin
GND → GND (shared ground required)
```

The motor connects using the white JST socket.

---

## 5. MicroPython Example Code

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

---

## 6. Speed and Direction Control

- Direction: choose forward or reverse in the step sequence  
- Speed: controlled by delay between steps  
  - Larger delay → slower  
  - Smaller delay → faster  
  - Too fast → the motor may skip steps or stall  

---

## 7. Why Use a Stepper Motor?

Use a stepper when you need:

- Precise, repeatable motion  
- Control without position sensors  
- High torque at low speeds  
- Exact incremental rotation  

Not ideal when you need:

- High-speed rotation  
- Very high efficiency  
- Very high torque without gearing  

---

## 8. Practice Questions

1. Explain why a stepper motor requires a driver board such as the ULN2003.  
2. Why must the microcontroller and the driver share a ground?  
3. Modify the MicroPython code to rotate exactly 90 degrees.  
4. How does changing the delay affect speed?  
5. Give one application where a stepper motor is better than a servo, and explain why.

---
