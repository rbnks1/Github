# RunPod GPUs for Claude Code

Connects Claude Code to [RunPod](https://www.runpod.io) through RunPod's official MCP server
([runpod/runpod-mcp](https://github.com/runpod/runpod-mcp), Apache 2.0), so Claude can rent GPUs
(H100, RTX Pro 6000, …) by the hour for Blender renders, model training or hosting a model.
Source: [Ben Kimball's reel](https://www.instagram.com/reel/Dgt1a7qg1vW/).

## Install

```bash
bash tools/runpod/setup.sh
```

Then, in Claude Code, run `/mcp`, choose **runpod** and sign in. That's it.

Other ways (both need an API key from runpod.io > Settings > API Keys):

| Command | What it does |
|---|---|
| `RUNPOD_API_KEY=… bash tools/runpod/setup.sh --key` | Hosted server, key sent as a header. No browser; good for CI. |
| `RUNPOD_API_KEY=… bash tools/runpod/setup.sh --local` | Builds the server from source and runs it on your machine. |

Never commit your key: this repo is public.

## Try it

- "What GPUs does RunPod have free right now, and what do they cost per hour?"
- "Start a pod with one RTX 4090 and the Blender template, render `scene.blend`, then stop the pod."
- "Deploy Llama on a serverless endpoint and give me the URL."

## Costs

Pods bill by the second while they run, including idle time. Ask Claude to **stop or terminate the pod when the job is done**,
and check runpod.io > Billing. Set a spend limit there before your first run.

## Verified (2026-12-09)

- Built from source (v6.1.0): `pnpm build` passes, 668/668 tests pass.
- Started over stdio; it answers MCP and lists 147 tools (pods, serverless endpoints, GPU capacity, templates, volumes, docs).
- `claude plugin install runpod@runpod` installs and registers `https://mcp.runpod.io/`, waiting for sign-in.
