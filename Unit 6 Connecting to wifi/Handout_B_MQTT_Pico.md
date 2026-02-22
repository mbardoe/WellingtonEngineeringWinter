<!-- command: render -->

# Student Handout: MQTT with the Pico W / Pico 2 W

## Purpose

In this activity, you will use MQTT to send and receive messages over WiFi. Instead of connecting directly to another device, your Pico communicates through a shared message broker.

This approach is widely used in real-world Internet of Things systems.

---

## Key Ideas

- WiFi connects devices to a network
- MQTT allows devices to communicate without knowing about each other
- Messages are sent to topics
- Devices can publish messages, subscribe to messages, or both

---

## Core MQTT Concepts

### Broker

A broker is a server that:
- Receives messages
- Distributes messages to subscribers
- Is always listening

Your Pico connects to the broker, not to other Picos.

For this activity, we will use a public test broker.

Broker address:
```
test.mosquitto.org
```

Port:
```
1883
```

---

### Topic

A topic is a named channel for messages.

Examples:
- classroom/test
- pico/status
- room1/light/command

For this activity, use a topic that includes your class or name to avoid collisions, for example:
```
yourclass/pico/test
```

Topics must be written as bytes in MicroPython, using `b""`.

---

## Step 1: Connect to WiFi

Use your existing WiFi connection code.

Confirm:
- The Pico prints "Connected!"
- An IP address is printed using `wlan.ifconfig()`

Do not continue until WiFi is working reliably.

---

## Step 2: Import the MQTT Library

MicroPython includes a lightweight MQTT client.

Add this import near the top of your file:

```python
from umqtt.simple import MQTTClient
```

If this import fails, ask your teacher for help installing the library.

---

## Step 3: Connect to the MQTT Broker

After WiFi is connected, add the following code.

```python
BROKER = "test.mosquitto.org"
CLIENT_ID = "pico_client_01"   # change this to be unique
TOPIC = b"wellington/EngProg/test"

client = MQTTClient(CLIENT_ID, BROKER, port=1883)
client.connect()

print("Connected to MQTT broker")
```

Important notes:
- Every Pico must use a unique CLIENT_ID
- Topics must be bytes (the `b""` is required)

---

## Step 4: Publish a Message

Add this code to send a message.

```python
message = b"Hello from my Pico"
client.publish(TOPIC, message)

print("Published message:", message)
```

Run your program.

If multiple Picos publish to the same topic, all messages go to the same place.

---

## Step 5: Subscribe and Receive Messages

First, define a callback function.

```python
def on_message(topic, msg):
    print("Received message on topic:", topic)
    print("Message:", msg)
```

Then subscribe to the topic and register the callback.

```python
client.set_callback(on_message)
client.subscribe(TOPIC)

print("Subscribed to topic:", TOPIC)
```

Finally, add a loop to listen for messages.

```python
while True:
    client.check_msg()
```

What this does:
- `check_msg()` checks if a message has arrived
- If a message arrives, the callback function runs automatically

---

## Step 6: Test MQTT Communication

Try the following:

1. Run the program on one Pico and publish a message.
2. Run the program on a second Pico using the same topic.
3. Watch messages appear on both devices.
4. Stop and restart one Pico. Does the other Pico keep working?

---

## Troubleshooting MQTT

If something does not work, use this checklist.

### Problem: Nothing prints after connecting

Check:
- Is your WiFi connection working?
- Did you call `client.connect()`?
- Did you see "Connected to MQTT broker" printed?

---

### Problem: Publish works but nothing is received

Check:
- Did you subscribe to the topic before calling `check_msg()`?
- Are the publish and subscribe topics exactly the same?
- Are both topics written as bytes (with `b""`)?

---

### Problem: ImportError for umqtt.simple

This usually means the MQTT library is missing.

Fix:
- Ask your teacher for the `umqtt.simple.py` file
- Copy it to the Pico filesystem
- Restart Thonny and try again

---

### Problem: MQTT disconnects or crashes

Check:
- Is your CLIENT_ID unique?
- Are you using port 1883 (not 8883)?
- Is your WiFi connection stable?

---

### Problem: Messages appear only sometimes

Explanation:
- MQTT messages are not stored by default
- If a device is not subscribed when a message is published, it will not receive it

This is normal behavior.

---

## Think About

Answer at least one:

1. Why does MQTT not require Picos to know each other's IP addresses?
2. What happens if a Pico publishes before another Pico subscribes?
3. Why is a broker useful when many devices are involved?

---

## Looking Ahead

Using MQTT allows you to:
- Build distributed sensor networks
- Send commands to devices
- Share state between many Picos
- Design systems that scale beyond two devices
