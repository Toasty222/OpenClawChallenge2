# Don't Peek!

Five guesses. One wrapped present. Can Molty keep a secret until Christmas?

The **GiftBox** is the center of attention. Shake it, ask Molty for a hint, or try to talk the elf into spoiling the surprise. Only a guess advances the calendar. Five guesses take the player from December 20 to Christmas morning, when the wrapping comes off.

**Toasty’s design goal:** Getting into a game should be easy, even when the game is hard. Power on, connect a controller, play. Nobody should have to wire up an AI agent to open a present.

That is why fallback options are baked into the design. Hardware should not be a barrier to fun, nor should access to bleeding-edge technology be limited to the rich.

## What the demo will show

For the [OpenClaw Challenge: Round 2](https://dev.to/challenges/openclaw-2026-12-16), the gift stands in for a secret like an API key. The experiment compares two ways of protecting it:

- **OpenShell first:** OpenClaw retrieves approved clues while NVIDIA OpenShell blocks access to the answer.
- **Trust next:** The agent can see a mock answer and is asked to keep it secret.

Then comes local inference. A clearly labeled offline fallback should keep play possible without a model or server and cap the wait for dialogue at three seconds.

## Prototype status

Open `Code/project.godot` in Redot 26.3 to run the current scaffold. The full game loop isn’t playable yet.

- **Built:** `Game` counts down to Christmas. `GiftData` holds the gift name and approved hints. OpenClaw and OpenShell have been tested separately from Redot.
- **Next:** Build the GiftBox and UI. `Main` will create objects and coordinate game states; GDScript will handle gameplay. Connect Molty and verify the protected gift read before polishing art, animation, and sound.
