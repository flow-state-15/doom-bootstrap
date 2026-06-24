# Doom Emacs Cheat Sheet

Reference for **this** config (Option A → Option B). Vim motions (Evil), `SPC` leader, Vertico/Consult/Embark, LSP (eglot), Magit, vterm, Treemacs, Workspaces, Org + org-roam.

**Conventions:** `SPC`=leader · `localleader`=`SPC m` (mode-specific) · `C-`=Ctrl · `M-`=Alt/Meta · `RET`=Enter · `S-`=Shift. After any prefix, **wait** and which-key shows the rest. `g` = goto prefix, `z` = fold/view prefix.

**Coming from VS Code:** `SPC` ≈ Command Palette entry point. `SPC :` ≈ run any command (`M-x`). `SPC SPC` ≈ Cmd-P (file). `SPC s p` ≈ Cmd-Shift-F (find in project).
**Coming from Neovim:** motions/text-objects/registers/macros all work. Leader is `SPC` not `\`. `:` ex-commands work. `K`=LSP hover not man.

---

## 0. Survival (memorize first)

| Action                     | Bind                  | Name                     |
| -------------------------- | --------------------- | ------------------------ |
| Cancel / escape everything | `ESC` (or `C-g`)      | keyboard-quit            |
| Leader menu (discover)     | `SPC` then wait       | which-key                |
| Run any command            | `SPC :` or `M-x`      | execute-extended-command |
| Find file in project       | `SPC SPC` / `SPC f f` | find-file                |
| Switch buffer              | `SPC ,` / `SPC b b`   | switch-buffer            |
| Search in project          | `SPC s p`             | consult-ripgrep          |
| Save                       | `SPC f s`             | save-buffer              |
| Undo / redo                | `u` / `C-r`           | evil-undo/redo           |
| Quit Emacs                 | `SPC q q`             | save-and-quit            |
| Help on key                | `SPC h k`             | describe-key             |
| Help on function           | `SPC h f`             | describe-function        |
| Resume last search/menu    | `SPC '`               | vertico-repeat           |

---

## 1. Evil motions (movement)

| Motion                                   | Bind                             |
| ---------------------------------------- | -------------------------------- |
| left/down/up/right                       | `h j k l`                        |
| word fwd / back / end                    | `w` / `b` / `e`                  |
| WORD (whitespace)                        | `W B E`                          |
| line start (non-blank) / first col / end | `^` / `0` / `$`                  |
| top / middle / bottom of screen          | `H` / `M` / `L`                  |
| file top / bottom                        | `gg` / `G`                       |
| go to line N                             | `:N` or `NG`                     |
| match paren/bracket                      | `%`                              |
| find char in line / before               | `f{c}` / `t{c}` (`;`/`,` repeat) |
| sentence / paragraph                     | `( )` / `{ }`                    |
| next/prev same symbol                    | `*` / `#`                        |
| jump back / forward (jumplist)           | `C-o` / `C-i`                    |
| scroll half down / up                    | `C-d` / `C-u`                    |
| recenter / top / bottom                  | `zz` / `zt` / `zb`               |

**Fast jump (avy/easymotion):** `gs SPC` timed char-jump · `gs s` 2-char jump · `gs w`/`gs b` word · `gs j`/`gs k` line. _(Doom binds the easymotion map to `gs`.)_

---

## 2. Editing & text objects

| Action                                  | Bind                      |
| --------------------------------------- | ------------------------- |
| insert / append                         | `i` / `a`                 |
| insert line start / append line end     | `I` / `A`                 |
| open line below / above                 | `o` / `O`                 |
| change / delete / yank + motion         | `c` / `d` / `y`           |
| change to end / delete line / yank line | `C` / `dd` / `yy`         |
| paste after / before                    | `p` / `P`                 |
| replace char / replace mode             | `r` / `R`                 |
| toggle case                             | `~`                       |
| repeat last edit                        | `.`                       |
| visual / line / block select            | `v` / `V` / `C-v`         |
| indent / outdent (visual)               | `>` / `<`                 |
| join lines                              | `J`                       |
| comment line/region (toggle)            | `gc` + motion, `gcc` line |

**Text objects** (use after `c`/`d`/`y`/`v`): `iw`/`aw` word · `i"`/`a"` quotes · `ib`/`ab` `()` · `iB`/`aB` `{}` · `it`/`at` tag · `ip`/`ap` paragraph · `if`/`af` function (tree-sitter) · `ia`/`aa` argument. `i`=inner, `a`=around.

**Surround** (`+bindings`): `S{char}` (visual) add · `cs{old}{new}` change · `ds{char}` delete. _evil-surround._

**Multiple cursors:** `gz` prefix: `gzz` make/cursor here · `gzj`/`gzk` add down/up · `gzd` skip · `SPC v` then expand-region (`v` repeats to grow selection).

---

## 3. Files

| Action                     | Bind                  | Name                             |
| -------------------------- | --------------------- | -------------------------------- |
| Find file (project)        | `SPC SPC` / `SPC f f` | find-file                        |
| Find file (cwd)            | `SPC .`               | find-file-cwd                    |
| Recent files               | `SPC f r`             | recentf                          |
| Save                       | `SPC f s`             | save-buffer                      |
| Save as / copy             | `SPC f S` / `SPC f C` | write/copy                       |
| Rename file                | `SPC f R`             | rename-file                      |
| Delete file                | `SPC f D`             | delete-file                      |
| Open Dired here            | `SPC f d` / `SPC o -` | dired                            |
| Yank file path             | `SPC f y`             | copy-path                        |
| Find in private config     | `SPC f p`             | doom/find-file-in-private-config |
| Sudo find / sudo this file | `SPC f u` / `SPC f U` | sudo                             |
| Revert (reload from disk)  | `SPC f v`             | revert-buffer                    |

---

## 4. Buffers

| Action                  | Bind                                 | Name                       |
| ----------------------- | ------------------------------------ | -------------------------- |
| Switch buffer (project) | `SPC ,`                              | switch-to-buffer (project) |
| Switch buffer (all)     | `SPC b b`                            | switch-buffer              |
| Next / prev buffer      | `SPC b n` / `SPC b p` or `[b` / `]b` | next/prev                  |
| Last buffer (toggle)    | `SPC `` ` ` ` / `SPC b l`            | alternate                  |
| Kill buffer             | `SPC b k` / `SPC b d`                | kill-buffer                |
| Kill all but this       | `SPC b m` (clean)                    |                            |
| Save buffer             | `SPC b s`                            | save                       |
| New empty buffer        | `SPC b N`                            | new                        |
| Scratch buffer          | `SPC b x`                            | scratch                    |
| ibuffer (manager)       | `SPC b i`                            | ibuffer                    |
| Bury / unbury           | `SPC b z`                            | bury                       |
| Revert all              | `SPC b R`                            |                            |

---

## 5. Windows (splits)

| Action                         | Bind                             |
| ------------------------------ | -------------------------------- |
| Split right / below            | `SPC w v` / `SPC w s`            |
| Move focus                     | `SPC w h/j/k/l` or `C-w h/j/k/l` |
| Cycle windows                  | `SPC w w`                        |
| Pick window (visual select)    | `SPC w SPC`                      |
| Close window                   | `SPC w c` / `C-w c`              |
| Close other windows (maximize) | `SPC w m` (or `SPC w o`)         |
| Swap / rotate                  | `SPC w r` / `SPC w R`            |
| Resize ↑↓←→                    | `C-w` then `+ - < >`             |
| Balance                        | `SPC w =`                        |
| Undo / redo window layout      | `SPC w u` / `SPC w C-r`          |
| Maximize current (zoom toggle) | `SPC w m m`                      |

---

## 6. Search & navigate (Consult/Vertico)

| Action                        | Bind             | Name            |
| ----------------------------- | ---------------- | --------------- |
| Search project (grep)         | `SPC s p`        | consult-ripgrep |
| Search this buffer            | `SPC s s`        | consult-line    |
| Search + replace (project)    | `SPC s r`        |                 |
| Search dir                    | `SPC s d`        |                 |
| Jump to symbol in buffer      | `SPC s i`        | imenu (consult) |
| Jump to symbol (open buffers) | `SPC s I`        | imenu-multi     |
| Search online (lookup)        | `SPC s o`        |                 |
| Find in current file (evil)   | `/` then `n`/`N` | evil-search     |
| Search word under cursor      | `*` / `#`        |                 |
| Jump list                     | `SPC s l`        | locate          |
| Resume last completion        | `SPC '`          | vertico-repeat  |

**In the Vertico minibuffer:** `C-j`/`C-k` (or arrows) move · `RET` accept · `TAB` complete · `C-SPC` preview · `M-RET` submit raw input · `C-;` Embark act · `C-c C-e` export to editable buffer (wgrep, bulk edit results, then save).

**Embark (`C-;` or `SPC a`):** act on candidate/thing-at-point (open, rename, grep, kill, copy path…). `C-h` after it lists actions.

---

## 7. Jumping in code (LSP / lookup)

| Action                     | Bind             | Name                 |
| -------------------------- | ---------------- | -------------------- |
| Go to definition           | `gd` / `SPC c d` | +lookup/definition   |
| Go to references           | `gD` / `SPC c D` | references           |
| Go to implementation       | `gI` / `SPC c i` | implementations      |
| Go to type definition      | `SPC c t`        | type-def             |
| Hover docs                 | `K` / `SPC c k`  | lookup/documentation |
| Back / forward (jumps)     | `C-o` / `C-i`    |                      |
| Find file at point         | `gf`             |                      |
| Search docs/dash           | `SPC s k`        | dictionary/docsets   |
| Jump to symbol (workspace) | `SPC c j`        |                      |

---

## 8. LSP / Code actions (eglot)

| Action                     | Bind                   | Name                       |
| -------------------------- | ---------------------- | -------------------------- |
| Code actions menu          | `SPC c a`              | eglot-code-actions         |
| Rename symbol              | `SPC c r`              | eglot-rename               |
| Format buffer/region       | `SPC c f`              | format (also auto on save) |
| Diagnostics list (project) | `SPC c x`              | consult-flymake            |
| Next / prev error          | `]e` / `[e`            | next/previous-error        |
| Error at point             | auto (eldoc echo area) | flymake                    |
| Eldoc / signature          | `K`                    | (echo area, auto)          |
| Imenu outline (buffer)     | `SPC s i` / `gO`       | consult-imenu / imenu      |
| Restart LSP server         | `M-x eglot-reconnect`  | eglot-reconnect            |
| Jump to definition / refs  | `gd` / `gD`            | +lookup                    |

Format-on-save is **on** (`:editor format +onsave`); JS/TS/web use project Prettier.

> **eglot vs lsp-mode:** this config runs `(lsp +eglot)`. eglot is built into Emacs 29+, lighter, uses native flymake/eldoc/xref. `SPC c j` = workspace symbols (via `consult-eglot`). Servers are installed manually (see `DEPENDENCIES.md`); eglot won't auto-install them. Switching to lsp-mode (richer UI: sideline/peek, `SPC c l` command map, `SPC c J` global symbols, dap debugging) = drop the `+eglot` flag + `doom sync`.

---

## 9. Code: fold, eval, comment

| Action                      | Bind                                             |
| --------------------------- | ------------------------------------------------ |
| Toggle fold                 | `za` (`zo` open / `zc` close)                    |
| Fold all / open all         | `zM` / `zR`                                      |
| Comment toggle (motion)     | `gc{motion}`, `gcc` line, `gc` in visual         |
| Eval region/expr            | `SPC c e` (`SPC c E` buffer, last-sexp at point) |
| Eval (overlay shows result) | `:tools eval +overlay` (inline result)           |
| Open REPL (mode aware)      | `SPC o r`                                        |
| Send to REPL                | `SPC c s` / `SPC m e` (per-mode)                 |

**Emacs Lisp / Lisp at point:** `gd` def · `K` docs · `SPC c e` eval-last-sexp.

---

## 10. Git (Magit)

| Action                      | Bind                  | Name         |
| --------------------------- | --------------------- | ------------ |
| Magit status (hub)          | `SPC g g`             | magit-status |
| Stage hunk/file             | `s` (in status)       |              |
| Unstage                     | `u`                   |              |
| Commit                      | `c c`                 |              |
| Push / pull                 | `P` / `F`             |              |
| Amend                       | `c a`                 |              |
| Branch menu                 | `b`                   |              |
| Log (current file)          | `SPC g L`             | magit-log    |
| Blame                       | `SPC g B`             | magit-blame  |
| Stage/revert hunk (gutter)  | `SPC g s` / `SPC g r` |              |
| Next / prev hunk            | `]d` / `[d` (gutter)  |              |
| Time machine (file history) | `SPC g t`             |              |
| Switch branch (checkout)    | `SPC g b`             |              |
| Init repo                   | `SPC g c r`           |              |

**Inside Magit:** `TAB` expand diff · `RET` visit · `g` refresh · `q` quit · `?` full keymap · in commit msg `C-c C-c` confirm, `C-c C-k` abort.

---

## 11. Projects & Workspaces

| Action                        | Bind                           | Name                      |
| ----------------------------- | ------------------------------ | ------------------------- |
| Switch project                | `SPC p p`                      | projectile-switch-project |
| Find file in project          | `SPC SPC`                      |                           |
| Search project                | `SPC s p`                      |                           |
| Run cmd / compile in project  | `SPC p c`                      |                           |
| Add / remove / forget project | `SPC p a` / `SPC p F`          |                           |
| Project sidebar (Treemacs)    | `SPC o p`                      | treemacs toggle           |
| Switch workspace (tab)        | `SPC TAB TAB`                  |                           |
| New / delete workspace        | `SPC TAB n` / `SPC TAB d`      |                           |
| Rename workspace              | `SPC TAB r`                    |                           |
| Next / prev workspace         | `gt` / `gT` or `SPC TAB ]`/`[` |                           |
| Switch to workspace N         | `SPC 1`…`SPC 9`                |                           |
| Load / save session           | `SPC TAB l` / `SPC TAB s`      |                           |

Each project opens its own **workspace** (persistent layout). Treemacs in sidebar: `?` help, `RET` open, `o v`/`o s` open in split.

---

## 12. Terminal (vterm)

| Action                   | Bind                      |
| ------------------------ | ------------------------- |
| Toggle vterm popup       | `SPC o t`                 |
| vterm fullscreen         | `SPC o T`                 |
| New vterm                | `SPC o t` (project root)  |
| Leave insert (to normal) | `ESC` (then evil motions) |
| Back to terminal input   | `i` / `a`                 |
| Paste into vterm         | `p` (normal) or `C-c C-y` |

vterm is a real PTY, so most TUI apps work. Use `M-x +vterm/toggle` if bound elsewhere.

---

## 13. Org mode (notes & tasks)

| Action                      | Bind                          |
| --------------------------- | ----------------------------- |
| Org capture                 | `SPC X` or `SPC n n`          |
| Agenda                      | `SPC o a`                     |
| Cycle fold (heading)        | `TAB` / `S-TAB` (global)      |
| New heading / subheading    | `M-RET` / `M-S-RET`           |
| Promote / demote heading    | `M-h` / `M-l` (or `M-←/→`)    |
| Move subtree up / down      | `M-k` / `M-j`                 |
| Toggle TODO state           | `SPC m t` or `t` (on heading) |
| Cycle TODO fast             | `S-←` / `S-→`                 |
| Set priority                | `SPC m #`                     |
| Schedule / deadline         | `SPC m s` / `SPC m d`         |
| Insert link                 | `SPC m l l`                   |
| Follow link / open at point | `RET` or `SPC m l o`          |
| Toggle checkbox             | `SPC m x` (or `C-c C-c`)      |
| Table: next cell / new row  | `TAB` / `RET`                 |
| Export dispatch             | `SPC m e`                     |
| Insert timestamp            | `SPC m d t`                   |
| Toggle inline images        | `SPC m I`                     |

`localleader` = `SPC m` in org. `C-c C-c` is the universal "act on thing" (tables, checkboxes, src blocks, tags).

---

## 14. Org-roam (Zettelkasten / Obsidian-style)

| Action                   | Bind                      | Name                 |
| ------------------------ | ------------------------- | -------------------- |
| Find / create node       | `SPC n r f`               | org-roam-node-find   |
| Insert node link         | `SPC n r i`               | org-roam-node-insert |
| Toggle backlinks buffer  | `SPC n r b` / `SPC n r r` | roam-buffer          |
| Capture to roam          | `SPC n r c`               | roam-capture         |
| Daily note today         | `SPC n r d` then `d`/`t`  | dailies              |
| Graph view (org-roam-ui) | `M-x org-roam-ui-mode`    | browser graph        |
| Add tag / alias / ref    | `SPC n r t` / `a` / `R`   |                      |

Notes live in `~/org/roam`. DB autosync is on. `org-roam-ui` opens an interactive graph in the browser (Option B note-thinking workflow).

---

## 15. Notes namespace (`SPC n`)

| Action                     | Bind                  |
| -------------------------- | --------------------- |
| Org capture                | `SPC n n`             |
| Agenda                     | `SPC n a`             |
| Org directory file         | `SPC n f`             |
| Roam find                  | `SPC n r f`           |
| Store link / insert stored | `SPC n l` / `SPC n L` |
| Search org notes           | `SPC n s`             |
| Today's journal            | `SPC n j`             |

---

## 16. Help & discovery (learn the system)

| Action                     | Bind                          | Name              |
| -------------------------- | ----------------------------- | ----------------- |
| Doom manual / module index | `SPC h d h`                   | doom-help         |
| Describe key               | `SPC h k`                     | describe-key      |
| Describe function          | `SPC h f`                     |                   |
| Describe variable          | `SPC h v`                     |                   |
| Describe mode              | `SPC h m`                     |                   |
| Find function/var source   | `SPC h C-f` / `SPC h C-v`     |                   |
| Which-key top-level        | `SPC h b b`                   | describe-bindings |
| Reload Doom config         | `SPC h r r`                   | doom/reload       |
| Doom doctor                | `M-x doom/doctor`             |                   |
| Open Doom docs for module  | hover module in init.el + `K` |                   |
| Apropos (search docs)      | `SPC h a`                     |                   |

**Discovery loop:** press a prefix (`SPC c`, `SPC g`, `SPC n`…) and **read which-key**. Everything is self-documenting. `SPC h b b` dumps all binds; search it.

---

## 17. Toggles & UI (`SPC t`)

| Action                | Bind               |
| --------------------- | ------------------ |
| Line numbers          | `SPC t l`          |
| Visual line wrap      | `SPC t w`          |
| Flymake/flycheck      | `SPC t f`          |
| Fullscreen frame      | `SPC t F`          |
| Zen / writeroom       | `SPC t z`          |
| Big font (presenting) | `SPC t b`          |
| Theme switch (live preview) | `SPC : consult-theme` |
| Read-only             | `SPC t r`          |
| Indent guides         | `SPC t i`          |
| Minimap               | `M-x minimap-mode` |

---

## 18. The `SPC` namespaces (mental map)

| Prefix    | Domain                                     |
| --------- | ------------------------------------------ |
| `SPC f`   | files                                      |
| `SPC b`   | buffers                                    |
| `SPC w`   | windows                                    |
| `SPC s`   | search                                     |
| `SPC p`   | projects                                   |
| `SPC c`   | code (LSP/eval)                            |
| `SPC g`   | git                                        |
| `SPC o`   | open (term, dired, treemacs, agenda, repl) |
| `SPC n`   | notes / org / roam                         |
| `SPC t`   | toggles                                    |
| `SPC h`   | help                                       |
| `SPC q`   | quit / session                             |
| `SPC TAB` | workspaces                                 |
| `SPC m`   | localleader (mode-specific)                |
| `SPC a`   | embark act                                 |
| `SPC :`   | M-x · `SPC ;` eval expression              |

---

## 19. Registers, macros, marks (power user)

| Action                           | Bind                    |
| -------------------------------- | ----------------------- |
| Record macro / stop              | `q{reg}` … `q`          |
| Play macro / repeat last         | `@{reg}` / `@@`         |
| Yank to register / paste         | `"{reg}y` / `"{reg}p`   |
| Set mark / jump to mark          | `m{a}` / `` `{a} ``     |
| Jump to last edit                | `g;` / `g,`             |
| Increment / decrement number     | `C-a` / `C-x`           |
| Repeat last ex command           | `:@:`                   |
| Visual block insert (multi-line) | `C-v` … `I`/`A` … `ESC` |

---

## 20. Daily-driver workflow recipes

- **Open project & start coding:** `SPC p p` → `SPC SPC` → edit → `gd`/`gr` to navigate → `SPC c a` code action → save (auto-format).
- **Find + bulk edit across project:** `SPC s p` (ripgrep) → `C-c C-e` (export wgrep) → edit → `:w` → review → `SPC g g` to commit.
- **Refactor symbol everywhere:** `SPC c r` (LSP rename) or `SPC s r` (search+replace).
- **Git flow:** `SPC g g` → stage `s` → `c c` write msg → `C-c C-c` → push `P p`.
- **Jump between work contexts:** projects = workspaces; `SPC 1..9` or `SPC TAB TAB`.
- **Note while coding:** `SPC n r f` (find/make node) or `SPC n n` (capture); non-destructive to your code window (popup).
- **REPL-driven (Lisp/Py):** `SPC o r` open REPL → `SPC c e` eval at point → iterate.
- **Terminal task:** `SPC o t` popup vterm → run → `ESC` to scroll → `q` dismiss.

---

## 21. AI tools (Option B, wiring later)

Not enabled yet (`:tools llm` and `gptel` are commented out). When turned on, expect (Doom `:tools llm` defaults):

| Action              | Likely bind            | Name               |
| ------------------- | ---------------------- | ------------------ |
| Open LLM chat       | `SPC RET` or `SPC a a` | +llm/start (gptel) |
| Send region to LLM  | `SPC a s`              | gptel-send         |
| Rewrite region      | `SPC a r`              | gptel-rewrite      |
| Menu / model select | `SPC a m`              | gptel-menu         |

REPL + LLM + code-as-data is the Option-B endgame (talk to the codebase via Sly/eglot context). Revisit `docs/option-b-vision.md` when enabling.

---

### Pocket card (the 12 you'll use hourly)

`SPC SPC` file · `SPC ,` buffer · `SPC s p` grep · `gd` def · `gr` refs · `K` docs · `SPC c a` action · `SPC c r` rename · `SPC g g` git · `SPC w v` split · `SPC o t` term · `SPC :` command
