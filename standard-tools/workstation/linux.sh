#!/usr/bin/env bash
set -euo pipefail

create_workspace=false
if [[ "${1:-}" == "--create-workspace" ]]; then
  create_workspace=true
elif [[ $# -ne 0 ]]; then
  printf 'Usage: %s [--create-workspace]\n' "$0" >&2
  exit 2
fi

if "$create_workspace"; then
  mkdir -p "$HOME/workspace"/{ai/{models,cache,outputs},archive,datasets,development/{personal,work,third-party,sandbox,scripts},engineering/robotics/ros2_ws/src,engineering/embedded-linux/yocto/{sources,builds,cache/{downloads,sstate},images},temp,tools}
  printf 'Workspace folders created where missing: %s/workspace\n' "$HOME"
fi

printf '%s\n' '=== Ubuntu workstation inventory (read-only by default) ==='
for tool in gcc g++ clang gdb cmake ninja python3 uv pipx git gh docker ffmpeg jq tree ccache nvidia-smi ros2 gz bitbake; do
  if command -v "$tool" >/dev/null 2>&1; then
    printf '[OK]      %s\n' "$tool"
  else
    printf '[MISSING] %s\n' "$tool"
  fi
done
printf 'Distro: '; . /etc/os-release; printf '%s\n' "$PRETTY_NAME"
printf 'Architecture: '; uname -m
printf 'Memory: '; free -h | sed -n '2p'
printf 'WSL virtual disk:\n'; df -h /
printf 'KVM device access: '
if [[ -r /dev/kvm && -w /dev/kvm ]]; then printf '%s\n' 'OK'; else printf '%s\n' 'unavailable or not permitted'; fi

if [[ -r /opt/ros/jazzy/setup.bash ]]; then
  printf '%s\n' 'ROS2 Jazzy installation files detected (not sourced here)'
fi
if command -v glxinfo >/dev/null 2>&1; then
  glxinfo -B 2>/dev/null | grep -E 'Accelerated|OpenGL renderer' || true
fi
printf '%s\n' 'Note: commands in a non-sourced shell can report MISSING even when installed; never infer installation failure solely from PATH.'
