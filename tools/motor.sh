#!/usr/bin/env bash
set -u
export MSYS_NO_PATHCONV=1 DOCKER_HOST=${DOCKER_HOST:-npipe:////./pipe/blooder_engine}
NAME=blooder-prova
PORT=18231
WORK=$(mktemp -d)
FAILED=0

clean() {
  docker rm -f "$NAME-web" >/dev/null 2>&1
  docker network rm "$NAME-rede" >/dev/null 2>&1
  docker volume rm "$NAME-dados" >/dev/null 2>&1
  docker image rm "$NAME-imagem" >/dev/null 2>&1
  [ -n "${SERVER:-}" ] && kill "$SERVER" 2>/dev/null
  rm -rf "$WORK"
}
trap clean EXIT

check() {
  local title=$1 want=$2 got
  shift 2
  got=$("$@" 2>&1)
  if [[ $got == *"$want"* ]]; then
    echo "ok     $title"
  else
    echo "FALHOU $title: $(tail -n 1 <<<"$got")"
    FAILED=1
  fi
}

FROM_WINDOWS=$(cygpath -w "$WORK")
echo "do windows" >"$WORK/recado"
printf 'FROM alpine:3\nRUN echo montado >/recado\nCMD cat /recado\n' >"$WORK/Dockerfile"
printf 'name: %s-projeto\nservices:\n  um:\n    image: nginx:alpine\n  dois:\n    image: alpine:3\n    depends_on: [um]\n    command: wget -qO- http://um\n' "$NAME" >"$WORK/compose.yaml"

check "docker run" "Hello from Docker" docker run --rm hello-world
check "docker build" "montado" sh -c "docker build -q -t $NAME-imagem '$FROM_WINDOWS' >/dev/null && docker run --rm $NAME-imagem"
check "docker compose up" "Welcome to nginx" docker compose -f "$FROM_WINDOWS\\compose.yaml" up --abort-on-container-exit --exit-code-from dois
check "docker compose down" "" docker compose -f "$FROM_WINDOWS\\compose.yaml" down
check "pasta do Windows" "do windows" docker run --rm -v "$FROM_WINDOWS:/p" alpine:3 cat /p/recado
check "volume guarda os dados" "guardado" sh -c "docker run --rm -v $NAME-dados:/d alpine:3 sh -c 'echo guardado >/d/x' && docker run --rm -v $NAME-dados:/d alpine:3 cat /d/x"
check "nome na internet" "Address" docker run --rm alpine:3 nslookup registry-1.docker.io
docker network create "$NAME-rede" >/dev/null
docker run -d --name "$NAME-web" --network "$NAME-rede" -p "$PORT:80" nginx:alpine >/dev/null
sleep 2
check "nome entre containers" "Welcome to nginx" docker run --rm --network "$NAME-rede" alpine:3 wget -qO- "http://$NAME-web"
check "porta em localhost" "Welcome to nginx" curl -s "http://localhost:$PORT"
check "porta so neste computador" "127.0.0.1:$PORT" sh -c "netstat -ano | grep LISTENING | grep ':$PORT '"
check "porta fechada para a rede" "nada" sh -c "netstat -ano | grep LISTENING | grep '0.0.0.0:$PORT ' || echo nada"
WINDOWS=$(docker run --rm --add-host host.docker.internal:host-gateway alpine:3 sh -c "grep host.docker.internal /etc/hosts | cut -f1")
python -m http.server $((PORT + 1)) --bind "$WINDOWS" --directory "$FROM_WINDOWS" >/dev/null 2>&1 &
SERVER=$!
sleep 2
check "container fala com o Windows" "do windows" docker run --rm --add-host host.docker.internal:host-gateway alpine:3 wget -T 8 -qO- "http://host.docker.internal:$((PORT + 1))/recado"
exit $FAILED
