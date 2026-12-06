# Troubleshooting and diagnostics

These are observed failures during the workstation setup. Commands are examples; inspect the environment before modifying it.

## WinGet or VS Code missing in an already running PowerShell

Symptoms: `winget`, `code` or `uv` reported CommandNotFound even though the User PATH already contained their folders. A temporary process refresh restored commands:

```powershell
$env:Path = [Environment]::GetEnvironmentVariable("Path","Machine") + ";" +
            [Environment]::GetEnvironmentVariable("Path","User")
Get-Command winget,code,uv -ErrorAction SilentlyContinue
```

This does not prove which parent process supplied a stale PATH. Compare User/Machine/Process PATH and `$PROFILE`; avoid continually appending duplicate entries or resetting the registry PATH unnecessarily. Avoid Windows reboot while a WSL build is active.

## npm ENOENT on a fresh machine

The Node installation worked, but `npm.cmd list -g --depth=0` failed with ENOENT because the per-user prefix was missing. Create it and add it to User PATH **only when needed**:

```powershell
$prefix = (npm.cmd config get prefix).Trim()
New-Item -ItemType Directory -Force $prefix | Out-Null
$user = [Environment]::GetEnvironmentVariable("Path","User")
if (($user -split ";") -notcontains $prefix) {
  [Environment]::SetEnvironmentVariable("Path", "$user;$prefix", "User")
}
if (($env:Path -split ";") -notcontains $prefix) { $env:Path += ";$prefix" }
npm.cmd install -g @openai/codex
codex login status
```

Do not confuse missing npm globals with a Node runtime failure.

## PowerShell script execution policy

`npm.ps1` and `.venv\Scripts\Activate.ps1` were initially blocked. Per-user `RemoteSigned` was subsequently configured. Prefer direct `npm.cmd` and `.venv\Scripts\python.exe` where possible; avoid machine-wide `Bypass` policy.

## WSL virtualization and Docker integration

Initially WSL2 was unavailable until VirtualMachinePlatform and firmware virtualization were enabled and Windows restarted. Docker Windows CLI connected after Docker Desktop started; Ubuntu initially resolved the Windows docker executable but could not contact a distro-integrated daemon. Enable Docker Desktop's Ubuntu WSL Integration; `which docker` then returned `/usr/bin/docker` and CUDA containers succeeded. Do **not** install a conflicting second Docker daemon in WSL for this workflow.

## WSLg software renderer instead of GPU

`glxinfo -B` initially showed `llvmpipe`; `GALLIUM_DRIVER=d3d12 MESA_D3D12_DEFAULT_ADAPTER_NAME=NVIDIA glxinfo -B` showed accelerated D3D12 RTX 5080. A normal later test also reported D3D12. `nvidia-smi` alone confirms compute visibility, not OpenGL acceleration.

## MSVC missing standard C++ headers

A llama.cpp UI rebuild failed to find `array` and `memory` when Visual Studio developer environment was not correctly loaded. Activate developer shell:

```powershell
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$vsPath = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
& "$vsPath\Common7\Tools\Launch-VsDevShell.ps1" -Arch amd64 -HostArch amd64
```

Separately, linker error `LNK1104` occurred when `llama-server-impl.dll` could not be opened while the server was running. Stop the process before relinking and only then rebuild. Do not erase build directories without reason.

## llama.cpp HTTP 404 and unavailable connection

Server `/health` and `/completion` worked but root `/` returned 404 when `LLAMA_BUILD_UI=OFF`. Enabling `LLAMA_BUILD_UI=ON` built embedded chat assets and resolved UI support. An API request after interrupting the server failed to connect because the process had already stopped. For private local deployments bind to `127.0.0.1` and inspect API key/CORS warnings.

## Gazebo bridge shared library error

`parameter_bridge` failed to load `libgz-transport13.so.13` and `libgz-msgs10.so.10`. Both files were installed under ROS Jazzy vendor directories; `source /opt/ros/jazzy/setup.bash` repopulated `LD_LIBRARY_PATH`, and `ldd` then found both. Do not copy libraries into `/usr/lib` or create arbitrary system symlinks.

```bash
source /opt/ros/jazzy/setup.bash
ldd /opt/ros/jazzy/lib/ros_gz_bridge/parameter_bridge | grep 'not found'
```

A Gazebo world-specific clock topic `/world/shapes/clock` required a bridge; the ultimate test was an actual ROS2 `/clock` message, not merely a bridge startup log.

## Yocto locale, configuration and WSL disk

`bitbake` refused to start before `en_US.UTF-8` was generated. Run `sudo locale-gen en_US.UTF-8` and `sudo update-locale LANG=en_US.UTF-8`, then open a fresh shell. A shell warning immediately after setting `LC_ALL` did not block a later BitBake parse.

Do **not** paste `MACHINE = "qemux86-64"` directly into Bash: it belongs in `conf/local.conf`. Under a fresh `newgrp kvm` shell, `code` was unavailable; editing with a text editor or a carefully quoted heredoc worked. Avoid appending duplicate definitions on repeated setups.

`bitbake -p` completed with 0 errors; `bitbake -n` is a dry run and does not compile an image. First full build reported an automatic fallback for a `ca-certificates-native` upstream fetch; treat it as a warning unless fetch task ultimately fails. WSL warns that VHDX may need occasional compaction. Compact only after stopping WSL and ensuring builds are finished; back up important data first.

## WinGet package caveats

`Unity.UnityHub`, `7zip.7zip` and `Microsoft.PowerToys` reported no available upgrade: this is not a failed installation. The original `dbeaver.dbeaver` query found no package and `Microsoft.Sysinternals.Suite` download failed hash verification; never bypass hash checks. Verify any newer package ID with `winget search` before installation.
