# Neovim setup installer (Fedora). Usage: make install
NVIM_DIR  := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
CONFIG    := $(HOME)/.config/nvim
NPM_PREFIX := $(HOME)/.local

DNF_PKGS := neovim git make gcc gcc-c++ ripgrep fd-find curl unzip nodejs npm golang tmux
NPM_PKGS := typescript typescript-language-server vscode-langservers-extracted \
            graphql-language-service-cli eslint_d
GO_PKGS  := golang.org/x/tools/gopls@latest

.PHONY: install system link packer lsp formatters clean

install: system link packer lsp formatters
	@echo "Done. Run nvim."

# system packages (needs sudo)
system:
	sudo dnf install -y $(DNF_PKGS) clang-tools-extra

# symlink repo dir -> ~/.config/nvim, create undodir
link:
	mkdir -p $(HOME)/.config $(HOME)/.vim/undodir
	@if [ -L "$(CONFIG)" ] || [ ! -e "$(CONFIG)" ]; then \
	  ln -sfn "$(NVIM_DIR)" "$(CONFIG)"; \
	else \
	  echo "$(CONFIG) exists and is not a symlink; move it first"; exit 1; \
	fi

# bootstrap packer + install all plugins and treesitter parsers
packer: link
	nvim --headless -c 'autocmd User PackerComplete quitall' -c 'PackerSync'
	nvim --headless -c 'TSUpdateSync' -c 'quitall'

# language servers
lsp:
	npm install -g --prefix $(NPM_PREFIX) $(NPM_PKGS)
	go install $(GO_PKGS)
	rustup component add rust-analyzer rustfmt

# formatters
formatters:
	cargo install stylua

clean:
	rm -f $(CONFIG)
