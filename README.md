# Team Dev Environment (WSL Ubuntu + Nix + Home Manager)

Nix-based development environment for the team on WSL Ubuntu. It installs and configures `git`, `gh`, `az`, `terraform`, `kubectl`, Zsh + Oh My Posh, FiraCode Nerd Font, and the Everforest Dark Hard terminal profile.

## 1. Prerequisites (Windows)

1. **Install WSL:** Open the **Company Portal** app on your PC, go to **Apps > Windows Subsystem for Linux**, and install it (or run `wsl --install` in an elevated PowerShell). Restart your PC if prompted.
2. **Install Ubuntu 24.04:** Open PowerShell as Administrator and run:
   ```powershell
   wsl --install -d Ubuntu-24.04
   ```

Open Ubuntu once installed and create your Linux username and password.
3. **Install the VS Code WSL Extension:** On Windows, open VS Code, go to Extensions (`Ctrl+Shift+X`), and install **WSL** (`ms-vscode-remote.remote-wsl`) so VS Code uses Ubuntu's Git and Nix binaries cleanly.


## 2. Corporate Network Setup (DNS & Root Certificate)

Corporate VPNs and deep-packet-inspection proxies break WSL's auto-generated DNS and reject HTTPS connections until `MHKinternalCA` is trusted. Complete these two steps inside Ubuntu before running the bootstrap script.

### A. Fix DNS Resolution

1. Disable automatic `resolv.conf` generation in `/etc/wsl.conf`:
```bash
sudo tee /etc/wsl.conf << 'EOF'
[network]
generateResolvConf = false
EOF
```


2. Replace `/etc/resolv.conf` with static nameservers (use internal corporate DNS IPs if required, otherwise Cloudflare/Google):
```bash
sudo rm -f /etc/resolv.conf
sudo tee /etc/resolv.conf << 'EOF'
nameserver 1.1.1.1
nameserver 8.8.8.8
EOF
```


3. Restart WSL from **Windows PowerShell**:
```powershell
wsl --shutdown
```

### B. Import the Corporate Root Certificate (`MHKinternalCA`)

1. **On Windows:** Press `Win + R`, run `certlm.msc`, and go to **Trusted Root Certification Authorities > Certificates**.
2. Right-click **`MHKinternalCA`** (valid until 2032 — ignore the expired `MHKRootCA` entries), select **All Tasks > Export...**, choose **Base-64 encoded X.509 (.CER)**, and save it to `C:\Temp\MHKinternalCA.crt` *(Windows will save it as `MHKinternalCA.crt.cer`)*.
3. **In Ubuntu WSL:** Copy the certificate into Ubuntu's trust store (ensuring a `.crt` extension) and export the certificate variables for your current session:

```bash
sudo cp /mnt/c/Temp/MHKinternalCA.crt.cer /usr/local/share/ca-certificates/MHKinternalCA.crt
sudo update-ca-certificates
export SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt
export NIX_SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt
```

## 3. Install the Dev Environment

> **Note:** Before a new team member runs this, ensure their WSL username (`whoami`) is added to the user list in `flake.nix`.

1. Run the bootstrap script inside Ubuntu WSL:
```bash
curl -fsSL [https://raw.githubusercontent.com/DeMeerleerGilles/dev-environment-nix/refs/heads/main/bootstrap.sh](https://raw.githubusercontent.com/DeMeerleerGilles/dev-environment-nix/refs/heads/main/bootstrap.sh) | bash
```

2. **If `bootstrap.sh` fails to clone over SSH** (corporate proxies block outbound SSH on ports 22 and 443), finish the clone and switch over HTTPS:
```bash
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
mkdir -p ~/.config
nix shell nixpkgs#git -c git clone [https://github.com/DeMeerleerGilles/dev-environment-nix.git](https://github.com/DeMeerleerGilles/dev-environment-nix.git) ~/.config/dev-env
cd ~/.config/dev-env
nix run home-manager/master -- switch --flake ".#$(whoami)@wsl"
```


3. Close and reopen your Ubuntu terminal (or run `exec zsh`) to activate Zsh and Oh My Posh.
4. Authenticate GitHub CLI over **HTTPS** so you can push changes:
```bash
gh auth login
```
*(Select **GitHub.com** → **HTTPS** → **Yes** to authenticate Git with your GitHub credentials.)*

## 4. What's in This Repo

* `flake.nix` — Entrypoint; declares one `homeConfiguration` per team member username (`<username>@wsl`).
* `home.nix` — Environment definition: packages, Git/GH config, Zsh + Oh My Posh, FiraCode Nerd Font, Everforest Dark Hard terminal profile, and `SSL_CERT_FILE` / `NIX_SSL_CERT_FILE` session variables.
* `bootstrap.sh` — One-shot setup script that installs Determinate Nix, clones this repository to `~/.config/dev-env`, and applies Home Manager.


## 5. Day-to-Day Maintenance

### Customizing Your Git Identity

`home.nix` ships with placeholder Git user/email values:

* **Quick local edit:** Update your `userName` and `userEmail` locally in `~/.config/dev-env/home.nix` without committing them upstream, then re-run `home-manager switch`.
* **Clean separation:** Store your personal identity in an untracked `~/.config/git/local.nix` file and pull it in via `programs.git.includes`.

### Adding a New Team Member

1. Add their WSL username to the list in `flake.nix`:
```nix
[ "gilles" "alice" "bob" "new-person" ]
```

2. Commit and push via HTTPS (`gh auth login`), then have them run Section 3.

