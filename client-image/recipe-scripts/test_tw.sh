#!/bin/bash
killall -9 turbowarp-desktop 2>/dev/null || true

# Check what config files exist for turbowarp
find /home/labmaster/.config/ -name "*turbo*" 2>/dev/null || true

# Test running turbowarp with --ignore-gpu-blocklist --enable-webgl
su - labmaster -c "DISPLAY=:0 turbowarp-desktop --ignore-gpu-blocklist --enable-webgl &" 2>/dev/null || true
