# From VS Code to Doom Emacs: An Engineering Guide

This guide takes a working developer from a graphical editor (VS Code, JetBrains, Sublime) to daily proficiency in this Doom Emacs configuration. It covers the mental model, the architecture of this repository, the daily workflow, and how to keep the environment healthy.

It is not a programming tutorial. Language-specific material stops at the generic boundary: installing a language server, turning on format-on-save, getting tree-sitter grammars. For the per-language tooling matrix, see [DEPENDENCIES.md](DEPENDENCIES.md). For an exhaustive keybinding reference, see [CHEATSHEET.md](CHEATSHEET.md). For the project overview and install commands, see [README.md](README.md).

## How to read this guide

Two audiences share one document:

- New to Emacs or modal editing: read top to bottom. Sections 1 through 4 build the model and get the editor running. Section 7 is the learning plan.
- Experienced Emacs or Neovim users: skim section 2, then read section 3 (architecture), section 5 (the LSP model), and section 8 (customization).

Keys use Emacs notation throughout. `SPC` is the space bar, which is the leader key. `C-` is Control, `M-` is Alt or Meta, `RET` is Enter, `S-` is Shift. After any prefix key, pause: a which-key popup lists every continuation. Nothing here needs to be memorized in advance.

---

## 1. What this is, and the trade it asks for

This configuration is one environment for two jobs that usually live in separate apps: writing code and writing notes. Editing is modal and keyboard-first (Vim motions through Evil). Code intelligence comes from the same language servers that power VS Code. Notes live in plain-text Org files with a linked knowledge base (org-roam) layered on top.

The trade is honest. A graphical editor is productive on day one and roughly as productive on day one thousand. Doom Emacs is slower on day one and keeps getting faster as motions, the leader key, and the command set move into muscle memory. The first stretch is an investment; the return compounds.

Proficiency in this environment looks like:

- Moving and editing in normal mode without thinking about which key does what.
- Reaching any file, buffer, symbol, or project-wide search in two or three keystrokes.
- Navigating code by definition and reference instead of by scrolling.
- Running git, a terminal, and notes without leaving the editor.
- Changing the configuration deliberately and knowing whether a change needs a sync or only a restart.

The rest of this guide is the shortest path to that state.

---

## 2. The mental model

A graphical editor hides its primitives. Emacs exposes them. Learning the five nouns below removes most of the early confusion.

### Emacs primitives

- **Frame**: an operating-system window. Most work happens in one frame.
- **Window**: a pane inside a frame. Splitting the editor creates windows, not new tabs.
- **Buffer**: the in-memory contents of a file (or of a tool such as Magit or a terminal). A buffer can be shown in zero, one, or many windows. Closing a window does not close the buffer.
- **Minibuffer**: the one-line prompt at the bottom. Commands, searches, and file pickers read input there.
- **Point and mark**: the cursor is point. Mark is a second position; the region is the text between them. Visual selection in Evil sets the region.

Add two more from the Emacs side:

- **Mode**: every buffer has one major mode (the language or tool, such as `typescript-ts-mode` or `magit-status-mode`) and any number of minor modes (cross-cutting features). Keybindings and behavior follow the mode.
- **The minibuffer is a command line for the editor.** When in doubt, `SPC :` runs any command by name (`M-x`).

### Modal editing with Evil

This config enables Evil everywhere (`(evil +everywhere)` in [doom/init.el](doom/init.el)), so Vim motions work in code, in menus, in Magit, in the file manager, and in Org.

- **Normal mode** is home. Keys are commands: `w` jumps a word, `dd` deletes a line, `gd` goes to a definition.
- **Insert mode** (entered with `i`, `a`, `o`, and similar) types text like any editor.
- **Visual mode** (`v`, `V`, `C-v`) selects text to operate on.

The single most important habit: return to normal mode (`ESC` or `C-g`) whenever you stop typing. Motions and the leader key are only available there. People coming from a graphical editor tend to camp in insert mode and miss the entire system; resist that.

### The leader key and discovery

`SPC` is the leader. It opens a tree of commands organized by topic. Press `SPC` and wait: which-key shows the next level. The structure is consistent and worth internalizing as a map rather than a list of bindings:

| Prefix    | Domain                                   |
| --------- | ---------------------------------------- |
| `SPC f`   | files                                    |
| `SPC b`   | buffers                                  |
| `SPC w`   | windows and splits                       |
| `SPC s`   | search                                   |
| `SPC p`   | projects                                 |
| `SPC c`   | code (LSP, eval)                         |
| `SPC g`   | git                                      |
| `SPC o`   | open (terminal, file tree, agenda, REPL) |
| `SPC n`   | notes (Org, org-roam)                    |
| `SPC t`   | toggles                                  |
| `SPC h`   | help                                     |
| `SPC TAB` | workspaces                               |
| `SPC m`   | localleader (mode-specific actions)      |

The help tree (`SPC h`) makes the editor self-documenting. `SPC h k` then a key describes what that key does. `SPC h f` describes a function. `SPC h b b` dumps every active binding into a searchable buffer. You are never more than a few keystrokes from an answer, which is why this guide does not try to list everything.

### Translating from VS Code

| VS Code                 | This config                                                                    | Notes                      |
| ----------------------- | ------------------------------------------------------------------------------ | -------------------------- |
| Command Palette         | `SPC :` (`M-x`)                                                                | Run any command by name    |
| Go to File              | `SPC SPC`                                                                      | Project files              |
| Find in Files           | `SPC s p`                                                                      | ripgrep across the project |
| Find in current file    | `/` or `SPC s s`                                                               | Evil search / consult-line |
| Go to Definition        | `gd`                                                                           | eglot                      |
| Find References         | `gr`                                                                           | eglot                      |
| Hover docs              | `K`                                                                            | eglot                      |
| Rename Symbol           | `SPC c r`                                                                      | eglot rename               |
| Quick Fix / Code Action | `SPC c a`                                                                      | eglot code actions         |
| Format Document         | `SPC c f`                                                                      | also runs on save          |
| Source Control          | `SPC g g`                                                                      | Magit                      |
| Integrated Terminal     | `SPC o t`                                                                      | vterm                      |
| Explorer / file tree    | `SPC o p`                                                                      | Treemacs                   |
| Problems panel          | `SPC c x`                                                                      | project diagnostics        |
| Multi-cursor            | `gz` prefix                                                                    | Evil multiple-cursors      |
| Split editor            | `SPC w v` / `SPC w s`                                                          | vertical / horizontal      |
| Editor tabs             | `SPC ,` (buffers) / `SPC TAB` (workspaces)                                     | buffers are not tabs       |
| settings.json           | [doom/config.el](doom/config.el)                                               | personal settings          |
| Extensions              | modules in [doom/init.el](doom/init.el) + [doom/packages.el](doom/packages.el) | enable features, then sync |

### Doom's vocabulary

Doom organizes Emacs into **modules** grouped by category (`:completion`, `:editor`, `:lang`, `:tools`, and so on). A module can take **flags**, written as `+name`, that turn optional behavior on. Two examples from this config:

- `(lsp +eglot)` enables the LSP module using the eglot client.
- `(javascript +lsp +tree-sitter)` enables the JavaScript module with a language server and tree-sitter parsing.

Flags matter and are easy to get wrong. A `:lang` module gives syntax highlighting on its own, but it attaches a language server only when it carries the `+lsp` flag. Enabling `:tools lsp` alone does nothing for a language that was not asked for LSP. This is the rule behind most "why is there no completion" confusion.

---

## 3. How this configuration is built

### Where the files live

The repository keeps the personal configuration in `doom/`. The installer symlinks that folder into place and clones Doom itself separately:

```
this repo
  doom/init.el       module list          ->  symlinked as ~/.config/doom  (DOOMDIR)
  doom/config.el     personal settings    ->        (same symlink)
  doom/packages.el   extra packages       ->        (same symlink)

~/.config/emacs      Doom core + its module submodule + all built packages
~/.config/emacs/bin  the `doom` command line tool (added to PATH by the installer)
```

Two consequences follow from the symlink:

- Editing files in this repo edits your live configuration. There is no copy step.
- Removing the editor removes only the symlink, never the repo. The uninstall scripts rely on this.

The installer also adds three things to your shell startup file: `~/.config/emacs/bin` on `PATH`, `DOOMDIR` pointing at `~/.config/doom`, and an `em` alias covered below.

### The three configuration files

| File                                 | Holds                                     | Applying a change         |
| ------------------------------------ | ----------------------------------------- | ------------------------- |
| [doom/init.el](doom/init.el)         | the list of enabled modules and flags     | `doom sync`, then restart |
| [doom/packages.el](doom/packages.el) | extra packages to install                 | `doom sync`, then restart |
| [doom/config.el](doom/config.el)     | settings, keybindings, per-package tuning | restart only              |

The split is the single most useful fact about maintaining the setup. `init.el` and `packages.el` describe what is installed, so changing them means rebuilding (`doom sync`). `config.el` only describes how installed things behave, so changing it needs nothing more than reloading the config or restarting.

```mermaid
flowchart TD
    A[Edit a file in doom/] --> B{Which file?}
    B -->|init.el| C[Run: doom sync]
    B -->|packages.el| C
    B -->|config.el| D[Restart Emacs only]
    C --> E[Restart Emacs]
```

### The daemon and the `em` launcher

Emacs starts faster when it runs as a background daemon and you open lightweight client frames against it. The installer adds this alias:

```sh
alias em='emacsclient -c -n -a ""'
```

The first `em` starts a daemon and opens a graphical frame. Every later `em` opens another frame instantly against the running daemon. The session (buffers, history, LSP servers) persists between frames.

One consequence to remember: a daemon keeps your configuration loaded until it stops. After a `doom sync`, restart the daemon so the new state takes effect:

```sh
emacsclient -e '(kill-emacs)'   # stop the daemon
em                              # start it again, open a frame
```

If you do not use the daemon (you launch the app directly), "restart" simply means quitting and reopening Emacs.

### What the scripts install, and what you install

The install scripts set up a working editor and nothing language-specific: Emacs, Doom, the symlinked config, fonts, and a small set of stable base tools (ripgrep, fd, sqlite, the vterm build tools, SBCL, shellcheck, shfmt, xmllint). They deliberately stop there.

Language runtimes, language servers, and formatters vary too much across machines to script safely, so they are documented in [DEPENDENCIES.md](DEPENDENCIES.md) and installed by hand as needed. Most `:lang` modules highlight out of the box; the `+tree-sitter` languages (JavaScript/TypeScript, the web stack, and C/C++) also need a one-time grammar compile. You add the server and formatter for a language only when you start working in it. Section 5 covers all of this.

---

## 4. Getting set up

### Install

Clone the repository anywhere and run the script for the operating system. The scripts find their own path, so the clone location does not matter.

```sh
git clone https://github.com/flow-state-15/doom-bootstrap.git ~/doom-bootstrap
cd ~/doom-bootstrap

./install-macos.sh    # macOS (Apple Silicon)
./install-wsl2.sh     # WSL2 + Ubuntu
```

The first run downloads and builds a large number of packages and takes a while. That is expected and happens once.

### macOS

The script installs Emacs from the `emacs-plus@30` formula (the `d12frosted/emacs-plus` tap) with native compilation, and links the app into `/Applications`. Launch it with `open -a Emacs` for the app, or `em` for a daemon frame, or `emacs -nw` for a terminal session. Homebrew is assumed to be present.

### Linux and WSL2

The script installs Emacs from apt and links `fd` to Debian's `fdfind` name that Doom expects. On WSL2 the graphical experience depends on the Windows side:

- On Windows 11 with WSLg (included by default), `em` or `emacs` opens a real graphical window with the installed fonts.
- Without a display server, run `emacs -nw` for a full terminal session, or `emacsclient -t` against a daemon.

If clipboard or fonts behave oddly under a custom X server, the terminal frame (`emacs -nw`) is the reliable fallback while sorting out the display.

### First-run checklist

1. Open a new shell, or source your startup file, so `PATH` and `DOOMDIR` are set.
2. Launch Emacs (`open -a Emacs`, `emacs`, `em`, or `emacs -nw`).
3. Run a health check: `M-x doom/doctor` inside Emacs, or `doom doctor` in a shell.
4. If icons in the modeline or file pickers render as empty boxes, run `M-x nerd-icons-install-fonts`, then restart.

Doctor will report missing language servers and formatters. That is normal: those are not installed yet and are listed for the languages you choose to set up. It is flagging absent optional tooling, not a broken editor.

The one rule that prevents most later confusion: a graphical Emacs does not inherit your shell's `PATH`. After installing any new runtime, server, or formatter, run `doom sync --env` and restart so the graphical process can find the new binary. If a tool works in `emacs -nw` but not in the graphical app, this is almost always the cause. (The older standalone `doom env` command was removed; `--env` now does that work.)

---

## 5. Turning on a language

This is as language-specific as the guide gets. The steps are the same for every language; only the package names change, and those live in [DEPENDENCIES.md](DEPENDENCIES.md).

Every `:lang` module in [doom/init.el](doom/init.el) is already enabled. Most languages highlight the moment you open a file; the `+tree-sitter` languages need a one-time grammar compile (point 3). Three things are layered on top for a full IDE experience:

1. **A language server (eglot).** The LSP client here is eglot (`(lsp +eglot)`), and the module must carry the `+lsp` flag for that language. This config already sets `+lsp` on the daily and read-only languages (JavaScript, web, JSON, YAML, PHP, Python, C/C++, Go, Rust, Lua, shell, Zig) and on the Docker module. Install the server binary per DEPENDENCIES.md, run `doom sync --env`, and restart. eglot attaches automatically when you open a matching file.

2. **Format-on-save.** The `(format +onsave)` module reformats the buffer when you save. For the web stack it uses Prettier and prefers a project-local `node_modules/.bin/prettier`, so each repository formats with its own pinned version. Install the formatter (project-local where possible) and it takes effect on the next save.

3. **Tree-sitter.** The `:tools tree-sitter` module plus a `+tree-sitter` flag routes a language to Emacs' built-in tree-sitter major mode (`tsx-ts-mode` and similar), which gives precise, parser-based highlighting and structural text objects. This is what makes JSX and TSX parse correctly, so `(javascript +lsp +tree-sitter)` is the React and TypeScript daily driver. Each such mode needs a compiled native grammar, and these are **not** installed by `doom sync`. Compile them once with `SPC ;` (eval-expression):

   ```elisp
   (dolist (lang '(javascript typescript tsx jsdoc css html)) (treesit-install-language-grammar lang (car treesit-extra-load-path)))
   ```

   Until the grammar exists the file still opens, but as plain, uncolored text. Tree-sitter needs Emacs 29.1 or newer (the macOS script installs Emacs 30; recent Ubuntu ships 29 or newer) and the C compiler from the base install. See [DEPENDENCIES.md](DEPENDENCIES.md) section 5.

To confirm a language is fully wired:

- Highlighting is present (works with no server at all).
- A server attached: the modeline shows it, or `M-x eglot-events-buffer` shows traffic.
- Saving reformats the buffer (for languages with a formatter installed).

For anything beyond this (which server, which formatter, how to install them on each OS, and the Node-managed JavaScript stack), follow [DEPENDENCIES.md](DEPENDENCIES.md). The Common Lisp path is different by design: SBCL ships in the base install and `M-x sly` connects a REPL with no extra servers.

---

## 6. The daily loop

The exhaustive bindings are in [CHEATSHEET.md](CHEATSHEET.md). This section teaches the workflow and the handful of keys that carry most of the day.

### Projects are workspaces

Open a project with `SPC p p`. Each project gets its own workspace: a persistent set of windows and buffers that you switch between with `SPC TAB TAB` or jump to directly with `SPC 1` through `SPC 9`. Treat one project as one workspace and context-switching stays cheap.

### Find, open, search

- `SPC SPC` opens a file in the current project by name.
- `SPC ,` switches to an open buffer.
- `SPC s p` searches file contents across the project with ripgrep.
- `SPC s s` searches the current buffer.

Search results and pickers run through the minibuffer (vertico) with live narrowing as you type. Two power moves repay learning early: `C-;` acts on the current candidate (open, rename, copy path, and more) through Embark, and `C-c C-e` exports a search result list into an editable buffer so you can edit every match at once and save.

### Navigate and edit code

Read code by jumping, not scrolling. `gd` goes to a definition, `gr` lists references, `K` shows hover documentation, and `C-o` jumps back to where you were. For changes, `SPC c a` opens code actions, `SPC c r` renames a symbol across the project, and `SPC c f` formats (saving also formats). In-buffer completion appears automatically as a small popup (corfu); select with `C-n` and `C-p` and confirm with `RET`.

Editing itself is standard Evil: operators (`c`, `d`, `y`) combine with motions and text objects (`ciw` change a word, `di"` delete inside quotes, `ya(` yank around parentheses). Tree-sitter adds structural objects such as `if` and `af` for a whole function. The `.` key repeats the last change, which is the backbone of fast editing.

### Git with Magit

`SPC g g` opens Magit, the reason many people try Emacs at all. Stage with `s`, unstage with `u`, commit with `c c` (then `C-c C-c` to confirm the message), push with `P`, and pull with `F`. `TAB` expands a diff, `?` shows every command in context. Line-level history and blame are under `SPC g`.

### The terminal (vterm)

`SPC o t` toggles a real terminal (vterm) rooted at the project. It is a genuine PTY, so interactive and full-screen terminal programs work. Type in insert mode; press `ESC` to drop into normal mode and scroll with Evil motions; press `i` to type again.

### Notes with Org and org-roam

Notes are plain-text Org files under `~/org`, with a linked knowledge base in `~/org/roam`. Capture a quick note with `SPC n n`. Create or open a linked note with `SPC n r f`, and insert a link to another note with `SPC n r i`. The note window opens as a popup, so capturing a thought does not disturb the code you are reading. Headlines fold with `TAB`, and `C-c C-c` is the universal "act on the thing under point" for checkboxes, tables, and tags.

---

## 7. The road to proficiency

Skill here is built by deliberate practice, not by reading. The plan below is ordered by capability, so move to the next stage when the current one feels automatic rather than on any schedule.

### The discovery loop

The fastest way to learn is to lean on which-key. Press a prefix (`SPC c`, `SPC g`, `SPC n`), read the menu, and pick from it instead of recalling the full binding. Repetition turns the menu lookups into direct keystrokes on their own. When a key surprises you, `SPC h k` explains it. This loop replaces memorization.

### A staged plan

- **Stage 1, survival.** Learn to move and not get stuck: `ESC` to leave any state, `SPC` to find commands, `SPC SPC` for files, `SPC ,` for buffers, `SPC s p` to search, `SPC f s` to save, `SPC q q` to quit. Keep the pocket card at the end of [CHEATSHEET.md](CHEATSHEET.md) open.
- **Stage 2, motions.** Drill Evil movement and operators until they are reflexive: `w b e`, `f` and `t` to jump within a line, `ciw`, `dd`, `yy`, `p`, and `.` to repeat. This is the largest single jump in speed.
- **Stage 3, code navigation.** Replace scrolling with `gd`, `gr`, `K`, and `C-o`. Add `SPC c a` and `SPC c r` for changes. Let format-on-save do the formatting.
- **Stage 4, the whole loop.** Bring git (`SPC g g`), the terminal (`SPC o t`), workspaces (`SPC TAB`), and notes (`SPC n`) into normal use so the work stops leaving the editor.
- **Stage 5, make it yours.** Start editing [doom/config.el](doom/config.el): rebind a key, change a setting, add a package. Section 8 covers how.

### Habits that compound

- Return to normal mode the moment you stop typing.
- Reach for the leader before reaching for the mouse.
- When something feels slow, assume a better key exists and look it up rather than tolerating the friction.

### If you come from Neovim

Motions, text objects, registers, macros, and ex-commands all work. The leader is `SPC`, not `\`. `K` is LSP hover, not man-page lookup. The big additions are the `SPC` command tree, Magit, and the buffer/window/workspace model in place of tabs and `:e`.

---

## 8. Customizing safely

Customization is the point of the setup. A few patterns keep changes predictable.

### Settings in config.el

Most personal settings are plain variable assignments:

```elisp
(setq display-line-numbers-type 'relative)
```

When tuning a specific package, wrap the settings so they apply after the package loads. Otherwise Doom's defaults can overwrite them:

```elisp
(after! org-roam
  (setq org-roam-completion-everywhere t))
```

Keybindings use `map!`. Doom variables (names starting with `doom-` or `+`) and file or directory variables such as `org-directory` are the exception to the `after!` rule and can be set at the top level.

There is a real example of a sharper edge in [doom/config.el](doom/config.el): the emoji fix is written at the top level rather than inside `after!`. The reason is worth absorbing, because it generalizes. `after!` runs only once a package loads. For a package that loads lazily off a startup hook, `after!` runs too late to change the very hook that triggers it. Modifying that hook has to happen at config-load time. When a setting "does nothing," loading order is the first thing to check.

### Adding a package

1. Declare it in [doom/packages.el](doom/packages.el): `(package! some-package)`.
2. Run `doom sync` and restart.
3. Configure it in [doom/config.el](doom/config.el), usually inside an `after!` block.

### Enabling a module or flag

1. Uncomment a module, or add a flag such as `+lsp`, in [doom/init.el](doom/init.el).
2. Run `doom sync` and restart.

### Do not fight the defaults

Doom ships strong, opinionated defaults. The productive path is to adjust them with `after!`, not to disable modules and rebuild behavior by hand. Reach for a setting first, a flag second, and a wholesale replacement last.

---

## 9. Maintenance and troubleshooting

### Routine maintenance

| Command           | Purpose                                                                                      |
| ----------------- | -------------------------------------------------------------------------------------------- |
| `doom sync`       | rebuild after editing `init.el` or `packages.el`                                             |
| `doom sync --env` | rebuild and refresh the environment snapshot for the graphical app, after installing tooling |
| `doom upgrade`    | update Doom and its packages                                                                 |
| `doom doctor`     | check fonts, servers, and module health                                                      |
| `doom purge`      | remove orphaned and outdated packages                                                        |

After any `sync` or `upgrade`, restart Emacs. With the daemon, that is `emacsclient -e '(kill-emacs)'` then `em`.

### Failure modes

| Symptom                                                              | Cause                                                                                           | Fix                                                                                                                                                                                               |
| -------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Emacs opens blank: no theme, no Evil, default colors                 | Doom keeps its modules in a git submodule that was not initialized, so almost nothing installed | `git -C ~/.config/emacs submodule update --init --recursive`, then `doom sync` and restart. The current install scripts clone with submodules and self-heal this.                                 |
| A server or formatter works in `emacs -nw` but not the graphical app | the graphical process did not inherit the shell `PATH`                                          | `doom sync --env`, then restart                                                                                                                                                                   |
| Icons render as empty boxes                                          | the Nerd font is missing                                                                        | `M-x nerd-icons-install-fonts`, then restart                                                                                                                                                      |
| vterm fails to build                                                 | the C toolchain is incomplete                                                                   | install `cmake` and `libtool` (or `libtool-bin`), then `doom sync`                                                                                                                                |
| No completion or go-to-definition for a language                     | the server is absent, off `PATH`, or the module lacks `+lsp`                                    | install the server, confirm `command -v <server>`, ensure the module has `+lsp`, then `doom sync --env` and restart                                                                               |
| The daemon stops responding after a config change                    | the running daemon still holds the old state                                                    | restart it: `emacsclient -e '(kill-emacs)'` then `em`                                                                                                                                             |
| JS/TS/JSX files open as plain, uncolored text                        | the `+tree-sitter` mode has no native grammar compiled yet                                      | compile the grammars once with `SPC ;`: `(dolist (lang '(javascript typescript tsx jsdoc css html)) (treesit-install-language-grammar lang (car treesit-extra-load-path)))`, then reopen the file |

### Clean reinstall

When the state is too tangled to debug, start over. The uninstall scripts remove Emacs, Doom, the config symlink, and Doom's caches while preserving your notes in `~/org`, the base CLI tools, and the fonts. They support `--dry-run` to preview and `-y` to skip the prompt.

```sh
./uninstall-macos.sh --dry-run   # preview, change nothing
./uninstall-macos.sh             # remove (interactive)
./install-macos.sh               # clean reinstall
```

The WSL2 scripts mirror this. Because the config is a symlink, an uninstall never touches this repository.

---

## 10. Where to go next

- [CHEATSHEET.md](CHEATSHEET.md) is the full keybinding reference, organized by the same `SPC` namespaces used here.
- [DEPENDENCIES.md](DEPENDENCIES.md) is the per-language tooling guide: servers, formatters, and the Node-managed JavaScript stack.
- [docs/option-b-vision.md](docs/option-b-vision.md) describes the longer-term direction for this setup, including a deeper notes system and editor-native AI tooling.
- Inside Emacs, `SPC h d h` opens Doom's own manual and module index. Hovering a module name in [doom/init.el](doom/init.el) and pressing `K` opens that module's documentation.

The shortest summary of the whole guide: stay in normal mode, press `SPC` and read the menu, and let the editor teach you the rest.
