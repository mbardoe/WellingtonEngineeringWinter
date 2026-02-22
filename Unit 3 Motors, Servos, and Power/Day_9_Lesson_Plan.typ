// command: render
// ------------------------------------------------------
// Lesson Plan: Servos for Electronics & Programming
// 70-minute class
// ------------------------------------------------------

#set page(width: 8.5in, height: 11in, margin: 1in)


= Lesson Plan: Servos and PWM Control

== Course / Context

- Course: Electronics and Programming
- Lesson length: 70 minutes
- Prior knowledge:
  - Students have seen PWM (pulse-width modulation) for LEDs or motors.
  - Students know basic input/output pins and how to upload/run code on the microcontroller.
  - Students have done at least one simple circuit and program (e.g. LED fading, button input).

== Lesson Overview

Students will learn what a hobby servo is, how it differs from a DC motor, and how to control its position using PWM signals from a microcontroller. They will wire a servo, write code to move it to specific angles, and then connect the servo to an input (button, sensor, or potentiometer) to create a simple interactive system.

== Learning Objectives

By the end of the lesson, students will be able to:

- Explain what a hobby servo is and how it differs from a regular DC motor.
- Describe how the servo uses pulse width (not just duty cycle) to choose a position.
- Wire a servo correctly to a microcontroller, including power, ground, and signal.
- Write and run a program that:
  - Sends PWM signals to move the servo to several positions.
  - Optionally uses an input (button, LDR, or potentiometer) to control servo position.

== Materials and Setup

- For the teacher:
  - 1–2 demo servos with clear arms/horns attached.
  - Microcontroller board (e.g. Raspberry Pi Pico or similar) with USB cable.
  - Projector and teacher computer.
  - Breadboard and jumper wires.
- For each student or pair:
  - Microcontroller board.
  - Breadboard.
  - 1 small hobby servo (e.g. SG90).
  - Jumper wires.
  - USB cable to connect to computer.
  - Optional: button, LDR + resistor, or potentiometer for control input.
- Setup notes:
  - If possible, provide a separate 5 V supply if many servos will be powered at once.
  - Double-check that the servo power line is connected to a safe 5 V source and common ground with the microcontroller.

== Time Breakdown (70 minutes)

- 0–5 min: Warm-up / Review of PWM
- 5–15 min: Mini-lecture: What is a servo?
- 15–25 min: Wiring the servo (demo + student build)
- 25–45 min: Guided coding: move servo to fixed positions
- 45–60 min: Extension: control servo with input (button / sensor / potentiometer)
- 60–68 min: Share-out and quick discussion
- 68–70 min: Exit ticket

== Lesson Flow

=== 0–5 min: Warm-up (PWM Review)

- Prompt on board:
  - “Write one or two sentences: What is PWM and why did we use it with LEDs or motors?”
- Ask 2–3 students to share.
- Connect to today’s goal:
  - “Today we will use PWM to control *position* instead of *brightness* or *speed*.”

=== 5–15 min: Mini-lecture – What is a Servo?

Talking points (with an actual servo in your hand if possible):

- A hobby servo is:
  - A DC motor +
  - A gear train +
  - A position sensor (usually a potentiometer) +
  - A small controller inside.
- Input:
  - 3 wires:
    - Power (usually red, +5 V)
    - Ground (usually brown or black)
    - Signal (usually yellow, orange, or white)
- Control idea:
  - Servo expects a *repeated pulse* about every 20 ms.
  - Pulse width encodes position (typical values):
    - 1.0 ms → approximately 0°
    - 1.5 ms → approximately 90°
    - 2.0 ms → approximately 180°
  - Different servos may have slightly different ranges.
- Contrast with DC motor:
  - DC motor: we control *speed/direction* by changing voltage / PWM duty cycle.
  - Servo: we control *angle* by changing pulse width.

Optional quick sketch on board:

- Draw time axis and three pulses:
  - Narrow pulse → servo arm left.
  - Middle pulse → center.
  - Wide pulse → right.

=== 15–25 min: Wiring the Servo

Teacher demo (on projector / doc cam):

- Show wiring:
  - Servo red → 5 V.
  - Servo brown/black → GND.
  - Servo signal → chosen PWM-capable pin (e.g. GP15).
- Emphasize:
  - Common ground between servo and microcontroller is essential.
  - Be careful not to connect servo power to a data pin.

Student task:

- Students wire their own servo following a diagram or the board sketch.
- Teacher walks around checking:
  - Correct power and ground.
  - Signal wire on the specified pin.
  - No short circuits on breadboard.

=== 25–45 min: Guided Coding – Move Servo to Fixed Positions

Goal: Write code to move the servo to a few angles (e.g. 0°, 90°, 180°) with pauses.

Below is example MicroPython-style code you can adapt for your board. Adjust pin number and PWM configuration as needed.

```python
from machine import Pin, PWM
from time import sleep

# Choose a PWM-capable pin, e.g. 15
servo_pin = Pin(15)
servo = PWM(servo_pin)

# Standard servo frequency ~50 Hz
servo.freq(50)

def set_servo_angle(angle):
    """
    Set servo angle in degrees (0 to 180).
    This function converts angle to an approximate duty value.
    You may need to tune the numbers for your specific servo and board.
    """
    # Pulse width in microseconds for 0° to 180° (approximate)
    min_us = 500    # 0°
    max_us = 2500   # 180°

    # Convert angle (0-180) to microseconds
    us = min_us + (max_us - min_us) * angle / 180

    # On some boards, duty_u16 from 0 to 65535 maps to 0 to 1.0
    # For 50 Hz, period is 20,000 microseconds
    # duty_u16 ≈ us / 20000 * 65535
    duty = int(us * 65535 / 20000)
    servo.duty_u16(duty)

# Test different positions
while True:
    set_servo_angle(0)
    sleep(1)
    set_servo_angle(90)
    sleep(1)
    set_servo_angle(180)
    sleep(1)
```

=== Student task:

Choose one option.

Write code that:

- Reads the input value.
- Translates that value into a servo angle.
- Updates the servo smoothly.

Teacher circulates, asking:

- “Where in your code do you convert input to angle?”
- “What happens if the input is very small or very large?”

=== 60–68 min: Share-Out and Discussion

Have 2–3 groups briefly show:

Their wiring.

Their servo behavior (button control, light control, knob control, etc.).

Quick questions to discuss:

- How is controlling a servo similar to controlling an LED with PWM?
- How is it different?
- What could you build with a servo plus one or two sensors?

=== 68–70 min: Exit Ticket

Ask students to write short answers on paper or submit in your LMS:

- In one or two sentences, explain how a hobby servo interprets the signal from the microcontroller to choose its angle.
- What are the three wires on a servo used for?
- Describe one project idea that uses a servo and at least one input (sensor or button).

== Homework / Next Steps

Optional homework idea:

“Extend your servo program so that the servo:

- moves slowly from one angle to another (not just jumps), or
- behaves differently depending on a sensor threshold (e.g. light vs. dark).

Take a photo or short video of your setup, and upload your code.”

Next lesson:

Use servos in a small mechanical system (e.g. a gate, pointer, or simple robot joint) and introduce limits and mechanical constraints.

You said: