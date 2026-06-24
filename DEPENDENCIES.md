# Dependencies

This repo splits responsibilities:

- **The install scripts** (`install-wsl2.sh`, `install-macos.sh`) set up a _working editor_: Emacs, Doom, the symlinked config, fonts, and the small, stable base tools (ripgrep, fd, sqlite, vterm build deps, SBCL, shellcheck, shfmt, xmllint).
- **This document** covers the _language tooling_ (runtimes, LSP servers, formatters). These have the most version/platform variance, so they are intentionally **not** scripted. You install only what you need, when you need it.

Every `:lang` module is already **enabled** in `doom/init.el`, so **most languages highlight out of the box** with zero installs. The exception is the `+tree-sitter` languages (JavaScript/TypeScript, the web stack, and C/C++): their built-in tree-sitter modes need a one-time native grammar compile, covered in section 5. What you install from this doc is the rest: LSP (completion, go-to-def, diagnostics) and format-on-save.

---

## The one rule that trips everyone up: `doom sync --env`

GUI Emacs does **not** inherit your shell's `PATH`. After you install any new runtime, language server, or formatter:

```bash
# 1. re-source your shell (or open a new terminal) so the CLI sees it
source ~/.bashrc   # or ~/.zshrc

# 2. resync AND regenerate Doom's env snapshot so GUI Emacs sees it too
#    (the old standalone 'doom env' command was removed; --env now does this)
doom sync --env

# 3. restart Emacs
```

If a server works in `emacs -nw` (terminal) but not in the GUI, you forgot `doom sync --env`.

> Note: all languages below ship **enabled** for highlighting. If you ever _disable_ a module in `doom/init.el` to slim things down, remember to uncomment it again (and run `doom sync`) before its tooling will load.

---

## 0. CRITICAL, USER-MANAGED: Node.js / npm

**Node is the gateway to the entire JavaScript/TypeScript/JSON/YAML work stack** (their language servers and Prettier all run on Node). It is deliberately **not** installed by the scripts, because the "right" way to install Node varies, and mixing Homebrew Node with version managers is a common source of conflicts.

**Pick ONE method, and do not mix them:**

- **Recommended (nvm, both OSes):** check <https://github.com/nvm-sh/nvm#installing-and-updating> for the current version, then:
  ```bash
  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
  # restart shell, then:
  nvm install --lts
  nvm use --lts
  nvm alias default 'lts/*'
  ```
- **Alternatives:** [`fnm`](https://github.com/Schniz/fnm) (fast, script-friendly), [`Volta`](https://volta.sh), or your distro/Homebrew package. Each is fine; just be consistent across machines.

Verify: `node -v && npm -v`.

### Global vs project: which Node artifacts go where

| Install globally (`npm i -g`)                                                                                                                              | Install per-project (`npm i -D`)                                               |
| ---------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------ |
| Language **servers** (used by every project): `typescript-language-server`, `vscode-langservers-extracted`, `yaml-language-server`, `bash-language-server` | **Formatters / linters / the TS compiler**: `prettier`, `eslint`, `typescript` |

Why: Doom's `format` module and `eglot` prefer a project-local `node_modules/.bin/prettier` (and project `typescript`) so each repo formats with its pinned version. Global installs are just a fallback. **Servers are global; formatters belong in the project.**

> Reminder: after a global npm install, run `doom sync --env` so GUI Emacs finds the binaries.

---

## 1. System base (handled by the scripts)

Listed for reference / non-script installs. These back core features (vterm terminal, org-roam DB, search, Common Lisp, fonts).

**WSL2 / Ubuntu:**

```bash
sudo apt update && sudo apt install -y \
  git ripgrep fd-find build-essential \
  cmake libtool-bin \
  sqlite3 libsqlite3-dev \
  libxml2-utils shfmt sbcl shellcheck markdown
# Doom expects `fd`, Debian ships it as `fdfind`:
mkdir -p ~/.local/bin && ln -sf "$(command -v fdfind)" ~/.local/bin/fd
```

**macOS:**

```bash
brew install git ripgrep fd coreutils cmake libtool sqlite libxml2 shfmt sbcl shellcheck discount
```

| Tool                        | Why                            | Module                       |
| --------------------------- | ------------------------------ | ---------------------------- |
| `git`                       | version control, magit         | `:emacs vc`, `:tools magit`  |
| `ripgrep`                   | project search                 | core / `:completion vertico` |
| `fd` / `fdfind`             | fast file finding              | core                         |
| `cmake`, `libtool`          | compile the vterm module       | `:term vterm`                |
| `sqlite3`                   | org-roam database              | `:lang org` + org-roam       |
| `shellcheck`                | shell linting                  | `:checkers syntax` for `sh`  |
| `shfmt`                     | shell formatting               | `:editor format` for `sh`    |
| `libxml2-utils` / `libxml2` | `xmllint` for XML reformatting | XML (built-in `nxml`)        |
| `sbcl`                      | Common Lisp runtime            | `:lang common-lisp`          |

---

## 2. Daily work stack (you write these)

### JavaScript / TypeScript / React / HTML / CSS: `:lang (javascript +lsp +tree-sitter)`, `(web +lsp +tree-sitter)`

Requires Node (section 0).

```bash
# servers (global)
npm i -g typescript-language-server vscode-langservers-extracted
# per project (recommended)
npm i -D typescript prettier
```

- `typescript-language-server` → TS/JS LSP. `vscode-langservers-extracted` → HTML/CSS/JSON/ESLint servers.
- Prettier provides format-on-save; Doom uses the project copy if present.

### JSON: `:lang (json +lsp)`

Server comes from `vscode-langservers-extracted` (installed above). Formatting via Prettier (project). Nothing else to install.

### YAML: `:lang (yaml +lsp)`

```bash
npm i -g yaml-language-server
```

Formatting via Prettier (project).

### XML: built-in `nxml-mode` (no Doom module)

Highlighting/editing works out of the box. There is no LSP. For reformatting use `xmllint` (installed in the base):

```bash
xmllint --format messy.xml --output clean.xml
```

Optional: wire `xmllint` into format-on-save by adding an `apheleia` formatter in `config.el` (ask if you want this; it is off by default).

### Common Lisp: `:lang common-lisp` (your personal stack)

- `sbcl` is installed by the base. `M-x sly` starts a REPL against it (matches `sly-lisp-implementations` in `config.el`).
- Optional but recommended, **Quicklisp** for libraries:
  ```bash
  curl -O https://beta.quicklisp.org/quicklisp.lisp
  sbcl --load quicklisp.lisp --eval '(quicklisp-quickstart:install)' --eval '(ql:add-to-init-file)' --quit
  ```

### PHP: `:lang (php +lsp)` (you mostly _read_ this)

Highlighting works out of the box. **No paid tooling required.** Doom's default `intelephense` has a paid tier, and you do not need it.

- Run PHP: `sudo apt install -y php-cli` / `brew install php`
- Optional **free, Node-free** LSP if you ever want completion/jump: [`phpactor`](https://github.com/phpactor/phpactor)
  ```bash
  composer global require phpactor/phpactor
  # ensure ~/.composer/vendor/bin (or ~/.config/composer/vendor/bin) is on PATH
  ```
  (`composer` itself: `sudo apt install -y composer` / `brew install composer`.)
- Skip intelephense. For read-only work, highlighting alone is usually enough.

### Docker / Dockerfile: `:tools (docker +lsp)`

Requires Node (section 0). The module gives `dockerfile-mode`, container management (`M-x docker`), an LSP, and a tree-sitter grammar.

```bash
npm i -g dockerfile-language-server-nodejs   # provides the docker-langserver binary
```

Dockerfiles are routed to `dockerfile-ts-mode`, so they also need the native grammar compiled once (see section 5). Container management also expects the `docker` CLI to be on PATH.

---

## 3. Read-only languages (highlighting now; install the rest only if you start writing them)

Each is already enabled, so you get highlighting immediately. Install the runtime/server/formatter below only when you want full IDE features. Run `doom sync --env` afterward.

### Python: `:lang (python +lsp)`

```bash
# runtime (usually present)
sudo apt install -y python3 python3-pip pipx   # or: brew install python pipx
# LSP (choose one):
npm i -g pyright                               # node-based, fast
# or
pipx install python-lsp-server                 # pure python
# formatters:
pipx install black isort
```

### Rust: `:lang (rust +lsp)`

```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
rustup component add rust-analyzer rustfmt clippy
```

### Go: `:lang (go +lsp)`

```bash
sudo apt install -y golang-go        # or: brew install go
go install golang.org/x/tools/gopls@latest
go install golang.org/x/tools/cmd/goimports@latest
# ensure "$(go env GOPATH)/bin" is on PATH
```

### C / C++: `:lang (cc +lsp +tree-sitter)`

```bash
sudo apt install -y clangd clang-format   # or: brew install llvm  (provides clangd + clang-format)
```

### Lua: `:lang (lua +lsp)`

```bash
# runtime
sudo apt install -y lua5.4                # or: brew install lua
# LSP: lua-language-server
brew install lua-language-server          # macOS: easy
# Ubuntu: no clean apt package; grab a release binary:
#   https://github.com/LuaLS/lua-language-server/releases  (unpack into ~/.local, add bin to PATH)
#   or: sudo snap install lua-language-server
# formatter
cargo install stylua                      # needs Rust, or download a stylua release binary
```

### Zig: `:lang (zig +lsp)`

```bash
# zig: brew install zig   |   download from https://ziglang.org/download/   |   snap install zig --classic
# zls (LSP): version MUST match your zig version:
brew install zls          # macOS
# others: https://github.com/zigtools/zls/releases  (match zig version)
```

### Shell: `:lang (sh +lsp)`

```bash
npm i -g bash-language-server   # LSP (needs Node)
# shfmt + shellcheck already in the base
```

### Markdown: `:lang markdown`

Highlighting + preview work via `markdown`/`discount` (base). Optional formatting via Prettier (project).

---

## 4. Fonts & icons

The scripts install **JetBrainsMono Nerd Font** (the main UI font) and **Symbols Nerd Font Mono** (icons), then refresh the font cache. If icons (in the modeline, vertico, treemacs) look like boxes:

```
M-x nerd-icons-install-fonts
```

then restart Emacs. `config.el` uses **JetBrainsMono Nerd Font** for text and **Symbols Nerd Font Mono** for symbols.

---

## 5. Tree-sitter grammars

The `+tree-sitter` flags in this config (on `javascript`, `web`, and `cc`) plus the `(docker +lsp)` module send those files to Emacs' built-in tree-sitter modes such as `typescript-ts-mode`, `tsx-ts-mode`, and `dockerfile-ts-mode`. Each of those modes needs a compiled **native grammar** on disk, and the grammars are **not** installed by `doom sync`. You compile them once per machine, using the C compiler from the base install (section 1).

Doom already provides the grammar recipes, so it is a single step. In Emacs, press `SPC ;` (eval-expression) and paste:

```elisp
(dolist (lang '(javascript typescript tsx jsdoc css html dockerfile)) (treesit-install-language-grammar lang (car treesit-extra-load-path)))
```

That compiles each grammar into `~/.config/emacs/.local/etc/tree-sitter/`; reopen any open file afterward. For C/C++, add `c` and `cpp` to the list.

Until a grammar is present the file still opens, but highlighting is minimal (plain, uncolored text) and a `treesit ... grammar ... unavailable` warning appears. Languages without a `+tree-sitter` flag use classic regex highlighting and need none of this.

---

## 6. Verify your setup

```bash
doom doctor      # checks fonts, servers, and module health
```

Per-language smoke test: open a file in that language and confirm:

- **Highlighting** is present (works without any server).
- **LSP** attached: `M-x eglot-events-buffer` shows a running server (or the modeline shows the server).
- **Format on save**: edit + `:w`; the buffer reformats (for languages with a formatter installed).
- **Common Lisp**: `M-x sly` connects and gives a REPL.

---

## 7. Troubleshooting

| Symptom                                 | Fix                                                                                                          |
| --------------------------------------- | ------------------------------------------------------------------------------------------------------------ |
| Icons are boxes / "font not found"      | Install the Nerd Font (scripts) or `M-x nerd-icons-install-fonts`; restart.                                  |
| LSP works in terminal Emacs but not GUI | Run `doom sync --env` (GUI doesn't inherit shell PATH), then restart.                                        |
| `vterm` fails to compile                | Install `cmake` + `libtool`/`libtool-bin`, then `doom sync`.                                                 |
| Format-on-save does nothing             | Formatter not installed or not found in project; install it (project-local preferred) and `doom sync --env`. |
| `fd`/file search weak on Ubuntu         | Ensure `~/.local/bin/fd -> fdfind` symlink exists and is on PATH.                                            |
| Server installed but Doom can't find it | Check it's on PATH (`command -v <server>`), then `doom sync --env` + restart.                                |
