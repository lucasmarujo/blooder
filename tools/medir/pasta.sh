set -e
MB=$1
FILES=$2
now() { cut -d' ' -f1 /proc/uptime | tr -d .; }
took() { echo "$1: $((($(now) - START) * 10)) ms"; }

START=$(now); dd if=/dev/zero of=/p/grande bs=1M count="$MB" conv=fsync 2>/dev/null; took "escrever $MB MB"
START=$(now); dd if=/p/grande of=/dev/null bs=1M 2>/dev/null; took "ler $MB MB"
mkdir -p /p/muitos
START=$(now); i=0; while [ $i -lt "$FILES" ]; do echo x > /p/muitos/$i; i=$((i + 1)); done; took "criar $FILES arquivos"
START=$(now); ls -l /p/muitos > /dev/null; took "listar $FILES arquivos"
START=$(now); cat /p/muitos/* > /dev/null; took "ler $FILES arquivos"
rm -rf /p/grande /p/muitos
