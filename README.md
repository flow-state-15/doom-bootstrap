# Doom Emacs Setup

A Doom Emacs configuration built around one goal: a single keyboard-driven environment, with Vim motions, for both development and note-taking. It replaces the usual split across a graphical editor, a notes app, and a separate terminal so that coding and thinking happen in one place.

New here? Start with the [engineering guide](GUIDE.md), which takes a graphical-editor developer to daily proficiency in this config. Keep [CHEATSHEET.md](CHEATSHEET.md) handy for keybindings, and see [DEPENDENCIES.md](DEPENDENCIES.md) for per-language tooling.

## How this repo is organized

The setup is split into two paths so the environment stays learnable while it grows.

### Option A (the current setup)

The practical configuration in daily use. It favors speed and usability over completeness:

- Vim motions through Doom and Evil
- React and TypeScript support, with Prettier on save
- Common Lisp through Sly and SBCL
- Project navigation and search
- An Org and org-roam foundation, with enough Obsidian compatibility to migrate notes over time

This is what the install scripts set up. It is meant to be relied on daily while the motions and workflow become second nature.

### Option B (stretch goal)

The more ambitious version lives in [docs/option-b-vision.md](docs/option-b-vision.md): a stronger notes system, deeper editor-native AI tooling, and faster workflows. It is intentionally not built yet. Keeping Option A small keeps it usable for learning instead of a constant tweaking project, and Option B is the direction to revisit once the basics feel natural.

## Quick start

Clone the repository anywhere (the scripts find their own path) and run the script for your system:

```bash
git clone https://github.com/flow-state-15/doom-bootstrap.git ~/doom-bootstrap
cd ~/doom-bootstrap

# macOS
./install-macos.sh

# WSL2 + Ubuntu
./install-wsl2.sh
```

When it finishes, the personal config lives in the `doom/` folder of this repo and is symlinked to `~/.config/doom`, with Doom itself in `~/.config/emacs`.

### What the scripts do (and do not)

The scripts set up a **working editor**: Emacs, Doom, the symlinked config, fonts, and a small set of stable base tools. They deliberately **do not** install language runtimes, LSP servers, or formatters, because those vary too much by machine. Those are documented in **[DEPENDENCIES.md](DEPENDENCIES.md)** and installed as needed.

Most languages highlight out of the box. The `+tree-sitter` languages (JS/TS, the web stack, C/C++) need a one-time grammar compile, documented in **[DEPENDENCIES.md](DEPENDENCIES.md)** (section 5). Completion, go-to-definition, and format-on-save come from following a language's section there as well.

> Node is the gateway to the JS/TS/JSON/YAML stack and is intentionally user-managed. See [DEPENDENCIES.md](DEPENDENCIES.md) section 0 first.

### First run

```
M-x doom/doctor      # health check
```

After installing any new tool later, run `doom sync --env` so the graphical Emacs picks up your PATH, then restart Emacs.

## Notes

The leader key is `SPC` (standard Doom). Most navigation lives under `SPC s` (search) and `SPC f` (files). The full reference is in [CHEATSHEET.md](CHEATSHEET.md).

The daily-driver languages are JS/TS, JSON, XML, YAML, and PHP for work, plus Common Lisp through Sly and SBCL for personal projects. Everything else (Rust, Go, C/C++, Python, Lua, Zig, and more) is enabled for reading and highlighting; install its tooling from [DEPENDENCIES.md](DEPENDENCIES.md) when writing it becomes necessary. Common Lisp uses Sly, not SLIME. XML uses Emacs' built-in `nxml-mode`.

This configuration will keep changing with use. For now it is a deliberate, working starting point.
