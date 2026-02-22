<!-- command: render -->

# Lesson Plan: From WiFi to MQTT on the Pico W / Pico 2 W

## Lesson Overview

In this lesson, students move from understanding WiFi as a connection mechanism to using MQTT as a higher-level communication system. Instead of devices talking directly to each other, students use a message broker to exchange messages through shared topics.

The focus of this lesson is system design, abstraction, and scalability in networked systems.

---

## Learning Goals

By the end of this lesson, students should be able to:

- Explain why direct device-to-device communication does not scale well
- Describe the role of an MQTT broker
- Distinguish between publishers and subscribers
- Explain what an MQTT topic represents
- Connect a Pico W / Pico 2 W to an MQTT broker over WiFi
- Send and receive text-based messages using MQTT
- Reason about decoupled communication systems

---

## Prerequisites

Students should already be able to:

- Connect a Pico W / Pico 2 W to WiFi
- Use print statements for debugging
- Explain what an IP address represents
- Describe common WiFi failure modes

---

## Materials

- Raspberry Pi Pico W or Pico 2 W
- USB cable
- Computer with Thonny installed
- MicroPython installed on the Pico
- Access to a WiFi network
- Access to an MQTT broker

---

## Lesson Structure (90 minutes)

### Part 1: Motivation and Framing (15 minutes)

Begin with a discussion:

- What problems did we encounter when trying to connect Picos directly?
- What assumptions did one Pico make about another?
- What happens if one device disconnects or starts late?

Introduce the core idea:
MQTT removes the need for devices to know about each other.

---

### Part 2: Conceptual Model of MQTT (15 minutes)

Introduce the three components:

1. Broker  
   A server that receives and distributes messages.

2. Publisher  
   A device that sends messages to a topic.

3. Subscriber  
   A device that listens for messages on a topic.

Emphasize:
Devices communicate through topics, not through direct connections.

---

### Part 3: Topics as System Design (10 minutes)

Explain that topics:

- Are named channels
- Are chosen by the programmer
- Give meaning to messages

Examples:
- classroom/test
- pico/status
- room1/light/command

---

### Part 4: Guided Coding - Publishing (20 minutes)

Students connect to WiFi and then connect to the MQTT broker.

Focus discussion on:
- Why the Pico connects to the broker instead of other Picos
- Why publishing does not block execution
- How this simplifies coordination

---

### Part 5: Guided Coding - Subscribing (15 minutes)

Students subscribe to a shared topic.

Discuss:
- What happens when multiple devices subscribe
- What happens if messages are sent before subscribing
- Why devices can join and leave freely

---

### Part 6: Reflection and Synthesis (15 minutes)

Possible prompts:

- Why is MQTT more scalable than direct connections?
- What assumptions does MQTT remove?
- How does this change how we design systems?

---

## Assessment

Formative assessment based on:

- Student explanations
- Debugging strategies
- Code annotations
- Reflection responses

---

## Looking Ahead

Future lessons may include:

- Sensors publishing data
- Commands sent via topics
- Multiple subscribers
- Basic protocols and message formats

---

## Instructor Notes

- Treat the broker as infrastructure, not magic
- Emphasize concepts over syntax
- Normalize confusion around timing and messaging
