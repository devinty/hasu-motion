# Physical Hardware Testing Guide (NixOS / Fish / Hyprland / AMD Radeon Renoir)

This workflow builds and launches the standalone `hasu-gallery` application inside a restricted, non-root, network-disabled Debian Trixie Docker container using the exact Qt 6.8.2 stack, forwarding your host Wayland socket and AMD Radeon Renoir DRI render node for **OpenGL RHI** shader validation.

## Fish-Compatible Launch Script

```fish
#!/usr/bin/env fish
set -l SHA (git -C /home/$USER/hasu-motion rev-parse HEAD 2>/dev/null; or echo "feature/next-gen-motion")
set -l WORK /tmp/hasu-motion-hw
set -l CACHE /tmp/hasu-motion-hw-build

if not test -d $WORK
    git clone https://github.com/devinty/hasu-motion.git $WORK
end
git -C $WORK fetch origin
git -C $WORK checkout $SHA
mkdir -p $CACHE

cat > $WORK/Dockerfile.hw << 'EOF'
FROM debian:trixie
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates cmake ninja-build build-essential pkg-config locales \
    qt6-base-dev qt6-declarative-dev qt6-shadertools-dev qt6-wayland \
    qml6-module-qtqml-workerscript \
    qml6-module-qtquick \
    qml6-module-qtquick-controls \
    qml6-module-qtquick-templates \
    qml6-module-qtquick-window \
    qml6-module-qtquick-layouts \
    qml6-module-qtquick-dialogs \
    qml6-module-qtquick-nativestyle \
    libgl1-mesa-dri libegl-mesa0 mesa-utils \
    fonts-noto-core fonts-noto-cjk fonts-noto-color-emoji \
 && sed -i 's/# en_US.UTF-8/en_US.UTF-8/' /etc/locale.gen && locale-gen \
 && rm -rf /var/lib/apt/lists/*
ENV LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8
WORKDIR /src
EOF

if not docker image inspect hasu-motion-hw:trixie >/dev/null 2>&1
    docker build -f $WORK/Dockerfile.hw -t hasu-motion-hw:trixie $WORK
end

set -l RENDER_GID (stat -c '%g' /dev/dri/renderD128)
set -l VIDEO_GID (stat -c '%g' /dev/dri/card* | head -n1)
set -l HOST_UID (id -u)
set -l HOST_GID (id -g)

# Restrictive non-root, network-disabled, capability-dropped container with cached build dir.
docker run --rm -it \
    --network=none \
    --cap-drop=ALL \
    --user $HOST_UID:$HOST_GID \
    --group-add $RENDER_GID \
    --group-add $VIDEO_GID \
    --device /dev/dri \
    --tmpfs /tmp/runtime:rw,noexec,nosuid,size=64m \
    -e HOME=/tmp \
    -e LANG=en_US.UTF-8 \
    -e LC_ALL=en_US.UTF-8 \
    -e XDG_RUNTIME_DIR=/tmp/runtime \
    -e WAYLAND_DISPLAY=$WAYLAND_DISPLAY \
    -e QT_QPA_PLATFORM=wayland \
    -e QSG_RHI_BACKEND=opengl \
    -e QSG_INFO=1 \
    -v $XDG_RUNTIME_DIR/$WAYLAND_DISPLAY:/tmp/runtime/$WAYLAND_DISPLAY:rw \
    -v $WORK:/src:ro \
    -v $CACHE:/build:rw \
    hasu-motion-hw:trixie \
    bash -lc '
        cmake -S /src -B /build -G Ninja -DCMAKE_BUILD_TYPE=Release &&
        cmake --build /build -j "$(nproc)" &&
        /build/hasu-gallery $argv
    ' -- $argv
```

### Software Comparison Mode
Pass `--page shaders` or override `-e QT_QUICK_BACKEND=software` to compare software fallback visuals side by side with OpenGL RHI.

### Cleanup
```fish
rm -rf /tmp/hasu-motion-hw /tmp/hasu-motion-hw-build
docker rmi hasu-motion-hw:trixie
```

## Manual Acceptance Checklist
1. Diagnostics bar reports `OpenGL RHI` (not `Software Fallback`); `Shaders` page reports `.qsb` shader paths.
2. `LiquidBackdrop` and `ShimmerEffect` show smooth anti-aliased SDF rounded corners; `AuroraGlow` fades cleanly with zero square clipping seam.
3. All headings on `Overview`, `Springs`, `Feedback`, `Morph & Hero`, `Choreography`, `Shaders`, `Foundations`, `Controls`, `Studio App`, `Insights`, and `Workflow` fit on 1 line at `1920x1080` and wrap cleanly at narrow widths.
4. `Choreography` displays `Tile #1`..`Tile #8` with sequential `0..315 ms` entrances, reverse exits, and clean `Replay`.
5. `Typography` shows connected RTL Arabic (`العربية`) and crisp Noto CJK/emoji rendering.
6. `Morph & Hero` `Open Composer` is centered; `Expand` and `Impulse Left/Right` align flush right.
7. `Foundations` switching between `aurora`, `studio`, `expressive`, `calm`, `highContrast`, `legacy`, dark/light, `compact`/`comfortable`/`spacious`, and `100%..200%` font scales renders cleanly with zero truncation or overlap.
8. `Controls` `FilterChip`, `ChoiceCard`, `ExpressiveField`, `SearchField`, `ExpressiveTextArea`, `TabStrip`, `BreadcrumbBar`, `MotionDialog`, and `InlineMessage` behave smoothly via mouse and keyboard.
9. `Studio App`, `Insights`, and `Workflow` demos remain responsive across resizing and fractional scaling (`1.25x`, `1.5x`, `2.0x`).
10. Note: Hyprland window-level transparency (`active_opacity`/`inactive_opacity`) is controlled by the compositor, not `Theme.qml` (all Motion surface tokens are 100% opaque).

**Backend Status**:
- Software (`offscreen` / `QT_QUICK_BACKEND=software`): **Verified**.
- OpenGL RHI (Hyprland / Wayland / AMD Renoir): **Pending re-verification on `feature/next-gen-motion`**.
- Vulkan, Metal, Direct3D 11 RHI: **Unverified** (offline `.qsb` compilation only).
