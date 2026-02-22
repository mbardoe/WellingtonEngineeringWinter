<!-- command: render -->

# Mini Project: Build a Doorbell

## Goal

Build a simple electronic **doorbell** using a button and a piezo buzzer.  
When the button is pressed, the buzzer plays a short “chime.”

By the end of this activity, you will:

- Read a **digital input** (button)
- Control an **output device** (piezo buzzer)
- Modify code to change how the doorbell sounds

---

## What You’ll Build

When someone presses the button:

- The Pico detects the button press  
- The Pico sends a signal to the piezo buzzer  
- The buzzer plays a tone or short melody  

This same idea is used in:

- Doorbells  
- Alarms  
- Notification systems  

---

## Parts Needed

- Raspberry Pi Pico / Pico 2 W  
- Breadboard  
- Push button  
- Piezo buzzer (active or passive)  
- 1 × 220 ohm resistor (optional but recommended)  
- Jumper wires  

---

## Wiring

### Button

- One side of the button → **GND**  
- Other side of the button → **GPIO 15**

We will use an **internal pull-up resistor**, so no external resistor is needed for the button.

---

### Piezo Buzzer

- Buzzer **+** → **GPIO 16**  
- Buzzer **–** → **GND**


---

### LED 

- **GPIO 17** → 220 Ohm Resistor
- 220 Ohm Resistor → + **LED**
- - **LED** → **GND**

## How the Code Will Work (Big Picture)

1. Set up the button as an input with a pull-up resistor  
2. Set up the buzzer and LED as an output  
3. Continuously check:
   - “Is the button pressed?”  
4. If yes → play a sound and turn on LED
5. Wait 
6. Stop buzzer turn off light
7. Wait

---

## Starter Code: Simple Doorbell

Copy this code into a file named `main.py` on your Pico.

```python
from machine import Pin, PWM
import time

button = Pin(15, Pin.IN, Pin.PULL_UP)
buzzer = PWM(Pin(16))
led = Pin(17, Pin.OUT)
led.value(0)

def play_tone(frequency, duration):
    buzzer.freq(frequency)
    buzzer.duty_u16(30000)
    time.sleep(duration)
    buzzer.duty_u16(0)
    
while True:
    if button.value() == 0:
        play_tone(1000, 0.2)
        led.value(1)
        time.sleep(0.3)
        led.value(0)
    time.sleep(0.01)

```

---

## What’s Next

1. Sketch a diagram showing the wiring of this circuit. It doesn't have to be fancy, but it needs to indicate
power, ground and pin numbers on the pico.

\vspace{4cm}

2. Make a quick plain english outline of the how the code works. 


\vspace{4cm}
