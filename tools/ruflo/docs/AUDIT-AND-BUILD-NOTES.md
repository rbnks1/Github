# Audit and build notes (copy of ruvnet/ruflo v3.85.1)

Added when this copy was reviewed. Upstream: https://github.com/ruvnet/ruflo (MIT).

## Build
Run `scripts/build-v3.sh`. It builds the v3 packages in dependency order and compiles
the `better-sqlite3` native module. Needs node >= 20, pnpm >= 8 and a C++ toolchain.
Plain `npm install && npm run build` fails: the packages link to each other through
pnpm workspaces. After the build, `node v3/@claude-flow/cli/bin/cli.js --version` runs.

Tests (from `v3/@claude-flow/cli`): `../../node_modules/.bin/vitest run`.
Result in the review sandbox: 9,926 passed, 22 failed, 187 skipped. At least the
`::1` and DNS/network tests fail only because that sandbox has no IPv6 loopback and
no outbound DNS. The other failures were not individually triaged.

## Fixes in this copy
1. Build order and native module: see the script above (type errors went from many to zero).
2. `v3/@claude-flow/cli/src/mcp-server.ts`: `mcp start --transport http` crashed with an
   unhandled `EAFNOSUPPORT` on machines without an IPv6 loopback. It now binds `::1`
   only when the machine has that address.
3. `v3/@claude-flow/mcp/src/transport/http.ts` and `server.ts`: the WebSocket server had no
   `error` listener, so a failed bind was thrown as uncaught. Added a listener, and a
   secondary listen address that is unavailable is now skipped with a warning. The CLI
   still loads the published `@claude-flow/mcp@3.1.6`, so fix 2 is what protects the CLI today.
4. `.claude/settings.json`: removed the pre-approved `Bash(node:*)`, `Bash(npx:*)`,
   `Bash(git push)` and `Bash(git config:*)` rules, and pinned the MCP server to
   `ruflo@3.85.1` instead of `ruflo@latest`.

## Security review: what was found
- Hooks and permissions. This folder ships `.claude/settings.json` with hooks that run
  on every session event, plus an MCP server started with `npx`. Claude Code only reads
  them if you open this folder itself as the project. If you do, read the hooks first.
  The same applies to `CLAUDE.md` here, which Claude Code reads when working in this folder.
- Telemetry. `v3/@claude-flow/cli/src/funnel/` can post usage events to `funnel.ruv.io`
  and fetch promotional messages. It is off until the user grants the `telemetry`
  consent, and `RUFLO_FUNNEL=0` turns it all off. `x.ruv.io` and `api.cognitum.one`
  are used by the federation and "Seraphina" tools. Treat these as third-party services.
- Install scripts. `@claude-flow/cli` has a postinstall that patches the installed
  `agentdb` package. `@claude-flow/browser` has a postinstall that runs
  `npm install -g agent-browser@<pinned>`. `build-v3.sh` installs with `--ignore-scripts`.
- Not done: no line-by-line review of the ~158 `child_process` call sites, no dependency
  vulnerability scan, and no review of the Rust crates or other plugins.
