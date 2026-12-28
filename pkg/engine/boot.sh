#!/bin/sh
RUN=/run/blooder
LOG=/var/log/blooder
SOCK=/var/run/docker.sock
mkdir -p "$RUN" "$LOG"
if [ "$1" = stop ]; then
  touch "$RUN/stop"
  pkill -x blooder-agent
  exit 0
fi
exec 9>"$RUN/lock"
flock 9
rm -f "$RUN/stop" "$SOCK" /var/run/docker.pid /var/run/docker/containerd/containerd.pid
[ -f "$LOG/dockerd.log" ] && mv "$LOG/dockerd.log" "$LOG/dockerd.old.log"
(
  dockerd --host "unix://$SOCK" --cgroup-parent /blooder --exec-opt native.cgroupdriver=cgroupfs \
    --log-opt max-size=10m --log-opt max-file=3 </dev/null >"$LOG/dockerd.log" 2>&1 9>&-
  pkill -x blooder-agent
) &
blooder-agent 9>&-
PID=$(cat /var/run/docker.pid 2>/dev/null) && kill "$PID" 2>/dev/null
wait
[ -f "$RUN/stop" ]
