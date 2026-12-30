# opencode-local-setup

<img src="assets/icon.png" alt="opencode-local-setup icon" width="96" align="right">

One-shot setup that makes [OpenCode](https://opencode.ai) - and
[Cursor](https://cursor.com)'s agent - use **local AI models** (Ollama by
default, LM Studio or any other local runtime). It detects your hardware,
installs and tunes Ollama, picks a model that fits, writes valid
OpenCode/Cursor configuration, and proves the model can run a real shell command.

- **Local only** - no cloud providers and no API keys are ever read or
  written. Everything runs on your machine.
- **Ollama gets real computer access** - the generated OpenCode agent and the
  MCP server for other apps expose `run`, `read_file`, `write_file`, `edit_file`
  and `list_dir`, so the local model can actually execute commands.
- **Cursor** is pointed at the same local model and gets the same MCP tools.
- **Windows 11** (and 10), Linux, macOS and **ChromeOS** (the Linux container on
  Chromebooks) are supported. `--update` (or `script.update`) installs the newest
  GitHub release, `--uninstall` puts everything back, and Linux users can install
  the `.deb` with `sudo apt install`.
- **`--menu`** can also install **LM Studio**, a lighter local runtime, and the
  setup can configure **Skydive** (its CLI plus this machine's tools).

> **Heads-up:** this runs a local AI model on your computer. CPU/GPU usage can
> spike, the machine may get hot, and your fans may get loud - that is normal.

## Download prebuilt binaries

Every push to `main` automatically builds and publishes a new GitHub Release with:

| Platform | Architecture | File |
| --- | --- | --- |
| Linux | x86_64 (glibc 2.31+) | `opencode-local-setup-linux-x86_64.tar.gz` |
| Linux | arm64 / aarch64 (Raspberry Pi OS 64-bit) | `opencode-local-setup-linux-arm64.tar.gz` |
| Windows | x86_64 | `opencode-local-setup-windows-x86_64.zip` |
| macOS 15 | Intel | `opencode-local-setup-macos-15-intel.tar.gz` |
| macOS 15 | Apple Silicon | `opencode-local-setup-macos-15-arm64.tar.gz` |
| macOS 26 | Intel | `opencode-local-setup-macos-26-intel.tar.gz` |
| macOS 26 | Apple Silicon | `opencode-local-setup-macos-26-arm64.tar.gz` |
| Debian/Ubuntu | any | `opencode-local-setup_<version>_all.deb` |
| Any | any | `opencode-local-setup.py` (run from source, no dependencies) |
| Windows | any | `opencode-local-setup.cmd` (double-click launcher for the `.py`, no binary) |

Each archive has a matching `.sha256` file. Raw executables are attached too
(`opencode-local-setup-linux-x86_64`, `opencode-local-setup-macos-15-arm64`,
...), so you can download the binary directly without extracting an archive.
Windows deliberately ships **no bare `.exe`** - see *Windows Defender* below.
Get the latest release here:

**https://github.com/UsualGothubGeek92735/opencode-local-setup/releases/latest**

Linux binaries are built on Debian 11 against glibc 2.31, so they launch on
Debian 11+, Ubuntu 20.04+, Raspberry Pi OS Bullseye/Bookworm, Fedora 32+ and most
other glibc-based distributions. Check `uname -m` to pick the right file:
`x86_64` -> `linux-x86_64`, `aarch64` / `arm64` -> `linux-arm64`. Alpine and
other musl-only systems, 32-bit Raspberry Pi OS, and any other architecture
without a prebuilt binary should run `opencode-local-setup.py` from source.

### Linux / macOS

```bash
tar -xzf opencode-local-setup-linux-x86_64.tar.gz   # arm64: -linux-arm64.tar.gz
chmod +x opencode-local-setup
./opencode-local-setup
```

Verify the download first:

```bash
sha256sum -c opencode-local-setup-linux-x86_64.sha256
# macOS: shasum -a 256 -c opencode-local-setup-macos-15-arm64.sha256
```

macOS builds are unsigned. If Gatekeeper blocks one:

```bash
xattr -d com.apple.quarantine opencode-local-setup
```

or right-click the file and choose **Open**.

### Raspberry Pi OS

Pick the image that matches your Pi (64-bit is the default download from
raspberrypi.com):

```bash
# Raspberry Pi OS 64-bit - native arm64 binary
tar -xzf opencode-local-setup-linux-arm64.tar.gz
chmod +x opencode-local-setup
./opencode-local-setup
```

There is no 32-bit ARM binary (PyInstaller no longer ships an armv7
bootloader), so on Raspberry Pi OS **Legacy / 32-bit** - and on any other
machine whose `uname -m` has no matching archive - run the script directly.
It needs nothing but Python 3.7+, which every Raspberry Pi OS release ships:

```bash
curl -fsSL -o opencode-local-setup.py \
  https://github.com/UsualGothubGeek92735/opencode-local-setup/releases/latest/download/opencode-local-setup.py
chmod +x opencode-local-setup.py
./opencode-local-setup.py
```

Both paths do exactly the same thing: detect the hardware, install/start a
local runtime, pick a model that fits the Pi's RAM, tune it, and write the
OpenCode config.

### Windows

Two ways to run it - both do exactly the same thing.

**Recommended: no binary at all.** Nothing for an antivirus to scan as an
executable:

1. Download `opencode-local-setup.py` **and** `opencode-local-setup.cmd`
   from the release page into the same folder.
2. Double-click `opencode-local-setup.cmd`. It starts the script with your
   installed Python (`py -3`, then `python`) and prints an install command
   if Python is missing.

**Or the prebuilt program:**

1. Extract `opencode-local-setup-windows-x86_64.zip`.
2. Run `opencode-local-setup\opencode-local-setup.exe`.
3. Verify it first with
   `Get-FileHash .\opencode-local-setup-windows-x86_64.zip -Algorithm SHA256`
   and compare against the `.sha256` file.

### Windows Defender / SmartScreen

Microsoft Defender has reported this program as a threat. It is a false
positive, and the Windows build was changed because of it:

- **The bare `.exe` is no longer published.** A PyInstaller `--onefile`
  program is a self-extracting payload, which Defender's machine-learning
  models classify as a packer - and an unsigned exe has no download
  reputation to fall back on. Windows now ships `--onedir`, i.e. ordinary
  files next to the launcher, inside the zip.
- **`opencode-local-setup.cmd` + `opencode-local-setup.py` contains no
  compiled code at all**, so a scanner has nothing to misread. Use that route
  if a policy blocks the zip.

Verify a download before running it - compare the hash with the `.sha256`
file from the same release:

```powershell
Get-FileHash .\opencode-local-setup-windows-x86_64.zip -Algorithm SHA256
Get-Content  .\opencode-local-setup-windows-x86_64.sha256
```

To allow a file you have verified: **Windows Security -> Virus & threat
protection -> Protection history -> the entry -> Actions -> Allow**. To have
Microsoft analyse it (this is how false positives get removed for everyone):
https://www.microsoft.com/wdsi/filesubmission

### Windows 11

Windows 11 is fully supported (Windows 10 too). The script:

- uses PowerShell/CIM instead of `wmic`, which Windows 11 no longer ships by default;
- decodes command output as UTF-8 instead of the legacy console code page;
- writes user environment variables with `[Environment]::SetEnvironmentVariable`
  instead of `setx` (which silently truncates `PATH` at 1024 characters);
- configures both `%USERPROFILE%\.config\opencode` and `%APPDATA%\opencode`;
- detects Windows 11 by build number (>= 22000) and warns on unsupported versions
  or on Windows on ARM, where Ollama support varies.

### Chromebook / ChromeOS

Chromebooks run Linux apps in a container ("Crostini"), so everything happens
inside that Linux environment:

1. Enable **Settings -> About ChromeOS -> Developers -> Linux development environment**.
2. Open the **Linux** terminal and run the script (the arm64 binary on ARM
   Chromebooks, x86_64 on Intel ones, or the `.py` file directly).
3. The script detects ChromeOS, reports it in the hardware table, and skips GPU
   acceleration because the container has no GPU compute access.
4. If the official Ollama installer cannot create a service, the script falls
   back to a user-space install in `~/.local` and keeps Ollama running from your
   shell profile - no systemd required.

Disk space in the Linux container is limited (10 GB by default). Enlarge it in
ChromeOS settings before pulling large models; the script warns when free space
is low. ChromeOS Chrome cannot load the generated browser extension - use
[Page Assist](https://github.com/n4ze3m/page-assist) from the Chrome Web Store
on ChromeOS instead.

### Debian / Ubuntu package

Build or download `opencode-local-setup_<version>_all.deb`, then:

```bash
sudo apt install ./opencode-local-setup_0.2.0_all.deb
opencode-local-setup
```

The package installs `/usr/bin/opencode-local-setup` and depends on `python3`.
Because apt manages that copy, `--update` tells you to use apt instead.

To get updates with apt, build the small local repository and add it once:

```bash
./packaging/build-deb.sh
./packaging/make-apt-repo.sh
sudo cp dist/apt/sources.list /etc/apt/sources.list.d/opencode-local-setup.list
sudo apt update
sudo apt install opencode-local-setup
```

Later, after a newer `.deb` is published in that repository:

```bash
sudo apt update && sudo apt upgrade opencode-local-setup
```

(`apt update` only refreshes the package index; `apt upgrade` installs the new
version.) Remove it with `sudo apt remove opencode-local-setup`.

## Quick start

```bash
# Auto-detect Ollama, install/start it, pick a model, and configure OpenCode
./opencode-local-setup

# See what is available on this machine
./opencode-local-setup --list-backends

# Force a specific Ollama model
./opencode-local-setup --backend ollama --model qwen2.5:1.5b

# Configure Cursor too (uses the same local Ollama model)
./opencode-local-setup --target both

# Interactive menu: set up, update, install LM Studio, delete/restore, repair
./opencode-local-setup --menu

# Update to the newest GitHub release (or run: script.update)
./opencode-local-setup script.update

# Preview without changing anything
./opencode-local-setup --dry-run
```

## Companion app

There is a desktop control panel with these settings in a separate repo:
**[opencode-local-setup-companion](https://github.com/UsualGothubGeek92735/opencode-local-setup-companion)**

It provides slow mode, tiny mode (off by default), a target picker, and
automatic repair: if the setup script is broken, the companion reinstalls the
latest GitHub release for you.

## Supported backends

This build uses **local runtimes only**:

| ID | Runtime |
| --- | --- |
| `ollama` | Ollama (installed, tuned and used automatically) |
| `lmstudio` | LM Studio (install from `--menu`; OpenAI-compatible server on port 1234) |
| `llamacpp` | llama.cpp (`llama-server`) |
| `localai` | LocalAI |
| `jan` | Jan |
| `vllm` | vLLM |
| `koboldcpp` | KoboldCpp |
| `textgen` | Text Generation WebUI (oobabooga) |

No cloud providers are configured and no API keys are read or written.
`--list-backends` shows what is available on your machine. If several runtimes
are installed, the script prefers a server that is already answering, then
Ollama, then the others.

## How model selection works

The script reads CPU threads, RAM, swap, disk, and GPU/acceleration, then estimates
generation speed and time-to-first-token. It picks the largest model that fits the
machine and is expected to be usable, and falls back to smaller models when tool
calling fails. `--model` always overrides the automatic choice.

Local models are judged as `GOOD`, `USABLE`, `SLOW`, or `NOT RECOMMENDED` for
this machine's CPU/GPU.

## Options

| Option | Meaning |
| --- | --- |
| `--backend NAME` | Force a local backend (`ollama`, `lmstudio`, `llamacpp`, ...) |
| `--list-backends` | List what is available on this machine, then exit |
| `--local-only` | Accepted for compatibility (always on) |
| `--model TAG` | Override the automatically picked model |
| `--base-url URL` | Ignored (local runtimes only) |
| `--api-key-env VAR` | Ignored (local runtimes only) |
| `--context N` | Override context length |
| `--output N` | Override maximum output tokens |
| `--target T` | `auto` (default), `all`, or a comma list of apps (see below) |
| `--claude-mode` | `auto` (default): `claude` stays regular, `claude-local` is local; `local`: both local; `regular`: no local model for Claude Code |
| `--menu` | Choose interactively: set up, update, install, delete, fix |
| `--resume` | Continue an interrupted setup where it stopped |
| `--choose-apps` | Pick which AI apps to use; install missing ones |
| `--doctor` | Check and repair Ollama/configs/partial files, then exit |
| `--quick` | Finish fast: skip the self-test and Ollama service tuning |
| `--clean` | Remove known-safe caches and vacuum apt/journal logs |
| `--prune` | Remove Ollama models other than the chosen one |
| `--no-test` | Skip the live tool-call self-test |
| `--no-fallback` | Do not try alternate Ollama models if tools fail |
| `--install` | Copy this script/binary to a stable location on PATH |
| `--uninstall` / `--delete` | Remove the script and undo the generated setup |
| `--update` | Download and install the newest GitHub release |
| `--check-update` | Check GitHub for a newer release and exit |
| `--auto-update` | Install a continuous background updater (enabled by default) |
| `--no-auto-update` | Disable and remove the background updater |
| `--interval N` | Background updater poll interval in seconds (default 900) |
| `--self-test` | Prove the local model really executes commands (and auto-fix) |
| `--dry-run` | Print actions without changing anything |
| `-y`, `--yes` | Assume yes for prompts |

## What it writes

- OpenCode config at `~/.config/opencode/opencode.jsonc` (backed up before changes).
  It registers **every installed local model** (with context size and tool
  support) so the OpenCode model picker can offer all of them, not only the
  model this run picked.
- A `run` plugin for OpenCode 1.x at `~/.config/opencode/plugin/local-run.js`
  and for OpenCode 2.x at `~/.config/opencode/plugins/local-run/index.js`, giving
  small local models a reliable shell-command tool outside Code Mode. It also
  starts a loopback tool-call guard on the port just below the local API
  (e.g. `11433` for Ollama's `11434`); OpenCode's provider points at that guard
  so raw JSON tool calls from 1.5B models execute instead of printing as text.
- Broad `permissions` (`*:*:allow`, including `external_directory`) so the
  agent runs commands and edits files on its own instead of pasting code and
  asking you to run it. Only catastrophic commands (root wipe / fork bomb) are
  still refused, inside the tool itself.
- When Cursor is installed (or with `--target cursor`/`both`): `~/.cursor/mcp.json`
  registers the `local-run` MCP server, and `~/.cursor/opencode-local-setup.md`
  records the local base URL, key and model to enable in Cursor's Models settings.
- Ollama tuning for low-memory CPUs: context size, quantized KV cache, one slot.
- Where systemd is absent (ChromeOS, some minimal Linux): an Ollama autostart
  block in `~/.profile` and `~/.bashrc`, so Ollama - and therefore the local
  models in the picker - come back after a reboot.
- After writing the config the script runs `opencode reload` and verifies the
  model shows up in `opencode models`, printing the exact fix if it does not.
- No API keys are read or written anywhere.

## Cursor

Cursor is pointed at your local model (Ollama by default) - never a
Cursor-hosted or cloud model:

1. The script registers a `local-run` MCP server in `~/.cursor/mcp.json`.
2. It writes `~/.cursor/opencode-local-setup.md` with the exact values.
3. In Cursor: **Settings -> Models**, enable the OpenAI-compatible override and
   enter the Base URL, API key and model name this script picked (Ollama uses
   `http://127.0.0.1:11434/v1` with key `ollama`).
4. **Settings -> Tools & MCP**, enable `local-run`, then restart Cursor.

The local model can now call `run` (shell), `read_file`, `write_file`,
`edit_file` and `list_dir` - the same kind of computer access Cursor's own agent
has - without Cursor model credits. `--target cursor` configures only Cursor;
`--target both` configures OpenCode and Cursor.

No Cursor version or model name is hardcoded: the config is merged into
whatever is already in `mcp.json` (both the `mcpServers` and newer `servers`
keys are understood) and the model is reached through the standard
OpenAI-compatible endpoint. That keeps it working across Cursor updates and
newer agents/models (Grok Build, Composer, and future releases).

## Other AI apps

`--target` accepts `all` or a comma list of apps. Every app is pointed at the
same local model (Ollama by default) - no cloud keys are involved:

| App id | What is written |
| --- | --- |
| `opencode` | `~/.config/opencode/opencode.jsonc` + the `run` plugin |
| `cursor` | `~/.cursor/mcp.json` + `~/.cursor/opencode-local-setup.md` |
| `windsurf` | `~/.codeium/windsurf/mcp_config.json` (`local-run` MCP tools) |
| `zed` | `~/.config/zed/settings.json` (Ollama API URL) |
| `continue` | `~/.continue/config.json` (OpenAI-compatible Ollama model) |
| `aider` | `~/.aider.conf.yml` (OpenAI-compatible Ollama model) |
| `vscode` | VS Code `settings.json` (Cline pointed at Ollama) |
| `gemini` | `~/.gemini/settings.json` (`local-run` MCP tools) |
| `claude` | `~/.claude.json` (MCP tools) + `~/.claude/settings.json` (local model) |
| `openclaw` | `~/.openclaw/openclaw.json` (`local-run` MCP tools) |
| `antigravity` | `~/.antigravity/mcp.json` (`local-run` MCP tools) |
| `deepseek` | Note only: DeepSeek apps are cloud; use a DeepSeek model through Ollama |
| `base44` | Web AI profile (`~/.config/opencode-local-setup/web-ai.json`) |
| `web` | Web AI profile for Open WebUI, LibreChat, LobeChat, Chatbox, ... |
| `terminal` | `~/.config/opencode-local-setup/terminal-ai.sh` (`.ps1` on Windows) |
| `skydive` | Skydive CLI check + instructions for `skydive import` and `--share-machine` |
| `codex` | `~/.codex/config.toml` (`local-run` MCP tools) |
| `crush` | `~/.config/crush/crush.json` (`local-run` MCP tools) |
| `browser` | A Chromium extension + launchers that talk to local Ollama |

**Claude Code keeps your regular Claude *and* runs on the local Ollama
model.** Ollama serves the Anthropic Messages API (`/v1/messages`) itself, so
no proxy is needed: the script writes the local-model env
(`ANTHROPIC_BASE_URL`, a dummy `ANTHROPIC_AUTH_TOKEN` and every model alias -
`ANTHROPIC_MODEL`, `ANTHROPIC_DEFAULT_*_MODEL`, ...) into its own file,
`~/.claude/ollama-settings.json`, and adds a launcher:

| command | model |
| --- | --- |
| `claude` | your regular Anthropic Claude - untouched, `/login` still works |
| `claude-local` | the local Ollama model, no login or API key needed |

The split is not cosmetic. Claude Code applies the `env` block of
`~/.claude/settings.json` **over** its OAuth login, so as soon as our URL
lands there plain `claude` can never reach Anthropic again - measured on
Claude Code 2.1.358, that file beats both the process environment and a
`--settings` file is the only thing that beats *it*. `claude-local` therefore
passes our file as `claude --settings …`; on Claude Code builds without that
flag it sources `~/.claude/ollama-env.sh` instead. An older install that
already wrote the global file has it cleaned up on the next run, and
`--uninstall` removes the launcher, the settings file and that env.

`--claude-mode` picks the behaviour: `auto` (default) = the table above,
`local` = plain `claude` uses the local model too, `regular` = no local model
is written for Claude Code at all. Claude Desktop keeps Anthropic's hosted
model (it cannot switch models) and gets the same `local-run` MCP tools.

The endpoint is verified with a real tool-calling request. No cloud API keys
are written by this script. Gemini CLI keeps its own hosted model and gets the
`local-run` MCP tools. MCP entries are merged into the app's existing config,
so app updates do not lose settings.

Claude Code is a demanding client and the script compensates for both things
that otherwise make it fail:

- **Its own prompt is ~12000 tokens** (system prompt + tool schemas) and it
  refuses to send anything unless its window is at least ~28000 tokens -
  16384, 20000 and 24576 all fail with `Prompt is too long`. The script
  therefore always writes `CLAUDE_CODE_MAX_CONTEXT_TOKENS=32768`, and raises
  the Ollama context to 16384 (32768 on machines with 8 GB+ of RAM) when
  `claude` is one of the targets, so the first prompt actually fits.
- **The running server must agree.** After tuning, the script asks the systemd
  unit what it is really configured with instead of trusting its own write,
  and if sudo needs a password it prints the three commands that apply the
  staged drop-in (`~/.config/opencode-local-setup/ollama-system-tuning.conf`)
  rather than claiming success.

If Claude Code itself is missing, `--target claude` (or `--yes`) installs it
into `~/.local` on Linux - no root needed - and the settings are written
either way, so `claude-local` works on first launch.

**Skydive** agents run in Skydive's cloud sandbox, so they use Skydive's own
models - local Ollama cannot be plugged in as their model. The script checks the
`skydive` CLI and explains how to bring this machine along: `skydive portal open`
registers it and `skydive chat --share-machine` (or `ctrl+t` in a chat) grants
the agent access to your computer (repo, localhost, tools). `skydive import` can
optionally copy commands, memory and MCP servers over from local coding agents.

Examples:

```bash
./opencode-local-setup --target all
./opencode-local-setup --target zed,aider
```

## Updating and removing

- `--check-update` compares the installed version with the newest GitHub release.
- `--update` (or `opencode-local-setup script.update`, or the installed
  `script.update` command) downloads the matching release asset, verifies its
  SHA-256 when one is published, backs up the old copy, and installs the new one.
  A copy managed by apt is left alone (use `sudo apt update && sudo apt upgrade`).
- **Continuous auto-updater (on by default):** a systemd user timer (Linux),
  launchd agent (macOS), Scheduled Task (Windows), or detached watcher polls
  GitHub Releases every 15 minutes and automatically downloads, verifies and
  installs new versions to the stable PATH location, then refreshes the local
  plugin/config and re-runs `--self-test --yes --local-only`. A git checkout is
  never overwritten. Logs go to
  `~/.config/opencode-local-setup/updater.log`; turn it off with
  `--no-auto-update` or `OPENCODE_LOCAL_SETUP_NO_UPDATE=1`, or choose option 9
  in `--menu`.
- `--menu` lets you pick set up / update / install / **install LM Studio** /
  delete / repair / auto-updater interactively.
- `--uninstall` removes the installed copy and the `script.update` helper,
  restores the oldest backed-up OpenCode config (the state before this tool ever
  touched it), removes the generated plugin and Cursor MCP entry, and tells you if
  an apt package still needs `sudo apt remove opencode-local-setup`.

## Security

This tool configures an AI agent that can execute shell commands on your machine,
including `apt`, `dd`, and `mkfs`. That is intentional, but it is powerful. Review
the generated config and plugin before use. No API keys are involved: everything
runs through local Ollama.

## Build from source

```bash
git clone https://github.com/UsualGothubGeek92735/opencode-local-setup.git
cd opencode-local-setup

# Run directly (Python 3.7+, standard library only - no pip install needed)
python3 opencode-local-setup.py --list-backends

# Build a standalone executable
python3 -m pip install --upgrade pyinstaller
pyinstaller --onefile --name opencode-local-setup opencode-local-setup.py
# Windows: use --onedir instead of --onefile. A one-file build is
# self-extracting, which antivirus heuristics treat as a packer (see the
# "Windows Defender" section), and the release ships onedir for that reason.
```

## Continuous integration and releases

`.github/workflows/build.yml` builds Linux x86_64, Linux arm64 (Raspberry Pi OS
64-bit), Windows, macOS 15 Intel/ARM, and macOS 26 Intel/ARM with PyInstaller.

- Both Linux jobs build inside a Debian 11 container, so the binaries target
  glibc 2.31 instead of whatever the runner happens to ship, and the arm64 job
  runs on a native arm64 runner rather than an emulated one.
- Linux and Windows binaries are executed (`--list-backends` and a full
  `--dry-run`) after build, so broken artifacts are not published, and on
  Windows the `opencode-local-setup.cmd` launcher is run through `cmd /c` too.
- A `debian-package` job builds the `.deb` and a local apt repository on every
  run, so the package is attached to the release as well.
- When a push to `main` succeeds, the `release` job downloads every artifact,
  adds `opencode-local-setup.py` as a universal fallback plus
  `opencode-local-setup.cmd`, the Windows launcher that needs no binary, and
  creates a new GitHub Release tagged `v0.2.<run_number>` with all archives,
  the `.deb` and
  `.sha256` files attached.

A `.gitlab-ci.yml` fallback is included for GitLab runners. GitLab CI cannot always
provide the same macOS/Windows runner labels as GitHub-hosted runners.

## Contributors

See [CONTRIBUTORS.md](CONTRIBUTORS.md).

## Updates

### 2026-12-30 (autonomous guard v5, free web search, continuous auto-updater)

- **Free keyless web search:** the local plugin now exposes a `web_search` tool
  backed by Bing RSS (with DuckDuckGo HTML / `WEB_SEARCH_ENDPOINT` fallback).
  It uses no paid API, no cloud model and no cloud tokens; OpenCode's built-in
  `webfetch`/`websearch` stay off so no cloud requests are ever made. The guard
  also rejects prose snippets from search results so the model cannot try to
  execute a web page as a shell command.
- **"All the local model says is the date" fixed:** OpenCode appends
  `Today's date: ...` at the end of the system prompt, which 1.5B models latched
  onto and echoed back instead of acting. The guard strips that line from the
  system prompt and from echoed prose, while still letting the model run `date`.
- **Proof against JSON garbage and fake execution:** `--self-test` now includes
  adversarial checks that a JSON-only tool-call prompt becomes a real `run`
  call with zero raw JSON in the answer, and that a "pretend you already ran
  it" prompt produces no `<tool_response>` / `exit=0` log or false success claim.
- **Continuous background updater:** polls GitHub Releases and auto-installs new
  versions without user input. See the Updating section above.

### 2026-12-28 (stricter autonomous execution guard)

- **No pasteable commands escape to the final answer.** The guard now buffers
  each local reply before rewriting, scans every line for command-like text
  (including `cmd: "..."`, `run "..."`, `$ ...`, backticked commands and fenced
  Python/JS/bash scripts), and turns the first safe command into a real `run`
  tool call. Native tool calls are sanitized too: unnecessary `sudo` on
  read-only and user-owned file commands is removed, and `run cmd "..."` /
  JSON-escaped arguments are unwrapped.
- **No runaway generations or leaked upstream requests.** Generation length is
  capped at 2048 tokens so a small model that never emits EOS cannot spin for
  hours, and disconnecting from OpenCode now cancels the upstream Ollama
  generation.
- Rejects destructive prose-derived commands (`rm -rf /`, `mkfs`, `dd if=`),
  strips hallucinated `<tool_response>` / `exit=N` logs, duplicate lines and
  raw JSON escapes, and remembers already-attempted commands to avoid retry
  loops.

### 2026-12-28 (the AI now acts instead of giving steps to paste; self-healing self-test)

- **Fixed "it just gives me the steps and code to paste".** The local-run
  plugin's loopback tool guard now trims OpenCode's long Code Mode catalog and
  overlapping tool list down to the single `run` tool for small local models,
  so `qwen2.5:1.5b` / `qwen2.5-coder:1.5b` reliably emit real tool calls.
  If a model still answers with a ```` ```bash ```` block, typed command, or
  "run the following command" instructions, the guard turns that command into
  a genuine `run` tool call instead of showing pasteable steps.
- **Fixed "Ollama says the logs are the successful execution".** Hallucinated
  `<tool_response>` blocks and fake `exit=0` lines in plain assistant text are
  stripped, and the model is no longer allowed to claim a command ran unless a
  real tool call happened. Unnecessary `sudo` on harmless read-only commands
  (`df`, `ls`, `cat`, ...) is removed so it does not stall on a password.
- **Self-healing self-test.** `openai_tool_test` is replaced by a live
  end-to-end check through the guard that proves a unique marker printed by a
  real `run` command actually appears in the command output. If anything is
  wrong (wrong `baseURL`, stale/missing plugin or guard port, plugin build
  error, stopped local backend, guard listener not running, cached config,
  model without tool support), the script diagnoses and repairs it on its own,
  reloads OpenCode, and only reports success after verification. Run it any
  time with `--self-test` or menu option `8`.
- Everything needed for this lives inside the single self-contained script;
  no extra helper files or downloads are required.

### 2026-12-28 (no more raw JSON tool-call garbage in OpenCode)

- **Fixed the "AI printed out JSON garbage" problem on small local models.**
  Models such as `qwen2.5:1.5b` and `qwen2.5-coder:1.5b` sometimes answer a
  tool request with literal text like `{"name": "run", "arguments": {...}}`
  (or a ```` ```json ```` fence) instead of a real tool call. Ollama passed
  that text straight through and OpenCode printed it in the chat instead of
  running the command.
- The local-run plugin now starts a small loopback guard in front of the
  local API (OpenAI `/chat/completions` and Anthropic `/messages`, streaming
  and non-streaming). It converts those replies into genuine tool calls,
  repairs the malformed argument objects these models emit, strips leftover
  tool-shaped JSON, and streams ordinary replies through untouched. Plain
  prose and legitimate JSON answers are not modified.
- The local agent prompt now explicitly forbids printing raw JSON tool calls
  and tells the model to stop after reporting a tool's result instead of
  repeating the same call.

### 2026-12-27 (Windows Defender false positive fixed)

- **Microsoft Defender reported the Windows download as a threat - a false
  positive on an unsigned PyInstaller `--onefile` build**, which is a
  self-extracting payload that Defender's machine-learning models classify
  as a packer. The Windows build is now `--onedir` (ordinary files next to
  the launcher, shipped as a zip) and **the bare `.exe` is no longer
  published**, so the file that got flagged is gone from releases.
- **A no-binary Windows route ships with every release:**
  `opencode-local-setup.cmd` next to `opencode-local-setup.py`. Double-click
  runs the script with the system Python (`py -3`, then `python`), prints a
  `winget install` hint when Python is missing and a clear message when the
  `.py` is not in the same folder. It contains no compiled code, so a
  scanner has nothing to misread, and CI executes it through `cmd /c` on
  every push so it cannot rot.
- Both Windows files are listed in the release `.sha256`, and the README
  gained a *Windows Defender / SmartScreen* section with the hash check, the
  **Allow** steps and Microsoft's file-submission link for reporting a false
  positive.

### 2026-12-26 (regular Claude and the local model, side by side)

- **Claude Code works both ways now.** Plain `claude` stays on your regular
  Anthropic Claude (its OAuth login and `/login` keep working) and the local
  model moved to `claude-local`, which loads `~/.claude/ollama-settings.json`
  with `claude --settings ...`. The split exists because of precedence,
  measured on Claude Code 2.1.358: the `env` block of
  `~/.claude/settings.json` beats both the process environment and the OAuth
  login, so our URL in that file locked every session - including a later
  `/login` - onto Ollama. Only `--settings` beats that file; older builds
  without the flag get `~/.claude/ollama-env.sh` sourced instead.
- **`--claude-mode auto|local|regular`** chooses the behaviour: `auto`
  (default) keeps regular Claude as `claude` and adds `claude-local`, `local`
  makes plain `claude` use the local model too (the previous behaviour), and
  `regular` writes no local model for Claude Code at all. `auto`/`regular`
  also remove our env from `~/.claude/settings.json` left by earlier runs -
  and only when the base URL is one this script wrote, so a gateway you
  configured yourself is never touched.
- `claude-local` is written to `~/.local/bin` (`.cmd` on Windows), fails with
  a clear install hint when the CLI is missing, and `--uninstall` removes the
  launcher, both settings files and that env.

### 2026-12-26 (Claude Code runs on local Ollama)

- **Claude support.** The script detects Claude Code (`claude`, `~/.claude/`,
  `~/.claude.json`) and Claude Desktop, registers the `local-run` MCP tools in
  both, and points Claude Code at the local model. Ollama speaks the Anthropic
  Messages API natively at `/v1/messages`, so no proxy is needed:
  `~/.claude/settings.json` gets `ANTHROPIC_BASE_URL`, a dummy
  `ANTHROPIC_AUTH_TOKEN` and every model alias (`ANTHROPIC_MODEL`,
  `ANTHROPIC_DEFAULT_OPUS/SONNET/HAIKU_MODEL`, `ANTHROPIC_SMALL_FAST_MODEL`,
  subagent model) set to the local model - without those, Claude Code sends
  `claude-*` names and Ollama answers `404 not_found`.
- The endpoint is verified with a real Anthropic-style tool-calling request
  using the same `anthropic-version` / `x-api-key` headers Claude Code sends,
  and the missing-CLI case now installs Claude Code into `~/.local` on Linux
  (no root) instead of just printing an npm command.
- **Measured the real context requirements** instead of guessing: Claude
  Code's baseline request is 11903 tokens and it refuses windows of 16384,
  20000 and 24576 with `Prompt is too long` while 28000+ is accepted. The
  config now always declares `CLAUDE_CODE_MAX_CONTEXT_TOKENS=32768`, and the
  Ollama context is raised to 16384 (32768 with 8 GB+ RAM) when `claude` is a
  target, so the first prompt fits instead of being shifted straight out.
- **The service tuning no longer lies.** `systemctl list-unit-files` prints a
  header line, so the old prefix match never saw the system `ollama.service`
  and the script "tuned" a user-space server that could not even bind the
  port. The unit is now detected properly, sudo is checked before it is
  needed (asking interactively when there is a terminal), the staged drop-in
  is applied and then **verified** via `systemctl show -p Environment`; when a
  password would be required, the exact commands are printed instead of a
  false `OK`. A user-space restart that cannot free the port now reports
  failure too, and the shell-profile autostart block is removed on machines
  where systemd already manages Ollama.

### 2026-12-26 (models in the picker, agent acts alone, Ollama autostart)

- **Every installed model is selectable in OpenCode's model picker.** The
  config now registers all installed local models (context size and tool
  support per model), the script runs `opencode reload` so a running OpenCode
  picks the new config up immediately, and it verifies with `opencode models`
  that `ollama/<model>` is really listed - printing `ollama pull <model>` as
  the fix when it is not.
- **The AI acts on its own.** The 2.x `permissions` rules now allow everything
  (`*:*:allow`, `shell`, `edit`, `read`, `external_directory`, `subagent`), so
  the local model gets no approval prompts: it runs the commands and writes
  the files itself instead of typing code out for you to copy. Verified
  through the running service (no `--auto`): the model ran `uname -s` and
  created a file with the exact requested content.
- **A failed model download no longer leaves you with an empty picker.** If
  `ollama pull` fails, the setup falls back to the best already-installed
  model instead of aborting; with no model at all it prints the exact command
  to run.
- **Ollama autostarts on any systemd-less machine** (the `~/.profile` /
  `~/.bashrc` block was ChromeOS-only before), so after a reboot the local
  models are still reachable and still show up in the picker.
- Tightened `pkill -f 'ollama serve'` to match only a real Ollama server
  process, so shells that merely mention those words are not killed.

### 2026-12-20 (ChromeOS, Skydive, LM Studio menu, real tool access)

- **Chromebook support.** The script detects ChromeOS/Crostini, reports it in
  the hardware table, skips GPU acceleration that the container cannot use, and
  warns about the small default disk. Ollama can now install into `~/.local`
  without sudo or systemd, tuning is applied through an env file + wrapper, and
  a shell-profile block keeps it running.
- **Ollama can actually act.** The `run` plugin is now also written to
  OpenCode 2.x's `plugins/local-run/index.js` location and exposes its tool
  outside Code Mode, so small local models call it directly (verified end to
  end: the model ran `pwd` and read the output). The config also enables the
  2.x `shell` tool and writes explicit `permissions` rules (`shell`, `edit`) on
  top of the V1 `bash` permissions.
- **Skydive support.** `skydive` is an app target: the script checks the CLI,
  can install it, and explains how to import local MCP servers and share this
  machine with the cloud agent.
- **LM Studio in the menu.** `--menu` option 6 installs LM Studio (winget on
  Windows, Homebrew on macOS, the official installer on Linux/ChromeOS), and
  every local runtime is selectable through `--backend` again.

### 2026-12-11 (modes, companion app, icons)

- Added `--slow-mode` (allow bigger, smarter models even when slow) and
  `--tiny-mode` (tiny models + small context, off by default).
- Added the [companion app](https://github.com/UsualGothubGeek92735/opencode-local-setup-companion)
  with slow/tiny modes, a target picker and automatic repair of a broken script.
- Added original CC0 AI icons for the app and the companion (`assets/icon.svg`,
  `icon.png`, `icon.ico`), drawn by `assets/make_icon.py`.
- Added `CONTRIBUTORS.md`.

### 2026-12-11 (local Ollama only, script.update, menu)

- **Local Ollama only.** Cloud providers are disabled: the script no longer
  reads or writes API keys, and Cursor is always pointed at the local Ollama
  server (`http://127.0.0.1:11434/v1`, key `ollama`).
- **`script.update`.** Run `opencode-local-setup script.update`, or use the
  installed `script.update` helper (created by `--install` and shipped in the
  `.deb`), to install the newest GitHub release. On an apt install it downloads
  the newest `.deb` and asks apt to install it.
- **`--menu`.** Interactive choice between setting up, updating, and deleting /
  restoring the previous AI configuration.
- Deleting restores the *oldest* OpenCode config backup (the state before this
  tool ever touched it) and exits cleanly with no error output when there is
  nothing to remove.

### 2026-12-10 (Cursor, Windows 11, updates, apt package)

- **Cursor support.** `--target cursor` (or automatic when Cursor is installed)
  registers a `local-run` MCP server in `~/.cursor/mcp.json` and writes
  `~/.cursor/opencode-local-setup.md`. Cursor is pointed at the configured model
  (Ollama by default) instead of a Cursor-hosted model. The MCP server exposes
  `run`, `read_file`, `write_file`, `edit_file` and `list_dir`, so the local
  Ollama model can do real work on the computer just like Cursor's agent.
- **Windows 11.** PowerShell/CIM replaces `wmic` (removed from Windows 11),
  command output is decoded as UTF-8, user environment variables use
  `[Environment]::SetEnvironmentVariable` instead of `setx`, and the script
  detects Windows 11 by build number and warns on unsupported versions or ARM.
- **Updates.** `--check-update` and `--update` use GitHub Releases, verify the
  published SHA-256, back up the old copy and install the new one.
- **Clean removal.** `--uninstall` now restores the newest OpenCode config
  backup, removes the Cursor MCP entry and reference file, and points out an
  apt-managed copy.
- **Linux package.** `packaging/build-deb.sh` builds a `.deb` (installs
  `/usr/bin/opencode-local-setup`) and `packaging/make-apt-repo.sh` builds a
  local apt repository, so `sudo apt install` and
  `sudo apt update && sudo apt upgrade` work. CI attaches the `.deb` to releases.
- Version is now `0.2.0`; release tags continue as `v0.2.<run_number>`.

### 2026-12-07 (install/delete)

- Added `--install` to copy the script/binary to a stable PATH location, and
  `--uninstall` / `--delete` to remove the installed script and generated
  OpenCode config/plugin files.

### 2026-12-07 (Windows + all AI)

- **Windows works now.** The script detects Windows RAM/CPU/disk correctly,
  installs/starts Ollama on Windows, applies Ollama tuning via user env vars,
  and the local `run` plugin executes PowerShell commands on Windows (bash on
  Linux/macOS).
- **All supported AI backends work in OpenCode desktop + terminal.** Cloud
  providers (OpenAI, Anthropic/Claude, Google/Gemini, Groq, OpenRouter,
  DeepSeek, Mistral, xAI, Cerebras, Together, custom OpenAI-compatible) are
  configured with tool-calling models and usable in build mode.
- Added backend aliases (`claude`, `gemini`, `gpt`, `grok`, etc.) and a Windows
  CI smoke test.

### 2026-12-07

- **Linux actually works now, including on Raspberry Pi OS.** The only Linux
  binary was x86_64, so on any ARM machine the release failed immediately with
  `cannot execute binary file: Exec format error`. Added a native `linux-arm64`
  build that runs on Raspberry Pi OS 64-bit.
- Linux binaries are now built inside Debian 11 and target glibc 2.31 instead of
  2.35, so Debian 11+, Ubuntu 20.04+ and Raspberry Pi OS Bullseye/Bookworm all
  launch them.
- CI executes every Linux binary after building it (`--list-backends` plus a
  full `--dry-run`), so a Linux artifact that does nothing is no longer shippable.
- Every release now ships `opencode-local-setup.py` as well. It has no
  dependencies and runs on Python 3.7+, which covers 32-bit Raspberry Pi OS,
  Alpine/musl, ARMv6 boards and everything else without a prebuilt binary.
- Hardware detection understands ARM `/proc/cpuinfo` (`Model`, `Features`), so a
  Raspberry Pi now reports its real CPU name and `NEON` instead of
  `unknown CPU` / `baseline`.
- The final summary no longer tells non-container users to "restart the Linux
  container", and only mentions swap when swap is actually full.

### 2026-12-05

- Generalized the setup from Ollama-only to a backend registry covering local and
  cloud providers.
- Added local backends: Ollama, llama.cpp, LM Studio, vLLM, LocalAI, Jan, Text
  Generation WebUI, and KoboldCpp.
- Added cloud providers: OpenAI, Anthropic, Google, Groq, OpenRouter, DeepSeek,
  Mistral, xAI, Cerebras, and Together AI.
- Added a `custom` OpenAI-compatible backend plus `--base-url` and `--api-key-env`,
  so almost any other AI API can be used.
- Added automatic hardware detection and model selection, including a
  time-to-first-token-aware verdict (`GOOD`/`USABLE`/`SLOW`/`NOT RECOMMENDED`).
- Kept `--model` as an explicit override and added `--local-only`,
  `--list-backends`, `--context`, `--output`, `--no-test`, `--no-fallback`,
  `--dry-run`, `--clean`, `--prune`, and `-y`.
- Added an OpenAI-compatible tool-call self-test and automatic fallback when a
  local model cannot call tools.
- Added Ollama tuning for low-memory CPUs and a local `run` plugin for small
  models.
- Added cross-platform PyInstaller builds for Linux, Windows, macOS 15 Intel/ARM,
  and macOS 26 Intel/ARM.
- Pinned the Linux build to Ubuntu 22.04 for broader glibc compatibility.
- Added automatic GitHub Releases on every successful push to `main`, with all
  binaries and SHA-256 checksums attached.
- Added a GitLab CI fallback pipeline.
- Raised local generation and shell timeouts to 4 hours, and kept the Ollama model
  loaded (`OLLAMA_KEEP_ALIVE=-1`) so slow 1.5B-class models do not time out or
  reload between steps.
- Made the `run` plugin work with both OpenCode 1.x and the OpenCode 2.x desktop
  app. The plugin is auto-discovered, and the local model now appears in the
  desktop model list.
- Added this README and its Updates section.
