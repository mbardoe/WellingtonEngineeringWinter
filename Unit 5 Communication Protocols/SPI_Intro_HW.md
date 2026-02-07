<!-- command: render -->

# Homework: SPI Interface Video Notes

**Name:** \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_

## What to do
1. Watch the Ben Eater video on the SPI interface. [https://www.youtube.com/watch?v=MCi7dCBhVpQ](https://www.youtube.com/watch?v=MCi7dCBhVpQ)
2. You only need to watch **from 0:00 to 15:35**.
3. Answer the questions below. Each question includes a suggested timestamp where it’s especially useful to pause and respond.

*You do not need to watch the later “bit banging in assembly” portion.* But you can and if you don't get too hung up on 
how assembly code works it is very informative.

---

## Questions

### 1) Big-picture purpose of SPI  
**Best time to answer: 0:54–1:36**

In your own words: what kinds of situations is SPI meant for, and why might someone choose SPI instead of a faster or more complex interface?

Response:

\vspace{4cm}

---

### 2) The four signals and what each one does  
**Best time to answer: 1:53–2:40**

List the four typical SPI wires and explain (briefly) what each one does. Be sure to include what it means that chip select is “active low.”

Response:

\vspace{4cm}


---

\newpage

### 3) What happens on each clock pulse  
**Best time to answer: 5:15–6:58**

The video describes SPI as “bi-directional and simultaneous.” Explain what that means in terms of what can happen on the two data lines each time the controller toggles the clock. Include what the controller can do if it only wants to send data, or if it only wants to receive data.

Response:

\vspace{4cm}


---

### 4) SPI “modes”: clock polarity and phase  
**Best time to answer: 7:05–8:51**

The video explains that SPI doesn’t have one single rule for how the clock is interpreted. What are the two choices that define an SPI mode, and what does the device datasheet tell you to look for?

Response:

\vspace{4cm}


---

## Optional (for your own notes, not required)

If you want a good stopping point before the assembly-level details, rewatch **12:54–15:31** and summarize what gets sent first when reading a register (what’s inside the first byte, and what happens after).
