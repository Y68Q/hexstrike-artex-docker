<div align="center">

<img src="assets/hexstrike-logo.png" alt="HexStrike AI Logo" width="220" style="margin-bottom: 20px;"/>

# HexStrike AI MCP Agents v6.0
### AI-Powered MCP Cybersecurity Automation Platform, ARTEX-ready fork

[![Python](https://img.shields.io/badge/Python-3.8%2B-blue.svg)](https://www.python.org/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Security](https://img.shields.io/badge/Security-Penetration%20Testing-red.svg)](https://github.com/0x4m4/hexstrike-ai)
[![MCP](https://img.shields.io/badge/MCP-Compatible-purple.svg)](https://github.com/0x4m4/hexstrike-ai)
[![Fork](https://img.shields.io/badge/Fork%20of-0x4m4%2Fhexstrike--ai-blue.svg)](https://github.com/0x4m4/hexstrike-ai)

**A fixed, ARTEX-integrated fork of HexStrike AI** — original project by
[OTT Cybersecurity LLC](https://overthetop.ae/), MIT licensed.

</div>

---

# HexStrike AI, fixed for ARTEX integration

A working fork of [0x4m4/hexstrike-ai](https://github.com/0x4m4/hexstrike-ai) (MIT licensed),
with the Docker build and dependency chain fixed, plus native HTTP MCP support added so it
works with ARTEX or any MCP client requiring HTTP/SSE transport instead of stdio.

Full original project documentation: [README-original-hexstrike.md](README-original-hexstrike.md)

## Why this fork exists

Stock HexStrike's Docker build has several real, reproducible problems that block a clean
build and block MCP integration with sandboxed agent frameworks like ARTEX. This fork fixes
all of them, documented below with the actual errors encountered and why each fix works.

## Issues faced, and what each fix actually solves

### 1. MCP server only supports stdio transport, ARTEX blocks stdio entirely

**Problem:** `hexstrike_mcp.py` is built on the official MCP Python SDK's `FastMCP` class,
which defaults to stdio transport. ARTEX (and other sandboxed agent frameworks) refuse to
start stdio MCP servers when running with `ARTEX_SANDBOX=required`, since a stdio server
runs as a trusted local subprocess with no isolation boundary. Connecting failed with:
`stdio MCP servers are not started on the panel while ARTEX_SANDBOX=required`.

**Fix:** Patched `FastMCP("hexstrike-ai-mcp")` to `FastMCP("hexstrike-ai-mcp", host="0.0.0.0",
port=8889)`, and `mcp.run()` to `mcp.run(transport="streamable-http")`. HexStrike now speaks
standard MCP over HTTP, confirmed via a full JSON-RPC handshake.

### 2. `angr==10.0.8` and `mitmproxy` have an unsolvable dependency conflict

**Problem:** `angr 10.0.8` requires `protobuf>=6.33.0`. Every version of `mitmproxy` below
12.x caps protobuf below that. Pip's resolver fails with `ResolutionImpossible`, a genuine
incompatibility between the two projects' release timelines, not a bad version pin.

**Fix:** Bumped `mitmproxy` to `>=12.0.0,<13.0.0` (dropped the protobuf ceiling entirely),
and `bcrypt` to `5.0.0` to satisfy mitmproxy 12.x's own new requirement.

### 3. `psutil` pin too old for `angr 10.x`

**Problem:** `angr 10.0.8` requires `psutil>=7.0.0`, the original pin was `psutil<6.0.0`.

**Fix:** Pin updated to `psutil>=7.0.0,<8.0.0`.

### 4. `outguess` isn't in Kali's current apt repos

**Problem:** `apt-get install outguess` fails outright under `kali-rolling`, dropped from
Kali's repos at some point.

**Fix:** Compiled from source directly in the Dockerfile.

### 5. Ghidra wasn't installed, despite HexStrike's own code expecting it

**Problem:** `hexstrike_server.py` has a real, working Flask route (`/api/tools/ghidra`)
that shells out to `analyzeHeadless`, but the Dockerfile never installed Ghidra at all.

**Fix:** Ghidra 12.2 installed (matches this image's JDK 25 runtime, Ghidra 12.2 specifically
requires JDK 25). `analyzeHeadless` symlinked onto PATH.

### 6. A real upstream bug in `execute_command()`

**Problem:** Several tool routes, Ghidra included, call `execute_command(command,
timeout=analysis_timeout)`, but `execute_command()` never accepted a `timeout` keyword
argument, even though the underlying `EnhancedCommandExecutor` fully supports it. Every
route passing a timeout failed with: `execute_command() got an unexpected keyword argument 'timeout'`.

**Fix:** Added the missing parameter, passed through properly, default behavior preserved
for callers that don't pass one.

### 7. Container never auto-started the MCP bridge

**Problem:** Manual `docker exec` needed every restart, no persistence across reboots.

**Fix:** `docker-compose.yml`'s `command:` launches both `hexstrike_server.py` and
`hexstrike_mcp.py` together on every `docker compose up -d`, with `restart: unless-stopped`.

## Tools added beyond stock HexStrike

`paramspider`, `volatility3` (as `vol`), `arjun`, `impacket`, `hakrawler`, `bbot`, `kismet`,
`autopsy`, `scalpel`, `bulk_extractor`, `whatweb`, `wafw00f`, `sslscan`, `proxychains4`,
`crunch`, `cewl`, `seclists`, `exploitdb`, Ghidra 12.2.

## Setup

\`\`\`bash
git clone https://github.com/Y68Q/hexstrike-artex-docker.git
cd hexstrike-artex-docker
cp .env.example .env   # fill in your own API keys
docker compose build
docker compose up -d
\`\`\`

## Connecting to ARTEX

System → MCP → add an HTTP/SSE server, URL: \`http://<your-docker-gateway-ip>:8889/mcp\`


## Browser MCP (Playwright)

A separate `playwright-mcp` service runs Microsoft's Playwright MCP server on port 8931,
giving ARTEX a real, interactive headless browser for verifying JavaScript-dependent
findings like DOM-based XSS, which `curl` and static analysis alone can't catch.

In ARTEX's System → MCP panel, add an HTTP/SSE server pointing to:
`http://<your-docker-gateway-ip>:8931/mcp`

This runs as its own lightweight container (`node:20-slim`) rather than being bundled into
the HexStrike container, since it needs to survive independently and keeps concerns separated.

## Known limitations

- Ghidra's bundled XML export script (\`ExportXml.java\`) isn't present in Ghidra 12.2;
  core headless analysis works fine without it, XML-formatted output specifically does not.
- \`ropper\` is intentionally excluded, its \`filebytes\` dependency references \`ast.Str\`,
  removed from Python in versions newer than this image's Python 3.14 runtime. \`ROPgadget\`
  is included and covers the same core use case.

---

Based on [HexStrike AI](https://github.com/0x4m4/hexstrike-ai) by OTT Cybersecurity LLC
(MIT License). Full original documentation preserved in
[README-original-hexstrike.md](README-original-hexstrike.md).
