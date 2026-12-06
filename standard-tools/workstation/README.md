# Developer workstation runbook

## Architecture

Windows is the host for MATLAB/Simulink, Unity, CAD, KiCad, MSVC, STM32 tools and native CUDA development. Ubuntu 24.04.5 on WSL2 is for ROS2 Jazzy, Gazebo Harmonic, Yocto/BitBake, GNU toolchains and Linux-native repositories. Docker Desktop uses the Linux engine and Ubuntu WSL integration.

### Windows workspace

```text
C:\Workspace\
  Development\Personal\
  Development\Work\
  Development\ThirdParty\
  Development\Sandbox\
  AI\Models\Ollama\
  AI\Runtimes\llama.cpp\
  AI\Benchmarks\PyTorch\
  Engineering\Simulation\Unity\
```

### WSL workspace

```text
/home/cc/workspace/
  development/{personal,work,third-party,sandbox,scripts}/
  ai/{models,cache,outputs}/
  engineering/robotics/ros2_ws/src/
  engineering/embedded-linux/yocto/{sources,builds,cache/downloads,cache/sstate,images}/
  datasets/ tools/ archive/ temp/
```

Actual Linux home is user-specific: replace `/home/cc` with `$HOME` when reproducing. Do not mix `C:\Workspace` files with native Linux workspace build trees.

## Windows validation

Run `./windows.ps1` under PowerShell 7 or Windows PowerShell. It inventories CLI availability without modifying PATH or installing packages. Typical manual probes:

```powershell
pwsh --version; git --version; gh --version; code --version
py -0p; uv --version; node --version; npm.cmd --version
cmake --version; ninja --version; docker info
nvidia-smi; nvcc --version
```

The host NVIDIA driver reported 596.49 and toolkit nvcc 12.8.93. `nvidia-smi` reporting `CUDA Version: 13.2` means supported driver API level, not the installed toolkit version. The CUDA compiler lists `sm_120` and native CUDA vector-add compiled with `nvcc -arch=sm_120` passed. MSVC 2022 Build Tools 19.44 was activated through `Launch-VsDevShell.ps1` (see troubleshooting). Native PyTorch 2.11.0+cu128 on Python 3.12 detected CUDA and the RTX 5080 Laptop GPU with capability (12,0); one FP16 GEMM benchmark reported ~62 TFLOPS, **not** a universal hardware claim.

For a new PyTorch project, avoid activation being a precondition:

```powershell
cd C:\Workspace\AI\Benchmarks\PyTorch
uv venv --python 3.12
uv pip install --python .venv\Scripts\python.exe torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu128
.\.venv\Scripts\python.exe -c "import torch; print(torch.__version__, torch.cuda.is_available())"
```

Verify platform-appropriate torch wheels and current supported CUDA versions before repeating on a different GPU.

## Ollama and llama.cpp

Ollama 0.40.21 used `OLLAMA_MODELS=C:\Workspace\AI\Models\Ollama`; model `qwen3:8b` Q4_K_M was verified on GPU. API health:

```powershell
ollama ps
Invoke-RestMethod http://127.0.0.1:11434/api/version
(Invoke-RestMethod http://127.0.0.1:11434/api/tags).models
```

A warmed 5-run test reported ~108–113 generated tokens/s (4096 context, 512 max predict); keep prompt text, model, quantization and timing details with any repeated benchmark. The locally built llama.cpp revision `527b67126` used MSVC + CUDA 12.8, server build and embedded UI (`LLAMA_BUILD_UI=ON`). It served the Ollama-managed GGUF blob at `http://127.0.0.1:8080`; `/health`, `/completion` and `/v1/models` worked. A single completion run was ~103 generated tokens/s. The browser UI was subsequently displayed, after a rebuild with UI assets.

**Do not hardcode a model digest** as a stable installation interface: Ollama blobs can change after model updates. Use an explicit GGUF model location for a durable llama.cpp deployment. Do not expose either server on public interfaces without authentication and CORS review.

## WSL2, Docker and GPU

Under Windows: `wsl --status`, `wsl --list --verbose`, `docker desktop status`, `docker run --rm hello-world`. If Docker is inaccessible from Ubuntu despite working on Windows, enable **Docker Desktop → Settings → Resources → WSL Integration → Ubuntu-24.04**, then restart the integration. In Ubuntu `which docker` should resolve to `/usr/bin/docker`, not only the Windows executable under `/mnt/c/Program Files/...`.

GPU tests that succeeded:

```bash
nvidia-smi
ls -l /dev/dxg
glxinfo -B | grep -E 'Accelerated|Device:|OpenGL renderer'
docker run --rm --gpus all nvidia/cuda:12.8.1-base-ubuntu24.04 nvidia-smi
```

The display initially reported software `llvmpipe`. For the tested NVIDIA adapter, the following env temporarily selected the D3D12 backend and `Accelerated: yes`:

```bash
GALLIUM_DRIVER=d3d12 MESA_D3D12_DEFAULT_ADAPTER_NAME=NVIDIA glxinfo -B
```

A later normal `glxinfo -B` also showed `D3D12 (NVIDIA GeForce RTX 5080 Laptop GPU)`. This verifies Mesa/WSLg OpenGL GPU selection, not every Gazebo sensor's rendering performance.

## ROS2 and Gazebo

Ubuntu: source `/opt/ros/jazzy/setup.bash` in **each shell**. Talker `ros2 run demo_nodes_cpp talker` and listener `ros2 run demo_nodes_py listener` exchanged messages. RViz2 and Gazebo Harmonic 8.15.0 GUI launched. The packages `ros_gz_bridge`, `ros_gz_sim`, `nav2_bringup`, `slam_toolbox`, `robot_localization`, `controller_manager`, `gz_ros2_control`, `robot_state_publisher`, and `xacro` were detected; this is **not** an end-to-end Nav2/SLAM test.

Gazebo sim clock was named `/world/shapes/clock` rather than global `/clock`. With Gazebo running (`gz sim -r shapes.sdf`), this bridge invocation and ROS2 echo succeeded in separate shells:

```bash
source /opt/ros/jazzy/setup.bash
ros2 run ros_gz_bridge parameter_bridge \
  '/world/shapes/clock@rosgraph_msgs/msg/Clock[gz.msgs.Clock' \
  --ros-args -r /world/shapes/clock:=/clock
```

```bash
source /opt/ros/jazzy/setup.bash
ros2 topic info /clock
ros2 topic echo /clock --once
```

Sample received clock: 13 seconds, 21,000,000 nanoseconds. The bridge log alone does not establish that the ROS topic has been renamed; inspect `ros2 topic list` and `ros2 topic info /clock` to validate remapping. See [troubleshooting.md](troubleshooting.md) for missing vendor libraries.

## Yocto / Poky Scarthgap

Poky `scarthgap`, commit `0096c7084e2bcfb9f136e827a7fe94920744ac6a`, distribution 5.0.22, BitBake 2.8.1 on Ubuntu 24.04.5. Workspace layout above. Initialize in a fresh shell:

```bash
export YOCTO_ROOT="$HOME/workspace/engineering/embedded-linux/yocto"
cd "$YOCTO_ROOT/sources/poky"
source oe-init-build-env "$YOCTO_ROOT/builds/qemux86-64"
```

The tested `local.conf` appended `MACHINE = "qemux86-64"`, `DL_DIR` and `SSTATE_DIR` in `$YOCTO_ROOT/cache`, `BB_NUMBER_THREADS = "8"`, `PARALLEL_MAKE = "-j 8"`, and `BB_DISKMON_DIRS` stop/halt thresholds. The WSL VM reported 15 GiB RAM, 4 GiB swap, 24 logical CPUs, /dev/kvm accessible after joining group `kvm`. `bitbake -p` parsed 920 recipes, 1878 targets, 0 errors; `bitbake -n core-image-minimal` succeeded (4090 **dry-run** tasks). The real first build was seen at 2471/4090 tasks (~60% task-count) with transient `ca-certificates-native` fetch mirror warning; **no final build completion or QEMU boot was provided**.

To reproduce only after checking disk and resources:

```bash
bitbake -p
bitbake -n core-image-minimal
time bitbake core-image-minimal
# after success:
ls -lh tmp/deploy/images/qemux86-64/
runqemu qemux86-64 nographic kvm
```

WSL VHDX may grow and not return reclaimed blocks to Windows automatically. The virtual Linux filesystem size is not equal to physical free SSD capacity.

## Agents, editor and engineering

Windows and WSL GitHub CLI were authenticated over HTTPS; under WSL, `gh auth setup-git` fixed a mistaken helper path. Ubuntu GitHub CLI warned its token was stored in plain text; consider credential-store integration and restrictive file permissions. Do not copy tokens to public repos. VS Code 1.149.0 with WSL server and extensions worked. Codex CLI 0.174.0 was installed via npm and `codex login status` reported a ChatGPT login. Claude Code CLI 2.1.334 launched in a trusted project sandbox, with Claude Pro login and GitHub connected. **Continue and Cline extensions were installed, but their Ollama API configurations were not validated.** The local Ollama endpoint was available at `http://localhost:11434`.

Unity Hub and editor 6000.6.12f1 were installed; `dotnet --list-sdks` reported 10.0.404. A Unity URP project, C# compilation, GPU renderer and standalone build **have not been tested**. ARM GNU toolchain GCC/G++ 14.2.1 and GDB 15.2 were detected. CubeMX/CubeProgrammer EXEs were downloaded but not yet installed; OpenOCD remained missing when last checked.

## Repeatable checks

```powershell
.\workstation\windows.ps1
.\installer.ps1 -Profile All -PlanOnly
.\vscode-extensions.ps1 -PlanOnly
```

```bash
bash workstation/linux.sh
```

Run `-CreateWorkspace` / `--create-workspace` only when intentionally creating empty directories. See [STATUS.md](STATUS.md) for pending work.
