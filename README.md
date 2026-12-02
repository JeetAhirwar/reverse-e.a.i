# reverse-e.a.i

Setup for **REA — Reverse Engineer Anything** MCP server.

- Upstream project: https://github.com/morluto/rea
- Website / docs: https://rea.tools/
- npm package: https://www.npmjs.com/package/rea-agents

REA gives an AI agent (Claude Code, Codex, Cursor, OpenCode, etc.) MCP tools to
inspect native binaries, JavaScript/Electron apps, .NET assemblies, Android apps,
firmware and websites — locally, with evidence for each finding.

## Requirements

- Node.js `^22.23.4 || ^24.22.1 || >=26.12.1` (check with `node --version`)
- npm (ships with Node)
- Optional, for native decompilation: Hopper, Ghidra, IDA or Kuna

> REA 7.x rejects older Node versions such as 22.23.1. Upgrade Node first.

## Quick start (recommended)

From this folder, run the guided setup and pick your agent when prompted:

```bash
npx rea-agents@latest setup
```

Setup previews every change and asks for approval before writing configuration.
Then restart the agent. This is the only step needed for a normal install; it
writes the MCP registration and the bundled investigation skill for you.

On Windows there is a helper that validates Node first:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
# scope it to one agent, or only preview the plan:
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Client opencode
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Client opencode -DryRun
```

## Verified on this machine

- REA `7.0.0` installed globally with Node `24.23.0`
- Registered with OpenCode at `~/.config/opencode/opencode.json` as MCP server `rea`
- Skill installed at `~/.agents/skills/reverse-engineer-anything`
- `rea doctor --client opencode --json` → `healthy: true`

The registration launches the installed package directly instead of `npx`, so
it does not resolve a package on every start:

```json
{
  "type": "local",
  "command": [
    "C:\\Users\\<you>\\AppData\\Local\\Programs\\node-v24.23.0\\node.exe",
    "C:\\Users\\<you>\\AppData\\Local\\Programs\\node-v24.23.0\\node_modules\\rea-agents\\scripts\\rea.mjs",
    "mcp"
  ]
}
```

## Manual MCP registration

If you prefer to register by hand, this repo ships [`mcp.json`](./mcp.json):

```json
{
  "mcpServers": {
    "rea": {
      "command": "npx",
      "args": ["-y", "rea-agents@7.0.0", "mcp"]
    }
  }
}
```

Merge that `rea` entry into your agent's MCP config, or point the agent at this
file. For OpenCode, for example, add it to `opencode.json` under `mcp`.
For clients that only accept a launcher command, the equivalent is:

```bash
npx -y rea-agents@latest mcp
```

## Verify

```bash
npx rea-agents@latest doctor --json
```

To check one agent registration only:

```bash
npx rea-agents@latest doctor --client opencode --json
```

Replace `opencode` with `claude_code`, `codex`, `cursor`, etc.

## Use without MCP (CLI only)

```bash
# Inspect an extracted JavaScript/Electron app directory or ASAR
npx -y rea-agents@latest analyze-javascript-application /absolute/path/to/app --json
```

Install the `rea` command globally if you want it on `PATH`:

```bash
npm install --global rea-agents
rea --help
```

## Updating

```bash
npx rea-agents@latest setup   # or, for a global install:
rea update
```

## Uninstall

```bash
npx rea-agents@latest uninstall
```

This removes only REA-owned registrations and skills. Add `--purge-data` to also
remove REA cache/state; Hopper and other tools are preserved.

## Notes

- Analysis runs locally; REA does not upload your apps.
- Use REA only on software you own or are authorized to examine.
- `mcp.json` in this repo is a convenience copy of the upstream client config,
  pinned to `7.0.0`; bump the pin (or use `@latest`) when updating.
- See `DISCLAIMER` / upstream `DISCLAIMER.md` for responsible-use guidance.
