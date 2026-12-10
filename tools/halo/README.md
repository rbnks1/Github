# Halo

Hold a key, ask out loud, and an AI that can see your screen answers: spoken back to you, with dashboards in a floating panel and arrows and diagrams drawn right on top of whatever you're looking at.

Halo is a small native macOS menu-bar app powered by Claude (Opus 5.5) with live web search.

## What it does

- **Push to talk** — hold **⌥ Space**, speak, let go. macOS speech recognition transcribes you (on-device when available).
- **Sees your screen** — a screenshot of the display under your pointer is taken the moment you press the key, so "which of these…" and "what does this mean" work.
- **Researches** — Claude searches the web for anything current (prices, news, what people are saying).
- **Builds the answer in front of you** — dashboards, tables, charts and explainers open in a floating panel.
- **Points and draws** — Claude can put a pulsing marker on something on your screen or draw arrows, circles, labels and little diagrams over it. Press **Esc** to clear them.
- **Talks back** — a short spoken answer plus a caption at the bottom of the screen.

Example asks:
- "Find five tech stocks people are talking about and make me a dashboard of what Reddit and X are saying."
- "Which one of these looks the most overhyped?" (with a page of stocks open)
- "Explain what P/E ratio means and draw it on my screen."

## Install

Requires macOS 14+ and Xcode or the Command Line Tools (Swift 5.10+). `swift build` also works if you prefer SwiftPM.

```sh
git clone https://github.com/rbnks1/Github.git
cd Github/tools/halo
./scripts/install.sh
```

This builds `Halo.app`, copies it to `~/Applications`, and launches it. Look for the ◎ icon in the menu bar.

On first launch, give Halo:
1. **Your Anthropic API key** — it asks for one, or use the menu → *Set Anthropic API Key…* (create one at console.anthropic.com → API Keys). It's stored in your Keychain. `ANTHROPIC_API_KEY` in the environment also works.
2. **Microphone** and **Speech Recognition** — macOS prompts for these.
3. **Screen Recording** — System Settings → Privacy & Security → Screen & System Audio Recording → enable Halo, then quit and reopen Halo. (The menu has a shortcut.)

The build is ad-hoc signed, so macOS asks for Screen Recording again after each rebuild.

## Check it

```sh
~/Applications/Halo.app/Contents/MacOS/Halo --selftest          # offline checks
~/Applications/Halo.app/Contents/MacOS/Halo --selftest --live   # also makes one tiny Claude API call
```

No microphone handy? Use the menu → *Ask by Typing…*.

## Settings

```sh
defaults write com.rbnks1.halo HaloModel claude-sonnet-5-5   # default: claude-opus-5-5
defaults write com.rbnks1.halo HaloEffort low                # low | medium (default) | high
defaults write com.rbnks1.halo HaloSpeak -bool false         # caption only, no voice
```

## How it works

| Piece | File |
|---|---|
| Global push-to-talk hotkey (Carbon, no Accessibility permission needed) | `Sources/Halo/HotKey.swift` |
| Speech-to-text (`SFSpeechRecognizer`) | `Sources/Halo/SpeechInput.swift` |
| Screenshot (ScreenCaptureKit), sized to exactly what Claude sees so coordinates map 1:1 | `Sources/Halo/ScreenCapture.swift` |
| Claude Messages API + tool loop (`web_search`, `show_panel`, `point_at`, `draw_on_screen`) | `Sources/Halo/ClaudeAgent.swift` |
| Panel, on-screen drawing layer, caption | `Sources/Halo/Overlays.swift` |

Each question is a fresh conversation: your voice transcript and one screenshot go to the Anthropic API; nothing else leaves your Mac.

## License

MIT
