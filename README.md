# Doom Emacs Setup

This is my Doom Emacs configuration. I wanted one environment that feels good for Vim motions and that handles all other dev and information organization tasks.

I got tired of VS Code, Obsidian, and the terminal. The goal is to eventually have most of my work (coding + thinking) happen in one place without fighting the tools.

## How This Repo is Organized

I split this into two paths so I don't overwhelm myself while I'm still learning.

### Option A (What I'm Actually Using)

This is the current, practical setup. It's focused on being fast and usable without too much complexity. It includes:

- Solid Vim motions through Doom + Evil
- Good support for React/TypeScript work (with Prettier on save)
- Proper Sly setup for Common Lisp
- Decent navigation and search
- A basic but usable Org + org-roam foundation (with some Obsidian compatibility for now)

This is what the install scripts set up. It's meant to be something I can actually rely on while I get comfortable.

### Option B (Stretch Goal)

This lives in `docs/option-b-vision.md`. It's the more ambitious version of what I eventually want — better notes system, deeper AI integration, faster workflows, etc.

I'm not building it yet. Right now I'm keeping things simpler so I can actually learn and use the environment instead of constantly tweaking it. I'll revisit Option B once the basics feel natural.

## Quick Start

Clone the repo and run the install script for your system:

```bash
git clone https://github.com/yourusername/doom-bootstrap.git ~/dotfiles/doom-bootstrap
cd ~/dotfiles/doom-bootstrap

# macOS
./install-macos.sh

# WSL2 + Ubuntu
./install-wsl2.sh
```

After it finishes, your personal config lives in the doom/ folder of this repo and gets symlinked to ~/.config/doom.

## Notes

The leader key is SPC (standard Doom behavior).
Most of the navigation stuff lives under SPC s and SPC f.
I enabled C, C++, Python and Lua by default.
Common Lisp uses Sly (not SLIME).

This setup will probably change as I use it more and figure out what I actually need. For now, this feels like a good place to start.