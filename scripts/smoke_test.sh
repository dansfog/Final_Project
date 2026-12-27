#!/usr/bin/env bash
# Start the image with the same limits as in ECS and check that players could connect.
# Usage: scripts/smoke_test.sh IMAGE
set -euo pipefail

image="$1"
name="minecraft-smoke-test"

# Always remove the test container and its volumes, also when the test fails.
trap 'docker rm --force --volumes "$name" >/dev/null 2>&1 || true' EXIT

docker run --detach --name "$name" \
  --read-only --memory 4g --cpus 1 \
  --volume /data --volume /tmp \
  --publish 127.0.0.1:25565:25565 \
  --env JAVA_TOOL_OPTIONS="-Xmx3000M -Dcom.mojang.eula.agree=true" \
  "$image" >/dev/null

here="$(dirname "$0")"
for _ in $(seq 1 60); do
  if python3 "$here/ping_server.py" 127.0.0.1 2>/dev/null; then
    # Stop like ECS does, and check that the server saved the world and exited by itself.
    docker stop --time 60 "$name" >/dev/null
    docker logs "$name" 2>&1 | grep "Saving worlds"
    echo "Smoke test passed"
    exit 0
  fi
  if [ "$(docker inspect --format '{{.State.Running}}' "$name")" != "true" ]; then
    break
  fi
  sleep 5
done

echo "Smoke test failed. Server log:"
docker logs "$name" 2>&1 | tail -50
exit 1
