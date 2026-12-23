# Docker dev environment (Arch Linux + tmux + neovim)
# Build: docker compose build
# Run:   docker compose run --rm dev

FROM archlinux:base-devel

ENV LANG=C.UTF-8
ENV TERM=xterm-256color
ENV SHELL=/bin/bash

# System packages and plugin/runtime dependencies
RUN pacman -Syu --noconfirm \
    && pacman -S --noconfirm --needed \
        neovim \
        tmux \
        git \
        curl \
        unzip \
        tar \
        gzip \
        ripgrep \
        fd \
        nodejs \
        npm \
        stylua \
        python \
        bash \
        ca-certificates \
        openssh \
    && pacman -Scc --noconfirm

# LSP servers and formatters used by the Neovim config
# (html/cssls come from vscode-langservers-extracted; prettier/stylua used by conform.nvim)
# TypeScript is pinned to 6.0.3: newer 7.x removed tsserver.js/tsserverlibrary.js,
# which breaks both ts_ls and angularls.
RUN npm install -g \
        typescript@6.0.3 \
        typescript-language-server \
        @angular/language-server \
        @angular/language-service \
        @tailwindcss/language-server \
        vscode-langservers-extracted \
        prettier

# Install oh-my-bash (default bash experience)
RUN git clone --depth=1 https://github.com/ohmybash/oh-my-bash.git /root/.oh-my-bash \
    && cp /root/.oh-my-bash/templates/bashrc.osh-template /root/.bashrc \
    && sed -i 's/^OSH_THEME=.*/OSH_THEME="ht"/' /root/.bashrc \
    && printf '\n[[ -f ~/.bashrc ]] && . ~/.bashrc\n' > /root/.bash_profile

# Copy Neovim/tmux configuration
# (plugin .git directories are excluded via .dockerignore)
COPY arch/.config /root/.config

# Ensure tmux plugins are present and entrypoints are executable.
# The config expects TPM at ~/.config/tmux/plugins/tpm/tpm and uses tokyo-night-tmux.
RUN mkdir -p /root/.config/tmux/plugins \
    && if [ ! -d /root/.config/tmux/plugins/tpm ]; then \
         git clone --depth=1 https://github.com/tmux-plugins/tpm /root/.config/tmux/plugins/tpm; \
       fi \
    && if [ ! -d /root/.config/tmux/plugins/tokyo-night-tmux ]; then \
         git clone --depth=1 https://github.com/janoamaral/tokyo-night-tmux /root/.config/tmux/plugins/tokyo-night-tmux; \
       fi \
    && chmod +x /root/.config/tmux/plugins/tpm/tpm \
    && find /root/.config/tmux/plugins -type f \( -name '*.sh' -o -name '*.tmux' -o -path '*/bin/*' \) -exec chmod +x {} +

# Preinstall Neovim plugins (lazy.nvim + NvChad + plugins from lazy-lock.json)
# Then warm up base46 cache / treesitter parsers used by NvChad.
RUN nvim --headless "+Lazy! restore" "+qa" \
    && nvim --headless "+Lazy! sync" "+qa"

# Default working directory (code lives inside the container)
WORKDIR /workspace

# Start in tmux by default
CMD ["tmux"]