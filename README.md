# opencode-local-setup

One-shot setup that makes [OpenCode](https://opencode.ai) - and
[Cursor](https://cursor.com)'s agent - work with almost any AI: local runtimes
or cloud APIs. It detects your hardware, picks a model that fits, tunes the
runtime, writes valid OpenCode/Cursor configuration, and proves the model can
run a real shell command.

- **Local = free and private** (Ollama, llama.cpp, LM Studio, vLLM, LocalAI, Jan, ...)
- **Cloud = fast, uses API credits** (OpenAI, Anthropic, Google, Groq, OpenRouter, DeepSeek, ...)
- **Anything else** that speaks the OpenAI API works through the `custom` backend.
- **Cursor** is pointed at the same model (Ollama by default) and gets an MCP
  server with `run`, `read_file`, `write_file`, `edit_file` and `list_dir`, so
  the local model can do real work on your computer.
- **Windows 11** (and 10), Linux and macOS are supported. `--update` installs the
  newest GitHub release, `--uninstall` puts everything back, and Linux users can
  install the `.deb` with `sudo apt install`.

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

Each archive has a matching `.sha256` file. Get the latest release here:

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

1. Extract `opencode-local-setup-windows-x86_64.zip`.
2. Run `opencode-local-setup.exe` from PowerShell or Terminal.
3. Verify with `Get-FileHash .\opencode-local-setup-windows-x86_64.zip -Algorithm SHA256`
   and compare it with the `.sha256` file.

### Windows 11

Windows 11 is fully supported (Windows 10 too). The script:

- uses PowerShell/CIM instead of `wmic`, which Windows 11 no longer ships by default;
- decodes command output as UTF-8 instead of the legacy console code page;
- writes user environment variables with `[Environment]::SetEnvironmentVariable`
  instead of `setx` (which silently truncates `PATH` at 1024 characters);
- configures both `%USERPROFILE%\.config\opencode` and `%APPDATA%\opencode`;
- detects Windows 11 by build number (>= 22000) and warns on unsupported versions
  or on Windows on ARM, where Ollama support varies.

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
# Auto-detect a local runtime, install/start it, pick a model, and configure OpenCode
./opencode-local-setup

# See every supported backend
./opencode-local-setup --list-backends

# Force a backend
./opencode-local-setup --backend lmstudio
./opencode-local-setup --backend openai --model gpt-4o-mini

# Any OpenAI-compatible API
export OPENAI_BASE_URL=https://api.example.com/v1
export OPENAI_API_KEY=...
export OPENAI_MODEL=my-model
./opencode-local-setup --backend custom

# Preview without changing anything
./opencode-local-setup --dry-run
```

## Supported backends

### Local (free, private)

| ID | Runtime |
| --- | --- |
| `ollama` | Ollama (installed and tuned automatically) |
| `llamacpp` | llama.cpp `llama-server` |
| `lmstudio` | LM Studio local server |
| `vllm` | vLLM |
| `localai` | LocalAI |
| `jan` | Jan local API server |
| `textgen` | Text Generation WebUI (oobabooga) |
| `koboldcpp` | KoboldCpp |

### Cloud (fast, uses tokens/credits)

| ID | Provider | Key environment variable |
| --- | --- | --- |
| `custom` | Any OpenAI-compatible API | `OPENAI_API_KEY` + `OPENAI_BASE_URL` |
| `openai` | OpenAI | `OPENAI_API_KEY` |
| `anthropic` | Anthropic Claude | `ANTHROPIC_API_KEY` |
| `google` | Google Gemini | `GOOGLE_GENERATIVE_AI_API_KEY` |
| `groq` | Groq | `GROQ_API_KEY` |
| `openrouter` | OpenRouter | `OPENROUTER_API_KEY` |
| `deepseek` | DeepSeek | `DEEPSEEK_API_KEY` |
| `mistral` | Mistral AI | `MISTRAL_API_KEY` |
| `xai` | xAI Grok | `XAI_API_KEY` |
| `cerebras` | Cerebras | `CEREBRAS_API_KEY` |
| `togetherai` | Together AI | `TOGETHERAI_API_KEY` |

Automatic selection prefers a working local runtime, then a cloud key already in
the environment. Use `--local-only` to forbid cloud providers.

### Any other AI

Use `custom` for OpenAI-compatible endpoints such as self-hosted gateways,
Perplexity-style APIs, or a company proxy:

```bash
./opencode-local-setup --backend custom \
  --base-url https://api.example.com/v1 \
  --model my-model
```

Set `OPENAI_API_KEY` when the endpoint needs a key. If the provider exposes
`/v1/models`, the script can pick a model automatically. Otherwise pass `--model`.

## How model selection works

The script reads CPU threads, RAM, swap, disk, and GPU/acceleration, then estimates
generation speed and time-to-first-token. It picks the largest model that fits the
machine and is expected to be usable, and falls back to smaller models when tool
calling fails. `--model` always overrides the automatic choice.

Local models are judged as `GOOD`, `USABLE`, `SLOW`, or `NOT RECOMMENDED`. Cloud
providers skip the hardware verdict because the model runs on the provider.

## Options

| Option | Meaning |
| --- | --- |
| `--backend NAME` | Force a backend/provider (see `--list-backends`) |
| `--list-backends` | List local runtimes and cloud providers, then exit |
| `--local-only` | Never auto-select a cloud provider |
| `--model TAG` | Override the automatically picked model |
| `--base-url URL` | OpenAI-compatible base URL for `custom` |
| `--api-key-env VAR` | Environment variable holding the `custom` key |
| `--context N` | Override context length |
| `--output N` | Override maximum output tokens |
| `--target T` | `auto` (default), `opencode`, `cursor`, or `both` |
| `--clean` | Remove known-safe caches and vacuum apt/journal logs |
| `--prune` | Remove Ollama models other than the chosen one |
| `--no-test` | Skip the live tool-call self-test |
| `--no-fallback` | Do not try alternate Ollama models if tools fail |
| `--install` | Copy this script/binary to a stable location on PATH |
| `--uninstall` / `--delete` | Remove the script and undo the generated setup |
| `--update` | Download and install the newest GitHub release |
| `--check-update` | Check GitHub for a newer release and exit |
| `--dry-run` | Print actions without changing anything |
| `-y`, `--yes` | Assume yes for prompts |

## What it writes

- OpenCode config at `~/.config/opencode/opencode.jsonc` (backed up before changes).
- For local backends, a `run` plugin at `~/.config/opencode/plugin/local-run.js`
  that gives small models a reliable shell-command tool.
- When Cursor is installed (or with `--target cursor`/`both`): `~/.cursor/mcp.json`
  registers the `local-run` MCP server, and `~/.cursor/opencode-local-setup.md`
  records the Ollama base URL, key and model to enable in Cursor's Models settings.
- Ollama tuning for low-memory CPUs: context size, quantized KV cache, one slot.
- No cloud keys are written into the config; it references `{env:...}` instead.

## Cursor

Cursor is pointed at the same model as OpenCode - the Ollama model by default -
instead of a Cursor-hosted model:

1. The script registers a `local-run` MCP server in `~/.cursor/mcp.json`.
2. It writes `~/.cursor/opencode-local-setup.md` with the exact values.
3. In Cursor: **Settings -> Models**, enable the OpenAI-compatible override and
   enter Base URL `http://127.0.0.1:11434/v1`, API key `ollama`, and the model
   name this script picked.
4. **Settings -> Tools & MCP**, enable `local-run`, then restart Cursor.

The local model can now call `run` (shell), `read_file`, `write_file`,
`edit_file` and `list_dir` - the same kind of computer access Cursor's own agent
has - without Cursor model credits. `--target cursor` configures only Cursor;
`--target both` configures OpenCode and Cursor.

## Updating and removing

- `--check-update` compares the installed version with the newest GitHub release.
- `--update` downloads the matching release asset, verifies its SHA-256 when one
  is published, backs up the old copy, and installs the new one. A copy managed
  by apt is left alone (use `sudo apt update && sudo apt upgrade`).
- `--uninstall` removes the installed copy, restores the newest backed-up
  OpenCode config, removes the generated plugin and Cursor MCP entry, and tells
  you if an apt package still needs `sudo apt remove opencode-local-setup`.

## Security

This tool configures an AI agent that can execute shell commands on your machine,
including `apt`, `dd`, and `mkfs`. That is intentional, but it is powerful. Review
the generated config and plugin before use. Cloud backends do not install the local
`run` plugin, and API keys stay in environment variables.

## Build from source

```bash
git clone https://github.com/UsualGothubGeek92735/opencode-local-setup.git
cd opencode-local-setup

# Run directly (Python 3.7+, standard library only - no pip install needed)
python3 opencode-local-setup.py --list-backends

# Build a standalone executable
python3 -m pip install --upgrade pyinstaller
pyinstaller --onefile --name opencode-local-setup opencode-local-setup.py
```

## Continuous integration and releases

`.github/workflows/build.yml` builds Linux x86_64, Linux arm64 (Raspberry Pi OS
64-bit), Windows, macOS 15 Intel/ARM, and macOS 26 Intel/ARM with PyInstaller.

- Both Linux jobs build inside a Debian 11 container, so the binaries target
  glibc 2.31 instead of whatever the runner happens to ship, and the arm64 job
  runs on a native arm64 runner rather than an emulated one.
- Linux and Windows binaries are executed (`--list-backends` and a full
  `--dry-run`) after build, so broken artifacts are not published.
- A `debian-package` job builds the `.deb` and a local apt repository on every
  run, so the package is attached to the release as well.
- When a push to `main` succeeds, the `release` job downloads every artifact,
  adds `opencode-local-setup.py` as a universal fallback, and creates a new
  GitHub Release tagged `v0.2.<run_number>` with all archives, the `.deb` and
  `.sha256` files attached.

A `.gitlab-ci.yml` fallback is included for GitLab runners. GitLab CI cannot always
provide the same macOS/Windows runner labels as GitHub-hosted runners.

## Updates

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
