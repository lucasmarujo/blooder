#!/bin/sh
IDLE=${1:-0}
MEMORY=${2:-max}
CPU=${3:-max}
RUN=/run/blooder
LOG=/var/log/blooder
SOCK=/var/run/docker.sock
GROUP=/sys/fs/cgroup/blooder
mkdir -p "$RUN" "$LOG" "$GROUP"
exec 9>"$RUN/lock"
flock 9
echo "+cpu +memory +pids" >/sys/fs/cgroup/cgroup.subtree_control 2>/dev/null
echo "$MEMORY" >"$GROUP/memory.max"
echo "$CPU" >"$GROUP/cpu.max"
rm -f "$SOCK" /var/run/docker.pid /var/run/docker/containerd/containerd.pid
[ -f "$LOG/dockerd.log" ] && mv "$LOG/dockerd.log" "$LOG/dockerd.old.log"
WINDOWS=
if [ "$(wslinfo --networking-mode 2>/dev/null)" = nat ]; then
  WINDOWS=$(ip route show default | cut -d" " -f3 | head -n 1)
fi
(
  dockerd --host "unix://$SOCK" --cgroup-parent /blooder --exec-opt native.cgroupdriver=cgroupfs \
    --log-opt max-size=10m --log-opt max-file=3 ${WINDOWS:+--host-gateway-ip "$WINDOWS"} </dev/null >"$LOG/dockerd.log" 2>&1 9>&-
  pkill -x blooder-agent
) &
blooder-agent "$IDLE" 9>&-
CODE=$?
PID=$(cat /var/run/docker.pid 2>/dev/null) && kill "$PID" 2>/dev/null
wait
exit $CODE
