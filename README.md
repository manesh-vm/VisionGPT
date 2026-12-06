# VisionGPT

A minimal **visionOS (Apple Vision Pro)** app that lets you chat with a locally hosted **Llama 3** model through [Ollama](https://ollama.com).

Type a prompt in a floating window, press **Send**, and the app forwards it to an Ollama server and displays the model's reply. It's a proof of concept for running LLM chat inside a spatial computing app.

## How it works

```
Vision Pro app  ──HTTP POST──▶  ngrok tunnel  ──▶  Ollama (llama3) on your machine
      ▲                                                   │
      └──────────── streamed JSON lines ◀─────────────────┘
```

1. The app shows a window with a 3D sphere (from the bundled RealityKit scene), a text field and a **Send** button.
2. On **Send**, it POSTs `{"model": "llama3", "prompt": "<your text>"}` to Ollama's `/api/generate` endpoint.
3. Ollama streams the answer back as newline-delimited JSON. The app splits the lines, joins every `response` field, and shows the full text once the stream ends.

## Project structure

| Path | Purpose |
| --- | --- |
| `Vison_GPT/Vison_GPTApp.swift` | App entry point; opens a single window with `ContentView`. |
| `Vison_GPT/ContentView.swift` | The UI and the `ollama(userinput:)` function that calls the Ollama API. |
| `Packages/RealityKitContent/` | Reality Composer Pro package holding the 3D `Scene` (a sphere) shown at the top of the window. |
| `Vison_GPTTests/` | Default XCTest target (placeholder tests only). |

## Requirements

- Mac with **Xcode 15.2+** and the **visionOS 1.1 SDK**
- Apple Vision Pro or the **visionOS Simulator**
- [Ollama](https://ollama.com) with the `llama3` model
- [ngrok](https://ngrok.com) (or another way to make Ollama reachable from the device)

## Setup

1. **Start Ollama and download the model**

   ```bash
   ollama pull llama3
   ```

   ```bash
   ollama serve
   ```

2. **Expose Ollama** (it listens on port 11434 by default)

   ```bash
   ngrok http 11434
   ```

   Copy the `https://…ngrok-free.app` forwarding URL ngrok prints.

3. **Point the app at your server.** In `Vison_GPT/ContentView.swift`, replace the URL in `ollama(userinput:)` with yours, keeping the `/api/generate` path:

   ```swift
   let url = URL(string: "https://<your-subdomain>.ngrok-free.app/api/generate")!
   ```

   > Running in the visionOS Simulator on the same Mac? You can skip ngrok and use `http://localhost:11434/api/generate`. Plain HTTP may need an App Transport Security exception in `Info.plist`.

4. **Run** — open `Vison_GPT.xcodeproj` in Xcode, pick a Vision Pro simulator or device, and press **Run** (⌘R).

## Known limitations

- The server URL is hard-coded; the ngrok URL committed to the repo has expired, so you must set your own.
- No error handling: if the request fails, the app quietly shows an empty answer.
- The reply only appears after the whole stream finishes (no live typing effect or loading indicator).
- Single prompt and answer — no chat history or conversation context.
- Tests are Xcode placeholders.

## Ideas for next steps

- Move the server URL to a settings screen or config file
- Show the response as it streams in, with a loading state
- Keep conversation history using Ollama's `/api/chat` endpoint
- Display errors to the user
