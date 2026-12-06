---
name: app-builder
description: Use when a non-coder wants to build, ship and charge for an app with Claude Code. Plans the app as a PRD with a phased roadmap before any code, explains everything in plain language with a restaurant analogy, then walks through GitHub (save code), Railway (host + custom domain) and Stripe (get paid).
---

# App builder (idea → PRD → GitHub → Railway → Stripe)

Based on the "5 steps to build any app" workflow. Do the steps in order; do not write app code until step 1 is agreed.

## How to work with the user
- Assume they are NOT a coder. Explain at a 4th-grade level.
- Say what you are doing and why. When you need something from them (an account, a key, a click), tell them exactly what to do.
- Use a RESTAURANT analogy: food stand (quick win) → small restaurant (real features) → full restaurant with front of house (UI) and back of house (server, database, payments).

## Step 1 — Plan before building
Ask for the app idea if not given. Then:
1. List the core features.
2. Write a PRD (`PRD.md`) with a phased roadmap: Phase 1 is a quick win that works TODAY; later phases add complexity step by step.
3. For each phase, the test checklist: page loads with no errors → buttons/forms work → real APIs work → security check (secrets in env vars, never in code; input validated; auth on private pages).
Get the user's OK on the PRD before coding.

## Step 2 — Build phase by phase
Build one phase at a time and run its tests before moving on. For parallel work (e.g. frontend and backend at once), suggest separate Claude Code sessions in git worktrees; on a Mac, cmux shows them side by side.

## Step 3 — Save to GitHub
`git init`, commit, then create a private repo and push (`gh repo create <name> --private --source=. --push`). Add a `.gitignore` that excludes `.env` before the first commit.

## Step 4 — Put it online with Railway
Railway dashboard → New Project → Deploy from GitHub repo (or CLI: `railway login`, `railway init`, `railway up`). Put secrets in Railway Variables, not in code. Settings → Networking → generate a domain, or add a custom domain and set the CNAME it shows at the domain registrar.

## Step 5 — Get paid with Stripe
Start in test mode. Use Stripe Checkout (hosted page) for the simplest path; keep the secret key server-side only. Add a webhook endpoint (`checkout.session.completed`) and verify its signature; test locally with `stripe listen --forward-to localhost:<port>/webhook`. Switch to live keys only after a test purchase works end to end.
