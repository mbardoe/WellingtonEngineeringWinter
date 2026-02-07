<!-- command: render -->

# Motor Safety: Making Sure the Motors Stop

This handout explains how to make sure your motors **always stop** when:

1. You press **Ctrl+C** in the Thonny shell, and  
2. You click the **Stop** button in Thonny.

We will use two pieces:

- A safe structure in your main program using `try`, `except`, and `finally`  
- A special startup file called `boot.py` that runs every time the Pico resets

This handout assumes you already have a program that controls motors using an L293D and PWM.

---

## 1. Why Motors Keep Running When Programs Stop

When your program runs, it sets Pico pins to control the L293D:

- Enable pins are set HIGH
- PWM outputs have some duty cycle
- Direction pins are high or low

If the program ends suddenly without cleaning up, these pin values may remain set.  
The L293D continues to drive the motors, even though your loop is no longer running.

There are two different ways programs stop:

1. **Ctrl+C** in the Thonny shell  
2. Clicking the **Stop** button in Thonny

They behave differently.

---

## 2. What Ctrl+C Does

When you press **Ctrl+C** in the Thonny shell while a MicroPython program is running on the Pico:

- MicroPython raises a `KeyboardInterrupt` inside your program.
- Your code can catch this exception using `except KeyboardInterrupt:`.
- After that, a `finally:` block will always run if you use it.

This means you can write code that says:

- "If the user presses Ctrl+C, run `stop_motors()`."

---

## 3. What the Thonny Stop Button Does

The **Stop** button is different:

- Thonny kills the backend connection to the Pico.
- From the Pico's point of view, the program disappears instantly.
- No `KeyboardInterrupt` is raised.
- Your `try/except/finally` blocks in the program do not run.
- Pins stay in whatever state they were in at that moment.

However, after Stop, the Pico performs a **soft reset**, and MicroPython starts up again.  
At startup, MicroPython will run `boot.py` if it exists.

We cannot catch the Stop event from inside our program, but we can run code at startup to turn motors off.

---

## 4. Part A: Stopping Motors on Ctrl+C (Main Program)

First, we make sure the motors stop when the program exits normally or by Ctrl+C.

We will:

- Define a `stop_motors()` function.
- Use a `try`/`except KeyboardInterrupt`/`finally` structure around the main loop.

Here is an example for a two-motor setup using the L293D:

```python
from machine import Pin, PWM, ADC
import time

# Pin assignments (adjust if your wiring is different)
LEFT_EN_PIN = 13
RIGHT_EN_PIN = 18
LEFT_PWM_PIN = 15
RIGHT_PWM_PIN = 16
POT_PIN = 28  # example: GP28 as ADC input

# Enable pins
left_enable = Pin(LEFT_EN_PIN, Pin.OUT)
right_enable = Pin(RIGHT_EN_PIN, Pin.OUT)

# PWM outputs for motors
left_motor = PWM(Pin(LEFT_PWM_PIN))
right_motor = PWM(Pin(RIGHT_PWM_PIN))

# Potentiometer
pot = ADC(POT_PIN)

# Set PWM frequency once (e.g., 10 kHz)
PWM_FREQ = 10_000
left_motor.freq(PWM_FREQ)
right_motor.freq(PWM_FREQ)

def set_pwm(motor_pwm, duty_percent):
    # duty_percent clamped between 0 and 100
    if duty_percent < 0:
        duty_percent = 0
    if duty_percent > 100:
        duty_percent = 100
    duty_u16 = int(65535 * duty_percent / 100)
    motor_pwm.duty_u16(duty_u16)

def stop_motors():
    # Turn off PWM
    set_pwm(left_motor, 0)
    set_pwm(right_motor, 0)
    # Disable drivers
    left_enable.value(0)
    right_enable.value(0)

def map_range(x, in_min, in_max, out_min, out_max):
    return (out_max - out_min) / (in_max - in_min) * (x - in_min) + out_min

# Make sure we start safely
stop_motors()

try:
    # Enable drivers
    left_enable.value(1)
    right_enable.value(1)

    while True:
        reading = pot.read_u16()
        time.sleep(0.01)

        left_power = map_range(reading,      0, 65535, 30, 100)
        right_power = map_range(reading, 65535,     0, 30, 100)

        set_pwm(left_motor, left_power)
        set_pwm(right_motor, right_power)

except KeyboardInterrupt:
    # This runs when you press Ctrl+C
    print("KeyboardInterrupt: stopping motors...")

finally:
    # This always runs when the try-block ends
    stop_motors()
    print("Motors off.")
```

### Why this works for Ctrl+C

- Pressing **Ctrl+C** raises `KeyboardInterrupt`.
- The `except KeyboardInterrupt` block runs.
- Then the `finally` block runs and calls `stop_motors()`.
- `stop_motors()` sets all motor outputs to zero and disables the L293D.

So **Ctrl+C now always shuts the motors down.**

However, this does not fix the Thonny Stop button, which kills the program before it can run `finally`.

---

## 5. Part B: Stopping Motors When Clicking Stop (Using `boot.py`)

Since the Stop button causes a **reset**, we can run shutdown code in `boot.py`.

### What is `boot.py`?

- A file stored on the Pico.
- MicroPython runs `boot.py` **every time the board resets**, before any other code.
- This includes resets caused by:
  - Clicking Stop in Thonny
  - Powering the board on
  - Pressing the reset button (if present)
  - Some types of program crashes

### Goal of `boot.py`

- As soon as the Pico restarts, disable all motor drivers.
- Set PWM duty cycles to zero.

Here is an example `boot.py` that matches the pin assignments we used above:

```python
# boot.py — runs automatically on every reset (including after Thonny Stop)
from machine import Pin, PWM

LEFT_EN_PIN = 13
RIGHT_EN_PIN = 18
LEFT_PWM_PIN = 15
RIGHT_PWM_PIN = 16

# Disable motor driver enables
left_enable = Pin(LEFT_EN_PIN, Pin.OUT)
right_enable = Pin(RIGHT_EN_PIN, Pin.OUT)

left_enable.value(0)
right_enable.value(0)

# Try to set PWM duty to 0 on the motor pins
try:
    left_motor = PWM(Pin(LEFT_PWM_PIN))
    right_motor = PWM(Pin(RIGHT_PWM_PIN))

    left_motor.freq(10_000)
    right_motor.freq(10_000)

    left_motor.duty_u16(0)
    right_motor.duty_u16(0)
except:
    # If PWM has not been set up yet, this does nothing harmful
    pass
```

Save this file to the Pico with the name `boot.py`.

---

## 6. Why This Solves the Thonny Stop Problem

When you click **Stop** in Thonny:

1. Thonny kills the running program on the Pico.
2. The Pico performs a **soft reset**.
3. MicroPython starts up and runs `boot.py`.
4. `boot.py` immediately:
   - Sets both enable pins LOW.
   - Sets both motor PWM duty cycles to 0.

As soon as the enable pins go LOW, the L293D stops driving the motors.  
Even if the motors were previously running at full power, they are now disabled.

This works in all these cases:

- You click Stop while the motors are running.
- Your program crashes with an error.
- Someone unplugs and replugs the USB cable.
- The Pico resets for any other reason.

In every case, **the first code that runs is `boot.py`**, and that code shuts the motors off.

---

## 7. Summary

- `try` / `except KeyboardInterrupt` / `finally` in your main program:
  - Handles **Ctrl+C** cleanly.
  - Ensures `stop_motors()` runs when the loop exits.

- `boot.py`:
  - Runs on every reset, including when you click **Stop** in Thonny.
  - Immediately disables the motor driver and sets PWM duty to 0.
  - Guarantees motors turn off after any reset.

Together, these two techniques make your motor control code **much safer**.

---

## 8. Checklist for Your Project

1. Does your main program:
   - Define a `stop_motors()` function?
   - Use a `try` / `except KeyboardInterrupt` / `finally` block?

2. Does your Pico have a `boot.py` file that:
   - Sets enable pins LOW?
   - Sets PWM duty cycles to 0?

3. Test your setup:
   - Run the program and start the motors.
   - Press **Ctrl+C**: motors should stop.
   - Run again, start motors, then click **Stop** in Thonny: motors should stop after a brief reset.

If any of these tests fail, check pin numbers and wiring carefully before proceeding.
