#!/bin/sh
set -eu
folder=$1
shift
for version in "$@"; do
    echo "== $version"
    docker run -d --rm --privileged --name blooder-dind -e DOCKER_TLS_CERTDIR= -v "$folder:/out:ro" "docker:$version-dind" >/dev/null
    trap 'docker rm -fv blooder-dind >/dev/null 2>&1' EXIT
    tries=0
    until docker exec blooder-dind docker version >/dev/null 2>&1; do
        tries=$((tries + 1))
        [ "$tries" -lt 60 ]
        sleep 0.5
    done
    docker exec blooder-dind sh -c 'cp /out/live-linux /tmp/live && chmod +x /tmp/live && DOCKER_HOST=unix:///var/run/docker.sock /tmp/live'
    docker rm -fv blooder-dind >/dev/null
done
