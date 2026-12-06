# Workstation verification ledger — 2026-12-06

This ledger records user-provided terminal output and reported installations. “Installed” does not mean operationally validated. No credentials, full serial numbers, or private paths are stored here.

| Area | Confirmed | Pending or not demonstrated |
| --- | --- | --- |
| Windows CLI | PowerShell 7.7.0, Git 2.56.1, gh 2.106.1, VS Code 1.149.0, Python 3.12/3.13, uv 0.13.13, Node 26.14, npm 11.21.3, CMake 4.4.4, Ninja 1.13.2, Docker 29.10.1 | Process PATH intermittently stale; tests after fresh Terminal launch |
| NVIDIA/CUDA | Driver 596.49, CUDA toolkit 12.8 (nvcc V12.8.93), sm_120 native vector-add PASS, PyTorch 2.11.0+cu128 GPU PASS, ~62 TFLOPS benchmark-specific | Broader model performance and reproducibility |
| Local LLM | Ollama 0.40.21 Qwen3 8B GPU inference; llama.cpp locally compiled with GPU backend; REST and UI tested | API authentication/CORS hardening, pinned model storage |
| WSL/Docker | Ubuntu 24.04.5, WSL 3.0.5.0, WSL GPU nvidia-smi, D3D12 OpenGL accelerated, Docker WSL integration and NVIDIA CUDA container tested | After-reboot retest |
| ROS2 | Jazzy talker/listener; RViz2 and Gazebo Harmonic 8.15.0; clock message via ros_gz_bridge | Full Nav2 navigation and SLAM mapping |
| Yocto | Poky 5.0.22, BitBake 2.8.1, 920 recipe parses, successful 4090-task dry run, KVM device access | Full image completion, QEMU boot, custom layer/recipe, SDK |
| GitHub/agents | Windows+WSL gh login; Codex CLI 0.174 authenticated; Claude Code 2.1.334 authenticated; VS Code extension installations | Continue/Cline local provider tests; Claude MCP server needing auth |
| Embedded | ARM GCC/G++ 14.2.1, GDB 15.2, KiCad 10.0.8, Arduino IDE 2.3.11, PlatformIO | STM32CubeMX/Programmer install, OpenOCD, ST-LINK test |
| Unity | Unity Editor 6000.6.12f1 installed, .NET SDK 10.0.404 installed, Blender 5.3 installed | Unity scene, C# compile, GPU and standalone builds |
| Utilities | PowerToys, 7-Zip, WinMerge 2.16.60.2 installed | Final inventory of remaining WinGet additions |
| Data/AI extras | Azure CLI installed, Terraform/kubectl/Helm packages installed | Databricks CLI, Speech/Computer Vision project envs |

## Follow-up acceptance criteria

1. **Yocto:** `bitbake core-image-minimal` ends successfully; image files exist; `runqemu` reaches a shell.
2. **Unity:** URP project opens, sample component compiles and runs, output log detects graphics backend, standalone build starts.
3. **STM32:** STM32CubeG4 pack installed, firmware builds with CMake+Ninja, debugger connects over ST-LINK.
4. **Agents:** Continue/Cline each sends a request to an intentionally selected local endpoint and produces a correct code edit in a sandbox.
5. **Security:** validate host-side API bindings, token storage, credential-store permissions, firewall and backup.
6. **PATH:** open a fresh PowerShell process and verify `code`, `winget`, `uv`, `ollama`, `adb`, `terraform`, `helm` persist without manual refresh.

No checkmark should be promoted from “installed” to “validated” without its corresponding test output.
