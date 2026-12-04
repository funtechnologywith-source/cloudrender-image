# Render box image: Node + Playwright's Chromium (base), Google Chrome (H.264), ffmpeg, rclone, Blender, playwright-core.
# Everything is installed here so nothing installs while the GPU bills. Built by .github/workflows/image.yml.
FROM mcr.microsoft.com/playwright:v1.63.0-noble
ARG BLENDER_VERSION=5.2.5
ENV DEBIAN_FRONTEND=noninteractive NVIDIA_DRIVER_CAPABILITIES=all NODE_PATH=/opt/cloudrender/node_modules

RUN apt-get update && apt-get install -y --no-install-recommends \
      ffmpeg curl ca-certificates xz-utils jq libvulkan1 libegl1 \
      libxi6 libxxf86vm1 libxfixes3 libxrender1 libgl1 libxkbcommon0 libsm6 libice6 \
 && curl -fsSLo /tmp/chrome.deb https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb \
 && apt-get install -y --no-install-recommends /tmp/chrome.deb \
 && curl -fsSLo /tmp/rclone.deb https://downloads.rclone.org/rclone-current-linux-amd64.deb \
 && dpkg -i /tmp/rclone.deb \
 && apt-get clean && rm -rf /var/lib/apt/lists/* /tmp/*.deb

RUN mkdir -p /opt/blender \
 && curl -fsSL "https://download.blender.org/release/Blender${BLENDER_VERSION%.*}/blender-${BLENDER_VERSION}-linux-x64.tar.xz" \
    | tar -xJ --strip-components=1 -C /opt/blender \
 && /opt/blender/blender --version | head -1

RUN mkdir -p /opt/cloudrender && cd /opt/cloudrender && npm init -y >/dev/null && npm i --omit=dev playwright-core@1.63.0 \
 && ffmpeg -version | head -1 && rclone version | head -1 && google-chrome --version
