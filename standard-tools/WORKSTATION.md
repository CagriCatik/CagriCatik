# Reproducible engineering workstation

Reference snapshot: 2026-12-06. Windows 11-class host build 26300, ASUS ROG NUC 15 (Core Ultra 9 275HX, RTX 5080 Laptop GPU, 16 GiB VRAM), Ubuntu 24.04.5 under WSL2. This is a **verified-session log, not a fully automated image**. Tool versions can change.

## Principles

- Keep personal projects under `C:\Workspace` and Linux-native projects under `~/workspace`. Do not build ROS or Yocto under `/mnt/c`.
- **No automatic cloning, no global Python package pile, no unattended OS changes.** Preview the installation plan and opt into each phase.
- Preserve the profile `README.md`; this documentation lives in `standard-tools/`.
- Use project-specific `.venv` environments with `uv`; keep model downloads, datasets and build caches out of Git.
- Never commit credentials, GitHub tokens, SSH keys, private telemetry or local absolute paths containing personal identifiers to generated inventories.
- Avoid coupling Windows and Linux environments: the two systems have separate PATHs, package managers, SSH/gh credentials and VS Code extension hosts.

## Entry points

| File | Purpose |
| --- | --- |
| [SETUP.md](SETUP.md) | Existing WinGet profile installer and operating instructions |
| [packages.json](packages.json) | Existing curated package groups |
| [extensions.json](extensions.json) | Existing VS Code extension selections |
| [workstation/README.md](workstation/README.md) | Setup phases and validation evidence |
| [workstation/STATUS.md](workstation/STATUS.md) | Confirmed, partial and unverified milestones |
| [workstation/troubleshooting.md](workstation/troubleshooting.md) | Errors encountered and precise recovery steps |
| [workstation/windows.ps1](workstation/windows.ps1) | Read-only checks; optional workspace creation with a flag |
| [workstation/linux.sh](workstation/linux.sh) | Read-only checks; optional Linux workspace creation with a flag |
| [workstation/winget-additions.json](workstation/winget-additions.json) | Optional packages; not installed automatically |

### Typical use

```powershell
cd standard-tools
.\installer.ps1 -Profile System,Development -PlanOnly
.\vscode-extensions.ps1 -PlanOnly
.\workstation\windows.ps1
.\workstation\windows.ps1 -CreateWorkspace
```

```bash
bash standard-tools/workstation/linux.sh
bash standard-tools/workstation/linux.sh --create-workspace
```

Read each section before performing installations. Scripts are conservative; they do not silently elevate permissions or log in to services.

## Setup order

1. Windows Terminal, PowerShell, WinGet, Git, VS Code, Python 3.12/3.13, uv, Node, CMake, Ninja, MSVC Build Tools.
2. WSL2 Ubuntu 24.04, kernel, Linux build tools, Docker Desktop WSL integration, WSLg and GPU tests.
3. NVIDIA host driver, CUDA 12.8 compiler, PyTorch cu128, Ollama, llama.cpp GPU build and local API.
4. GitHub Windows + Linux auth, VS Code Remote WSL and selected extensions, Codex + Claude Code; Continue/Cline configuration separately.
5. ROS2 Jazzy, RViz2, Gazebo Harmonic, ros_gz_bridge, then Nav2 and SLAM integration tests.
6. Yocto Poky Scarthgap, shared download and sstate cache, BitBake parsing, image build, QEMU.
7. STM32 and Unity are separate optional tracks; installation does not equal validation.

Further detail is documented in [workstation/README.md](workstation/README.md).

## Safety and change management

`installer.ps1` is the established WinGet installer; its package catalog is not rewritten here. Any security warning (hash mismatch, unsigned artifact, unexpected admin requirement, download integrity failure) must be investigated rather than bypassed. For GitHub CLI, OS credential-store support and permissions must be reviewed; `gh auth setup-git` configures Git but does not encrypt `~/.config/gh/hosts.yml`.

Before using the workstation for sensitive work, confirm Windows updates, disk encryption, backups, endpoint permissions and API binding to loopback. Keep the local llama.cpp server on `127.0.0.1` until authentication and CORS are deliberately configured.
