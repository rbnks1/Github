# Claude trainings — what to take, in order

The 7 repos from [STACK.md](STACK.md) are cloned locally under `claude-stack/` (ignored by git; re-clone with
`git clone --depth 1 https://github.com/anthropics/<repo> claude-stack/<repo>`).

## The guide
- [Academy guide skill](.claude/skills/academy-guide/SKILL.md) — how Claude picks Claude Academy courses for you
- [Stack picker skill](.claude/skills/claude-stack-picker/SKILL.md) — which of the 7 repos to start from for a goal
- [Harness refine skill](.claude/skills/harness-refine/SKILL.md) — make Claude Code learn from its own runs (Harness² loop: run, propose, probe, compose, select, reflect); try it on `examples/ledger-demo`
- [Claude Academy resources library](https://academy.claude.com/resources) — searchable list of every course, tutorial and use case

## 1. Claude Academy (official courses, most with certificates)
1. [AI Fluency](https://academy.claude.com/fluency) — start here: working with AI well
2. [Claude](https://academy.claude.com/claude) — the Claude app: projects, artifacts, connectors
3. [Claude Code](https://academy.claude.com/code) — the coding agent
4. [Claude Cowork](https://academy.claude.com/cowork)
5. [Developer platform](https://academy.claude.com/platform) — the API

## 2. Prompt Engineering Interactive Tutorial (do chapters in order)
[Course README](https://github.com/anthropics/prompt-eng-interactive-tutorial) ·
[Google Sheets version](https://docs.google.com/spreadsheets/d/19jzLgRruG9kjUQNKtCg1ZjdD6l6weA6qRXG5zLIAhC8/edit?usp=sharing)

Base: `https://github.com/anthropics/prompt-eng-interactive-tutorial/blob/master/Anthropic%201P/`
0. [How to use this tutorial](https://github.com/anthropics/prompt-eng-interactive-tutorial/blob/master/Anthropic%201P/00_Tutorial_How-To.ipynb)
1. [Basic Prompt Structure](https://github.com/anthropics/prompt-eng-interactive-tutorial/blob/master/Anthropic%201P/01_Basic_Prompt_Structure.ipynb)
2. [Being Clear and Direct](https://github.com/anthropics/prompt-eng-interactive-tutorial/blob/master/Anthropic%201P/02_Being_Clear_and_Direct.ipynb)
3. [Assigning Roles](https://github.com/anthropics/prompt-eng-interactive-tutorial/blob/master/Anthropic%201P/03_Assigning_Roles_Role_Prompting.ipynb)
4. [Separating Data and Instructions](https://github.com/anthropics/prompt-eng-interactive-tutorial/blob/master/Anthropic%201P/04_Separating_Data_and_Instructions.ipynb)
5. [Formatting Output](https://github.com/anthropics/prompt-eng-interactive-tutorial/blob/master/Anthropic%201P/05_Formatting_Output_and_Speaking_for_Claude.ipynb)
6. [Thinking Step by Step](https://github.com/anthropics/prompt-eng-interactive-tutorial/blob/master/Anthropic%201P/06_Precognition_Thinking_Step_by_Step.ipynb)
7. [Few-Shot Examples](https://github.com/anthropics/prompt-eng-interactive-tutorial/blob/master/Anthropic%201P/07_Using_Examples_Few-Shot_Prompting.ipynb)
8. [Avoiding Hallucinations](https://github.com/anthropics/prompt-eng-interactive-tutorial/blob/master/Anthropic%201P/08_Avoiding_Hallucinations.ipynb)
9. [Complex Prompts from Scratch](https://github.com/anthropics/prompt-eng-interactive-tutorial/blob/master/Anthropic%201P/09_Complex_Prompts_from_Scratch.ipynb)
10. Appendix: [Chaining Prompts](https://github.com/anthropics/prompt-eng-interactive-tutorial/blob/master/Anthropic%201P/10.1_Appendix_Chaining%20Prompts.ipynb) · [Tool Use](https://github.com/anthropics/prompt-eng-interactive-tutorial/blob/master/Anthropic%201P/10.2_Appendix_Tool%20Use.ipynb) · [Search & Retrieval](https://github.com/anthropics/prompt-eng-interactive-tutorial/blob/master/Anthropic%201P/10.3_Appendix_Search%20%26%20Retrieval.ipynb)

## 3. Claude API Fundamentals
- [API Fundamentals course](https://github.com/anthropics/courses/tree/master/anthropic_api_fundamentals) (recommended by the cookbooks and quickstarts READMEs)

## 4. Claude Cookbooks (hands-on notebooks)
- [Cookbooks home](https://github.com/anthropics/claude-cookbooks)
- [Tool use](https://github.com/anthropics/claude-cookbooks/tree/main/tool_use)
- [Capabilities: RAG, classification, summarization, text-to-SQL](https://github.com/anthropics/claude-cookbooks/tree/main/capabilities)
- [Claude Agent SDK series (00–08)](https://github.com/anthropics/claude-cookbooks/tree/main/claude_agent_sdk) — start with [00 One-liner research agent](https://github.com/anthropics/claude-cookbooks/blob/main/claude_agent_sdk/00_The_one_liner_research_agent.ipynb)
- [Managed Agents](https://github.com/anthropics/claude-cookbooks/tree/main/managed_agents)
- [Extended thinking](https://github.com/anthropics/claude-cookbooks/tree/main/extended_thinking) · [Evals](https://github.com/anthropics/claude-cookbooks/tree/main/evals) · [Cost optimization](https://github.com/anthropics/claude-cookbooks/tree/main/cost_optimization)

## 5. Build something (reference repos)
- [Claude Code](https://github.com/anthropics/claude-code) + [official docs](https://code.claude.com/docs/en/overview)
- [Claude Quickstarts](https://github.com/anthropics/claude-quickstarts) — support agent, financial analyst, computer use
- [Skills](https://github.com/anthropics/skills) — start from [template](https://github.com/anthropics/skills/tree/main/template)
- [Official plugins](https://github.com/anthropics/claude-plugins-official/tree/main/plugins)
- [Knowledge-work plugins](https://github.com/anthropics/knowledge-work-plugins) — sales, finance, legal, marketing, data…
