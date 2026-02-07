<!-- command: render -->

# Project Drawing: Block Diagram and Wiring Sketch

## Purpose

Before you build your project, you must create **clear drawings** that explain how your system works.

Engineers use drawings to:
- Plan before building
- Communicate ideas to others
- Catch mistakes early

You will create **two drawings**:
1. A **block diagram** (what talks to what)
2. A **wiring sketch** (how things are physically connected)

---

## Part 1: Block Diagram (How the System Works)

A block diagram shows the **flow of information**, not exact wires.

### What to Include

- All **inputs** (sensors, buttons)
- The **Pico**
- All **outputs** (LEDs, buzzers, motors)
- Arrows showing direction of information

### Example Block Diagram

```
[ Button ] --->
           [ Pico 2 W ] ---> [ Buzzer ]     
[ Sensor ] --->
```

### Your Block Diagram

Draw your block diagram in the space below.

Guidelines:

- Use boxes and arrows
- Label everything clearly
- Do not include pin numbers yet

\vspace{3cm}

---

## Part 2: Wiring Sketch (How It Is Connected)

A wiring sketch shows **physical connections** between components.

This does not need to be perfect or to scale.
It should be clear enough that **someone else could wire it correctly**.

### What to Include

- Pico pin numbers (GPIO)
- Power connections (3V3 and GND)
- All sensors and outputs
- Breadboard if you are using one

### Example Wiring Sketch (Doorbell)

```
Pico 2 W

GPIO15 ----- Button ----- GND

GPIO16 ----- Buzzer (+)
GND    ----- Buzzer (-)
```

### Your Wiring Sketch

Draw your wiring sketch in the space below.

Guidelines:
- Label GPIO numbers clearly
- Show where GND is shared
- Include resistors if you plan to use them

\vspace{3cm}

---

## Checklist (Before Submission)

Make sure your drawings include:

- [ ] All inputs
- [ ] All outputs
- [ ] Pico shown clearly
- [ ] Arrows in block diagram
- [ ] GPIO numbers in wiring sketch
- [ ] GND connections shown

---

## What Comes Next

After your drawings are approved, you will:
- Write **pseudocode** for your program
- Begin wiring and testing components

Do not start building until your drawings are checked.
