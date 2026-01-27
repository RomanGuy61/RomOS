# ============================================
# Stage 1: Context (build scripts only)
# ============================================
FROM scratch AS ctx
COPY build_files /

# ============================================
# Stage 2: Base Image
# ============================================
FROM ghcr.io/ublue-os/bazzite:stable

# ============================================
# KDE / PLASMA BRANDING (Meta / Start Menu)
# ============================================

# High-resolution app icons (PNG, no SVG required)
COPY assets/kde/romos-256.png  /usr/share/icons/hicolor/256x256/apps/romos.png
COPY assets/kde/romos-512.png  /usr/share/icons/hicolor/512x512/apps/romos.png
COPY assets/kde/romos-1024.png /usr/share/icons/hicolor/1024x1024/apps/romos.png

RUN gtk-update-icon-cache -f /usr/share/icons/hicolor || true

# Force KDE Kickoff to use the RomOS icon
RUN sed -i \
  's|<entry name="icon" type="String"></entry>|<entry name="icon" type="String">romos</entry>|' \
  /usr/share/plasma/plasmoids/org.kde.plasma.kickoff/contents/config/main.xml

# ============================================
# OS METADATA (About System, Neofetch)
# ============================================
RUN printf '%s\n' \
  'NAME="RomOS"' \
  'PRETTY_NAME="RomOS"' \
  'ID=romos' \
  'LOGO=romos' \
  > /usr/lib/os-release

# ============================================
# PLYMOUTH BOOT SPLASH (BOOT LOGO)
# ============================================

# Replace the default Bazzite Plymouth logo
# PNG recommended: transparent background, 256–512px
COPY assets/plymouth/romos.png \
  /usr/share/plymouth/themes/bazzite/logo.png

# (Optional) Also replace the fallback spinner image
# COPY assets/plymouth/romos.png \
#   /usr/share/plymouth/themes/spinner/watermark.png

# ============================================
# OPTIONAL: DEFAULT WALLPAPER (KDE)
# ============================================
# COPY assets/wallpapers/romos-wallpaper.png \
#   /usr/share/wallpapers/RomOS/contents/images/1920x1080.png

# ============================================
# RUN CUSTOM BUILD SCRIPT
# ============================================
RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    /ctx/build.sh

# ============================================
# VALIDATION
# ============================================
RUN bootc container lint
