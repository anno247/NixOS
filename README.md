# NixOS Configuration

> [!IMPORTANT]
> This configuration is tailored to my personal setup and **WILL NOT** work correctly on your system out of the box. 
> Treat it as a starting point and adapt it to your own hardware, preferences, and requirements.

## 🛠️ Setup

To get started, follow these steps to clone and apply the configuration.

### 1. Clone the Repository
```bash
git clone https://github.com/anno247/NixOS.git ~/NixOS
```

### 2. Prepare the Configuration
```bash
# Remove default hardware config and configuration
rm ~/NixOS/hardware-configuration.nix
sudo rm /etc/nixos/configuration.nix

# Apply the new configuration
sudo cp -a ~/NixOS/. /etc/nixos
```

### 3. Configure Authentication
For flake operations that require GitHub access, create a local secret file:

```bash
# Create the secret file and add your GitHub PAT
echo "YOUR_GITHUB_TOKEN_HERE" | sudo tee /etc/nixos/github-token.secret

# Make it visible to Nix without committing it to Git
git -C "/etc/nixos" add -f -N "github-token.secret"
```

### 4. Apply & Reboot
```bash
sudo nixos-rebuild switch --flake /etc/nixos#nixos
reboot
```
