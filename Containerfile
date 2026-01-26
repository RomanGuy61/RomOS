# Allow build scripts to be referenced without being copied into the final image
FROM scratch AS ctx
COPY build_files /

# Base Image
FROM ghcr.io/ublue-os/bazzite:stable

### [IM]MUTABLE /opt
# Uncomment if you want /opt to be writable for packages
# RUN rm /opt && mkdir /opt

### COPY CUSTOM ASSETS
# Copy your logo into /usr/share/pixmaps
COPY assets/romos-logo.png /usr/share/pixmaps/romos-logo.png

# Copy your logo to GRUB theme folder
COPY assets/romos-logo.png /boot/grub/themes/romos-logo.png

# Set GRUB background and rebuild config
RUN echo "GRUB_BACKGROUND=/boot/grub/themes/romos-logo.png" >> /etc/default/grub \
    && grub2-mkconfig -o /boot/grub2/grub.cfg

# Copy logo for desktop environment
COPY assets/romos-logo.png /usr/share/icons/hicolor/256x256/apps/romos-logo.png

### UPDATE OS METADATA
# Set system logo and optionally a custom pretty name
RUN echo "LOGO=/usr/share/pixmaps/romos-logo.png" >> /usr/lib/os-release \
    && echo 'PRETTY_NAME="RomOS Customized"' >> /usr/lib/os-release

### MODIFICATIONS
# Run the build script from the scratch stage
RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    /ctx/build.sh

### LINTING
# Verify final image and contents are correct
RUN bootc container lint
