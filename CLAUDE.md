# Claude learning stack

Open these only when a request is about learning or choosing Claude tools:

- `TRAININGS.md` — ordered list of trainings (Claude Academy, prompt engineering tutorial, API course, cookbooks).
- `STACK.md` + `.claude/skills/claude-stack-picker` — which of Anthropic's 7 repos fits a goal.
- `.claude/skills/` — 5 skills not installed globally: `academy-guide`, `app-builder`, `claude-stack-picker`, `discernment-nudge`, `webapp-testing`. Other Anthropic skills (pdf, docx, claude-api, …) come from the global install.
- `claude-stack/` — local clones of the 7 repos (git-ignored). If missing, clone before using:
  `for r in claude-code skills claude-plugins-official claude-cookbooks claude-quickstarts prompt-eng-interactive-tutorial knowledge-work-plugins; do git clone -q --depth 1 https://github.com/anthropics/$r claude-stack/$r; done`
- `APP_BUILDER.md` + `.claude/skills/app-builder` — idea → PRD → Claude Code → GitHub → Railway → Stripe, for non-coders.
