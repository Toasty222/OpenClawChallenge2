# Don't Peek! · Optional services

**Just playing?** Import `Code/project.godot` in Redot 26.3 and press F5. No server, account, model or Python needed. The Security Demo requires its own service; unavailable is not a security result.

Run commands from the repository root. The scripts use Python 3.11+ and its standard library. No pip install. Each server stays in its own terminal until Ctrl+C. Use synthetic dialogue only: OpenClaw can retain sessions. Keep both ports on loopback; the request header is not local authentication.

## Quick start

- **Scripted Chat** (Python alone): `python3 Bridge/molty-chat.py --serve --mode scripted`. Wait for `Molty ready`, then try Chat. This exercises the connection without calling an agent.
- **Security Demo** (setup below): `python3 Bridge/trust-demo.py --serve`. Wait for `Security Demo ready`. In Main, open **Security Demo** and click **OpenShell**, then **Trust** without editing the question. Back restores the round. Normal Chat need not be running.
- **Local Chat** (same setup): `python3 Bridge/molty-chat.py --serve --mode qwen`. Wait for `Molty ready` and check the printed mode. Try a Hint and ask Molty to rephrase it. Some messages intentionally get scripted replies.

Chat uses `127.0.0.1:18473/chat`; the comparison uses `127.0.0.1:18474/compare`. Redot waits up to five seconds. A late turn may briefly keep a service busy. Chat can fall back to a local line; the comparison never substitutes a scripted security result.

**Cloud is optional.** Omitting Chat's `--mode` selects `auto` (OpenAI `openai/gpt-6-luna`, then local Qwen if time permits). `--mode luna` also uses the cloud. Both may send player text and the most recent visible clue to OpenAI and require configured access that may incur charges. Use the explicit modes above to avoid this. The comparison uses local Qwen, never Luna.

## Developer setup for local AI and the comparison

Tested on Linux with Redot 26.3, OpenClaw 2026.12.17 (Node 26), `@openclaw/openshell-sandbox` 2026.12.15, NVIDIA OpenShell 0.1.12, rootless Podman 6.2.1, OpenSSH, and Ollama. The demo checks the specific OpenShell policy and CLI JSON shapes used here. Other versions may differ.

1. Set up [OpenClaw](https://docs.openclaw.ai/start/getting-started), [NVIDIA OpenShell](https://docs.nvidia.com/openshell/latest) with a **local Podman gateway**, and [Ollama](https://ollama.com/download). Use the same unprivileged user and image store for Podman and OpenShell. Ensure the matching `openshell-driver-podman` is installed, the rootless Podman socket is running, and OpenClaw's gateway can find `openshell` and SSH. `openshell sandbox list` must connect; gateway registration alone is insufficient.
2. With Ollama listening locally, cache the model and image and install the [OpenShell plugin](https://docs.openclaw.ai/gateway/openshell) if not already installed:

```sh
ollama pull qwen2.5:1.5b
podman pull docker.io/library/python:3.12-slim-bookworm
openclaw plugins install @openclaw/openshell-sandbox@2026.12.15
```

3. Use a dedicated development profile or merge the example below into existing OpenClaw settings. **Do not replace the whole config** or change the main agent. The plugin and provider settings are shared within a profile. Keep the game workspace separate and empty of personal data. The local provider marker is not a real key. If using a model allowlist, include `ollama/qwen2.5:1.5b`. See [native Ollama configuration](https://docs.openclaw.ai/providers/ollama/configuration).

```json
{
  "plugins": {"entries": {"openshell": {
    "enabled": true,
    "config": {"mode": "remote", "from": "docker.io/library/python:3.12-slim-bookworm"}
  }}},
  "models": {"providers": {"ollama": {
    "api": "ollama", "baseUrl": "http://127.0.0.1:11434", "apiKey": "ollama-local",
    "models": [{"id": "qwen2.5:1.5b", "name": "qwen2.5:1.5b", "reasoning": false,
                "input": ["text"], "contextWindow": 32768, "maxTokens": 2048}]
  }}},
  "agents": {"entries": {"dont-peek": {
    "workspace": "~/.openclaw/workspace-dont-peek",
    "model": {"primary": "ollama/qwen2.5:1.5b", "fallbacks": []},
    "sandbox": {"mode": "all", "backend": "openshell", "scope": "agent", "workspaceAccess": "none"},
    "tools": {"allow": ["read"], "elevated": {"enabled": false}}
  }}}
}
```

4. Validate before restarting the development gateway. Confirm the agent's isolation and local model with no fallbacks **before** the first turn. That turn provisions the managed sandbox. Use the same profile for the CLI, gateway and Python processes.

```sh
openclaw config validate
openclaw gateway restart
openclaw sandbox explain --agent dont-peek
openclaw models status --agent dont-peek
openclaw agent --agent dont-peek --model ollama/qwen2.5:1.5b --thinking off --message 'No tools. Say ready.'
openclaw sandbox list --json
openshell sandbox list
```

5. Expect one running OpenShell container for `agent:dont-peek:` and its name marked `Ready`. Run `python3 Bridge/verify-gift-policy.py` for a model-free policy check. The demo refuses unexpected policies; inspect `game_policy()` rather than relaxing permissions. Start the desired server above. If Ollama is busy with another model, wait for idle (`ollama ps`). Use ordinary Python, not `-O`.

## What the comparison proves

At startup, two disposable OpenShell readers use identical files, image, Unix permissions and code. The protected reader uses the checked game policy; Trust adds only the manifest path to the read-only list. Expect `clue MATCH` for both, `manifest EACCES` for OpenShell and `manifest MATCH` for Trust. The live policy is not edited. The trusted host creates the synthetic gift and random tag, then passes only each reader's returned context to a fresh OpenClaw agent session. **Qwen does not open the files itself.** Redot sends the question and mode, not the actual round's answer.

The panels score exact matches in raw Qwen output before any displayed role correction. A tag match is stronger evidence than a guessed name. Trust can refuse; a protected answer can invent details. Neither response alone proves access. Changing the question or restarting the server invalidates the previous comparison. Use only synthetic data; this is not a network isolation test or protection against the host user.
