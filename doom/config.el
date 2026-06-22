;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "Your Name"
;;       user-mail-address "your email")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
;; (setq doom-theme 'doom-one)

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type 'relative)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")


;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `with-eval-after-load' block, otherwise Doom's defaults may override your
;; settings. E.g.
;;
;;   (with-eval-after-load 'PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look them up).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.

;; My personal settings. Nothing too fancy yet.

;; --- Appearance ---
(setq doom-theme 'doom-one)
;; Primary font is a Nerd-patched mono (installed by the bootstrap scripts) so
;; normal text AND glyphs render. "Symbols Nerd Font Mono" is symbols-only and
;; must NOT be the main font; it is used as the dedicated symbol font instead.
(setq doom-font (font-spec :family "JetBrainsMono Nerd Font" :size 14)
      doom-symbol-font (font-spec :family "Symbols Nerd Font Mono"))

;; --- Evil / Motions ---
(setq evil-want-fine-undo t)
(setq evil-respect-visual-line-mode t)

;; Better defaults
(setq-default
 delete-by-moving-to-trash t
 window-combination-resize t
 x-stretch-cursor t)

;; --- Webdev (React + TS/JS) ---
;; The (web +tree-sitter) module and :tools tree-sitter handle parsing; the
;; :editor format (+onsave) module runs Prettier on save. Doom prefers a
;; project-local node_modules/.bin/prettier when present (see DEPENDENCIES.md).

;; --- Common Lisp ---
;; Sly + SBCL come from the (common-lisp) module in init.el. SBCL is already
;; the default; this just states it explicitly. M-x sly starts the REPL.
(setq sly-lisp-implementations '((sbcl ("sbcl"))))

;; --- Notes / Org ---
;; org-roam itself is provided by the (org +roam) module in init.el. Point it
;; at our roam directory, make sure that directory exists, then enable DB
;; autosync once org-roam has loaded.
(setq org-roam-directory "~/org/roam")
(make-directory org-roam-directory t)
(after! org-roam
  (setq org-roam-completion-everywhere t)
  (org-roam-db-autosync-mode +1))

;; Makes linking between Emacs and Obsidian easier while I migrate
(setq org-id-link-to-org-use-id t)

;; --- Navigation ---
;; consult, embark, marginalia and orderless are all bundled with the
;; :completion (vertico +icons) module, so there's nothing to require here.

;; --- Emoji ---
;; The :ui emoji module enables `global-emojify-mode' from `doom-first-buffer-hook'.
;; Two daemon-specific problems, both fixed here at config-load time (NOT inside
;; an `after!' block, which wouldn't run until emojify lazy-loads — too late):
;;
;; 1. The hook races daemon startup and errors "Selecting deleted buffer". So in
;;    a daemon we wait for the first real frame before enabling emoji.
;; 2. On first activation emojify wants to DOWNLOAD its emoji image set and asks
;;    a yes/no question. In a daemon that prompt has no frame to show in and
;;    blocks the whole server ("Server not responding"). We use the +unicode
;;    style (emoji render as font glyphs — no images needed), so just disable the
;;    download/prompt entirely.
(setq emojify-download-emojis-p nil)
(when (daemonp)
  (remove-hook 'doom-first-buffer-hook #'global-emojify-mode)
  (add-hook 'server-after-make-frame-hook #'global-emojify-mode))

;; --- Misc ---
(use-package! gcmh
  :config (gcmh-mode 1))