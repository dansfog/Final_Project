FROM itzg/minecraft-server:java25

LABEL org.opencontainers.image.title="Minecraft Paper Server"
LABEL org.opencontainers.image.description="Paper Java Edition server with persistent world data"

ENV TYPE=PAPER \
    VERSION=26.3 \
    MEMORY=1500M

EXPOSE 25565/tcp
