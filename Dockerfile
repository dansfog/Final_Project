# Pinned by digest so every build uses the exact base image that was scanned.
# Dependabot opens a pull request when the java25 tag moves.
FROM itzg/minecraft-server:java25@sha256:6651b0bf2874b2ae3e39fc78c417ef7cbbe4587e497f65b627f5a7e461445035

LABEL org.opencontainers.image.title="Minecraft Paper Server"
LABEL org.opencontainers.image.description="Paper Java Edition server with persistent world data"

ENV TYPE=PAPER \
    VERSION=26.3 \
    MEMORY=1500M

# Same non-root user that owns the world on the EFS access point.
USER 1000:1000

EXPOSE 25565/tcp
