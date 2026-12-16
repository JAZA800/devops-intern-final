#!/bin/sh
# shellcheck disable=SC3040
set -euo pipefail

echo "User: $(id -un) (effective UID: $(id -u))"
echo "Hostname: $(uname -n)"
echo "Kernel: $(uname -r)"
echo "Date: $(date -u +%Y-%m-%dT%H:%M:%SZ)"

echo "--- Disk usage ---"
df -h

echo "--- Memory usage ---"
free -h

echo "--- Docker daemon ---"
if ! command -v docker >/dev/null 2>&1; then
    echo "Docker is not installed"
elif docker info >/dev/null 2>&1; then
    echo "Running"
else
    echo "Not running, or no permission to access it"
fi
