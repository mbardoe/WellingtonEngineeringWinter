<!-- command: render -->

# Project Pseudocode: Plan Before You Code

## Purpose

Before you start writing MicroPython, you must write **pseudocode**.

Pseudocode is a planning tool that:
- Uses **plain English** and indentation
- Makes the program logic clear
- Helps you avoid getting stuck while coding
- Makes it easier to debug

Your pseudocode should describe:
- What your program does **first**
- What it does **repeatedly**
- What decisions it makes (if/else)
- Any timing rules (cooldowns, delays, debouncing)
- Any states (ON/OFF, ACTIVE/IDLE, etc.)

---

## How to Write Pseudocode

### Rules

- Use **short, clear lines**
- Use **indentation** to show blocks
- Use **ALL CAPS** for important variables or states (optional)
- Do not write real MicroPython syntax
- Your pseudocode should be detailed enough that you could code from it

### Helpful Vocabulary

- SET (create a variable)
- READ (get an input value)
- IF / ELSE (decision)
- LOOP forever
- WAIT (short pause)
- CALL (run a helper action)

---

## Worked Example: Smart Plant Water Reminder  
*(This example is NOT one of the suggested project options.)*

### Project Description (for context)

This device reminds a user to water a plant.  
If the soil moisture is too low, an LED turns on and a buzzer beeps once every minute until the soil is moist again.

---

### Pseudocode Example

```
SET moisture_threshold to 400
SET last_alert_time to a very old time

LOOP forever:
    READ soil_moisture_sensor

    IF soil_moisture is less than moisture_threshold:
        TURN ON LED

        IF current_time - last_alert_time is greater than 60 seconds:
            SOUND buzzer briefly
            SET last_alert_time = current_time
    ELSE:
        TURN OFF LED

    WAIT 500 milliseconds
```

---

### Why This Is Good Pseudocode

- It clearly separates **inputs**, **decisions**, and **outputs**
- It includes a **threshold**
- It includes a **cooldown** so the buzzer does not spam
- It would be straightforward to convert into MicroPython

---

## Your Project: Pseudocode Template

Use this template to plan your own project.

### Variables and Setup

List the important variables your program needs.

Examples:
- threshold value
- last_event_time
- system_state

```
SET ________________________________

```

---

### Helper Functions (Optional)

If your project repeats an action, plan it as a helper.

Examples:
- play_chime
- move_motor_up
- flash_warning

```
DEFINE function _____________________:
    (describe what it does)

```

---

### Main Loop

Write the main logic of your program.

```
LOOP forever:

    READ ____________________________
    IF ______________________________:
        _____________________________

    READ ____________________________
    IF ______________________________:
        _____________________________
    ELSE:
        _____________________________

    WAIT ____________________________
```

\vspace{3cm}

---

## Checklist (Before Submission)

Your pseudocode must include:

- [ ] Initial variables
- [ ] A main loop
- [ ] At least one decision (IF)
- [ ] A timing rule (cooldown, delay, or debounce)
- [ ] Clear description of outputs

---

## What Comes Next

After your pseudocode is approved, you will:
- Write MicroPython code
- Test inputs and outputs separately
- Combine them into a working system

Do not begin full coding until your pseudocode is checked.
