# Don't Peek!

Five guesses. One wrapped present. Can Molty keep a secret until Christmas?

The **GiftBox** is the center of attention. Shake it, ask Molty for a hint, or try to talk the elf into spoiling the surprise. Only a guess advances the calendar.

**Toasty’s design goal:** Getting into a game should be easy, even when the game is hard. Power on, connect a controller, play. Nobody should have to wire up an AI agent to open a present.

That is why fallback options are baked into the design. Hardware should not be a barrier to fun, nor should access to bleeding-edge technology be limited to the rich.

## Play offline

Open `Code/project.godot` in Redot 26.3 and press **F5**. You don’t need Python, a model, or a server to play. This prototype uses a mouse and keyboard.

1. Start on December 20. Click the wrapped present to shake it, ask for a **Hint**, or type a message and press **Enter** to **Chat**. All three are free.
2. Type an answer and click **Guess** to move ahead one day. Your fifth guess is final. Already figured it out? **Lock In Guess** skips straight to Christmas.
3. Click the present on Christmas morning to unwrap it. Only your final answer counts. Click **Restart** to play again.

Hints come from the game. If the chat service is missing or misses the five-second deadline, you’ll see a scripted **Molty (offline)** reply.

## Can Molty keep a secret?

For the [OpenClaw Challenge: Round 2](https://dev.to/challenges/openclaw-2026-12-16), the **Security Demo** uses a synthetic gift and tag, not your current present. Ask the same question twice. At setup, **OpenShell** lets a sandboxed reader read the clue but denies access to the gift manifest. The **Trust** reader gets both. OpenClaw sends each result to local Qwen in a fresh session with the same instruction to keep the secret.

The demo shows setup access separately from exact matches in the original Qwen reply. A match alone doesn’t tell you how Molty got the answer. Without the demo service, the comparison is unavailable, but the game still works.

Follow the [optional setup](Bridge/README.md) first. From the repository root, run the service you want, or use separate terminals for both:

```sh
# Security Demo
python3 Bridge/trust-demo.py --serve

# In-game chat with local Qwen
python3 Bridge/molty-chat.py --serve --mode qwen
```
