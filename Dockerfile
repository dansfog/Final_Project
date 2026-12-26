# Stage 1: download Paper and verify its checksum.
# ADD fails the build if the file is not exactly the one published by PaperMC.
FROM alpine:3@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e AS download

ADD --checksum=sha256:4f241ca112ac83c862ef6ccb06fa9b6f89a2e65a3ca20d0d3e0ab90815683a80 \
    https://fill-data.papermc.io/v1/objects/4f241ca112ac83c862ef6ccb06fa9b6f89a2e65a3ca20d0d3e0ab90815683a80/paper-26.3-278.jar \
    /paper.jar

# Stage 2: a clean image with only Java and the server jar.
# Pinned by digest; Dependabot opens a pull request when the tag moves.
FROM eclipse-temurin:25-jre-noble@sha256:e1f573688f5faf6da5726c0edc3a52bfd8b160f512532ba3aa5a37a79d5c9ffb

LABEL org.opencontainers.image.title="Minecraft Paper Server"
LABEL org.opencontainers.image.description="Paper Java Edition server with persistent world data"

# Install the security updates released since the base image was published.
RUN apt-get update && apt-get upgrade -y --no-install-recommends && rm -rf /var/lib/apt/lists/*

COPY --from=download --chmod=444 /paper.jar /opt/paper.jar

# The world is written to the working directory. In ECS this is the EFS mount.
RUN install -d -o 1000 -g 1000 /data
WORKDIR /data

# Fargate copies the owner and mode of declared volumes. Without this line the
# empty /tmp it mounts belongs to root, and the server cannot write to it.
VOLUME ["/tmp"]

# Same non-root user that owns the world on the EFS access point.
USER 1000:1000

EXPOSE 25565/tcp

# Java runs as the main process, so it gets the stop signal from ECS and saves the world.
# Memory and EULA settings come from JAVA_TOOL_OPTIONS in the ECS task definition.
ENTRYPOINT ["java", "-jar", "/opt/paper.jar", "--nogui"]
