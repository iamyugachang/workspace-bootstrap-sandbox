# Dev Tools Setup

This repository contains a shell script to quickly bootstrap a development environment on a clean Debian/Ubuntu Linux VM (e.g., in a web-based sandbox).

## Quick Start

1. **Copy the script to your VM:**
   You can either clone this repo or just copy the `setup.sh` content.

   If you have `curl` on the VM:

   ```bash
   # curl -O https://raw.githubusercontent.com/YOUR_USERNAME/YOUR_REPO/main/setup.sh
   curl -O https://raw.githubusercontent.com/iamyugachang/workspace-bootstrap-sandbox/main/setup.sh
   chmod +x setup.sh
   ```

2. **Run the script:**

   ```bash
   ./setup.sh
   ```

   _Note: The script uses `sudo` for package installations._

3. **Post-Installation:**
   Follow the instructions printed at the end of the script to:
   - Authenticate with GitHub (`gh auth login`).
   - Start a VS Code Tunnel (`code tunnel`).
   - Configure your AI CLIs (Gemini & Claude).

## Testing with Docker

To test this script locally before running it on your production VM, you can use a light Ubuntu container:

```bash
# Start a fresh Ubuntu container and mount the current directory
docker run -it --rm -v $(pwd):/workspace -w /workspace ubuntu:22.04 bash

# Inside the container, you need to install sudo first (since base images don't have it)
apt-get update && apt-get install -y sudo

# Run the setup script
./setup.sh
```

## Using VS Code in the Browser

Since your sandbox is browser-based, you can run a full VS Code instance directly in a new browser tab:

1.  **On the VM (after setup):**
    ```bash
    code serve-web --port 8080 --accept-server-license-terms
    ```
2.  **Access:**
    - If your sandbox environment allows direct port access, navigate to `http://<VM_IP>:8080`.
    - **Note:** If the sandbox blocks local ports, you can still use `code tunnel` to get a public `vscode.dev` URL that works anywhere.

## Included Tools

- **Version Control**: Git, GitHub CLI (`gh`)
- **Languages**: Node.js (via NVM), Python 3, Java (OpenJDK)
- **AI Assistants**: Gemini CLI, Claude Code
- **DevOps**: Docker
- **Remote Dev**: VS Code CLI (Tunnels)
- **Utilities**: curl, wget, jq, unzip, file
