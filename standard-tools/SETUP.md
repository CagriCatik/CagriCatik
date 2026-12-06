# Windows workstation setup

Run from this directory using your own Windows account (not a different administrator account).
Use an elevated terminal for system-wide installers if needed. Update Windows and install
the model-specific ASUS and NVIDIA drivers first. Update App Installer if WinGet is missing.

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\installer.ps1 -Profile All -PlanOnly
.\installer.ps1 -Profile Diagnostics
.\diagnostics.ps1
.\installer.ps1 -Profile System,Development
```

The default profile is System + Development. Optional profiles: Engineering, AI,
Containers, Diagnostics, Utilities, Communication. Use `-Profile All` explicitly
to install every group. Packages are managed by WinGet; no duplicate package manager,
fixed installer URLs or automatic repository cloning. Existing packages are not
deliberately upgraded. Logs are written under logs/. Exact versions are not pinned;
the source provides its current versions. Inspect the plan before installing;
installing accepts WinGet package and source agreements.

Open a new terminal as your normal account to install your VS Code extensions:
```powershell
.\vscode-extensions.ps1 -PlanOnly
.\vscode-extensions.ps1
```
This does not overwrite editor settings. AI coding extensions (Continue, Cline, Copilot) are included in the list;
no accounts, API keys, model endpoints or agent permissions are configured. Edit extensions.json
to remove extensions you do not need.

For WSL2, run separately in an elevated terminal:
```powershell
wsl --install -d Ubuntu-24.04
```
Restart if prompted, complete Ubuntu's first-run user setup, then run
`wsl --update` and `wsl --list --verbose`. Install Docker Desktop via
`-Profile Containers` after WSL works. Review Docker licensing and first-run settings.

Install WhatsApp from Microsoft Store if needed. CUDA/PyTorch, ROS2, OpenClaw, model
downloads, MATLAB/Simulink and firmware are separate, intentional setup steps.
The diagnostics script is a read-only inventory, not a stress test.

Run plan tests (no application installs):
```powershell
.\tests\plan.tests.ps1
```

References: https://learn.microsoft.com/windows/package-manager/winget/install
and https://learn.microsoft.com/windows/wsl/install
