<!-- command: render -->

# How a Rotary Encoder Works: CLK, DT, and Counting Steps

This handout explains, step by step, how a **rotary encoder** works and how we can use two digital signals (**CLK** and **DT**) to decide whether to **increase** or **decrease** a counter.

We will focus on three questions:

1. What signals does the encoder produce when you turn it?
2. How do we convert the signals into a small **state number** (0–3)?
3. How do we use the **previous** and **current** state to decide the direction of motion?

---

## 1. What is a rotary encoder?

A basic rotary encoder (like the common KY-040 style) is essentially:

- two mechanical switches inside one knob,
- arranged so they change at slightly different times as you rotate.

These two switches produce two digital signals:

- **CLK** (sometimes called A)
- **DT** (sometimes called B)

Each signal is either:
- **0** (low), or
- **1** (high)

The encoder does **not** give an absolute position like a potentiometer.  
Instead, it reports **relative motion**: each small movement produces a pattern of changes you can count.

---

## 2. Why do we need two signals?

If we had only one signal (just "ticks"), we could count motion but we would not know direction.

With two signals, the encoder is designed so that:

- as you turn, **only one of the signals changes at a time** (in an ideal world),
- and the **order** of changes encodes direction.

One direction produces a repeating cycle of states like:

- `00 → 01 → 11 → 10 → 00 → ...`

The other direction produces the same states, but in the reverse order:

- `00 → 10 → 11 → 01 → 00 → ...`

So direction is not stored in one measurement.  
Direction is stored in the **sequence** over time.

---

## 3. The four possible states

At any moment, we can read both pins:

- `CLK` is either 0 or 1
- `DT` is either 0 or 1

So the pair `(CLK, DT)` has 4 possible combinations:

| CLK | DT | Binary pair |
|----:|---:|:-----------|
| 0 | 0 | `00` |
| 0 | 1 | `01` |
| 1 | 0 | `10` |
| 1 | 1 | `11` |

---

## 4. Turning the pin readings into a single number (0–3)

It is convenient to convert the two-bit pair into one integer state from 0 to 3.

We do this by treating `(CLK, DT)` as two bits:

- CLK is the high bit (2's place)
- DT is the low bit (1's place)

In Python:

```python
state = (clk.value() << 1) | dt.value()
```

---

## 5. Why we need both the previous and current state

A single state does not tell us direction.

Direction depends on the **transition**:

- previous state (old)
- current state (new)

So we keep track of both.

---

## 6. Valid transitions (the state cycle)

A well-behaved quadrature encoder moves between adjacent states in a cycle.

One direction might produce:

- `00 → 01 → 11 → 10 → 00`

The opposite direction reverses the order.

---

## 7. Turning (old_state, new_state) into a lookup index

There are 16 possible transitions.

We encode them using:

```python
index = (old_state << 2) | new_state
```

---

## 8. The transition table idea

Each transition maps to:
- +1 (count up)
- -1 (count down)
- 0 (ignore)

Invalid transitions (caused by bounce or missed steps) are ignored.

---

## 9. Step-by-step counting procedure

1. Read the current state.
2. Combine CLK and DT into a number.
3. Compare with the previous state.
4. Use a lookup table to decide the step.
5. Update the counter.

---

## 10. Complete example (polling version)

```python
from machine import Pin
import time

clk = Pin(16, Pin.IN, Pin.PULL_UP)
dt  = Pin(17, Pin.IN, Pin.PULL_UP)

TRANS = (
     0, -1, +1,  0,
    +1,  0,  0, -1,
    -1,  0,  0, +1,
     0, +1, -1,  0
)

def read_state():
    return (clk.value() << 1) | dt.value()

old_state = read_state()
counter = 0

while True:
    new_state = read_state()
    if new_state != old_state:
        index = (old_state << 2) | new_state
        counter += TRANS[index]
        old_state = new_state
        print(counter)
    time.sleep(0.001)
```

---

## 11. What to remember

- Direction is encoded in **timing**, not voltage.
- One state is not enough.
- State transitions reveal direction.
- Lookup tables make decoding robust.

---

## Reflection

Why does using both the previous and current state reduce direction errors compared to reading only one pin?
