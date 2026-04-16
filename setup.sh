#!/bin/bash

# ==============================================================================
# Development Environment Setup Script
# Targets: Debian/Ubuntu
# ==============================================================================

set -e

# Retry function for network operations
retry() {
    local n=1
    local max=3
    local delay=5
    while true; do
        "$@" && break || {
            if [[ $n -lt $max ]]; then
                ((n++))
                echo "⚠️ Command failed. Attempt $n/$max in $delay seconds..."
                sleep $delay
            else
                echo "❌ Command failed after $n attempts."
                return 1
            fi
        }
    done
}

echo "🚀 Starting setup of development environment..."

# 1. Update and install base utilities
echo "📦 Updating system and installing base utilities..."
sudo apt-get update
sudo apt-get install -y \
    curl \
    wget \
    git \
    jq \
    unzip \
    file \
    apt-transport-https \
    ca-certificates \
    software-properties-common \
    gnupg \
    lsb-release

# 2. Add Third-party Repositories (Docker, GitHub CLI, Helm)
echo "🔑 Adding third-party repositories..."

# Docker
if [ ! -f /usr/share/keyrings/docker-archive-keyring.gpg ]; then
    retry curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg || echo "⚠️ Warning: Failed to add Docker GPG key."
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
fi

# GitHub CLI
if [ ! -f /usr/share/keyrings/githubcli-archive-keyring.gpg ]; then
    retry curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo gpg --dearmor -o /usr/share/keyrings/githubcli-archive-keyring.gpg || echo "⚠️ Warning: Failed to add GitHub CLI GPG key."
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
fi

# 3. Install Tools via Apt
echo "🛠️ Installing languages and tools via apt..."
sudo apt-get update

install_pkg() {
    echo "Installing $1..."
    sudo apt-get install -y "$1" || echo "⚠️ Warning: Failed to install $1. Skipping..."
}

install_pkg "docker-ce"
install_pkg "docker-ce-cli"
install_pkg "containerd.io"
install_pkg "gh"
install_pkg "python3"
install_pkg "python3-pip"
install_pkg "default-jdk"

# 4. Install Node.js via NVM
echo "🟢 Installing Node.js via NVM..."
if [ ! -d "$HOME/.nvm" ]; then
    retry curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
fi

# Export NVM_DIR and load nvm for the current session
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# Install LTS version of Node.js
nvm install --lts
nvm use --lts

# 5. Install AI CLIs (Gemini & Claude)
echo "🤖 Installing Gemini CLI and Claude Code..."
npm install -g @google/gemini-cli @anthropic-ai/claude-code

# 6. Install VS Code CLI
echo "💻 Installing VS Code CLI..."
if ! command -v code &> /dev/null; then
    # Download and install using the official direct link for linux-x64 or linux-arm64
    ARCH=$(uname -m)
    VSCODE_ARCH="x64"
    if [[ "$ARCH" == "aarch64" || "$ARCH" == "arm64" ]]; then
        VSCODE_ARCH="arm64"
    fi
    
    echo "Detecting architecture: $ARCH -> Using VS Code linux-$VSCODE_ARCH"
    
    # Using the update API URL which is more stable for redirects
    retry curl -Lk "https://update.code.visualstudio.com/latest/cli-linux-$VSCODE_ARCH/stable" --output vscode_cli.tar.gz
    
    if [ -f vscode_cli.tar.gz ] && [ $(stat -c%s vscode_cli.tar.gz) -gt 1000 ]; then
        tar -xf vscode_cli.tar.gz
        sudo mv code /usr/local/bin/code
        rm vscode_cli.tar.gz
        echo "✅ VS Code CLI installed successfully."
    else
        echo "⚠️ Warning: VS Code CLI download failed (file too small or missing). Skipping..."
        rm -f vscode_cli.tar.gz
    fi
fi

# 7. Final Configuration
echo "✅ Setup complete!"
echo "-------------------------------------------------------"
echo "Next Steps:"
echo "1. Source your profile to use NVM: source ~/.bashrc"
echo "2. Authenticate with GitHub: gh auth login (Choose 'Device code')"
echo "3. (Optional) Set up Docker permissions: sudo usermod -aG docker \$USER (Requires logout/login)"
echo "4. Start VS Code Web Server to use in your browser: code serve-web --port 8080"
echo "   (Alternatively, use 'code tunnel' if you want to connect your local Desktop VS Code)"
echo "5. Authenticate with AI tools:"
echo "   - Gemini: gemini config"
echo "   - Claude: claude-code login (or similar)"
echo "-------------------------------------------------------"
