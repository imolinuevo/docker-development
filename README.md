# Docker dev environment

Arch Linux container with `tmux` and `neovim` (NvChad-based config), intended for use with Docker Desktop on Windows.

## What's included

- Arch Linux (`archlinux:base-devel`)
- `tmux` + TPM + `tokyo-night-tmux` plugin (copied from `arch/.config/tmux`)
- `neovim` + NvChad config (copied from `arch/.config/nvim`)
- `oh-my-bash` installed by default (`/root/.oh-my-bash`, `~/.bashrc` configured with the `ht` theme)
- Neovim plugins preinstalled at image build time (`lazy.nvim` sync/restore)
- Runtime deps for the configured plugins/tools:
  - `git`, `ripgrep`, `fd`, `nodejs`/`npm`, `python`, `unzip`/`tar`/`gzip`
  - LSP servers: `html`, `cssls` (`vscode-langservers-extracted`), `typescript-language-server` (`ts_ls`), `@angular/language-server`, `@tailwindcss/language-server`
  - TypeScript pinned to `6.0.3` (newer 7.x removed `tsserver.js`/`tsserverlibrary.js` needed by `ts_ls` and `angularls`)
  - Formatters: `stylua`, `prettier` (used by `conform.nvim`)

## Build

```bash
docker compose build
```

## Run

```bash
docker compose run --rm dev
```

This starts `tmux` inside the container. The working directory is `/workspace` and code lives inside the container (no host folder is mounted).

## Notes

- The image copies `arch/.config` to `/root/.config`. `.git` directories are excluded from the build context via `.dockerignore`.
- Neovim plugins are installed during image build. If you change `arch/.config/nvim/lazy-lock.json` or plugin config, rebuild the image.
- `tmux` plugins are included from this repo (`tpm`, `tokyo-night-tmux`). TPM is configured to run from `~/.config/tmux/plugins/tpm/tpm`.
- The config enables LSP servers: `html`, `cssls`, `ts_ls`, `angularls`, `tailwindcss`. Install any additional language servers you need by extending the `Dockerfile`.